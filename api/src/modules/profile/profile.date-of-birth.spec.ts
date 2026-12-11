import { BadRequestException } from '@nestjs/common';
import { ProfileService } from './profile.service';

const hashScreen = () => ({ hash: jest.fn(), verify: jest.fn() }) as never;

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;

describe('ProfileService.updateProfile date of birth', () => {
  function serviceWith(existing: { dateOfBirth: Date | null } | null) {
    const prisma = {
      userProfile: {
        findUnique: jest.fn().mockResolvedValue(existing),
        upsert: jest.fn(({ create }: { create: Record<string, unknown> }) =>
          Promise.resolve({ id: 'profile-1', ...create }),
        ),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
          Promise.resolve({ id: 'profile-1', ...data }),
        ),
      },
      user: { update: jest.fn() },
      userInterest: { deleteMany: jest.fn(), createMany: jest.fn() },
    };
    const supabase = { upsertProfileRow: jest.fn().mockResolvedValue({}) };
    const service = new ProfileService(
      supabase as never,
      prisma as never,
      {} as never,
      hashScreen(),
    );
    return { service, prisma, supabase };
  }

  it('records a plausible date once, and never mirrors it publicly', async () => {
    const { service, prisma, supabase } = serviceWith(null);

    await service.updateProfile('user-1', { dateOfBirth: '2008-06-15' });

    expect(prisma.userProfile.updateMany).toHaveBeenCalledWith(
      partial({
        where: partial({ userId: 'user-1', dateOfBirth: null }),
        data: partial({
          dateOfBirth: new Date('2008-06-15T00:00:00.000Z'),
        }),
      }),
    );
    expect(prisma.userProfile.upsert).not.toHaveBeenCalled();
    const mirroredCalls = jest.mocked(supabase.upsertProfileRow).mock
      .calls as unknown as Array<[Record<string, unknown>]>;
    expect('dateOfBirth' in mirroredCalls[0][0]).toBe(false);
  });

  it('stores the date with the other profile fields on a fresh profile', async () => {
    const { service, prisma } = serviceWith(null);

    await service.updateProfile('user-1', {
      bio: 'hello',
      dateOfBirth: '1990-02-28',
    });

    expect(prisma.userProfile.updateMany).toHaveBeenCalledWith(
      partial({
        data: partial({
          bio: 'hello',
          dateOfBirth: new Date('1990-02-28T00:00:00.000Z'),
        }),
      }),
    );
  });

  it('creates the profile with the date when none exists yet', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany.mockResolvedValue({ count: 0 });

    await h.service.updateProfile('user-1', {
      bio: 'hello',
      dateOfBirth: '1990-02-28',
    });

    expect(h.prisma.userProfile.create).toHaveBeenCalledWith(
      partial({
        data: partial({
          userId: 'user-1',
          bio: 'hello',
          dateOfBirth: new Date('1990-02-28T00:00:00.000Z'),
        }),
      }),
    );
  });

  it('refuses when a concurrent save recorded a different date first', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany.mockResolvedValue({ count: 0 });
    h.prisma.userProfile.findUnique.mockResolvedValue({
      dateOfBirth: new Date('1999-01-01'),
    });

    await expect(
      h.service.updateProfile('user-1', { dateOfBirth: '2008-06-15' }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(h.prisma.userProfile.create).not.toHaveBeenCalled();
  });

  it('claims the winner row after losing a create race to a dateless profile', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany
      .mockResolvedValueOnce({ count: 0 })
      .mockResolvedValueOnce({ count: 1 });
    h.prisma.userProfile.findUnique.mockResolvedValue(null);
    h.prisma.userProfile.create.mockRejectedValue(
      Object.assign(new Error('unique'), { code: 'P2002' }),
    );

    await h.service.updateProfile('user-1', { dateOfBirth: '2008-06-15' });

    expect(h.prisma.userProfile.updateMany).toHaveBeenCalledTimes(2);
  });

  it('claims the date when a concurrent save created a dateless row first', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany
      .mockResolvedValueOnce({ count: 0 })
      .mockResolvedValueOnce({ count: 1 });
    h.prisma.userProfile.findUnique.mockResolvedValue({
      dateOfBirth: null,
    });

    await h.service.updateProfile('user-1', { dateOfBirth: '2008-06-15' });

    expect(h.prisma.userProfile.updateMany).toHaveBeenCalledTimes(2);
    expect(h.prisma.userProfile.create).not.toHaveBeenCalled();
  });

  it('refuses after losing a create race to a profile that already has a date', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany.mockResolvedValue({ count: 0 });
    h.prisma.userProfile.findUnique
      .mockResolvedValueOnce(null)
      .mockResolvedValueOnce(null)
      .mockResolvedValueOnce({ dateOfBirth: new Date('1999-05-05') });
    h.prisma.userProfile.create.mockRejectedValue(
      Object.assign(new Error('unique'), { code: 'P2002' }),
    );

    await expect(
      h.service.updateProfile('user-1', { dateOfBirth: '2008-06-15' }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(h.prisma.userProfile.updateMany).toHaveBeenCalledTimes(2);
    expect(h.prisma.userProfile.create).toHaveBeenCalledTimes(1);
  });

  it('gives up refusing rather than spinning on a pathological interleaving', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany.mockResolvedValue({ count: 0 });
    h.prisma.userProfile.findUnique.mockResolvedValue({ dateOfBirth: null });

    await expect(
      h.service.updateProfile('user-1', { dateOfBirth: '2008-06-15' }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(h.prisma.userProfile.updateMany).toHaveBeenCalledTimes(3);
    expect(h.prisma.userProfile.create).not.toHaveBeenCalled();
  });

  it('rethrows a create failure that is not a profile race', async () => {
    const h = serviceWith(null);
    h.prisma.userProfile.updateMany.mockResolvedValue({ count: 0 });
    h.prisma.userProfile.findUnique.mockResolvedValue(null);
    h.prisma.userProfile.create.mockRejectedValue(new Error('disconnected'));

    await expect(
      h.service.updateProfile('user-1', { dateOfBirth: '2008-06-15' }),
    ).rejects.toThrow('disconnected');
  });

  it('refuses to change or clear a recorded date', async () => {
    const recorded = serviceWith({ dateOfBirth: new Date('2000-01-01') });
    await expect(
      recorded.service.updateProfile('user-1', { dateOfBirth: '2001-01-02' }),
    ).rejects.toBeInstanceOf(BadRequestException);
    await expect(
      recorded.service.updateProfile('user-1', { dateOfBirth: null }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(recorded.prisma.userProfile.upsert).not.toHaveBeenCalled();
    expect(recorded.prisma.userProfile.updateMany).not.toHaveBeenCalled();
  });

  it.each([
    ['a fake calendar date', '2021-02-30'],
    ['an impossible day', '2021-04-31'],
    ['a future date', '2999-01-01'],
    ['something ancient', '1899-12-31'],
  ])('refuses %s', async (_name, value) => {
    const { service, prisma } = serviceWith(null);
    await expect(
      service.updateProfile('user-1', { dateOfBirth: value }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.userProfile.upsert).not.toHaveBeenCalled();
    expect(prisma.userProfile.updateMany).not.toHaveBeenCalled();
  });

  it('leaves the date alone when the save touches other fields', async () => {
    const { service, prisma } = serviceWith({
      dateOfBirth: new Date('2000-01-01'),
    });

    await service.updateProfile('user-1', { bio: 'new bio' });

    const updateCall = jest.mocked(prisma.userProfile.upsert).mock
      .calls[0][0] as unknown as { update: Record<string, unknown> };
    expect('dateOfBirth' in updateCall.update).toBe(false);
    expect(prisma.userProfile.updateMany).not.toHaveBeenCalled();
  });
});

describe('ProfileService own profile reads', () => {
  function serviceForMe() {
    const profile = { bio: 'hello', dateOfBirth: new Date('2000-01-01') };
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'user-1',
          role: 'USER',
          verifiedAt: null,
          createdAt: new Date('2020-01-01'),
        }),
        count: jest.fn().mockResolvedValue(1),
      },
      userProfile: { findUnique: jest.fn().mockResolvedValue(profile) },
      follow: { count: jest.fn().mockResolvedValue(0) },
      post: { count: jest.fn().mockResolvedValue(0) },
    };
    const supabase = { getProfileRow: jest.fn() };
    const service = new ProfileService(
      supabase as never,
      prisma as never,
      {} as never,
      hashScreen(),
    );
    return { service, prisma };
  }

  it('hands the account its own date of birth on /profile/me', async () => {
    const { service, prisma } = serviceForMe();

    const me = await service.getMe('user-1');

    expect(me.profile).toMatchObject({ bio: 'hello' });
    expect(me.profile).toHaveProperty('dateOfBirth');
    const reads = jest.mocked(prisma.userProfile.findUnique).mock
      .calls as unknown as Array<[{ select: Record<string, unknown> }]>;
    expect(reads[0][0].select.dateOfBirth).toBe(true);
  });

  it('never sends the date of birth to a public profile read', () => {
    const { service } = serviceForMe();

    const shapes = service as unknown as {
      profileShape: Record<string, unknown>;
      ownProfileShape: Record<string, unknown>;
    };

    expect('dateOfBirth' in shapes.profileShape).toBe(false);
    expect(shapes.ownProfileShape.dateOfBirth).toBe(true);
  });
});
