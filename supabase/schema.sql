-- =====================================================================
-- Bhimoju Adithi · portfolio CMS
-- ALREADY APPLIED to project nvbnfmceocwmmbtifvon. Kept here as a record,
-- and to rebuild the database in a new project if ever needed
-- (Dashboard → SQL Editor → paste → Run). Safe to run again.
-- =====================================================================

-- ---------- Admins ----------------------------------------------------
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;
drop policy if exists "admins read own row" on public.admins;
create policy "admins read own row" on public.admins
  for select to authenticated using (user_id = (select auth.uid()));

-- The admin check lives in a private schema so it is not callable through the API.
create schema if not exists private;
grant usage on schema private to anon, authenticated;
create or replace function private.is_admin()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.admins where user_id = auth.uid()); $$;
revoke all on function private.is_admin() from public;
grant execute on function private.is_admin() to anon, authenticated;

-- ---------- Site settings (one row of JSON) ---------------------------
create table if not exists public.site_settings (
  id int primary key default 1 check (id = 1),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- ---------- Lists ----------------------------------------------------
create table if not exists public.projects (
  id bigint generated always as identity primary key,
  title text not null, title_line1 text, title_line2 text, platform text,
  status text not null default 'in_progress' check (status in ('streaming','in_progress','released')),
  note text, image_url text,
  gradient text default 'linear-gradient(150deg,#ffc21a,#ff6a1a 45%,#ff2d55)',
  sort int not null default 0, published boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.credits (
  id bigint generated always as identity primary key,
  category text not null default 'serial' check (category in ('serial','commercial','other')),
  title text not null, description text, image_url text,
  gradient text default 'linear-gradient(160deg,#ff6a1a,#ff2d55)',
  art text default 'tv' check (art in ('tv','gem','home')),
  sort int not null default 0, published boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.media (
  id bigint generated always as identity primary key,
  type text not null default 'still' check (type in ('still','reel')),
  image_url text, video_url text, link_url text, caption text,
  in_gallery boolean not null default true,
  in_expressions boolean not null default false,
  in_instagram boolean not null default false,
  sort int not null default 0, published boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.skills (
  id bigint generated always as identity primary key,
  title text not null, description text,
  color_from text default '#ffc21a', color_to text default '#ff6a1a',
  sort int not null default 0, published boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.highlights (
  id bigint generated always as identity primary key,
  label text not null, image_url text,
  sort int not null default 0, published boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------- Table privileges (RLS below decides which rows) ------------
grant usage on schema public to anon, authenticated;
grant select on public.site_settings, public.projects, public.credits, public.media, public.skills, public.highlights to anon, authenticated;
grant insert, update, delete on public.site_settings, public.projects, public.credits, public.media, public.skills, public.highlights to authenticated;
grant select on public.admins to authenticated;

-- ---------- Row level security ----------------------------------------
-- Visitors read published rows; only admins insert, update or delete.
do $$
declare t text;
begin
  foreach t in array array['projects','credits','media','skills','highlights'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "public read" on public.%I', t);
    execute format('create policy "public read" on public.%I for select using (published or (select private.is_admin()))', t);
    execute format('drop policy if exists "admin insert" on public.%I', t);
    execute format('create policy "admin insert" on public.%I for insert to authenticated with check ((select private.is_admin()))', t);
    execute format('drop policy if exists "admin update" on public.%I', t);
    execute format('create policy "admin update" on public.%I for update to authenticated using ((select private.is_admin())) with check ((select private.is_admin()))', t);
    execute format('drop policy if exists "admin delete" on public.%I', t);
    execute format('create policy "admin delete" on public.%I for delete to authenticated using ((select private.is_admin()))', t);
  end loop;
end $$;

alter table public.site_settings enable row level security;
drop policy if exists "public read" on public.site_settings;
create policy "public read" on public.site_settings for select using (true);
drop policy if exists "admin insert" on public.site_settings;
create policy "admin insert" on public.site_settings for insert to authenticated with check ((select private.is_admin()));
drop policy if exists "admin update" on public.site_settings;
create policy "admin update" on public.site_settings for update to authenticated using ((select private.is_admin())) with check ((select private.is_admin()));

-- ---------- Storage bucket for uploads --------------------------------
-- Public bucket: files are viewable by URL; only admins can upload or delete.
insert into storage.buckets (id, name, public) values ('media', 'media', true) on conflict (id) do nothing;
drop policy if exists "media admin insert" on storage.objects;
create policy "media admin insert" on storage.objects for insert to authenticated with check (bucket_id = 'media' and (select private.is_admin()));
drop policy if exists "media admin update" on storage.objects;
create policy "media admin update" on storage.objects for update to authenticated using (bucket_id = 'media' and (select private.is_admin()));
drop policy if exists "media admin delete" on storage.objects;
create policy "media admin delete" on storage.objects for delete to authenticated using (bucket_id = 'media' and (select private.is_admin()));

-- ---------- Seed content (only into empty tables) ---------------------
insert into public.site_settings (id, data) values (1, $json${
  "first_name": "Bhimoju",
  "last_name": "Adithi",
  "short_name": "Adithi",
  "eyebrow": "Act. Dance. Shine.",
  "roles": ["CHILD ARTIST", "ACTING", "DANCING"],
  "hero_lede": "A young performer from Hyderabad with films, television serials and commercials already on her reel — and a big love for the camera.",
  "hero_image": "img/hero.webp",
  "chip_streaming": "ZEE5 · ETV Win",
  "chip_filming": "Mahankhali Shiva",
  "about_text": "Bhimoju Adithi is a talented young child artist from Hyderabad, Telangana, with a passion for *acting* and *dancing*. She has worked in films, television serials and commercial advertisements. With her enthusiasm for performing and *love for the camera,* Adithi keeps exploring exciting new opportunities in the entertainment industry.",
  "about_image": "img/legends.webp",
  "about_caption": "Striking a pose among Telugu cinema's greats",
  "dob": "2020-06-22",
  "location": "Uppal, Hyderabad, Telangana",
  "profession": "Child Artist",
  "interests": ["Acting", "Dancing", "Performing Arts"],
  "marquee": ["Acting", "Dancing", "Films", "Web Series", "TV Serials", "Commercials", "Hyderabad", "Child Artist"],
  "instagram_url": "https://www.instagram.com/cutiepie_adithi",
  "instagram_handle": "cutiepie_adithi",
  "instagram_bio": "Acting · Dancing\nFilms · Web series · TV serials · Ads\nHyderabad · Managed by parent",
  "instagram_avatar": "img/s-banner.webp",
  "youtube_url": "https://youtube.com/@itmeadithi",
  "youtube_handle": "itmeadithi",
  "casting_title": "Young talent, *big dreams.*",
  "casting_text": "Adithi is open to suitable opportunities in Telugu movies, web series, television serials, commercials and other entertainment projects.",
  "opportunities": ["Telugu movies", "Web series", "TV serials", "Commercials", "Entertainment projects"],
  "managed_by": "Parent / Guardian",
  "based_in": "Hyderabad, Telangana",
  "languages": "Telugu",
  "phone": "",
  "email": ""
}$json$::jsonb)
on conflict (id) do nothing;

insert into public.projects (title, title_line1, title_line2, platform, status, note, image_url, gradient, sort)
select * from (values
  ('Rudravanam PS','Rudravanam','PS','ZEE5','streaming','A Telugu ZEE5 Original, streaming now.','img/rudravanam.webp','linear-gradient(150deg,#ffc21a,#ff6a1a 45%,#ff2d55)',1),
  ('Nijame Rujuvainadhi','Nijame','Rujuvainadhi','ETV Win','streaming','A WIN Minis series, streaming on ETV Win.','img/nijame.webp','linear-gradient(150deg,#ff2d55,#d83bd0 50%,#6a3cff)',2),
  ('Mahankhali Shiva','Mahankhali','Shiva','Feature','in_progress','Currently in progress.',null,'linear-gradient(150deg,#6a3cff,#2f5bff 50%,#0bb3d9)',3),
  ('Trial and Error','Trial and','Error','Feature','in_progress','Currently in progress.',null,'linear-gradient(150deg,#d83bd0,#ff6a1a 55%,#ffc21a)',4)
) v where not exists (select 1 from public.projects);

insert into public.credits (category, title, description, image_url, gradient, art, sort)
select * from (values
  ('serial','Pape Maa Jivana Jyothi','Telugu television serial.','img/paape.webp','linear-gradient(160deg,#ff6a1a,#ff2d55)','tv',1),
  ('serial','Podarillu','Telugu television serial.','img/podarillu.webp','linear-gradient(160deg,#d83bd0,#6a3cff)','tv',2),
  ('commercial','Goyas Jewellery','Jewellery advertisement.',null,'linear-gradient(160deg,#ffc21a,#ff6a1a)','gem',3),
  ('commercial','EIPL Cornerstone','Real estate advertisement.','img/eipl.webp','linear-gradient(160deg,#2f5bff,#6a3cff 60%,#d83bd0)','home',4)
) v where not exists (select 1 from public.credits);

insert into public.media (type, image_url, caption, in_gallery, in_expressions, in_instagram, sort)
select * from (values
  ('still','img/s-festive.webp','Festive portrait',true,false,true,1),
  ('still','img/s-legends.webp','Among Telugu cinema''s greats',true,false,true,2),
  ('still','img/x1.webp','Candid smile',true,true,true,3),
  ('still','img/s-paape.webp','On screen in Paape Maa Jeevana Jyothi',true,false,true,4),
  ('still','img/x2.webp','All giggles',true,true,true,5),
  ('still','img/s-banner.webp','Portrait shoot',true,false,true,6),
  ('still','img/x3.webp','Looking up',true,true,true,7),
  ('still','img/hero.webp','Festive lehenga',true,false,false,8),
  ('still','img/x4.webp','Soft smile',true,true,true,9),
  ('still','img/rudravanam.webp','Rudravanam PS',false,false,true,10),
  ('still','img/nijame.webp','Nijame Rujuvainadhi',false,false,true,11),
  ('still','img/paape.webp','Pape Maa Jivana Jyothi',false,false,true,12)
) v where not exists (select 1 from public.media);

insert into public.skills (title, description, color_from, color_to, sort)
select * from (values
  ('Acting & expressions','Natural, expressive reactions that read beautifully on camera.','#ffc21a','#ff6a1a',1),
  ('Dancing & performance','Rhythm, energy and joy in every move.','#ff2d55','#d83bd0',2),
  ('On-screen performance','Comfortable on set, with lights, crew and retakes.','#d83bd0','#6a3cff',3),
  ('Learning new roles','Enthusiastic about new characters and new challenges.','#6a3cff','#2f5bff',4)
) v where not exists (select 1 from public.skills);

insert into public.highlights (label, image_url, sort)
select * from (values
  ('Shoots','img/s-banner.webp',1),
  ('Dance','img/s-legends.webp',2),
  ('Sets','img/s-paape.webp',3),
  ('Ads','img/eipl.webp',4),
  ('Smiles','img/x2.webp',5)
) v where not exists (select 1 from public.highlights);

-- =====================================================================
-- LAST STEP — make yourself an admin.
-- 1. Dashboard → Authentication → Users → Add user → Create new user
--    (enter the admin email + password, tick "Auto Confirm User").
-- 2. Replace the email below and run just this line:
--
--   insert into public.admins (user_id)
--   select id from auth.users where email = 'you@example.com'
--   on conflict do nothing;
--
-- 3. Recommended: Authentication → Sign In / Providers → turn OFF
--    "Allow new users to sign up", so nobody else can create an account.
-- =====================================================================
