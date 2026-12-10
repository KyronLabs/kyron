import type { EnforcementService } from '../moderation/enforcement.service';
import { MediaHashService } from './media-hash.service';

/**
 * The machine's look at an upload, against doubles: no list configured, one
 * that answers, one that is down. The refusal's consequences -- the case,
 * the ban, the notice -- are enforcement's, and its own specs hold those.
 */

function service(
  enforcement: Record<string, unknown> = { autoAct: jest.fn() },
) {
  return new MediaHashService(enforcement as unknown as EnforcementService);
}

const bytes = Buffer.from('ordinary media');

/** A service whose logging does not clutter the output. */
function quiet(svc: MediaHashService): { warn: jest.Mock; error: jest.Mock } {
  const logger = { log: jest.fn(), warn: jest.fn(), error: jest.fn() };
  Object.assign(svc as unknown as Record<string, unknown>, { logger });
  return logger as unknown as { warn: jest.Mock; error: jest.Mock };
}

afterEach(() => {
  delete process.env.CSAM_HASH_URL;
  delete process.env.CSAM_HASH_KEY;
  jest.restoreAllMocks();
});

describe('with no list configured', () => {
  it('nothing is sent anywhere, and nothing matches', async () => {
    const spy = jest.spyOn(global, 'fetch');
    const svc = service();

    await expect(svc.check(bytes)).resolves.toEqual({
      match: false,
      detail: null,
    });
    expect(spy).not.toHaveBeenCalled();
  });

  it('a URL without a key is not a configured list', async () => {
    process.env.CSAM_HASH_URL = 'https://hashes.example/check';
    const spy = jest.spyOn(global, 'fetch');
    const svc = service();

    await expect(svc.check(bytes)).resolves.toEqual({
      match: false,
      detail: null,
    });
    expect(spy).not.toHaveBeenCalled();
  });
});

describe('with a list configured', () => {
  let fetchMock: jest.SpyInstance;

  const configured = () => {
    process.env.CSAM_HASH_URL = 'https://hashes.example/check';
    process.env.CSAM_HASH_KEY = 'list-key';
    return service();
  };

  beforeEach(() => {
    fetchMock = jest.spyOn(global, 'fetch');
  });

  it('the bytes go to the list, with the key, and a match comes back', async () => {
    fetchMock.mockResolvedValue(
      new Response(JSON.stringify({ match: true, list: 'NCMEC' }), {
        status: 200,
      }),
    );
    const svc = configured();

    await expect(svc.check(bytes)).resolves.toEqual({
      match: true,
      detail: 'NCMEC',
    });
    const [url, init] = fetchMock.mock.calls[0] as unknown as [
      string,
      RequestInit,
    ];
    expect(url).toBe('https://hashes.example/check');
    expect(init.method).toBe('POST');
    expect(init.headers).toMatchObject({
      'content-type': 'application/octet-stream',
      authorization: 'Bearer list-key',
    });
    expect(Buffer.from(init.body as Uint8Array).equals(bytes)).toBe(true);
  });

  it('a list that does not know the bytes clears them', async () => {
    fetchMock.mockResolvedValue(
      new Response(JSON.stringify({ match: false }), { status: 200 }),
    );

    await expect(configured().check(bytes)).resolves.toEqual({
      match: false,
      detail: null,
    });
  });

  it('a list that is down holds nobody up: the upload goes on unchecked', async () => {
    fetchMock.mockRejectedValue(new Error('connection refused'));
    const svc = configured();
    const { warn } = quiet(svc);

    await expect(svc.check(bytes)).resolves.toEqual({
      match: false,
      detail: null,
    });
    expect(warn).toHaveBeenCalled();
  });

  it('so does a list that answers with an error', async () => {
    fetchMock.mockResolvedValue(new Response('gone', { status: 500 }));
    const svc = configured();
    quiet(svc);

    await expect(svc.check(bytes)).resolves.toEqual({
      match: false,
      detail: null,
    });
  });
});

describe('screen, on a match', () => {
  it('the machine acts, and the upload is refused as a ban', async () => {
    process.env.CSAM_HASH_URL = 'https://hashes.example/check';
    process.env.CSAM_HASH_KEY = 'list-key';
    jest.spyOn(global, 'fetch').mockResolvedValue(
      new Response(JSON.stringify({ match: true, list: 'IWF' }), {
        status: 200,
      }),
    );
    const autoAct = jest.fn().mockResolvedValue({ decided: true });
    const svc = service({ autoAct });

    await expect(svc.screen('uploader', bytes)).rejects.toMatchObject({
      status: 403,
    });
    const [asked] = autoAct.mock.calls[0] as [
      { subjectId: string; kind: string; rule: string; note: string },
    ];
    expect(asked).toMatchObject({
      subjectId: 'uploader',
      kind: 'BAN',
      rule: 'CHILD_SAFETY',
    });
    expect(asked.note).toContain('IWF');
  });

  it('a failed record still refuses the upload', async () => {
    process.env.CSAM_HASH_URL = 'https://hashes.example/check';
    process.env.CSAM_HASH_KEY = 'list-key';
    jest
      .spyOn(global, 'fetch')
      .mockResolvedValue(
        new Response(JSON.stringify({ match: true }), { status: 200 }),
      );
    const autoAct = jest.fn().mockRejectedValue(new Error('database down'));
    const svc = service({ autoAct });
    quiet(svc);

    await expect(svc.screen('uploader', bytes)).rejects.toMatchObject({
      status: 403,
    });
  });

  it('no match, no case, no refusal', async () => {
    jest
      .spyOn(global, 'fetch')
      .mockResolvedValue(
        new Response(JSON.stringify({ match: false }), { status: 200 }),
      );
    const autoAct = jest.fn();
    process.env.CSAM_HASH_URL = 'https://hashes.example/check';
    process.env.CSAM_HASH_KEY = 'list-key';
    const svc = service({ autoAct });

    await expect(svc.screen('uploader', bytes)).resolves.toBeUndefined();
    expect(autoAct).not.toHaveBeenCalled();
  });
});
