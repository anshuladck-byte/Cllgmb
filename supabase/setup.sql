-- Run once in Supabase SQL Editor.
create table public.students (
 student_id uuid primary key references auth.users(id) on delete cascade,
 email text not null unique,
 usn text not null unique check (usn ~ '^[A-Z0-9]{1,32}$'),
 phone_number text not null check (phone_number ~ '^[0-9]{10}$'),
 photo_path text,
 created_at timestamptz not null default now()
);
alter table public.students enable row level security;
revoke all on public.students from anon, authenticated;
grant select on public.students to authenticated;
grant update(photo_path) on public.students to authenticated;
create policy student_read on public.students for select to authenticated using (auth.uid()=student_id);
create policy student_photo on public.students for update to authenticated using (auth.uid()=student_id) with check (auth.uid()=student_id and photo_path=auth.uid()::text||'/profile');
create function public.create_verified_student() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.email_confirmed_at is not null and (TG_OP='INSERT' or old.email_confirmed_at is null) then
 insert into public.students(student_id,email,usn,phone_number) values(new.id,new.email,upper(trim(new.raw_user_meta_data->>'usn')),new.raw_user_meta_data->>'phone_number');
 end if;
 return new;
end; $$;
create trigger verified_student after insert or update of email_confirmed_at on auth.users for each row execute function public.create_verified_student();
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('student-photos','student-photos',false,2097152,array['image/jpeg','image/png','image/webp']);
create policy photo_insert on storage.objects for insert to authenticated with check(bucket_id='student-photos' and name=auth.uid()::text||'/profile');
create policy photo_read on storage.objects for select to authenticated using(bucket_id='student-photos' and name=auth.uid()::text||'/profile');
create policy photo_update on storage.objects for update to authenticated using(bucket_id='student-photos' and name=auth.uid()::text||'/profile') with check(bucket_id='student-photos' and name=auth.uid()::text||'/profile');
