# Soft Tennis Tournament Management — Хэрэгжүүлэлтийн нэгдсэн төлөвлөгөө

> **Статус: ТӨЛӨВЛӨГӨӨ. Хэрэгжүүлэлт эхлээгүй. Таны зөвшөөрлийг хүлээж байна.**
> Огноо: 2026-11-01 · Хамт уншина: [PROJECT_ANALYSIS.md](./PROJECT_ANALYSIS.md)
>
> Энэ баримтыг бичихдээ ямар ч код, DB, Prisma schema/migration өөрчлөөгүй, `.env` нээгээгүй, файл устгаагүй.
> Зөвхөн `PROJECT_ANALYSIS.md` болон `IMPLEMENTATION_PLAN.md`-г шинэчилсэн.

## Агуулга
1. [Шийдвэрийн нэгтгэл](#1-шийдвэрийн-нэгтгэл)
2. [Зөрчил ба дутуу мэдээллийн бүртгэл](#2-зөрчил-ба-дутуу-мэдээллийн-бүртгэл)
3. [Платформын төлөвлөгөө (Android / iOS / Web)](#3-платформын-төлөвлөгөө-android--ios--web)
4. [UI/UX — дизайн системийн төлөвлөгөө](#4-uiux--дизайн-системийн-төлөвлөгөө)
5. [Архитектур](#5-архитектур)
6. [Аюулгүй байдлын төлөвлөгөө](#6-аюулгүй-байдлын-төлөвлөгөө)
7. [Database өргөтгөлийн санал (зөвшөөрөл шаардлагатай)](#7-database-өргөтгөлийн-санал-зөвшөөрөл-шаардлагатай)
8. [API endpoint-ын төлөвлөгөө](#8-api-endpoint-ын-төлөвлөгөө)
9. [Live scoring ба Soft Tennis дүрмийн хөдөлгүүр](#9-live-scoring-ба-soft-tennis-дүрмийн-хөдөлгүүр)
10. [Шаардлагын хамрах хүрээний матриц](#10-шаардлагын-хамрах-хүрээний-матриц)
11. [Хөгжүүлэлтийн үе шатууд (Phase 0–8)](#11-хөгжүүлэлтийн-үе-шатууд-phase-08)
12. [Хамаарал, дараалал, эрсдэлийн нэгтгэл](#12-хамаарал-дараалал-эрсдэлийн-нэгтгэл)
13. [Тестийн ерөнхий стратеги](#13-тестийн-ерөнхий-стратеги)
14. [Зөвшөөрлийн хаалга ба нээлттэй асуултууд](#14-зөвшөөрлийн-хаалга-ба-нээлттэй-асуултууд)

---

## 1. Шийдвэрийн нэгтгэл

| # | Шийдвэр | Эх сурвалж |
|---|---|---|
| D1 | Нэг Flutter кодын сангаас **Android, iOS, Web** (эхний хувилбар) | Таны шийдвэр |
| D2 | **Light theme**: Canvas `#F4F7FB`, Card `#FFFFFF`, Primary `#002552`, Blue `#2878F0`, Teal `#20C997`; фонт Space Grotesk + Plus Jakarta Sans | Таны шийдвэр + Stitch `DESIGN.md` |
| D3 | Flutter, NestJS, PostgreSQL, Prisma бүтцийг хадгалж **өргөтгөнө** | Таны шийдвэр |
| D4 | **Backend өөрчлөхийг зөвшөөрсөн.** DB schema/migration өөрчлөхөөс **өмнө** тайлбарлаж, төлөвлөгөөнд тусгана (§7) | Таны шийдвэр |
| D5 | Аюулгүй байдлын 6 асуудлыг шийднэ (§6) | Таны шийдвэр |
| D6 | Admin / Referee / Athlete бүх функцийг **бодитоор** (mock-оор биш) хэрэгжүүлнэ; backend-д байхгүйг API + DB-ээр өргөтгөнө | Таны шийдвэр |
| D7 | Live scoring: эхлээд **polling**, дараа нь **WebSocket**-д шилжих боломжтой дизайн | Таны шийдвэр |
| D8 | Оноолтын дүрмийг **албан ёсны дүрэмтэй тулгасны дараа** хэрэгжүүлнэ (§9) | Таны шийдвэр |
| D9 | 9 үе шат (Phase 0–8), үе шат бүрд 9 талбартай төлөвлөгөө (§11) | Таны шийдвэр |
| D10 | Одоогийн зөвшөөрөл: **зөвхөн төлөвлөгөө**; код/migration/файл устгах/`.env` нээх **хориотой** | Таны шийдвэр |

---

## 2. Зөрчил ба дутуу мэдээллийн бүртгэл

Эхний шаардлагуудыг хооронд нь тулгасны үр дүн. **Шийдвэр шаардсан** зүйлсийг §14-д асуулт болгон давтсан.

### 2.1 Зөрчил

| ID | Зөрчил | Санал болгож буй шийдэл |
|---|---|---|
| X1 | **Өмнөх дүрэм "backend/Prisma-д хүрэхгүй, endpoint-уудыг хадгал"** ↔ **шинэ шийдвэр "backend өөрчилж болно"**. | Шинэ шийдвэр давамгайлна. Гэхдээ **одоо байгаа endpoint-ын замыг хадгална** (backward-compatible). Хариуны бүтэц өөрчлөгдөх тохиолдлыг §8-д "⚠️ breaking" гэж тэмдэглэсэн. DB өөрчлөлт бүр §7-д бүртгэгдэж, **тусад нь зөвшөөрөл** авна. |
| X2 | **Stitch "Нэвтрэх нэр / И-мэйл / Утас"-аар нэвтэрнэ** ↔ DB-д зөвхөн `email` бий. | Хоёр сонголт: (a) зөвхөн email болгож UI-г засах; (b) `username`, `phone` нэмэх (M1 migration). **Санал: (b)** — `identifier` нэг талбараар нэвтэрнэ. Шийдвэр шаардлагатай (Q4). |
| X3 | **"Нууц үг сэргээх"** ↔ имэйл/SMS илгээх үйлчилгээ тодорхойгүй (нууц түлхүүр шаардана). | SMTP/SMS provider-ийг сонгох хүртэл backend талд `MailService` интерфэйс + dev-д console transport. Provider-ийн түлхүүр зөвхөн орчны хувьсагчид (Q5). |
| X4 | **Primary `#002552`** (таны шийдвэр, `DESIGN.md` frontmatter) ↔ `DESIGN.md` текстэд "Elevated Navy `#123B72` — 45% давамгай". | Хоёуланг нь token болгоно: `primary=#002552`, `primaryContainer/headerNavy=#123B72`, `subNavy=#0C274E`. Hero/header-д `#123B72`, текст/товчны primary-д `#002552`. |
| X5 | 🔴 **Space Grotesk ба Plus Jakarta Sans хоёулаа үндсэн кирилл (А–Я, а–я) тэмдэгт агуулдаггүй.** Google Fonts subset: Space Grotesk = latin, latin-ext, vietnamese; Plus Jakarta Sans = latin, latin-ext, vietnamese, **cyrillic-ext** (энэ нь Ү, Ө-г багтаадаг ч үндсэн А–я-г биш). Stitch PNG-д кирилл гарчиг serif fallback-аар харагдаж байгаа нь үүнийг батлана. | Фонтуудыг **латин үсэг/тоонд** ашиглаж, кириллд **fallback фонт** (жишээ нь Inter/Noto Sans/Manrope — Ү, Ө-тэй, OFL лицензтэй, assets-д багцалсан) тохируулна. Гарчигт Space Grotesk-ийн дүр төрх алдагдана — Q2. Phase 0-д бодит рендер шалгалттай. |
| X6 | **"Нэг админы бүртгэл нээлттэй register-ээр ADMIN болохыг хаах"** ↔ анхны ADMIN хаанаас гарах вэ? | Нэг удаагийн **bootstrap CLI/seed** (`ADMIN_BOOTSTRAP_EMAIL/PASSWORD` орчны хувьсагчаар). Үүнийг ажиллуулах нь DB-д өгөгдөл бичих тул тусад нь зөвшөөрөл. Дараа нь ADMIN нь бусад ADMIN/REFEREE-г үүсгэнэ. |
| X7 | **Role: ADMIN / REFEREE / USER** ↔ шаардлагад "Athlete". | Enum-г **нэрлэж өөрчлөхгүй** (миграцийн эрсдэл): `USER` = Athlete. Athlete-ийн нэмэлт мэдээлэл `AthleteProfile`-д. UI-д "Тамирчин" гэж харуулна. Q7. |
| X8 | **Тоглолтын статус**: код `FINISHED`/`ONGOING`, standings `COMPLETED`, Stitch "баталгаажуулах" алхамтай. | Нэг enum `MatchStatus` (§7 M3, expand/contract миграци). Шилжилтийн хугацаанд `FINISHED` ≡ `COMPLETED`. |
| X9 | **Stitch-ийн "Сэт 3:1", "7-оос 4 хожил"** ↔ backend `gamesWonTeam1/2` (гейм) | Нэр томьёог дүрмийн баталгаажуулалтын дараа тогтооно (§9). Шаардлагатай бол `Сэт`→`Гейм` UI текст засна. |
| X10 | **`GET /tournaments/:id/standings` нэр** ↔ бодит хариу нь тоглолтын жагсаалт. | ⚠️ Хариуг бодит standings болгож засна. Одоо энэ endpoint-ыг зөв ашиглаж буй клиент байхгүй (Flutter зөв дууддаггүй) тул эрсдэл бага. |
| X11 | **"Backend-д байхгүй функцийг mock-оор үлдээхгүй"** ↔ 26 Stitch дэлгэцийн 8 нь backend дэмжлэггүй. | Бүгдэд нь API+DB (§7, §8) төлөвлөсөн. Mock огт үлдээхгүй. Харин **ажлын хэмжээ томорно** — §12-т. |
| X12 | **Responsive нэг код** ↔ Stitch дизайн ихэнх нь mobile (PNG өргөн 290–630px), зарим нь desktop (`admin_dashboard`, `athletes`, `groups_draws`, `live_monitor`, `match_schedule`, `protests_protocols`, `referee_management`, `tournaments_2`: өргөн >850px). | 8 desktop дэлгэц = wide layout-ын жишиг. Mobile дэлгэцүүд tablet/desktop-д хоёр багана/Rail-аар өргөтгөгдөнө (Stitch-д байхгүй хувилбарыг `DESIGN.md`-ийн 4/8/12 баганын дүрмээр гаргана). |
| X13 | **Dart SDK `^3.13.5`, Flutter 3.47.7** (энэ машин) ↔ багийн бусад гишүүн/CI. | Flutter хувилбарыг тогтмол (`.fvmrc` эсвэл CI-д pin). |
| X14 | **`@prisma/client` `devDependencies`-д**, Prisma 5.22 + `prisma.config.ts` | Phase 0-д `dependencies` руу шилжүүлж, `prisma.config.ts`-ийн нийцлийг шалгана (файлыг одоо уншаагүй). |

### 2.2 Дутуу мэдээлэл (эхлэхээс өмнө хэрэгтэй)

| ID | Дутуу зүйл | Яагаад чухал |
|---|---|---|
| M-1 | 🔴 **"Миний өмнө өгсөн Admin, Referee, Athlete бүх шаардлага"** — энэ сессийн түүхэнд өмнөх шаардлагын бүрэн жагсаалт **байхгүй**. Би зөвхөн (a) §5-ын жагсаалт, (b) 26 Stitch дэлгэц, (c) backend-ийн одоогийн endpoint-уудаас эргэн сэргээв. | §10-ын матриц **ноорог**. Таны анхны жагсаалтыг (хуулж) өгвөл би матрицыг бүрэн тулгана. |
| M-2 | 🔴 **Албан ёсны Soft Tennis дүрмийн эх сурвалж** (ISTF хувилбар/огноо, эсвэл Монголын Софт Теннисний Холбооны дүрэм). Интернетээс олдсон хоёрдогч эх сурвалжууд **бие биедээ зөрчилдөж байна** (нэг нь "4 оноотой гейм, 7 гейм"; нөгөө нь "7 оноотой сэт, best-of-3"). | §9. Дүрэм баталгаажихаас өмнө оноолтын хөдөлгүүр бичихгүй. Албан ёсны PDF-г та өгөх эсвэл хаанаас авахыг зааж өгнө үү. |
| M-3 | **Багийн тэмцээний формат** (`MENS_TEAM`, `WOMENS_TEAM`, `MIXED_TEAM`): хэдэн тоглолт, ямар дараалал (хос/ганцаарчилсан), хэн ялснаар баг ялах | Одоогийн `Match` нь 1 баг vs 1 баг. Багийн уулзалт = олон дэд тоглолт. Загвар (§7 M3 `MatchRubber`) энэ мэдээлэлгүйгээр баталгаажихгүй. |
| M-4 | **Чансааны томьёо** (оноо, улирал, ялалтад хэдэн оноо, тэмцээний зэрэглэл) | `RankingEntry` тооцоо. |
| M-5 | **Хэсгийн шатны формат** (round-robin; хэсэг бүрээс хэд нь дэвших; тэнцсэн үеийн шалгуур: head-to-head, гейм зөрүү…) | `generatePlayoffs`-ыг зөв болгох, bracket (bye-тай) үүсгэх. |
| M-6 | **Гомдол/протоколын журам** (хугацаа, төлбөр, хэн шийдвэрлэх, протоколын загвар/талбарууд) | `Protest`/`MatchProtocol` талбарууд. |
| M-7 | **Claim хийх дүрэм**: шүүгч шууд авах уу, админ батлах уу; зэрэглэл/лицензийн шаардлага; зэрэгцээ 2 шүүгч claim хийвэл? | `RefereeAssignment` төлөв, concurrency. |
| M-8 | **Мэдэгдлийн суваг**: зөвхөн апп доторх (polling) уу, push (FCM/APNs/Web Push) уу? Firebase/Apple түлхүүр | Нууц түлхүүр, iOS entitlement. |
| M-9 | **Deploy орчин**: сервер/hosting, домэйн (web ба API ижил site уу?), HTTPS, DB hosting | Cookie/CORS шийдвэр (§3.4), CI/CD. |
| M-10 | **Android/iOS identifier**: одоо `com.example.soft_tennis_app`; бодит bundle id, апп нэр, дүрс, Apple Developer/Google Play бүртгэл | Release build, signing (Phase 8). |
| M-11 | **macOS/Xcode** — iOS build Windows дээр боломжгүй | CI macOS runner эсвэл Mac төхөөрөмж (§3.7). |
| M-12 | **Нэг тэмцээнд олон ангилал** (ганц тэмцээнд эрэгтэй/эмэгтэй/хос…) уу, эсвэл тэмцээн бүр 1 `type`-тай юу? Одоо `Tournament.type` нэг. Stitch `tournaments_1` "Бүртгүүлэх ангиллууд" гэж олон ангилал харуулж байна. | Тэмцээн→Ангилал (`TournamentCategory`) хуваах эсэх: том schema өөрчлөлт (Q9). |
| M-13 | **Өгөгдлийн хэл/цагийн бүс**: Монгол (UTC+8) цаг; i18n зөвхөн монгол уу? | DateTime-ыг UTC-д хадгалж, UI-д Asia/Ulaanbaatar. |
| M-14 | **Статистикийн жагсаалт** (ямар үзүүлэлт: хожлын хувь, сүүлийн 5, аче/алдаа… ?) | Мэдээлэл оноо-түвшний (point-level) event шаардах эсэх. |

---

## 3. Платформын төлөвлөгөө (Android / iOS / Web)

### 3.1 Нэг кодын сан
- Бүх платформ `lib/`-ийн нэг кодыг ашиглана. Платформоос хамаарсан зүйл (storage, URL, мэдэгдэл, файл хадгалалт) **интерфэйс + implementation**-оор тусгаарлана (`lib/core/platform/`).
- `linux/macos/windows` хавтас хэвээр үлдэнэ, гэхдээ **эхний хувилбарт дэмжихгүй**, CI-д build хийхгүй.
- `web_entrypoint.dart` (хоосон, root) — ашиглагдаж буй эсэхийг Phase 0-д шалгаж, шаардлагагүй бол устгах саналыг (зөвшөөрөлтэйгээр) гаргана.

### 3.2 Платформ тус бүрийн API base URL
`--dart-define` ашиглана (**нууц утга оруулахгүй**: бинарь дотор задардаг).

| Орчин | Анхдагч URL | Тайлбар |
|---|---|---|
| Web (dev) | `http://localhost:3001` | Тогтмол порт: `flutter run -d chrome --web-port 5000` (CORS whitelist-д) |
| Android emulator | `http://10.0.2.2:3001` | `localhost` нь emulator өөрийгөө заана |
| iOS simulator | `http://localhost:3001` | |
| Бодит төхөөрөмж (dev) | `http://<LAN-IP>:3001` | Backend `0.0.0.0` дээр сонсдог (одоо тийм); firewall |
| Staging/Prod | `https://api.<домэйн>` | HTTPS заавал |

```
flutter run --dart-define-from-file=config/dev.android.json     # { "API_BASE_URL": "http://10.0.2.2:3001" }
```
`ApiConfig.baseUrl` = `String.fromEnvironment('API_BASE_URL')`; хоосон бол `kIsWeb`/`defaultTargetPlatform`-аар dev анхдагчийг сонгоно. `config/*.json` нь **зөвхөн нууц биш** утгатай (git-д орж болно); бодит prod URL-ыг CI хувьсагчаас өгнө.

### 3.3 Authentication ба storage
| Платформ | Access token | Refresh token | Тайлбар |
|---|---|---|---|
| Android | `flutter_secure_storage` (Keystore / EncryptedSharedPreferences) | ижил | `AndroidOptions(encryptedSharedPreferences: true)` |
| iOS | Keychain (`flutter_secure_storage`) | ижил | `first_unlock` accessibility; Keychain нь аппыг устгахад үлдэж болно → эхний ажиллалтад цэвэрлэх |
| Web | **Санах ойд** (page reload-д алдагдана) | **httpOnly + Secure + SameSite cookie** (санал) | `localStorage`-д JWT хадгалах нь XSS-д эмзэг. `flutter_secure_storage` web нь WebCrypto-оор шифрлэдэг ч түлхүүр нь мөн браузерт — "найдвартай хадгалалт" биш |

- Токен: **access 15 минут + refresh (эргэлттэй, hash-ээр DB-д хадгалагдана, олон төхөөрөмж)**. Одоогийн 1 өдрийн JWT-ийг орлоно.
- Cookie загвар нь API ба web **ижил site** (жишээ нь `app.example.mn` / `api.example.mn`) эсвэл `SameSite=None; Secure` + CORS `credentials` шаарддаг → **M-9, Q8**. Боломжгүй бол fallback: web дээр refresh token-ыг `localStorage`-д хадгалж, эрсдэлийг хүлээн зөвшөөрөх (санал болгохгүй).
- Нэг `AuthRepository` интерфэйс; implementation-ууд: `SecureStorageTokenStore` (mobile), `WebSessionTokenStore` (web).
- 401 → нэг удаа refresh → амжилтгүй бол logout + `/login`.

### 3.4 CORS (backend)
- `app.enableCors()` (одоо бүгдэд нээлттэй) → **`CORS_ORIGINS` орчны хувьсагчийн whitelist**, `credentials: true` (cookie сонгосон бол), `methods`, `allowedHeaders: Authorization, Content-Type`.
- Dev: `http://localhost:5000` (Flutter web тогтмол порт). Prod: web-ийн жинхэнэ origin.
- **Android/iOS нь CORS-д хамаарахгүй** (Origin header байхгүй) — гэхдээ whitelist нь тэднийг хаахгүй байх ёстой (Origin байхгүй хүсэлтийг зөвшөөрнө).
- Preflight (OPTIONS) тест e2e-д.

### 3.5 Permission ба платформын тохиргоо
| Зүйл | Android | iOS | Web |
|---|---|---|---|
| Интернэт | 🔴 **`INTERNET` зөвхөн debug/profile manifest-д байна; main (release) manifest-д ДУТУУ** → release build сүлжээгүй болно. Main-д нэмнэ | — | — |
| HTTP (cleartext) | Android 9+ `http`-ийг хаадаг → dev-д `network_security_config` (зөвхөн debug source set-д `10.0.2.2`/LAN) | ATS: HTTPS заавал; dev-д `NSAllowsLocalNetworking` (зөвхөн debug) | Mixed content: HTTPS web-ээс HTTP API дуудаж болохгүй |
| Зураг (avatar) | Photo Picker (permission хэрэггүй) | `NSPhotoLibraryUsageDescription`, `NSCameraUsageDescription` | `<input type=file>` |
| Push мэдэгдэл (M-8) | `POST_NOTIFICATIONS` (API 33+), FCM | APNs, Push capability, `UIBackgroundModes` | Web Push (service worker) — **эхний хувилбарт polling** |
| Файл экспорт (PDF/Excel) | `share_plus`/системийн хадгалалт (storage permission хэрэггүй) | Share sheet | Браузерийн download |
| Апп нэр/id | `com.example.soft_tennis_app` → бодит id | Bundle id | `<title>`, `description`, PWA manifest ("A new Flutter project" солих) |
| Дэлгэцийн чиглэл/тэсвэр | Portrait + landscape (scoreboard landscape-д гол) | ижил | — |
| Wake lock (live scoring) | `wakelock_plus` | ижил | Screen Wake Lock API |

### 3.6 Responsive UI
- Breakpoint (`DESIGN.md`): **mobile <600 (4 багана, 16px margin)**, **tablet 600–1023 (8 багана, 24px)**, **desktop ≥1024 (12 багана, max 1200–1440px, 32px)**.
- `AdaptiveScaffold`: mobile → доод 5-tab; tablet → `NavigationRail`; desktop → navy sidebar (Stitch-ийн admin дэлгэцтэй адил).
- Role-д тусгай shell: Athlete tab = Нүүр/Хуваарь/Тэмцээн/Үр дүн/Профайл; Referee = Нүүр/Томилгоо/Тоглолт/Түүх/Профайл; Admin = sidebar (Самбар, Тэмцээн, Тамирчид, Шүүгчид, Хуваарь, Үр дүн, Гомдол, Тайлан, Хэрэглэгч).
- Мөр/хүснэгт өндөр нягтралтай дэлгэцэд (standings, bracket): mobile-д accordion/tab ("1-р тойрог", "Шөвгийн 8"…), desktop-д бүтэн сүлжээ (`DESIGN.md` "Reflow Logic").
- Текст масштаб (accessibility) 1.0–1.3 тест; кирилл урт үгэнд overflow-гүй.

### 3.7 Build / test тохиргоо
| Платформ | Build | Тест | Анхааруулга |
|---|---|---|---|
| Web | `flutter build web --release --dart-define=...` (CanvasKit); URL strategy `path` бол сервер SPA rewrite | Chrome дээр `integration_test`/Playwright smoke | Анхны ачаалал (CanvasKit ~МБ); фонтыг assets-д багцлах |
| Android | `flutter build appbundle` (Play), `apk` (дотоод) | Emulator `integration_test` | Release signing keystore → **git-д ОРУУЛАХГҮЙ**, CI secret. `minSdk` одоо Flutter анхдагч |
| iOS | `flutter build ipa` | Simulator | 🔴 **Windows дээр build хийх боломжгүй** → macOS CI (GitHub Actions `macos-*`/Codemagic) эсвэл Mac (M-11). Signing, provisioning нууц |
- CI (GitHub Actions санал): `flutter analyze`, `flutter test`, web build, android build; backend `lint`, `test`, `test:e2e` (тусдаа тест DB-тэй).
- Flutter version pin; `flutter_lints` дүрэм шаардлагатай `info`-г цэвэрлэх (одоо 32 санамж).

---

## 4. UI/UX — дизайн системийн төлөвлөгөө

**Token-ууд** (`lib/core/theme/`):

| Token | Утга | Хэрэглээ |
|---|---|---|
| `canvas` | `#F4F7FB` | Scaffold суурь |
| `card` | `#FFFFFF` | Карт, хүснэгт |
| `primary` | `#002552` | Гарчиг, гол товч (хар хөх) |
| `navy` | `#123B72` | Header/hero/sidebar |
| `subNavy` | `#0C274E` | Scoreboard, bottom sheet |
| `blue` | `#2878F0` | Интерактив, идэвхтэй tab |
| `teal` | `#20C997` | Live, ялалт, match point |
| `orange` | `#F97316` | Анхааруулга (timeout, борооны саатал, tiebreak) |
| `border` | `#D9E2EC` | Хүснэгтийн хүрээ |
| `textPrimary` / `textMuted` | `#0B192C` / `#5A6E85` | Текст |
| `error` | `#BA1A1A` | `DESIGN.md` |
| Spacing | 4/8/16/24/40 (8pt grid) | |
| Radius | 4/8/12/16/24/full | |

- **Typography:** `DESIGN.md`-ийн 12 түвшнийг `TextTheme`-д. Тоон өгөгдөлд `FontFeature.tabularFigures()` (хамаарал: фонт `tnum`-г дэмжих эсэхийг Phase 0-д шалгана). `label-caps` letterSpacing 0.08em.
- **Фонт стратеги (X5):** латинд Space Grotesk/Plus Jakarta Sans, кириллд fallback (assets-д багцалсан). Хоёр хувилбарыг Phase 0-д жинхэнэ монгол текстээр рендер хийж харьцуулж, та сонгоно (Q2).
- **Glassmorphism** зөвхөн live feed-д (`BackdropFilter` — Web/Android-д гүйцэтгэл шалгах).
- **Дэлгэц бүрийн Stitch → Flutter зураглал:** Stitch HTML/PNG нь зөвхөн *хараа*; Flutter native widget-ээр шинээр бичнэ (HTML-ийг хөрвүүлэхгүй, WebView ашиглахгүй).
- **Бүрэлдэхүүн хэсгийн сан** (`lib/core/widgets/`): `AppCard`, `PrimaryButton`, `StatusChip` (ШУУД/ХҮЛЭЭГДЭЖ БУЙ…), `ScoreBoard`, `MatchCard`, `StandingsTable`, `BracketView`, `EmptyState`, `ErrorState`, `LoadingSkeleton`, `AdaptiveScaffold`.
- **Төлөвүүд:** бүх дэлгэцэд loading / empty / error / offline / unauthorized.
- **Хүртээмж:** контраст (teal `#20C997` цагаан дээр бага → текстэд primary ашиглах), 48dp touch target, Semantics.

---

## 5. Архитектур

### 5.1 Ерөнхий
```
Flutter (Android/iOS/Web) ──HTTPS/JSON──► NestJS API ──Prisma──► PostgreSQL
        │ polling (Phase 6)                │  (WebSocket gateway — дараа)
        └──────────── push/мэдэгдэл (сонголт) ◄──────┘
```
- Одоогийн NestJS модулиуд (`auth, tournament, team, match, prisma`) **хадгалагдана**; нэмэх: `config, users, athletes, clubs, rankings, registrations, courts, referees, scoring, results, protests, protocols, notifications, reports, audit, health`.

### 5.2 Flutter (feature-first)
```
lib/
  main.dart / app.dart
  core/ {config, theme, network (dio, interceptors), storage, router, widgets, utils, platform}
  features/
    auth/ {data, domain, presentation}
    tournaments/ athletes/ referees/ matches/ scoring/ standings/ bracket/
    schedule/ protests/ reports/ notifications/ admin/ profile/
```
- **State management:** `provider` (pubspec-д аль хэдийн байна, `ChangeNotifier`/`ProxyProvider`). Сонголт: Riverpod — **шаардлагагүй бол солихгүй** (Q10).
- **Navigation:** `go_router` (Web-ийн URL, deep link, role redirect). Одоогийн `Navigator.pushNamed` + `routes` map-ыг орлоно.
- **Data:** `Repository` → `ApiClient` (dio). DTO → model (`json_serializable`/гар). Бүх `dynamic Map` устгана.
- **Алдаа:** `ApiException(code, message, fieldErrors)`; NestJS `message` массив/String хоёуланг зөв задлах.
- **i18n:** `intl` + ARB (монгол анхдагч), хоосон `l10n` бэлтгэл.

### 5.3 Backend нэмэлт
- Глобал: `ConfigModule` (env validation), `ValidationPipe({whitelist, forbidNonWhitelisted, transform})`, `HttpExceptionFilter` (`throw new Error` → зөв HTTP код), `ClassSerializerInterceptor`/DTO response mapper (password-гүй), `helmet`, rate limit (`@nestjs/throttler`), `/health`, Swagger (dev), `Logger`.
- Бизнес алдаа: `Error` → `NotFound/BadRequest/Conflict/Forbidden`.
- `class-transformer` аль хэдийн dependency-д.
- Тоглолтын live state-ийг **service давхаргад** (transport-ээс хамааралгүй) → polling REST болон дараа нь WebSocket gateway хоёулаа ижил service дуудна (D7).

---

## 6. Аюулгүй байдлын төлөвлөгөө

| # | Шаардлага | Одоогийн байдал | Төлөвлөсөн засвар | Хаана | Баталгаажуулах тест |
|---|---|---|---|---|---|
| S1 | **Password hash API-аар буцаахгүй** | `include: { user: true }` бүх `GET /tournaments`, `/tournaments/:id`, `/teams/...`-д `password` буцаана (нээлттэй endpoint) | `user` select-ийг **allowlist** (`id, name, gender, clubId…`)-ээр хязгаарлах; `PublicUserDto`; глобал `ClassSerializerInterceptor` + `@Exclude()`; query helper `userPublicSelect` | `tournament.service.ts`, `team.service.ts`, шинэ `users/dto` | e2e: бүх response JSON-д `password` түлхүүр **байхгүй** (рекурсив шалгалт) |
| S2 | **Public register-ээр ADMIN болохыг хаах** | `RegisterDto.role` + `role ?? 'USER'` | `role`-ыг DTO-оос хасна (`forbidNonWhitelisted`); public register үргэлж `USER`; REFEREE/ADMIN-г зөвхөн **ADMIN** `POST /users` (эсвэл `PATCH /users/:id/role`)-оор; анхны ADMIN bootstrap (X6); audit log | `register.dto.ts`, `auth.service.ts`, `users` | e2e: `role:"ADMIN"` илгээвэл 400/үл тоомсорлон `USER`; ADMIN биш хэрэглэгч role өөрчилж чадахгүй |
| S3 | **JWT secret env-ээс** | `'SOFT_TENNIS_SUPER_SECRET_KEY'` кодонд (2 газар), 1 өдрийн token | `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` (`ConfigService`); эхлэхэд байхгүй/сул (<32 тэмдэгт) бол **апп эхлэхгүй**; `JwtModule.registerAsync`, `JwtStrategy` адил эх үүсвэр; access 15м; **кодонд байсан түлхүүр нийтэд ил болсон тул солих** (хуучин токенууд хүчингүй болно) | `auth.module.ts`, `jwt.strategy.ts`, `config/` | unit: env-гүй бол bootstrap унана; хуучин secret-ээр гарын үсэглэсэн token 401 |
| S4 | **Global ValidationPipe** | Идэвхгүй → DTO шалгалт ажилладаггүй; `@Body() body: {...}` төрлүүд (inline) DTO биш | `app.useGlobalPipes(new ValidationPipe({ whitelist:true, forbidNonWhitelisted:true, transform:true }))`; **бүх inline body төрлийг DTO class** болгох (`UpdateScoreDto`, `DrawGroupsDto`, `UpdateStatusDto`, `CreateMatchDto`, `UpdateScheduleDto`, `AddMemberDto`, `AssignGroupDto`); `RegisterDto.role` асуудал (B5); UUID param pipe (`ParseUUIDPipe`) | `main.ts`, бүх controller | e2e: буруу body → 400 + мессеж массив; Flutter-ийн `message` массив боловсруулалт |
| S5 | **RBAC зөв хэрэгжүүлэх** | `RolesGuard` (`user?.role`) — `@Roles` байхгүй handler-д нээлттэй (`if (!requiredRoles) return true`); JWT-д role-ыг токеноос шууд итгэнэ (role өөрчлөгдсөн ч 1 өдөр хүчинтэй); REFEREE нь **ямар ч** тоглолтын оноог өөрчилж чадна; ADMIN-ы өөр тэмцээнд хязгаарлалт байхгүй | (a) Глобал `JwtAuthGuard` + `@Public()` decorator (default-deny); (b) `RolesGuard` дараа нь `@Roles` байхгүй бол зөвхөн authenticated; (c) **resource-level эрх**: REFEREE зөвхөн өөрт **томилогдсон/claim хийсэн** тоглолтыг оноож чадна; ATHLETE зөвхөн өөрийн профайл/гомдол; (d) хэрэглэгчийн role/isActive-ийг **хүсэлт бүрд DB-ээс (эсвэл богино кэш)** шалгах — идэвхгүй болсон хэрэглэгч шууд хаагдана; (e) эрхийн матриц (§8) → тест | `jwt-auth.guard.ts`, `roles.guard.ts`, `match` service | e2e эрхийн матриц: endpoint × role (4 төрөл: anon/USER/REFEREE/ADMIN) → 401/403/200 |
| S6 | **Нууц мэдээлэл код/Git-д хадгалахгүй** | Хатуу кодлогдсон JWT secret; `@nestjs/observe` placeholder `'YOUR_APP_KEY'`; backend `.git` одоогоор **0 commit**, `.env` `.gitignore`-д орсон ✔; root болон Flutter app git-д **байхгүй** | `.env.example` зөвхөн **нэр + жишээ утгагүй** placeholder; `ConfigModule` validate; `gitleaks` pre-commit/CI; Flutter-ийн `.gitignore`-д `key.properties`, `*.jks`, `*.p12`, `GoogleService-Info.plist` (шийдвэрээс хамаарч), `config/*.secret.json`; signing/FCM түлхүүр CI secret; **version control-ыг root түвшинд эхлүүлэх шийдвэр (Q11)**; dart-define-д нууц оруулахгүй (бинарь задардаг) | `.gitignore`, `.env.example`, CI | CI: gitleaks; `git ls-files` дээр `.env`, keystore байхгүй |

**Нэмэлт хатууруулалт:** `helmet`, rate-limit (`/auth/login` 5/мин/IP+email), brute-force lockout, bcrypt cost ≥10 (одоо 10 ✔), password policy (≥8, одоо ≥6), login-ийн ерөнхий алдааны мессеж ✔ (хадгална), нууц үг сэргээх токен нэг удаагийнх (hash-тэй, 30 мин), имэйл enumeration-гүй хариу, audit log (role өөрчлөлт, оноо засвар, баталгаажуулалт), `PATCH :id/score` ялагчийг клиентээс хүлээн авахгүй — серверээр тооцно, CORS whitelist, request size limit, Prisma `select`-ээр нэвтрэх талбар хязгаарлах, `npm audit`, dependency шинэчлэл (`typescript ^6`, `@nestjs/* ^12` — хувилбар бодитоор ажиллаж буйг CI-д батлах).

---

## 7. Database өргөтгөлийн санал (зөвшөөрөл шаардлагатай)

> ⛔ **Энэ хэсэг нь санал. Schema/migration одоо ӨӨРЧЛӨГДӨӨГҮЙ.** Migration бүрийг **тусад нь, тайлбар + SQL урьдчилан харуулсны дараа** таны зөвшөөрлөөр ажиллуулна.

### 7.1 Migration-ийн дүрэм (Phase 1-ээс)
1. **Expand → Backfill → Contract**: эхлээд нэмэх (nullable/default-тэй), дараа нь өгөгдөл шилжүүлэх, хамгийн сүүлд хуучныг хасах. Хоёр migration-д хуваана.
2. Эхлээд **dev DB / түр (shadow) DB**; бодит өгөгдөлтэй DB-д ажиллуулахаас өмнө **бүрэн backup** (`pg_dump`) + сэргээх шалгалт.
3. `prisma migrate dev` (dev), `prisma migrate deploy` (prod). **`db push`, `migrate reset` хэзээ ч бодит DB-д хэрэглэхгүй.**
4. Migration SQL-г гараар хянаж (`--create-only`), өгөгдөл устгах/төрөл өөрчлөх мөр байвал тусад нь батлуулна.
5. Тест DB (`DATABASE_URL_TEST`) нь dev DB-ээс **тусдаа**.
6. Одоогийн migration `20261029090409_init`-ийг **өөрчлөхгүй** (зөвхөн шинээр нэмнэ).

### 7.2 Санал болгож буй өөрчлөлтүүд

| Migration | Агуулга | Яагаад | Эрсдэл / нийцэл | Phase |
|---|---|---|---|---|
| **M0 (жижиг)** | `TeamMember @@unique([teamId,userId])`; `Match` дээр индексүүд `(tournamentId,status)`, `(tournamentId,stage)`, `(startTime)`; `Match.winnerId` → FK `Team` (SET NULL) | Давхар гишүүн, гүйцэтгэл, бүрэн бүтэн байдал | Одоо байгаа давхардал/хүчингүй `winnerId` байвал амжилтгүй → урьдчилан шалгах SQL | 1 |
| **M1 Auth/Users** | `User`: `+username?` (unique), `+phone?` (unique), `+avatarUrl?`, `+isActive Boolean @default(true)`, `+updatedAt`, `+lastLoginAt?`. Шинэ: `RefreshToken(id,userId,tokenHash,expiresAt,revokedAt?,userAgent?,createdAt)`, `PasswordResetToken(id,userId,tokenHash,expiresAt,usedAt?)` | Нэвтрэх identifier (X2), refresh token (§3.3), нууц үг сэргээх, deactivate | Бүгд nullable/default → одоогийн өгөгдөлд аюулгүй | 1 |
| **M2 Athlete/Club/Ranking** | `Club(id,name unique,city?,logoUrl?)`; `AthleteProfile(userId unique,clubId?,birthDate?,dominantHand?,licenseNo? unique,bio?)`; `RankingEntry(id,userId,category TournamentType,season Int,points Int,rank Int?,updatedAt) @@unique([userId,category,season])` | Профайл, клуб, чансаа (M-4 томьёо баталгаажсаны дараа) | Нэмэлт хүснэгт, эрсдэл бага. Чансаа нь тооцоолсон (materialized) эсвэл view — M-4-өөс хамаарна | 1 (хүснэгт) / 5 (ашиглалт) |
| **M3 Tournament/Match өргөтгөл** | `Tournament`: `+location?`, `+description?`, `+registrationDeadline?`, `+bannerUrl?`, `+ruleConfig Json?` (дүрмийн параметр, §9), `+createdById?`. `TournamentRegistration(id,tournamentId,userId?,teamId?,status[PENDING/APPROVED/REJECTED/WITHDRAWN],createdAt) @@unique`. `Court(id,tournamentId,number,name?,isActive) @@unique([tournamentId,number])`. `Match`: `+round Int?`, `+matchNumber Int?`, `+groupName String?`, `+startedAt?`, `+endedAt?`, `+version Int @default(0)` (optimistic lock), `+liveState Json?`, `+verifiedAt?`, `+verifiedById?`. **`MatchStatus` enum** (expand/contract): шинэ `statusV2` → backfill (`PENDING→SCHEDULED`, `ONGOING→IN_PROGRESS`, `FINISHED/COMPLETED→COMPLETED`) → код солих → хуучныг хасах. `Tournament.status`, `Match.stage` мөн enum болгох (сонголт) | Статусын зөрүү (X8), удирдлага, оноо баталгаажуулах, bracket | 🟠 Хамгийн эрсдэлтэй: төрөл өөрчлөлт + backfill. Хоёр алхамт. Хуучин `scoreHistory` хэвээр | 1 |
| **M3b (M-3/M-12-оос хамаарна)** | **Багийн уулзалт:** `MatchRubber(id,matchId,order,type[SINGLES/DOUBLES],team1Players,team2Players,gamesWon…,status)` — талбарууд M-3-аас хамаарах тул **түр санал**. **Олон ангилал:** `TournamentCategory(id,tournamentId,type,…)` ба `Team/Match.categoryId` | Багийн төрлүүд ба олон ангилал | 🔴 Том өөрчлөлт: одоогийн `Tournament.type` нэг. **M-3, M-12 хариулагдсаны дараа л** санал болгоно | 1 (шийдвэрийн дараа) |
| **M4 Scoring** | `MatchEvent(id,matchId,seq Int,type[POINT/UNDO/GAME_START/GAME_END/SERVER_CHANGE/SIDE_CHANGE/TIMEOUT/WARNING/MATCH_START/MATCH_END/CORRECTION],payload Json,createdById,createdAt,clientEventId? unique) @@unique([matchId,seq])` | **Undo, түүх, аудит, статистик**-ийн үндэс. `scoreHistory` Json нь snapshot болон нийцлийн төлөө хэвээр | Нэмэлт хүснэгт; `clientEventId` нь сүлжээ тасарсан үеийн давхар илгээлтээс (idempotency) хамгаална | 1 / 6 |
| **M5 Referee** | `RefereeProfile(userId unique,licenseNo?,level?,region?,rating?)`; `RefereeAssignment(id,matchId,refereeId,role[MAIN/LINE/ASSISTANT],status[REQUESTED/ASSIGNED/DECLINED/COMPLETED],assignedById?,claimedAt?) @@unique([matchId,refereeId,role])` ; `Match.mainRefereeId?` (хурдан хандалт) | Томилгоо, **claim** (M-7), шүүгчийн нүүр | Нэмэлт | 1 / 4 |
| **M6 Protests/Protocol/Audit** | `Protest(id,matchId,filedById,type,description,status[OPEN/REVIEW/ACCEPTED/REJECTED],resolution?,resolvedById?,createdAt,resolvedAt?)`; `MatchProtocol(id,matchId unique,data Json,finalizedAt?,finalizedById?)`; `AuditLog(id,actorId?,action,entity,entityId,before Json?,after Json?,ip?,createdAt)` | Гомдол, протокол, аудит (M-6) | Нэмэлт; `AuditLog` өсөлт → индекс/хадгалах хугацаа | 1 / 7 |
| **M7 Notifications** | `Notification(id,userId,type,title,body,data Json?,readAt?,createdAt)`; `NotificationPreference(userId,…)`; `DeviceToken(id,userId,platform[ANDROID/IOS/WEB],token unique,createdAt)` (push сонгосон бол) | Мэдэгдэл (M-8) | Нэмэлт | 1 / 7 |
| **Seed (migration биш)** | Анхны ADMIN (env-ээс), dev-д жишээ өгөгдөл | X6 | DB-д бичнэ → тусад нь зөвшөөрөл; prod-д жишээ өгөгдөл ОРУУЛАХГҮЙ | 1 |

### 7.3 Хэзээ юуг баталгаажуулах
- **M0, M1, M4, M5, M6, M7** — аюулгүй (нэмэлт) → Phase 1-ийн эхэнд нэг багц болгон зөвшөөрөл.
- **M2** — M-4 мэдээлэл хэрэгтэй (хүснэгтийг эрт нэмж болно, томьёог дараа).
- **M3** — enum шилжилт: тусад нь батлуулж, backup-тай.
- **M3b** — M-3, M-12-ийн хариуг хүлээнэ. **Эдгээргүйгээр багийн төрөл/олон ангиллыг зөв хэрэгжүүлэх боломжгүй.**

---

## 8. API endpoint-ын төлөвлөгөө

Тэмдэглэгээ: **✔ одоо байгаа (хадгална)** · **⚠️ хариуны бүтэц өөрчлөгдөнө** · **🆕 шинэ** · Эрх: `A`=ADMIN, `R`=REFEREE, `U`=USER(тамирчин), `P`=нээлттэй (нэвтрээгүй).

### 8.1 Auth ба хэрэглэгч
| Endpoint | Эрх | Төлөв | Phase |
|---|---|---|---|
| `POST /auth/register` | P | ⚠️ `role` хасагдана (S2); хариу + `identifier` | 0/1 |
| `POST /auth/login` | P | ⚠️ `{accessToken, refreshToken|cookie, user:{id,name,email,role}}` (одоо `accessToken, role` — нэмэлт талбартай, нийцтэй) | 1 |
| `POST /auth/refresh`, `POST /auth/logout` | P / auth | 🆕 | 1 |
| `POST /auth/forgot-password`, `POST /auth/reset-password` | P | 🆕 | 1 |
| `POST /auth/change-password` | auth | 🆕 | 1 |
| `GET/PATCH /me`, `POST /me/avatar` | auth | 🆕 | 1/5 |
| `GET /users` (хайлт, шүүлт), `GET /users/:id`, `POST /users`, `PATCH /users/:id`, `PATCH /users/:id/role`, `PATCH /users/:id/active` | A | 🆕 | 1/3 |

### 8.2 Тэмцээн, баг, бүртгэл
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /tournaments` | A | ✔ (+ шинэ талбарууд) |
| `GET /tournaments` | P | ⚠️ `password` хасагдана; pagination/шүүлт; жагсаалтад бүх `matches` оруулахгүй (хэт том) |
| `GET /tournaments/:id` | P | ⚠️ ижил; олдохгүй бол 404 |
| `PATCH /tournaments/:id`, `DELETE /tournaments/:id` (soft) | A | 🆕 |
| `PATCH /tournaments/:id/status` | A | ✔ (400 алдаа зөв болно) |
| `POST /tournaments/:id/draw-groups` | A | ✔ (Fisher–Yates; `maxGroupSize`) |
| `POST /tournaments/:id/playoffs` | A | ✔ (хэсэг тус бүрээс дэвшүүлэх, bye) |
| `GET /tournaments/:id/standings` | P | ⚠️ **бодит standings** (X10) |
| `GET /tournaments/:id/bracket` | P | 🆕 |
| `POST /tournaments/:id/registrations`, `GET …`, `PATCH …/:rid` (батлах/татгалзах) | U / A | 🆕 |
| `POST /teams`, `GET /teams/tournament/:id`, `POST /teams/:id/members`, `GET /teams/:id/members`, `PATCH /teams/:id/group` | A / P | ✔ (⚠️ `password` хасагдана) |
| `DELETE /teams/:id/members/:userId`, `PATCH/DELETE /teams/:id` | A | 🆕 |
| `GET/POST/PATCH /tournaments/:id/courts` | P / A | 🆕 |

### 8.3 Тоглолт, хуваарь, шүүгч
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /matches` | A | ✔ |
| `POST /tournaments/:id/matches/generate` (группын round-robin) | A | 🆕 |
| `GET /matches/tournament/:id` | P | ✔ (pagination, шүүлт `status/stage/court/date`) |
| `GET /matches/:id` | P | 🆕 |
| `GET /matches?mine=true`, `GET /matches/available` | U,R | 🆕 |
| `PATCH /matches/:id/schedule` | A | ✔ (давхцал/талбарын зөрчил шалгалт) |
| `POST /matches/schedule/auto` (автомат хуваарь) | A | 🆕 (сонголт) |
| `PATCH /matches/:id/score` | A, R(томилогдсон) | ⚠️ хуучин бүтэц **deprecated**, зөвхөн **ADMIN-ий засвар**; ялагчийг сервер тооцно |
| `POST /matches/:id/claim`, `DELETE /matches/:id/claim` | R | 🆕 |
| `POST /matches/:id/referees`, `DELETE …/:refereeId` | A | 🆕 |
| `GET /referees`, `GET /referees/:id`, `PATCH /referees/:id` | A / R | 🆕 |

### 8.4 Live scoring, баталгаажуулалт
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /matches/:id/start` | R(томилогдсон), A | 🆕 (serve/side сонголт) |
| `POST /matches/:id/events` (`POINT`, `TIMEOUT`, `WARNING`…; `clientEventId`) | R(томилогдсон), A | 🆕 |
| `POST /matches/:id/undo` | R, A | 🆕 |
| `GET /matches/:id/live?sinceVersion=N` | P | 🆕 — polling: өөрчлөлтгүй бол `304`/`{changed:false}`; WebSocket-д шилжихэд **ижил payload** (D7) |
| `GET /matches/:id/events` | P/A | 🆕 (түүх, аудит) |
| `POST /matches/:id/finish` → `AWAITING_VERIFICATION` | R | 🆕 |
| `POST /matches/:id/verify`, `POST /matches/:id/reject` | A | 🆕 (баталгаажуулалт → ялагч дэвшүүлэх `advanceWinnerToNextStage`) |
| `PATCH /matches/:id/result` (албан засвар + шалтгаан, audit) | A | 🆕 |
| `GET /matches/history?userId=…` | auth | 🆕 |

### 8.5 Гомдол, протокол, тайлан, мэдэгдэл, статистик
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /matches/:id/protests`, `GET /protests`, `GET /protests/:id`, `PATCH /protests/:id` (шийдвэр) | U,R / A | 🆕 |
| `GET /matches/:id/protocol`, `POST …/finalize`, `GET …/pdf` | R,A / P | 🆕 |
| `GET /reports/tournament/:id/results|medals|schedule|referees` (JSON, `?format=pdf|xlsx`) | A | 🆕 |
| `GET /notifications`, `PATCH /notifications/:id/read`, `POST /notifications/read-all`, `GET/PATCH /notifications/preferences`, `POST /devices` | auth | 🆕 |
| `GET /stats/athletes/:id`, `GET /stats/tournaments/:id`, `GET /rankings?category=&season=` | P / auth | 🆕 |
| `GET /clubs`, `POST/PATCH /clubs` | P / A | 🆕 |
| `GET /athletes`, `GET /athletes/:id`, `PATCH /athletes/:id` | P(хязгаарлагдмал) / A / өөрөө | 🆕 |
| `GET /dashboard/admin`, `GET /dashboard/referee`, `GET /dashboard/athlete` | A / R / U | 🆕 (нэг хүсэлтээр нэгтгэсэн) |
| `GET /health` | P | 🆕 |

> **Нийцэл:** 18 одоогийн endpoint-ын **зам, method хэвээр**. Өөрчлөгдөх нь: хариунаас `password` хасагдах (S1), register-ийн `role` хаагдах (S2), `/standings` бодит болох (X10), `PATCH :id/score` ADMIN-д хязгаарлагдах/deprecated, алдааны код 500→4xx. Flutter-ийн одоогийн код эдгээр endpoint-ыг бодитоор (зөв token, зөв зам, зөв төрлөөр) дуудаж чаддаггүй тул (PROJECT_ANALYSIS.md §5) эдгээр өөрчлөлт одоо ажиллаж буй клиентийг эвдэхгүй.

---

## 9. Live scoring ба Soft Tennis дүрмийн хөдөлгүүр

### 9.1 Дүрмийн баталгаажуулалтын хаалга (D8)
**Хөдөлгүүр бичихээс өмнө** дараах эх сурвалжаас дүрмийг тулгана:
1. ISTF Official Rules of Soft Tennis (хамгийн сүүлийн хувилбар) — хувилбар/огноог тэмдэглэнэ.
2. Монголын Софт Теннисний Холбооны (хэрэв байвал) дотоодын тэмцээний журам — ISTF-ээс **ялгаатай** эсэх.
3. Тэмцээн бүрийн **зохион байгуулалтын журам** (`ruleConfig`-оор давхарлах).

> **Анхааруулга:** интернетээс олдсон хоёрдогч, албан бус эх сурвалжууд бие биедээ **зөрчилдөж байна** (нэг нь 4-оноотой гейм + 7/9-гейм match; нөгөө нь 7-оноотой сэт + best-of-3). Тиймээс доорх нь **баталгаажаагүй ноорог**, зөвхөн *ямар параметрүүдийг шалгах*-ыг жагсаасан. Эдгээрийг би үнэн гэж **хэрэгжүүлэхгүй**.

| Шалгах зүйл | Ноорог таамаг (ХАРИУЦЛАГАГҮЙ, баталгаажаагүй) | Эх сурвалж баталгаажуулах |
|---|---|---|
| Match формат | 3/5/7/9 гейм (`Tournament.maxGames` 3,5,7,9 гэж кодод бий); гейм хожсон тоо = `⌈maxGames/2⌉` | ☐ |
| Энгийн гейм | 4 оноо, 2 онооны зөрүүтэй; 3–3 (deuce) | ☐ |
| Оноо дуудах | 1-2-3-4 эсвэл 0/15/30/40 (UI-д аль нь) | ☐ |
| Deciding (final) гейм | Тоглолт (n−1)–(n−1) гейм болоход 7 оноотой; 6–6-д 2 онооны зөрүү | ☐ |
| Сервис солих | Гейм бүр шинэ серверт; нэг сервер дараалан N оноо (2?); хос тоглоход серверийн эргэлт | ☐ |
| Талбай солих | Сондгой гейм бүрийн дараа?; deciding гейм-д X оноо тутамд | ☐ |
| Хос тоглолтын серв/ресив дараалал | Тоглогчийн эргэлт | ☐ |
| Сервисийн алдаа | 1 эсвэл 2 оролдлого; `fault`, `let` бүртгэх эсэх | ☐ |
| Анхааруулга/шийтгэл | Warning → point penalty → default | ☐ |
| Timeout, гэмтэл | Хэдэн удаа, хугацаа | ☐ |
| Тэнцэхгүй, walkover, retirement, default | Оноо хэрхэн бүртгэх | ☐ |

### 9.2 Архитектур (дүрмээс хамааралгүй хэсэг — одоо батлагдах боломжтой)
- **Event sourcing**: оноо бүр `MatchEvent` (M4); `liveState` нь event-үүдийн *deterministic reduce* үр дүн (snapshot cache). **Undo = `UNDO` event** (түүхийг устгахгүй, аудитад үлдэнэ).
- **Дүрмийн хөдөлгүүр = цэвэр функц** `reduce(state, event, ruleConfig) → state'` (I/O-гүй). Хоёр талд (backend үнэн, Flutter нь UI-д *optimistic preview*) ижил хөдөлгүүр ашиглахгүй — **сервер л эцсийн үнэн**; Flutter нь сервер буцаасан `liveState`-ийг харуулна. (Хоёр хэлээр давхардуулахгүй.)
- **Параметржүүлэлт**: `ruleConfig` JSON (`gamesToWin, pointsPerGame, winBy, finalGamePoints, serveChangeEveryPoints, changeEndsRules, …`) → дүрмийн хувилбар солигдоход код биш тохиргоо өөрчлөгдөнө.
- **Concurrency**: `Match.version` optimistic lock; нэг тоглолтод нэг "оноо бүртгэгч" (томилогдсон шүүгч). Хоёр оноо бүртгэгч → 409.
- **Idempotency**: `clientEventId` (сүлжээний дахин оролдлого давхар оноо үүсгэхгүй).
- **Баталгаажуулалтын дараалал**: `SCHEDULED → IN_PROGRESS → AWAITING_VERIFICATION → COMPLETED` (+ `CANCELLED`, `WALKOVER`, `RETIRED`).
- **Polling → WebSocket**: үйлчлүүлэгчийн `LiveMatchRepository` интерфэйс (`watch(matchId) → Stream<LiveState>`); одоо `PollingLiveRepository` (2–5 сек, app lifecycle-д pause, backoff, `sinceVersion`), дараа `WebSocketLiveRepository` (NestJS Gateway, ижил `LiveState` payload). UI өөрчлөгдөхгүй.
- **Тестүүд**: дүрмийн хөдөлгүүр **table-driven unit тест** (албан ёсны жишээ/протоколоос), property тест (ямар ч event дарааллын дараа оноо сөрөг/давхар ялагчгүй), undo→redo тэгшитгэл.

---

## 10. Шаардлагын хамрах хүрээний матриц

> ⚠️ M-1: анхны шаардлагын бүрэн жагсаалт энэ сессэд байхгүй. Доорх нь **§5-ын жагсаалт + Stitch 26 дэлгэц + одоогийн backend**-ээс эргэн сэргээсэн ноорог. Таны анхны жагсаалттай тулгаж засна.

| Шаардлага | Admin | Referee | Athlete | Stitch дэлгэц | Backend одоо | Шинэ API/DB | Phase |
|---|:-:|:-:|:-:|---|---|---|---|
| Нэвтрэх | ✔ | ✔ | ✔ | `login` | ✔ (хэсэгчлэн) | refresh, identifier (M1) | 1,2 |
| Бүртгүүлэх | ✔(үүсгэх) | — | ✔ | `login` | ✔ (role нүх) | S2 | 0,2 |
| Нууц үг сэргээх | ✔ | ✔ | ✔ | `login` | ❌ | M1, mail | 1,2 |
| Тэмцээн үүсгэх/удирдах | ✔ | — | харах | `tournaments_1/2`, `admin_dashboard` | ✔ (CRUD дутуу) | M3 | 3 |
| Тэмцээнд бүртгүүлэх, баталгаажуулах | ✔ | — | ✔ | `tournaments_1` | ❌ | M3 `Registration` | 3,5 |
| Баг/хос бүрдүүлэх | ✔ | — | харах | `groups_draws` | ✔ | M0 | 3 |
| Сугалаа, хэсэг хуваарилалт | ✔ | — | харах | `groups_draws` | ✔ | — | 3,6 |
| Хэсгийн шатны оноолт, standings | харах | харах | харах | `group_standings` | ⚠️ буруу | X10, M-5 | 6 |
| Хасагдах шат / bracket | ✔ | — | харах | `knockout_bracket` | ✔ (хагас) | bye, M3 | 6 |
| Хуваарь, талбай хуваарилалт | ✔ | харах | харах | `match_schedule`, `schedule`, `match_setup` | ✔ (хагас) | `Court` | 3 |
| Шүүгчийн томилгоо | ✔ | харах | — | `referee_management`, `referee_dashboard` | ❌ | M5 | 3,4 |
| Тоглолт claim хийх | — | ✔ | — | `available_matches`, `claim_match` | ❌ | M5, M-7 | 4 |
| Live scoring | засах | ✔ | харах | `live_scoring`, `live_score`, `scoring_details_rules`, `live_monitor` | ⚠️ гараар | M4, §9 | 6 |
| Оноо баталгаажуулах | ✔ | илгээх | харах | `result_verification` | ❌ | M3, M4 | 6 |
| Undo | ✔ | ✔ | — | `live_scoring` | ❌ | M4 | 6 |
| Тоглолтын түүх | ✔ | ✔ | ✔ | `match_history` | ❌ | M4 | 6 |
| Тамирчны бүртгэл/профайл | ✔ | — | ✔ | `athletes`, `athlete_profile` | ❌ | M2 | 5 |
| Клуб | ✔ | — | ✔ | `athlete_profile`, `home` | ❌ | M2 | 5 |
| Чансаа | харах | — | ✔ | `home`, `athletes` | ❌ | M2, M-4 | 5 |
| Протокол | ✔ | ✔ | харах | `protests_protocols` | ❌ | M6, M-6 | 7 |
| Гомдол | ✔ | ✔ | ✔ | `protests_protocols` | ❌ | M6, M-6 | 7 |
| Тайлан, экспорт, медалийн хүснэгт | ✔ | — | харах | `reports_users`, `group_standings` | ❌ | `reports` | 7 |
| Хэрэглэгчийн удирдлага | ✔ | — | — | `reports_users` | ❌ | `users` | 3 |
| Мэдэгдэл | ✔ | ✔ | ✔ | `home` (шуурхай мэдэгдэл) | ❌ | M7, M-8 | 7 |
| Статистик | ✔ | ✔ | ✔ | `home` (хожлын хувь, сүүлийн 5), `athlete_profile` | ❌ | M4, M-14 | 5,7 |
| Өдөр тутмын самбар | ✔ | ✔ | ✔ | `admin_dashboard`, `referee_dashboard`, `home` | ❌ | `dashboard` | 3,4,5 |

---

## 11. Хөгжүүлэлтийн үе шатууд (Phase 0–8)

> Үе шат бүр **өмнөх үе шатын "Дууссан гэж үзэх шалгуур" хангагдаж, таны зөвшөөрөл авсны дараа** эхэлнэ. DB migration бүр тусдаа зөвшөөрөлтэй.

---

### Phase 0 — Архитектур, аюулгүй байдал, бэлтгэл

**Зорилго:** Аюулгүй, тохиргоотой, шалгагдсан суурь. Нууц/код ил байх эрсдэлийг арилгах. DB schema-д ХҮРЭХГҮЙ.

**Хийх ажлууд**
1. Шийдвэр баталгаажуулах: Q1–Q15 (§14); M-1, M-2 материал авах.
2. Version control: root/Flutter app-ыг git-д оруулах эсэх (Q11); backend `.git` (0 commit) — анхны commit-ийн өмнө `.gitignore` шалгах; gitleaks.
3. Backend config: `ConfigModule` + env validation; **S3** (JWT secret env), **S4** (ValidationPipe + бүх inline body → DTO), **S2** (register role хаах), **S1** (user select allowlist), **S5(a,b)** (глобал guard, `@Public`), `HttpExceptionFilter`, helmet, throttler, CORS whitelist (§3.4), `/health`.
4. Анхны ADMIN bootstrap **скрипт бичих** (ажиллуулахгүй — Phase 1 зөвшөөрөлтэй).
5. Flutter: `lib/core/` бүтэц, `ApiConfig` (`--dart-define`), `config/*.json`, Flutter version pin, `analysis_options.yaml` чангатгах.
6. Фонт: Space Grotesk/Plus Jakarta Sans + кирилл fallback — **монгол текстээр рендер туршилт** (X5), `tnum` шалгалт.
7. Платформын тохиргоо: Android main manifest `INTERNET`, debug network security config, iOS `Info.plist` (ATS dev), web `index.html` (title/description/manifest), апп нэр, id (M-10).
8. CI скелетон (analyze/test/build). iOS-ийн macOS runner (M-11).
9. `@prisma/client`-ийг `dependencies` руу, `prisma.config.ts` нийцэл (X14).
10. Дүрмийн баталгаажуулалтын процесс эхлүүлэх (§9.1).
11. Хоосон/алдаатай файлын жагсаалтыг эцэслэх (`PROJECT_ANALYSIS.md §6`).

**Өөрчлөгдөх файлууд** (нэгдсэн саналын жагсаалт)
- Backend: `src/main.ts`, `src/app.module.ts`, `src/auth/{auth.module,jwt.strategy,auth.service,jwt-auth.guard,roles.guard}.ts`, `src/auth/dto/register.dto.ts`, бүх `*.controller.ts` (DTO), `src/tournament|team|match/*.service.ts` (user select, алдааны төрөл), шинэ `src/config/*`, `src/common/{filters,decorators,dto}/*`, `.env.example` (**нэр л**), `package.json`, `.gitignore`.
- Flutter: `pubspec.yaml`, `lib/core/**`, `lib/main.dart`, `analysis_options.yaml`, `assets/fonts/**`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/debug/**` (network config), `ios/Runner/Info.plist`, `web/index.html`, `web/manifest.json`, `.gitignore`, `config/*.json`.
- Repo: `.github/workflows/*`, `.gitignore`, (шинэ) `docs/`.

**API endpoint:** `GET /health` (шинэ). Одоогийнх: `POST /auth/register` (role хаагдана), бүх GET-ийн хариунаас `password` хасагдана, алдаа 500→4xx. Бусад замууд хэвээр.

**Database өөрчлөлт:** **Байхгүй.** (Schema, migration, өгөгдөл өөрчлөгдөхгүй.) Зөвхөн Prisma query-ийн `select/include` өөрчлөлт (код).

**UI дэлгэцүүд:** Байхгүй (theme-ийн фонт/token үндэс; хоосон "Hello" shell-ээр рендер туршина).

**Тестлэх арга**
- Backend unit/e2e: `password` түлхүүр response-д байхгүй (рекурсив); `role:"ADMIN"` register; env-гүй эхлэхгүй; буруу body → 400; эрхийн матриц (anon/USER/REFEREE/ADMIN × endpoint); CORS preflight whitelist.
- Flutter: `flutter analyze` (error=0), фонт golden (латин+кирилл+Ү/Ө), Android release APK-д `INTERNET` шалгалт (`aapt dump permissions`).
- gitleaks CI.

**Болзошгүй эрсдэл**
- `ValidationPipe` (`forbidNonWhitelisted`) нь одоогийн (нэг ч клиент бодитоор дуудаагүй) request-үүдийг эвдэнэ → Flutter-ийг нэгэн зэрэг шинэчилнэ. Эрсдэл бага.
- JWT secret солигдох → одоогийн бүх token хүчингүй (зорилготой).
- Кирилл фонтын харагдац Stitch-ээс ялгаатай (X5).
- iOS CI-гүй бол iOS баталгаажуулалт хоцрох (M-11).
- Backend `typescript ^6`, `@nestjs/* ^12` — `npm run build` ажиллахыг шалгана (одоо шалгаагүй).

**Дууссан гэж үзэх шалгуур**
- [ ] Q1–Q15-д (наад зах нь Q1, Q2, Q8, Q11) хариу, M-1/M-2 материал ирсэн.
- [ ] S1–S6 тест ногоон; кодонд нууц үг/секрет **байхгүй** (gitleaks).
- [ ] `npm run build`, `npm test`, `npm run test:e2e` ногоон.
- [ ] `flutter analyze` 0 error; 3 платформд (web, android, iOS-CI) "hello" build амжилттай.
- [ ] CI ажиллаж байна; DB өөрчлөгдөөгүй (migration хүснэгт хэвээр).

---

### Phase 1 — Backend болон Database

**Зорилго:** §7-ийн schema өргөтгөл, §8-ын суурь API (auth, users, clubs, courts, registrations, referees), RBAC resource-level, audit.

**Хийх ажлууд**
1. **Migration зөвшөөрөл** (§7.1): backup → `--create-only` → SQL хянах → dev-д → тест → зөвшөөрөлтэй бусад орчинд. Дараалал: M0 → M1 → M4 → M5 → M6 → M7 → M2 (хүснэгт) → M3 (expand) → backfill → M3 (contract) → M3b (M-3/M-12 хариултын дараа).
2. Auth: refresh token (эргэлттэй), logout, forgot/reset (MailService интерфэйс), change-password, lockout, `/me`.
3. `users`, `athletes`, `clubs`, `courts`, `registrations`, `referees` модулиуд (CRUD + эрх).
4. `AuditLog` interceptor/service.
5. Бизнес алдаа 4xx, `MatchStatus` enum шилжилт + код.
6. Seed: анхны ADMIN (env), dev жишээ өгөгдөл (**тусад нь зөвшөөрөл**).
7. Swagger (dev), DTO-ууд, pagination стандарт.
8. `advanceWinnerToNextStage`-ийг controller-д холбохоор бэлтгэх (Phase 6-д идэвхжүүлнэ), `updateMatchResult`.

**Өөрчлөгдөх файлууд:** `prisma/schema.prisma`, `prisma/migrations/*` (**шинээр нэмэгдэнэ, init-г хөндөхгүй**), `prisma/seed.ts`, `src/auth/**`, шинэ `src/{users,athletes,clubs,courts,registrations,referees,audit,mail}/**`, `src/match/**`, `src/tournament/**`, `src/team/**`, `package.json`, `test/**`.

**API endpoint:** §8.1, §8.2 (registrations, courts, PATCH/DELETE), §8.3 (referees, claim суурь), `GET /clubs`, `GET /athletes`.

**Database өөрчлөлт:** M0, M1, M2(хүснэгт), M3, M4, M5, M6, M7 (§7.2). M3b хариултаас хамаарна. **Хэрэгжүүлэхээс өмнө тусад нь зөвшөөрөл.**

**UI дэлгэцүүд:** Байхгүй (Swagger/Postman collection-оор шалгана).

**Тестлэх арга:** Jest unit (service), e2e (тусдаа тест DB, migration-г шинэ DB дээр эхнээс нь ажиллуулах), эрхийн матриц, refresh token эргэлт/хулгайлагдсан token илрүүлэлт, rate-limit, migration-ийн **upgrade тест** (init-ийн өгөгдөлтэй DB → шинэ schema → өгөгдөл хадгалагдсан), backfill-ийн зөв байдал (статус зураглал).

**Болзошгүй эрсдэл:** enum backfill өгөгдөл алдах (backup + dry-run); M-3/M-12 хоцрох → багийн төрөл блоклогдох; Prisma 5.22 + `prisma.config.ts`; `statusV2` хоёр хувилбар зэрэгцэх үед код буруу талбар уншина; `AuditLog` өсөлт; mail provider-гүйгээр сэргээх тест.

**Дууссан гэж үзэх шалгуур:** [ ] Бүх зөвшөөрөгдсөн migration шинэ DB-д эхнээс + одоогийн DB-д upgrade-ээр амжилттай; [ ] `prisma migrate status` цэвэр; [ ] §8.1/8.2/8.3 (суурь) endpoint e2e ногоон; [ ] Эрхийн матриц 100%; [ ] Backup-аас сэргээх шалгасан; [ ] `password` хэзээ ч гараагүй (e2e).

---

### Phase 2 — Flutter theme, navigation, authentication

**Зорилго:** Stitch light theme, адаптив shell, role-д суурилсан навигаци, бодит нэвтрэлт (3 платформ).

**Хийх ажлууд**
1. `AppTheme` (§4 token), `TextTheme`, компонентийн сан (`AppCard`, `PrimaryButton`, `StatusChip`, `EmptyState`…).
2. `ApiClient` (dio): base URL (§3.2), interceptor (Bearer, 401→refresh→retry нэг удаа), алдааны мапинг (message массив/String), timeout, retry (idempotent GET).
3. `TokenStore` (mobile secure / web session+cookie), `AuthRepository`, `AuthProvider` (`unknown/authenticated/unauthenticated`), анхны ачаалалд session сэргээх.
4. `go_router` + role redirect + `AdaptiveScaffold` (bottom nav / rail / sidebar); 404/forbidden дэлгэц.
5. Дэлгэцүүд: Login (Stitch `login`), Register, Forgot/Reset password, Splash.
6. `main.dart`-ыг дахин зохион байгуулах; хуучин mock-уудыг **дараагийн phase-д шинэчлэх хүртэл** route-оос салгах (файлыг устгахгүй).
7. Платформын тохиргоо (§3.5), build скриптүүд.

**Өөрчлөгдөх файлууд:** `pubspec.yaml` (`go_router`, `json_serializable`/`freezed` сонголт, `flutter_localizations`), `lib/main.dart`, `lib/app.dart`, `lib/core/**`, `lib/features/auth/**`, `lib/features/profile/**` (суурь), `lib/screens/auth/login_screen.dart` (дахин бичих), `lib/services/api_service.dart` (→ `core/network`; хуучныг шилжүүлнэ), `lib/providers/auth_provider.dart`, `web/index.html`, `test/**`.

**API endpoint:** `POST /auth/login|register|refresh|logout|forgot-password|reset-password`, `GET /me`.

**Database өөрчлөлт:** Байхгүй (Phase 1-ийн үр дүнг ашиглана).

**UI дэлгэцүүд:** `login`, register, forgot/reset password, splash/role-shell (Stitch `login` + `home`-ийн shell: header, bottom nav).

**Тестлэх арга:** Unit (ApiClient interceptor, refresh race — олон зэрэг 401), widget тест (login validation, алдааны мессеж), golden (mobile 390 / tablet 768 / desktop 1280), `integration_test`: Chrome + Android emulator login→logout; нэвтэрсэн role бүрээр redirect; token хадгалалт (restart-ийн дараа session сэргээх); iOS simulator CI.

**Болзошгүй эрсдэл:** Web-ийн cookie/CORS (M-9, Q8); `flutter_secure_storage` web-ийн хязгаар; refresh-ийн race; кирилл фонт; `go_router` + web URL strategy сервер rewrite; iOS Keychain-ийн үлдэгдэл.

**Дууссан гэж үзэх шалгуур:** [ ] 3 платформд (Android emulator, iOS simulator/CI, Chrome) бодит backend-ээр нэвтрэх/гарах/сэргээх; [ ] 3 role зөв shell руу; [ ] Light theme token-ууд Stitch `login`-той харьцуулахад (3 breakpoint) батлагдсан; [ ] 401/refresh/offline төлөв тест ногоон; [ ] `flutter analyze` цэвэр.

---

### Phase 3 — Admin

**Зорилго:** Админ бүх удирдлагын функц: тэмцээн, бүртгэл, баг, сугалаа, хуваарь, талбай, шүүгч томилгоо, хэрэглэгч, самбар.

**Хийх ажлууд**
1. Admin shell (sidebar), `admin_dashboard` (агрегат `GET /dashboard/admin`: тамирчин, тэмцээн, өнөөдрийн тоглолт, талбайн ачаалал, live).
2. Тэмцээний CRUD + төлөв удирдлага (`tournaments_1/2`), ангилал/төрөл (M-12 шийдвэрээс).
3. Бүртгэл батлах/татгалзах; баг/хос бүрдүүлэх (дүрмийн шалгалт серверээс); хэсгийн сугалаа (`groups_draws`).
4. Хуваарь: талбай, цаг, давхцлын шалгалт (`match_schedule`, `match_setup`).
5. Шүүгчийн удирдлага, томилгоо (`referee_management`).
6. Хэрэглэгчийн удирдлага (role өөрчлөх, идэвхгүй болгох) (`reports_users` хэрэглэгч хэсэг).
7. Mobile/desktop adaptive хүснэгт, форм валидаци, optimistic UI-гүй (аюулгүй) шинэчлэлт.

**Өөрчлөгдөх файлууд:** `lib/features/{admin,tournaments,schedule,referees,users}/**`, `lib/screens/admin/admin_dashboard_screen.dart` (дахин бичих), `lib/screens/match/{match_schedule,match_setup}_screen.dart`, `lib/screens/tournaments/*`, `lib/screens/referee_management_screen.dart`; backend `src/{tournament,team,match,courts,registrations,referees,users,dashboard}/**`.

**API endpoint:** §8.2 (бүгд), §8.3 (`POST /matches`, `PATCH schedule`, referees assign), `GET /users`, `PATCH /users/:id/role|active`, `GET /dashboard/admin`, `POST /tournaments/:id/matches/generate`.

**Database өөрчлөлт:** Шинэ migration **байхгүй** (Phase 1-ийн M3/M5-ыг ашиглана); M3b батлагдсан бол түүний хэрэгжүүлэлт энд.

**UI дэлгэцүүд:** `admin_dashboard`, `tournaments_1/2`, `groups_draws`, `match_schedule`, `match_setup`, `referee_management`, хэрэглэгчийн жагсаалт/дэлгэрэнгүй.

**Тестлэх арга:** Widget/golden (3 breakpoint); e2e: ADMIN-ын бүрэн урсгал (тэмцээн үүсгэх → бүртгэл батлах → баг → сугалаа → хуваарь → шүүгч томилох); эрхийн сөрөг тест (USER/REFEREE-д admin дэлгэц/endpoint хаалттай); талбарын давхцал; олон ангиллын дүрмийн шалгалт.

**Болзошгүй эрсдэл:** M-3/M-12 хоцрох; хуваарийн алгоритм (давхцал, амралтын хугацаа); том хүснэгтийн гүйцэтгэл (pagination); ADMIN-ийн буруу үйлдэл (устгах) → soft delete + audit; desktop layout-ын ажлын хэмжээ.

**Дууссан гэж үзэх шалгуур:** [ ] Админ бүх урсгалыг UI-аас mock-гүй гүйцэтгэнэ; [ ] Stitch admin дэлгэцтэй 3 breakpoint-д нийцнэ (хяналтын жагсаалт); [ ] Эрхийн сөрөг тест ногоон; [ ] Audit log-д админ үйлдэл бүртгэгдсэн.

---

### Phase 4 — Referee

**Зорилго:** Шүүгч өөрийн томилгоо харах, боломжит тоглолтыг claim хийх, шүүгчийн нүүр.

**Хийх ажлууд**
1. `referee_dashboard` (`GET /dashboard/referee`): дараагийн томилгоо, өнөөдрийн хуваарь, статистик.
2. `available_matches` + `claim_match`: claim / claim цуцлах; M-7-ын дүрмээр (шууд эсвэл админ батлах); concurrency (нэг тоглолтод 2 шүүгч).
3. Шүүгчийн профайл (лиценз, түвшин).
4. Томилгооны мэдэгдэл (Phase 7-тэй холбоно — энд in-app badge).
5. Өөрийн хуваарь, тоглолтын түүх (суурь).

**Өөрчлөгдөх файлууд:** `lib/features/referees/**`, `lib/screens/referee_dashboard_screen.dart`, `lib/screens/claim_match_screen.dart`; backend `src/{referees,match}/**` (claim logic, guard).

**API endpoint:** `GET /dashboard/referee`, `GET /matches/available`, `POST|DELETE /matches/:id/claim`, `GET /matches?mine=true`, `GET/PATCH /referees/:id`.

**Database өөрчлөлт:** Шинэ migration байхгүй (M5 Phase 1-д). M-7 дүрмээс хамаарч `RefereeAssignment.status`-ийн утга нэмэгдэж болзошгүй — тэгвэл тусад нь зөвшөөрөл.

**UI дэлгэцүүд:** `referee_dashboard`, `available_matches`, `claim_match`, шүүгчийн профайл.

**Тестлэх арга:** e2e: 2 шүүгч нэгэн зэрэг claim → нэг нь 409; томилогдоогүй шүүгч оноо оруулж чадахгүй (403); widget тест; mobile golden.

**Болзошгүй эрсдэл:** M-7 тодорхойгүй; цагийн давхцал (шүүгч нэг цагт 2 тоглолт); цагийн бүс; claim-ийн "race".

**Дууссан гэж үзэх шалгуур:** [ ] Шүүгч claim → томилогдсон → нүүрэнд харагдана; [ ] Concurrency тест ногоон; [ ] Stitch `referee_dashboard`/`claim_match`-тай нийцсэн.

---

### Phase 5 — Athlete

**Зорилго:** Тамирчны нүүр, профайл, клуб, чансаа, бүртгэл, хуваарь, түүх, статистик.

**Хийх ажлууд**
1. `home` (`GET /dashboard/athlete`): ирэх тоглолт + countdown, шууд оноо, хувийн статистик, онцлох тэмцээн, шуурхай мэдэгдэл.
2. `athletes` жагсаалт, `athlete_profile` (клуб, чансаа, түүх, статистик), өөрийн профайл засах (avatar).
3. Тэмцээнд бүртгүүлэх урсгал (`tournaments_1`: ангилал, хос санал болгох).
4. `schedule` (Миний тоглолт / Бүгд / Шууд), `match_history`.
5. Чансаа: тооцоолол (M-4 томьёо), `GET /rankings`.
6. Статистик: хожлын хувь, сүүлийн 5, нийт тоглолт (event-ээс).

**Өөрчлөгдөх файлууд:** `lib/features/{athletes,profile,schedule,stats}/**`; backend `src/{athletes,rankings,stats,dashboard}/**`.

**API endpoint:** `GET /dashboard/athlete`, `GET/PATCH /me`, `POST /me/avatar`, `GET /athletes`, `GET /athletes/:id`, `GET /rankings`, `GET /stats/athletes/:id`, `POST /tournaments/:id/registrations`, `GET /matches?mine=true`, `GET /matches/history`.

**Database өөрчлөлт:** Шинэ migration байхгүй (M2 Phase 1). **Чансааны тооцооллын томьёо (M-4)** материализаци хэрэгтэй бол (`RankingEntry` дахин тооцоолох job) — тусад нь зөвшөөрөл. Avatar хадгалалт (файл сервер/S3) — M-9 шийдвэр.

**UI дэлгэцүүд:** `home`, `athletes`, `athlete_profile`, `schedule`, `match_history`, `tournaments_1` (бүртгэл).

**Тестлэх арга:** e2e: бүртгүүлэх→батлагдах→хуваарьт гарах; профайл зөвхөн өөрөө засна (403); нууцлал (бусдын имэйл/утас харагдахгүй — `AthletePublicDto`); чансааны тооцооллын unit тест (албан ёсны жишээгээр); golden mobile/tablet.

**Болзошгүй эрсдэл:** Хувийн мэдээлэл (утас/төрсөн огноо) задрах — public DTO; чансааны томьёо (M-4); зургийн хадгалалт/хэмжээ; статистик event-ээс тооцоход гүйцэтгэл.

**Дууссан гэж үзэх шалгуур:** [ ] Тамирчин бүртгүүлэх→хуваарь→профайл урсгал mock-гүй; [ ] Бусдын хувийн мэдээлэл задрахгүй (тест); [ ] Stitch `home`/`athlete_profile`-той нийцсэн.

---

### Phase 6 — Тэмцээн, оноолт, live scoring

**Зорилго:** Хэсгийн ба хасагдах шатны бүрэн оноолт, дүрмийн хөдөлгүүр, live scoring, баталгаажуулалт, undo, түүх.

> 🚧 **Хаалга:** §9.1 (M-2) дүрмийн баталгаажуулалт **дууссаны дараа** л эхлэнэ. Дүрэм баталгаажихыг хүлээх хооронд event-sourcing, polling, UI суурийг (дүрмийн логикгүй) бэлтгэж болно.

**Хийх ажлууд**
1. Дүрмийн хөдөлгүүр (`ScoringEngine` цэвэр функц) + `ruleConfig` + table-driven тест.
2. `MatchEvent` үүсгэх/undo/idempotency/optimistic lock; `liveState`.
3. `POST start/events/undo/finish`, `GET live` (polling payload, `sinceVersion`), `verify/reject`, `PATCH result` (audit).
4. Standings (зөв тооцоо, tie-break M-5), bracket үүсгэх (bye), `advanceWinnerToNextStage` холбох (verify-аар).
5. Flutter: `live_scoring` (шүүгчийн оноо бүртгэх: том товчнууд, сервис/талбай солих сануулга, undo, timeout/warning), `scoring_details_rules`, `live_score` (үзэгч), `live_monitor` (админ), `result_verification`, `knockout_bracket`, `group_standings`, `match_history`.
6. `LiveMatchRepository` (polling: 2–5с, lifecycle pause/resume, backoff); WebSocket-д шилжих интерфэйс (D7).
7. Офлайн/сүлжээ тасрах: клиентийн дараалал + `clientEventId` дахин илгээлт (давхар оноо үүсэхгүй).
8. Wake lock, landscape scoreboard.

**Өөрчлөгдөх файлууд:** backend `src/scoring/**` (шинэ), `src/match/**`, `src/tournament/**`, `src/results/**`; Flutter `lib/features/{scoring,standings,bracket,results,live}/**`, `lib/screens/match/match_score_screen.dart`, `scoring_details_rules_screen.dart`, `lib/screens/standings/standings_screen.dart`.

**API endpoint:** §8.4 бүгд + `GET /tournaments/:id/standings` (⚠️ бодит), `GET /tournaments/:id/bracket`, `POST /tournaments/:id/playoffs`.

**Database өөрчлөлт:** Шинэ migration байхгүй (M3, M4 Phase 1-д). Дүрмийн баталгаажилтаас `ruleConfig` талбар/индексийг нэмэх шаардлага гарвал тусад нь зөвшөөрөл. `Match.stage` enum болгох (сонголт).

**UI дэлгэцүүд:** `live_scoring`, `scoring_details_rules`, `live_score`, `live_monitor`, `result_verification`, `knockout_bracket`, `group_standings`, `match_history`.

**Тестлэх арга:** Дүрмийн table-driven + property тест (§9.2); e2e бүтэн тоглолт (старт→оноо→undo→finish→verify→дараагийн шат); concurrency (2 бүртгэгч → 409); idempotent дахин илгээлт; polling `sinceVersion`; сүлжээ тасарсан симуляци; өгөгдөл: албан ёсны протоколын жишээ тоглолтыг дахин тоглуулж үр дүн тохирох; Flutter integration (Android/Chrome); хурд: polling-ийн ачаалал (N үзэгч).

**Болзошгүй эрсдэл:** 🔴 Дүрмийн буруу хэрэгжилт (хамгийн том); M-3 багийн формат; polling ачаалал/батарей; сүлжээ тасрах; үзэгчид хуучин оноо харах (latency); хос тоглолтын серв эргэлт; `undo` нь баталгаажсан тоглолтыг эвдэхгүй байх; bracket bye; цагийн бүс.

**Дууссан гэж үзэх шалгуур:** [ ] Дүрэм албан ёсны эх сурвалжтай ☑ тулгагдсан + гарын үсэгтэй баталгаа (та); [ ] Албан ёсны жишээ тоглолтууд хөдөлгүүрээр зөв; [ ] Шүүгч→баталгаажуулалт→дэвшилт бүтэн урсгал; [ ] Undo/түүх/аудит ажиллана; [ ] Үзэгчийн live ≤5 сек саатал; [ ] Concurrency/idempotency тест ногоон.

---

### Phase 7 — Тайлан, протокол, мэдэгдэл

**Зорилго:** Гомдол, протокол, тайлан/экспорт, мэдэгдэл, статистикийн нэгтгэл.

**Хийх ажлууд**
1. Гомдол: илгээх (U,R) → шалгах/шийдвэрлэх (A) → тоглолтын үр дүнд нөлөөлөх (M-6).
2. Протокол: тоглолтын албан ёсны цахим протокол (JSON → PDF), гарын үсэг/баталгаа, түгжих (finalize).
3. Тайлан: үр дүн, медалийн хүснэгт, хуваарь, шүүгчийн ажил (`reports_users`); PDF/XLSX экспорт; web-д download, mobile-д share.
4. Мэдэгдэл: in-app (polling `GET /notifications` + unread badge); (M-8) push сонгосон бол FCM/APNs/Web Push; тохиргоо.
5. Статистик нэгтгэл (тэмцээн/тамирчин).
6. Audit харах дэлгэц (ADMIN).

**Өөрчлөгдөх файлууд:** backend `src/{protests,protocols,reports,notifications,stats,audit}/**`; Flutter `lib/features/{protests,protocols,reports,notifications,stats}/**`, `lib/core/platform/file_saver*.dart`.

**API endpoint:** §8.5 бүгд.

**Database өөрчлөлт:** Шинэ migration байхгүй (M6, M7 Phase 1-д). Протоколын загвар (M-6) өөрчлөгдвөл `MatchProtocol.data` JSON бүтцийн хувилбарлалт; `Notification` индекс/хадгалах хугацаа — тусад нь зөвшөөрөл.

**UI дэлгэцүүд:** `protests_protocols`, `reports_users`, мэдэгдлийн төв/тохиргоо, протоколын харагдац, audit.

**Тестлэх арга:** e2e гомдол урсгал; PDF/XLSX агуулгын шалгалт (snapshot); эрх (USER зөвхөн өөрийн гомдол); мэдэгдэл хүргэлт/уншсан тэмдэг; Android 13 notification permission, iOS permission prompt (push сонгосон бол); web download; Cyrillic PDF фонт (PDF-д кирилл!).

**Болзошгүй эрсдэл:** PDF-д кирилл фонт; push-ийн нууц түлхүүр/APNs; протокол хуулийн утгатай → өөрчилшгүй байх (finalize хойш); гомдлын журам (M-6); экспортын том өгөгдөл; хувийн мэдээлэл тайланд.

**Дууссан гэж үзэх шалгуур:** [ ] Гомдол→шийдвэр→үр дүнд нөлөө бүтэн; [ ] Протокол finalize хойш өөрчлөгдөхгүй; [ ] PDF/XLSX кирилл зөв; [ ] Мэдэгдэл 3 платформд (сонгосон сувгаар); [ ] Stitch `protests_protocols`/`reports_users`-тай нийцсэн.

---

### Phase 8 — Тест, алдаа засвар, deployment

**Зорилго:** Чанар, аюулгүй байдлын эцсийн шалгалт, release.

**Хийх ажлууд**
1. Тестийн бүрэн багц (§13), E2E бүх role, хүртээмж, гүйцэтгэл, ачааллын тест (live polling).
2. Аюулгүй байдлын аудит (S1–S6 дахин, `npm audit`, dependency, OWASP ASVS шалгалт, pen-test checklist); нууц мэдээллийн эцсийн шалгалт.
3. Алдаа засвар, `flutter analyze`/lint цэвэр, deprecated (`withOpacity`) арилгах.
4. Deployment: backend (Docker/hosting M-9), PostgreSQL (backup, `prisma migrate deploy`), HTTPS, CORS prod whitelist, орчны хувьсагч/secret manager, лог/мониторинг (`@nestjs/observe` placeholder-г бодит эсвэл хасах), `/health`.
5. Release: Web (static hosting + SPA rewrite), Android (appbundle, signing, Play), iOS (ipa, TestFlight; Apple Developer), апп id/нэр/дүрс (M-10), privacy policy, store мэдээлэл.
6. Баримт: README (backend/app), API (Swagger), ажиллуулах заавар, runbook, rollback, backup/restore.
7. Өгөгдөл: prod seed (ADMIN), dev өгөгдлийг prod-д оруулахгүй.

**Өөрчлөгдөх файлууд:** `.github/workflows/**`, `Dockerfile`, `docker-compose*.yml`, `README.md` ×2, `android/app/build.gradle.kts` (signing config; keystore git-д БАЙХГҮЙ), `ios/Runner.xcodeproj` (bundle id), `web/**`, `test/**`, `integration_test/**`, `soft-tennis-backend/test/**`.

**API endpoint:** Шинэ endpoint байхгүй (`/health` бэлэн).

**Database өөрчлөлт:** Шинэ schema өөрчлөлт байхгүй. Prod-д `migrate deploy`, backup/restore, индексийн гүйцэтгэлийн засвар (шаардлагатай бол — тусад нь зөвшөөрөл).

**UI дэлгэцүүд:** Шинэ дэлгэц байхгүй; бүх дэлгэцийн polish, хүртээмж, хоосон/алдааны төлөв.

**Тестлэх арга:** Бүрэн regression; 3 платформын smoke (бодит төхөөрөмж: Android, iPhone, Chrome/Safari/Firefox); ачаалал (жишээ нь 500 үзэгч × polling); security тест; backup→restore дадлага; release candidate-ийг staging-д.

**Болзошгүй эрсдэл:** iOS review/signing; Apple/Google акаунт хоцрох; prod CORS/cookie домэйн; DB migration prod-д; нууц түлхүүр алдагдал; polling-ийн ачаалал → WebSocket эрт шаардлагатай болох; браузерийн CanvasKit ачаалал.

**Дууссан гэж үзэх шалгуур:** [ ] Бүх тест ногоон, `analyze` цэвэр; [ ] Аюулгүй байдлын шалгалтад Critical/High 0; [ ] 3 платформд staging→prod амжилттай; [ ] Backup/restore, rollback батлагдсан; [ ] Баримт бүрэн; [ ] Таны эцсийн хүлээн авалт.

---

## 12. Хамаарал, дараалал, эрсдэлийн нэгтгэл

### 12.1 Хамаарлын граф
```
Phase 0 ──► Phase 1 ──► Phase 2 ──┬──► Phase 3 (Admin) ──┬──► Phase 6 (Scoring/Live) ──► Phase 7 ──► Phase 8
 (суурь,     (DB+API)    (Flutter   ├──► Phase 4 (Referee) ─┤        ▲
  аюулгүй)               shell+auth)└──► Phase 5 (Athlete) ─┘        │
                                                                     └── ХААЛГА: §9.1 дүрэм (M-2) баталгаажсан
```
- Phase 3, 4, 5 нь Phase 1 (API) + Phase 2 (shell) -ээс хамаарна; **хоорондоо бага хамаарна** (зэрэг явж болно): Referee-ийн claim → Admin-ы томилгоотой, Athlete-ийн бүртгэл → Admin-ы батлалттай.
- Phase 6 нь Phase 3 (хуваарь/баг), Phase 4 (томилогдсон шүүгч) шаардана.
- Phase 7 нь Phase 6 (протокол/тайлан үр дүнгээс), Phase 1 (M6/M7) шаардана.

### 12.2 Хаалтууд (blockers)
| Хаалт | Блоклох зүйл | Хэзээ шаардагдах |
|---|---|---|
| M-2 албан ёсны дүрэм | Phase 6 хөдөлгүүр | Phase 5 дуустал |
| M-3 багийн формат, M-12 олон ангилал | M3b, Phase 3 | Phase 1 эхлэхээс өмнө |
| M-1 анхны шаардлага | §10 баталгаа | Phase 0 |
| M-9 deploy/домэйн, Q8 cookie | Phase 2 web auth, Phase 8 | Phase 2 эхлэхээс өмнө |
| M-8 push шийдвэр | Phase 7 | Phase 6 дуустал |
| M-11 macOS CI | iOS build | Phase 2 |
| Migration зөвшөөрөл | Phase 1 | Phase 1 бүрт |

### 12.3 Эрсдэлийн бүртгэл (дээд)
| # | Эрсдэл | Магадлал | Нөлөө | Бууруулах арга |
|---|---|---|---|---|
| R1 | Soft Tennis дүрмийг буруу хэрэгжүүлэх | Дунд | 🔴 Маш өндөр | §9.1 хаалга, параметржүүлсэн `ruleConfig`, албан ёсны жишээгээр тест |
| R2 | Багийн тэмцээний (M-3) загвар хоцрох/буруу | Өндөр | Өндөр | Асуулт эрт; M3b-г сүүлд; багийн төрлийг Phase 6-ийн төгсгөлд |
| R3 | Migration өгөгдөл алдах (enum шилжилт) | Бага | 🔴 Өндөр | Expand/contract, backup, dry-run, upgrade тест |
| R4 | Ажлын хэмжээ (26 дэлгэц × 3 платформ × responsive + бүх backend) | Өндөр | Өндөр | Phase-ээр хувааж, дэлгэцийг дахин ашиглах компонент, MVP эрэмбэ (§12.4) |
| R5 | Кирилл фонт (X5) Stitch-ээс ялгаатай | Өндөр | Бага | Phase 0 туршилт, таны сонголт |
| R6 | Web auth (cookie/CORS) домэйн тодорхойгүй | Дунд | Дунд | M-9/Q8 эрт; fallback |
| R7 | iOS build Windows-гүй | Өндөр | Дунд | macOS CI |
| R8 | Токен/нууц алдагдал (хуучин secret ил байсан) | Дунд | Өндөр | S3, secret solih, gitleaks |
| R9 | Polling ачаалал/батарей | Дунд | Дунд | `sinceVersion`/304, interval, lifecycle; WebSocket-д бэлэн интерфэйс |
| R10 | `ValidationPipe`-аас болж клиент эвдрэх | Бага | Бага | Flutter-тэй зэрэг; e2e |
| R11 | Хувийн мэдээлэл (утас, төрсөн он) задрах | Дунд | Өндөр | Public/Private DTO, e2e |
| R12 | Эх шаардлага (M-1) дутуу → хамрах хүрээ өөрчлөгдөх | Өндөр | Дунд | §10 матриц тулгах, Phase 0-д батлах |
| R13 | Dependency хувилбарууд (`typescript ^6`, Nest 12, Prisma 5.22+config) ажиллахыг шалгаагүй | Дунд | Дунд | Phase 0-д `build/test` ажиллуулж шалгах |
| R14 | Single-developer/цагийн хязгаар | ? | ? | Phase тус бүрийн зөвшөөрөл, MVP эрэмбэ |

### 12.4 Санал болгох нэгтгэсэн дараалал ба хамгийн бага хэрэглэх боломжтой хувилбар (MVP)
1. **0 → 1 → 2** (суурь, аюулгүй, нэвтрэлт) — бүх хувилбарт заавал.
2. **MVP-1 (Phase 3 хэсэг + 5 хэсэг):** тэмцээн, бүртгэл, баг, хуваарь, үзэгчийн харагдац.
3. **MVP-2 (Phase 4 + 6):** шүүгч, live scoring, баталгаажуулалт, standings/bracket. *(Дүрмийн хаалттай.)*
4. **MVP-3 (Phase 7 + 5 үлдсэн):** гомдол, протокол, тайлан, мэдэгдэл, чансаа.
5. **Phase 8** — MVP бүрийн дараа хөнгөн, эцэст нь бүрэн.

---

## 13. Тестийн ерөнхий стратеги

| Түвшин | Backend | Flutter |
|---|---|---|
| Unit | Jest: service, дүрмийн хөдөлгүүр (table-driven, property), guard | `flutter test`: repository, interceptor, provider, formatter |
| Widget/UI | — | Widget + **golden** (390/768/1280px, light), a11y, текст масштаб |
| API/e2e | `test:e2e` + supertest, **тусдаа тест DB**, эрхийн матриц, migration upgrade | — |
| Integration | — | `integration_test`: Chrome, Android emulator, iOS simulator (CI macOS) |
| Аюулгүй байдал | `password` ил гарахгүй, role escalation, rate-limit, CORS, gitleaks, `npm audit` | Нууц dart-define-д байхгүй, secure storage |
| Гүйцэтгэл | Polling ачаалал, том хүснэгтийн pagination | Frame time (live scoreboard), web ачаалал |
| Гар шалгалт | — | Бодит төхөөрөмж, Safari/Firefox, кирилл рендер |

Дүрэм: **бодит DB-д тест ажиллуулахгүй**; CI-д бүх PR-д `analyze + test + build`.

---

## 14. Зөвшөөрлийн хаалга ба нээлттэй асуултууд

### 14.1 Зөвшөөрлийн хаалга
Дараах зөвшөөрлүүдийг **тус тусад нь** авна (нэгийг өгсөн нь бусдыг өгсөнд тооцогдохгүй):

| Хаалга | Агуулга |
|---|---|
| **G0** | Энэ төлөвлөгөөг батлах, Phase 0 эхлүүлэх |
| **G1…** | Phase бүрийн эхлэл |
| **GM-n** | Migration бүр (SQL, backup-ийн дараа) — §7.1 |
| **GS** | Seed/bootstrap-ыг DB-д ажиллуулах |
| **GD** | Файл устгах/нэр солих (жишээ: `custom_button.dart, custom_card.dart`, `web_entrypoint.dart`, хуучин mock дэлгэц) |
| **GV** | Дүрмийн хөдөлгүүр бичихийг зөвшөөрөх (§9.1 баталгаажуулалтын дараа) |

### 14.2 Асуултууд
| ID | Асуулт | Санал | Хамаарах |
|---|---|---|---|
| Q1 | Анхны Admin/Referee/Athlete шаардлагын бүрэн жагсаалт (M-1) | — | §10 |
| Q2 | Кирилл фонт: Space Grotesk/Plus Jakarta Sans + кирилл fallback (X5) — аль fallback? Эсвэл бүх текстэд нэг кирилл дэмжигдсэн фонт? | Phase 0-д 2 хувилбар үзүүлнэ | Phase 0 |
| Q3 | Албан ёсны Soft Tennis дүрмийн эх сурвалж (ISTF хувилбар / Холбооны журам) (M-2) | Та PDF өгнө | Phase 6 |
| Q4 | Нэвтрэх identifier: email-only эсвэл username/phone нэмэх (X2) | username+phone нэмэх (M1) | Phase 1–2 |
| Q5 | Нууц үг сэргээх суваг: email (SMTP provider?) / SMS | Email | Phase 1 |
| Q6 | Анхны ADMIN bootstrap-ийн арга (env-ээс скрипт) | Зөвшөөр | Phase 0–1 |
| Q7 | `USER` = Athlete (enum нэр солихгүй) | Зөвшөөр | Phase 1 |
| Q8 | Deploy: web ба API ижил site (cookie ашиглах боломжтой) эсэх, домэйн, hosting (M-9) | Ижил eTLD+1 | Phase 2 |
| Q9 | Нэг тэмцээнд олон ангилал (`TournamentCategory`) эсэх (M-12) | Тийм, гэхдээ M-3-тай хамт шийдэх | Phase 1,3 |
| Q10 | State management: `provider` хэвээр, эсвэл Riverpod? | `provider` | Phase 2 |
| Q11 | Version control: root-д нэг git repo (monorepo) эсвэл 2 тусдаа repo (backend-ийн `.git` одоо 0 commit)? | Monorepo | Phase 0 |
| Q12 | Push мэдэгдэл (M-8): эхний хувилбарт in-app polling хангалттай юу? | Тийм | Phase 7 |
| Q13 | Багийн тэмцээний формат (M-3) | Та тайлбарла | Phase 1,6 |
| Q14 | Чансааны томьёо (M-4), хэсгийн шат/tie-break (M-5), гомдлын журам (M-6), claim журам (M-7), статистикийн жагсаалт (M-14) | Та тайлбарла | Phase 3–7 |
| Q15 | Бодит bundle/application id, апп нэр, Apple Developer / Google Play акаунт, macOS CI (M-10, M-11) | — | Phase 0, 8 |

---

**Эцсийн төлөв:** Төлөвлөгөө бэлэн. **Хэрэгжүүлэлт, migration, seed, файл устгах — алийг ч одоогоор эхлээгүй.**
Таны **G0 зөвшөөрөл** болон дээрх **Q1–Q15**-ийн (наад зах нь Q1, Q2, Q3, Q8, Q11, Q13) хариуг хүлээж байна.
