-- Tambah NIK unik untuk warga (satu warga satu akun)

alter table public.profiles add column if not exists nik text;
create unique index if not exists profiles_nik_key on public.profiles(nik) where nik is not null;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name, role, region, nik)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data->>'name',''), split_part(new.email,'@',1)),
    coalesce(nullif(new.raw_user_meta_data->>'role',''), 'warga'),
    new.raw_user_meta_data->>'region',
    nullif(new.raw_user_meta_data->>'nik','')
  );
  return new;
end; $$;
