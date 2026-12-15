# 게임으로 즐기는 사회

해냄에듀 사회 수업 게임 모음 인트로 페이지입니다. 게임 목록과 관리자 계정은 Supabase 데이터베이스에 저장되고, 관리자 페이지에서 저장하면 인트로 페이지에 **바로** 반영됩니다.

## 파일
| 파일 | 내용 |
|---|---|
| `index.html` | 인트로 페이지 (게임 카드 · 자세히 보기 팝업 · 플레이는 새 창 · 오른쪽 위 🔒 관리자 버튼) |
| `admin.html` | 관리자 페이지 (로그인 · 게임 추가·수정·순서·삭제 · 관리자 계정) |
| `config.js` | Supabase 주소와 Publishable key |
| `games.js` | 백업 목록. 데이터베이스에 연결되지 않을 때 인트로 페이지가 대신 보여 준다 |
| `supabase/setup.sql` | Supabase 처음 설정용 SQL (테이블·접근 규칙·썸네일 저장소·처음 게임 4개·첫 관리자) |
| `thumbs/` | 처음 게임 4개의 썸네일. 새로 올리는 썸네일은 Supabase 저장소에 들어간다 |
| `assets/` | 공용 스타일(`hub.css`), 카드 그리기(`hub.js`), 데이터 불러오기(`data.js`), 해냄에듀 CI |

## 처음 설정 (한 번만)
1. **SQL 실행**: Supabase 대시보드 → SQL Editor → New query → `supabase/setup.sql` 전체를 붙여 넣는다 → 맨 아래 `your-email@hnedu.co.kr`을 첫 관리자 이메일로 바꾼다 → Run.
2. **키 넣기**: Project Settings → API Keys → **Publishable key**(또는 `anon` `public` 키)를 복사해 `config.js`의 `supabaseKey`에 붙여 넣는다. ⚠️ `secret`이나 `service_role` 키는 절대 넣지 않는다.
3. **로그인 설정**: Authentication → Sign In / Providers → Email
   - Enable Email provider: 켜기
   - Allow new users to sign up: **켜기** (관리자 목록에 있는 이메일만 가입되도록 SQL에서 막아 둠)
   - Confirm email: **켜기**
4. **주소 설정**: Authentication → URL Configuration
   - Site URL: 배포 주소의 `admin.html` (예: `https://내-사이트.vercel.app/admin.html`)
   - Redirect URLs: `https://내-사이트.vercel.app/**` 추가 (해냄 도메인으로 옮기면 그 주소도 추가)
5. 깃허브 저장소에 이 폴더를 올리고 Vercel로 배포한다.
6. 배포된 `admin.html` → **처음이에요 (계정 만들기)** → 1번에 넣은 이메일과 새 비밀번호 → 메일의 확인 링크 클릭 → 로그인 완료.

## 평소 사용
- 게임 고치기·추가·순서 바꾸기 → **저장하고 바로 반영**. 인트로 페이지를 새로 고치면 바뀌어 있다.
- 관리자 추가: '관리자 계정'에 이메일을 넣는다 → 그분이 **처음이에요 (계정 만들기)**에서 비밀번호를 정하고 메일 확인.
- 관리자 삭제: 목록의 × (자기 자신은 지울 수 없다). 지우는 즉시 권한이 사라진다.
- 비밀번호를 잊으면 로그인 화면의 **비밀번호를 잊었어요**.
- 가끔 **백업 파일(games.js) 받기**로 받아 깃허브에 올려 두면, 데이터베이스가 멈춰도 인트로 페이지가 비지 않는다.

## 보안
- 누가 무엇을 할 수 있는지는 Supabase 서버가 확인한다 (`setup.sql`의 접근 규칙). 페이지 코드를 고쳐도 관리자가 아니면 바꿀 수 없다.
- 비밀번호는 Supabase가 보관한다. 이 폴더의 어떤 파일에도 비밀번호가 들어가지 않는다.
- Supabase 무료 플랜은 오래 접속이 없으면 프로젝트가 잠시 멈출 수 있다. 그동안에는 인트로 페이지가 `games.js` 백업 목록을 보여 준다.

## Supabase 자동 깨우기 (깃허브 액션)
- `.github/workflows/keep-supabase-awake.yml`이 사흘마다 게임 목록을 한 번 읽어 프로젝트가 멈추지 않게 한다. 주소와 키는 `config.js`에서 읽는다.
- 깃허브 저장소의 **Actions** 탭에서 실행 기록을 볼 수 있다. 실패하면 깃허브가 메일로 알려 준다 → Supabase 대시보드에서 멈췄는지 확인한다.
- 깃허브는 저장소에 60일 동안 아무 변경이 없으면 예약 실행을 꺼 버린다. 그때 Actions 탭에 켜기 버튼이 나오니 눌러 주거나, 가끔 백업 파일을 올려 두면 된다.
