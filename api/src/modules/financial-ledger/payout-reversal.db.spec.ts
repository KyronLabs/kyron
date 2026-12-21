import { randomUUID } from 'node:crypto';

import { PrismaClient } from '@prisma/client';

const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('reservation reversal transition against Postgres', () => {
  let prisma: PrismaClient;
  const stamp = randomUUID();

  // Finalized reservations cannot be deleted (the protection trigger forbids
  // it), so each run leaves its stamp-keyed rows behind like the other
  // financial database suites leave theirs.
  const newReservation = async (name: string) => {
    const earningId = randomUUID();
    const reservation = await prisma.$transaction(async (tx) => {
      const earning = await tx.creatorEarning.create({
        data: {
          id: earningId,
          creatorId: randomUUID(),
          sourceCoinEntryKey: `reversal-db:${stamp}:${name}:earning`,
          source: 'APPROVED_REWARD',
          amount: 50,
          withdrawable: true,
        },
      });
      const createdReservation = await tx.creatorEarningReservation.create({
        data: {
          creatorId: earning.creatorId,
          idempotencyKey: `reversal-db:${stamp}:${name}:reservation`,
          amount: 50,
        },
      });
      await tx.creatorEarningReservationLine.create({
        data: {
          reservationId: createdReservation.id,
          earningId: earning.id,
          amount: 50,
        },
      });
      return createdReservation;
    });
    return reservation;
  };

  beforeAll(() => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
  });

  afterAll(async () => {
    await prisma?.$disconnect();
  });

  it('finalizes an active reservation as settled', async () => {
    const reservation = await newReservation('settled');
    const settledAt = new Date('2026-12-16T09:00:00.000Z');

    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: { status: 'SETTLED', finalizedAt: settledAt },
    });

    await expect(
      prisma.creatorEarningReservation.findUniqueOrThrow({
        where: { id: reservation.id },
      }),
    ).resolves.toMatchObject({ status: 'SETTLED', finalizedAt: settledAt });
  });

  it('admits the reversal transition from settled back to released', async () => {
    const reservation = await newReservation('reversed');
    const settledAt = new Date('2026-12-16T09:00:00.000Z');
    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: { status: 'SETTLED', finalizedAt: settledAt },
    });

    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: { status: 'RELEASED' },
    });

    await expect(
      prisma.creatorEarningReservation.findUniqueOrThrow({
        where: { id: reservation.id },
      }),
    ).resolves.toMatchObject({ status: 'RELEASED', finalizedAt: settledAt });
  });

  it('rejects releasing a settled reservation while rewriting its settlement time', async () => {
    const reservation = await newReservation('rewritten');
    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: {
        status: 'SETTLED',
        finalizedAt: new Date('2026-12-16T09:00:00.000Z'),
      },
    });

    await expect(
      prisma.creatorEarningReservation.update({
        where: { id: reservation.id },
        data: {
          status: 'RELEASED',
          finalizedAt: new Date('2026-12-16T10:00:00.000Z'),
        },
      }),
    ).rejects.toThrow(/finalized once/);
  });

  it('rejects any further change to a released reservation', async () => {
    const reservation = await newReservation('terminal');
    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: {
        status: 'SETTLED',
        finalizedAt: new Date('2026-12-16T09:00:00.000Z'),
      },
    });
    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: { status: 'RELEASED' },
    });

    await expect(
      prisma.creatorEarningReservation.update({
        where: { id: reservation.id },
        data: { status: 'SETTLED' },
      }),
    ).rejects.toThrow(/finalized once/);
  });

  it('rejects deleting a finalized reservation', async () => {
    const reservation = await newReservation('undeletable');
    await prisma.creatorEarningReservation.update({
      where: { id: reservation.id },
      data: {
        status: 'SETTLED',
        finalizedAt: new Date('2026-12-16T09:00:00.000Z'),
      },
    });

    await expect(
      prisma.creatorEarningReservation.delete({
        where: { id: reservation.id },
      }),
    ).rejects.toThrow(/cannot be deleted/);
  });
});
