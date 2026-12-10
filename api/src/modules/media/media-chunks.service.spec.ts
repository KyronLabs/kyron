import { BadRequestException, HttpException } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { SupabaseService } from '../../infrastructure/supabase/supabase.service';
import { MediaChunksService } from './media-chunks.service';
import { MediaService, UploadedMedia } from './media.service';

const ME = '11111111-1111-1111-1111-111111111111';
const THEM = '22222222-2222-2222-2222-222222222222';
const ID = 'clip-12345678-24000';
const UPLOADED: UploadedMedia = {
  url: 'https://cdn.invalid/post-media/clip.mp4',
  kind: 'VIDEO' as UploadedMedia['kind'],
  width: 1280,
  height: 720,
  thumbnailUrl: null,
  durationMs: 8000,
};

const MB = 1024 * 1024;

/** A clip that takes three chunks: 4 MB, 4 MB, and what is left of 10 MB. */
const TOTAL = 10 * MB;
const CHUNK = 4 * MB;

/** A buffer that sniffs as a JPEG, which is what the composer's still is. */
const poster = (...extra: number[]) =>
  Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), Buffer.from(extra)]);

interface Row {
  id: string;
  userId: string;
  bytesReceived: number;
  totalBytes: number | null;
  updatedAt: Date;
}

/**
 * Fakes the pieces by keeping real state: chunk bytes in a map, rows in a
 * map. The assembly path then runs for real -- bytes written at their
 * offsets come back in offset order -- rather than asserting on a scripted
 * call list that could pass while the order was wrong.
 */
function serviceWith(upload?: (bytes: Buffer) => Promise<UploadedMedia>) {
  const objects = new Map<string, Buffer>();
  const rows = new Map<string, Row>();
  const prisma = {
    mediaUpload: {
      findUnique: jest.fn(({ where: { id } }: { where: { id: string } }) =>
        Promise.resolve(rows.get(id) ?? null),
      ),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) => {
        const id = String(data.id);
        if (rows.has(id)) return Promise.reject(new Error('unique constraint'));
        const row: Row = {
          id,
          userId: String(data.userId),
          bytesReceived: Number(data.bytesReceived ?? 0),
          totalBytes: (data.totalBytes as number | null | undefined) ?? null,
          updatedAt: new Date(),
        };
        rows.set(id, row);
        return Promise.resolve(row);
      }),
      update: jest.fn(
        ({
          where: { id },
          data,
        }: {
          where: { id: string };
          data: { bytesReceived?: number; totalBytes?: number };
        }) => {
          const row = rows.get(id);
          if (row) {
            if (data.bytesReceived !== undefined) {
              row.bytesReceived = data.bytesReceived;
            }
            if (data.totalBytes !== undefined) {
              row.totalBytes = data.totalBytes;
            }
            row.updatedAt = new Date();
          }
          return Promise.resolve(row ?? null);
        },
      ),
      delete: jest.fn(({ where: { id } }: { where: { id: string } }) => {
        rows.delete(id);
        return Promise.resolve({});
      }),
      deleteMany: jest.fn(({ where: { id } }: { where: { id: string } }) => {
        rows.delete(id);
        return Promise.resolve({ count: 1 });
      }),
      findMany: jest.fn(
        ({ where }: { where?: { updatedAt?: { lt?: Date } } }) =>
          Promise.resolve(
            [...rows.values()].filter(
              (row) =>
                !where?.updatedAt?.lt || row.updatedAt < where.updatedAt.lt,
            ),
          ),
      ),
    },
  } as unknown as PrismaService;

  const supabase = {
    uploadPrivate: jest.fn((path: string, bytes: Buffer) => {
      objects.set(path, Buffer.from(bytes));
      return Promise.resolve();
    }),
    downloadPrivate: jest.fn((path: string) => {
      const bytes = objects.get(path);
      return bytes
        ? Promise.resolve(Buffer.from(bytes))
        : Promise.reject(new Error(`no object at ${path}`));
    }),
    removePrivate: jest.fn((paths: readonly string[]) => {
      for (const path of paths) objects.delete(path);
      return Promise.resolve();
    }),
    listPrivateByPrefix: jest.fn((_folder: string, prefix: string) =>
      Promise.resolve(
        [...objects.keys()].filter((path) => path.includes(`/${prefix}`)),
      ),
    ),
  } as unknown as SupabaseService;

  const uploadMock = jest.fn(upload ?? (() => Promise.resolve(UPLOADED)));
  const media = { upload: uploadMock } as unknown as MediaService;
  const service = new MediaChunksService(prisma, supabase, media);
  return { service, objects, rows, uploadMock, supabase };
}

describe('MediaChunksService', () => {
  it('answers zero for an upload it has never heard of', async () => {
    const { service } = serviceWith();
    await expect(service.offsetFor(ME, ID)).resolves.toBe(0);
  });

  it('holds a chunk at its offset and answers with where the next one goes', async () => {
    const { service, objects, rows } = serviceWith();
    const answer = await service.putChunk(
      ME,
      ID,
      0,
      TOTAL,
      Buffer.alloc(CHUNK),
    );

    expect(answer).toEqual({ received: 4 * MB });
    expect(objects.get(`chunk/${ID}/0`)).toHaveLength(4 * MB);
    expect(rows.get(ID)?.totalBytes).toBe(TOTAL);
  });

  it('tells a chunk at the wrong offset where the truth is, with a 409', async () => {
    const { service } = serviceWith();
    await service.putChunk(ME, ID, 0, TOTAL, Buffer.alloc(CHUNK));

    const error = await service
      .putChunk(ME, ID, 0, TOTAL, Buffer.alloc(CHUNK))
      .catch((e: unknown) => e);
    expect(error).toBeInstanceOf(HttpException);
    expect((error as HttpException).getStatus()).toBe(409);
    expect(
      ((error as HttpException).getResponse() as { received: number }).received,
    ).toBe(4 * MB);
  });

  it('refuses an upload that declares itself over the ceiling before a byte arrives', async () => {
    const { service, rows, objects } = serviceWith();
    await expect(
      service.putChunk(ME, ID, 0, 30 * MB, Buffer.alloc(CHUNK)),
    ).rejects.toMatchObject({ status: 413 });
    expect(rows.size).toBe(0);
    expect(objects.size).toBe(0);
  });

  it('refuses more bytes than the upload declared', async () => {
    const { service } = serviceWith();
    await service.putChunk(ME, ID, 0, TOTAL, Buffer.alloc(CHUNK));
    await expect(
      service.putChunk(ME, ID, 8 * MB, TOTAL, Buffer.alloc(8 * MB)),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('never lets one account continue the upload of another', async () => {
    const { service, rows } = serviceWith();
    await service.putChunk(ME, ID, 0, TOTAL, Buffer.alloc(CHUNK));

    await expect(
      service.putChunk(THEM, ID, CHUNK, TOTAL, Buffer.alloc(CHUNK)),
    ).resolves.toEqual({ received: 0 });
    expect(rows.get(ID)?.bytesReceived).toBe(CHUNK);
  });

  it('assembles the clip in offset order when the last chunk lands, and sweeps the pieces', async () => {
    const first = Buffer.alloc(CHUNK, 1);
    const second = Buffer.alloc(CHUNK, 2);
    const last = Buffer.alloc(TOTAL - 2 * CHUNK, 3);
    const upload = jest.fn((_userId: string, bytes: Buffer) => {
      expect(Buffer.compare(bytes, Buffer.concat([first, second, last]))).toBe(
        0,
      );
      return Promise.resolve(UPLOADED);
    });
    const { service, objects, rows } = serviceWith(
      upload as unknown as (bytes: Buffer) => Promise<UploadedMedia>,
    );

    await service.putChunk(ME, ID, 0, TOTAL, first);
    await service.putChunk(ME, ID, CHUNK, TOTAL, second);
    const answer = await service.putChunk(ME, ID, 2 * CHUNK, TOTAL, last);

    expect(answer.media).toEqual(UPLOADED);
    expect(answer.received).toBe(TOTAL);
    expect(objects.size).toBe(0);
    expect(rows.size).toBe(0);
  });

  it('hands the still the composer made to the upload, and no chunks survive either', async () => {
    const { service, uploadMock, objects } = serviceWith();
    await service.storePoster(ME, ID, poster(1, 2, 3));
    await service.putChunk(ME, ID, 0, 1024, Buffer.alloc(1024));

    expect(uploadMock).toHaveBeenCalledWith(
      ME,
      expect.any(Buffer),
      undefined,
      {},
      expect.anything(),
    );
    expect(objects.size).toBe(0);
  });

  it('refuses a still that is not a picture', async () => {
    const { service, objects } = serviceWith();
    await expect(
      service.storePoster(ME, ID, Buffer.from('<html>not a picture</html>')),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(objects.size).toBe(0);
  });

  it('finishes an upload whose bytes are all held, when asked with nothing more to send', async () => {
    // The first attempt to store the finished clip fails -- storage blipped,
    // say -- so the row keeps its offset and its bytes.
    let calls = 0;
    const upload = jest.fn((): Promise<UploadedMedia> => {
      calls += 1;
      if (calls === 1) return Promise.reject(new Error('storage down'));
      return Promise.resolve(UPLOADED);
    });
    const { service } = serviceWith(upload);

    const first = await service
      .putChunk(ME, ID, 0, 1024, Buffer.alloc(1024))
      .catch((e: unknown) => e);
    expect(first).toBeInstanceOf(Error);

    // The client asks again with the offset it was last acknowledged at and
    // nothing more to send, and the upload finishes this time.
    const answer = await service.putChunk(ME, ID, 1024, 1024, Buffer.alloc(0));
    expect(answer.media).toEqual(UPLOADED);
  });

  it('sweeps the chunks of uploads abandoned for a day, and nothing fresher', async () => {
    const { service, objects, rows } = serviceWith();
    await service.putChunk(ME, ID, 0, TOTAL, Buffer.alloc(1024));
    await service.putChunk(
      ME,
      'clip-87654321-9999',
      0,
      TOTAL,
      Buffer.alloc(1024),
    );

    rows.get(ID)!.updatedAt = new Date(Date.now() - 25 * 60 * 60 * 1000);

    await service.sweep();

    expect(rows.has(ID)).toBe(false);
    expect(rows.has('clip-87654321-9999')).toBe(true);
    expect([...objects.keys()].every((path) => path.includes('87654321'))).toBe(
      true,
    );
  });
});
