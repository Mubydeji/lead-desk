create table if not exists leads (
  id serial primary key,
  name text not null, email text not null, company text not null,
  budget numeric, message text not null,
  message_md5 text generated always as (md5(message)) stored,
  score int, reason text, draft text,
  status text not null default 'new',
  created_at timestamptz not null default now(),
  unique (email, message_md5)
);
create table if not exists rejected_leads (
  id serial primary key, payload jsonb, errors text, created_at timestamptz not null default now()
);
create table if not exists error_log (
  id serial primary key, workflow text, node text, message text, execution_url text,
  created_at timestamptz not null default now()
);
create table if not exists price_list (
  code text primary key, name text not null, price_usd numeric not null, unit text not null
);
-- Sample prices for the demo. These are made up.
insert into price_list values
  ('dashboard', 'Dashboard setup', 450, 'once'),
  ('cleanup', 'CRM data cleanup', 300, 'once'),
  ('automation', 'Workflow automation', 600, 'per workflow'),
  ('support', 'Monthly support', 200, 'per month')
on conflict (code) do nothing;
-- Supabase: block public API access. n8n connects as the database user, so it still works.
alter table leads enable row level security;
alter table rejected_leads enable row level security;
alter table error_log enable row level security;
alter table price_list enable row level security;
