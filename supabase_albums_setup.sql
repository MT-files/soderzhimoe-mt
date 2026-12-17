-- Портфолио: публичное чтение альбомов и файлов, запись только для администратора.
-- Перед запуском замени UUID_АДМИНИСТРАТОРА на ID из Supabase → Authentication → Users.
-- Не вставляй сюда пароль, service_role key или секретный ключ.

create table if not exists public.portfolio_albums (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 60),
  slug text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.portfolio_media (
  id uuid primary key default gen_random_uuid(),
  storage_path text not null unique,
  album_id uuid references public.portfolio_albums(id) on delete set null,
  content_type text not null,
  created_at timestamptz not null default now()
);

alter table public.portfolio_albums enable row level security;
alter table public.portfolio_media enable row level security;

grant select on public.portfolio_albums, public.portfolio_media to anon, authenticated;
grant insert, update, delete on public.portfolio_albums, public.portfolio_media to authenticated;

drop policy if exists "Portfolio albums public read" on public.portfolio_albums;
create policy "Portfolio albums public read"
on public.portfolio_albums for select
to anon, authenticated
using (true);

drop policy if exists "Portfolio albums admin insert" on public.portfolio_albums;
create policy "Portfolio albums admin insert"
on public.portfolio_albums for insert
to authenticated
with check (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid);

drop policy if exists "Portfolio albums admin update" on public.portfolio_albums;
create policy "Portfolio albums admin update"
on public.portfolio_albums for update
to authenticated
using (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid)
with check (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid);

drop policy if exists "Portfolio albums admin delete" on public.portfolio_albums;
create policy "Portfolio albums admin delete"
on public.portfolio_albums for delete
to authenticated
using (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid);

drop policy if exists "Portfolio media public read" on public.portfolio_media;
create policy "Portfolio media public read"
on public.portfolio_media for select
to anon, authenticated
using (true);

drop policy if exists "Portfolio media admin insert" on public.portfolio_media;
create policy "Portfolio media admin insert"
on public.portfolio_media for insert
to authenticated
with check (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid);

drop policy if exists "Portfolio media admin update" on public.portfolio_media;
create policy "Portfolio media admin update"
on public.portfolio_media for update
to authenticated
using (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid)
with check (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid);

drop policy if exists "Portfolio media admin delete" on public.portfolio_media;
create policy "Portfolio media admin delete"
on public.portfolio_media for delete
to authenticated
using (auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid);

-- Администратор может просматривать список объектов Storage (нужно для импорта старых загрузок).
drop policy if exists "Media admin view" on storage.objects;
create policy "Media admin view"
on storage.objects for select
to authenticated
using (
  bucket_id = 'Media'
  and auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid
);

-- Storage: загрузка и удаление доступны только указанному администратору.
drop policy if exists "Media admin upload" on storage.objects;
create policy "Media admin upload"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'Media'
  and auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid
);

drop policy if exists "Media admin delete" on storage.objects;
create policy "Media admin delete"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'Media'
  and auth.uid() = '1f8fa212-1d70-4a85-a97f-d6d323dae662'::uuid
);

-- ВАЖНО: bucket Media должен оставаться Public, чтобы публичные ссылки на медиа открывались.
