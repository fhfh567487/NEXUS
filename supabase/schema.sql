-- NEXUS: run this in Supabase SQL Editor
create table if not exists public.messages (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null default 'Пользователь',
  content text not null check (char_length(content) between 1 and 4000),
  created_at timestamptz not null default now()
);
alter table public.messages enable row level security;
drop policy if exists "Signed-in users can read messages" on public.messages;
create policy "Signed-in users can read messages" on public.messages
  for select to authenticated using (true);
drop policy if exists "Users can send as themselves" on public.messages;
create policy "Users can send as themselves" on public.messages
  for insert to authenticated with check (auth.uid() = user_id);
create index if not exists messages_created_at_idx on public.messages (created_at);
alter publication supabase_realtime add table public.messages;
