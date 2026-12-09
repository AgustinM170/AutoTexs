-- AutoTexs. Sustituye ADMIN_UUID por el UUID del usuario creado en Supabase Auth.
create extension if not exists pgcrypto;
create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade, display_name text not null default 'Agustin Mansilla');
create table if not exists public.customers(id uuid primary key default gen_random_uuid(), name text not null, phone text, notes text, created_at timestamptz not null default now());
create table if not exists public.vehicles(id uuid primary key default gen_random_uuid(), customer_id uuid not null references public.customers(id) on delete cascade, plate text not null, brand text, model text, year integer, tire_size text, notes text, created_at timestamptz not null default now());
create table if not exists public.services(id uuid primary key default gen_random_uuid(), customer_id uuid references public.customers(id) on delete set null, vehicle_id uuid references public.vehicles(id) on delete set null, plate text, vehicle text, service_type text not null check(service_type in ('Parchado','Alineación','Balanceo','Cambio de neumáticos')), notes text, created_at timestamptz not null default now());
create table if not exists public.bookings(id uuid primary key default gen_random_uuid(), customer_name text not null, phone text, vehicle text, plate text, booking_at timestamptz not null, service_requested text, notes text, status text not null default 'Pendiente' check(status in ('Pendiente','Confirmada','Atendida','Cancelada')), created_at timestamptz not null default now());
create table if not exists public.promotions(id uuid primary key default gen_random_uuid(), title text not null, description text, start_date date not null, end_date date not null, active boolean not null default true, created_at timestamptz not null default now(), check(end_date>=start_date));
create table if not exists public.loyalty_cards(id uuid primary key default gen_random_uuid(), customer_id uuid not null references public.customers(id) on delete cascade, card_code text not null unique, active boolean not null default true, created_at timestamptz not null default now());
create table if not exists public.loyalty_stamps(id uuid primary key default gen_random_uuid(), card_id uuid not null references public.loyalty_cards(id) on delete cascade, visit_date date not null default current_date, stamp_code uuid not null default gen_random_uuid() unique, created_at timestamptz not null default now(), unique(card_id,visit_date));
do $$ declare t text; begin foreach t in array array['profiles','customers','vehicles','services','bookings','promotions','loyalty_cards','loyalty_stamps'] loop execute format('alter table public.%I enable row level security',t); end loop; end $$;
create policy "profile self read" on public.profiles for select to authenticated using(id=auth.uid());
create policy "admin customers" on public.customers for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create policy "admin vehicles" on public.vehicles for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create policy "admin services" on public.services for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create policy "admin bookings" on public.bookings for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create policy "admin promotions" on public.promotions for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create policy "admin cards" on public.loyalty_cards for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create policy "admin stamps" on public.loyalty_stamps for all to authenticated using(auth.uid()='ADMIN_UUID'::uuid) with check(auth.uid()='ADMIN_UUID'::uuid);
create or replace function public.add_loyalty_stamp(p_card_id uuid) returns uuid language plpgsql security invoker set search_path=public as $$
declare new_id uuid;
begin
 if auth.uid() is distinct from 'ADMIN_UUID'::uuid then raise exception 'No autorizado'; end if;
 insert into public.loyalty_stamps(card_id,visit_date) values(p_card_id,current_date) on conflict(card_id,visit_date) do nothing returning id into new_id;
 if new_id is null then raise exception 'Esta tarjeta ya recibió un sello hoy'; end if;
 return new_id;
end; $$;
grant execute on function public.add_loyalty_stamp(uuid) to authenticated;
