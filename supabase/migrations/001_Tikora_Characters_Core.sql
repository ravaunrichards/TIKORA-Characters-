-- TIKORA Characters Core
-- Isolated character-library schema for the existing TIKORA Supabase project.
-- Commit for controlled review/staging only. Do not apply directly to production.

create table public.tikora_character_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (char_length(name) between 1 and 80),
  description text not null default '',
  parent_id uuid references public.tikora_character_categories(id) on delete restrict,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.tikora_characters (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_by uuid not null references auth.users(id) on delete restrict,
  category_id uuid references public.tikora_character_categories(id) on delete restrict,
  name text not null check (char_length(name) between 1 and 120),
  slug text not null check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  character_type text not null check (character_type in ('realistic_human','cartoon','anime','illustration_2d','character_3d','game_character','fantasy','superhero','animal','historical','fictional','ai_character','other')),
  description text not null default '' check (char_length(description) <= 2000),
  biography text not null default '' check (char_length(biography) <= 10000),
  status text not null default 'draft' check (status in ('draft','published','archived')),
  visibility text not null default 'private' check (visibility in ('private','unlisted','public')),
  metadata jsonb not null default '{}'::jsonb check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, slug),
  unique (id, owner_id),
  check (status <> 'published' or visibility <> 'private')
);

create table public.tikora_character_licenses (
  id uuid primary key default gen_random_uuid(),
  character_id uuid not null,
  owner_id uuid not null,
  license_name text not null check (char_length(license_name) between 1 and 160),
  license_version text,
  rights_holder text,
  source_url text check (source_url is null or source_url ~ '^https?://'),
  attribution_text text not null default '',
  permitted_uses text[] not null default '{}',
  prohibited_uses text[] not null default '{}',
  commercial_use_allowed boolean not null default false,
  redistribution_allowed boolean not null default false,
  review_status text not null default 'pending' check (review_status in ('pending','verified','rejected')),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (id, character_id, owner_id),
  foreign key (character_id, owner_id) references public.tikora_characters(id, owner_id) on delete cascade
);

create table public.tikora_character_permissions (
  id uuid primary key default gen_random_uuid(),
  character_id uuid not null,
  owner_id uuid not null,
  grantee_id uuid not null references auth.users(id) on delete cascade,
  permission_level text not null default 'viewer' check (permission_level = 'viewer'),
  created_at timestamptz not null default now(),
  unique (character_id, grantee_id),
  foreign key (character_id, owner_id) references public.tikora_characters(id, owner_id) on delete cascade,
  check (owner_id <> grantee_id)
);

create table public.tikora_character_assets (
  id uuid primary key default gen_random_uuid(),
  character_id uuid not null,
  owner_id uuid not null,
  license_id uuid,
  asset_kind text not null check (asset_kind in ('image','thumbnail','preview','model_3d','texture','animation','audio','voice_sample','document','other')),
  storage_path text not null unique check (char_length(storage_path) between 1 and 1024),
  mime_type text not null check (char_length(mime_type) between 1 and 160),
  file_size_bytes bigint not null check (file_size_bytes between 1 and 104857600),
  sha256 text check (sha256 is null or sha256 ~ '^[a-f0-9]{64}$'),
  version_number integer not null default 1 check (version_number > 0),
  processing_status text not null default 'pending' check (processing_status in ('pending','ready','quarantined','rejected')),
  access_level text not null default 'private' check (access_level in ('private','public')),
  metadata jsonb not null default '{}'::jsonb check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (character_id, owner_id) references public.tikora_characters(id, owner_id) on delete restrict,
  foreign key (license_id, character_id, owner_id) references public.tikora_character_licenses(id, character_id, owner_id) on delete restrict,
  check (
    array_length(string_to_array(storage_path, '/'), 1) = 4
    and split_part(storage_path, '/', 1) = owner_id::text
    and split_part(storage_path, '/', 2) = character_id::text
    and split_part(storage_path, '/', 3) = id::text
    and split_part(storage_path, '/', 4) <> ''
  )
);

create table public.tikora_character_versions (
  id uuid primary key default gen_random_uuid(),
  character_id uuid not null,
  owner_id uuid not null,
  version_number integer not null check (version_number > 0),
  snapshot jsonb not null check (jsonb_typeof(snapshot) = 'object'),
  change_summary text not null default '' check (char_length(change_summary) <= 2000),
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (character_id, version_number),
  foreign key (character_id, owner_id) references public.tikora_characters(id, owner_id) on delete cascade
);

create table public.tikora_character_collections (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 100),
  description text not null default '' check (char_length(description) <= 1000),
  visibility text not null default 'private' check (visibility in ('private','unlisted','public')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, owner_id)
);

create table public.tikora_character_collection_items (
  id uuid primary key default gen_random_uuid(),
  collection_id uuid not null,
  character_id uuid not null,
  owner_id uuid not null,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  unique (collection_id, character_id),
  foreign key (collection_id, owner_id) references public.tikora_character_collections(id, owner_id) on delete cascade,
  foreign key (character_id, owner_id) references public.tikora_characters(id, owner_id) on delete cascade
);

create index tikora_characters_owner_updated_idx on public.tikora_characters(owner_id, updated_at desc);
create index tikora_characters_public_discovery_idx on public.tikora_characters(category_id, created_at desc) where status = 'published' and visibility = 'public';
create index tikora_characters_type_idx on public.tikora_characters(character_type);
create index tikora_character_permissions_grantee_idx on public.tikora_character_permissions(grantee_id, character_id);
create index tikora_character_licenses_character_idx on public.tikora_character_licenses(character_id, created_at desc);
create index tikora_character_assets_character_idx on public.tikora_character_assets(character_id, created_at desc);
create index tikora_character_assets_owner_idx on public.tikora_character_assets(owner_id, created_at desc);
create index tikora_character_versions_character_idx on public.tikora_character_versions(character_id, version_number desc);
create index tikora_character_collection_items_owner_idx on public.tikora_character_collection_items(owner_id, collection_id, position);

alter table public.tikora_character_categories enable row level security;
alter table public.tikora_characters enable row level security;
alter table public.tikora_character_licenses enable row level security;
alter table public.tikora_character_permissions enable row level security;
alter table public.tikora_character_assets enable row level security;
alter table public.tikora_character_versions enable row level security;
alter table public.tikora_character_collections enable row level security;
alter table public.tikora_character_collection_items enable row level security;

revoke all on public.tikora_character_categories, public.tikora_characters, public.tikora_character_licenses, public.tikora_character_permissions, public.tikora_character_assets, public.tikora_character_versions, public.tikora_character_collections, public.tikora_character_collection_items from anon, public;
grant select on public.tikora_character_categories to authenticated;
grant select, insert, update, delete on public.tikora_characters, public.tikora_character_licenses, public.tikora_character_permissions, public.tikora_character_assets, public.tikora_character_collections, public.tikora_character_collection_items to authenticated;
grant select, insert on public.tikora_character_versions to authenticated;
grant all on public.tikora_character_categories, public.tikora_characters, public.tikora_character_licenses, public.tikora_character_permissions, public.tikora_character_assets, public.tikora_character_versions, public.tikora_character_collections, public.tikora_character_collection_items to service_role;

create policy "TIKORA character categories are readable by signed-in users" on public.tikora_character_categories
for select to authenticated using (is_active);

create policy "Users can read owned shared or public TIKORA characters" on public.tikora_characters
for select to authenticated using (
  owner_id = (select auth.uid())
  or (status = 'published' and visibility = 'public')
  or exists (select 1 from public.tikora_character_permissions p where p.character_id = id and p.grantee_id = (select auth.uid()))
);

create policy "Users can create private TIKORA character drafts" on public.tikora_characters
for insert to authenticated with check (
  owner_id = (select auth.uid()) and created_by = (select auth.uid())
  and status = 'draft' and visibility = 'private'
);

create policy "Owners can update private TIKORA character drafts" on public.tikora_characters
for update to authenticated
using (owner_id = (select auth.uid()) and status = 'draft' and visibility = 'private')
with check (owner_id = (select auth.uid()) and created_by = (select auth.uid()) and status = 'draft' and visibility = 'private');

create policy "Owners can delete their TIKORA characters" on public.tikora_characters
for delete to authenticated using (owner_id = (select auth.uid()));

create policy "Users can read character licenses they can access" on public.tikora_character_licenses
for select to authenticated using (
  owner_id = (select auth.uid())
  or exists (select 1 from public.tikora_character_permissions p where p.character_id = tikora_character_licenses.character_id and p.grantee_id = (select auth.uid()))
);

create policy "Owners can register pending character licenses" on public.tikora_character_licenses
for insert to authenticated with check (
  owner_id = (select auth.uid()) and review_status = 'pending'
  and reviewed_at is null and commercial_use_allowed = false and redistribution_allowed = false
);

create policy "Owners can edit pending character licenses" on public.tikora_character_licenses
for update to authenticated
using (owner_id = (select auth.uid()) and review_status = 'pending')
with check (owner_id = (select auth.uid()) and review_status = 'pending' and reviewed_at is null and commercial_use_allowed = false and redistribution_allowed = false);

create policy "Owners can delete pending character licenses" on public.tikora_character_licenses
for delete to authenticated using (owner_id = (select auth.uid()) and review_status = 'pending');

create policy "Users can read their character permission grants" on public.tikora_character_permissions
for select to authenticated using (owner_id = (select auth.uid()) or grantee_id = (select auth.uid()));

create policy "Owners can grant character viewer access" on public.tikora_character_permissions
for insert to authenticated with check (owner_id = (select auth.uid()) and permission_level = 'viewer');

create policy "Owners can update character viewer grants" on public.tikora_character_permissions
for update to authenticated using (owner_id = (select auth.uid()))
with check (owner_id = (select auth.uid()) and permission_level = 'viewer');

create policy "Owners can revoke character viewer grants" on public.tikora_character_permissions
for delete to authenticated using (owner_id = (select auth.uid()));

create policy "Users can read accessible character assets" on public.tikora_character_assets
for select to authenticated using (
  owner_id = (select auth.uid())
  or exists (select 1 from public.tikora_character_permissions p where p.character_id = tikora_character_assets.character_id and p.grantee_id = (select auth.uid()))
  or (
    access_level = 'public' and processing_status = 'ready'
    and exists (select 1 from public.tikora_characters c where c.id = tikora_character_assets.character_id and c.status = 'published' and c.visibility = 'public')
  )
);

create policy "Owners can register pending character assets" on public.tikora_character_assets
for insert to authenticated with check (
  owner_id = (select auth.uid()) and processing_status = 'pending'
  and exists (select 1 from public.tikora_characters c where c.id = character_id and c.owner_id = (select auth.uid()) and c.status = 'draft' and c.visibility = 'private')
);

create policy "Owners can edit pending character assets" on public.tikora_character_assets
for update to authenticated using (owner_id = (select auth.uid()) and processing_status = 'pending')
with check (owner_id = (select auth.uid()) and processing_status = 'pending'
  and exists (select 1 from public.tikora_characters c where c.id = character_id and c.owner_id = (select auth.uid())));

create policy "Owners can delete their character assets" on public.tikora_character_assets
for delete to authenticated using (owner_id = (select auth.uid()));

create policy "Users can read accessible character versions" on public.tikora_character_versions
for select to authenticated using (
  owner_id = (select auth.uid())
  or exists (select 1 from public.tikora_character_permissions p where p.character_id = tikora_character_versions.character_id and p.grantee_id = (select auth.uid()))
);

create policy "Owners can create character versions" on public.tikora_character_versions
for insert to authenticated with check (
  owner_id = (select auth.uid()) and created_by = (select auth.uid())
  and exists (select 1 from public.tikora_characters c where c.id = character_id and c.owner_id = (select auth.uid()))
);

create policy "Users can manage their character collections" on public.tikora_character_collections
for all to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

create policy "Users can manage items in their own character collections" on public.tikora_character_collection_items
for all to authenticated using (owner_id = (select auth.uid())) with check (
  owner_id = (select auth.uid())
  and exists (select 1 from public.tikora_character_collections c where c.id = collection_id and c.owner_id = (select auth.uid()))
  and exists (select 1 from public.tikora_characters c where c.id = character_id and c.owner_id = (select auth.uid()))
);

insert into public.tikora_character_categories (slug, name, description, sort_order) values
('realistic-humans','Realistic Humans','Photorealistic and stylized human character designs.',10),
('cartoon','Cartoon Characters','Illustrated and animated cartoon characters.',20),
('anime','Anime Characters','Anime and manga-inspired original characters.',30),
('2d-illustration','2D Illustrations','Flat, painted, vector, and illustrated characters.',40),
('3d-characters','3D Characters','Three-dimensional character models and digital doubles.',50),
('game-characters','Game Characters','Original characters designed for interactive games.',60),
('fantasy','Fantasy Characters','Mythical, magical, and imaginative characters.',70),
('superheroes','Superhero Characters','Original hero, vigilante, and super-powered designs.',80),
('animals','Animal Characters','Realistic and stylized animal characters.',90),
('historical','Historical Characters','Historically inspired and period-based characters.',100),
('fictional','Fictional Characters','Original fictional personas and story characters.',110),
('ai-characters','AI Characters','AI-driven virtual personalities and avatars.',120)
on conflict (slug) do nothing;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('tikora-characters','tikora-characters',false,104857600,array[
'image/jpeg','image/png','image/webp','image/gif',
'model/gltf-binary','model/gltf+json',
'audio/mpeg','audio/ogg','audio/wav','audio/mp4',
'video/mp4','video/webm'
]::text[])
on conflict (id) do nothing;

do $$
begin
  if exists (select 1 from storage.buckets where id = 'tikora-characters' and public = true) then
    raise exception 'The tikora-characters bucket already exists as public. Review manually; this migration will not silently change its visibility.';
  end if;
end
$$;

create policy "TIKORA character owners can read authorized character files" on storage.objects
for select to authenticated using (
  bucket_id = 'tikora-characters'
  and exists (
    select 1 from public.tikora_character_assets a
    join public.tikora_characters c on c.id = a.character_id
    where a.storage_path = name
      and (storage.foldername(name))[1] = a.owner_id::text
      and (storage.foldername(name))[2] = a.character_id::text
      and (storage.foldername(name))[3] = a.id::text
      and (
      a.owner_id = (select auth.uid())
      or (a.access_level = 'public' and a.processing_status = 'ready' and c.status = 'published' and c.visibility = 'public')
      or exists (select 1 from public.tikora_character_permissions p where p.character_id = a.character_id and p.grantee_id = (select auth.uid()))
    )
  )
);

create policy "TIKORA character owners can upload registered character files" on storage.objects
for insert to authenticated with check (
  bucket_id = 'tikora-characters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (
    select 1 from public.tikora_character_assets a
    where a.storage_path = name and a.owner_id = (select auth.uid())
      and a.processing_status = 'pending'
      and (storage.foldername(name))[2] = a.character_id::text
      and (storage.foldername(name))[3] = a.id::text
  )
);

create policy "TIKORA character owners can update registered character files" on storage.objects
for update to authenticated
using (
  bucket_id = 'tikora-characters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (select 1 from public.tikora_character_assets a where a.storage_path = name and a.owner_id = (select auth.uid()) and (storage.foldername(name))[2] = a.character_id::text and (storage.foldername(name))[3] = a.id::text)
)
with check (
  bucket_id = 'tikora-characters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (select 1 from public.tikora_character_assets a where a.storage_path = name and a.owner_id = (select auth.uid()) and (storage.foldername(name))[2] = a.character_id::text and (storage.foldername(name))[3] = a.id::text)
);

create policy "TIKORA character owners can delete registered character files" on storage.objects
for delete to authenticated using (
  bucket_id = 'tikora-characters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (select 1 from public.tikora_character_assets a where a.storage_path = name and a.owner_id = (select auth.uid()))
);
