-- InfrastruktOur — skema awal (tabel, function, trigger, RLS)

-- ===== TABLES =====
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  role text not null default 'warga' check (role in ('warga','pengusul','pemerintah')),
  region text,
  lat double precision,
  lng double precision,
  created_at timestamptz not null default now()
);

create table public.categories (
  id text primary key,
  name text not null,
  slug text unique not null,
  color text not null default '#6e726e',
  icon text not null default 'LayoutGrid',
  sort int not null default 0
);

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  budget bigint not null default 0,
  category_id text references public.categories(id) on delete set null,
  region text not null default '',
  lat double precision,
  lng double precision,
  status text not null default 'usulan' check (status in ('usulan','disetujui','dikerjakan','selesai','ditolak','revisi')),
  origin text not null default 'pengusul' check (origin in ('pengusul','warga','pemerintah')),
  created_by uuid references public.profiles(id) on delete set null,
  decision_note text,
  iya_count int not null default 0,
  tidak_count int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.votes (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  choice text not null check (choice in ('iya','tidak')),
  created_at timestamptz not null default now(),
  unique (project_id, user_id)
);

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  side text not null check (side in ('iya','tidak')),
  body text not null,
  created_at timestamptz not null default now()
);

create index projects_category_idx on public.projects(category_id);
create index projects_status_idx on public.projects(status);
create index votes_project_idx on public.votes(project_id);
create index comments_project_idx on public.comments(project_id);

-- ===== FUNCTIONS & TRIGGERS =====
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name, role, region)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data->>'name',''), split_part(new.email,'@',1)),
    coalesce(nullif(new.raw_user_meta_data->>'role',''), 'warga'),
    new.raw_user_meta_data->>'region'
  );
  return new;
end; $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;

create trigger projects_touch_updated
  before update on public.projects
  for each row execute function public.touch_updated_at();

create or replace function public.recount_votes()
returns trigger language plpgsql security definer set search_path = public as $$
declare pid uuid;
begin
  pid := coalesce(new.project_id, old.project_id);
  update public.projects p set
    iya_count = (select count(*) from public.votes where project_id = pid and choice='iya'),
    tidak_count = (select count(*) from public.votes where project_id = pid and choice='tidak')
  where p.id = pid;
  return null;
end; $$;

create trigger votes_recount
  after insert or update or delete on public.votes
  for each row execute function public.recount_votes();

-- ===== ROW LEVEL SECURITY =====
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.projects enable row level security;
alter table public.votes enable row level security;
alter table public.comments enable row level security;

create policy "profiles_read" on public.profiles for select using (true);
create policy "profiles_update_own" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

create policy "categories_read" on public.categories for select using (true);

create policy "projects_read" on public.projects for select using (true);
create policy "projects_insert" on public.projects for insert to authenticated with check (auth.uid() = created_by);
create policy "projects_update" on public.projects for update to authenticated using (
  auth.uid() = created_by or exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'pemerintah')
);

create policy "votes_read" on public.votes for select using (true);
create policy "votes_insert" on public.votes for insert to authenticated with check (auth.uid() = user_id);
create policy "votes_update_own" on public.votes for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "votes_delete_own" on public.votes for delete to authenticated using (auth.uid() = user_id);

create policy "comments_read" on public.comments for select using (true);
create policy "comments_insert" on public.comments for insert to authenticated with check (auth.uid() = user_id);

-- ===== REALTIME =====
alter publication supabase_realtime add table public.projects, public.votes, public.comments;
