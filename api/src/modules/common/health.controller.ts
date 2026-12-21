import { Controller, Get, Query, Req } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { timingSafeEqual } from '../../infrastructure/observability/metrics.controller';
import { SupabaseTokenService } from '../auth/supabase-token.service';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { SupabaseService } from '../../infrastructure/supabase/supabase.service';
import { PushService } from '../push/push.service';
import { StatusHistory, StatusHistoryService } from './status-history.service';

@Controller('health')
export class HealthController {
  constructor(
    private readonly supabaseToken: SupabaseTokenService,
    private readonly prisma: PrismaService,
    private readonly supabase: SupabaseService,
    private readonly push: PushService,
    private readonly statusHistory: StatusHistoryService,
    private readonly config: ConfigService,
  ) {}

  /**
   * Whether the caller may see the details: the same bearer token that opens
   * /metrics. The details name the token issuer, which algorithms are
   * accepted, whether the signing secret verifies and what Google last said
   * about a push -- useful to whoever runs the service, more than a stranger
   * needs.
   */
  private mayReadDetail(request?: {
    headers?: Record<string, unknown>;
  }): boolean {
    const expected = this.config.get<string>('METRICS_TOKEN');
    const header = request?.headers?.authorization;
    if (!expected || typeof header !== 'string') return false;
    if (!header.startsWith('Bearer ')) return false;
    return timingSafeEqual(header.slice(7), expected);
  }

  /**
   * Uptime per component over the last `days` days (default 60, at most 90),
   * and the incidents in that window, for the status screen. Public, like
   * the rest of this controller: it is about the service, not anybody in it.
   */
  @Get('history')
  history(@Query('days') days?: string): Promise<StatusHistory> {
    const asked = Number.parseInt(days ?? '', 10);
    const window = Number.isFinite(asked)
      ? Math.min(90, Math.max(1, asked))
      : 60;
    return this.statusHistory.history(window);
  }

  @Get()
  async health(
    @Req() request?: { headers?: Record<string, unknown> },
    @Query('routing') routing?: string,
  ) {
    const detail = await this.detail();
    if (this.mayReadDetail(request)) return detail;
    // Public: whether it is up, whether the database answers and whether the
    // tables are there. The app's status screen is built from these.
    const { status, timestamp, database, mirrorTables } = detail;
    if (routing === '1')
      return { status, database, issuer: detail.auth.issuer };
    return { status, timestamp, database, mirrorTables };
  }

  /** Everything, for whoever runs the service. */
  async detail() {
    const databaseReachable = await this.prisma.isReachable();
    // Only on the failure path, and only when DNS actually has something to
    // say. This endpoint exists so a misconfiguration can be diagnosed without
    // log access, and "unreachable" alone has meant three different faults.
    const databaseDetail = databaseReachable
      ? null
      : await this.prisma.diagnoseHost();

    // Reported because "reachable" says nothing about whether the project
    // holds the tables this API writes to -- and it did not, which failed
    // every profile save with a 500 that named nothing.
    const mirrorTables = await this.supabase
      .mirrorTablesPresent()
      .then((present) => (present ? 'present' : 'missing'))
      .catch(() => 'unknown');

    // Checked against the project's own API key, which is itself a JWT signed
    // with the same secret, so this needs no token from any user.
    const status = await this.supabaseToken.secretStatus();
    const secret =
      status.state === 'verified'
        ? 'verified'
        : `${status.state}: ${status.detail}`;

    const pushStatus = this.push.status;
    return {
      // A database can become unreachable after the process has started.
      // Keep this diagnostic endpoint at HTTP 200 and report "degraded" in
      // the body rather than taking the running instance out of rotation.
      // Initial startup is separately gated on a successful DB connection.
      status: databaseReachable ? 'ok' : 'degraded',
      timestamp: Date.now(),
      database: databaseReachable ? 'reachable' : 'unreachable',
      ...(databaseDetail ? { databaseDetail } : {}),
      mirrorTables,
      // Whether this deployment can send a push at all. Without
      // FCM_SERVICE_ACCOUNT_JSON every notification is dropped, and the only
      // symptom is a phone that never buzzes -- indistinguishable, from the
      // outside, from every other reason a notification might not arrive.
      //
      // "off" alone could not be acted on: not set, set under another name,
      // cut off, the wrong file and a key Google refuses all read the same.
      // `pushProblem` says which, and `pushLastFailure` what Google last said
      // when it would not deliver one. Neither repeats any of the key.
      push: pushStatus.push,
      ...(pushStatus.problem ? { pushProblem: pushStatus.problem } : {}),
      ...(pushStatus.lastFailure
        ? { pushLastFailure: pushStatus.lastFailure }
        : {}),
      // Which identity provider this deployment will accept tokens from, and
      // which signatures it can check. Every authenticated route fails when
      // either is wrong, and the only symptom used to be a 401 that looked
      // exactly like a bad password.
      //
      // Nothing here is secret: the issuer is the `iss` claim of every token
      // the client already holds, and the project URL ships inside the app.
      //
      // `secret` is the one that could not be seen from anywhere before. A
      // wrong SUPABASE_JWT_SECRET leaves the issuer right, the algorithm
      // accepted and every sign-in refused, and the only symptom is a 401 per
      // request -- which the person holding the phone reads as their own
      // account being rejected.
      auth: {
        supabase: this.supabaseToken.enabled ? 'configured' : 'not configured',
        issuer: this.supabaseToken.configuredIssuer,
        accepts: this.supabaseToken.accepts,
        secret,
      },
    };
  }
}
