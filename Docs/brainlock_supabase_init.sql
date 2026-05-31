-- BrainLock Supabase bootstrap schema
-- Run this whole file in Supabase SQL Editor on a fresh project.
--
-- Important:
-- FamilyControls opaque tokens stay on-device only.
-- Do NOT store ApplicationToken / ActivityCategoryToken / WebDomainToken in Supabase.
-- This schema stores account, subscription, rules, session history, unlock history,
-- daily aggregates, and app analytics only.

begin;

create extension if not exists pgcrypto;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'app_language'
          and n.nspname = 'public'
    ) then
        create type public.app_language as enum (
            'system',
            'english',
            'japanese',
            'korean',
            'german',
            'french',
            'simplifiedChinese',
            'traditionalChinese',
            'spanish',
            'portugueseBrazil'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'block_scope'
          and n.nspname = 'public'
    ) then
        create type public.block_scope as enum (
            'selectedApps',
            'allApps'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'device_platform'
          and n.nspname = 'public'
    ) then
        create type public.device_platform as enum (
            'ios'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'subscription_provider'
          and n.nspname = 'public'
    ) then
        create type public.subscription_provider as enum (
            'app_store',
            'revenuecat',
            'stripe',
            'manual'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'subscription_status'
          and n.nspname = 'public'
    ) then
        create type public.subscription_status as enum (
            'trialing',
            'active',
            'grace_period',
            'billing_retry',
            'paused',
            'cancelled',
            'expired'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'detox_status'
          and n.nspname = 'public'
    ) then
        create type public.detox_status as enum (
            'active',
            'completed',
            'cancelled',
            'expired'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'unlock_status'
          and n.nspname = 'public'
    ) then
        create type public.unlock_status as enum (
            'granted',
            'expired',
            'cancelled'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'rule_origin'
          and n.nspname = 'public'
    ) then
        create type public.rule_origin as enum (
            'custom',
            'template'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'brain_score_event_type'
          and n.nspname = 'public'
    ) then
        create type public.brain_score_event_type as enum (
            'initial_seed',
            'temporary_unlock_penalty',
            'detox_reward',
            'manual_adjustment',
            'sync_correction'
        );
    end if;
end $$;

do $$
begin
    if not exists (
        select 1
        from pg_type t
        join pg_namespace n on n.oid = t.typnamespace
        where t.typname = 'app_event_type'
          and n.nspname = 'public'
    ) then
        create type public.app_event_type as enum (
            'sign_in',
            'settings_updated',
            'rule_created',
            'rule_updated',
            'rule_deleted',
            'shield_opened',
            'unlock_notification_sent',
            'unlock_notification_tapped',
            'unlock_requested',
            'unlock_granted',
            'unlock_expired',
            'detox_started',
            'detox_completed',
            'detox_cancelled',
            'subscription_changed'
        );
    end if;
end $$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = timezone('utc', now());
    return new;
end;
$$;

create table if not exists public.profiles (
    id uuid primary key references auth.users (id) on delete cascade,
    email text,
    display_name text,
    avatar_url text,
    timezone text not null default 'UTC',
    onboarding_completed boolean not null default false,
    onboarding_completed_at timestamptz,
    last_seen_at timestamptz,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.user_settings (
    user_id uuid primary key references auth.users (id) on delete cascade,
    app_language public.app_language not null default 'system',
    detected_language public.app_language not null default 'english',
    push_enabled boolean not null default true,
    unlock_notifications_enabled boolean not null default true,
    daily_summary_notifications_enabled boolean not null default true,
    marketing_opt_in boolean not null default false,
    default_detox_duration_minutes integer not null default 30,
    default_detox_scope public.block_scope not null default 'allApps',
    default_legendary_mode boolean not null default false,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint user_settings_duration_valid
        check (default_detox_duration_minutes between 1 and 1440)
);

create table if not exists public.devices (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_name text,
    platform public.device_platform not null default 'ios',
    app_version text,
    build_number text,
    locale_identifier text,
    timezone text not null default 'UTC',
    screen_time_authorization_status text not null default 'unknown',
    notifications_authorization_status text not null default 'unknown',
    push_token text,
    is_active boolean not null default true,
    last_seen_at timestamptz not null default timezone('utc', now()),
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.subscriptions (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    provider public.subscription_provider not null,
    entitlement_key text not null default 'pro',
    provider_customer_id text,
    provider_subscription_id text,
    product_id text not null,
    status public.subscription_status not null,
    is_sandbox boolean not null default false,
    starts_at timestamptz,
    current_period_start timestamptz,
    current_period_end timestamptz,
    trial_ends_at timestamptz,
    grace_period_ends_at timestamptz,
    cancelled_at timestamptz,
    raw_payload jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint subscriptions_product_id_length
        check (char_length(product_id) between 1 and 255)
);

create table if not exists public.subscription_events (
    id uuid primary key default gen_random_uuid(),
    subscription_id uuid references public.subscriptions (id) on delete cascade,
    user_id uuid not null references auth.users (id) on delete cascade,
    provider public.subscription_provider not null,
    provider_event_id text,
    event_type text not null,
    payload jsonb not null default '{}'::jsonb,
    occurred_at timestamptz not null default timezone('utc', now()),
    created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.blocking_rules (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    title text not null,
    subtitle text not null default '',
    symbol_name text not null default 'shield.lefthalf.filled',
    tint_hex text not null default '#5A83F1',
    start_hour smallint not null,
    start_minute smallint not null,
    end_hour smallint not null,
    end_minute smallint not null,
    weekdays smallint[] not null default array[1,2,3,4,5,6,7]::smallint[],
    scope public.block_scope not null default 'selectedApps',
    is_enabled boolean not null default true,
    origin public.rule_origin not null default 'custom',
    template_key text,
    sort_order integer not null default 0,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint blocking_rules_title_length
        check (char_length(title) between 1 and 120),
    constraint blocking_rules_subtitle_length
        check (char_length(subtitle) <= 240),
    constraint blocking_rules_start_hour_valid
        check (start_hour between 0 and 23),
    constraint blocking_rules_start_minute_valid
        check (start_minute between 0 and 59),
    constraint blocking_rules_end_hour_valid
        check (end_hour between 0 and 23),
    constraint blocking_rules_end_minute_valid
        check (end_minute between 0 and 59),
    constraint blocking_rules_tint_hex_valid
        check (tint_hex ~ '^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$'),
    constraint blocking_rules_weekdays_valid
        check (cardinality(weekdays) > 0 and weekdays <@ array[1,2,3,4,5,6,7]::smallint[]),
    constraint blocking_rules_template_valid
        check (origin <> 'template' or template_key is not null)
);

create table if not exists public.detox_sessions (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_id uuid references public.devices (id) on delete set null,
    activity_name_raw_value text not null,
    started_at timestamptz not null,
    ended_at timestamptz,
    target_duration_minutes integer,
    actual_duration_minutes integer,
    is_legendary_mode boolean not null default false,
    block_scope public.block_scope not null default 'allApps',
    status public.detox_status not null default 'active',
    health_score_before smallint,
    health_score_after smallint,
    reward_points integer not null default 0,
    cancel_reason text,
    metadata jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint detox_sessions_target_duration_valid
        check (target_duration_minutes is null or target_duration_minutes > 0),
    constraint detox_sessions_actual_duration_valid
        check (actual_duration_minutes is null or actual_duration_minutes >= 0),
    constraint detox_sessions_reward_points_valid
        check (reward_points >= 0),
    constraint detox_sessions_health_score_before_valid
        check (health_score_before is null or health_score_before between 0 and 100),
    constraint detox_sessions_health_score_after_valid
        check (health_score_after is null or health_score_after between 0 and 100),
    constraint detox_sessions_end_after_start
        check (ended_at is null or ended_at >= started_at)
);

create table if not exists public.temporary_unlock_grants (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_id uuid references public.devices (id) on delete set null,
    source_app_name text,
    source_bundle_identifier text,
    status public.unlock_status not null default 'granted',
    requested_at timestamptz not null default timezone('utc', now()),
    granted_minutes integer not null,
    expires_at timestamptz not null,
    consumed_at timestamptz,
    health_score_before smallint not null,
    health_score_after smallint not null,
    penalty_points integer not null,
    metadata jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint temporary_unlock_grants_minutes_valid
        check (granted_minutes > 0 and granted_minutes <= 120),
    constraint temporary_unlock_grants_expiry_valid
        check (expires_at > requested_at),
    constraint temporary_unlock_grants_consumed_valid
        check (consumed_at is null or consumed_at >= requested_at),
    constraint temporary_unlock_grants_penalty_valid
        check (penalty_points >= 0),
    constraint temporary_unlock_grants_health_before_valid
        check (health_score_before between 0 and 100),
    constraint temporary_unlock_grants_health_after_valid
        check (health_score_after between 0 and 100)
);

create table if not exists public.brain_score_events (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_id uuid references public.devices (id) on delete set null,
    detox_session_id uuid references public.detox_sessions (id) on delete set null,
    temporary_unlock_grant_id uuid references public.temporary_unlock_grants (id) on delete set null,
    event_type public.brain_score_event_type not null,
    delta integer not null,
    score_before smallint not null,
    score_after smallint not null,
    reason text,
    metadata jsonb not null default '{}'::jsonb,
    occurred_at timestamptz not null default timezone('utc', now()),
    created_at timestamptz not null default timezone('utc', now()),
    constraint brain_score_events_score_before_valid
        check (score_before between 0 and 100),
    constraint brain_score_events_score_after_valid
        check (score_after between 0 and 100)
);

create table if not exists public.daily_device_metrics (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_id uuid not null references public.devices (id) on delete cascade,
    metric_date date not null,
    start_of_day_health_score smallint,
    end_of_day_health_score smallint,
    screen_time_minutes integer not null default 0,
    pickups_count integer not null default 0,
    unlock_requests_count integer not null default 0,
    unlock_granted_minutes integer not null default 0,
    detox_sessions_count integer not null default 0,
    successful_detox_minutes integer not null default 0,
    top_offender_name text,
    top_offender_minutes integer not null default 0,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint daily_device_metrics_unique
        unique (user_id, device_id, metric_date),
    constraint daily_device_metrics_start_score_valid
        check (start_of_day_health_score is null or start_of_day_health_score between 0 and 100),
    constraint daily_device_metrics_end_score_valid
        check (end_of_day_health_score is null or end_of_day_health_score between 0 and 100),
    constraint daily_device_metrics_screen_time_valid
        check (screen_time_minutes >= 0),
    constraint daily_device_metrics_pickups_valid
        check (pickups_count >= 0),
    constraint daily_device_metrics_unlock_requests_valid
        check (unlock_requests_count >= 0),
    constraint daily_device_metrics_unlock_granted_valid
        check (unlock_granted_minutes >= 0),
    constraint daily_device_metrics_detox_count_valid
        check (detox_sessions_count >= 0),
    constraint daily_device_metrics_successful_detox_valid
        check (successful_detox_minutes >= 0),
    constraint daily_device_metrics_top_offender_minutes_valid
        check (top_offender_minutes >= 0)
);

create table if not exists public.daily_app_metrics (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_id uuid not null references public.devices (id) on delete cascade,
    metric_date date not null,
    app_identifier text not null,
    app_display_name text not null,
    category_name text,
    screen_time_minutes integer not null default 0,
    pickups_count integer not null default 0,
    is_blocked_target boolean not null default false,
    last_used_at timestamptz,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    constraint daily_app_metrics_unique
        unique (user_id, device_id, metric_date, app_identifier),
    constraint daily_app_metrics_screen_time_valid
        check (screen_time_minutes >= 0),
    constraint daily_app_metrics_pickups_valid
        check (pickups_count >= 0)
);

create table if not exists public.app_events (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    device_id uuid references public.devices (id) on delete set null,
    event_type public.app_event_type not null,
    entity_type text,
    entity_id uuid,
    properties jsonb not null default '{}'::jsonb,
    occurred_at timestamptz not null default timezone('utc', now()),
    created_at timestamptz not null default timezone('utc', now())
);

comment on table public.blocking_rules is 'Cross-device blocking schedule definitions only. Actual FamilyControls targets remain local-only.';
comment on table public.temporary_unlock_grants is 'History of temporary extra time granted after a shield interruption.';
comment on table public.daily_app_metrics is 'Per-app daily usage rollups pushed from device analytics.';

create unique index if not exists devices_push_token_key
    on public.devices (push_token)
    where push_token is not null;

create unique index if not exists subscriptions_provider_subscription_key
    on public.subscriptions (provider, provider_subscription_id)
    where provider_subscription_id is not null;

create unique index if not exists subscription_events_provider_event_key
    on public.subscription_events (provider, provider_event_id)
    where provider_event_id is not null;

create index if not exists profiles_last_seen_idx
    on public.profiles (last_seen_at desc);

create index if not exists devices_user_id_idx
    on public.devices (user_id);

create index if not exists devices_last_seen_idx
    on public.devices (last_seen_at desc);

create index if not exists subscriptions_user_status_idx
    on public.subscriptions (user_id, status, current_period_end desc);

create index if not exists subscription_events_user_occurred_idx
    on public.subscription_events (user_id, occurred_at desc);

create index if not exists blocking_rules_user_enabled_idx
    on public.blocking_rules (user_id, is_enabled, sort_order, created_at desc);

create index if not exists detox_sessions_user_started_idx
    on public.detox_sessions (user_id, started_at desc);

create index if not exists detox_sessions_device_started_idx
    on public.detox_sessions (device_id, started_at desc);

create index if not exists temporary_unlock_grants_user_requested_idx
    on public.temporary_unlock_grants (user_id, requested_at desc);

create index if not exists brain_score_events_user_occurred_idx
    on public.brain_score_events (user_id, occurred_at desc);

create index if not exists daily_device_metrics_user_date_idx
    on public.daily_device_metrics (user_id, metric_date desc);

create index if not exists daily_app_metrics_user_date_idx
    on public.daily_app_metrics (user_id, metric_date desc);

create index if not exists daily_app_metrics_top_offender_idx
    on public.daily_app_metrics (user_id, metric_date desc, screen_time_minutes desc);

create index if not exists app_events_user_occurred_idx
    on public.app_events (user_id, occurred_at desc);

create or replace function public.sync_auth_user_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
    resolved_display_name text;
    resolved_avatar_url text;
    resolved_timezone text;
begin
    resolved_display_name := nullif(
        trim(
            coalesce(
                new.raw_user_meta_data ->> 'display_name',
                new.raw_user_meta_data ->> 'full_name',
                new.raw_user_meta_data ->> 'name',
                ''
            )
        ),
        ''
    );

    if resolved_display_name is null and new.email is not null then
        resolved_display_name := split_part(new.email, '@', 1);
    end if;

    resolved_avatar_url := nullif(trim(coalesce(new.raw_user_meta_data ->> 'avatar_url', '')), '');
    resolved_timezone := coalesce(nullif(trim(new.raw_user_meta_data ->> 'timezone'), ''), 'UTC');

    insert into public.profiles (
        id,
        email,
        display_name,
        avatar_url,
        timezone
    )
    values (
        new.id,
        new.email,
        resolved_display_name,
        resolved_avatar_url,
        resolved_timezone
    )
    on conflict (id) do update
    set email = excluded.email,
        display_name = coalesce(excluded.display_name, public.profiles.display_name),
        avatar_url = coalesce(excluded.avatar_url, public.profiles.avatar_url),
        timezone = coalesce(excluded.timezone, public.profiles.timezone),
        updated_at = timezone('utc', now());

    if tg_op = 'INSERT' then
        insert into public.user_settings (user_id)
        values (new.id)
        on conflict (user_id) do nothing;

        if not exists (
            select 1
            from public.brain_score_events
            where user_id = new.id
              and event_type = 'initial_seed'
        ) then
            insert into public.brain_score_events (
                user_id,
                event_type,
                delta,
                score_before,
                score_after,
                reason
            )
            values (
                new.id,
                'initial_seed',
                0,
                88,
                88,
                'Initial health score seed'
            );
        end if;
    end if;

    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.sync_auth_user_profile();

drop trigger if exists on_auth_user_updated on auth.users;
create trigger on_auth_user_updated
after update of email, raw_user_meta_data on auth.users
for each row
execute function public.sync_auth_user_profile();

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row
execute function public.set_updated_at();

drop trigger if exists set_user_settings_updated_at on public.user_settings;
create trigger set_user_settings_updated_at
before update on public.user_settings
for each row
execute function public.set_updated_at();

drop trigger if exists set_devices_updated_at on public.devices;
create trigger set_devices_updated_at
before update on public.devices
for each row
execute function public.set_updated_at();

drop trigger if exists set_subscriptions_updated_at on public.subscriptions;
create trigger set_subscriptions_updated_at
before update on public.subscriptions
for each row
execute function public.set_updated_at();

drop trigger if exists set_blocking_rules_updated_at on public.blocking_rules;
create trigger set_blocking_rules_updated_at
before update on public.blocking_rules
for each row
execute function public.set_updated_at();

drop trigger if exists set_detox_sessions_updated_at on public.detox_sessions;
create trigger set_detox_sessions_updated_at
before update on public.detox_sessions
for each row
execute function public.set_updated_at();

drop trigger if exists set_temporary_unlock_grants_updated_at on public.temporary_unlock_grants;
create trigger set_temporary_unlock_grants_updated_at
before update on public.temporary_unlock_grants
for each row
execute function public.set_updated_at();

drop trigger if exists set_daily_device_metrics_updated_at on public.daily_device_metrics;
create trigger set_daily_device_metrics_updated_at
before update on public.daily_device_metrics
for each row
execute function public.set_updated_at();

drop trigger if exists set_daily_app_metrics_updated_at on public.daily_app_metrics;
create trigger set_daily_app_metrics_updated_at
before update on public.daily_app_metrics
for each row
execute function public.set_updated_at();

grant usage on schema public to authenticated, service_role;

grant usage on type
    public.app_language,
    public.block_scope,
    public.device_platform,
    public.subscription_provider,
    public.subscription_status,
    public.detox_status,
    public.unlock_status,
    public.rule_origin,
    public.brain_score_event_type,
    public.app_event_type
to authenticated, service_role;

grant usage on all sequences in schema public to authenticated, service_role;

grant select, insert, update on public.profiles, public.user_settings to authenticated;
grant select, insert, update, delete on public.devices, public.blocking_rules to authenticated;
grant select, insert, update on public.detox_sessions, public.temporary_unlock_grants, public.daily_device_metrics, public.daily_app_metrics to authenticated;
grant select, insert on public.brain_score_events, public.app_events to authenticated;
grant select on public.subscriptions, public.subscription_events to authenticated;

grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;

alter table public.profiles enable row level security;
alter table public.user_settings enable row level security;
alter table public.devices enable row level security;
alter table public.subscriptions enable row level security;
alter table public.subscription_events enable row level security;
alter table public.blocking_rules enable row level security;
alter table public.detox_sessions enable row level security;
alter table public.temporary_unlock_grants enable row level security;
alter table public.brain_score_events enable row level security;
alter table public.daily_device_metrics enable row level security;
alter table public.daily_app_metrics enable row level security;
alter table public.app_events enable row level security;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own
on public.profiles
for select
to authenticated
using (auth.uid() = id);

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own
on public.profiles
for insert
to authenticated
with check (auth.uid() = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own
on public.profiles
for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

drop policy if exists user_settings_select_own on public.user_settings;
create policy user_settings_select_own
on public.user_settings
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists user_settings_insert_own on public.user_settings;
create policy user_settings_insert_own
on public.user_settings
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists user_settings_update_own on public.user_settings;
create policy user_settings_update_own
on public.user_settings
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists devices_select_own on public.devices;
create policy devices_select_own
on public.devices
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists devices_insert_own on public.devices;
create policy devices_insert_own
on public.devices
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists devices_update_own on public.devices;
create policy devices_update_own
on public.devices
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists devices_delete_own on public.devices;
create policy devices_delete_own
on public.devices
for delete
to authenticated
using (auth.uid() = user_id);

drop policy if exists subscriptions_select_own on public.subscriptions;
create policy subscriptions_select_own
on public.subscriptions
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists subscription_events_select_own on public.subscription_events;
create policy subscription_events_select_own
on public.subscription_events
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists blocking_rules_select_own on public.blocking_rules;
create policy blocking_rules_select_own
on public.blocking_rules
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists blocking_rules_insert_own on public.blocking_rules;
create policy blocking_rules_insert_own
on public.blocking_rules
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists blocking_rules_update_own on public.blocking_rules;
create policy blocking_rules_update_own
on public.blocking_rules
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists blocking_rules_delete_own on public.blocking_rules;
create policy blocking_rules_delete_own
on public.blocking_rules
for delete
to authenticated
using (auth.uid() = user_id);

drop policy if exists detox_sessions_select_own on public.detox_sessions;
create policy detox_sessions_select_own
on public.detox_sessions
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists detox_sessions_insert_own on public.detox_sessions;
create policy detox_sessions_insert_own
on public.detox_sessions
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists detox_sessions_update_own on public.detox_sessions;
create policy detox_sessions_update_own
on public.detox_sessions
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists temporary_unlock_grants_select_own on public.temporary_unlock_grants;
create policy temporary_unlock_grants_select_own
on public.temporary_unlock_grants
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists temporary_unlock_grants_insert_own on public.temporary_unlock_grants;
create policy temporary_unlock_grants_insert_own
on public.temporary_unlock_grants
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists temporary_unlock_grants_update_own on public.temporary_unlock_grants;
create policy temporary_unlock_grants_update_own
on public.temporary_unlock_grants
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists brain_score_events_select_own on public.brain_score_events;
create policy brain_score_events_select_own
on public.brain_score_events
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists brain_score_events_insert_own on public.brain_score_events;
create policy brain_score_events_insert_own
on public.brain_score_events
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists daily_device_metrics_select_own on public.daily_device_metrics;
create policy daily_device_metrics_select_own
on public.daily_device_metrics
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists daily_device_metrics_insert_own on public.daily_device_metrics;
create policy daily_device_metrics_insert_own
on public.daily_device_metrics
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists daily_device_metrics_update_own on public.daily_device_metrics;
create policy daily_device_metrics_update_own
on public.daily_device_metrics
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists daily_app_metrics_select_own on public.daily_app_metrics;
create policy daily_app_metrics_select_own
on public.daily_app_metrics
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists daily_app_metrics_insert_own on public.daily_app_metrics;
create policy daily_app_metrics_insert_own
on public.daily_app_metrics
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists daily_app_metrics_update_own on public.daily_app_metrics;
create policy daily_app_metrics_update_own
on public.daily_app_metrics
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists app_events_select_own on public.app_events;
create policy app_events_select_own
on public.app_events
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists app_events_insert_own on public.app_events;
create policy app_events_insert_own
on public.app_events
for insert
to authenticated
with check (auth.uid() = user_id);

commit;
