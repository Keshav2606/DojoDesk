-- Development seed data for local/demo login.
-- Login with:
--   email: sensei@dodesk.com
--   password: DojoDesk@123

insert into auth.users (
  instance_id,
  id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at,
  confirmation_token,
  email_change,
  email_change_token_new,
  recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  '11111111-1111-1111-1111-111111111111',
  'authenticated',
  'authenticated',
  'sensei@dodesk.com',
  crypt('DojoDesk@123', gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{"full_name":"Sensei Rajan Iyer"}'::jsonb,
  now(),
  now(),
  '',
  '',
  '',
  ''
)
on conflict (id) do update
set email = excluded.email,
    encrypted_password = excluded.encrypted_password,
    email_confirmed_at = excluded.email_confirmed_at,
    raw_app_meta_data = excluded.raw_app_meta_data,
    raw_user_meta_data = excluded.raw_user_meta_data,
    updated_at = now();

insert into auth.identities (
  provider_id,
  user_id,
  identity_data,
  provider,
  last_sign_in_at,
  created_at,
  updated_at
)
values (
  '11111111-1111-1111-1111-111111111111',
  '11111111-1111-1111-1111-111111111111',
  jsonb_build_object(
    'sub',
    '11111111-1111-1111-1111-111111111111',
    'email',
    'sensei@dodesk.com',
    'email_verified',
    true,
    'phone_verified',
    false
  ),
  'email',
  now(),
  now(),
  now()
)
on conflict (provider, provider_id) do update
set identity_data = excluded.identity_data,
    last_sign_in_at = excluded.last_sign_in_at,
    updated_at = now();

insert into public.academies (
  id,
  name,
  address,
  phone,
  email,
  website
)
values (
  '22222222-2222-2222-2222-222222222222',
  'Shotokan Dojo',
  '12 Discipline Road, Mumbai',
  '+91 98765 43210',
  'dojo@dodesk.com',
  'https://dodesk.com'
)
on conflict (id) do update
set name = excluded.name,
    address = excluded.address,
    phone = excluded.phone,
    email = excluded.email,
    website = excluded.website,
    updated_at = now();

insert into public.profiles (
  id,
  full_name,
  phone
)
values (
  '11111111-1111-1111-1111-111111111111',
  'Sensei Rajan Iyer',
  '+91 98765 43210'
)
on conflict (id) do update
set full_name = excluded.full_name,
    phone = excluded.phone,
    updated_at = now();

insert into public.academy_users (
  academy_id,
  user_id,
  role,
  is_active
)
values (
  '22222222-2222-2222-2222-222222222222',
  '11111111-1111-1111-1111-111111111111',
  'owner',
  true
)
on conflict (academy_id, user_id) do update
set role = excluded.role,
    is_active = excluded.is_active;
