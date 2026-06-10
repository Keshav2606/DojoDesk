create extension if not exists pgcrypto;

do $$
begin
  create type public.user_role as enum ('owner', 'instructor', 'fee_manager', 'parent_student');
exception when duplicate_object then null;
end $$;

do $$
begin
  create type public.student_status as enum ('active', 'inactive', 'left', 'suspended');
exception when duplicate_object then null;
end $$;

do $$
begin
  create type public.attendance_status as enum ('present', 'absent', 'late', 'excused');
exception when duplicate_object then null;
end $$;

do $$
begin
  create type public.payment_mode as enum ('cash', 'upi', 'bank_transfer', 'card', 'other');
exception when duplicate_object then null;
end $$;

do $$
begin
  create type public.certificate_type as enum ('belt_promotion', 'participation', 'achievement', 'fee_receipt');
exception when duplicate_object then null;
end $$;

do $$
begin
  create type public.belt_level as enum ('white', 'yellow', 'orange', 'green', 'blue', 'purple', 'brown', 'black');
exception when duplicate_object then null;
end $$;

create table if not exists public.academies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_url text,
  address text,
  phone text,
  email text,
  website text,
  signature_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  photo_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.academy_users (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role public.user_role not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (academy_id, user_id)
);

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  student_code text not null,
  full_name text not null,
  photo_url text,
  dob date,
  gender text,
  guardian_name text,
  guardian_phone text,
  guardian_email text,
  address text,
  joining_date date not null default current_date,
  current_belt public.belt_level not null default 'white',
  last_promotion_date date,
  status public.student_status not null default 'active',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, student_code)
);

create table if not exists public.batches (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  name text not null,
  description text,
  primary_instructor_id uuid references public.profiles(id),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, name)
);

create table if not exists public.batch_schedules (
  id uuid primary key default gen_random_uuid(),
  batch_id uuid not null references public.batches(id) on delete cascade,
  day_of_week int not null check (day_of_week between 0 and 6),
  start_time time not null,
  end_time time not null
);

create table if not exists public.student_batches (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  batch_id uuid not null references public.batches(id) on delete cascade,
  joined_at date not null default current_date,
  left_at date,
  is_active boolean not null default true,
  unique (student_id, batch_id, is_active)
);

create table if not exists public.attendance_sessions (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  batch_id uuid not null references public.batches(id) on delete cascade,
  session_date date not null,
  marked_by uuid not null references public.profiles(id),
  remarks text,
  created_at timestamptz not null default now(),
  unique (batch_id, session_date)
);

create table if not exists public.attendance_records (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  session_id uuid not null references public.attendance_sessions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  status public.attendance_status not null,
  remarks text,
  created_at timestamptz not null default now(),
  unique (session_id, student_id)
);

create table if not exists public.fee_types (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  name text not null,
  amount numeric(10,2) not null default 0,
  is_recurring boolean not null default false,
  recurrence_interval text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, name)
);

create table if not exists public.fee_invoices (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  fee_type_id uuid not null references public.fee_types(id),
  invoice_no text not null,
  billing_month date,
  amount numeric(10,2) not null,
  due_date date,
  status text not null default 'unpaid' check (status in ('unpaid', 'partial', 'paid', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, invoice_no)
);

create table if not exists public.fee_payments (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  invoice_id uuid references public.fee_invoices(id) on delete set null,
  student_id uuid not null references public.students(id) on delete cascade,
  amount numeric(10,2) not null,
  payment_mode public.payment_mode not null,
  payment_date date not null default current_date,
  transaction_ref text,
  received_by uuid references public.profiles(id),
  receipt_no text not null,
  receipt_url text,
  remarks text,
  created_at timestamptz not null default now(),
  unique (academy_id, receipt_no)
);

create table if not exists public.belt_exams (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  title text not null,
  exam_date date not null,
  location text,
  examiner_name text,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.belt_exam_students (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  belt_exam_id uuid not null references public.belt_exams(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  current_belt public.belt_level not null,
  target_belt public.belt_level not null,
  kihon_score numeric(5,2),
  kata_score numeric(5,2),
  kumite_score numeric(5,2),
  discipline_score numeric(5,2),
  result text not null default 'pending' check (result in ('pending', 'passed', 'failed')),
  remarks text,
  unique (belt_exam_id, student_id)
);

create table if not exists public.belt_promotions (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  from_belt public.belt_level not null,
  to_belt public.belt_level not null,
  promotion_date date not null,
  belt_exam_student_id uuid references public.belt_exam_students(id),
  remarks text,
  created_at timestamptz not null default now()
);

create table if not exists public.certificates (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references public.academies(id) on delete cascade,
  student_id uuid references public.students(id) on delete set null,
  certificate_type public.certificate_type not null,
  title text not null,
  certificate_no text not null,
  file_url text,
  issued_date date not null default current_date,
  issued_by uuid references public.profiles(id),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (academy_id, certificate_no)
);

create table if not exists public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid references public.academies(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  token text not null,
  platform text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (user_id, token)
);

create index if not exists idx_academy_users_user on public.academy_users(user_id, is_active);
create index if not exists idx_students_academy_status on public.students(academy_id, status);
create index if not exists idx_students_academy_belt on public.students(academy_id, current_belt);
create index if not exists idx_attendance_sessions_date on public.attendance_sessions(academy_id, session_date);
create index if not exists idx_attendance_records_student on public.attendance_records(academy_id, student_id);
create index if not exists idx_fee_invoices_due on public.fee_invoices(academy_id, status, due_date);
create index if not exists idx_fee_payments_date on public.fee_payments(academy_id, payment_date);
create index if not exists idx_belt_exams_date on public.belt_exams(academy_id, exam_date);
create index if not exists idx_certificates_student on public.certificates(academy_id, student_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_academies_updated_at on public.academies;
create trigger set_academies_updated_at
before update on public.academies
for each row execute function public.set_updated_at();

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists set_students_updated_at on public.students;
create trigger set_students_updated_at
before update on public.students
for each row execute function public.set_updated_at();

drop trigger if exists set_batches_updated_at on public.batches;
create trigger set_batches_updated_at
before update on public.batches
for each row execute function public.set_updated_at();

drop trigger if exists set_fee_types_updated_at on public.fee_types;
create trigger set_fee_types_updated_at
before update on public.fee_types
for each row execute function public.set_updated_at();

drop trigger if exists set_fee_invoices_updated_at on public.fee_invoices;
create trigger set_fee_invoices_updated_at
before update on public.fee_invoices
for each row execute function public.set_updated_at();

create or replace function public.is_academy_member(target_academy uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.academy_users au
    where au.academy_id = target_academy
      and au.user_id = (select auth.uid())
      and au.is_active = true
  );
$$;

create or replace function public.has_academy_role(target_academy uuid, allowed_roles public.user_role[])
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.academy_users au
    where au.academy_id = target_academy
      and au.user_id = (select auth.uid())
      and au.role = any(allowed_roles)
      and au.is_active = true
  );
$$;

revoke all on function public.is_academy_member(uuid) from public;
revoke all on function public.has_academy_role(uuid, public.user_role[]) from public;
grant execute on function public.is_academy_member(uuid) to authenticated;
grant execute on function public.has_academy_role(uuid, public.user_role[]) to authenticated;

alter table public.academies enable row level security;
alter table public.profiles enable row level security;
alter table public.academy_users enable row level security;
alter table public.students enable row level security;
alter table public.batches enable row level security;
alter table public.batch_schedules enable row level security;
alter table public.student_batches enable row level security;
alter table public.attendance_sessions enable row level security;
alter table public.attendance_records enable row level security;
alter table public.fee_types enable row level security;
alter table public.fee_invoices enable row level security;
alter table public.fee_payments enable row level security;
alter table public.belt_exams enable row level security;
alter table public.belt_exam_students enable row level security;
alter table public.belt_promotions enable row level security;
alter table public.certificates enable row level security;
alter table public.device_tokens enable row level security;

drop policy if exists "members can view academies" on public.academies;
create policy "members can view academies"
on public.academies for select
to authenticated
using (public.is_academy_member(id));

drop policy if exists "owners can update academies" on public.academies;
create policy "owners can update academies"
on public.academies for update
to authenticated
using (public.has_academy_role(id, array['owner']::public.user_role[]))
with check (public.has_academy_role(id, array['owner']::public.user_role[]));

drop policy if exists "users can view own profile" on public.profiles;
create policy "users can view own profile"
on public.profiles for select
to authenticated
using (id = (select auth.uid()));

drop policy if exists "users can update own profile" on public.profiles;
create policy "users can update own profile"
on public.profiles for update
to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

drop policy if exists "users can insert own profile" on public.profiles;
create policy "users can insert own profile"
on public.profiles for insert
to authenticated
with check (id = (select auth.uid()));

drop policy if exists "members can view academy users" on public.academy_users;
create policy "members can view academy users"
on public.academy_users for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners can manage academy users" on public.academy_users;
create policy "owners can manage academy users"
on public.academy_users for all
to authenticated
using (public.has_academy_role(academy_id, array['owner']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner']::public.user_role[]));

drop policy if exists "academy members can view students" on public.students;
create policy "academy members can view students"
on public.students for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can insert students" on public.students;
create policy "owners and instructors can insert students"
on public.students for insert
to authenticated
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "owners and instructors can update students" on public.students;
create policy "owners and instructors can update students"
on public.students for update
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "owners can delete students" on public.students;
create policy "owners can delete students"
on public.students for delete
to authenticated
using (public.has_academy_role(academy_id, array['owner']::public.user_role[]));

drop policy if exists "members can view batches" on public.batches;
create policy "members can view batches"
on public.batches for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage batches" on public.batches;
create policy "owners and instructors can manage batches"
on public.batches for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view batch schedules" on public.batch_schedules;
create policy "members can view batch schedules"
on public.batch_schedules for select
to authenticated
using (
  exists (
    select 1
    from public.batches b
    where b.id = batch_id
      and public.is_academy_member(b.academy_id)
  )
);

drop policy if exists "owners and instructors can manage batch schedules" on public.batch_schedules;
create policy "owners and instructors can manage batch schedules"
on public.batch_schedules for all
to authenticated
using (
  exists (
    select 1
    from public.batches b
    where b.id = batch_id
      and public.has_academy_role(b.academy_id, array['owner','instructor']::public.user_role[])
  )
)
with check (
  exists (
    select 1
    from public.batches b
    where b.id = batch_id
      and public.has_academy_role(b.academy_id, array['owner','instructor']::public.user_role[])
  )
);

drop policy if exists "members can view student batches" on public.student_batches;
create policy "members can view student batches"
on public.student_batches for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage student batches" on public.student_batches;
create policy "owners and instructors can manage student batches"
on public.student_batches for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view attendance sessions" on public.attendance_sessions;
create policy "members can view attendance sessions"
on public.attendance_sessions for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage attendance sessions" on public.attendance_sessions;
create policy "owners and instructors can manage attendance sessions"
on public.attendance_sessions for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view attendance records" on public.attendance_records;
create policy "members can view attendance records"
on public.attendance_records for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage attendance records" on public.attendance_records;
create policy "owners and instructors can manage attendance records"
on public.attendance_records for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view fee types" on public.fee_types;
create policy "members can view fee types"
on public.fee_types for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and fee managers can manage fee types" on public.fee_types;
create policy "owners and fee managers can manage fee types"
on public.fee_types for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','fee_manager']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','fee_manager']::public.user_role[]));

drop policy if exists "members can view invoices" on public.fee_invoices;
create policy "members can view invoices"
on public.fee_invoices for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and fee managers can manage invoices" on public.fee_invoices;
create policy "owners and fee managers can manage invoices"
on public.fee_invoices for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','fee_manager']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','fee_manager']::public.user_role[]));

drop policy if exists "members can view payments" on public.fee_payments;
create policy "members can view payments"
on public.fee_payments for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and fee managers can manage payments" on public.fee_payments;
create policy "owners and fee managers can manage payments"
on public.fee_payments for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','fee_manager']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','fee_manager']::public.user_role[]));

drop policy if exists "members can view belt exams" on public.belt_exams;
create policy "members can view belt exams"
on public.belt_exams for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage belt exams" on public.belt_exams;
create policy "owners and instructors can manage belt exams"
on public.belt_exams for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view belt exam students" on public.belt_exam_students;
create policy "members can view belt exam students"
on public.belt_exam_students for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage belt exam students" on public.belt_exam_students;
create policy "owners and instructors can manage belt exam students"
on public.belt_exam_students for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view belt promotions" on public.belt_promotions;
create policy "members can view belt promotions"
on public.belt_promotions for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage belt promotions" on public.belt_promotions;
create policy "owners and instructors can manage belt promotions"
on public.belt_promotions for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "members can view certificates" on public.certificates;
create policy "members can view certificates"
on public.certificates for select
to authenticated
using (public.is_academy_member(academy_id));

drop policy if exists "owners and instructors can manage certificates" on public.certificates;
create policy "owners and instructors can manage certificates"
on public.certificates for all
to authenticated
using (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]))
with check (public.has_academy_role(academy_id, array['owner','instructor']::public.user_role[]));

drop policy if exists "users can manage own device tokens" on public.device_tokens;
create policy "users can manage own device tokens"
on public.device_tokens for all
to authenticated
using (user_id = (select auth.uid()) and public.is_academy_member(academy_id))
with check (user_id = (select auth.uid()) and public.is_academy_member(academy_id));

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;

insert into storage.buckets (id, name, public)
values
  ('academy-assets', 'academy-assets', false),
  ('student-photos', 'student-photos', false),
  ('student-documents', 'student-documents', false),
  ('certificates', 'certificates', false),
  ('receipts', 'receipts', false),
  ('gallery', 'gallery', false),
  ('marketing-assets', 'marketing-assets', false)
on conflict (id) do nothing;
