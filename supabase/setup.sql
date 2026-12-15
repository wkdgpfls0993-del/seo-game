-- =====================================================================
-- 게임으로 즐기는 사회 · Supabase 설정
-- 사용법: Supabase 대시보드 → SQL Editor → New query → 이 파일 전체를 붙여 넣기
--         → 맨 아래 [첫 관리자 이메일]을 바꾸고 → Run
-- 여러 번 실행해도 괜찮아요 (이미 있는 것은 건너뛰거나 새로 고쳐요).
-- =====================================================================

-- 1. 관리자 허용 목록 -------------------------------------------------
create table if not exists public.admins (
  email      text primary key check (email = lower(email)),
  created_at timestamptz not null default now()
);

-- 2. 게임 목록 --------------------------------------------------------
create table if not exists public.games (
  id          text primary key check (id ~ '^[a-z0-9][a-z0-9-]*$'),
  title       text not null,
  thumb       text not null default '',
  subjects    text[] not null default '{}',
  modes       text[] not null default '{}',
  description text not null default '',
  url         text not null default '',
  status      text not null default 'soon' check (status in ('live', 'soon', 'hidden')),
  sort        int  not null default 0,
  updated_at  timestamptz not null default now()
);

-- 3. 로그인한 사람이 관리자인지 확인 ------------------------------------
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admins
    where email = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- 4. 접근 규칙 (누구나 보기, 관리자만 고치기) -------------------------
alter table public.games  enable row level security;
alter table public.admins enable row level security;

drop policy if exists "games_read"   on public.games;
drop policy if exists "games_insert" on public.games;
drop policy if exists "games_update" on public.games;
drop policy if exists "games_delete" on public.games;
create policy "games_read"   on public.games for select using (status <> 'hidden' or public.is_admin());
create policy "games_insert" on public.games for insert to authenticated with check (public.is_admin());
create policy "games_update" on public.games for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "games_delete" on public.games for delete to authenticated using (public.is_admin());

drop policy if exists "admins_read"   on public.admins;
drop policy if exists "admins_insert" on public.admins;
drop policy if exists "admins_delete" on public.admins;
create policy "admins_read"   on public.admins for select to authenticated using (public.is_admin());
create policy "admins_insert" on public.admins for insert to authenticated with check (public.is_admin());
-- 자기 자신은 지울 수 없어요 (관리자가 0명이 되는 것을 막아요)
create policy "admins_delete" on public.admins for delete to authenticated
  using (public.is_admin() and email <> lower(coalesce(auth.jwt() ->> 'email', '')));

-- 5. 허용 목록에 없는 이메일은 가입 자체를 막기 -------------------------
create or replace function public.only_listed_admins_can_sign_up() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.admins where email = lower(new.email)) then
    raise exception 'not_in_admin_list';
  end if;
  return new;
end;
$$;
drop trigger if exists only_listed_admins on auth.users;
create trigger only_listed_admins
  before insert on auth.users
  for each row execute function public.only_listed_admins_can_sign_up();

-- 6. 썸네일 저장소 (누구나 보기, 관리자만 올리기) -----------------------
insert into storage.buckets (id, name, public)
values ('thumbs', 'thumbs', true)
on conflict (id) do update set public = true;

drop policy if exists "thumbs_insert" on storage.objects;
drop policy if exists "thumbs_update" on storage.objects;
drop policy if exists "thumbs_delete" on storage.objects;
create policy "thumbs_insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'thumbs' and public.is_admin());
create policy "thumbs_update" on storage.objects for update to authenticated
  using (bucket_id = 'thumbs' and public.is_admin());
create policy "thumbs_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'thumbs' and public.is_admin());

-- 7. 처음 게임 4개 넣기 (이미 있으면 건너뜀) ---------------------------
insert into public.games (id, title, thumb, subjects, modes, description, url, status, sort) values
  ('world-profiler', '월드 프로파일러', 'thumbs/world-profiler.jpg', array['중학 사회①']::text[], array['개인', '모둠·팀 대항']::text[], '국제 회의 개최 후보국 명단이 사라졌어요! 위치·수도·특징이 담긴 힌트 카드를 한 장씩 열며 어느 나라인지 추리해요. 힌트를 적게 열수록 점수가 높아요. 수사할 대륙과 문항 수를 골라 혼자서, 또는 전자칠판으로 모둠 대항전을 할 수 있어요.', 'https://www.hnedu.co.kr/content/society/hnedu_worldpro_261013.html', 'live', 1),
  ('emoji-quiz', '이거 제 이모지야 (나라 편)', 'thumbs/emoji-quiz.jpg', array['중학 사회①']::text[], array['반 전체', '모둠·팀 대항']::text[], '나라가 이모지로 자기소개를 해요! 자연환경 → 생활·산업 → 상징 순서로 나오는 이모지 힌트를 보고 반 전체가 나라를 맞히는 ''이모지 자기소개 퀴즈''와, 출제자가 이모지 5개로 나라를 설명하는 ''이모지 캐치마인드'' 두 가지 모드가 있어요.', 'https://emoji-quiz-flame.vercel.app', 'soon', 2),
  ('global-club', '글로벌 동아리: 두근두근 언박싱', 'thumbs/global-club.jpg', array['중학 사회①']::text[], array['개인', '반 전체']::text[], '전 세계에서 글로벌 교류 동아리로 소포가 도착했어요. 상자에 붙은 국기 우표를 보고 어느 나라에서 왔는지 맞혀요. 상자 개수(10·20·30개)와 난이도를 골라 도전할 수 있어요.', 'https://global-flag-game.vercel.app', 'soon', 3),
  ('world-match', '월드 매치', 'thumbs/world-match.jpg', array['중학 사회①', '중학 사회②']::text[], array['개인']::text[], '''1년 내내 반팔'' vs ''오로라 뜨는 겨울''! 기후·정주 공간·에너지·세금과 복지·일과 삶·문화 다양성을 다룬 12번의 밸런스게임으로 내 선택을 모으면, 나와 닮은 나라 조합을 알려 줘요.', 'https://balance-game-seven.vercel.app', 'soon', 4)
on conflict (id) do nothing;

-- 8. 첫 관리자 이메일 ★ 아래 이메일을 본인 이메일로 바꾸세요 ★ ------------
insert into public.admins (email)
values (lower('your-email@hnedu.co.kr'))
on conflict (email) do nothing;
