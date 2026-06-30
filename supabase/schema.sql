-- ============================================
-- Coffee Stall Admin — Supabase Schema
-- Run this in Supabase SQL Editor
-- ============================================

-- Enable RLS (Row Level Security)
-- This makes sure only YOU can see your own data

-- ── Equipment Table ──────────────────────────
create table equipment (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  budgeted numeric(10,2) default 0,
  actual_cost numeric(10,2) default 0,
  notes text,
  created_at timestamp with time zone default now()
);

alter table equipment enable row level security;

create policy "Users can manage their own equipment"
  on equipment for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ── Other Costs Table ────────────────────────
create table other_costs (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  budgeted numeric(10,2) default 0,
  actual_cost numeric(10,2) default 0,
  notes text,
  created_at timestamp with time zone default now()
);

alter table other_costs enable row level security;

create policy "Users can manage their own other costs"
  on other_costs for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ── Daily Expenses Table ─────────────────────
create table daily_expenses (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade,
  date date not null default current_date,
  description text not null,
  category text,
  amount numeric(10,2) default 0,
  notes text,
  created_at timestamp with time zone default now()
);

alter table daily_expenses enable row level security;

create policy "Users can manage their own daily expenses"
  on daily_expenses for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ── Budget Settings Table ────────────────────
-- Stores global settings like total budget, borrowed amount, repaid amount
create table budget_settings (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade unique,
  total_budget numeric(10,2) default 3000,
  budget_borrowed numeric(10,2) default 0,
  amount_repaid numeric(10,2) default 0,
  salary_date date,
  updated_at timestamp with time zone default now()
);

alter table budget_settings enable row level security;

create policy "Users can manage their own budget settings"
  on budget_settings for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ── Seed: Default Equipment Items ────────────
-- (Optional) Run after creating your account to pre-fill equipment list
-- Replace 'your-user-id' with your actual Supabase user ID

-- insert into equipment (user_id, name, budgeted, notes) values
--   ('your-user-id', 'Espresso Machine', 600, 'Commercial semi-auto recommended'),
--   ('your-user-id', 'Coffee Grinder', 200, 'Burr grinder'),
--   ('your-user-id', 'Drip Coffee Maker', 100, 'For batch brewing'),
--   ('your-user-id', 'Refrigerator', 200, 'For milk, syrups'),
--   ('your-user-id', 'POS System', 150, 'Square or Toast'),
--   ('your-user-id', 'Furniture', 200, 'Tables and chairs');
