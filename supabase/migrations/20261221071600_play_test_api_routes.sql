create table public.kyron_api_routes (
  project_origin text primary key check (project_origin ~ '^https://[a-z0-9]{20}[.]supabase[.]co$'),
  origins text[] not null check (cardinality(origins) between 1 and 4)
);
alter table public.kyron_api_routes enable row level security;
revoke all on public.kyron_api_routes from public, anon, authenticated, service_role;
grant select on public.kyron_api_routes to anon, authenticated;
create policy read_kyron_routes on public.kyron_api_routes for select to anon, authenticated using (true);
insert into public.kyron_api_routes values ('https://pefbjatktmznwajqehtm.supabase.co',array['https://kyron-play-test-api.onrender.com']);
notify pgrst, 'reload schema';
