update public.kyron_api_routes
set origins = array['https://kyron-play-test-api-77rm.onrender.com']
where project_origin = 'https://pefbjatktmznwajqehtm.supabase.co'
  and origins = array['https://kyron-play-test-api.onrender.com'];
notify pgrst, 'reload schema';
