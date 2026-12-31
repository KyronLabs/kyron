"""VK delivery worker embedded in the Play Test API process tree.

Run by the API (vk-embedded-worker.ts) as a supervised child process inside
the same Render web service: no separate service, no cron, no extra cost.
The parent owns the queues and all rights/storage decisions; this process
only talks to Telegram and clips audio, then hands bytes back over IPC.

Protocol (one JSON object per line on stdin/stdout, flushed):
  parent -> {"type":"prepare","job":{...grant...}}
  parent -> {"type":"shutdown"}
  child  -> {"type":"ready","bot":...,"inline":bool}
  child  -> {"type":"unauthorized"}            (then exits)
  child  -> {"type":"result","job":<id>,"outcome":"prepared",
             "sha256":...,"bytes":...,"audioB64":...}
  child  -> {"type":"result","job":<id>,"outcome":"not_found"|"failed",
             "error":<class name>}
Job handling is strictly sequential: the parent sends one job, waits for its
result, then sends the next. Telegram flood waits are honoured by sleeping;
transient failures report "failed" and the parent retries later. The grant
is re-validated before any Telegram query and again after download, and the
document is fetched by its exact Telegram documentId only.

Session: TG_SEARCH_SESSION (StringSession) — the same session the hosted
metadata search already uses on this service. No session files are written
(StringSession is in-memory); bot identity is pinned to TG_SEARCH_BOT_ID.
"""
import asyncio
import hashlib
import json
import os
import re
import subprocess
import sys
import time

from telethon import TelegramClient, errors
from telethon.sessions import StringSession
from telethon.tl.types import InputMessagesFilterMusic

# Vendored from scripts/vk_music.py (the API image ships only api/scripts/):
# exact-document validation and the 60-second mono 24 kHz clip. Keep in sync.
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


def log(message):
    print(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} {message}",
          file=sys.stderr, flush=True)


def send(row):
    sys.stdout.write(json.dumps(row) + '\n')
    sys.stdout.flush()


async def find_document(client, bot, grant):
    if getattr(bot, 'noforwards', False):
        return None
    query = grant['title'] + ' ' + grant['artist']
    if bot.bot_inline_placeholder:
        # VK's inline bot exposes a small page at a time. Follow Telegram's
        # opaque offsets, bounded to 100 pages, until this exact authorized
        # document is found. Never substitute a similar title or another hit.
        offset = None
        visited_offsets = set()
        for _ in range(100):
            try:
                results = await client.inline_query(bot, query, offset=offset)
            except (errors.BotInlineDisabledError, errors.BotResponseTimeoutError,
                    asyncio.TimeoutError):
                break
            for result in results:
                doc = result.document
                if doc and str(doc.id) == grant['documentId']:
                    return doc
            next_offset = getattr(results.results, 'next_offset', None)
            if (not isinstance(next_offset, str) or not next_offset
                    or next_offset in visited_offsets):
                break
            visited_offsets.add(next_offset)
            offset = next_offset
    async for msg in client.iter_messages(bot, filter=InputMessagesFilterMusic,
                                          search=grant['title'], limit=30):
        if (msg.sender_id == bot.id and not msg.noforwards and msg.audio
                and str(msg.audio.id) == grant['documentId']):
            return msg.audio
    return None


async def prepare(client, bot, grant):
    # Reject invalid permissions before any Telegram query.
    validate_grant(grant)
    doc = await find_document(client, bot, grant)
    if not doc:
        return None
    validate(grant, doc)
    raw = await client.download_media(doc, file=bytes)
    if not raw or len(raw) != doc.size:
        raise ValueError('Truncated recording')
    audio = await asyncio.to_thread(clip, raw)
    validate(grant, doc)
    return dict(sha256=hashlib.sha256(audio).hexdigest(), bytes=len(audio),
                audioB64=__import__('base64').b64encode(audio).decode())


async def main():
    client = TelegramClient(StringSession(os.environ['TG_SEARCH_SESSION']),
                            int(os.environ['TG_API_ID']), os.environ['TG_API_HASH'],
                            flood_sleep_threshold=0, receive_updates=False)
    await client.connect()
    try:
        if not await client.is_user_authorized():
            send(dict(type='unauthorized'))
            log('VK embedded worker: Telegram session unauthorized')
            return
        bot = await client.get_entity(BOT)
        if not bot.bot or bot.username.lower() != BOT:
            raise RuntimeError('Unexpected Telegram identity')
        expected = os.environ.get('TG_SEARCH_BOT_ID', '').strip()
        if expected and str(bot.id) != expected:
            raise RuntimeError('Bot identity mismatch (TG_SEARCH_BOT_ID)')
        send(dict(type='ready', bot=str(bot.id),
                  inline=bool(bot.bot_inline_placeholder)))
        log(f'VK embedded worker ready (bot {bot.id})')
        loop = asyncio.get_running_loop()
        queue = asyncio.Queue()

        def reader():
            for line in sys.stdin:
                line = line.strip()
                if not line:
                    continue
                try:
                    queue.put_nowait(json.loads(line))
                except Exception:
                    continue
            loop.call_soon_threadsafe(queue.put_nowait, dict(type='shutdown'))

        import threading
        threading.Thread(target=reader, daemon=True).start()
        while True:
            msg = await queue.get()
            if msg.get('type') == 'shutdown':
                break
            if msg.get('type') != 'prepare':
                continue
            grant = msg.get('job') or {}
            job_id = grant.get('id')
            try:
                result = await asyncio.wait_for(prepare(client, bot, grant), 180)
            except errors.FloodWaitError as wait:
                log(f'VK embedded worker flood wait {wait.seconds + 1}s')
                await asyncio.sleep(wait.seconds + 1)
                send(dict(type='result', job=job_id, outcome='failed',
                          error='FloodWaitError'))
                continue
            except errors.UnauthorizedError:
                send(dict(type='unauthorized'))
                log('VK embedded worker: session revoked mid-run')
                return
            except Exception as exc:
                log(f'VK embedded worker prepare failed: {type(exc).__name__}')
                send(dict(type='result', job=job_id, outcome='failed',
                          error=type(exc).__name__))
                continue
            if result is None:
                send(dict(type='result', job=job_id, outcome='not_found'))
            else:
                send(dict(type='result', job=job_id, outcome='prepared', **result))
                log(f'VK embedded worker prepared job {job_id}')
    finally:
        await client.disconnect()


if __name__ == '__main__':
    asyncio.run(main())
