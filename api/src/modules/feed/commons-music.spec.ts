jest.mock('../links/link-safety', () => ({
  linkDispatcher: undefined,
  resolveIfPublic: jest.fn(),
}));

import { commonsMusic, searchCommonsMusic } from './commons-music';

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
        mime: 'audio/ogg',
        size: 1048576,
        sha1: 'a'.repeat(40),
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
  const env = process.env;
  beforeEach(() => {
    process.env = {
      ...env,
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
    };
  });
  afterEach(() => {
    process.env = env;
  });
  it('surfaces upstream search errors instead of an empty result', async () => {
    await expect(
      searchCommonsMusic('rain', () =>
        Promise.resolve(
          response({ error: { code: 'cirrussearch-too-busy-error' } }),
        ),
      ),
    ).rejects.toThrow('Commons API unavailable');
  });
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
    expect(url.href).not.toContain('blue');
    expect(url.hostname).toBe('commons.wikimedia.org');
    expect(url.searchParams.get('gsrsearch')).toBe(
      'filetype:audio music incategory:CC-Zero',
    );
  });

  it('rejects swapped files, unreviewed public tracks and oversized audio', async () => {
    process.env.KYRON_MUSIC_PREVIEW = 'false';
    const data = page(175246889, 'Test', 'CC0', 60);
    const info = data.imageinfo[0];
    const lookup = () =>
      commonsMusic('175246889', () =>
        Promise.resolve(response({ query: { pages: { a: data } } })),
      );
    expect(await lookup()).toBeNull();
    info.sha1 = '4e5c9d19d3059c0bf5056ba7aec57ee7a23f1454';
    expect(await lookup()).toMatchObject({
      provider: 'commons',
      limit: 30,
      bytes: 1048576,
    });
    info.size = 9000000;
    expect(await lookup()).toBeNull();
    const other = page(91000001, 'Other', 'CC0', 35);
    expect(
      await commonsMusic('91000001', () =>
        Promise.resolve(response({ query: { pages: { a: other } } })),
      ),
    ).toBeNull();
  });
});
