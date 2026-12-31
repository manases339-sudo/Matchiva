-- Matchiva initial schema. Apply in Supabase SQL editor or CLI.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null,
 phone text not null,
 dob date not null,
 city text not null default '', country text not null default 'Kenya', bio text not null default '',
 gender text, occupation text, education text, relationship_intention text,
 interests text[] not null default '{}',
 latitude double precision, longitude double precision,
 approval_status text not null default 'pending' check (approval_status in ('pending','approved','rejected','suspended','banned')),
 verification_status text not null default 'pending' check (verification_status in ('pending','reviewed','rejected')),
 verification_photo_path text,
 profile_photo_path text,
 is_profile_visible boolean not null default true,
 terms_accepted_at timestamptz,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint adult_only check (dob <= (current_date - interval '18 years')::date)
);
create unique index if not exists profiles_phone_unique on public.profiles(phone);
create index if not exists profiles_discovery_idx on public.profiles(approval_status, is_profile_visible, country, city);
create table if not exists public.admins (user_id uuid primary key references auth.users(id) on delete cascade, created_at timestamptz not null default now());
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from public.admins where user_id=auth.uid()); $$;
create table if not exists public.swipes (
 id uuid primary key default gen_random_uuid(), actor_id uuid not null references public.profiles(id) on delete cascade,
 target_id uuid not null references public.profiles(id) on delete cascade,
 action text not null check(action in ('like','pass')), created_at timestamptz not null default now(),
 unique(actor_id,target_id), check(actor_id <> target_id)
);
create index if not exists swipes_target_action_idx on public.swipes(target_id,action);
create table if not exists public.matches (
 id uuid primary key default gen_random_uuid(), user_low uuid not null references public.profiles(id) on delete cascade,
 user_high uuid not null references public.profiles(id) on delete cascade, created_at timestamptz not null default now(),
 unique(user_low,user_high), check(user_low < user_high)
);
create table if not exists public.conversations (
 id uuid primary key default gen_random_uuid(), match_id uuid not null unique references public.matches(id) on delete cascade, created_at timestamptz not null default now()
);
create table if not exists public.messages (
 id uuid primary key default gen_random_uuid(), conversation_id uuid not null references public.conversations(id) on delete cascade,
 sender_id uuid not null references public.profiles(id) on delete cascade, body text not null check(length(body) between 1 and 5000),
 read_at timestamptz, created_at timestamptz not null default now()
);
create index if not exists messages_conversation_created_idx on public.messages(conversation_id,created_at desc);
create table if not exists public.subscriptions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade,
 plan_code text not null, status text not null check(status in ('pending','active','expired','cancelled','failed')),
 starts_at timestamptz, ends_at timestamptz, provider_reference text, created_at timestamptz not null default now()
);
create index if not exists subscriptions_user_status_idx on public.subscriptions(user_id,status,ends_at desc);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade,
 provider text not null, provider_reference text unique, amount numeric(12,2) not null check(amount>=0), currency text not null default 'KES',
 status text not null check(status in ('initiated','pending','confirmed','failed','reversed')),
 raw_reference text, created_at timestamptz not null default now(), confirmed_at timestamptz
);
create table if not exists public.notifications (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade,
 kind text not null, payload jsonb not null default '{}', read_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.reports (
 id uuid primary key default gen_random_uuid(), reporter_id uuid not null references public.profiles(id) on delete cascade,
 reported_user_id uuid not null references public.profiles(id) on delete cascade, message_id uuid references public.messages(id) on delete set null,
 reason text not null, details text, status text not null default 'open' check(status in ('open','reviewing','resolved','dismissed')),
 created_at timestamptz not null default now(), check(reporter_id<>reported_user_id)
);
create table if not exists public.blocks (
 blocker_id uuid not null references public.profiles(id) on delete cascade, blocked_id uuid not null references public.profiles(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(blocker_id,blocked_id), check(blocker_id<>blocked_id)
);
create table if not exists public.plan_prices (
 plan_code text primary key, display_name text not null, duration_days int not null check(duration_days>0),
 price numeric(12,2) not null check(price>=0), currency text not null default 'KES', active boolean not null default false,
 updated_at timestamptz not null default now()
);
insert into public.plan_prices(plan_code,display_name,duration_days,price,active) values
 ('weekly','Weekly',7,0,false),('monthly','Monthly',30,0,false),('quarterly','Three months',90,0,false),('annual','Annual',365,0,false)
on conflict(plan_code) do nothing;

-- Mutual-like function: caller can only create a match for themselves after reciprocal likes.
create or replace function public.create_match_if_mutual(user_a uuid,user_b uuid) returns uuid
language plpgsql security definer set search_path=public as $$
declare lo uuid; hi uuid; mid uuid;
begin
 if auth.uid() is null or auth.uid() <> user_a then raise exception 'not authorized'; end if;
 if not exists(select 1 from public.swipes where actor_id=user_a and target_id=user_b and action='like') or
    not exists(select 1 from public.swipes where actor_id=user_b and target_id=user_a and action='like') then raise exception 'mutual like required'; end if;
 if exists(select 1 from public.blocks where (blocker_id=user_a and blocked_id=user_b) or (blocker_id=user_b and blocked_id=user_a)) then raise exception 'blocked'; end if;
 lo:=least(user_a,user_b); hi:=greatest(user_a,user_b);
 insert into public.matches(user_low,user_high) values(lo,hi) on conflict(user_low,user_high) do update set user_low=excluded.user_low returning id into mid;
 insert into public.conversations(match_id) values(mid) on conflict(match_id) do nothing;
 return mid;
end; $$;

-- Automatically create a minimal profile when Supabase Auth creates a user.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin
 insert into public.profiles(id,full_name,phone,dob,city,country)
 values(new.id,coalesce(new.raw_user_meta_data->>'full_name','Member'),coalesce(new.raw_user_meta_data->>'phone','pending'),coalesce((new.raw_user_meta_data->>'dob')::date,'2000-01-01'),coalesce(new.raw_user_meta_data->>'city',''),coalesce(new.raw_user_meta_data->>'country','Kenya'))
 on conflict(id) do nothing;
 return new;
end; $$;
drop trigger if exists on_auth_user_created_matchiva on auth.users;
create trigger on_auth_user_created_matchiva after insert on auth.users for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security; alter table public.admins enable row level security;
alter table public.swipes enable row level security; alter table public.matches enable row level security;
alter table public.conversations enable row level security; alter table public.messages enable row level security;
alter table public.subscriptions enable row level security; alter table public.payments enable row level security;
alter table public.notifications enable row level security; alter table public.reports enable row level security;
alter table public.blocks enable row level security; alter table public.plan_prices enable row level security;
create policy "profile owner or admin read" on public.profiles for select using (auth.uid()=id or public.is_admin() or (approval_status='approved' and is_profile_visible));
create policy "profile owner insert" on public.profiles for insert with check(auth.uid()=id);
create policy "owner updates own profile or admin" on public.profiles for update using(auth.uid()=id or public.is_admin()) with check(auth.uid()=id or public.is_admin());
create policy "admins manage admin list" on public.admins for select using(public.is_admin());
create policy "swipes participants read" on public.swipes for select using(actor_id=auth.uid() or target_id=auth.uid() or public.is_admin());
create policy "users create own swipe" on public.swipes for insert with check(actor_id=auth.uid());
create policy "users update own swipe" on public.swipes for update using(actor_id=auth.uid()) with check(actor_id=auth.uid());
create policy "match participants read" on public.matches for select using(user_low=auth.uid() or user_high=auth.uid() or public.is_admin());
create policy "conversation participants read" on public.conversations for select using(exists(select 1 from public.matches m where m.id=match_id and (m.user_low=auth.uid() or m.user_high=auth.uid())) or public.is_admin());
create policy "messages participants read" on public.messages for select using(exists(select 1 from public.conversations c join public.matches m on m.id=c.match_id where c.id=conversation_id and (m.user_low=auth.uid() or m.user_high=auth.uid())) or public.is_admin());
create policy "messages sender insert" on public.messages for insert with check(sender_id=auth.uid() and exists(select 1 from public.conversations c join public.matches m on m.id=c.match_id where c.id=conversation_id and (m.user_low=auth.uid() or m.user_high=auth.uid())));
create policy "message recipient read update" on public.messages for update using(exists(select 1 from public.conversations c join public.matches m on m.id=c.match_id where c.id=conversation_id and (m.user_low=auth.uid() or m.user_high=auth.uid())));
create policy "own subscriptions read" on public.subscriptions for select using(user_id=auth.uid() or public.is_admin());
create policy "own payments read" on public.payments for select using(user_id=auth.uid() or public.is_admin());
create policy "own notifications read" on public.notifications for select using(user_id=auth.uid());
create policy "own notifications update" on public.notifications for update using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own reports create" on public.reports for insert with check(reporter_id=auth.uid());
create policy "reporter or admin reads reports" on public.reports for select using(reporter_id=auth.uid() or public.is_admin());
create policy "admin updates reports" on public.reports for update using(public.is_admin()) with check(public.is_admin());
create policy "blocker manages blocks" on public.blocks for all using(blocker_id=auth.uid() or public.is_admin()) with check(blocker_id=auth.uid() or public.is_admin());
create policy "active prices visible" on public.plan_prices for select using(active=true or public.is_admin());
create policy "admins manage prices" on public.plan_prices for all using(public.is_admin()) with check(public.is_admin());

-- Private storage bucket for verification evidence; never make public.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('verification','verification',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
create policy "member uploads own verification" on storage.objects for insert to authenticated with check(bucket_id='verification' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "member/admin reads verification" on storage.objects for select to authenticated using(bucket_id='verification' and ((storage.foldername(name))[1]=auth.uid()::text or public.is_admin()));

-- Public discovery RPC returns only non-sensitive fields. Never expose DOB, phone or exact coordinates.
drop policy if exists "profile owner or admin read" on public.profiles;
create policy "private profile owner or admin read" on public.profiles for select using(auth.uid()=id or public.is_admin());
create or replace function public.get_discover_profiles(limit_count int default 25)
returns table(id uuid, full_name text, city text, country text, bio text, profile_photo_path text, interests text[])
language sql stable security definer set search_path=public as $$
 select p.id,p.full_name,p.city,p.country,p.bio,p.profile_photo_path,p.interests
 from public.profiles p
 where p.approval_status='approved' and p.is_profile_visible=true and p.id<>auth.uid()
 and not exists(select 1 from public.blocks b where (b.blocker_id=auth.uid() and b.blocked_id=p.id) or (b.blocker_id=p.id and b.blocked_id=auth.uid()))
 and not exists(select 1 from public.swipes s where s.actor_id=auth.uid() and s.target_id=p.id)
 order by p.created_at desc limit greatest(1,least(limit_count,50));
$$;
grant execute on function public.get_discover_profiles(int) to authenticated;

-- Prevent members from approving themselves or changing verification decisions.
create or replace function public.enforce_profile_moderation_fields() returns trigger
language plpgsql security definer set search_path=public as $$
begin
 if auth.uid() is not null and not public.is_admin() then
   if tg_op='INSERT' then
     new.approval_status := 'pending';
     new.verification_status := 'pending';
   elsif new.approval_status is distinct from old.approval_status or new.verification_status is distinct from old.verification_status then
     raise exception 'Only administrators can change approval or verification status';
   end if;
 end if;
 return new;
end; $$;
drop trigger if exists protect_profile_moderation on public.profiles;
create trigger protect_profile_moderation before insert or update on public.profiles for each row execute procedure public.enforce_profile_moderation_fields();
