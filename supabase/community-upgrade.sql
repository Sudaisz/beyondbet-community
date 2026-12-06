-- BeyondBet Community upgrade: profiles, avatars, member directory and secure creator admin
alter table public.profiles
  add column if not exists bio text not null default '',
  add column if not exists avatar_url text,
  add column if not exists is_verified boolean not null default false;

alter table public.profiles drop constraint if exists profiles_bio_length;
alter table public.profiles add constraint profiles_bio_length check (char_length(bio) <= 160);

-- Admin membership is controlled by SQL only. Never allow ordinary users to grant themselves admin.
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;
drop policy if exists "Admins can view admin list" on public.admins;
drop policy if exists "Admins can view own admin row" on public.admins;
create policy "Admins can view own admin row" on public.admins
  for select to authenticated using (user_id = auth.uid());

-- Only admins can change verification. The function checks admin membership server-side.
create or replace function public.set_member_verified(member_id uuid, verified boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Only BeyondBet admins can verify members';
  end if;
  update public.profiles set is_verified = verified where id = member_id;
end;
$$;
revoke all on function public.set_member_verified(uuid, boolean) from public;
grant execute on function public.set_member_verified(uuid, boolean) to authenticated;

-- Users can edit only their own public profile fields. Verification is intentionally excluded.
revoke update on public.profiles from authenticated;
grant select on public.profiles to anon, authenticated;
grant update (display_name, bio, avatar_url) on public.profiles to authenticated;
grant select on public.admins to authenticated;

-- Public avatar bucket. Uploads are stored in a folder named with the owner's auth UUID.
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do update set public = true;

drop policy if exists "Avatar images are public" on storage.objects;
create policy "Avatar images are public" on storage.objects
  for select using (bucket_id = 'avatars');

drop policy if exists "Members upload their own avatar" on storage.objects;
create policy "Members upload their own avatar" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Members update their own avatar" on storage.objects;
create policy "Members update their own avatar" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Members delete their own avatar" on storage.objects;
create policy "Members delete their own avatar" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

-- IMPORTANT: After running this script, add your own auth user as the first admin.
-- Replace the email below with the email used for your BeyondBet account, then run:
-- insert into public.admins (user_id)
-- select id from auth.users where email = 'YOUR_ACCOUNT_EMAIL'
-- on conflict do nothing;
