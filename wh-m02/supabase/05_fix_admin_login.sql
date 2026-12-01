-- Winner Herbal | 05_fix_admin_login.sql
-- Makes email + password sign-in work for the OWNER account.
-- STEP 1: replace  CHOOSE-A-NEW-PASSWORD  below (min 10 characters). Do not share it with anyone, including Claude.
-- STEP 2: Supabase > SQL Editor > Run.
-- Touches only the one user below. Safe to run twice.
begin;

-- the password must be stored as a bcrypt hash made by crypt(); a plain or other hash gives "400 invalid login"
update auth.users
   set encrypted_password = crypt('CHOOSE-A-NEW-PASSWORD', gen_salt('bf')),
       email_confirmed_at = coalesce(email_confirmed_at, now()),
       updated_at = now()
 where id = '66f2a10d-d439-483a-a671-ffca92a27fb2';

-- add the "email" identity next to the existing Google one (if it is not there yet)
insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id, u.id::text,
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true, 'phone_verified', false),
       'email', now(), now(), now()
  from auth.users u
 where u.id = '66f2a10d-d439-483a-a671-ffca92a27fb2'
   and not exists (select 1 from auth.identities i where i.user_id = u.id and i.provider = 'email');

commit;

-- CHECK (should show role = owner, is_active = true, and providers containing email):
select p.role, p.is_active, u.email, u.email_confirmed_at is not null as confirmed,
       (select string_agg(provider, ',') from auth.identities i where i.user_id = u.id) as providers
  from auth.users u join public.profiles p on p.id = u.id
 where u.id = '66f2a10d-d439-483a-a671-ffca92a27fb2';
