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

    expect(prisma.userProfile.upsert).toHaveBeenCalledWith(
      partial({
        create: partial({
          dateOfBirth: new Date('2008-06-15T00:00:00.000Z'),
        }),
      }),
    );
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

    expect(prisma.userProfile.upsert).toHaveBeenCalledWith(
      partial({
        create: partial({
          bio: 'hello',
          dateOfBirth: new Date('1990-02-28T00:00:00.000Z'),
        }),
      }),
    );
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
  });

  it('leaves the date alone when the save touches other fields', async () => {
    const { service, prisma } = serviceWith({
      dateOfBirth: new Date('2000-01-01'),
    });

    await service.updateProfile('user-1', { bio: 'new bio' });

    const updateCall = jest.mocked(prisma.userProfile.upsert).mock
      .calls[0][0] as unknown as { update: Record<string, unknown> };
    expect('dateOfBirth' in updateCall.update).toBe(false);
  });
});
