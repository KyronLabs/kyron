"""Single-worker, outbound-only VK catalogue preparation for Kyron Play Test."""
import argparse
import asyncio
from getpass import getpass
import hashlib
import json
import os
from pathlib import Path
import re
import sys
from urllib.error import HTTPError
from urllib.parse import urlsplit
from urllib.request import Request, build_opener

from telethon import TelegramClient, errors
from telethon.tl.types import InputMessagesFilterMusic
from vk_music import BOT, NoRedirect, clip, validate, validate_grant


def request_api(route, report):
    origin = os.environ['KYRON_VK_API']
    token = os.environ['KYRON_VK_WORKER_TOKEN']
    if not re.fullmatch(r'https://[a-zA-Z0-9.-]+', origin) or len(token) < 32:
        raise ValueError('Invalid worker configuration')
    req = Request(origin + '/internal/vk/' + route, data=json.dumps(report).encode(),
                  headers={'Authorization': 'Bearer ' + token, 'Content-Type': 'application/json'})
    with build_opener(NoRedirect()).open(req, timeout=120) as response:
        return json.loads(response.read(16384))


def poll(report):
    return request_api('poll', report)['job']


def publish(row, audio):
    url = request_api('upload', row)['url']
    dest = urlsplit(url)
    path = f"/storage/v1/object/upload/sign/kyron-vinyl/{row['id']}/{row['sha256']}.mp3"
    if (dest.scheme != 'https' or dest.netloc != row['host'] or dest.path != path
            or not dest.query.startswith('token=') or dest.fragment):
        raise ValueError('Unexpected storage destination')
    req = Request(url, data=audio, method='PUT',
                  headers={'Content-Type': 'audio/mpeg', 'x-upsert': 'false'})
    try:
        with build_opener(NoRedirect()).open(req, timeout=90) as response:
            if response.status not in (200, 201):
                raise ValueError('Upload failed')
    except HTTPError as exc:
        # The API checks the stored digest before accepting a duplicate.
        if exc.code != 409:
            raise


async def find_document(client, bot, grant):
    if getattr(bot, 'noforwards', False):
        return None
    query = grant['title'] + ' ' + grant['artist']
    try:
        results = await client.inline_query(bot, query) if bot.bot_inline_placeholder else []
    except (errors.BotInlineDisabledError, errors.BotResponseTimeoutError, asyncio.TimeoutError):
        results = []
    for result in results:
        doc = result.document
        if doc and str(doc.id) == grant['documentId']:
            return doc
    async for msg in client.iter_messages(bot, filter=InputMessagesFilterMusic,
                                          search=grant['title'], limit=30):
        if (msg.sender_id == bot.id and not msg.noforwards and msg.audio
                and str(msg.audio.id) == grant['documentId']):
            return msg.audio
    return None


async def prepare(client, bot, grant, directory):
    # Reject invalid permissions before any Telegram query.
    validate_grant(grant)
    receipt = directory / f"clip-{grant['id']}.json"
    if receipt.exists():
        saved = json.loads(receipt.read_text())
        if saved['documentId'] != grant['documentId'] or saved['host'] != os.environ['KYRON_VK_HOST']:
            raise ValueError('Immutable track or storage host changed')
        return saved
    doc = await find_document(client, bot, grant)
    if not doc:
        return {}
    validate(grant, doc)
    raw = await client.download_media(doc, file=bytes)
    if not raw or len(raw) != doc.size:
        raise ValueError('Truncated recording')
    audio = await asyncio.to_thread(clip, raw)
    validate(grant, doc)
    row = dict(id=grant['id'], documentId=grant['documentId'], host=os.environ['KYRON_VK_HOST'],
               bytes=len(audio), sha256=hashlib.sha256(audio).hexdigest())
    await asyncio.to_thread(publish, row, audio)
    temp = receipt.with_suffix('.tmp')
    temp.write_text(json.dumps(row))
    temp.replace(receipt)
    return row


async def search_metadata(client, bot, term):
    if not isinstance(term, str) or not 2 <= len(term) <= 80:
        raise ValueError('Invalid search')
    results = await client.inline_query(bot, term)
    hits = []
    for result in results:
        doc = result.document
        if not doc or not getattr(doc, 'mime_type', '').startswith('audio/'):
            continue
        title = result.title or ''
        artist = result.description or ''
        for attr in getattr(doc, 'attributes', []):
            title = getattr(attr, 'title', None) or title
            artist = getattr(attr, 'performer', None) or artist
        if title:
            hits.append(dict(documentId=str(doc.id), title=title[:150], artist=artist[:150]))
        if len(hits) >= 25:
            break
    return hits


async def discovery_loop(client, bot):
    print('VK metadata search enabled', flush=True)
    while True:
        try:
            query = (await asyncio.to_thread(request_api, 'discover', {}))['query']
            if not query:
                continue
            reply = dict(id=query['id'])
            delay = 0
            try:
                reply['hits'] = await asyncio.wait_for(
                    search_metadata(client, bot, query['term']), 7)
            except errors.FloodWaitError as wait:
                delay = wait.seconds + 1
            except Exception:
                pass
            try:
                await asyncio.to_thread(request_api, 'results', reply)
            finally:
                if delay:
                    await asyncio.sleep(delay)
        except Exception as exc:
            print('VK search retry:', type(exc).__name__, flush=True)
            await asyncio.sleep(10)


async def run(login):
    os.umask(0o077)
    directory = Path.home() / '.kyron-vk'
    directory.mkdir(mode=0o700, exist_ok=True)
    if directory.is_symlink() or directory.stat().st_mode & 0o077:
        raise PermissionError('Worker directory must be private')
    client = TelegramClient(str(directory / 'telegram'), int(os.environ['TG_API_ID']),
                            os.environ['TG_API_HASH'], flood_sleep_threshold=0)
    discovery_task = None
    await client.connect()
    try:
        if login and not await client.is_user_authorized():
            if not sys.stdin.isatty():
                raise RuntimeError('Sign in only from a private terminal')
            phone = getpass('Alt account phone including country code: ')
            await client.send_code_request(phone)
            try:
                await client.sign_in(phone, getpass('Code from Telegram: '))
            except errors.SessionPasswordNeededError:
                await client.sign_in(password=getpass('Telegram two-step password: '))
        if not await client.is_user_authorized():
            raise RuntimeError('Run --login locally first')
        bot = await client.get_entity(BOT)
        if not bot.bot or bot.username.lower() != BOT:
            raise RuntimeError('Unexpected Telegram identity')
        pin = directory / 'bot-id'
        if pin.exists() and pin.read_text() != str(bot.id):
            raise RuntimeError('Bot identity changed')
        if login:
            pin.write_text(str(bot.id))
            print('Local session ready. Inline search advertised:', bool(bot.bot_inline_placeholder))
            return
        if not pin.exists():
            raise RuntimeError('Missing pinned bot identity')
        discovery_task = asyncio.create_task(discovery_loop(client, bot))
        print('Telegram ready. Connecting to Kyron...', flush=True)
        connected = False
        report = {}
        while True:
            try:
                if not client.is_connected():
                    await client.connect()
                job = await asyncio.to_thread(poll, report)
                if not connected:
                    print('Kyron connected. Waiting for approved jobs.', flush=True)
                    connected = True
                report = {}
                if job:
                    report = await asyncio.wait_for(prepare(client, bot, job, directory), 180)
                    print('Clip prepared' if report else 'No matching recording', flush=True)
                await asyncio.sleep(5 if job else 15)
            except errors.FloodWaitError as wait:
                await asyncio.sleep(wait.seconds + 1)
            except errors.UnauthorizedError:
                raise RuntimeError('Renew local session') from None
            except Exception as exc:
                connected = False
                print('Worker retry:', type(exc).__name__, getattr(exc, 'code', ''), flush=True)
                await asyncio.sleep(30)
    finally:
        if discovery_task:
            discovery_task.cancel()
            await asyncio.gather(discovery_task, return_exceptions=True)
        await client.disconnect()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--login', action='store_true')
    asyncio.run(run(parser.parse_args().login))
