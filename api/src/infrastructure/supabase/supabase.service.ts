/* eslint-disable @typescript-eslint/no-unsafe-assignment */
import { Injectable, Logger } from '@nestjs/common';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

/**
 * Row shapes returned by the untyped supabase-js client. Declared locally
 * rather than generated, so the client's `any` results stop leaking out of
 * these methods into callers. The index signature keeps columns not listed
 * here reachable without widening the whole result back to `any`.
 */
export interface ProfileRow {
  user_id: string;
  display_name?: string | null;
  avatar_url?: string | null;
  cover_url?: string | null;
  bio?: string | null;
  location?: string | null;
  website?: string | null;
  created_at?: string | null;
  updated_at?: string | null;
}

@Injectable()
export class SupabaseService {
  private readonly logger = new Logger(SupabaseService.name);
  private readonly client: SupabaseClient;
  private readonly bucketName: string;

  /**
   * Where view-once attachments go. Not public: nothing in it has an address
   * anybody can keep, only links this API signs for a few minutes.
   */
  private readonly privateBucketName: string;
  private privateBucketReady: Promise<void> | null = null;
  private readonly avatarFolder: string;
  private readonly coverFolder: string;

  constructor() {
    const url = process.env.SUPABASE_URL;
    const key = process.env.SUPABASE_SERVICE_ROLE_KEY; // service role for server
    this.bucketName = process.env.SUPABASE_BUCKET_NAME || 'kyron-media';
    this.privateBucketName =
      process.env.SUPABASE_PRIVATE_BUCKET_NAME || 'kyron-private';
    this.avatarFolder = process.env.SUPABASE_AVATAR_FOLDER || 'avatars';
    this.coverFolder = process.env.SUPABASE_COVER_FOLDER || 'covers';

    if (!url || !key) {
      this.logger.error('SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY missing');
      throw new Error('Supabase config missing');
    }

    this.client = createClient(url, key, {
      // server-side; do not pass fetch override
    });
  }

  // ---------------------------
  // Storage helpers
  // ---------------------------
  /** Upload a Buffer (or Readable) to the bucket/folder and return { publicUrl, path } */
  async uploadFile(
    folder: string,
    filename: string,
    fileBuf: Buffer,
    contentType?: string,
  ) {
    return this.uploadToPath(`${folder}/${filename}`, fileBuf, contentType);
  }

  /**
   * The same, addressed by the whole path.
   *
   * What the re-encode queue needs: it holds the path a clip was stored at and
   * writes the smaller version back over it, rather than reassembling a folder
   * and a filename it never split.
   */
  async uploadToPath(path: string, fileBuf: Buffer, contentType?: string) {
    const { error } = await this.client.storage
      .from(this.bucketName)
      .upload(path, fileBuf, {
        contentType,
        upsert: true,
      });

    if (error) {
      this.logger.error('Supabase upload error', error);
      throw new Error(`Supabase upload failed: ${error.message}`);
    }

    const { data: urlData } = this.client.storage
      .from(this.bucketName)
      .getPublicUrl(path);

    return {
      publicUrl: urlData?.publicUrl ?? null,
      path,
    };
  }

  /**
   * The address an object in the public bucket is served from.
   *
   * The worker knows the path it wrote a poster to; the Media table holds
   * URLs. This is the bridge between the two, the same shape every upload
   * answer is built from.
   */
  publicUrl(path: string): string | null {
    const { data } = this.client.storage
      .from(this.bucketName)
      .getPublicUrl(path);
    return data?.publicUrl ?? null;
  }

  /**
   * Read a stored object back as a Buffer.
   *
   * The re-encode queue needs the clip it is working on, and it runs long
   * after the request that uploaded it -- possibly in a process that started
   * after it. Storage is the only place those bytes still are.
   */
  async downloadFile(path: string): Promise<Buffer> {
    const { data, error } = await this.client.storage
      .from(this.bucketName)
      .download(path);

    if (error || !data) {
      throw new Error(
        `Supabase download failed for ${path}: ${error?.message ?? 'no body'}`,
      );
    }
    return Buffer.from(await data.arrayBuffer());
  }

  /** Generate a signed URL (useful if your bucket is private). Expires seconds default 3600 */
  async createSignedUrl(path: string, expiresInSeconds = 3600) {
    const { data, error } = await this.client.storage
      .from(this.bucketName)
      .createSignedUrl(path, expiresInSeconds);

    if (error) {
      this.logger.error('createSignedUrl error', error);
      throw error;
    }
    return data.signedUrl;
  }

  /** Return public URL for path */
  getPublicUrl(path: string) {
    const { data } = this.client.storage
      .from(this.bucketName)
      .getPublicUrl(path);
    return data?.publicUrl ?? null;
  }

  /** List files in a folder (for default_covers random pick) */
  async listFiles(folder: string, opts?: { limit?: number; offset?: number }) {
    const { data, error } = await this.client.storage
      .from(this.bucketName)
      .list(folder, opts);
    if (error) {
      this.logger.error('Supabase list error', error);
      throw error;
    }
    return data ?? [];
  }

  /** Pick a random file under covers/default_covers and return public URL or null */
  async getRandomDefaultCover(): Promise<string | null> {
    const folder = `${this.coverFolder}/default_covers`;
    const files = await this.listFiles(folder, { limit: 1000 });
    if (!files || files.length === 0) return null;
    const file = files[Math.floor(Math.random() * files.length)];
    const path = `${folder}/${file.name}`;
    return this.getPublicUrl(path);
  }

  // ---------------------------
  // Table helpers (Supabase Postgres)
  // Use the Supabase client to operate on Supabase-managed tables.
  // ---------------------------
  async upsertProfileRow(profileRow: Record<string, any>) {
    const { data, error } = await this.client
      .from('user_profiles')
      .upsert(profileRow, { onConflict: 'user_id' });
    if (error) {
      this.logger.error('upsertProfileRow error', error);
      throw error;
    }
    return data;
  }

  /**
   * Whether the public mirror tables this API writes to actually exist.
   *
   * They live in the Supabase project rather than in Prisma's schema, so no
   * migration in this repository can guarantee them and nothing fails until a
   * write is attempted. When they were absent, every profile save answered 500
   * and the only way to find out was to query PostgREST by hand.
   */
  async mirrorTablesPresent(): Promise<boolean> {
    const results = await Promise.all(
      ['user_profiles', 'interests', 'user_interests'].map(async (table) => {
        const { error } = await this.client.from(table).select('*').limit(1);
        if (!error) return true;
        // PGRST205 is "table not in the schema cache" -- it does not exist.
        if (error.code === 'PGRST205') return false;
        // Anything else -- a bad key, a network failure -- means the check
        // learned nothing. Throwing lets the caller report that honestly;
        // returning true here reported the tables as present on the strength
        // of a request that never reached the schema.
        throw error;
      }),
    );
    return results.every(Boolean);
  }

  async getProfileRow(userId: string): Promise<ProfileRow | null> {
    const { data, error } = await this.client
      .from('user_profiles')
      .select('*')
      .eq('user_id', userId)
      .limit(1)
      .maybeSingle();
    if (error) {
      this.logger.error('getProfileRow error', error);
      throw error;
    }
    return data as ProfileRow | null;
  }

  async replaceUserInterests(userId: string, interestIds: string[]) {
    // Delete existing
    const { error: delErr } = await this.client
      .from('user_interests')
      .delete()
      .eq('user_id', userId);
    if (delErr) {
      this.logger.error('replaceUserInterests delete error', delErr);
      throw delErr;
    }
    if (interestIds.length === 0) return;
    const rows = interestIds.map((id) => ({
      id: this._uuid(),
      user_id: userId,
      interest_id: id,
    }));
    const { error } = await this.client.from('user_interests').insert(rows);
    if (error) {
      this.logger.error('replaceUserInterests insert error', error);
      throw error;
    }
  }

  // Small helper for uuidv4 to avoid adding uuid here
  private _uuid() {
    // simple fallback uuid generator (v4)
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(
      /[xy]/g,
      function (c) {
        const r = (Math.random() * 16) | 0;
        const v = c === 'x' ? r : (r & 0x3) | 0x8;
        return v.toString(16);
      },
    );
  }

  // Expose raw client if you ever need it
  getClient() {
    return this.client;
  }

  /**
   * Removes the sign-in itself, so the email and the Google account it was
   * made with can no longer reach it.
   *
   * An account Supabase no longer has counts as removed: deleting is retried
   * when the rest of the work fails, and a second attempt must not fail on
   * the half the first one finished.
   */
  async deleteAuthUser(id: string): Promise<void> {
    const { error } = await this.client.auth.admin.deleteUser(id);
    if (!error) return;
    if (error.status === 404 || /not found/i.test(error.message)) return;
    throw new Error(`Supabase could not delete the sign-in: ${error.message}`);
  }

  /**
   * Every object in a folder whose name starts with [prefix], as full paths.
   *
   * Uploads are named `<userId>_...` in a flat folder, so this is how one
   * person's files are found. The prefix is checked again here rather than
   * trusted to the storage API's search, which matches more loosely.
   */
  async listByPrefix(folder: string, prefix: string): Promise<string[]> {
    const pageSize = 1000;
    const found: string[] = [];
    for (let offset = 0; ; offset += pageSize) {
      const { data, error } = await this.client.storage
        .from(this.bucketName)
        .list(folder, { search: prefix, limit: pageSize, offset });
      if (error) {
        throw new Error(`Supabase list failed in ${folder}: ${error.message}`);
      }
      const page = (data ?? []) as Array<{ name: string }>;
      for (const file of page) {
        if (file.name.startsWith(prefix)) found.push(`${folder}/${file.name}`);
      }
      if (page.length < pageSize) return found;
    }
  }

  /** Deletes objects by path, a batch at a time. */
  async removeFiles(paths: readonly string[]): Promise<void> {
    const batch = 100;
    for (let i = 0; i < paths.length; i += batch) {
      const { error } = await this.client.storage
        .from(this.bucketName)
        .remove(paths.slice(i, i + batch));
      if (error) {
        throw new Error(`Supabase remove failed: ${error.message}`);
      }
    }
  }

  // ---------------------------
  // The private bucket
  // ---------------------------

  /**
   * Makes the private bucket the first time it is needed, and refuses to
   * use one that is public.
   *
   * Made here rather than by hand in the dashboard so a new project works
   * without a setup step anybody could forget. The check matters more than
   * the making: a view-once photo in a public bucket has a lasting address,
   * which is exactly what view-once promises it does not.
   */
  private ensurePrivateBucket(): Promise<void> {
    this.privateBucketReady ??= (async () => {
      const name = this.privateBucketName;
      const found = await this.client.storage.getBucket(name);
      if (found.data) {
        if (found.data.public) {
          throw new Error(
            `Storage bucket ${name} is public; view-once attachments need a private one.`,
          );
        }
        return;
      }
      const made = await this.client.storage.createBucket(name, {
        public: false,
      });
      if (made.error && !/already exists/i.test(made.error.message)) {
        throw new Error(
          `Could not create bucket ${name}: ${made.error.message}`,
        );
      }
    })().catch((error: unknown) => {
      // Asked again next time rather than failing for ever.
      this.privateBucketReady = null;
      throw error;
    });
    return this.privateBucketReady;
  }

  /** Stores [fileBuf] at [path] in the private bucket. No address comes back. */
  async uploadPrivate(
    path: string,
    fileBuf: Buffer,
    contentType?: string,
  ): Promise<void> {
    await this.ensurePrivateBucket();
    const { error } = await this.client.storage
      .from(this.privateBucketName)
      .upload(path, fileBuf, { contentType, upsert: false });
    if (error) {
      throw new Error(`Supabase private upload failed: ${error.message}`);
    }
  }

  /** A link to a private object that stops working after [seconds]. */
  async signPrivate(path: string, seconds: number): Promise<string> {
    await this.ensurePrivateBucket();
    const { data, error } = await this.client.storage
      .from(this.privateBucketName)
      .createSignedUrl(path, seconds);
    if (error || !data?.signedUrl) {
      throw new Error(
        `Supabase could not sign ${path}: ${error?.message ?? 'no link'}`,
      );
    }
    return data.signedUrl;
  }

  /**
   * Links to several private objects at once, each stopping after
   * [seconds]: one round trip for a page of messages rather than one per
   * picture. A path that could not be signed is left out of the answer, so
   * one missing file costs its own picture, not the page.
   */
  async signPrivateMany(
    paths: readonly string[],
    seconds: number,
  ): Promise<Map<string, string>> {
    const signed = new Map<string, string>();
    if (paths.length === 0) return signed;
    await this.ensurePrivateBucket();
    const { data, error } = await this.client.storage
      .from(this.privateBucketName)
      .createSignedUrls([...new Set(paths)], seconds);
    if (error) {
      throw new Error(`Supabase could not sign links: ${error.message}`);
    }
    for (const row of data ?? []) {
      if (row.path && row.signedUrl && !row.error) {
        signed.set(row.path, row.signedUrl);
      }
    }
    return signed;
  }

  /**
   * Read a private object back as a Buffer.
   *
   * A clip uploaded in chunks is held there, one object per chunk, until the
   * last one lands and the whole is assembled for the public bucket.
   */
  async downloadPrivate(path: string): Promise<Buffer> {
    const { data, error } = await this.client.storage
      .from(this.privateBucketName)
      .download(path);

    if (error || !data) {
      throw new Error(
        `Supabase private download failed for ${path}: ${error?.message ?? 'no body'}`,
      );
    }
    return Buffer.from(await data.arrayBuffer());
  }

  /** Deletes private objects. Ones already gone are not an error. */
  async removePrivate(paths: readonly string[]): Promise<void> {
    if (paths.length === 0) return;
    await this.ensurePrivateBucket();
    const batch = 100;
    for (let i = 0; i < paths.length; i += batch) {
      const { error } = await this.client.storage
        .from(this.privateBucketName)
        .remove(paths.slice(i, i + batch));
      if (error) {
        throw new Error(`Supabase private remove failed: ${error.message}`);
      }
    }
  }

  /** Every private object in [folder] whose name starts with [prefix]. */
  async listPrivateByPrefix(folder: string, prefix: string): Promise<string[]> {
    await this.ensurePrivateBucket();
    const pageSize = 1000;
    const found: string[] = [];
    for (let offset = 0; ; offset += pageSize) {
      const { data, error } = await this.client.storage
        .from(this.privateBucketName)
        .list(folder, { search: prefix, limit: pageSize, offset });
      if (error) {
        throw new Error(`Supabase private list failed: ${error.message}`);
      }
      const page = (data ?? []) as Array<{ name: string }>;
      for (const file of page) {
        if (file.name.startsWith(prefix)) found.push(`${folder}/${file.name}`);
      }
      if (page.length < pageSize) return found;
    }
  }

  getAvatarFolder() {
    return this.avatarFolder;
  }

  getCoverFolder() {
    return this.coverFolder;
  }

  getBucketName() {
    return this.bucketName;
  }
}
