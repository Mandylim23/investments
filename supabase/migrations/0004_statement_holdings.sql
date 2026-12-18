create table if not exists public.statement_holdings (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  import_id uuid not null references public.statement_imports(id) on delete cascade,
  security_name text not null,
  asset_class text not null check (asset_class in ('bond','equity','private_equity')),
  currency_code text,
  units numeric,
  cost_value numeric,
  market_value numeric,
  accrued_interest numeric,
  unrealized_pnl numeric,
  source_page integer,
  is_reviewed boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists statement_holdings_import_class_name_idx
  on public.statement_holdings(import_id, asset_class, security_name);

alter table public.statement_holdings enable row level security;
create policy statement_holdings_owner_access on public.statement_holdings for all to authenticated
  using (owner_id = (select auth.uid()) and exists(select 1 from public.statement_imports i where i.id=import_id and i.owner_id=(select auth.uid())))
  with check (owner_id = (select auth.uid()) and exists(select 1 from public.statement_imports i where i.id=import_id and i.owner_id=(select auth.uid())));

grant select,insert,update,delete on public.statement_holdings to authenticated;
