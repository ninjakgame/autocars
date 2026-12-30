-- AUTO CARS | Esquema inicial PostgreSQL para Supabase
create extension if not exists pgcrypto;

create type public.app_role as enum ('Administrador','Gerente','Recepcionista','Mecânico','Financeiro','Estoquista','Cliente');
create type public.order_status as enum ('Recebido','Em diagnóstico','Aguardando aprovação','Em execução','Pronto para retirada','Entregue','Cancelado');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role public.app_role not null default 'Recepcionista',
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table public.clients (
  id uuid primary key default gen_random_uuid(), name text not null,
  phone text, email text, document text, notes text,
  created_at timestamptz not null default now()
);
create unique index clients_document_unique on public.clients(document) where document is not null and document <> '';
create table public.vehicles (
  id uuid primary key default gen_random_uuid(), client_id uuid references public.clients(id) on delete set null,
  plate text not null unique, brand text, model text not null, year integer, color text,
  vin text, km integer not null default 0 check(km >= 0), notes text,
  created_at timestamptz not null default now()
);
create table public.services (
  id uuid primary key default gen_random_uuid(), name text not null, description text,
  labor_price numeric(12,2) not null default 0 check(labor_price >= 0), estimated_minutes integer,
  active boolean not null default true, created_at timestamptz not null default now()
);
create table public.parts (
  id uuid primary key default gen_random_uuid(), sku text unique, name text not null,
  description text, unit text not null default 'un', cost_price numeric(12,2) not null default 0,
  sale_price numeric(12,2) not null default 0, stock_qty numeric(12,2) not null default 0,
  min_stock numeric(12,2) not null default 0, created_at timestamptz not null default now()
);
create table public.service_orders (
  id uuid primary key default gen_random_uuid(), order_number text not null unique,
  client_id uuid not null references public.clients(id), vehicle_id uuid not null references public.vehicles(id),
  assigned_to uuid references public.profiles(id), description text, diagnosis text,
  status public.order_status not null default 'Recebido', km_in integer, km_out integer,
  labor_total numeric(12,2) not null default 0, parts_total numeric(12,2) not null default 0,
  discount numeric(12,2) not null default 0, total numeric(12,2) not null default 0,
  promised_at timestamptz, started_at timestamptz, completed_at timestamptz,
  warranty_days integer not null default 90, created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.order_items (
  id uuid primary key default gen_random_uuid(), order_id uuid not null references public.service_orders(id) on delete cascade,
  item_type text not null check(item_type in ('servico','peca')), service_id uuid references public.services(id),
  part_id uuid references public.parts(id), description text not null, quantity numeric(12,2) not null default 1,
  unit_price numeric(12,2) not null default 0, total numeric(12,2) generated always as (quantity * unit_price) stored
);
create table public.appointments (
  id uuid primary key default gen_random_uuid(), client_id uuid references public.clients(id),
  vehicle_id uuid references public.vehicles(id), scheduled_at timestamptz not null,
  description text, status text not null default 'Agendado', created_at timestamptz not null default now()
);
create table public.cash_entries (
  id uuid primary key default gen_random_uuid(), entry_type text not null check(entry_type in ('receita','despesa')),
  description text not null, category text, amount numeric(12,2) not null check(amount > 0),
  payment_method text, due_date date, paid_at timestamptz, order_id uuid references public.service_orders(id),
  created_by uuid references public.profiles(id), created_at timestamptz not null default now()
);
create table public.stock_movements (
  id uuid primary key default gen_random_uuid(), part_id uuid not null references public.parts(id),
  movement_type text not null check(movement_type in ('entrada','saida','ajuste')), quantity numeric(12,2) not null check(quantity > 0),
  reason text, order_id uuid references public.service_orders(id), created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(), actor_id uuid references public.profiles(id),
  action text not null, table_name text not null, record_id uuid, details jsonb,
  created_at timestamptz not null default now()
);

-- Segurança: RLS habilitado em todas as tabelas. Políticas iniciais exigem login.
alter table public.profiles enable row level security;
alter table public.clients enable row level security;
alter table public.vehicles enable row level security;
alter table public.services enable row level security;
alter table public.parts enable row level security;
alter table public.service_orders enable row level security;
alter table public.order_items enable row level security;
alter table public.appointments enable row level security;
alter table public.cash_entries enable row level security;
alter table public.stock_movements enable row level security;
alter table public.audit_logs enable row level security;

-- Políticas de acesso interno provisórias. Substituir por políticas granulares por perfil
-- antes de abrir o portal do cliente ou colocar o sistema em produção.
create policy "profiles authenticated read" on public.profiles for select to authenticated using (true);
create policy "profiles self update" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy "clients internal access" on public.clients for all to authenticated using (true) with check (true);
create policy "vehicles internal access" on public.vehicles for all to authenticated using (true) with check (true);
create policy "services internal access" on public.services for all to authenticated using (true) with check (true);
create policy "parts internal access" on public.parts for all to authenticated using (true) with check (true);
create policy "orders internal access" on public.service_orders for all to authenticated using (true) with check (true);
create policy "order items internal access" on public.order_items for all to authenticated using (true) with check (true);
create policy "appointments internal access" on public.appointments for all to authenticated using (true) with check (true);
create policy "cash internal access" on public.cash_entries for all to authenticated using (true) with check (true);
create policy "stock movement internal access" on public.stock_movements for all to authenticated using (true) with check (true);
create policy "audit internal access" on public.audit_logs for select to authenticated using (true);

-- Perfil criado automaticamente ao registrar usuário via Supabase Auth.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, full_name, role)
  values(new.id, coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email,'@',1)), 'Recepcionista');
  return new;
end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
