begin;

create schema if not exists private;

create table private.mmr_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

revoke all on private.mmr_admins from public, anon, authenticated;

create function public.is_mmr_admin()
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from private.mmr_admins where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_mmr_admin() from public, anon, authenticated;
grant execute on function public.is_mmr_admin() to authenticated;

create table public.mmr_conversations (
  customer_id uuid primary key references auth.users(id) on delete cascade,
  customer_email text not null default coalesce(auth.jwt() ->> 'email', ''),
  last_message_at timestamptz not null default now()
);

create table public.mmr_messages (
  id bigint generated always as identity primary key,
  customer_id uuid not null references public.mmr_conversations(customer_id) on delete cascade,
  author_id uuid not null default auth.uid(),
  from_admin boolean not null default public.is_mmr_admin(),
  request_id text not null check (length(request_id) between 1 and 64),
  body text not null check (char_length(regexp_replace(body, '[[:space:]]', '', 'g')) > 0 and char_length(body) <= 2000),
  created_at timestamptz not null default now(),
  unique (author_id, request_id)
);

create index mmr_messages_conversation_idx on public.mmr_messages(customer_id, id desc);

alter table public.mmr_conversations enable row level security;
alter table public.mmr_messages enable row level security;

revoke all on public.mmr_conversations, public.mmr_messages from public, anon, authenticated;
grant select on public.mmr_conversations, public.mmr_messages to authenticated;
grant insert (customer_id) on public.mmr_conversations to authenticated;
grant insert (customer_id, body, request_id) on public.mmr_messages to authenticated;
grant usage on sequence public.mmr_messages_id_seq to authenticated;

create policy "Read accessible conversations" on public.mmr_conversations
  for select to authenticated
  using (customer_id = (select auth.uid()) or (select public.is_mmr_admin()));

create policy "Start own conversation" on public.mmr_conversations
  for insert to authenticated
  with check (customer_id = (select auth.uid()) and not (select public.is_mmr_admin()));

create policy "Read accessible messages" on public.mmr_messages
  for select to authenticated
  using (customer_id = (select auth.uid()) or (select public.is_mmr_admin()));

create policy "Send as signed-in user" on public.mmr_messages
  for insert to authenticated
  with check (
    author_id = (select auth.uid())
    and from_admin = (select public.is_mmr_admin())
    and (customer_id = (select auth.uid()) or (select public.is_mmr_admin()))
  );

create function private.mmr_update_conversation()
returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  update public.mmr_conversations
  set last_message_at = greatest(last_message_at, new.created_at)
  where customer_id = new.customer_id;
  return new;
end;
$$;

revoke all on function private.mmr_update_conversation() from public, anon, authenticated;

create trigger mmr_update_conversation after insert on public.mmr_messages
  for each row execute function private.mmr_update_conversation();

create function public.send_mmr_message(thread_customer uuid, message_body text, message_request_id text)
returns void
language plpgsql security invoker set search_path = ''
as $$
begin
  if thread_customer = (select auth.uid()) and not public.is_mmr_admin() then
    insert into public.mmr_conversations (customer_id) values (thread_customer)
    on conflict (customer_id) do nothing;
  end if;

  insert into public.mmr_messages (customer_id, body, request_id)
  values (thread_customer, message_body, message_request_id)
  on conflict (author_id, request_id) do nothing;
end;
$$;

revoke all on function public.send_mmr_message(uuid, text, text) from public, anon, authenticated;
grant execute on function public.send_mmr_message(uuid, text, text) to authenticated;

alter publication supabase_realtime add table public.mmr_conversations, public.mmr_messages;

commit;
