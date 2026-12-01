-- Add the preference already represented by the Settings screen.
alter table public.user_preferences
  add column if not exists daily_digest boolean not null default false;
