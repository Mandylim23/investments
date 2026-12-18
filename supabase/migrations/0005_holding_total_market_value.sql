alter table public.statement_holdings
  add column if not exists total_market_value numeric;
