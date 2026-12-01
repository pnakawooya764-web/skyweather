-- Alerts are ingested by a trusted backend only. Clients can read their own
-- alerts and mark them read, but cannot create or rewrite alert content.
drop policy if exists weather_alerts_owner_all on public.weather_alerts;

create policy weather_alerts_owner_select
  on public.weather_alerts
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy weather_alerts_owner_update
  on public.weather_alerts
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke insert, delete, update on public.weather_alerts from authenticated;
grant select on public.weather_alerts to authenticated;
grant update (is_read) on public.weather_alerts to authenticated;
