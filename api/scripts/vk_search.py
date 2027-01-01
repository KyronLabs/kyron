"""One paginated metadata lookup per invocation. No session files/media downloads."""
import asyncio
import json
import os
import sys
from telethon import TelegramClient, errors
from telethon.sessions import StringSession


async def main():
    request = json.loads(sys.stdin.read())
    term = request.get('term')
    offset = request.get('offset')
    if not isinstance(term, str) or not 2 <= len(term) <= 80:
        raise ValueError('Invalid search term')
    if offset is not None and (not isinstance(offset, str) or len(offset) > 512):
        raise ValueError('Invalid Telegram page offset')
    client = TelegramClient(StringSession(os.environ['TG_SEARCH_SESSION']),
                            int(os.environ['TG_API_ID']), os.environ['TG_API_HASH'],
                            flood_sleep_threshold=0, receive_updates=False)
    await client.connect()
    try:
        if not await client.is_user_authorized():
            raise RuntimeError('Invalid search session')
        bot = await client.get_entity('vkmusic_bot')
        if not bot.bot or str(bot.id) != os.environ['TG_SEARCH_BOT_ID']:
            raise RuntimeError('Wrong bot')
        response = await client.inline_query(bot, term, offset=offset or '')
        rows = []
        for hit in response:
            doc = hit.document
            if not doc or not getattr(doc, 'mime_type', '').startswith('audio/'):
                continue
            title, artist = hit.title or '', hit.description or ''
            for attr in getattr(doc, 'attributes', []):
                title = getattr(attr, 'title', None) or title
                artist = getattr(attr, 'performer', None) or artist
            if title:
                rows.append(dict(documentId=str(doc.id), title=title[:150], artist=artist[:150]))
            if len(rows) == 25:
                break
        print(json.dumps(dict(hits=rows, nextOffset=response.next_offset)))
    except errors.FloodWaitError as wait:
        print(json.dumps(dict(wait=wait.seconds + 1)))
    except Exception as exc:
        print(json.dumps(dict(failure=type(exc).__name__)))
    finally:
        await client.disconnect()


if __name__ == '__main__':
    asyncio.run(main())
