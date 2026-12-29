"""Single-worker, outbound-only VK catalogue preparation for Kyron Play Test.

Robustness contract:
- Session bootstraps from TG_WORKER_SESSION (StringSession env var) when set,
  else from the persistent ~/.kyron-vk file session created by --login.
  This is what lets the worker run unattended on Render: no interactive
  login, no session files to copy.
- Bot identity is pinned (TG_SEARCH_BOT_ID / bot-id file) and re-verified.
- Discovery + preparation run as supervised tasks; a failure in one never
  kills the other. Telegram disconnects reconnect with capped backoff.
- Flood waits are honoured; transient errors retry, auth errors fail fast
  with a clear log line (Render shows the reason, no silent loop).
- Health heartbeat: appends a JSON line to $KYRON_VK_HEALTH_FILE every
  cycle (default /data/health.jsonl). Render health checks / log drains
  can alert on staleness. Every state transition is logged with timestamps.
- Graceful SIGTERM/SIGINT: finish the current clip upload, then exit.
"""
import argparse
import asyncio
from getpass import getpass
import hashlib
import json
import os
from pathlib import Path
import re
import signal
import sys
import time
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import Request, build_opener

from telethon import TelegramClient, errors
from telethon.sessions import StringSession
from telethon.tl.types import InputMessagesFilterMusic
from vk_music import BOT, NoRedirect, clip, validate, validate_grant

HEALTH_FILE = os.environ.get('KYRON_VK_HEALTH_FILE', '')
BACKOFF_CAP = 120


def log(message):
    print(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} {message}", flush=True)


def heartbeat(state, **extra):
    row = dict(ts=int(time.time() * 1000), state=state, **extra)
    log('HEALTH ' + json.dumps(row))
    if HEALTH_FILE:
        try:
            path = Path(HEALTH_FILE)
            path.parent.mkdir(parents=True, exist_ok=True)
            with path.open('a') as handle:
                handle.write(json.dumps(row) + '\n')
            # Keep the heartbeat bounded on a 1GB disk.
            if path.stat().st_size > 1_000_000:
                lines = path.read_text().splitlines()[-2000:]
                path.write_text('\n'.join(lines) + '\n')
        except Exception:
            pass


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


async def discovery_loop(client, bot, stop):
    log('VK metadata search enabled')
    backoff = 5
    while not stop.is_set():
        try:
            query = (await asyncio.to_thread(request_api, 'discover', {}))['query']
            backoff = 5
            if not query:
                await asyncio.sleep(1)
                continue
            reply = dict(id=query['id'])
            delay = 0
            try:
                reply['hits'] = await asyncio.wait_for(
                    search_metadata(client, bot, query['term']), 7)
            except errors.FloodWaitError as wait:
                delay = wait.seconds + 1
                log(f'VK search flood wait {delay}s')
            except Exception as exc:
                log(f'VK search failed: {type(exc).__name__}')
            try:
                await asyncio.to_thread(request_api, 'results', reply)
            finally:
                if delay:
                    await asyncio.sleep(delay)
        except errors.FloodWaitError as wait:
            await asyncio.sleep(wait.seconds + 1)
        except Exception as exc:
            log(f'VK search retry in {backoff}s: {type(exc).__name__}')
            heartbeat('search_retry', error=type(exc).__name__)
            await asyncio.sleep(backoff)
            backoff = min(backoff * 2, BACKOFF_CAP)


async def prepare_loop(client, bot, directory, stop):
    log('VK preparation loop ready')
    backoff = 5
    report = {}
    connected = False
    while not stop.is_set():
        try:
            if not client.is_connected():
                await client.connect()
            job = await asyncio.to_thread(poll, report)
            backoff = 5
            if not connected:
                log('Kyron connected. Waiting for approved jobs.')
                heartbeat('connected')
                connected = True
            report = {}
            if job:
                heartbeat('preparing', track=job.get('id'))
                report = await asyncio.wait_for(prepare(client, bot, job, directory), 180)
                log('Clip prepared' if report else 'No matching recording')
                heartbeat('prepared' if report else 'not_found', track=job.get('id'))
            else:
                heartbeat('idle')
            await asyncio.sleep(5 if job else 15)
        except errors.FloodWaitError as wait:
            log(f'Flood wait {wait.seconds + 1}s')
            await asyncio.sleep(wait.seconds + 1)
        except errors.UnauthorizedError:
            heartbeat('unauthorized')
            raise RuntimeError('Telegram session unauthorized — refresh TG_WORKER_SESSION') from None
        except Exception as exc:
            connected = False
            log(f'Worker retry in {backoff}s: {type(exc).__name__} {getattr(exc, "code", "")}')
            heartbeat('prepare_retry', error=type(exc).__name__)
            await asyncio.sleep(backoff)
            backoff = min(backoff * 2, BACKOFF_CAP)


def make_client(directory):
    api_id = int(os.environ['TG_API_ID'])
    api_hash = os.environ['TG_API_HASH']
    session = os.environ.get('TG_WORKER_SESSION', '').strip()
    if session:
        # Unattended Render mode: no files, no interactive login.
        return TelegramClient(StringSession(session), api_id, api_hash,
                              flood_sleep_threshold=0), True
    return TelegramClient(str(directory / 'telegram'), api_id, api_hash,
                          flood_sleep_threshold=0), False


async def run(login):
    os.umask(0o077)
    directory = Path.home() / '.kyron-vk'
    directory.mkdir(mode=0o700, exist_ok=True)
    if directory.is_symlink() or directory.stat().st_mode & 0o077:
        raise PermissionError('Worker directory must be private')
    client, env_session = make_client(directory)
    stop = asyncio.Event()

    def _signal(*_args):
        log('Shutdown requested — finishing current work')
        stop.set()

    loop = asyncio.get_running_loop()
    for sig in (signal.SIGTERM, signal.SIGINT):
        try:
            loop.add_signal_handler(sig, _signal)
        except NotImplementedError:
            signal.signal(sig, lambda *_: _signal())

    await client.connect()
    try:
        if login and not env_session and not await client.is_user_authorized():
            if not sys.stdin.isatty():
                raise RuntimeError('Sign in only from a private terminal')
            phone = getpass('Alt account phone including country code: ')
            await client.send_code_request(phone)
            try:
                await client.sign_in(phone, getpass('Code from Telegram: '))
            except errors.SessionPasswordNeededError:
                await client.sign_in(password=getpass('Telegram two-step password: '))
        if not await client.is_user_authorized():
            heartbeat('unauthorized')
            raise RuntimeError(
                'Telegram session not authorized. Set TG_WORKER_SESSION '
                '(StringSession) or run --login locally first.')
        bot = await client.get_entity(BOT)
        if not bot.bot or bot.username.lower() != BOT:
            raise RuntimeError('Unexpected Telegram identity')
        expected_bot = os.environ.get('TG_SEARCH_BOT_ID', '').strip()
        pin = directory / 'bot-id'
        if env_session:
            if expected_bot and str(bot.id) != expected_bot:
                raise RuntimeError('Bot identity mismatch (TG_SEARCH_BOT_ID)')
        else:
            if pin.exists() and pin.read_text() != str(bot.id):
                raise RuntimeError('Bot identity changed')
            if expected_bot and str(bot.id) != expected_bot:
                raise RuntimeError('Bot identity mismatch (TG_SEARCH_BOT_ID)')
        if login:
            if not env_session:
                pin.write_text(str(bot.id))
            print('Local session ready. Inline search advertised:', bool(bot.bot_inline_placeholder))
            if env_session:
                print('TG_WORKER_SESSION is authorized; bot pin verified:', bot.id)
            return
        if not env_session and not pin.exists():
            raise RuntimeError('Missing pinned bot identity')
        heartbeat('telegram_ready', bot=str(bot.id), env_session=env_session)
        log('Telegram ready. Connecting to Kyron...')
        tasks = [
            asyncio.create_task(discovery_loop(client, bot, stop)),
            asyncio.create_task(prepare_loop(client, bot, directory, stop)),
        ]
        done, pending = await asyncio.wait(tasks, return_when=asyncio.FIRST_EXCEPTION)
        for task in done:
            exc = task.exception()
            if exc:
                raise exc
        # Clean shutdown: stop loops, cancel stragglers.
        stop.set()
        for task in tasks:
            task.cancel()
        await asyncio.gather(*tasks, return_exceptions=True)
        heartbeat('stopped')
    finally:
        await client.disconnect()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--login', action='store_true')
    parser.add_argument('--check', action='store_true',
                        help='Verify session + bot pin, print one line, exit')
    args = parser.parse_args()
    if args.check:
        async def _check():
            os.umask(0o077)
            directory = Path.home() / '.kyron-vk'
            directory.mkdir(mode=0o700, exist_ok=True)
            client, env_session = make_client(directory)
            await client.connect()
            try:
                authorized = await client.is_user_authorized()
                bot = await client.get_entity(BOT) if authorized else None
                print(json.dumps(dict(
                    authorized=authorized, env_session=env_session,
                    bot_id=str(bot.id) if bot else None,
                    inline=bool(bot.bot_inline_placeholder) if bot else False)))
            finally:
                await client.disconnect()
        asyncio.run(_check())
    else:
        asyncio.run(run(args.login))
