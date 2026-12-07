-- 1) Tabla de respuestas
create table if not exists public.respuestas_disc (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  nombre text not null check (char_length(nombre) between 3 and 120),
  area text not null check (char_length(area) between 2 and 80),
  respuestas smallint[] not null check (
    array_length(respuestas, 1) = 24
    and respuestas <@ array[1,2,3,4,5]::smallint[]
  ),
  puntaje_d numeric(4,2) not null,
  puntaje_i numeric(4,2) not null,
  puntaje_s numeric(4,2) not null,
  puntaje_c numeric(4,2) not null,
  tendencia text not null check (tendencia in ('D','I','S','C')),
  segundos integer
);

-- 2) Seguridad: solo se puede enviar; leer y borrar es solo para el administrador con sesión
alter table public.respuestas_disc enable row level security;

drop policy if exists "enviar respuestas" on public.respuestas_disc;
create policy "enviar respuestas" on public.respuestas_disc
  for insert to anon, authenticated with check (true);

drop policy if exists "admin lee" on public.respuestas_disc;
create policy "admin lee" on public.respuestas_disc
  for select to authenticated using (true);

drop policy if exists "admin borra" on public.respuestas_disc;
create policy "admin borra" on public.respuestas_disc
  for delete to authenticated using (true);

-- 3) Sugerencias para el campo "Otro" (solo devuelve nombres de áreas, nunca personas ni resultados)
create or replace function public.areas_otro()
returns setof text
language sql
security definer
set search_path = public
as $$
  select distinct area
  from public.respuestas_disc
  where area not in ('Recepción','Slotting','Picking','Despacho','Distribución',
                     'Calidad','Inventario','Seguridad industrial','Seguridad COS','Otro')
  order by 1
  limit 50;
$$;
grant execute on function public.areas_otro() to anon, authenticated;
