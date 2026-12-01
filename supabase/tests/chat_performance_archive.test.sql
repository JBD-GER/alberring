begin;
create extension if not exists pgtap with schema extensions;
grant usage on schema extensions to authenticated;
grant execute on all functions in schema extensions to authenticated;
select no_plan();
select is((select array_agg(system_key order by system_key) from public.roles
  where organization_id='00000000-0000-4000-8000-000000000001' and active),
  array['employee','super_admin','team_lead']::text[],
  'Only the three supported roles are active in the migrated organization');
select ok(not exists(select 1 from public.roles
  where organization_id='00000000-0000-4000-8000-000000000001'
    and coalesce(system_key,'') not in ('super_admin','employee','team_lead') and active),
  'Retired and custom catalogue roles are inactive');
insert into public.organizations(id,name,slug) values('e0000000-0000-4000-8000-000000000001','Communication tests','communication-tests'),('e0000000-0000-4000-8000-000000000002','Foreign tests','communication-foreign');
insert into public.organization_settings(organization_id) values('e0000000-0000-4000-8000-000000000001');
insert into auth.users(id,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,aud,role) values('e1000000-0000-4000-8000-000000000001','communication-0@example.test',now(),'{}','{}','authenticated','authenticated');
insert into public.profiles(id,auth_user_id,organization_id,display_name,email,status) values('e2000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000001','e0000000-0000-4000-8000-000000000001','Member 0','communication-0@example.test','active');
insert into auth.users(id,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,aud,role) values('e1000000-0000-4000-8000-000000000002','communication-1@example.test',now(),'{}','{}','authenticated','authenticated');
insert into public.profiles(id,auth_user_id,organization_id,display_name,email,status) values('e2000000-0000-4000-8000-000000000002','e1000000-0000-4000-8000-000000000002','e0000000-0000-4000-8000-000000000001','Member 1','communication-1@example.test','active');
insert into auth.users(id,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,aud,role) values('e1000000-0000-4000-8000-000000000003','communication-2@example.test',now(),'{}','{}','authenticated','authenticated');
insert into public.profiles(id,auth_user_id,organization_id,display_name,email,status) values('e2000000-0000-4000-8000-000000000003','e1000000-0000-4000-8000-000000000003','e0000000-0000-4000-8000-000000000001','Member 2','communication-2@example.test','active');
insert into auth.users(id,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,aud,role) values('e1000000-0000-4000-8000-000000000004','communication-3@example.test',now(),'{}','{}','authenticated','authenticated');
insert into public.profiles(id,auth_user_id,organization_id,display_name,email,status) values('e2000000-0000-4000-8000-000000000004','e1000000-0000-4000-8000-000000000004','e0000000-0000-4000-8000-000000000001','Member 3','communication-3@example.test','active');
insert into auth.users(id,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,aud,role) values('e1000000-0000-4000-8000-000000000005','communication-4@example.test',now(),'{}','{}','authenticated','authenticated');
insert into public.profiles(id,auth_user_id,organization_id,display_name,email,status) values('e2000000-0000-4000-8000-000000000005','e1000000-0000-4000-8000-000000000005','e0000000-0000-4000-8000-000000000001','Member 4','communication-4@example.test','active');
insert into auth.users(id,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,aud,role) values('e1000000-0000-4000-8000-000000000006','communication-5@example.test',now(),'{}','{}','authenticated','authenticated');
insert into public.profiles(id,auth_user_id,organization_id,display_name,email,status) values('e2000000-0000-4000-8000-000000000006','e1000000-0000-4000-8000-000000000006','e0000000-0000-4000-8000-000000000002','Member 5','communication-5@example.test','active');
insert into public.roles(id,organization_id,name,system_key) values('e3000000-0000-4000-8000-000000000001','e0000000-0000-4000-8000-000000000001','super_admin','super_admin');
insert into public.roles(id,organization_id,name,system_key) values('e3000000-0000-4000-8000-000000000002','e0000000-0000-4000-8000-000000000001','administration','administration');
insert into public.roles(id,organization_id,name,system_key) values('e3000000-0000-4000-8000-000000000003','e0000000-0000-4000-8000-000000000001','employee','employee');
insert into public.roles(id,organization_id,name,system_key) values('e3000000-0000-4000-8000-000000000004','e0000000-0000-4000-8000-000000000001','hr','hr');
insert into public.roles(id,organization_id,name,system_key) values('e3000000-0000-4000-8000-000000000005','e0000000-0000-4000-8000-000000000001','Teamleitung','team_lead');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000002','users.manage');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000002','teams.manage');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000002','messages.use');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000002','leave.manage');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000002','sick_leave.manage');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000003','messages.use');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000003','leave.view_own');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000003','sick_leave.view_own');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000003','leave.create_own');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000003','sick_leave.create_own');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000004','leave.manage');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000004','sick_leave.manage');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000004','leave.create');
insert into public.role_permissions(role_id,permission_key) values('e3000000-0000-4000-8000-000000000004','sick_leave.create');
insert into public.user_roles(profile_id,role_id,organization_id) values('e2000000-0000-4000-8000-000000000001','e3000000-0000-4000-8000-000000000001','e0000000-0000-4000-8000-000000000001');
insert into public.user_roles(profile_id,role_id,organization_id) values('e2000000-0000-4000-8000-000000000002','e3000000-0000-4000-8000-000000000002','e0000000-0000-4000-8000-000000000001');
insert into public.user_roles(profile_id,role_id,organization_id) values('e2000000-0000-4000-8000-000000000003','e3000000-0000-4000-8000-000000000003','e0000000-0000-4000-8000-000000000001');
insert into public.user_roles(profile_id,role_id,organization_id) values('e2000000-0000-4000-8000-000000000004','e3000000-0000-4000-8000-000000000004','e0000000-0000-4000-8000-000000000001');
insert into public.user_roles(profile_id,role_id,organization_id) values('e2000000-0000-4000-8000-000000000005','e3000000-0000-4000-8000-000000000003','e0000000-0000-4000-8000-000000000001');
insert into public.leave_types(organization_id,code,name) values('e0000000-0000-4000-8000-000000000001','annual','Jahresurlaub');
insert into public.teams(id,organization_id,name) values('e5000000-0000-4000-8000-000000000001','e0000000-0000-4000-8000-000000000001','Initial team');
insert into public.conversations(id,organization_id,type,name,created_by,team_id) values('e4000000-0000-4000-8000-000000000001','e0000000-0000-4000-8000-000000000001','team','Team chat','e2000000-0000-4000-8000-000000000003','e5000000-0000-4000-8000-000000000001'),('e4000000-0000-4000-8000-000000000002','e0000000-0000-4000-8000-000000000001','direct',null,'e2000000-0000-4000-8000-000000000003',null);
insert into public.conversation_members(conversation_id,profile_id,organization_id) values('e4000000-0000-4000-8000-000000000001','e2000000-0000-4000-8000-000000000002','e0000000-0000-4000-8000-000000000001');
insert into public.conversation_members(conversation_id,profile_id,organization_id) values('e4000000-0000-4000-8000-000000000001','e2000000-0000-4000-8000-000000000003','e0000000-0000-4000-8000-000000000001');
insert into public.conversation_members(conversation_id,profile_id,organization_id) values('e4000000-0000-4000-8000-000000000001','e2000000-0000-4000-8000-000000000005','e0000000-0000-4000-8000-000000000001');
insert into public.conversation_members(conversation_id,profile_id,organization_id) values('e4000000-0000-4000-8000-000000000002','e2000000-0000-4000-8000-000000000002','e0000000-0000-4000-8000-000000000001');
insert into public.conversation_members(conversation_id,profile_id,organization_id) values('e4000000-0000-4000-8000-000000000002','e2000000-0000-4000-8000-000000000003','e0000000-0000-4000-8000-000000000001');
insert into public.conversation_members(conversation_id,profile_id,organization_id) values('e4000000-0000-4000-8000-000000000002','e2000000-0000-4000-8000-000000000005','e0000000-0000-4000-8000-000000000001');
insert into storage.objects(bucket_id,name,metadata) values('conversation-avatars','e0000000-0000-4000-8000-000000000001/e4000000-0000-4000-8000-000000000001/avatar.png','{"mimetype":"image/png","size":100}'),('conversation-avatars','e0000000-0000-4000-8000-000000000001/e4000000-0000-4000-8000-000000000001/replacement.png','{"mimetype":"image/png","size":100}');

insert into public.messages(id,organization_id,conversation_id,sender_id,body)
select ('e6000000-0000-4000-8000-'||lpad(n::text,12,'0'))::uuid,'e0000000-0000-4000-8000-000000000001','e4000000-0000-4000-8000-000000000001','e2000000-0000-4000-8000-000000000003','Test message'
from generate_series(1,100) n;
insert into public.message_read_receipts(message_id,profile_id)
select m.id,cm.profile_id from public.messages m join public.conversation_members cm on cm.conversation_id=m.conversation_id
where m.conversation_id='e4000000-0000-4000-8000-000000000001';
insert into public.message_reactions(message_id,profile_id,emoji) values('e6000000-0000-4000-8000-000000000001','e2000000-0000-4000-8000-000000000003','👍');
set local role authenticated;
select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000005',true);
select is((select count(*) from public.messages),100::bigint,'Member sees all group messages');
select is((select count(*) from public.message_read_receipts),300::bigint,'Member sees read receipts');
select throws_ok($$ select public.archive_conversation('e4000000-0000-4000-8000-000000000001') $$,'42501','permission_denied','Ordinary member cannot remove group');
select lives_ok($$ select public.set_message_block('e2000000-0000-4000-8000-000000000003',true) $$,'Member blocks sender');
select is((select count(*) from public.messages),0::bigint,'Blocked messages stay hidden');
select is((select count(*) from public.message_read_receipts),0::bigint,'Blocked message receipts stay hidden');
select is((select count(*) from public.message_reactions),0::bigint,'Blocked message reactions stay hidden');
select public.set_message_block('e2000000-0000-4000-8000-000000000003',false);
select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000004',true);
select is((select count(*) from public.messages),0::bigint,'Nonmember cannot read group messages');
select is((select count(*) from public.message_read_receipts),0::bigint,'Nonmember cannot read receipts');
select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000006',true);
select is((select count(*) from public.messages),0::bigint,'Foreign organization cannot read messages');
select throws_ok($$ select public.archive_conversation('e4000000-0000-4000-8000-000000000001') $$,'42501','permission_denied','Foreign organization cannot remove group');
select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000002',true);
select throws_ok($$ select public.archive_conversation('e4000000-0000-4000-8000-000000000002') $$,'42501','permission_denied','Direct chat cannot be removed as a group');
select lives_ok($$ select public.archive_conversation('e4000000-0000-4000-8000-000000000001') $$,'Authorized manager removes group');
select ok(not exists(select 1 from public.list_conversations() where id='e4000000-0000-4000-8000-000000000001'),'Removed group disappears from active chat list');
select is((select count(*) from public.messages),100::bigint,'Existing history is retained');
select throws_ok($$ select public.send_message('e4000000-0000-4000-8000-000000000001','Cannot send') $$,'42501','permission_denied','Archived group cannot receive new messages');
reset role;
select is((select count(*) from public.audit_logs where action='conversation.archived' and entity_id='e4000000-0000-4000-8000-000000000001'),1::bigint,'Removal is audited');
update public.profiles set status='suspended' where id='e2000000-0000-4000-8000-000000000005';
set local role authenticated;
select set_config('request.jwt.claim.sub','e1000000-0000-4000-8000-000000000005',true);
select is((select count(*) from public.messages),0::bigint,'Suspended account loses history access');
reset role;
select ok(not has_function_privilege('anon','public.archive_conversation(uuid)','execute'),'Anonymous caller cannot archive');
select ok(not has_function_privilege('anon','private.readable_conversation_ids()','execute'),'Anonymous caller cannot enumerate membership');
select * from finish();
rollback;
