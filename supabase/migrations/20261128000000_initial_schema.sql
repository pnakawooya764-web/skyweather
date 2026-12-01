-- Sky Weather initial schema. Apply with Supabase CLI or SQL Editor.
create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end;
$$;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  profile_image_url text,
  country text,
  city text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  temperature_unit text not null default 'celsius' check (temperature_unit in ('celsius','fahrenheit')),
  wind_speed_unit text not null default 'km/h' check (wind_speed_unit in ('km/h','m/s','mph')),
  notifications_enabled boolean not null default true,
  severe_weather_notifications boolean not null default true,
  heavy_rain_notifications boolean not null default true,
  thunderstorm_notifications boolean not null default true,
  high_uv_notifications boolean not null default true,
  location_enabled boolean not null default false,
  preferred_city text,
  preferred_country text,
  theme text not null default 'system' check (theme in ('light','dark','system')),
  language text not null default 'en',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.favorite_cities (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  city_name text not null check (length(trim(city_name)) between 1 and 120), country text,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180), created_at timestamptz not null default now(),
  unique (user_id, city_name, country)
);

create table public.weather_history (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  city_name text not null, country text, temperature double precision, weather_condition text,
  humidity integer check (humidity between 0 and 100), wind_speed double precision,
  recorded_at timestamptz not null default now(), unique(user_id, city_name, recorded_at)
);

create table public.weather_alerts (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  city_name text not null, alert_type text not null check(alert_type in ('severe_weather','heavy_rain','thunderstorm','high_uv')),
  title text not null, description text, severity text check(severity in ('minor','moderate','severe','extreme')),
  starts_at timestamptz, ends_at timestamptz, is_read boolean not null default false, created_at timestamptz not null default now()
);

create table public.device_tokens (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  device_token text not null, platform text not null check(platform in ('ios','android','web','other')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(user_id, device_token)
);

create index favorite_cities_user_idx on public.favorite_cities(user_id);
create index weather_history_user_time_idx on public.weather_history(user_id, recorded_at desc);
create index weather_alerts_user_time_idx on public.weather_alerts(user_id, created_at desc);
create index weather_alerts_unread_idx on public.weather_alerts(user_id) where not is_read;
create index device_tokens_user_idx on public.device_tokens(user_id);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id, full_name, email) values(new.id, coalesce(new.raw_user_meta_data->>'full_name',''), coalesce(new.email,''));
  insert into public.user_preferences(user_id) values(new.id);
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
create trigger profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();
create trigger preferences_updated_at before update on public.user_preferences for each row execute function public.set_updated_at();
create trigger device_tokens_updated_at before update on public.device_tokens for each row execute function public.set_updated_at();

do $$ declare t text; begin
  foreach t in array array['user_preferences','favorite_cities','weather_history','weather_alerts','device_tokens'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy %I on public.%I for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()))', t || '_owner_all', t);
  end loop;
end $$;
alter table public.profiles enable row level security;
create policy profiles_owner_all on public.profiles for all to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('profile-pictures','profile-pictures',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;
create policy profile_pictures_read_own on storage.objects for select to authenticated using (bucket_id = 'profile-pictures' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy profile_pictures_insert_own on storage.objects for insert to authenticated with check (bucket_id = 'profile-pictures' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy profile_pictures_update_own on storage.objects for update to authenticated using (bucket_id = 'profile-pictures' and (storage.foldername(name))[1] = (select auth.uid())::text) with check (bucket_id = 'profile-pictures' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy profile_pictures_delete_own on storage.objects for delete to authenticated using (bucket_id = 'profile-pictures' and (storage.foldername(name))[1] = (select auth.uid())::text);
