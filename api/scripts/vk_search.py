"""One metadata lookup per invocation. No session files or media downloads."""
import asyncio
import json
import os
import sys
from telethon import TelegramClient, errors
from telethon.sessions import StringSession


async def main():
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
        rows = []
        for hit in await client.inline_query(bot, sys.stdin.read().strip()):
            doc = hit.document
            if not doc or not doc.mime_type.startswith('audio/'):
                continue
            title, artist = hit.title or '', hit.description or ''
            for attr in doc.attributes:
                title = getattr(attr, 'title', None) or title
                artist = getattr(attr, 'performer', None) or artist
            rows.append(dict(documentId=str(doc.id), title=title[:150], artist=artist[:150]))
            if len(rows) == 25:
                break
        print(json.dumps(dict(hits=rows)))
    except errors.FloodWaitError as wait:
        print(json.dumps(dict(wait=wait.seconds+1)))
    finally:
        await client.disconnect()


if __name__ == '__main__':
    asyncio.run(main())
