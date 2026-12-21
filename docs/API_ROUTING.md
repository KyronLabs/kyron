# Remote API routing

The app reads the ordered origins from its own Supabase project on launch and
every five minutes. Only the database owner should edit this credential trust
list. Never add a third-party host without verifying ownership and deployment.
Use one to four distinct bare HTTPS origins without trailing slashes.
Keep control of retired domains while cached clients can still use them.

Deploy the health handler on each server first. GET /health?routing=1 must
return status ok, database reachable, and issuer equal to the build's Supabase
URL followed by /auth/v1. The issuer check detects configuration mistakes.
It does not prove ownership. Only the project administrator authorizes origins.

In the Play Test project's SQL editor, change the origins column on the
kyron_api_routes row for https://pefbjatktmznwajqehtm.supabase.co. Put the preferred
host first. Verify the backup independently before switching. Restore the original
array to roll back. Never delete the row to roll back. Clients can use a last
verified route from secure storage for up to 24 hours on startup. An active
client retains its last configuration if Supabase is unreachable. Removing an
origin in a valid update blocks new requests to it when the client refreshes.

For production promotion provision the same table in the production project
with its own project_origin and production-only origins. The included migration
seeds only the Play Test project. Existing installed clients require an update.
Scheduled jobs, server webhooks and provider callbacks have independent URLs.

Exercise with two test deployments. Disconnect the primary and verify a GET
retries once on the standby, a POST is never replayed by failover, and the
realtime connection moves. Restore the primary and verify automatic recovery.
