-- Выполнить один раз в SQL Editor нового проекта Supabase.
create table public.progress (
 user_id uuid not null references auth.users(id) on delete cascade,
 course_id text not null check (course_id in ('math','russian','english','physics','cs','social')),
 primary key(user_id,course_id)
);
alter table public.progress enable row level security;
revoke all on public.progress from anon, authenticated;
grant select, insert, update on public.progress to authenticated;
create policy "Read own progress" on public.progress for select to authenticated using (auth.uid() = user_id);
create policy "Insert own progress" on public.progress for insert to authenticated with check (auth.uid() = user_id);
create policy "Update own progress" on public.progress for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create table public.applications (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 1 and 100),
 email text not null check (char_length(email) between 3 and 254),
 course text not null check (course in ('math','russian','english','physics','cs','social')),
 created_at timestamptz not null default now()
);
alter table public.applications enable row level security;
revoke all on public.applications from anon, authenticated;
grant insert(name,email,course) on public.applications to anon, authenticated;
create policy "Submit application" on public.applications for insert to anon, authenticated with check (true);
-- Перед публичным запуском замените прямую запись заявок на серверный endpoint с CAPTCHA и rate limiting.
