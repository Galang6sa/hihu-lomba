-- Akun yang terdaftar sebelum migration pertama diterapkan tidak punya baris
-- profil (trigger on_auth_user_created belum ada saat itu). Tanpa profil,
-- membuat atau bergabung ke tim gagal karena foreign key ke profiles.
-- Aman dijalankan berulang: akun yang sudah punya profil dilewati.
insert into public.profiles (id, display_name, avatar_url)
select
  u.id,
  coalesce(
    u.raw_user_meta_data ->> 'full_name',
    u.raw_user_meta_data ->> 'name',
    split_part(coalesce(u.email, ''), '@', 1)
  ),
  u.raw_user_meta_data ->> 'avatar_url'
from auth.users u
on conflict (id) do nothing;
