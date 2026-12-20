jest.mock('../links/link-safety', () => ({
  linkDispatcher: undefined,
  resolveIfPublic: jest.fn(),
}));

import { mkdtemp, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { commonsPcm, searchCommonsMusic } from './commons-music';

function response(body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status: 200,
    headers: { 'content-type': 'application/json' },
  });
}

function page(
  id: number,
  title: string,
  license: string,
  duration: number,
  extension = 'ogg',
  categories = 'CC-Zero|Music',
) {
  return {
    pageid: id,
    title: `File:${title}.${extension}`,
    imageinfo: [
      {
        url: `https://upload.wikimedia.org/wikipedia/commons/a/ab/${title}.${extension}`,
        duration,
        extmetadata: {
          Artist: {
            value: '<a href="https://example.test">Artist &amp; Co</a>',
          },
          LicenseShortName: { value: license },
          Categories: { value: categories },
        },
      },
    ],
  };
}

describe('Commons music', () => {
  it('returns only cleared, full-length audio', async () => {
    const fetcher = jest.fn().mockResolvedValue(
      response({
        query: {
          pages: {
            '91000001': page(91000001, 'Blue_Note', 'CC0', 45.9),
            '91000002': page(91000002, 'Copyrighted', 'CC BY 4.0', 90),
            '91000003': page(
              91000003,
              'Needs_review',
              'CC0',
              90,
              'ogg',
              'CC-Zero|License review needed (audio)',
            ),
            '91000004': page(91000004, 'Too_short', 'CC0', 12),
            '91000005': page(91000005, 'Midi', 'Public domain', 90, 'mid'),
          },
        },
      }),
    );

    const tracks = await searchCommonsMusic(
      'blue',
      fetcher as unknown as typeof fetch,
    );

    expect(tracks).toHaveLength(1);
    expect(tracks[0]).toMatchObject({
      id: 91000001,
      title: 'Blue Note',
      artist: 'Artist & Co',
      limit: 15,
      waveform: '',
      lrc: '',
    });
    expect(tracks[0].credit).toContain(
      'https://commons.wikimedia.org/?curid=91000001',
    );
    const calls = fetcher.mock.calls as unknown as [URL][];
    const url = calls[0][0];
    expect(url.hostname).toBe('commons.wikimedia.org');
    expect(url.searchParams.get('gsrsearch')).toBe('filetype:audio music blue');
  });

  it('caches normalised PCM and its waveform', async () => {
    const directory = await mkdtemp(join(tmpdir(), 'kyron-commons-test-'));
    const previous = process.env.KYRON_COMMONS_MUSIC_CACHE;
    process.env.KYRON_COMMONS_MUSIC_CACHE = directory;
    const fetcher = jest.fn((input: unknown) => {
      if (String(input).includes('commons.wikimedia.org')) {
        return Promise.resolve(
          response({
            query: {
              pages: {
                '91000006': page(91000006, 'Cached', 'Public domain', 60),
              },
            },
          }),
        );
      }
      return Promise.resolve(new Response(Uint8Array.from([1, 2, 3])));
    });
    const runner = jest.fn(async (args: string[]) => {
      await writeFile(args[args.length - 1], Buffer.alloc(2_880_000, 1));
      return { code: 0, stderr: '' };
    });

    try {
      const path = await commonsPcm(
        '91000006',
        fetcher as unknown as typeof fetch,
        runner,
      );
      expect(path).toBe(join(directory, '91000006.pcm'));
      expect((await stat(path as string)).size).toBe(2_880_000);
      expect(await readFile(`${path}.waveform`, 'utf8')).toMatch(
        /^[0-9a-f]{100}$/,
      );
      expect(runner.mock.calls[0][0]).toEqual(
        expect.arrayContaining(['apad', '24000', 's16le']),
      );
      const calls = fetcher.mock.calls.length;
      await expect(
        commonsPcm('91000006', jest.fn() as unknown as typeof fetch, runner),
      ).resolves.toBe(path);
      expect(fetcher).toHaveBeenCalledTimes(calls);
    } finally {
      if (previous === undefined) delete process.env.KYRON_COMMONS_MUSIC_CACHE;
      else process.env.KYRON_COMMONS_MUSIC_CACHE = previous;
      await rm(directory, { recursive: true, force: true });
    }
  });
});
