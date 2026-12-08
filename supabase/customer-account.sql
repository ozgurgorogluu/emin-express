-- Emin Express müşteri hesabı: adresler, favoriler ve sipariş sahipliği
create table if not exists public.customer_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Ev',
  recipient_name text not null,
  phone text not null,
  address text not null,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists customer_addresses_user_idx on public.customer_addresses(user_id);
alter table public.customer_addresses enable row level security;
drop policy if exists "customers manage own addresses" on public.customer_addresses;
create policy "customers manage own addresses" on public.customer_addresses
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists public.customer_favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  restaurant_id bigint not null references public.restaurants(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, restaurant_id)
);
create index if not exists customer_favorites_user_idx on public.customer_favorites(user_id);
alter table public.customer_favorites enable row level security;
drop policy if exists "customers manage own favorites" on public.customer_favorites;
create policy "customers manage own favorites" on public.customer_favorites
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

alter table public.orders add column if not exists user_id uuid references auth.users(id) on delete set null;
create index if not exists orders_user_created_idx on public.orders(user_id, created_at desc);
create or replace function public.attach_order_customer()
returns trigger language plpgsql security invoker set search_path = public
as $$ begin
  if new.user_id is null then new.user_id := auth.uid(); end if;
  return new;
end; $$;
drop trigger if exists trg_attach_order_customer on public.orders;
create trigger trg_attach_order_customer before insert on public.orders
for each row execute function public.attach_order_customer();

drop policy if exists "customers read own orders" on public.orders;
create policy "customers read own orders" on public.orders
for select to authenticated using (user_id = auth.uid());
