-- Private audio storage for the rights-cleared VK preview worker.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('kyron-vinyl', 'kyron-vinyl', false, 8388608, array['audio/mpeg']::text[])
on conflict (id) do update set
  name = excluded.name,
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;
