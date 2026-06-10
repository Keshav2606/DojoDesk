do $$
declare
  seed_user_id uuid := '11111111-1111-1111-1111-111111111111';
  seed_academy_id uuid := '22222222-2222-2222-2222-222222222222';
begin
  insert into auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    confirmation_token,
    recovery_token,
    email_change_token_new,
    email_change,
    created_at,
    updated_at
  )
  values (
    seed_user_id,
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'sensei@dodesk.com',
    crypt('DojoDesk@123', gen_salt('bf')),
    now(),
    jsonb_build_object('provider', 'email', 'providers', array['email']),
    jsonb_build_object('full_name', 'Sensei Rajan Iyer'),
    '',
    '',
    '',
    '',
    now(),
    now()
  )
  on conflict (id) do update
  set
    email = excluded.email,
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
    seed_user_id::text,
    seed_user_id,
    jsonb_build_object(
      'sub', seed_user_id::text,
      'email', 'sensei@dodesk.com',
      'email_verified', true,
      'phone_verified', false
    ),
    'email',
    now(),
    now(),
    now()
  )
  on conflict (provider_id, provider) do update
  set
    user_id = excluded.user_id,
    identity_data = excluded.identity_data,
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
    seed_academy_id,
    'Shotokan Dojo',
    'Kothrud, Pune',
    '+91 98765 00112',
    'sensei@dodesk.com',
    'https://dodesk.example'
  )
  on conflict (id) do update
  set
    name = excluded.name,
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
    seed_user_id,
    'Sensei Rajan Iyer',
    '+91 98765 00112'
  )
  on conflict (id) do update
  set
    full_name = excluded.full_name,
    phone = excluded.phone,
    updated_at = now();

  insert into public.academy_users (
    academy_id,
    user_id,
    role,
    is_active
  )
  values (
    seed_academy_id,
    seed_user_id,
    'owner',
    true
  )
  on conflict (academy_id, user_id) do update
  set
    role = excluded.role,
    is_active = excluded.is_active;
end $$;
