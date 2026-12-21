import {
  BadRequestException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import { createHash } from 'node:crypto';

import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import {
  BACHS_PROVIDER_CODE,
  readPayoutSupportedCountries,
} from './creator-withdrawals.service';
import {
  BachsConnectProvider,
  bachsConnectFlowUrls,
} from './payout-bachs.providers';

/** What the app needs to send the creator to the provider's hosted page. */
export interface PayoutMethodSetup {
  url: string;
  expiresAt: Date;
  accountStatus: string;
}

/**
 * The creator's own path to a payout destination: tapping "add payout
 * method" opens the provider's hosted payout destination page through a
 * Connect account link. Kyron opens one connected account per creator —
 * the documented marketplace setup, an account that only receives money
 * from the platform — and never touches the details the creator gives on
 * the hosted page; the verdict comes back as a provider event whose
 * envelope names the account, and the reconciliation records it.
 */
@Injectable()
export class CreatorConnectService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly connect: BachsConnectProvider,
  ) {}

  async startPayoutMethodSetup(input: {
    creatorId: string;
    requestId: string;
    countryCode: string;
  }): Promise<PayoutMethodSetup> {
    if (!this.connect.isConfigured()) {
      throw new ServiceUnavailableException(
        'Payout method self-service is not available yet.',
      );
    }
    const urls = bachsConnectFlowUrls();
    if (!urls) {
      throw new ServiceUnavailableException(
        'Payout method self-service is not configured.',
      );
    }
    const countryCode = input.countryCode.trim().toUpperCase();
    if (!/^[A-Z]{2}$/.test(countryCode)) {
      throw new BadRequestException('The payout country code is invalid.');
    }
    const supportedCountries = readPayoutSupportedCountries();
    if (
      supportedCountries === null ||
      !supportedCountries.includes(countryCode)
    ) {
      throw new BadRequestException(
        'Payouts are not supported in this country yet.',
      );
    }
    // The connected account's contact email must be the creator's own
    // verified address: the provider refuses anything else, and a platform
    // address would route its verification mail to Kyron.
    const user = await this.prisma.user.findUnique({
      where: { id: input.creatorId },
      select: { email: true, emailVerifiedAt: true },
    });
    if (!user?.email) {
      throw new BadRequestException(
        'A verified email address is required before a payout method can be added.',
      );
    }
    if (!user.emailVerifiedAt) {
      throw new BadRequestException(
        'Verify your email address before adding a payout method.',
      );
    }
    const account = await this.ensureConnectedAccount({
      creatorId: input.creatorId,
      countryCode,
      contactEmail: user.email,
    });
    if (account.status === 'CLOSED') {
      throw new BadRequestException(
        'This account can no longer receive payout methods. Contact support.',
      );
    }
    const link = await this.connect.createAccountLink({
      accountRef: account.providerAccountRef,
      returnUrl: urls.returnUrl,
      refreshUrl: urls.refreshUrl,
      idempotencyKey: `connect-link:${createHash('sha256')
        .update(`${account.id}:${input.requestId}`)
        .digest('hex')
        .slice(0, 64)}`,
    });
    await this.prisma.financialAuditEvent.create({
      data: {
        actorId: input.creatorId,
        eventType: 'CREATOR_PAYOUT_METHOD_SETUP_STARTED',
        subjectType: 'CREATOR_CONNECTED_ACCOUNT',
        subjectId: account.id,
        requestId: input.requestId,
        metadata: {
          providerCode: BACHS_PROVIDER_CODE,
          providerAccountRef: account.providerAccountRef,
          providerLinkRef: link.providerLinkRef,
          countryCode,
          expiresAt: link.expiresAt.toISOString(),
        },
      },
    });
    return {
      url: link.url,
      expiresAt: link.expiresAt,
      accountStatus: account.status,
    };
  }

  /**
   * Finds the creator's connected account or opens exactly one. The open
   * carries its own idempotency key, so a retried request answers with the
   * same provider account; a concurrent open loses the database unique
   * constraint and re-reads the winner instead of opening a second one.
   */
  private async ensureConnectedAccount(input: {
    creatorId: string;
    countryCode: string;
    contactEmail: string;
  }) {
    const existing = await this.prisma.creatorConnectedAccount.findUnique({
      where: {
        creatorId_providerCode: {
          creatorId: input.creatorId,
          providerCode: BACHS_PROVIDER_CODE,
        },
      },
    });
    if (existing) return existing;
    const opened = await this.connect.createAccount({
      contactEmail: input.contactEmail,
      countryCode: input.countryCode,
      idempotencyKey: `connect-account:${input.creatorId}`,
    });
    try {
      return await this.prisma.creatorConnectedAccount.create({
        data: {
          creatorId: input.creatorId,
          providerCode: BACHS_PROVIDER_CODE,
          providerAccountRef: opened.providerAccountRef,
          countryCode: opened.countryCode,
          status: 'PENDING',
          dashboardMode: 'none',
          lossesCollector: 'platform',
          capabilitiesSnapshot:
            opened.capabilities as unknown as import('@prisma/client').Prisma.InputJsonValue,
        },
      });
    } catch (error) {
      if (
        typeof error === 'object' &&
        error !== null &&
        (error as { code?: string }).code === 'P2002'
      ) {
        const winner = await this.prisma.creatorConnectedAccount.findUnique({
          where: {
            creatorId_providerCode: {
              creatorId: input.creatorId,
              providerCode: BACHS_PROVIDER_CODE,
            },
          },
        });
        if (winner) return winner;
      }
      throw error;
    }
  }
}
