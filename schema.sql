-- ============================================================
-- Foco-Tracker : esquema minimo viable
-- 3 metricas: corridas, pantalla (IG+YT), bloques de foco
-- + sueno auto desde Apple Health
-- Ya aplicado en el proyecto Supabase "Foco-Tracker".
-- Se versiona aqui para poder recrearlo desde cero.
-- ============================================================

create table public.daily_log (
  log_date      date primary key,
  focus_blocks  smallint    check (focus_blocks between 0 and 12),
  phone_minutes smallint    check (phone_minutes between 0 and 1440),
  sleep_hours   numeric(3,1) check (sleep_hours between 0 and 24),
  bedtime       timestamptz,
  wake_time     timestamptz,
  note          text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on table public.daily_log is 'Un registro por dia. PK = fecha, para upsert idempotente desde el Atajo iOS.';

create table public.runs (
  id              uuid primary key default gen_random_uuid(),
  run_date        date not null,
  started_at      timestamptz,
  distance_km     numeric(5,2) not null check (distance_km > 0),
  duration_min    numeric(6,1) check (duration_min > 0),
  avg_pace_min_km numeric(5,2) generated always as (
                    case when distance_km > 0 and duration_min is not null
                         then round(duration_min / distance_km, 2) end
                  ) stored,
  source          text not null default 'auto' check (source in ('auto','manual')),
  created_at      timestamptz not null default now()
);

create index runs_run_date_idx on public.runs (run_date desc);

comment on table public.runs is 'Una fila por corrida. Se llena sola con la automatizacion de Atajos al terminar entrenamiento.';

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger daily_log_touch
  before update on public.daily_log
  for each row execute function public.touch_updated_at();

-- ============================================================
-- Vista semanal: la unica que se lee los domingos
-- date_trunc('week') en Postgres arranca lunes
-- ============================================================
create view public.weekly_summary
with (security_invoker = on)
as
with d as (
  select date_trunc('week', log_date)::date            as week_start,
         count(*)                                      as days_logged,
         sum(focus_blocks)                             as focus_blocks,
         round(avg(phone_minutes))                     as avg_phone_min,
         round(sum(phone_minutes) / 60.0, 1)           as phone_hours,
         round(avg(sleep_hours), 1)                    as avg_sleep_hours,
         round(stddev_samp(sleep_hours), 1)            as sleep_stddev
  from public.daily_log
  group by 1
),	r as (
  select date_trunc('week', run_date)::date            as week_start,
         count(*)                                      as runs,
         round(sum(distance_km), 1)                    as km,
         round(avg(avg_pace_min_km), 2)                as avg_pace
  from public.runs
  group by 1
)
select
  coalesce(d.week_start, r.week_start)   as week_start,
  coalesce(r.runs, 0)                    as runs,
  coalesce(r.km, 0)                      as km,
  r.avg_pace,
  coalesce(d.focus_blocks, 0)            as focus_blocks,
  d.avg_phone_min,
  d.phone_hours,
  d.avg_sleep_hours,
  d.sleep_stddev,
  coalesce(d.days_logged, 0)             as days_logged,
  (coalesce(r.runs, 0) >= 3)                                  as meta_corridas,
  (d.phone_hours is not null and d.phone_hours < 6)           as meta_pantalla
from d
full outer join r on d.week_start = r.week_start
order by 1 desc;

comment on view public.weekly_summary is 'Resumen por semana ISO. meta_corridas = 3+/sem. meta_pantalla = menos de 6h/sem en IG+YT.';

-- ============================================================
-- RLS
-- ============================================================
alter table public.daily_log enable row level security;
alter table public.runs      enable row level security;

create policy "anon full access daily_log"
  on public.daily_log for all
  to anon, authenticated
  using (true) with check (true);

create policy "anon full access runs"
  on public.runs for all
  to anon, authenticated
  using (true) with check (true);
