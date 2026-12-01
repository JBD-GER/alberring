-- Resolve the caller's memberships once per statement, rather than repeating
-- role/profile lookups for every message and every embedded read receipt.
-- This private lookup intentionally bypasses membership-table RLS to avoid
-- recursion. It accepts no identity arguments and checks the active caller.
create function private.readable_conversation_ids()
returns uuid[] language plpgsql stable security definer set search_path=pg_catalog,public as $$
declare me uuid:=private.current_profile_id(); org uuid:=private.current_organization_id();
begin
  if auth.uid() is null or me is null or not private.has_permission('messages.use') then
    return '{}'::uuid[];
  end if;
  return array(select cm.conversation_id from public.conversation_members cm
    join public.conversations c on c.id=cm.conversation_id and c.organization_id=cm.organization_id
    where cm.profile_id=me and cm.organization_id=org);
end $$;
revoke all on function private.readable_conversation_ids() from public,anon,authenticated,service_role;
grant execute on function private.readable_conversation_ids() to authenticated;
create index conversation_members_profile_idx on public.conversation_members(profile_id,organization_id,conversation_id);
create index conversation_pins_message_idx on public.conversation_pins(message_id);

alter policy messages_member_read on public.messages using (
  organization_id=(select private.current_organization_id())
  and conversation_id=any((select private.readable_conversation_ids())::uuid[]));
alter policy conversations_member_read on public.conversations using (
  organization_id=(select private.current_organization_id())
  and id=any((select private.readable_conversation_ids())::uuid[]));
alter policy conversation_members_member_read on public.conversation_members using (
  organization_id=(select private.current_organization_id())
  and conversation_id=any((select private.readable_conversation_ids())::uuid[]));
alter policy conversation_pins_member_read on public.conversation_pins using (
  organization_id=(select private.current_organization_id())
  and conversation_id=any((select private.readable_conversation_ids())::uuid[]));
alter policy message_blocks_own on public.message_blocks using (
  blocker_id=(select private.current_profile_id()) and organization_id=(select private.current_organization_id()));
alter policy messages_blocked_sender_hidden on public.messages using (
  not exists(select 1 from public.message_blocks b where b.blocker_id=(select private.current_profile_id()) and b.blocked_id=sender_id));

-- The messages SELECT policy already enforces membership, organization and
-- blocked senders. Preserve that policy instead of duplicating its checks.
alter policy message_receipts_member_read on public.message_read_receipts using (
  exists(select 1 from public.messages m where m.id=message_id));
alter policy message_reactions_member_read on public.message_reactions using (
  exists(select 1 from public.messages m where m.id=message_id));
alter policy profiles_read on public.profiles using (
  organization_id=(select private.current_organization_id()) and (
    id=(select private.current_profile_id())
    or (status='active' and (select private.has_permission('directory.view')))
    or (deleted_at is not null and (select private.has_permission('messages.use')))
    or (select private.has_permission('users.view'))));

-- Removing a group archives it for everyone; existing messages, attachments
-- and memberships remain available as history and no employee is deleted.
create function private.archive_conversation(p_conversation_id uuid)
returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare me uuid:=private.current_profile_id(); org uuid:=private.current_organization_id();
begin
  if me is null then raise exception 'permission_denied' using errcode='42501'; end if;
  perform 1 from public.conversations where id=p_conversation_id and organization_id=org for update;
  if not private.can_manage_conversation(p_conversation_id) then
    raise exception 'permission_denied' using errcode='42501';
  end if;
  update public.conversations set archived_at=now(),updated_at=now() where id=p_conversation_id and organization_id=org;
  update public.notifications set read_at=now() where organization_id=org and read_at is null
    and type like 'message%' and target_path='/app/messages/'||p_conversation_id::text;
  insert into public.audit_logs(organization_id,actor_id,action,entity_type,entity_id,metadata)
  values(org,me,'conversation.archived','conversation',p_conversation_id,'{"history_retained":true}'::jsonb);
end $$;
revoke all on function private.archive_conversation(uuid) from public,anon,authenticated,service_role;
create function public.archive_conversation(p_conversation_id uuid)
returns void language sql security definer set search_path=pg_catalog,public as $$
  select private.archive_conversation(p_conversation_id)
$$;
revoke all on function public.archive_conversation(uuid) from public,anon,authenticated,service_role;
grant execute on function public.archive_conversation(uuid) to authenticated;
