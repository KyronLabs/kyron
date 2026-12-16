import {
  Body,
  Controller,
  Headers,
  HttpCode,
  Logger,
  Param,
  Post,
  Req,
} from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { PayoutReconciliationService } from './payout-reconciliation.service';

/**
 * Authenticated payout provider ingress. The provider adapter authenticates
 * the delivery before anything is parsed or stored; unknown providers and
 * unconfigured adapters fail closed. A received terminal event is reconciled
 * immediately; a reconcile failure leaves the stored event unprocessed for
 * the operations report and reprocess endpoint rather than failing delivery.
 */
@Controller('internal/payouts/webhooks')
export class PayoutWebhooksController {
  private readonly logger = new Logger('PayoutWebhooksController');

  constructor(private readonly reconciliation: PayoutReconciliationService) {}

  @Post(':providerCode')
  @HttpCode(200)
  async ingest(
    @Param('providerCode') providerCode: string,
    @Req() request: FastifyRequest,
    @Headers()
    headers: Record<string, string | string[] | undefined>,
    @Body() body: unknown,
  ) {
    // Signature providers must verify the bytes as they arrived, so the raw
    // body captured at parse time wins; the re-serialised fallback keeps
    // hand-built callers working when no raw body was captured.
    const captured = (request as FastifyRequest & { rawBody?: unknown })
      .rawBody;
    const rawBody = new Uint8Array(
      Buffer.isBuffer(captured)
        ? captured
        : Buffer.from(
            typeof captured === 'string'
              ? captured
              : JSON.stringify(body ?? {}),
            'utf8',
          ),
    );
    const result = await this.reconciliation.ingest(
      providerCode,
      rawBody,
      headers,
    );
    if (result.status !== 'RECEIVED') {
      return result;
    }
    try {
      const outcome = await this.reconciliation.reconcile(result.eventId);
      return { ...result, outcome };
    } catch (error) {
      this.logger.warn(
        `Payout event ${result.eventId} needs reprocessing: ${
          error instanceof Error ? error.message : 'unknown error'
        }`,
      );
      return { ...result, outcome: 'RETRY_REQUIRED' as const };
    }
  }
}
