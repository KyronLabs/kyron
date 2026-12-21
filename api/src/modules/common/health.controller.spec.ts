import { SignJWT } from 'jose';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { HealthController } from './health.controller';
import { SupabaseTokenService } from '../auth/supabase-token.service';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { SupabaseService } from '../../infrastructure/supabase/supabase.service';
import { PushService } from '../push/push.service';
import { StatusHistoryService } from './status-history.service';

/**
 * /health is the only way to see, from outside the machine, which identity
 * provider a deployment will accept tokens from. A wrong SUPABASE_URL fails
 * every authenticated request with a 401 that looks exactly like a bad
 * password, so the endpoint reporting the issuer is the difference between
 * diagnosing that in one request and guessing at it.
 */
describe('HealthController', () => {
  const originalUrl = process.env.SUPABASE_URL;

  const originalSecret = process.env.SUPABASE_JWT_SECRET;

  afterEach(() => {
    if (originalUrl === undefined) delete process.env.SUPABASE_URL;
    else process.env.SUPABASE_URL = originalUrl;
    if (originalSecret === undefined) delete process.env.SUPABASE_JWT_SECRET;
    else process.env.SUPABASE_JWT_SECRET = originalSecret;
  });

  const controller = async (
    databaseReachable = true,
    diagnosis: string | null = null,
    mirrorTables: boolean | 'throws' = true,
    pushConfigured = true,
  ) => {
    const moduleRef = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [
        SupabaseTokenService,
        {
          provide: PrismaService,
          useValue: {
            isReachable: () => Promise.resolve(databaseReachable),
            diagnoseHost: () => Promise.resolve(diagnosis),
          },
        },
        {
          provide: PushService,
          useValue: {
            status: pushConfigured
              ? { push: 'configured' }
              : {
                  push: 'off',
                  problem:
                    'FCM_SERVICE_ACCOUNT_JSON is not set on this service.',
                },
          },
        },
        {
          provide: ConfigService,
          useValue: {
            get: (key: string) =>
              key === 'METRICS_TOKEN' ? 'metrics-token-for-tests' : undefined,
          },
        },
        {
          provide: StatusHistoryService,
          useValue: { history: (days: number) => Promise.resolve({ days }) },
        },
        {
          provide: SupabaseService,
          useValue: {
            mirrorTablesPresent: () =>
              mirrorTables === 'throws'
                ? Promise.reject(new Error('network'))
                : Promise.resolve(mirrorTables),
          },
        },
      ],
    }).compile();
    return moduleRef.get(HealthController);
  };

  it('serves sixty days of history unless asked for a window up to ninety', async () => {
    const c = await controller();

    await expect(c.history()).resolves.toMatchObject({ days: 60 });
    await expect(c.history('30')).resolves.toMatchObject({ days: 30 });
    await expect(c.history('365')).resolves.toMatchObject({ days: 90 });
    await expect(c.history('0')).resolves.toMatchObject({ days: 1 });
    await expect(c.history('soon')).resolves.toMatchObject({ days: 60 });
  });

  it('returns only routing fields for the unauthenticated origin probe', async () => {
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    expect(await (await controller()).health(undefined, '1')).toEqual({
      status: 'ok',
      database: 'reachable',
      issuer: 'https://project-ref.supabase.co/auth/v1',
    });
  });

  it('stays ok and names the issuer when Supabase is configured', async () => {
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    delete process.env.SUPABASE_JWT_SECRET;
    const body = await (await controller()).detail();

    expect(body.status).toBe('ok');
    expect(body.auth).toMatchObject({
      supabase: 'configured',
      issuer: 'https://project-ref.supabase.co/auth/v1',
      accepts: ['ES256 via JWKS', 'RS256 via JWKS'],
    });
    // Nothing to check without a secret, and saying so beats saying nothing.
    expect(body.auth.secret).toContain('unchecked');
  });

  it('says when the JWT secret is not the one the project signs with', async () => {
    // The failure this exists for: the issuer is right, HS256 is accepted,
    // and every sign-in is still refused with a 401 that reads, on a phone,
    // as the account being rejected. A project's own API key is a JWT signed
    // with that same secret, so the deployment can check itself.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    process.env.SUPABASE_JWT_SECRET = 'not-the-projects-secret-at-all-32bytes';
    process.env.SUPABASE_SERVICE_ROLE_KEY = await new SignJWT({
      iss: 'supabase',
      ref: 'project-ref',
      role: 'service_role',
    })
      .setProtectedHeader({ alg: 'HS256' })
      .setIssuedAt()
      .setExpirationTime('10y')
      .sign(new TextEncoder().encode('the-real-secret-of-this-project-32b!'));

    const body = await (await controller()).detail();

    expect(body.auth.secret).toContain('wrong');
    expect(body.auth.secret).toContain('JWT Secret');
    // And never the secret itself, nor the key it checked.
    expect(body.auth.secret).not.toContain('not-the-projects-secret');
    expect(body.auth.secret).not.toContain('eyJ');

    delete process.env.SUPABASE_SERVICE_ROLE_KEY;
  });

  it('reports HS256 once a shared secret is configured', async () => {
    // A project that has not moved to JWT signing keys serves an empty key
    // set, so "configured" alone does not say whether its tokens can be
    // checked. The algorithm list is the half that does.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    process.env.SUPABASE_JWT_SECRET = 'a-legacy-project-shared-secret';
    const body = await (await controller()).detail();

    expect(body.auth.accepts).toContain('HS256');
  });

  it('trims a trailing slash rather than doubling it into the issuer', async () => {
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co/';
    const body = await (await controller()).detail();

    expect(body.auth.issuer).toBe('https://project-ref.supabase.co/auth/v1');
  });

  it('reports the database as reachable when it answers', async () => {
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(true)).detail();

    expect(body.status).toBe('ok');
    expect(body.database).toBe('reachable');
  });

  it('reports degraded, not unhealthy, when the database is unreachable', async () => {
    // This covers a runtime database outage after the API has already started.
    // Keep the diagnostic endpoint available and report degraded in its body;
    // a separate startup gate now prevents the API from booting without Postgres.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(false)).detail();

    expect(body.status).toBe('degraded');
    expect(body.database).toBe('unreachable');
    // Auth config is still reported: whichever half is broken, the other one
    // should still be answerable in the same request.
    expect(body.auth.issuer).toBe('https://project-ref.supabase.co/auth/v1');
  });

  it('carries the DNS diagnosis when there is one', async () => {
    // "unreachable" has meant three different faults: a hostname that does not
    // exist, an IPv6-only host on a platform without IPv6, and a database that
    // is genuinely down. This endpoint is the view from outside the machine,
    // so the distinction belongs here and not only in the log.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (
      await controller(false, 'db.x.supabase.co resolves only to IPv6')
    ).detail();

    expect(body.database).toBe('unreachable');
    expect(body.databaseDetail).toContain('only to IPv6');
  });

  it('omits the detail when DNS has nothing to add', async () => {
    // The host resolves to IPv4, so the fault is past name resolution. An
    // empty or speculative field would send someone the wrong way.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(false, null)).detail();

    expect(body.database).toBe('unreachable');
    expect(body).not.toHaveProperty('databaseDetail');
  });

  it('never carries a detail while the database is reachable', async () => {
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(true, 'stale explanation')).detail();

    expect(body.database).toBe('reachable');
    expect(body).not.toHaveProperty('databaseDetail');
  });

  it('reports the mirror tables as missing when they are', async () => {
    // The fault this exists for: user_profiles, interests and user_interests
    // did not exist in the project the API writes to, so every profile save
    // answered 500. "database: reachable" said nothing about it -- the
    // database was reachable, it simply did not hold these tables.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(true, null, false)).detail();

    expect(body.database).toBe('reachable');
    expect(body.mirrorTables).toBe('missing');
  });

  it('reports them present when they are', async () => {
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(true, null, true)).detail();

    expect(body.mirrorTables).toBe('present');
  });

  it('says unknown rather than missing when the check itself fails', async () => {
    // A transport or permission failure is not evidence the tables are gone,
    // and reporting "missing" would send someone to re-run a migration that
    // was never the problem.
    process.env.SUPABASE_URL = 'https://project-ref.supabase.co';
    const body = await (await controller(true, null, 'throws')).detail();

    expect(body.mirrorTables).toBe('unknown');
    expect(body.status).toBe('ok');
  });

  it('says so, and stays ok, when Supabase is not configured', async () => {
    delete process.env.SUPABASE_URL;
    const body = await (await controller()).detail();

    // Still ok: the process is healthy, it just cannot authenticate anyone.
    // Reporting unhealthy here would take the machine out of the load
    // balancer and hide the very information this endpoint exists to give.
    expect(body.status).toBe('ok');
    expect(body.auth).toMatchObject({
      supabase: 'not configured',
      issuer: null,
      accepts: [],
    });
  });

  it('says whether push is configured, so a silent phone can be explained', async () => {
    expect((await (await controller()).detail()).push).toBe('configured');
    expect(
      (await (await controller(true, null, true, false)).detail()).push,
    ).toBe('off');
  });

  it('says why push is off, and carries nothing when it is on', async () => {
    const on = await (await controller()).detail();
    expect(on).not.toHaveProperty('pushProblem');
    expect(on).not.toHaveProperty('pushLastFailure');

    const off = await (await controller(true, null, true, false)).detail();
    expect(off).toMatchObject({
      push: 'off',
      pushProblem: 'FCM_SERVICE_ACCOUNT_JSON is not set on this service.',
    });
  });

  it('tells the team everything', async () => {
    const body = await (
      await controller(true)
    ).health({ headers: { authorization: 'Bearer metrics-token-for-tests' } });
    expect(body).toHaveProperty('auth');
    expect(body).toHaveProperty('push');
  });

  it('tells a stranger only whether it is up', async () => {
    const instance = await controller(true);
    for (const request of [
      undefined,
      { headers: {} },
      { headers: { authorization: 'Bearer wrong' } },
    ]) {
      const body = await instance.health(request);
      expect(Object.keys(body).sort()).toEqual([
        'database',
        'mirrorTables',
        'status',
        'timestamp',
      ]);
    }
  });
});
