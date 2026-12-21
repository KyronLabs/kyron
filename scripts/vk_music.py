"""Read operator-selected VK Music Bot recordings. Never send messages."""
import argparse
import asyncio
import hashlib
import json
import os
import re
import subprocess
import time
from pathlib import Path
from urllib.request import Request, build_opener, HTTPRedirectHandler

BOT = 'vkmusic_bot'


def validate_grant(grant):
    if not (grant.get('worldwideInteractive') is True and
            isinstance(grant.get('licenseId'), str) and grant['licenseId'].strip() and
            type(grant.get('expiresAtMs')) is int and grant['expiresAtMs'] > time.time()*1000+120000 and
            type(grant.get('id')) is int and 1000 <= grant['id'] <= 99999999 and
            isinstance(grant.get('documentId'), str) and re.fullmatch(r'[0-9]{1,20}', grant['documentId']) and
            all(isinstance(grant.get(k), str) and 0 < len(grant[k].strip()) <= n
                for k, n in [('title', 150), ('artist', 150), ('credit', 500)])):
        raise ValueError('Missing rights, mismatched document or unsupported recording')


def validate(grant, document):
    validate_grant(grant)
    if (grant['documentId'] != str(document.id) or document.mime_type != 'audio/mpeg'
            or not 0 < document.size <= 32*1024*1024):
        raise ValueError('Mismatched or unsupported recording')


def clip(audio):
    args = ['ffmpeg', '-nostdin', '-v', 'error', '-protocol_whitelist', 'pipe']
    pcm = subprocess.run(args + ['-f','mp3','-i','pipe:0','-t','60','-ac','1','-ar','24000',
                                '-f','s16le','pipe:1'], input=audio, stdout=subprocess.PIPE,
                         check=True, timeout=30).stdout
    if len(pcm) != 2880000:
        raise ValueError('Need at least 60 seconds')
    return subprocess.run(args + ['-f','s16le','-ar','24000','-ac','1','-i','pipe:0',
                                  '-b:a','96k','-f','mp3','pipe:1'], input=pcm,
                          stdout=subprocess.PIPE, check=True, timeout=30).stdout


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args):
        raise ValueError('Storage redirects disabled')


def publish(grant, data):
    host = os.environ['KYRON_VK_HOST']
    if not re.fullmatch('[a-z0-9]{20}[.]supabase[.]co', host):
        raise ValueError('Invalid storage host')
    key = os.environ['KYRON_VK_UPLOAD_KEY']
    path = f"kyron-vinyl/{grant['id']}/{grant['sha256']}.mp3"
    req = Request(f'https://{host}/storage/v1/object/{path}', data=data,
                  headers={'Authorization':'Bearer '+key, 'apikey':key,
                           'Content-Type':'audio/mpeg', 'x-upsert':'false'})
    with build_opener(NoRedirect()).open(req, timeout=30) as res:
        if res.status not in (200, 201):
            raise ValueError('Storage rejected upload')


async def main(args):
    from telethon import TelegramClient
    from telethon.sessions import StringSession
    from telethon.tl.types import InputMessagesFilterMusic
    client = TelegramClient(StringSession(os.environ['VK_OPERATOR_SESSION']),
                            int(os.environ['TG_API_ID']), os.environ['TG_API_HASH'])
    await client.connect()
    try:
        if not await client.is_user_authorized():
            raise ValueError('Operator session required')
        bot = await client.get_entity(BOT)
        if not bot.bot or str(bot.id) != os.environ['VK_BOT_ID']:
            raise ValueError('Bot identity mismatch')
        if args.inline:
            for result in await client.inline_query(bot, args.inline):
                print(json.dumps(dict(title=result.title, description=result.description)))
            return
        if not args.grant:
            async for msg in client.iter_messages(bot, filter=InputMessagesFilterMusic,
                                                  search=args.search, limit=30):
                if msg.sender_id == bot.id and msg.audio:
                    print(json.dumps(dict(messageId=msg.id, documentId=str(msg.audio.id),
                                          title=msg.file.title, artist=msg.file.performer)))
            return
        grant = json.loads(Path(args.grant).read_text())
        msg = await client.get_messages(bot, ids=int(grant['messageId']))
        if not msg or msg.sender_id != bot.id or not msg.audio or msg.noforwards or getattr(bot, 'noforwards', False):
            raise ValueError('Unavailable or protected message')
        validate(grant, msg.audio)
        audio = await client.download_media(msg, file=bytes)
        if not audio or len(audio) != msg.audio.size:
            raise ValueError('Incomplete recording')
        data = clip(audio)
        row = {k:grant[k] for k in ('id','documentId','licenseId','expiresAtMs',
                                    'worldwideInteractive','title','artist','credit')}
        row.update(sha256=hashlib.sha256(data).hexdigest(), bytes=len(data))
        if args.upload:
            publish(row, data)
        print(json.dumps(row))
    finally:
        await client.disconnect()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--search', default='')
    mode.add_argument('--inline')
    mode.add_argument('--grant')
    parser.add_argument('--upload', action='store_true')
    asyncio.run(main(parser.parse_args()))
