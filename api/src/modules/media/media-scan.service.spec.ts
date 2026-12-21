import { ReportReason } from '@prisma/client';
import { MediaScanService } from './media-scan.service';

/**
 * The classifiers behind doubles: none configured, both configured, one
 * down. What the answers do to the content is enforcement's and the
 * worker's; their own specs hold those.
 */

const bytes = Buffer.from('a picture, as far as this test is concerned');

/** A service whose logging does not clutter the output. */
function quiet(svc: MediaScanService): void {
  const logger = { log: jest.fn(), warn: jest.fn(), error: jest.fn() };
  Object.assign(svc as unknown as Record<string, unknown>, { logger });
}

afterEach(() => {
  delete process.env.MEDIA_SCAN_URL;
  delete process.env.MEDIA_SCAN_KEY;
  delete process.env.TEXT_SCAN_URL;
  delete process.env.TEXT_SCAN_KEY;
  jest.restoreAllMocks();
});

describe('with no classifiers configured', () => {
  it('nothing is sent anywhere, and nothing is found', async () => {
    const spy = jest.spyOn(global, 'fetch');
    const svc = new MediaScanService();
    quiet(svc);

    await expect(svc.checkImage(bytes)).resolves.toBeNull();
    await expect(svc.checkText('some words')).resolves.toBeNull();
    expect(spy).not.toHaveBeenCalled();
    expect(svc.imageAvailable).toBe(false);
    expect(svc.textAvailable).toBe(false);
  });

  it('an empty text asks nothing even when a classifier is there', async () => {
    process.env.TEXT_SCAN_URL = 'https://words.example/check';
    const spy = jest.spyOn(global, 'fetch');
    const svc = new MediaScanService();
    quiet(svc);

    await expect(svc.checkText('   ')).resolves.toBeNull();
    expect(spy).not.toHaveBeenCalled();
  });
});

describe('with classifiers configured', () => {
  let fetchMock: jest.SpyInstance;

  const configured = () => {
    process.env.MEDIA_SCAN_URL = 'https://images.example/check';
    process.env.MEDIA_SCAN_KEY = 'image-key';
    process.env.TEXT_SCAN_URL = 'https://words.example/check';
    process.env.TEXT_SCAN_KEY = 'text-key';
    const svc = new MediaScanService();
    quiet(svc);
    return svc;
  };

  beforeEach(() => {
    fetchMock = jest.spyOn(global, 'fetch');
  });

  it('the bytes go to the image classifier, and its answer comes back', async () => {
    fetchMock.mockResolvedValue(
      new Response(
        JSON.stringify({ flag: true, confidence: 0.97, category: 'sexual' }),
        { status: 200 },
      ),
    );

    await expect(configured().checkImage(bytes)).resolves.toEqual({
      flag: true,
      confidence: 0.97,
      category: 'sexual',
    });
    const [url, init] = fetchMock.mock.calls[0] as unknown as [
      string,
      RequestInit,
    ];
    expect(url).toBe('https://images.example/check');
    expect(init.method).toBe('POST');
    expect(init.headers).toMatchObject({
      'content-type': 'application/octet-stream',
      authorization: 'Bearer image-key',
    });
  });

  it('the words go to the text classifier as plain text', async () => {
    fetchMock.mockResolvedValue(
      new Response(
        JSON.stringify({ flag: false, confidence: 0.1, category: 'ok' }),
        { status: 200 },
      ),
    );

    await expect(configured().checkText('hello')).resolves.toEqual({
      flag: false,
      confidence: 0.1,
      category: 'ok',
    });
    const [url, init] = fetchMock.mock.calls[0] as unknown as [
      string,
      RequestInit,
    ];
    expect(url).toBe('https://words.example/check');
    expect(init.headers).toMatchObject({
      'content-type': 'text/plain',
      authorization: 'Bearer text-key',
    });
  });

  it('an answer that is not a 200 is an error, not a clean bill', async () => {
    // A throw is what makes the queue retry; answering null here would
    // record the scan as done with nothing found.
    fetchMock.mockResolvedValue(new Response('no', { status: 503 }));

    await expect(configured().checkImage(bytes)).rejects.toThrow('503');
  });

  it('a classifier that cannot be reached is an error too', async () => {
    fetchMock.mockRejectedValue(new Error('socket hung up'));

    await expect(configured().checkImage(bytes)).rejects.toThrow(
      'could not be asked',
    );
  });

  it('a malformed answer reads as nothing found, not as an error', async () => {
    // Parsed defensively: a vendor that changes its shape must not start
    // retrying every scan forever.
    fetchMock.mockResolvedValue(
      new Response(JSON.stringify({ nope: true }), { status: 200 }),
    );

    await expect(configured().checkImage(bytes)).resolves.toEqual({
      flag: false,
      confidence: 0,
      category: '',
    });
  });
});

describe('ruleFor', () => {
  it.each([
    ['sexual', ReportReason.SEXUAL_CONTENT],
    ['Nudity', ReportReason.SEXUAL_CONTENT],
    ['porn', ReportReason.SEXUAL_CONTENT],
    ['violence', ReportReason.VIOLENCE],
    ['gore', ReportReason.VIOLENCE],
    ['weapon', ReportReason.VIOLENCE],
    ['hate', ReportReason.HATE],
  ])('%s maps to a rule the machine may judge', (category, rule) => {
    expect(MediaScanService.ruleFor(category)).toBe(rule);
  });

  it('a word the map does not know is not one the machine may judge', () => {
    expect(MediaScanService.ruleFor('self-harm')).toBeNull();
    expect(MediaScanService.ruleFor('')).toBeNull();
  });
});

describe('thresholds', () => {
  it('removal needs more certainty than a hold', () => {
    expect(MediaScanService.removeAt).toBeGreaterThan(MediaScanService.holdAt);
  });
});
