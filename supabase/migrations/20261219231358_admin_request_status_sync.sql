-- Request decisions precede the optional application, offer and agreement.
-- Neither the borrower documents nor their profile are needed for this view.
create schema if not exists rushd_private;
revoke all on schema rushd_private from public, anon;
grant usage on schema rushd_private to authenticated, service_role;

create or replace function rushd_private.request_statuses()
returns table (
  request_id uuid, request_status text, bank_name text,
  request_created_at timestamptz, last_change_at timestamptz,
  application_id uuid, application_status text,
  application_created_at timestamptz, application_updated_at timestamptz,
  offer_id uuid, offer_status text, offer_version integer,
  offer_created_at timestamptz, agreement_status text
)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if auth.uid() is null or public.is_rushd_admin() is not true then
    raise exception 'Administrator access denied.' using errcode = '42501';
  end if;

  return query
  select r.id, r.status, b.bank_name, r.created_at,
         greatest(r.created_at, r.updated_at, a.created_at, a.updated_at,
                  o.created_at, g.created_at, g.updated_at),
         a.id, a.status, a.created_at, a.updated_at,
         o.id, o.status, o.version, o.created_at, g.status
  from public.loan_requests r
  left join public.loan_offers b on b.id = r.offer_id
  left join public.loan_applications a on a.request_id = r.id
  left join lateral (
    select fo.id, fo.status, fo.version, fo.created_at
    from public.financing_offers fo
    where fo.application_id = a.id
    order by fo.version desc, fo.created_at desc, fo.id desc limit 1
  ) o on true
  left join lateral (
    select fa.status, fa.created_at, fa.updated_at
    from public.financing_agreements fa
    where fa.offer_id = o.id
    order by fa.updated_at desc, fa.created_at desc, fa.id desc limit 1
  ) g on true;
end;
$$;
revoke all on function rushd_private.request_statuses() from public, anon;
grant execute on function rushd_private.request_statuses() to authenticated, service_role;

-- Keep the existing RPC's column names and types for older clients.
create or replace function public.admin_get_application_statuses()
returns table (
  application_id uuid, request_id uuid, request_status text,
  application_status text, offer_id uuid, offer_status text,
  offer_version integer, agreement_status text,
  application_created_at timestamptz, application_updated_at timestamptz,
  offer_created_at timestamptz
)
language sql stable security invoker set search_path = ''
as $$
  select s.application_id, s.request_id, s.request_status, s.application_status,
         s.offer_id, s.offer_status, s.offer_version, s.agreement_status,
         s.application_created_at, s.application_updated_at, s.offer_created_at
  from rushd_private.request_statuses() s
  order by s.last_change_at desc, s.request_id desc;
$$;
revoke all on function public.admin_get_application_statuses() from public, anon;
grant execute on function public.admin_get_application_statuses() to authenticated, service_role;

-- The dashboard also needs dates and a lender for requests with no application.
create or replace function public.admin_get_request_statuses()
returns table (
  request_id uuid, request_status text, bank_name text,
  request_created_at timestamptz, last_change_at timestamptz,
  application_status text, offer_status text, agreement_status text
)
language sql stable security invoker set search_path = ''
as $$
  select s.request_id, s.request_status, s.bank_name, s.request_created_at,
         s.last_change_at, s.application_status, s.offer_status, s.agreement_status
  from rushd_private.request_statuses() s
  order by s.last_change_at desc, s.request_id desc;
$$;
revoke all on function public.admin_get_request_statuses() from public, anon;
grant execute on function public.admin_get_request_statuses() to authenticated, service_role;

-- Private invalidations only. No row data goes through the channel and
-- subscribers still have to pass the admin check on every read.
create policy rushd_admin_request_notifications
on realtime.messages for select to authenticated
using (
  extension = 'broadcast'
  and (select realtime.topic()) = 'rushd:admin:requests'
  and (select public.is_rushd_admin())
);

create or replace function rushd_private.notify_request_change()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then
    return null;
  end if;
  perform realtime.send('{}'::jsonb, 'changed', 'rushd:admin:requests', true);
  return null;
end;
$$;
revoke all on function rushd_private.notify_request_change() from public, anon, authenticated;

create trigger rushd_admin_request_change
after insert or update of status or delete on public.loan_requests
for each row execute function rushd_private.notify_request_change();
create trigger rushd_admin_application_change
after insert or update of status or delete on public.loan_applications
for each row execute function rushd_private.notify_request_change();
create trigger rushd_admin_offer_change
after insert or update of status or delete on public.financing_offers
for each row execute function rushd_private.notify_request_change();
create trigger rushd_admin_agreement_change
after insert or update of status or delete on public.financing_agreements
for each row execute function rushd_private.notify_request_change();
