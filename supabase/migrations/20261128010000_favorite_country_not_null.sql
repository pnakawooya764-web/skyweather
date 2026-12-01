-- Normalize missing country names so the favorite-city unique constraint
-- prevents duplicate rows even when the city was originally saved without a country.
-- This is intentionally fail-safe: it does not delete or merge existing user rows.
do $$
begin
  if exists (
    select 1
    from public.favorite_cities
    where country is null or country = ''
    group by user_id, city_name
    having count(*) > 1
  ) then
    raise exception 'Duplicate missing-country favorites exist. Review and merge those rows before rerunning this migration.';
  end if;
end;
$$;

update public.favorite_cities set country = '' where country is null;
alter table public.favorite_cities alter column country set default '';
alter table public.favorite_cities alter column country set not null;

comment on column public.favorite_cities.country is
  'Normalized to the empty string when unknown so (user_id, city_name, country) uniqueness applies.';
