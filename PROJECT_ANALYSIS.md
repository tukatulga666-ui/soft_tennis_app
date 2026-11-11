# Soft Tennis Tournament Management — Төслийн шинжилгээний тайлан

> Статус: **Зөвхөн шинжилгээ ба төлөвлөгөө.** Ямар ч код, backend, DB, Prisma schema/migration өөрчлөгдөөгүй. `.env` файлыг нээгээгүй, файл устгаагүй.
> Нэмэлт: зөвхөн энэ `PROJECT_ANALYSIS.md` ба [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md)-г үүсгэсэн/шинэчилсэн; `flutter analyze` (зөвхөн унших) ажиллуулсан.
> **Шинэчлэл 2026-11-01:** Таны шийдвэрүүд (3 платформ, light theme, backend өөрчлөх зөвшөөрөл, аюулгүй байдал, бүрэн функц) §10-д нэгтгэгдэв. §8 ба §9 нь **хуучирсан** — одоогийн төлөвлөгөө `IMPLEMENTATION_PLAN.md`-д.
> **Таны зөвшөөрлийг хүлээж байна** — хэрэгжүүлэлт эхлээгүй.

---

## 1. Ерөнхий дүр зураг

| Хэсэг | Технологи | Төлөв |
|---|---|---|
| `soft_tennis_app` | Flutter (Dart SDK ^3.13.5), dio, flutter_secure_storage, provider, intl | UI-ийн mock прототип. **Backend-тэй бодитоор холбогдоогүй** |
| `soft-tennis-backend` | NestJS 12, Prisma 5.22, PostgreSQL, JWT (passport-jwt), bcrypt | Үндсэн API ажиллахаар бичигдсэн, гэхдээ хэд хэдэн алдаа/эмзэг цэгтэй |
| `stitch_soft_tennis` | Google Stitch: 26 дэлгэц (`code.html` + `.png`) + `DESIGN.md` | Загварын эх сурвалж |

---

## 2. Flutter frontend

### 2.1 Бүтэц (`soft_tennis_app/lib`)

| Файл | Хэмжээ / мөр | Тайлбар |
|---|---|---|
| `main.dart` | 40 мөр | `MaterialApp`, dark theme, 5 route |
| `services/api_service.dart` | 101 мөр | dio клиент (login, tournaments, standings, playoffs) |
| `screens/auth/login_screen.dart` | 207 | Mock, API дууддаггүй |
| `screens/admin/admin_dashboard_screen.dart` | 187 | Mock (hardcoded тоо/нэр) |
| `screens/referee_dashboard_screen.dart` | 276 | Mock; `screens/` шууд дотор (referee/ хавтасгүй) |
| `screens/match/match_schedule_screen.dart` | 274 | Mock |
| `screens/match/match_score_screen.dart` | 248 | Mock; локал `setState`, API-д хадгалдаггүй |
| `screens/match/match_setup_screen.dart` | 163 | Mock |
| `screens/match/scoring_details_rules_screen.dart` | 136 | Mock |
| `screens/standings/standings_screen.dart` | 207 | Mock |
| `screens/tournaments/tournament_list_screen.dart` | 197 | Mock |

### 2.2 Бүртгэлтэй route (`main.dart`)
`/login`, `/schedule`, `/match-score`, `/admin-dashboard`, `/referee-dashboard`.

**Route-д бүртгэгдээгүй, гэхдээ файл нь байгаа дэлгэцүүд:** `StandingsScreen`, `TournamentListScreen`, `MatchSetupScreen`, `ScoringDetailsRulesScreen` → одоогоор аппаас хүрэх боломжгүй (`MatchSetupScreen` зөвхөн `/match-score` руу шилжинэ, өөрөө ямар ч route-оор нээгдэхгүй).

### 2.3 Навигаци/логик
- `LoginScreen` товч нь **API дуудахгүй**, бүх хэрэглэгчийг `/schedule` руу шууд явуулна (role-д суурилсан чиглүүлэлтгүй). Талбарын default утга `athlete@softtennis.mn` / `••••••••••••` (placeholder нууц үг бодит утга болж явна).
- `Нууц үг мартсан`, `Бүртгүүлэх`, бараг бүх `onPressed: () {}` хоосон handler (admin, tournament list, score screen, login г.м.).
- Bottom navigation, `provider` state, auth guard, logout — **байхгүй**. `pubspec.yaml`-д `provider` байгаа ч ашиглаагүй.
- Бүх өгөгдөл hardcoded (нэр, оноо, тоо).

### 2.4 `flutter analyze` үр дүн
32 issue: 1 warning (`_selectedTab` ашиглагдаагүй — `match_schedule_screen.dart:11`), үлдсэн нь `info` (голдуу deprecated `withOpacity` → `withValues`). **Compile error байхгүй.**

---

## 3. NestJS backend

Модулиуд: `AppModule` → `PrismaModule`, `AuthModule`, `TournamentModule`, `TeamModule`, `MatchModule` (+ `@nestjs/observe`). Порт: `PORT ?? 3001`, CORS нээлттэй (`enableCors()`).

### 3.1 API endpoint-ууд

| Method | Зам | Эрх | Үүрэг |
|---|---|---|---|
| POST | `/auth/register` | Нээлттэй | Бүртгэл (`email, password, name, gender, role`) |
| POST | `/auth/login` | Нээлттэй | Буцаах: `{message, accessToken, role}` |
| POST | `/tournaments` | ADMIN | Тэмцээн үүсгэх (`title,type,maxGames?,startDate,endDate?`) |
| GET | `/tournaments` | Нээлттэй | Жагсаалт (+teams, matches) |
| GET | `/tournaments/:id` | Нээлттэй | Дэлгэрэнгүй (+teams.members.user, matches) |
| POST | `/tournaments/:id/draw-groups` | ADMIN | Сугалаа `{groups: string[]}` |
| PATCH | `/tournaments/:id/status` | ADMIN | `{status}` UPCOMING/ONGOING/COMPLETED |
| POST | `/tournaments/:id/playoffs` | ADMIN | Хасагдах шатны тоглолт үүсгэх |
| GET | `/tournaments/:id/standings` | Нээлттэй | ⚠️ Бодит standings **биш** (§5) |
| POST | `/teams` | ADMIN | Баг үүсгэх `{name?, tournamentId, userIds[]}` |
| GET | `/teams/tournament/:tournamentId` | Нээлттэй | Багууд + гишүүд |
| POST | `/teams/:teamId/members` | ADMIN | Гишүүн нэмэх `{userId}` |
| GET | `/teams/:teamId/members` | Нээлттэй | Гишүүд |
| PATCH | `/teams/:teamId/group` | ADMIN | `{groupName}` |
| POST | `/matches` | ADMIN | `{tournamentId, team1Id, team2Id}` |
| GET | `/matches/tournament/:tournamentId` | Нээлттэй | Тэмцээний тоглолтууд (+team1, team2) |
| PATCH | `/matches/:id/score` | ADMIN, REFEREE | `{gamesWonTeam1, gamesWonTeam2, status, winnerId?}` |
| PATCH | `/matches/:id/schedule` | ADMIN | `{courtNumber?, startTime?}` |
| GET | `/` | Нээлттэй | Hello (default) |

Auth: JWT payload `{sub, email, role}`, 1 өдрийн хугацаа; `JwtAuthGuard` + `RolesGuard` (`@Roles`).

### 3.2 Backend-ийн дутагдал / эрсдэл (код өөрчлөхгүй, зөвхөн тэмдэглэл)

| # | Ноцтой байдал | Асуудал | Байршил |
|---|---|---|---|
| B1 | 🔴 Өндөр | **Нууц үгийн hash олон нийтэд задарна**: `include: { user: true }` нь `password` талбарыг оролцуулна. Нээлттэй `GET /tournaments`, `/tournaments/:id`, `/teams/tournament/:id`, `/teams/:id/members` бүгд hash буцаана | `tournament.service.ts` `findOne`, `team.service.ts` `findByTournament`, `getTeamMembers` |
| B2 | 🔴 Өндөр | **Хэн ч өөрийгөө ADMIN болгож бүртгүүлж чадна** (`role` body-оос ирнэ) | `auth.service.ts` `register` |
| B3 | 🔴 Өндөр | JWT secret кодонд hardcode (`SOFT_TENNIS_SUPER_SECRET_KEY`) | `auth.module.ts`, `jwt.strategy.ts` |
| B4 | 🟠 Дунд | `ValidationPipe` глобал идэвхжээгүй → бүх DTO validation (`class-validator`) **ажиллахгүй** | `main.ts` |
| B5 | 🟠 Дунд | `RegisterDto.role` нь `@IsOptional` байхгүй тул (ValidationPipe асаахад) заавал шаардагдана; одоо ч `role ?? 'USER'` логиктой зөрчилтэй | `register.dto.ts` |
| B6 | 🟠 Дунд | Статусын утга **үл тохирно**: оноо шинэчлэх нь `FINISHED`/`ONGOING` гэж бичдэг, харин standings нь `COMPLETED` шүүнэ → dead logic | `match.service.ts` (3-р комент), `tournament.service.ts` `getGroupStandings` |
| B7 | 🟠 Дунд | `GET /tournaments/:id/standings` нь `getTournamentStandings` дуудаж **тоглолтын жагсаалт** буцаадаг; бодит `getGroupStandings` ямар ч controller-д холбогдоогүй | `tournament.service.ts` төгсгөл |
| B8 | 🟠 Дунд | `updateMatchResult` (scoreHistory, автомат дэвших) **controller-д холбогдоогүй**; `PATCH :id/score` зөвхөн гараар оноо тавина, `scoreHistory`/дэвшилтийг ашигладаггүй | `match.controller.ts` / `match.service.ts` |
| B9 | 🟡 Бага | Бизнес алдаа `throw new Error(...)` → HTTP **500** (404/400 биш); Flutter-д ойлгомжгүй алдаа | `tournament.service.ts`, `match.service.ts` |
| B10 | 🟡 Бага | `findOne` олдохгүй үед `null` (200 OK) буцаана | `tournament.service.ts` |
| B11 | 🟡 Бага | Login хариу `userId`, `name`, `email` буцаахгүй → апп профайл харуулах боломжгүй; хэрэглэгч жагсаах (`GET /users`, `/me`) endpoint байхгүй (баг үүсгэхэд `userIds` хэрэгтэй) | `auth.service.ts` |
| B12 | 🟡 Бага | `@prisma/client` нь `devDependencies`-д (prod install-д алдаа үүсгэж болзошгүй); `@nestjs/observe` placeholder key `'YOUR_APP_KEY'` | `package.json`, `app.module.ts` |
| B13 | 🟡 Бага | `drawGroups` `sort(() => Math.random() - 0.5)` — тэгш бус shuffle; `generatePlayoffs` бүх багийг хамруулан эрэмбэлдэг (хэсэг тус бүрээр биш) | `tournament.service.ts` |
| B14 | ⚪ Мэдээлэл | `main.ts` лог дахь порт 3001 hardcode | `main.ts` |
| B15 | ⚪ Мэдээлэл | Spec тестүүд зөвхөн "should be defined"; `PrismaService` нь provider-д байхгүй тул `*.service.spec.ts` унах магадлалтай (шалгаагүй) | `src/**/*.spec.ts` |

> `.env` файл жагсаалтад харагдсангүй (зөвхөн `.env.example`); бид нээгээгүй. `DATABASE_URL` хаанаас ирж буйг шалгаагүй.

---

## 4. Prisma / PostgreSQL

Provider: PostgreSQL, `DATABASE_URL` (env). Нэг migration: `20261029090409_init`. **Schema ба migration SQL тохирч байна** (ялгаа олдсонгүй).

```
User(id uuid, email unique, password, name, gender[MALE|FEMALE], role[ADMIN|REFEREE|USER], createdAt)
Tournament(id, title, type[8 төрөл], maxGames=7, startDate?, endDate?, status String="UPCOMING", createdAt)
Team(id, name?, groupName?, tournamentId→Tournament[cascade], createdAt)
TeamMember(id, teamId→Team[cascade], userId→User[cascade])
Match(id, tournamentId→Tournament[cascade], team1Id?→Team, team2Id?→Team,
      gamesWonTeam1, gamesWonTeam2, scoreHistory Json?, status String="PENDING",
      stage String="GROUP", winnerId String?, courtNumber Int?, startTime DateTime?, createdAt)
```

Анхаарах зүйлс (өөрчлөхгүй, зөвхөн мэдэгдэж байх):
- `Tournament.status`, `Match.status`, `Match.stage` нь **enum биш String** → утгын зөрүү (B6) бий болох үндсэн шалтгаан.
- `Match.winnerId` нь relation биш (FK байхгүй).
- `TeamMember` дээр `@@unique([teamId, userId])` байхгүй → давхар гишүүн нэмэгдэж болно.
- Frontend-ийн шаардлагатай талбарууд байхгүй: тамирчны клуб/чансаа/профайл, шүүгчийн томилгоо, гомдол/протокол, мэдэгдэл. Эдгээр Stitch дэлгэцүүд Prisma-д дэмжигдээгүй.
- ID нь **UUID (String)**.

---

## 5. Frontend ↔ Backend холболтын алдаанууд

| # | Асуудал | Flutter | Backend | Үр дагавар |
|---|---|---|---|---|
| C1 | 🔴 **Token хадгалагдахгүй**: түлхүүрийн нэр зөрүүтэй | `response.data['access_token']` | `accessToken` | Нэвтэрсэн ч token хадгалагдахгүй |
| C2 | 🔴 **Authorization header буруу**: хэзээ ч бодит token илгээхгүй, `'******'` literal мөр (`api_service.dart:30`) | `'******'` | `Authorization: Bearer <token>` | Бүх ADMIN/REFEREE endpoint 401 өгнө |
| C3 | 🔴 ID төрөл зөрүү: `int id` | `getTournamentDetails(int id)`, `getGroupStandings(int)`, `generatePlayoffs(int)` | UUID `String` | Төрөл/логик алдаа |
| C4 | 🔴 Буруу endpoint | `POST /tournaments/$id/playoffs/generate` | `POST /tournaments/:id/playoffs` | 404 |
| C5 | 🟠 Хариуны төрөл | `getGroupStandings` → `List`; `generatePlayoffs` → `List` | standings: тоглолтын `List` (B7); playoffs: `{message, matches}` **Object** | Parse алдаа (`type 'Map' is not subtype of 'List'`) |
| C6 | 🟠 Алдааны мессеж | `error.response?.data['message']` ихэвчлэн String гэж үзнэ | NestJS validation үед `message` нь **массив**; JSON биш хариуд `data` нь String | Cast алдаа |
| C7 | 🟠 `login(username, …)` | `email` талбарт илгээнэ; UI-ийн шошго "Нэвтрэх нэр / И-мэйл / Утас" | Зөвхөн `@IsEmail` (ValidationPipe асаахад) | Нэр/утасаар нэвтрэх боломжгүй — UI текст шинэчлэх шаардлагатай |
| C8 | 🟠 Role-д суурилсан чиглүүлэлт | Login хариуны `role` ашиглахгүй | `role` буцаадаг | ADMIN/REFEREE/USER-ийг салгахгүй |
| C9 | 🟠 `baseUrl = 'http://localhost:3001'` | Зөвхөн Web/Desktop | Android emulator-т `10.0.2.2`, бодит төхөөрөмжид LAN IP хэрэгтэй | Мобайл дээр холбогдохгүй |
| C10 | 🟡 Дутуу API-ууд Flutter-д байхгүй | Зөвхөн 6 дуудлага | Teams, Matches (list/score/schedule), draw-groups, status, register | Ихэнх backend endpoint frontend-д ашиглагдаагүй |
| C11 | 🟡 Модель/Provider байхгүй | `models/*`, `providers/*` бүгд хоосон | JSON-ы бүтэц (`team1`, `team2`, `scoreHistory`) | Dynamic `Map` ашиглах → type-safety байхгүй |
| C12 | 🟡 Хоосон байж болох талбарууд | — | `team1/team2` nullable (playoff placeholder), `Team.name` nullable | Null-safe parsing шаардлагатай |
| C13 | 🟡 Дэмжигдээгүй функцууд | Admin/referee/athlete mock дэлгэц | Протест, claim match, available matches, athletes, referee management, history, reports, result verification-д backend endpoint **байхгүй** | Зөвхөн UI-only эсвэл backend шинэчлэл шаардана (backend өөрчлөхгүй гэсэн дүрмээр зөвхөн mock) |

---

## 6. Хоосон, дутуу, алдаатай файлууд

### 6.1 Хоосон файлууд (0 byte)
**Flutter:**
- `lib/models/match_model.dart`, `standing_model.dart`, `tournament_model.dart`
- `lib/providers/auth_provider.dart`, `tournament_provider.dart`
- `lib/screens/claim_match_screen.dart`, `referee_management_screen.dart`
- `lib/screens/tournaments/tournament_detail_screen.dart`
- `lib/widgets/custom_button.dart, custom_card.dart` ← **нэг файл, нэрэнд таслал, зайтай** (хоёр тусдаа файл байх ёстой байсан; алдаатай нэр)
- `test/widget_test.dart`
- `web_entrypoint.dart` (төслийн root, 0 byte — ашиглагдаагүй)

### 6.2 Алдаатай / эргэлзээтэй
- `api_service.dart:30` — `'******'` (C2).
- `README.md` (app) — Flutter-ийн default; төслийн тайлбар байхгүй.
- `soft-tennis-backend/tsconfig.build.tsbuildinfo` — build artifact (git-ээс хасах).
- `soft-tennis-backend/.agents`, `.claude`, `.cursor`, `.devin` — tooling хавтас (хөндөөгүй).
- `main.dart` дахь комент "referee фолдер байхгүй…" — referee дэлгэц `screens/` шууд дотор (бүтцийн зөрүү).
- `login_screen.dart`: `Бүртгүүлэх`/`Нууц үг мартсан` handler хоосон; нууц үгийн default утга.
- Тест: `src/**/*.spec.ts` хоосон "defined" тестүүд.

---

## 7. Stitch загвартай харьцуулалт

### 7.1 Дизайны үндсэн зөрүү
| Зүйл | Stitch (`DESIGN.md`, PNG) | Одоогийн Flutter |
|---|---|---|
| Theme | **Light**: canvas `#F4F7FB`, карт `#FFFFFF`, navy `#123B72`/`#0C274E` hero/header | **Бүтэн dark**: `#0D1B2A` суурь |
| Үсгийн фонт | Space Grotesk (гарчиг/оноо), Plus Jakarta Sans (бие) | Анхдагч Roboto; фонт нэмээгүй |
| Өнгө | Primary `#002552`, Blue `#2878F0`, Teal `#20C997` (live/ялалт), Orange `#F97316` | Blue/Teal нийцнэ; Light surface/border (`#D9E2EC`), text `#0B192C`/`#5A6E85` байхгүй |
| Навигаци | Доод 5 tab: Нүүр, Хуваарь, Тэмцээн, Үр дүн, Профайл | Байхгүй (`pushNamed`) |
| Бусад | 8pt spacing, `tnum` tabular figures, label-caps 0.08em, glass эффект | Тусгай theme/token байхгүй, `withOpacity` deprecated |

### 7.2 Дэлгэц тус бүрийн харьцуулалт (Stitch 26)

| Stitch дэлгэц | Flutter одоо | Backend дэмжлэг | Шаардлага |
|---|---|---|---|
| `login` | `login_screen` (mock) | ✅ `/auth/login` | Шинэчлэх + API холбох |
| `home` | ❌ | Хэсэгчлэн (matches, standings) | **Шинээр** |
| `schedule` | ❌ | ✅ `GET /matches/tournament/:id` | **Шинээр** |
| `match_schedule` | `match_schedule_screen` (mock) | ✅ `PATCH :id/schedule` | Шинэчлэх |
| `tournaments_1` | `tournament_list_screen` (mock) | ✅ `GET /tournaments` | Шинэчлэх |
| `tournaments_2` | `tournament_detail_screen` (хоосон) | ✅ `GET /tournaments/:id` + status/draw | **Бичих** |
| `group_standings` | `standings_screen` (mock) | ⚠️ B7 (клиент талд тооцоолох) | Шинэчлэх |
| `groups_draws` | ❌ | ✅ `draw-groups`, `teams/:id/group` | **Шинээр** (ADMIN) |
| `knockout_bracket` | ❌ | ✅ `playoffs`, matches `stage` | **Шинээр** |
| `live_scoring` | `match_score_screen` (mock) | ✅ `PATCH :id/score` | Шинэчлэх |
| `live_score` | ❌ | ✅ matches (polling) | **Шинээр** |
| `scoring_details_rules` | `scoring_details_rules_screen` | Хэсэгчлэн (`scoreHistory`) | Шинэчлэх |
| `match_setup` | `match_setup_screen` | ✅ `POST /matches` | Шинэчлэх |
| `admin_dashboard` | `admin_dashboard_screen` (mock) | Хэсэгчлэн (aggregate endpoint байхгүй) | Шинэчлэх |
| `referee_dashboard` | `referee_dashboard_screen` (mock) | ⚠️ Шүүгчийн томилгоо schema-д байхгүй | Шинэчлэх (хэсэгчлэн mock) |
| `live_monitor` | ❌ | Хэсэгчлэн | **Шинээр** |
| `result_verification` | ❌ | ❌ | **Шинээр** (UI-only) |
| `match_history` | ❌ | Хэсэгчлэн (`status`) | **Шинээр** |
| `available_matches`, `claim_match` | `claim_match_screen` (хоосон) | ❌ | UI-only |
| `athletes`, `athlete_profile` | ❌ | ❌ (`users` list endpoint байхгүй) | UI-only |
| `referee_management` | хоосон | ❌ | UI-only |
| `protests_protocols` | ❌ | ❌ | UI-only |
| `reports_users` | ❌ | ❌ | UI-only |

Нийт: Flutter-д **9 дэлгэц** байна (бүгд mock/dark), **3 дэлгэцийн файл хоосон**, Stitch-ийн **13 дэлгэц огт байхгүй** (шинээр хэрэгтэй).

---

## 8. Backend-ийг хэвээр хадгалсан Flutter шинэчлэлтийн төлөвлөгөө *(ХУУЧИРСАН — §10 ба IMPLEMENTATION_PLAN.md-г үзнэ үү)*

> ⚠️ Энэ хэсэг нь "backend өөрчлөхгүй" гэсэн анхны нөхцөлд бичигдсэн байсан. Одоо backend өөрчлөхийг зөвшөөрсөн тул **IMPLEMENTATION_PLAN.md** давамгайлна. Түүхийн зорилгоор хэвээр үлдээв.

> Backend-д ямар ч өөрчлөлт хийхгүй. Backend-д дэмжлэггүй функцүүдийг **UI-only (mock/"Тун удахгүй")** болгож тэмдэглэнэ.

**Phase 0 — Бэлтгэл (зөвшөөрлийн дараа)**
1. Фонтууд (`google_fonts` эсвэл assets), `flutter analyze` суурь шалгалт.
2. `lib/core/` бүтэц: `theme/` (Stitch token-ууд: light ColorScheme, TextTheme, spacing), `config/api_config.dart` (платформоос хамаарсан baseUrl), `widgets/`.

**Phase 1 — Data layer**
3. `ApiService` засвар: `accessToken`, `Authorization: Bearer <token>`, UUID `String` ID, зөв playoffs endpoint, 401 handling, массив/String `message` боловсруулалт (C1–C6).
4. Моделууд: `UserSession`, `Tournament`, `Team`, `Match` (nullable team1/team2/name), `Standing`.
5. **Standings-ийг клиент талд** `GET /matches/tournament/:id`-ээс тооцоолох (B7), статусыг `FINISHED` **болон** `COMPLETED` хоёуланг хүлээн авах (B6).
6. Providers (`provider`): `AuthProvider` (token, role, logout), `TournamentProvider`, `MatchProvider`; loading/error/empty state.
7. Файлын нэр засах: `custom_button.dart, custom_card.dart` → `custom_button.dart`, `custom_card.dart` (шинэ файл, хуучныг устгахаас өмнө зөвшөөрөл авна).

**Phase 2 — Shell ба Auth**
8. `LoginScreen` (Stitch `login`) + бодит нэвтрэлт, role → admin / referee / user-ийн нүүр.
9. Доод 5-tab навигаци (Нүүр, Хуваарь, Тэмцээн, Үр дүн, Профайл), auth guard, бүх route бүртгэх.

**Phase 3 — Backend-д дэмжигдсэн дэлгэцүүд** (Stitch-ээр дахин бичих)
Тэмцээний жагсаалт/дэлгэрэнгүй → Хуваарь/Match schedule → Standings → Knockout bracket → Groups & draws (ADMIN) → Match setup (ADMIN) → Live scoring (REFEREE/ADMIN, `PATCH :id/score`) → Live score (spectator, polling) → Home → Admin/Referee dashboard.

**Phase 4 — UI-only дэлгэцүүд** (backend дэмжлэггүй)
Athletes, athlete profile, referee management, protests/protocols, reports/users, claim/available matches, result verification — mock өгөгдөлтэй, "backend дэмжлэг хүлээгдэж байна" тэмдэглэгээтэй.

**Phase 5 — Чанар**
10. `withOpacity` → `withValues`, `_selectedTab` засвар, widget/unit тест, `README` шинэчлэл, `flutter analyze` цэвэр болгох.

---

## 9. Анхны асуултууд *(§10-д хариулагдсан / шинэчлэгдсэн)*

1. **Theme:** Stitch-ийн дагуу **light** болгох уу, эсвэл одоогийн dark-ыг хадгалах уу? (Stitch `DESIGN.md` нь light.)
2. **Backend-ийн асуудлууд (B1, B2, B3, B4, B6, B7):** Таны дүрмээр бид хөндөхгүй. Тусад нь засах уу, эсвэл frontend талд тойрон гарах уу (жишээ нь standings-ийг клиентээр тооцох)?
3. **Backend-д дэмжлэггүй дэлгэцүүд (§7.2, "UI-only"):** UI-only mock байлгах уу, эсвэл Phase 4-ийг орхих уу?
4. **Target платформ:** Web (Chrome) / Android / iOS? (baseUrl-д нөлөөлнө.)
5. **Live score:** polling (жишээ нь 5 сек тутам) хангалттай юу? (WebSocket backend-д байхгүй.)
6. **Хоосон `custom_button.dart, custom_card.dart` файл:** хоёр файл болгон салгаж хуучныг устгахыг зөвшөөрөх үү?

**Зөвшөөрөл өгөх хүртэл ямар ч хэрэгжүүлэлт эхлэхгүй.**

---

## 10. Шинэчлэл (2026-11-01): шийдвэрүүд, нэмэлт илрүүлэлт, зөрчил

### 10.1 Таны шийдвэрүүд → анхны 6 асуултын хариу
| Анхны асуулт | Шийдвэр |
|---|---|
| 1. Theme | **Light**: Canvas `#F4F7FB`, Card `#FFFFFF`, Primary `#002552`, Blue `#2878F0`, Teal `#20C997`; Space Grotesk + Plus Jakarta Sans |
| 2. Backend алдаанууд (B1–B7) | Backend **өөрчилж болно**. Аюулгүй байдлын 6 асуудлыг (S1–S6) шийднэ |
| 3. Backend-д дэмжлэггүй дэлгэцүүд | **Mock үлдээхгүй** — API + DB өргөтгөлөөр бодитоор хэрэгжүүлнэ |
| 4. Платформ | **Android + iOS + Web** (нэг кодын сан) |
| 5. Live score | Эхлээд **polling**, дараа нь WebSocket-д бэлэн дизайн |
| 6. Хоосон файл устгах | Одоогоор файл устгахгүй; устгах бүрийг тусад нь зөвшөөрөлтэй |
| Schema/migration | Өөрчлөхөөс **өмнө** тайлбарлаж, төлөвлөгөөнд тусгана (IMPLEMENTATION_PLAN.md §7); одоо өөрчлөөгүй |

### 10.2 Шинээр илэрсэн баримтууд (энэ шинэчлэлийн үеэр шалгасан)

| # | Илрүүлэлт | Нөлөө |
|---|---|---|
| N1 | 🔴 **Space Grotesk ба Plus Jakarta Sans хоёулаа үндсэн кирилл (А–я) агуулдаггүй.** Google Fonts subset: Space Grotesk = latin/latin-ext/vietnamese; Plus Jakarta Sans = latin/latin-ext/vietnamese/cyrillic-ext. Stitch PNG-д кирилл гарчиг serif fallback-аар харагддаг нь үүнийг баталж байна. | Монгол текстэд кирилл fallback фонт заавал хэрэгтэй (IMPLEMENTATION_PLAN X5, Q2) |
| N2 | 🔴 **Android `release` manifest-д `INTERNET` permission байхгүй** (зөвхөн `debug`, `profile`-д) | Release build сүлжээгүй болно |
| N3 | Android `applicationId = com.example.soft_tennis_app`; iOS/Web нэр, `index.html` "A new Flutter project." — placeholder | Release өмнө бодит id/нэр |
| N4 | **Android 9+ HTTP (cleartext), iOS ATS** dev-д локал HTTP-г хаана → `network_security_config`/`NSAllowsLocalNetworking` (зөвхөн debug) | §3.5 |
| N5 | **Windows дээр iOS build хийх боломжгүй** (macOS/Xcode шаардлагатай) | macOS CI (M-11) |
| N6 | Backend `.git` **0 commit**; `.env` `.gitignore`-д орсон ✔ (tracked `.env` олдсонгүй); **root болон Flutter app git-д байхгүй** | Version control шийдвэр (Q11) |
| N7 | Хатуу кодлогдсон JWT secret `SOFT_TENNIS_SUPER_SECRET_KEY` (`auth.module.ts`, `jwt.strategy.ts`) нь ил болсон → **солих** шаардлагатай | S3 |
| N8 | Stitch-ийн 8 дэлгэц desktop/tablet (өргөн >850px): `admin_dashboard`, `athletes`, `groups_draws`, `live_monitor`, `match_schedule`, `protests_protocols`, `referee_management`, `tournaments_2`; үлдсэн 17 нь mobile | Responsive дизайны жишиг (X12) |
| N9 | Flutter 3.47.7 / Dart `^3.13.5` (энэ машин); `flutter analyze` 32 санамж (1 warning, 0 error) | CI-д version pin |
| N10 | Soft Tennis дүрмийн интернет дэх хоёрдогч эх сурвалжууд **бие биедээ зөрчилдөж байна** (4-оноотой гейм/7-гейм match ↔ 7-оноотой сэт/best-of-3) | Албан ёсны эх сурвалж шаардлагатай — дүрмийн хөдөлгүүрийг баталгаажуулалтгүй бичихгүй (IMPLEMENTATION_PLAN §9) |

### 10.3 Шаардлагуудын хоорондын зөрчил (товч — дэлгэрэнгүй IMPLEMENTATION_PLAN.md §2)
- **Backend хэвээр** (өмнөх дүрэм) ↔ **Backend өөрчилнө** (шинэ шийдвэр) → шинэ шийдвэр давамгайлна, одоогийн endpoint-ын **замууд хадгалагдана**.
- **"Нэвтрэх нэр/имэйл/утас"** (Stitch) ↔ DB-д зөвхөн `email` → `username`, `phone` нэмэх санал (M1).
- **Primary `#002552`** ↔ `DESIGN.md`-ийн "Elevated Navy `#123B72`" → хоёуланг нь token болгоно.
- **"Mock үлдээхгүй"** ↔ 8 Stitch дэлгэцэд backend байхгүй → ажлын хэмжээ томорно (API+DB).
- **Нэг тэмцээн = 1 `type`** (одоогийн schema) ↔ Stitch "олон ангилал", багийн төрлүүд (`*_TEAM`) → олон ангилал/багийн уулзалтын загвар шаардлагатай (M-3, M-12).
- **Role `USER`** ↔ шаардлага "Athlete" → enum нэрийг өөрчлөхгүй, `USER`=Athlete.

### 10.4 Дутуу мэдээлэл (хамгийн чухал)
1. 🔴 **"Өмнө өгсөн Admin/Referee/Athlete бүх шаардлага"-ын бүрэн жагсаалт энэ сессэд байхгүй** — матрицыг (IMPLEMENTATION_PLAN §10) Stitch + таны §5 жагсаалтаас эргэн сэргээв. Анхны жагсаалтыг өгнө үү.
2. 🔴 Soft Tennis-ийн **албан ёсны дүрмийн эх сурвалж**.
3. Багийн тэмцээний формат, олон ангилал, чансааны томьёо, хэсгийн шат/tie-break, гомдлын журам, claim журам, мэдэгдлийн суваг, deploy/домэйн, bundle id.

Бүрэн жагсаалт: IMPLEMENTATION_PLAN.md §2.2 (M-1…M-14), §14.2 (Q1–Q15).

### 10.5 Дараагийн алхам
Хэрэгжүүлэлтийн нэгдсэн төлөвлөгөө (Phase 0–8, хамаарал, эрсдэл, DB өргөтгөлийн санал, зөвшөөрлийн хаалга): **[IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md)**.

**Таны зөвшөөрөл (G0) болон Q1–Q15 хариуг хүлээж байна. Зөвшөөрөл өгөх хүртэл ямар ч хэрэгжүүлэлт, migration, seed, файл устгалт эхлэхгүй.**

> **Явцын шинэчлэлт:** G0 болон Phase 0 G1 зөвшөөрөгдөж, Phase 0-ийн суурь хэрэгжүүлэлт хийгдсэн; Android release/APK permission, Prisma generate/backend build, GitHub Actions CI run #2 (Gitleaks, backend, Flutter, Android, iOS) амжилттай. `User.isActive` байхгүй тул идэвхгүй хэрэглэгчийн хамгаалалтын шалгалт нээлттэй, Phase 0 хаагдаагүй. Дараагийн Phase-ийн G1 хараахан олгогдоогүй; migration бүр GM, seed/bootstrap GS тусдаа хэвээр. Одоогийн дэлгэрэнгүй төлөв: [IMPLEMENTATION_PLAN_v5.6.md](./IMPLEMENTATION_PLAN_v5.6.md).
