-- حفظ المتون: صف واحد لكل مستخدم فيه حالة التطبيق كاملة (JSON).
-- في نفس مشروع Supabase متاع تطبيق مراجعة القرآن، باش الحساب يكون واحد.
create table public.mutun_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.mutun_state enable row level security;

-- كل مستخدم يقرا ويبدّل كان الصف متاعو.
create policy "read own mutun state" on public.mutun_state for select to authenticated using ((select auth.uid()) = user_id);
create policy "insert own mutun state" on public.mutun_state for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "update own mutun state" on public.mutun_state for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "delete own mutun state" on public.mutun_state for delete to authenticated using ((select auth.uid()) = user_id);

-- التحديث المباشر بين أجهزة نفس المستخدم.
alter publication supabase_realtime add table public.mutun_state;
