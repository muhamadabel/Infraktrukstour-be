# InfrastruktOur — Backend (Supabase)

Backend platform InfrastruktOur berbasis **Supabase** (PostgreSQL, Auth, Realtime, Row Level Security).
National IT Competition 2026 · Tim KuraKuraNinja.

Backend tidak berupa server yang di-deploy sendiri, melainkan skema database + kebijakan keamanan yang
dijalankan di atas Supabase. Repo ini menyimpan seluruh migrasi agar backend dapat direproduksi.

## Struktur
```
supabase/
  migrations/
    0001_init.sql        -- tabel, trigger, function, RLS
    0002_add_nik.sql     -- kolom NIK unik untuk warga
  seed.sql               -- data awal (kategori + contoh rencana)
```

## Cara setup (dari nol)
1. Buat project baru di https://supabase.com (region ap-southeast-1 disarankan).
2. Buka **SQL Editor**, jalankan `supabase/migrations/0001_init.sql` lalu `0002_add_nik.sql`.
3. Jalankan `supabase/seed.sql` untuk data awal.
4. Ambil **Project URL** dan **anon/publishable key** dari Settings → API, pasang di `.env.local` frontend.

Atau pakai Supabase CLI:
```
supabase link --project-ref <ref>
supabase db push
```

## Model data
- `profiles` — pengguna (role: warga / pengusul / pemerintah), NIK unik untuk warga.
- `categories` — kategori infrastruktur.
- `projects` — rencana pembangunan (status, anggaran, lokasi lat/lng, iya_count/tidak_count otomatis).
- `votes` — suara warga (IYA/TIDAK, unik per warga per rencana).
- `comments` — argumen warga per kubu (side: iya/tidak).

Trigger `recount_votes` menjaga jumlah suara selalu akurat; trigger `handle_new_user` membuat profil
otomatis saat registrasi. RLS aktif di semua tabel.
