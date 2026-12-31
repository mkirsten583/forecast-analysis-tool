-- Forecast Analysis Tool: run once in Supabase > SQL Editor (safe to run again).
-- Already applied to the "Browser Tools" project; kept here for rebuilding.
create table if not exists public.ib_forecasts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  fid text not null,
  year int not null,
  forecast_date date not null,
  file_name text,
  status text not null default 'review' check (status in ('review','signed')),
  snapshot jsonb not null,
  summary jsonb,
  notes text not null default '',
  workbook_path text,
  report_path text,
  created_at timestamptz not null default now(),
  signed_at timestamptz
);
create unique index if not exists ib_forecasts_one_signed on public.ib_forecasts (user_id, year, fid) where status = 'signed';
alter table public.ib_forecasts enable row level security;
revoke all on public.ib_forecasts from anon;
grant select, insert, update, delete on public.ib_forecasts to authenticated;
drop policy if exists "own ib forecasts: read" on public.ib_forecasts;
create policy "own ib forecasts: read" on public.ib_forecasts for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists "own ib forecasts: add" on public.ib_forecasts;
create policy "own ib forecasts: add" on public.ib_forecasts for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "own ib forecasts: change" on public.ib_forecasts;
create policy "own ib forecasts: change" on public.ib_forecasts for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists "own ib forecasts: delete drafts" on public.ib_forecasts;
create policy "own ib forecasts: delete drafts" on public.ib_forecasts for delete to authenticated using (user_id = (select auth.uid()) and status = 'review');

create or replace function public.ib_forecasts_lock() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status = 'signed' and new.status = 'signed' then
    raise exception 'A signed-off forecast is locked. Reopen it first.';
  end if;
  return new;
end $$;
drop trigger if exists ib_forecasts_lock on public.ib_forecasts;
create trigger ib_forecasts_lock before update on public.ib_forecasts for each row execute function public.ib_forecasts_lock();

insert into storage.buckets (id, name, public) values ('ib-forecast-files','ib-forecast-files',false) on conflict (id) do nothing;
drop policy if exists "own ib files: read" on storage.objects;
create policy "own ib files: read" on storage.objects for select to authenticated using (bucket_id = 'ib-forecast-files' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "own ib files: add" on storage.objects;
create policy "own ib files: add" on storage.objects for insert to authenticated with check (bucket_id = 'ib-forecast-files' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "own ib files: replace" on storage.objects;
create policy "own ib files: replace" on storage.objects for update to authenticated using (bucket_id = 'ib-forecast-files' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "own ib files: delete" on storage.objects;
create policy "own ib files: delete" on storage.objects for delete to authenticated using (bucket_id = 'ib-forecast-files' and (storage.foldername(name))[1] = (select auth.uid())::text);
