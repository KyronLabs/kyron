/* eslint-disable @typescript-eslint/no-unsafe-assignment */

/* eslint-disable @typescript-eslint/no-unsafe-member-access */

import {
  Injectable,
  Logger,
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import { SupabaseService } from '../../infrastructure/supabase/supabase.service';
import { MediaHashService } from '../media/media-hash.service';
import { MediaService } from '../media/media.service';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { DeliveryService } from '../push/delivery.service';
import { AccountStatus } from '@prisma/client';
import {
  HANDLE_PROBLEMS,
  type HandleProblem,
  handleProblem,
  normaliseHandle,
} from '../../common/handles';
import { say } from '../push/push-text';

@Injectable()
export class ProfileService {
  private readonly logger = new Logger(ProfileService.name);

  /**
   * Whether a path segment is an account id rather than a handle.
   *
   * Handles are validated on the way in and cannot take this shape, so there
   * is nothing for the two to collide over.
   */
  static isUuid(value: string): boolean {
    return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
      value,
    );
  }

  constructor(
    private readonly supabase: SupabaseService,
    private readonly prisma: PrismaService,
    private readonly delivery: DeliveryService,
    private readonly hashes: MediaHashService,
  ) {}

  // ==========================================
  // PHASE 1: GET /profile/me (SINGLE SOURCE OF TRUTH)
  // Reads from Prisma (authoritative) + Supabase (supplemental)
  // ==========================================
  async getMe(userId: string) {
    const [user, prismaProfile, followers, following, posts] =
      await Promise.all([
        this.prisma.user.findUnique({
          where: { id: userId },
          select: {
            id: true,
            // The profile screen leads with a display name. Without it the
            // client had nothing to show but the handle, so every profile
            // read "@name" twice over.
            name: true,
            username: true,
            did: true,
            // So the app knows to offer the moderation queue. Only ever
            // read back by the account itself: /profile/:username does not
            // say who is on the team.
            role: true,
            verifiedAt: true,
            // When this account joined. The profile card shows it, and the
            // member ordinal below is counted against it.
            createdAt: true,
          },
        }),

        this.prisma.userProfile.findUnique({
          where: { userId },
          select: this.ownProfileShape,
        }),

        this.prisma.follow.count({
          where: { followingId: userId },
        }),

        this.prisma.follow.count({
          where: { followerId: userId },
        }),

        this.prisma.post.count({
          where: { authorId: userId, deletedAt: null },
        }),
      ]);

    if (!user) throw new NotFoundException('User not found');

    // Where this account falls in the order people joined: 1 for whoever has
    // been here longest. The profile card says "member number N". One count
    // over the users table, only on /profile/me -- the card is your own, and
    // /profile/:username stays one query lighter on the hot path.
    const memberNumber = await this.prisma.user.count({
      where: { createdAt: { lte: user.createdAt } },
    });

    // If Prisma profile is missing, try to sync from Supabase
    if (!prismaProfile) {
      this.logger.warn(
        `User ${userId} missing Prisma profile, attempting Supabase sync`,
      );
      await this.syncProfileFromSupabase(userId);

      // Retry after sync
      const syncedProfile = await this.prisma.userProfile.findUnique({
        where: { userId },
        select: this.ownProfileShape,
      });

      return {
        user: { ...user, verified: !!user.verifiedAt },
        profile: syncedProfile ?? this.emptyOwnProfile,
        stats: { followers, following, posts, memberNumber },
      };
    }

    return {
      user: { ...user, verified: !!user.verifiedAt },
      profile: prismaProfile,
      stats: { followers, following, posts, memberNumber },
    };
  }

  /**
   * The profile columns both profile endpoints return.
   *
   * Named once so /profile/me and /profile/:username cannot drift apart: they
   * previously selected different sets, and the client had to guess which
   * fields a given response would carry.
   */
  private readonly profileShape = {
    avatarUrl: true,
    coverUrl: true,
    bio: true,
    location: true,
    country: true,
    website: true,
  } as const;

  private readonly emptyProfile = {
    avatarUrl: null,
    coverUrl: null,
    bio: null,
    location: null,
    country: null,
    website: null,
  };

  /**
   * What /profile/me adds on top of the public shape: the account's own date
   * of birth, so the app knows whether the field is already recorded and
   * locked. It is personal data, and /profile/:username never carries it.
   */
  private readonly ownProfileShape = {
    ...this.profileShape,
    dateOfBirth: true,
  } as const;

  private readonly emptyOwnProfile = {
    ...this.emptyProfile,
    dateOfBirth: null,
  };

  // ==========================================
  // DUAL-WRITE: Sync profile from Supabase to Prisma (Recovery)
  // ==========================================
  private async syncProfileFromSupabase(userId: string) {
    try {
      const supabaseProfile = await this.supabase.getProfileRow(userId);

      if (supabaseProfile) {
        await this.prisma.userProfile.upsert({
          where: { userId },
          update: {
            avatarUrl: supabaseProfile.avatar_url,
            coverUrl: supabaseProfile.cover_url,
            bio: supabaseProfile.bio,
            location: supabaseProfile.location,
            website: supabaseProfile.website,
          },
          create: {
            userId,
            avatarUrl: supabaseProfile.avatar_url,
            coverUrl: supabaseProfile.cover_url,
            bio: supabaseProfile.bio,
            location: supabaseProfile.location,
            website: supabaseProfile.website,
          },
        });

        this.logger.log(`✅ Synced profile from Supabase for user ${userId}`);
      }
    } catch (error) {
      this.logger.error(
        `Failed to sync from Supabase for user ${userId}:`,
        error,
      );
    }
  }

  // ==========================================
  // PHASE 2: FOLLOW SYSTEM (Prisma only)
  // ==========================================
  async follow(userId: string, targetId: string) {
    if (userId === targetId) {
      throw new BadRequestException('Cannot follow yourself');
    }
    // Including a deleted account, which keeps an empty row under its id.
    const target = await this.prisma.user.findFirst({
      where: { id: targetId, deletedAt: null },
      select: { id: true },
    });
    if (!target) throw new NotFoundException('That account does not exist.');

    await this.prisma.follow.upsert({
      where: {
        followerId_followingId: {
          followerId: userId,
          followingId: targetId,
        },
      },
      update: {},
      create: {
        followerId: userId,
        followingId: targetId,
      },
    });

    // Named, with their picture (ActivityPushService); a tap opens their
    // profile rather than a list to find it in.
    this.delivery.tellActivity(
      targetId,
      { type: 'notification.new', kind: 'follow', actorId: userId },
      { kind: 'follow', actorId: userId },
    );

    this.logger.log(`User ${userId} followed ${targetId}`);
    return { success: true };
  }

  async unfollow(userId: string, targetId: string) {
    await this.prisma.follow.deleteMany({
      where: {
        followerId: userId,
        followingId: targetId,
      },
    });

    this.logger.log(`User ${userId} unfollowed ${targetId}`);
    return { success: true };
  }

  // ==========================================
  // PHASE 4: PUBLIC PROFILE (Read from Prisma)
  // ==========================================
  async getPublicProfile(handleOrId: string, viewerId?: string) {
    // Either a handle or an id. Not every account has a handle -- one is only
    // set during onboarding -- and without this an account that skipped it was
    // unreachable: every list that offered to open it had nothing to open it
    // by, so the tap did nothing at all.
    const where = ProfileService.isUuid(handleOrId)
      ? { id: handleOrId }
      : { username: handleOrId };

    const user = await this.prisma.user.findUnique({
      where,
      select: {
        id: true,
        name: true,
        username: true,
        did: true,
        status: true,
        verifiedAt: true,
        profile: { select: this.profileShape },
      },
    });

    if (!user) throw new NotFoundException('User not found');
    // Gone for everybody but the team, posts included (FeedService). Said
    // as what it is, rather than "not found", so somebody following a link
    // is not left wondering whether they mistyped it.
    if (user.status === AccountStatus.BANNED) {
      throw new NotFoundException(
        "This account has been banned for breaking Kyron's rules.",
      );
    }

    const [followers, following, posts, isFollowing] = await Promise.all([
      this.prisma.follow.count({
        where: { followingId: user.id },
      }),

      this.prisma.follow.count({
        where: { followerId: user.id },
      }),

      this.prisma.post.count({
        where: { authorId: user.id, deletedAt: null },
      }),

      viewerId
        ? this.prisma.follow
            .findFirst({
              where: {
                followerId: viewerId,
                followingId: user.id,
              },
            })
            .then((f) => !!f)
        : Promise.resolve(false),
    ]);

    return {
      user: {
        // The id is what the client needs to follow, unfollow or ask for this
        // account's posts. Withholding it meant the follow button on a public
        // profile had no target.
        id: user.id,
        name: user.name,
        username: user.username,
        did: user.did,
        verified: !!user.verifiedAt,
      },
      profile: user.profile ?? this.emptyProfile,
      stats: {
        followers,
        following,
        posts,
        isFollowing,
      },
    };
  }

  /**
   * People matching a handle or display name.
   *
   * Case-insensitive contains rather than a prefix: someone searching for
   * "kyron" should find "teamkyron", which a prefix match would miss. The
   * caller is excluded -- your own account is not a search result.
   *
   * An exact handle sorts first: somebody who typed a whole handle has said
   * who they want. It is asked for on its own rather than picked out of the
   * page, because a page is only `limit` long and enough better-followed
   * near-misses would push it off the end. Beyond that, the most-followed
   * people are the ones a short query most likely meant.
   *
   * This comment said that for a long time while the query sorted by Kyron
   * Points -- a number any signed-in account could raise for itself, without
   * limit, through `POST /profile/kp/award`. The top of every search was for
   * sale at no price. Both are gone.
   */
  async searchProfiles(query: string, viewerId: string, limit = 20) {
    const q = query.trim();
    if (q.length < 2) return { items: [] };

    const eligible = {
      id: { not: viewerId },
      deletedAt: null,
      status: { notIn: [AccountStatus.BANNED, AccountStatus.DELETED] },
    };

    const [exact, ranked] = await Promise.all([
      this.prisma.user.findFirst({
        where: {
          ...eligible,
          username: { equals: q, mode: 'insensitive' },
        },
        select: this.summaryShape,
      }),
      this.prisma.user.findMany({
        where: {
          ...eligible,
          OR: [
            { username: { contains: q, mode: 'insensitive' } },
            { name: { contains: q, mode: 'insensitive' } },
          ],
        },
        orderBy: [{ followers: { _count: 'desc' } }, { username: 'asc' }],
        take: limit,
        select: this.summaryShape,
      }),
    ]);

    const users = exact
      ? [exact, ...ranked.filter((user) => user.id !== exact.id)].slice(
          0,
          limit,
        )
      : ranked;

    return {
      items: users.map((user) => ({
        id: user.id,
        name: user.name,
        username: user.username,
        did: user.did,
        avatarUrl: user.profile?.avatarUrl ?? null,
        verified: !!user.verifiedAt,
        bio: user.profile?.bio ?? null,
        followers: user._count.followers,
      })),
    };
  }

  /**
   * The accounts following a user, or the accounts they follow.
   *
   * Paged by the Follow row's own id rather than an offset: a list that is
   * being followed and unfollowed while it is read shifts under an offset, and
   * the reader sees the same person twice or misses one entirely.
   *
   * `isFollowing` is filled from the reader's own follows in one query, so the
   * list can show a working Follow button without a request per row.
   */
  async listFollows(
    userId: string,
    direction: 'followers' | 'following',
    viewerId: string,
    limit = 30,
    cursor?: string,
  ) {
    const user = await this.prisma.user.findFirst({
      where: { id: userId, deletedAt: null },
      select: { id: true },
    });
    if (!user) throw new NotFoundException('That account does not exist.');

    const rows = await this.prisma.follow.findMany({
      where:
        direction === 'followers'
          ? { followingId: userId }
          : { followerId: userId },
      orderBy: { createdAt: 'desc' },
      // One extra, to learn whether there is another page without counting.
      take: limit + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
      select: {
        id: true,
        follower: { select: this.summaryShape },
        following: { select: this.summaryShape },
      },
    });

    const page = rows.slice(0, limit);
    const people = page.map((row) =>
      direction === 'followers' ? row.follower : row.following,
    );

    // Which of these the reader already follows, in one query rather than one
    // per row.
    const followed = await this.prisma.follow.findMany({
      where: {
        followerId: viewerId,
        followingId: { in: people.map((person) => person.id) },
      },
      select: { followingId: true },
    });
    const followedIds = new Set(followed.map((row) => row.followingId));

    return {
      items: people.map((person) => ({
        id: person.id,
        name: person.name,
        username: person.username,
        did: person.did,
        avatarUrl: person.profile?.avatarUrl ?? null,
        verified: !!person.verifiedAt,
        bio: person.profile?.bio ?? null,
        followers: person._count.followers,
        isFollowing: followedIds.has(person.id),
        // Your own row never carries a Follow button.
        isSelf: person.id === viewerId,
      })),
      nextCursor: rows.length > limit ? page[page.length - 1].id : null,
    };
  }

  private readonly summaryShape = {
    id: true,
    name: true,
    username: true,
    did: true,
    verifiedAt: true,
    profile: { select: { avatarUrl: true, bio: true } },
    _count: { select: { followers: true } },
  } as const;

  // ==========================================
  // DUAL-WRITE OPERATIONS
  // These write to BOTH Prisma AND Supabase
  // ==========================================

  /** Named by the server from what the bytes are, never from the upload's
   * own file name, which is the uploader's to choose. */
  private buildFileName(userId: string, prefix: string, extension: string) {
    return `${userId}_${prefix}_${Date.now()}.${extension}`;
  }

  async uploadAvatar(
    userId: string,
    fileBuffer: Buffer,
    originalName: string,
    mimeType?: string,
  ) {
    if (!fileBuffer || fileBuffer.length === 0)
      throw new BadRequestException('Empty file');

    // The same checks an attachment gets: an image by its bytes, a size and
    // pixel ceiling, a type and extension chosen here.
    void originalName;
    const checked = MediaService.checkPicture(fileBuffer);
    mimeType = checked.mimeType;
    await this.hashes.screen(userId, fileBuffer);
    const filename = this.buildFileName(userId, 'avatar', checked.extension);
    const folder = this.supabase.getAvatarFolder();

    // 1. Upload to Supabase Storage (CDN)
    const { publicUrl } = await this.supabase.uploadFile(
      folder,
      filename,
      fileBuffer,
      mimeType,
    );

    // 2. DUAL-WRITE: Update both databases
    await Promise.all([
      // Write to Prisma (source of truth)
      this.prisma.userProfile.upsert({
        where: { userId },
        update: { avatarUrl: publicUrl },
        create: { userId, avatarUrl: publicUrl },
      }),

      // Write to Supabase (fast public reads)
      this.supabase.upsertProfileRow({
        user_id: userId,
        avatar_url: publicUrl,
        updated_at: new Date().toISOString(),
      }),
    ]);

    this.logger.log(`✅ Avatar updated for ${userId} (dual-write)`);
    return publicUrl;
  }

  async uploadCover(
    userId: string,
    fileBuffer: Buffer,
    originalName: string,
    mimeType?: string,
  ) {
    if (!fileBuffer || fileBuffer.length === 0)
      throw new BadRequestException('Empty file');

    // The same checks an attachment gets: an image by its bytes, a size and
    // pixel ceiling, a type and extension chosen here.
    void originalName;
    const checked = MediaService.checkPicture(fileBuffer);
    mimeType = checked.mimeType;
    await this.hashes.screen(userId, fileBuffer);
    const filename = this.buildFileName(userId, 'cover', checked.extension);
    const folder = this.supabase.getCoverFolder();

    // 1. Upload to Supabase Storage (CDN)
    const { publicUrl } = await this.supabase.uploadFile(
      folder,
      filename,
      fileBuffer,
      mimeType,
    );

    // 2. DUAL-WRITE: Update both databases
    await Promise.all([
      // Write to Prisma (source of truth)
      this.prisma.userProfile.upsert({
        where: { userId },
        update: { coverUrl: publicUrl },
        create: { userId, coverUrl: publicUrl },
      }),

      // Write to Supabase (fast public reads)
      this.supabase.upsertProfileRow({
        user_id: userId,
        cover_url: publicUrl,
        updated_at: new Date().toISOString(),
      }),
    ]);

    this.logger.log(`✅ Cover updated for ${userId} (dual-write)`);
    return publicUrl;
  }

  /**
   * Whether renaming [userId] to [name] takes its badge away, and if so
   * records that and tells the account.
   *
   * Only a rename: a name set for the first time, or set to what it already
   * was, keeps the badge. The handle is not checked here because nothing
   * changes a handle once it is set.
   */
  private async badgeLapses(userId: string, name: string): Promise<boolean> {
    const before = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { name: true, verifiedAt: true },
    });
    const was = before?.name?.trim() ?? '';
    if (!before?.verifiedAt || !was || was === name.trim()) return false;

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'verification.lapsed',
        details: { reason: 'renamed', from: was, to: name.trim() },
      },
    });
    this.delivery.tell(
      userId,
      { type: 'moderation.updated' },
      {
        title: 'Kyron',
        body: say('verify_lapsed_rename'),
        data: { type: 'verification' },
      },
    );
    return true;
  }

  /**
   * Whether a handle could be this account's.
   *
   * Taken is checked without regard to case, although every handle is stored
   * lowercase: a row from before that was true must still block its twin.
   */
  async handleAvailability(
    userId: string,
    raw: string,
  ): Promise<{
    handle: string;
    available: boolean;
    reason?: HandleProblem | 'taken';
  }> {
    const handle = normaliseHandle(raw);
    const problem = handleProblem(handle);
    if (problem) return { handle, available: false, reason: problem };
    const holder = await this.prisma.user.findFirst({
      where: {
        username: { equals: handle, mode: 'insensitive' },
        NOT: { id: userId },
      },
      select: { id: true },
    });
    return holder
      ? { handle, available: false, reason: 'taken' }
      : { handle, available: true };
  }

  /**
   * Gives an account with no handle the one it chose.
   *
   * Once only. Accounts made through Google never had one -- Google sends no
   * username -- nor did an email sign-up that left the box empty or asked
   * for one already taken, and until this there was no way to set it
   * afterwards. Changing a handle is a different question (links, mentions,
   * the verified badge) and this does not answer it.
   */
  async chooseHandle(
    userId: string,
    raw: string,
  ): Promise<{ username: string }> {
    const handle = normaliseHandle(raw);
    const problem = handleProblem(handle);
    if (problem) throw new BadRequestException(HANDLE_PROBLEMS[problem]);

    const me = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { username: true },
    });
    if (!me) throw new NotFoundException('User not found');
    if (me.username) {
      if (me.username === handle) return { username: handle };
      throw new ConflictException(
        'This account already has a handle, and handles cannot be changed yet.',
      );
    }

    const { available } = await this.handleAvailability(userId, handle);
    if (!available) throw new ConflictException('That handle is taken.');

    try {
      // Only while it still has none: a sign-in filling one in from its
      // provider at the same moment wins, and this says so.
      const { count } = await this.prisma.user.updateMany({
        where: { id: userId, username: null },
        data: { username: handle },
      });
      if (count === 0) {
        throw new ConflictException('This account already has a handle.');
      }
    } catch (error) {
      // The unique index, when two people ask for one handle at once.
      if ((error as { code?: string }).code === 'P2002') {
        throw new ConflictException('That handle is taken.');
      }
      throw error;
    }

    this.logger.log(`handle chosen by ${userId}`);
    return { username: handle };
  }

  async updateProfile(
    userId: string,
    payload: {
      name?: string;
      bio?: string;
      location?: string;
      country?: string | null;
      website?: string;
      coverUrl?: string;
      interests?: string[];
      dateOfBirth?: string | null;
    },
  ) {
    const { name, bio, location, country, website, coverUrl, interests } =
      payload;

    // A date of birth is what payout eligibility reads, so it is recorded
    // once and never edited: an editable birth date is an editable age, and
    // the withdrawal gate fails closed on an unknown one. Plausible only:
    // a real calendar date in the past, not so far back nobody was born.
    let recordedDateOfBirth: Date | undefined;
    if (payload.dateOfBirth !== undefined) {
      const existing = await this.prisma.userProfile.findUnique({
        where: { userId },
        select: { dateOfBirth: true },
      });
      if (existing?.dateOfBirth) {
        throw new BadRequestException(
          'Your date of birth is already recorded and cannot be changed.',
        );
      }
      if (payload.dateOfBirth !== null) {
        const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(payload.dateOfBirth);
        const parsed = match
          ? new Date(
              Date.UTC(
                Number(match[1]),
                Number(match[2]) - 1,
                Number(match[3]),
              ),
            )
          : null;
        const valid =
          parsed !== null &&
          !Number.isNaN(parsed.getTime()) &&
          parsed.getUTCFullYear() === Number(match![1]) &&
          parsed.getUTCMonth() === Number(match![2]) - 1 &&
          parsed.getUTCDate() === Number(match![3]) &&
          parsed.getTime() <= Date.now() &&
          Number(match![1]) >= 1900;
        if (!valid) {
          throw new BadRequestException(
            'dateOfBirth must be a real calendar date in the past.',
          );
        }
        recordedDateOfBirth = parsed;
      }
    }

    // A verified account that renames itself loses the badge: the badge says
    // somebody checked the account is who its name says, and a new name is
    // a claim nobody has checked. Read before the write, so the old name is
    // still there to compare.
    const lapsed = name !== undefined && (await this.badgeLapses(userId, name));

    // Prisma is the source of truth and must succeed.
    await Promise.all([
      // Update Prisma User (if name changed)
      name !== undefined
        ? this.prisma.user.update({
            where: { id: userId },
            data: {
              name: name ?? null,
              ...(lapsed ? { verifiedAt: null } : {}),
            },
          })
        : Promise.resolve(),

      // Update Prisma Profile. A birth date is claimed conditionally — the
      // update only lands on a profile whose date is still null — so two
      // concurrent saves with different dates cannot both succeed: exactly
      // one wins the claim and the other is refused, whatever order the
      // database applies them in.
      bio !== undefined ||
      location !== undefined ||
      country !== undefined ||
      website !== undefined ||
      coverUrl !== undefined ||
      recordedDateOfBirth !== undefined
        ? recordedDateOfBirth !== undefined
          ? this.claimDateOfBirth(
              userId,
              { bio, location, country, website, coverUrl },
              recordedDateOfBirth,
            )
          : this.prisma.userProfile.upsert({
              where: { userId },
              update: {
                bio: bio ?? undefined,
                location: location ?? undefined,
                // Null is an answer here: it clears the country.
                country,
                website: website ?? undefined,
                coverUrl: coverUrl ?? undefined,
              },
              create: {
                userId,
                bio: bio ?? null,
                location: location ?? null,
                country: country ?? null,
                website: website ?? null,
                coverUrl: coverUrl ?? null,
                dateOfBirth: null,
              },
            })
        : Promise.resolve(),
    ]);

    // The Supabase row mirrors that for public reads. It used to sit in the
    // same Promise.all, so a mirror that could not be written failed the whole
    // request -- and when public.user_profiles did not exist in the project at
    // all, every save answered 500 and "Create your profile" could not be
    // completed by anyone. A mirror is not worth blocking the write it mirrors.
    let mirrored = true;
    try {
      await this.supabase.upsertProfileRow({
        user_id: userId,
        display_name: name ?? undefined,
        bio: bio ?? undefined,
        location: location ?? undefined,
        website: website ?? undefined,
        cover_url: coverUrl ?? undefined,
        updated_at: new Date().toISOString(),
      });
    } catch (error) {
      // Loud, because the consequence is real even though it is not fatal:
      // this row is what other people see, and what a fresh install reads to
      // decide whether onboarding is already done.
      mirrored = false;
      this.logger.error(
        `Saved the profile for ${userId} but could not mirror it to Supabase. ` +
          'Public reads will not see it until this is fixed; if the table is ' +
          'missing, apply the user_profiles migration to the project this API ' +
          'is configured for.',
        error instanceof Error ? error.stack : String(error),
      );
    }

    // Interests live only in Supabase, so a failure here is data loss rather
    // than a stale mirror. It stays fatal, and stays after the writes above so
    // it cannot roll them back.
    if (Array.isArray(interests)) {
      await this.supabase.replaceUserInterests(userId, interests);
    }

    this.logger.log(
      `✅ Profile updated for ${userId}` +
        (mirrored ? ' (dual-write)' : ' (Prisma only -- mirror failed)'),
    );
    return { ok: true, mirrored };
  }

  /**
   * Records a birth date on a profile whose date is still null, atomically:
   * the conditional update claims the row, a create covers the profile that
   * does not exist yet, and a create that loses a race to a concurrent save
   * falls back to claiming the winner's row. Every path either ends with
   * this request's date recorded on a row that had none, or refuses — a
   * recorded date is never overwritten.
   */
  private async claimDateOfBirth(
    userId: string,
    fields: {
      bio?: string;
      location?: string;
      country?: string | null;
      website?: string;
      coverUrl?: string;
    },
    dateOfBirth: Date,
  ): Promise<void> {
    const data = {
      bio: fields.bio ?? undefined,
      location: fields.location ?? undefined,
      country: fields.country,
      website: fields.website ?? undefined,
      coverUrl: fields.coverUrl ?? undefined,
      dateOfBirth,
    };
    // A concurrent save that does not carry a birth date — an avatar upload,
    // an ordinary profile edit — can create or rewrite the row between this
    // save's steps, so a failed claim is retried against whatever is there
    // now. Only a row that has acquired a birth date ends the retry, with a
    // refusal; a bounded number of rounds keeps a pathological interleaving
    // from spinning.
    for (let attempt = 0; attempt < 3; attempt += 1) {
      const claimed = await this.prisma.userProfile.updateMany({
        where: { userId, dateOfBirth: null },
        data,
      });
      if (claimed.count === 1) return;
      const existing = await this.prisma.userProfile.findUnique({
        where: { userId },
        select: { dateOfBirth: true },
      });
      if (existing === null) {
        try {
          await this.prisma.userProfile.create({
            data: {
              userId,
              bio: fields.bio ?? null,
              location: fields.location ?? null,
              country: fields.country ?? null,
              website: fields.website ?? null,
              coverUrl: fields.coverUrl ?? null,
              dateOfBirth,
            },
          });
          return;
        } catch (error) {
          const code =
            typeof error === 'object' && error !== null
              ? (error as { code?: unknown }).code
              : undefined;
          if (code !== 'P2002') throw error;
          // Lost a create race against a concurrent save; claim its row.
          continue;
        }
      }
      if (existing.dateOfBirth) break;
    }
    throw new BadRequestException(
      'Your date of birth is already recorded and cannot be changed.',
    );
  }

  // ==========================================
  // READ OPERATIONS (Legacy/Helper Methods)
  // ==========================================

  async getProfile(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        username: true,
        name: true,
        role: true,
        createdAt: true,
        profile: {
          select: {
            avatarUrl: true,
            coverUrl: true,
            bio: true,
            location: true,
            country: true,
            website: true,
            dateOfBirth: true,
          },
        },
      },
    });

    // Get interests from Supabase
    const interests = await this.supabase
      .getClient()
      .from('user_interests')
      .select('interest_id, interest(id, name, slug)')
      .eq('user_id', userId);

    return {
      user,
      profile: user?.profile,
      interests: Array.isArray((interests as any).data)
        ? (interests as any).data
        : [],
    };
  }

  /**
   * The topic catalogue, with how many people are into each and whether the
   * reader is one of them.
   *
   * Read from Prisma rather than Supabase, because the counts and the reader's
   * own picks live in `user_interests` and joining across the two clients to
   * get them would be three round trips for what is two.
   */
  async listTopics(viewerId: string) {
    const [topics, mine] = await Promise.all([
      this.prisma.interest.findMany({
        orderBy: { name: 'asc' },
        select: {
          id: true,
          slug: true,
          name: true,
          _count: { select: { users: true } },
        },
      }),
      this.prisma.userInterest.findMany({
        where: { userId: viewerId },
        select: { interestId: true },
      }),
    ]);

    const followed = new Set(mine.map((row) => row.interestId));
    return {
      items: topics.map((topic) => ({
        slug: topic.slug,
        name: topic.name,
        people: topic._count.users,
        following: followed.has(topic.id),
      })),
    };
  }

  /**
   * Adds or removes one topic, leaving the rest alone.
   *
   * [saveInterests] replaces the whole set, which is what onboarding wants and
   * exactly what a single toggle on the Explore wall must not do.
   */
  async setTopic(userId: string, slug: string, following: boolean) {
    const normalised = slug.trim().toLowerCase();
    const interest = await this.prisma.interest.findUnique({
      where: { slug: normalised },
      select: { id: true },
    });
    if (!interest) throw new NotFoundException('That topic does not exist.');

    if (following) {
      await this.prisma.userInterest.upsert({
        where: {
          userId_interestId: { userId, interestId: interest.id },
        },
        create: { userId, interestId: interest.id },
        update: {},
      });
    } else {
      await this.prisma.userInterest.deleteMany({
        where: { userId, interestId: interest.id },
      });
    }

    const people = await this.prisma.userInterest.count({
      where: { interestId: interest.id },
    });
    return { slug: normalised, following, people };
  }

  async getRandomDefaultCover() {
    return this.supabase.getRandomDefaultCover();
  }

  async saveInterests(userId: string, labels: string[]) {
    this.logger.log(`Saving interests for ${userId}`);

    const normalized = labels.map((l) => l.toLowerCase().trim());

    const { data: interestRows, error: fetchErr } = await this.supabase
      .getClient()
      .from('interests')
      .select('id, slug, name')
      .in('slug', normalized);

    if (fetchErr) throw new Error(fetchErr.message);

    if (!interestRows || interestRows.length === 0)
      throw new BadRequestException('No valid interests found');

    const { error: delErr } = await this.supabase
      .getClient()
      .from('user_interests')
      .delete()
      .eq('user_id', userId);

    if (delErr) throw new Error(delErr.message);

    const payload = interestRows.map((row) => ({
      user_id: userId,
      interest_id: row.id,
    }));

    const { error: insertErr } = await this.supabase
      .getClient()
      .from('user_interests')
      .insert(payload);

    if (insertErr) throw new Error(insertErr.message);

    return { ok: true, count: payload.length };
  }

  async followMany(userId: string, targetIds: string[]) {
    if (targetIds.length === 0) return { ok: true, count: 0 };

    const cleanIds = targetIds
      .filter((id) => id !== userId)
      .filter((v, i, a) => a.indexOf(v) === i);

    await this.prisma.follow.createMany({
      data: cleanIds.map((id) => ({
        followerId: userId,
        followingId: id,
      })),
      skipDuplicates: true,
    });

    return { ok: true, count: cleanIds.length };
  }

  /**
   * Accounts worth following, best match first.
   *
   * Ranked on what there is to rank on: how many topics you have in common,
   * then how many people already follow them, then how recently they joined.
   * Anyone you already follow, have blocked, or have been blocked by is not a
   * suggestion, and neither are you.
   *
   * Scored in memory over a bounded candidate set rather than in SQL. The
   * shared-topic count is not a column, and a query that could order by it
   * would be a join across three tables per page for a list that is at most a
   * few hundred rows wide.
   */
  async listSuggested(viewerId: string, limit = 20, cursor?: number) {
    const offset = ProfileService.parseOffset(cursor);

    const [myTopics, following, blocks] = await Promise.all([
      this.prisma.userInterest.findMany({
        where: { userId: viewerId },
        select: { interestId: true },
      }),
      this.prisma.follow.findMany({
        where: { followerId: viewerId },
        select: { followingId: true },
      }),
      this.prisma.block.findMany({
        where: { OR: [{ blockerId: viewerId }, { blockedId: viewerId }] },
        select: { blockerId: true, blockedId: true },
      }),
    ]);

    const excluded = new Set<string>([viewerId]);
    for (const row of following) excluded.add(row.followingId);
    for (const row of blocks) {
      excluded.add(row.blockerId);
      excluded.add(row.blockedId);
    }

    const topicIds = myTopics.map((row) => row.interestId);
    const shared = new Map<string, number>();
    if (topicIds.length > 0) {
      const matches = await this.prisma.userInterest.findMany({
        where: {
          interestId: { in: topicIds },
          userId: { notIn: [...excluded] },
        },
        select: { userId: true },
        take: ProfileService.suggestionCandidates,
      });
      for (const row of matches) {
        shared.set(row.userId, (shared.get(row.userId) ?? 0) + 1);
      }
    }

    const eligible = {
      deletedAt: null,
      status: AccountStatus.ACTIVE,
      id: { notIn: [...excluded] },
    };
    const select = { ...this.summaryShape, createdAt: true };

    // Everyone who shares a topic, plus the newest accounts on top. The second
    // half is what keeps this from being an empty tab for a reader who picked
    // no topics, or whose topics nobody else has yet.
    const [matched, recent] = await Promise.all([
      shared.size === 0
        ? Promise.resolve([])
        : this.prisma.user.findMany({
            where: { ...eligible, id: { in: [...shared.keys()] } },
            take: ProfileService.suggestionCandidates,
            select,
          }),
      this.prisma.user.findMany({
        where: eligible,
        orderBy: { createdAt: 'desc' },
        take: ProfileService.suggestionCandidates,
        select,
      }),
    ]);

    const byId = new Map(
      [...matched, ...recent].map((person) => [person.id, person]),
    );
    const candidates = [...byId.values()];

    candidates.sort((a, b) => {
      const byTopics = (shared.get(b.id) ?? 0) - (shared.get(a.id) ?? 0);
      if (byTopics !== 0) return byTopics;
      const byFollowers = b._count.followers - a._count.followers;
      if (byFollowers !== 0) return byFollowers;
      return b.createdAt.getTime() - a.createdAt.getTime();
    });

    const page = candidates.slice(offset, offset + limit);
    return {
      items: page.map((person) => ({
        id: person.id,
        name: person.name,
        username: person.username,
        did: person.did,
        avatarUrl: person.profile?.avatarUrl ?? null,
        verified: !!person.verifiedAt,
        bio: person.profile?.bio ?? null,
        followers: person._count.followers,
        // Everyone here is someone the reader does not follow: that is what
        // makes them a suggestion.
        isFollowing: false,
        isSelf: false,
        /** How many topics this account has in common with the reader. */
        sharedTopics: shared.get(person.id) ?? 0,
      })),
      // An offset rather than a row id. The order is computed here, not by the
      // database, so there is no row a cursor could name.
      nextCursor: candidates.length > offset + limit ? offset + limit : null,
    };
  }

  /** Where a suggestions page starts. Anything unusable starts at the top. */
  private static parseOffset(cursor?: number): number {
    if (cursor === undefined || !Number.isInteger(cursor) || cursor < 0) {
      return 0;
    }
    return Math.min(cursor, ProfileService.suggestionCandidates);
  }

  /**
   * How wide the pool that is scored is.
   *
   * The whole point of ranking in memory is that the set is small. Past this
   * the suggestions are no better and the query is no longer cheap.
   */
  private static readonly suggestionCandidates = 200;
}
