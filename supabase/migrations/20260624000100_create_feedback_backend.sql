create extension if not exists pgcrypto with schema extensions;

create table if not exists public.feedback (
  id uuid primary key default gen_random_uuid(),
  message text not null check (length(btrim(message)) > 0),
  image_paths text[] not null default '{}',
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (coalesce(array_length(image_paths, 1), 0) <= 3)
);

alter table public.feedback enable row level security;

drop policy if exists "Anyone can submit feedback" on public.feedback;
create policy "Anyone can submit feedback"
on public.feedback
for insert
to anon, authenticated
with check (
  length(btrim(message)) > 0
  and coalesce(array_length(image_paths, 1), 0) <= 3
);

drop policy if exists "Authenticated users can read feedback" on public.feedback;
create policy "Authenticated users can read feedback"
on public.feedback
for select
to authenticated
using (true);

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'feedback-images',
  'feedback-images',
  false,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp', 'image/heic']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can upload feedback images" on storage.objects;
create policy "Anyone can upload feedback images"
on storage.objects
for insert
to anon, authenticated
with check (
  bucket_id = 'feedback-images'
  and (storage.foldername(name))[1] = 'feedback'
);

drop policy if exists "Authenticated users can read feedback images" on storage.objects;
create policy "Authenticated users can read feedback images"
on storage.objects
for select
to authenticated
using (bucket_id = 'feedback-images');
