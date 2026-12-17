-- NEXUS schema: run in Supabase SQL Editor.
-- Authentication profiles are created automatically for new users and backfilled for existing users.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Пользователь',
  avatar_url text,
  created_at timestamptz not null default now()
);

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data ->> 'display_name', ''), nullif(split_part(coalesce(new.email,''), '@', 1), ''), 'Пользователь')
  )
  on conflict (id) do update set display_name = excluded.display_name;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_nexus on auth.users;
create trigger on_auth_user_created_nexus
after insert or update of raw_user_meta_data on auth.users
for each row execute function private.handle_new_user();

insert into public.profiles (id, display_name)
select id,
       coalesce(nullif(raw_user_meta_data ->> 'display_name', ''), nullif(split_part(coalesce(email,''), '@', 1), ''), 'Пользователь')
from auth.users
on conflict (id) do update set display_name = excluded.display_name;

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  user1_id uuid not null references auth.users(id) on delete cascade,
  user2_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint conversations_distinct_users check (user1_id <> user2_id),
  constraint conversations_pair_unique unique (user1_id, user2_id)
);

create index if not exists conversations_user1_idx on public.conversations(user1_id);
create index if not exists conversations_user2_idx on public.conversations(user2_id);

alter table public.messages
  add column if not exists conversation_id uuid references public.conversations(id) on delete cascade;

create index if not exists messages_conversation_created_idx on public.messages(conversation_id, created_at);
create index if not exists messages_created_at_idx on public.messages(created_at);

alter table public.profiles enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;

drop policy if exists "Authenticated users can view profiles" on public.profiles;
create policy "Authenticated users can view profiles" on public.profiles
  for select to authenticated using (true);

drop policy if exists "Participants can view conversations" on public.conversations;
create policy "Participants can view conversations" on public.conversations
  for select to authenticated
  using ((select auth.uid()) = user1_id or (select auth.uid()) = user2_id);

drop policy if exists "Users can create conversations they belong to" on public.conversations;
create policy "Users can create conversations they belong to" on public.conversations
  for insert to authenticated
  with check (
    user1_id <> user2_id
    and ((select auth.uid()) = user1_id or (select auth.uid()) = user2_id)
  );

drop policy if exists "Signed-in users can read messages" on public.messages;
drop policy if exists "Participants can read room or private messages" on public.messages;
create policy "Participants can read room or private messages" on public.messages
  for select to authenticated
  using (
    conversation_id is null
    or exists (
      select 1 from public.conversations c
      where c.id = messages.conversation_id
        and ((select auth.uid()) = c.user1_id or (select auth.uid()) = c.user2_id)
    )
  );

drop policy if exists "Users can send as themselves" on public.messages;
drop policy if exists "Users can send room or private messages as themselves" on public.messages;
create policy "Users can send room or private messages as themselves" on public.messages
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and (
      conversation_id is null
      or exists (
        select 1 from public.conversations c
        where c.id = messages.conversation_id
          and ((select auth.uid()) = c.user1_id or (select auth.uid()) = c.user2_id)
      )
    )
  );

grant select on public.profiles to authenticated;
grant select, insert on public.conversations to authenticated;
grant select, insert on public.messages to authenticated;

-- messages is already included in supabase_realtime from the initial setup.
