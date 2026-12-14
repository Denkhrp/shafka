-- Supabase Storage для фото речей і аватарів.
-- Виконати в Supabase Dashboard -> SQL Editor.

-- 1. Публічний bucket: ліміт 5 МБ, лише зображення.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'wardrobe-photos',
  'wardrobe-photos',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- 2. Політики для ролі anon (застосунок використовує anon-ключ,
--    авторизація виконується у Firebase, тому Supabase-користувачів немає).

-- Читання за публічним посиланням (Image.network).
create policy "wardrobe-photos: public read"
on storage.objects for select
to anon
using (bucket_id = 'wardrobe-photos');

-- Завантаження лише у папки items/ та avatars/.
create policy "wardrobe-photos: anon upload"
on storage.objects for insert
to anon
with check (
  bucket_id = 'wardrobe-photos'
  and (storage.foldername(name))[1] in ('items', 'avatars')
);

-- Видалення (заміна фото, видалення речі).
create policy "wardrobe-photos: anon delete"
on storage.objects for delete
to anon
using (
  bucket_id = 'wardrobe-photos'
  and (storage.foldername(name))[1] in ('items', 'avatars')
);
