import os
import subprocess
import tempfile
import time
import unittest
from pathlib import Path
from types import SimpleNamespace as Obj
from unittest.mock import AsyncMock, MagicMock, patch
import vk_worker as worker


class WorkerTest(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.bot = Obj(id=123, bot_inline_placeholder='song')
        self.client = MagicMock()
        self.client.inline_query = AsyncMock()
        self.client.download_media = AsyncMock()
        self.grant = dict(id=1001, title='Night', artist='Example', credit='Example',
                          worldwideInteractive=True, licenseId='example', documentId='987',
                          expiresAtMs=int(time.time()*1000)+3600000)

    @patch.dict(os.environ, KYRON_VK_HOST='abcdefghijklmnopqrst.supabase.co')
    @patch('vk_worker.publish')
    async def test_prepare_once(self, upload):
        source = subprocess.check_output(['ffmpeg', '-v', 'error', '-f', 'lavfi', '-i',
                                          'sine=frequency=415:duration=61', '-f', 'mp3', 'pipe:1'])
        doc = Obj(id=987, mime_type='audio/mpeg', size=len(source))
        self.client.inline_query.return_value = [Obj(document=Obj(id=111)), Obj(document=doc)]
        self.client.download_media.return_value = source
        result = await worker.prepare(self.client, self.bot, self.grant, self.root)
        self.assertGreater(result['bytes'], 700000)
        self.assertEqual(result, await worker.prepare(self.client, self.bot, self.grant, self.root))
        self.client.inline_query.assert_awaited_once_with(self.bot, 'Night Example')
        self.client.download_media.assert_awaited_once_with(doc, file=bytes)
        upload.assert_called_once()

    async def test_unlicensed(self):
        for change in [dict(expiresAtMs=0), dict(worldwideInteractive=False), dict(licenseId='')]:
            with self.assertRaises(ValueError):
                await worker.prepare(self.client, self.bot, self.grant | change, self.root)
        self.client.inline_query.assert_not_awaited()

    async def test_protected_history(self):
        self.bot.bot_inline_placeholder = None
        async def history(*args, **kwargs):
            yield Obj(sender_id=123, noforwards=True, audio=Obj(id=987))
        self.client.iter_messages = history
        self.assertEqual(await worker.prepare(self.client, self.bot, self.grant, self.root), {})
        self.client.download_media.assert_not_awaited()

    @patch('vk_worker.build_opener')
    @patch('vk_worker.request_api')
    def test_signed_target(self, api, opener):
        row = dict(id=1001, host='abcdefghijklmnopqrst.supabase.co', sha256='a'*64)
        path = '/storage/v1/object/upload/sign/kyron-vinyl/1001/' + row['sha256'] + '.mp3?token=fake'
        api.return_value = {'url': 'https://other.example' + path}
        with self.assertRaises(ValueError):
            worker.publish(row, b'data')
        opener.assert_not_called()
        api.return_value = {'url': 'https://' + row['host'] + path}
        opener.return_value.open.return_value.__enter__.return_value.status = 200
        worker.publish(row, b'data')
        req = opener.return_value.open.call_args.args[0]
        self.assertEqual(req.get_method(), 'PUT')
        self.assertFalse(req.has_header('Authorization'))

    async def test_discovery_is_metadata_only(self):
        doc = Obj(id=123, mime_type='audio/mpeg', attributes=[Obj(title='One', performer='Artist')])
        self.client.inline_query.return_value = [
            Obj(document=None),
            Obj(document=doc, title='Fallback', description='Fallback')]
        rows = await worker.search_metadata(self.client, self.bot, 'Artist')
        self.assertEqual(rows, [dict(documentId='123', title='One', artist='Artist')])
        self.client.download_media.assert_not_awaited()
