"""Mint a Telethon StringSession for the unattended Render worker.

Run ONCE, locally, in a private terminal (never in CI, never in chat):

    pip install Telethon==1.45.0
    TG_API_ID=... TG_API_HASH=... python vk_session.py

It logs in interactively (hidden prompts), verifies @vkmusic_bot identity,
and prints the session string. Paste it into Render as TG_WORKER_SESSION
on BOTH the API (search fallback already uses TG_SEARCH_SESSION; the worker
uses TG_WORKER_SESSION) and the kyron-play-test-music worker service.

Prefer a DEDICATED Telegram account for the worker, separate from the
search account. If the host is lost, revoke the session in Telegram
Settings -> Devices and mint a fresh one.
"""
import asyncio
import os
import sys
from getpass import getpass

from telethon import TelegramClient, errors
from telethon.sessions import StringSession

BOT = 'vkmusic_bot'


async def main():
    client = TelegramClient(StringSession(), int(os.environ['TG_API_ID']),
                            os.environ['TG_API_HASH'], flood_sleep_threshold=0)
    await client.connect()
    try:
        if not await client.is_user_authorized():
            if not sys.stdin.isatty():
                raise RuntimeError('Run in a private interactive terminal')
            phone = getpass('Worker Telegram phone (+country): ')
            await client.send_code_request(phone)
            try:
                await client.sign_in(phone, getpass('Code from Telegram: '))
            except errors.SessionPasswordNeededError:
                await client.sign_in(password=getpass('Two-step password: '))
        if not await client.is_user_authorized():
            raise RuntimeError('Authorization failed')
        bot = await client.get_entity(BOT)
        if not bot.bot or bot.username.lower() != BOT:
            raise RuntimeError('Unexpected Telegram identity')
        print('BOT_ID=' + str(bot.id))
        print('INLINE=' + str(bool(bot.bot_inline_placeholder)))
        print('TG_WORKER_SESSION=' + client.session.save())
    finally:
        await client.disconnect()


if __name__ == '__main__':
    asyncio.run(main())
