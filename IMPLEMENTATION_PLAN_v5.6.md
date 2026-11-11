# MST Hub — Хэрэгжүүлэлтийн нэгдсэн төлөвлөгөө

> **Статус: v5.6 төлөвлөгөө. G0 болон Phase 0 G1 олгогдсон; Phase 0 хэрэгжүүлэлт хийгдсэн ч платформын баталгаажуулалт бүрэн дуусаагүй.**
> Огноо: 2026-11-06 · **v5.6** · Хамт уншина: [PROJECT_ANALYSIS.md](./PROJECT_ANALYSIS.md), [SOFT_TENNIS_RULES_RESEARCH.md](./SOFT_TENNIS_RULES_RESEARCH.md)
> v5.1 snapshot v5.2 засварын өмнө session-ийн тусдаа хадгалалтад хуулсан. v1→v5.6 өөрчлөлтийн бүртгэл: **§15**.
>
> **Эх сурвалжийн хязгаар:** 2026-11-01 23:30–2026-11-06-ны MST Hub ярианы түүхийг боломжтой session history-оос хайхад холбогдох яриа олдоогүй. Иймд v5.5-д “Таны шийдвэр” гэж тэмдэглэсэн зүйлсийг энэ шинэчлэлээр чатнаас хараат бусаар баталгаажуулсан гэж үзэхгүй. v5.6-ийн баримтжуулалтын заавар болон v5.5 дахь мэдээллийг тус тусын эх сурвалжтай нь §14.4-т ангилсан; шийдэгдээгүй мэдээллийг `OPEN — CHAT EVIDENCE UNAVAILABLE` гэж тэмдэглэнэ.
>
> Энэ баримтыг бичихдээ ямар ч код, DB, Prisma schema/migration/seed өөрчлөөгүй, migration ажиллуулаагүй, `.env` нээгээгүй, файл устгаагүй/нэр солиогүй.
> Энэ хувилбарт v5.5 эх файлд хүрээгүй; зөвхөн шинэ `IMPLEMENTATION_PLAN_v5.6.md` файл үүсгэж шинэчилсэн.
>
> **Хаалттай хэвээр:** (1) ScoringEngine/6B-ийн код — E1/E3, T1–T8 болон GV-1…GV-7 бүгд хангагдаж, GV албан ёсоор олгогдох хүртэл; (2) Phase 1–8-ын хэрэгжүүлэлт тус бүр G1 хүртэл; (3) migration бүр GM, seed/bootstrap бүр GS хүртэл; (4) файл устгах/нэр солих GD хүртэл; (5) OPEN асуудлын хариуг таамаглах.

## Агуулга
1. [Шийдвэрийн нэгтгэл](#1-шийдвэрийн-нэгтгэл)
2. [Зөрчил, шийдвэр ба дутуу мэдээллийн бүртгэл](#2-зөрчил-шийдвэр-ба-дутуу-мэдээллийн-бүртгэл)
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
15. [v1 → v5.6 өөрчлөлтийн бүртгэл](#15-v1--v56-өөрчлөлтийн-бүртгэл)

---

## 1. Шийдвэрийн нэгтгэл ба scope

**Эхний хувилбарын зорилго:** Android, iOS, Web-д зориулсан нэг Flutter кодын сан, NestJS/PostgreSQL/Prisma backend-тэй monorepo. Эхний хувилбарын хүрээ нь Admin, Referee, Athlete үндсэн урсгал, онооны бүртгэл, in-app polling мэдэгдэл. Чансаа болон push notification нь эхний хувилбараас хасагдсан. Багийн тэмцээний бүтэн урсгалын MVP-д багтах эсэх OPEN хэвээр. 6A болон 6B хоёулаа оноолтын зорилт; 6B нь дүрэм ба GV зөвшөөрөл хүртэл түгжээтэй.

| # | Шийдвэр | Эх сурвалж |
|---|---|---|
| D1 | Нэг Flutter кодын сангаас **Android, iOS, Web** (эхний хувилбар) | Таны шийдвэр |
| D2 | **Light theme**: Canvas `#F4F7FB`, Card `#FFFFFF`, Primary `#002552`, Blue `#2878F0`, Teal `#20C997`; Монгол кирилл ба англид нэг фонт — **Inter** | Таны шийдвэр + Stitch `DESIGN.md` |
| D3 | Төслийн нэр **MST Hub**; Flutter, NestJS, PostgreSQL, Prisma-г нэг **monorepo** дотор хадгалж өргөтгөнө | Таны шийдвэр |
| D4 | Backend-ийн шаардлага, өргөтгөлийн scope төлөвлөгдөхийг зөвшөөрсөн; энэ нь backend кодыг хэрэгжүүлэх зөвшөөрөл биш. Implementation нь тухайн Phase-ийн G1, schema/migration шаардлагатай бол migration бүрийн GM, seed/bootstrap шаардлагатай бол GS хүлээнэ (§7, §14) | Таны шийдвэр; зөвшөөрлийн хаалгууд хэвээр |
| D5 | Аюулгүй байдлын 6 асуудлыг шийднэ (§6) | Таны шийдвэр |
| D6 | Admin / Referee / Athlete бүх функцийг **бодитоор** (mock-оор биш) хэрэгжүүлнэ; backend-д байхгүйг API + DB-ээр өргөтгөнө | Таны шийдвэр |
| D7 | Live scoring: эхлээд **polling**, дараа нь **WebSocket**-д шилжих боломжтой дизайн | Таны шийдвэр |
| D8 | Оноолтын дүрмийг **албан ёсны дүрэмтэй тулгасны дараа** хэрэгжүүлнэ (§9) | Таны шийдвэр |
| D9 | 9 үе шат (Phase 0–8), үе шат бүрд 9 талбартай төлөвлөгөө (§11) | Таны шийдвэр |
| D10 | G0 болон Phase 0 G1 олгогдсон; Phase 0-оос цааш хэрэгжүүлэхэд тухайн Phase-ийн G1, migration бүрт GM, seed/bootstrap-д GS, файл устгах/нэр солиход GD шаардлагатай | Таны шийдвэр |
| D11 | Тамирчны эхний хувилбарын статистик зөвхөн: тоглосон тоглолт, хожил, хожигдол, хожсон/алдсан game, game difference. Win percentage ба сүүлийн 5 тоглолт орохгүй. | Таны шийдвэр |
| D12 | **ScoringEngine бичихийг хориглосон хэвээр** — ISTF-ийн одоогийн хувилбарын огноо (E1) ба Монголын холбооны журам (E3) баталгаажтал. Эдгээр + T1–T8 + GV-гүйгээр дүрмийн хөдөлгүүрийн код бичихгүй (§9.1) | Таны шийдвэр (2026-11-01 17:39) |
| D13 | **Phase 6-ийн эхний хувилбарын хүрээг багасгасан:** оноо бүртгэл, undo, live score, finish, verify, bracket advancement. Warning/timeout/fault/let тусад нь эрэмбэлсэн (§9.5) | Таны шийдвэр (2026-11-01 17:39) |
| D14 | **Нэг хөгжүүлэгчид тохируулсан дараалал:** нэг зэрэг нэг Phase (WIP=1), босоо зүсэлтээр, Web-first (§12.4) | Таны шийдвэр (2026-11-01 17:39) |
| D15 | G0 болон Phase 0 G1 олгогдсон; бусад Phase-ийн G1, бүх GM/GS/GD/GV тус тусдаа хэвээр шаардлагатай (§14) | Таны шийдвэр |
| D16 | Migration бүр өөрийн GM зөвшөөрөлтэй; M3a expand/backfill/contract салангид. Үл мэдэгдэх status автоматаар хөрвөхгүй — backfill зогсож, quarantine/гар шийдвэр хүлээнэ (§7.5) | Таны шийдвэр |
| D17 | **Offline scoring:** оноо төхөөрөмж дээр түр хадгалагдана, **шууд автоматаар илгээгдэхгүй**; сүлжээ сэргэхэд server version/seq-ийг шалгана; зөрчилд бүх event-ийг автоматаар replay хийхгүй, шүүгч гараар шийднэ; нэг тоглолтод нэг идэвхтэй оноо бүртгэгч **DB ба backend түвшинд** хамгаалагдана (§9.3, §7.6) | Таны шийдвэр (2026-11-01 18:01) |
| D18 | **Эхний scoring MVP-ийн хүрээ:** Match start · Point add · Undo · Live score · Match finish · Result verification · Winner advancement. Timeout/warning/fault/let хойшилсон. *"Point add" нь ScoringEngine шаарддаг тул 🔒 GV-ээр хаалттай (§9.5)* | Таны шийдвэр (2026-11-01 18:01) |
| D19 | Чансаа эхний хувилбарт **орохгүй**; MVP scope-д ranking formula, хүснэгт, UI, API байхгүй. Phase 5R зөвхөн future/deferred placeholder бөгөөд MVP хэрэгжүүлэх шийдвэр биш | Таны шийдвэр |
| D20 | **MVP дараалал (нэг хөгжүүлэгч):** MVP 1 = Phase 0–2 · MVP 2 = Phase 3 Admin · MVP 3 = Phase 4 Referee + Phase 6 scoring; 6A түр deliverable, 6B бүрэн зорилго · MVP 4 = Phase 5 Athlete · MVP 5 = Phase 7–8. MVP3 бүрэн дуусахад 6B шаардлагатай; GV хүртэл бүрэн дуусаагүй (§12.4) | Таны шийдвэр |
| D21 | Нэмэлт шалгалтууд: нэг идэвхтэй scorer (`RefereeAssignment` + lease), Undo нь immutable compensation event, event+`liveState` нэг DB transaction, Public/Private DTO, in-app polling, Web cookie ≠ mobile token. Ranking formula батлагдаагүй; standings tie-break D25-д шийдэгдсэн | Таны шийдвэр |
| D22 | Email + password нэвтрэлт; password recovery нь бүртгэлтэй email рүү OTP. Bootstrap script Phase 0 G1 ба Phase 1 G1-ийн дараа бичигдэнэ; тусгаарлагдсан test DB, shared dev, staging, production execution бүр тусдаа scope-specific GS-тэй. Production ADMIN-д production GS + deployment owner-ийн нэмэлт approval заавал | Таны шийдвэр |
| D23 | Тэмцээн олон төрөлтэй байж болно; UI role `USER`-ийг Athlete/Тамирчин гэж харуулна. Web/API тусдаа subdomain ашиглах архитектур сонгогдсон; бодит домэйн/hosting OPEN | Таны шийдвэр |
| D24 | Team tie format (Q13): Men's doubles → Men's singles → Men's doubles; Women's doubles → Women's singles → Women's doubles; Men's doubles → Women's doubles → Mixed doubles. 3-аас 2 хожсон баг tie-г авна; 2 wins-д хүрмэгц үлдсэн тоглолтыг зогсоож болно. `TeamEncounter`/`TeamTie` нь 3 дараалалтай child match/rubber байна. Бүтэн workflow MVP-ээс **DEFERRED**; Q24-ийн ирээдүйн үе шатны нарийвчилсан scope OPEN | Энэ төлөвлөгөөнд өгсөн deferred шаардлага; чатны анхны эх сурвалж олдоогүй |
| D25 | Standings tie-break: нийт хожил → нийт game difference → зөвхөн тэнцсэн бүх оролцогчийн хоорондын head-to-head game difference. Гурав ба түүнээс олон тэнцсэн бол бүх тэнцсэн оролцогч хамрагдана; хэвээр тэнцвэл тодорхойгүй гэж үлдээнэ. Протест/шүүгчийн claim-ээс тусдаа | Таны шийдвэр |
| D26 | 6A, 6B хоёул эхний хувилбарын scoring зорилго. 6A нь дүрмийн хөдөлгүүргүй түр deliverable бөгөөд тусдаа Phase G1 + GM-M4-өөр хэрэгжиж болно; 6B нь MVP3-ийн бүрэн зорилго бөгөөд E1/E3, QR, T1–T8, `ruleConfig` approval, GV-1…GV-7 нөхцөл хангагдаж GV олгогдох хүртэл хаалттай. 6A дангаараа MVP3-ийг дуусгахгүй | Таны шийдвэр |
| D27 | 6B оноо нь энгийн тоон дараалал; game 4-өөс эхлэн 2 онооны зөрүүгээр дуусна. Албан дүрмийн E1/E3 баталгаажих ба GV олгогдохоос өмнө engine-д кодлохгүй | Таны шийдвэр; хэрэгжүүлэлт GV-ээр хаалттай |
| D28 | Offline event бүр `expectedVersion`, local/server sequence холбоостой; logout/restart/offline үед queue устахгүй. Sync-ийг хэрэглэгч эхлүүлнэ; auto-send/replay/overwrite үгүй | Таны шийдвэр |
| D29 | Admin scorer takeover хуучин lease-ийг нэн даруй хүчингүй болгож, queue-г хадгална; шалтгаан, өмнөх/шинэ scorer audit-д бүртгэгдэнэ. Retry-ийн idempotency шалгалт lease шалгалтаас өмнө | Таны шийдвэр |
| D30 | In-app notification нь polling-only; private conditional cache, backoff/lifecycle, rate limit, ~500 viewer-ийн ачааллын тесттэй. PDF/export-д Монгол кирилл font дүрслэлийг шалгана | Таны шийдвэр |
| D31 | 6B-д зөвхөн point event бүртгэнэ; батлагдсан дүрмийн дараа ScoringEngine game/result projection-г автоматаар тооцно, 6B-д гараар `GAME_RESULT` оруулахгүй. Point болон үүссэн бүх дүнгийн Undo атомик compensation байна; бүхэлдээ GV хүртэл хаалттай | Таны v5.2 заавар; GV хэвээр |
| D32 | Random draw, manual draw-ийг тусдаа шаардлага гэж төлөвлөнө; ranking-based seed MVP биш. v5.5-д D36-аар qualifier count-ийг яг 2 гэж тэмдэглэсэн боловч v5.6-д чатны шууд нотолгоо байхгүй тул Q27 **OPEN — CHAT EVIDENCE UNAVAILABLE**; qualifier count шийдэгдээгүй үед playoff үүсгэхгүй | Түүхэн v5.2/v5.5 төлөвлөгөөний тэмдэглэл; эх яриа олдоогүй |
| D33 | Нэг тэмцээний match бүр тусдаа Best of 3/5/7/9 формат сонгоно; ялалтын босго нь 2/3/4/5 game. Энэ нь зөвхөн match-level нийт game-ийн формат бөгөөд point-level дүрэм, D27, ScoringEngine/GV түгжээг өөрчлөхгүй | Таны шийдвэр |
| D34 | Referee боломжтой тоглолтоос өөрөө сонгоно; нэг match-ийг нэг referee л авна. Давхар claim-ийг backend transaction болон DB constraint-аар хориглоно; ADMIN урьдчилан оноох шаардлагагүй. Лиценз/зэрэглэлийн шалгуур OPEN | Таны шийдвэр |
| D35 | Admin хоёр draw mode-ийг төлөвлөнө: (1) single elimination — баг/оролцогчийг bracket position-д гараар байрлуулах, random draw үгүй; (2) group + knockout — бүлэг болон бүрэлдэхүүнийг гараар тогтоох. 3/4 бүлгийн pairings нь v5.5-д байсан ч qualifier count болон эх ярианы нотолгоо олдох хүртэл **PROPOSED**, ажиллуулахгүй | v5.5 түүхэн тэмдэглэл; эх яриа олдоогүй |
| D36 | v5.5-д group бүрээс яг эхний 2 баг гэж тэмдэглэсэн. **v5.6 төлөв: OPEN — CHAT EVIDENCE UNAVAILABLE**; чатны шууд нотолгоо олдох хүртэл qualifier count-ийг хэрэгжүүлэхгүй, `advancePerGroup`-ийн шийдвэрийг түгжихгүй. Standings tie-break D25-ыг үүгээр өөрчлөхгүй | v5.5 түүхэн тэмдэглэл; эх яриа олдоогүй |
| D37 | Referee game score-ийг гараар оруулж, finish confirmation-оор үр дүнг албан ёсны болгоно; ADMIN дахин батлахгүй. Батлагдсан үр дүн standings/bracket-ийг шинэчилнэ. Finish prompt-д ADMIN-д илгээх зөрчлийн тайлбар байна; report нь Protest биш. Report үр дүн батлахад саад болох эсэх OPEN | Таны шийдвэр |
| D38 | Нэг Athlete олон category-д (нас/хүйс/ганцаар/хос/холимог/насанд хүрэгчид) бүртгүүлж болно; багийн нөхцөлийг Admin баталж системд оруулсан тухайн тэмцээний журмаар шалгана. Нэг category доторх давхардал, pair overlap OPEN | Таны шийдвэр |
| D39 | Offline queue logout/restart-д хадгалагдана; auto-send/replay/merge үгүй; server version/sequence шалгаж, sync-ийг referee гараар эхлүүлж зөрчлийг өөрөө шийднэ. Web encryption/key management OPEN; нэг match-д нэг active scorer хэвээр | Таны шийдвэр; D17/D28-ыг бататгав |
| D40 | Referee finish UI/workflow-д WO/RET/DQ үр дүн сонгохгүй; ирсэн оролцогчдын score-ийг гараар бүртгэнэ. Одоо байгаа `MatchStatus` утгыг migration-аар устгахгүй; legacy өгөгдлийн хэрэглээ/шилжилт OPEN | Таны шийдвэр |

> **Өмнөх шийдвэртэй нийцүүлэх тэмдэглэл:** D35 нь D32-ын random/manual draw-ийг тусдаа шаардлага гэж үзэх зарчмыг хадгалж, Admin-ын гараар байрлуулах/бүлэг үүсгэх төлөвлөгөөг тогтооно; random draw ба шийдэгдээгүй bracket edge case OPEN. 3/4 бүлгийн pairing дүрслэл нь зөвхөн v5.5-д байсан төлөвлөгөөний санал бөгөөд qualifier count болон чатны баталгаа олдох хүртэл хэрэгжүүлэх шийдвэр биш. D36-ын яг 2 qualifier нь v5.5 түүхэн бичвэр; v5.6-д **OPEN — CHAT EVIDENCE UNAVAILABLE** бөгөөд D25 tie-break-ийг өөрчлөхгүй. D33 нь 6A-д зөвхөн батлагдсан match-format босгоор game totals-оос winner гаргахыг зөвшөөрнө; point/game/deuce болон deciding-game дүрэмд хүрэхгүй. D37 нь зөвхөн referee-ийн finish result-д ADMIN дахин баталгаажуулах шаардлагыг арилгана; ADMIN-ийн өөрийн entry/correction workflow тусдаа хэвээр.

---

## 2. Зөрчил, шийдвэр ба дутуу мэдээллийн бүртгэл

Эхний шаардлагуудыг хооронд нь тулгасны үр дүн. **Шийдвэр шаардсан** зүйлсийг §14-д асуулт болгон давтсан.

### 2.1 Зөрчил

| ID | Зөрчил | Санал болгож буй шийдэл |
|---|---|---|
| X1 | **Өмнөх дүрэм "backend/Prisma-д хүрэхгүй, endpoint-уудыг хадгал"** ↔ **шинэ шийдвэр "backend өөрчилж болно"**. | Шинэ шийдвэр давамгайлна. Гэхдээ **одоо байгаа endpoint-ын замыг хадгална** (backward-compatible). Хариуны бүтэц өөрчлөгдөх тохиолдлыг §8-д "⚠️ breaking" гэж тэмдэглэсэн. DB өөрчлөлт бүр §7-д бүртгэгдэж, **тусад нь зөвшөөрөл** авна. |
| X2 | Stitch-ийн нэвтрэх нэр/утасны жишээ ↔ батлагдсан нэвтрэх шаардлага | Email + password л ашиглана. Нэвтрэх/бүртгүүлэх UI, API нь email-only; `username`, `phone` талбар/identifier нэмж шаардахгүй. |
| X3 | Password recovery-ийн OTP илгээх үйлчилгээ тодорхойгүй. | Бүртгэлтэй email рүү OTP илгээх. Provider сонголт, OTP-ийн хүчинтэй хугацаа/оролтын хязгаар OPEN (Q23, Q25); OTP-г hash-лан хадгалж, code/secret-ийг response/log/Git-д гаргахгүй. |
| X4 | **Primary `#002552`** (таны шийдвэр, `DESIGN.md` frontmatter) ↔ `DESIGN.md` текстэд "Elevated Navy `#123B72` — 45% давамгай". | Хоёуланг нь token болгоно: `primary=#002552`, `primaryContainer/headerNavy=#123B72`, `subNavy=#0C274E`. Hero/header-д `#123B72`, текст/товчны primary-д `#002552`. |
| X5 | Stitch-д Space Grotesk + Plus Jakarta Sans санал болгосон ч монгол кириллд фонтын дэмжлэг зайлшгүй. | Хоёр фонт хослуулахгүй; Монгол кирилл, англи хоёуланг дэмжих нэг font family — Inter. Үсгийн бүрэн дүрслэл болон PDF/export дахь embedded font-ыг Phase 0, Phase 7-д туршина. |
| X6 | Эхний ADMIN-ийг public registration-ээр үүсгэхгүй байх шаардлагатай. | Backend bootstrap script ашиглана. Нууц утгыг зөвхөн орчны хувьсагчаас авч, production дээр ажиллуулахад GS шаардлагатай. Public registration role хүлээн авахгүй, шинэ хэрэглэгч `USER` байна. |
| X7 | **Role: ADMIN / REFEREE / USER** ↔ шаардлагад "Athlete". | Enum-г өөрчлөхгүй; `USER` нь Athlete, UI-д “Тамирчин” гэж харуулна. Public DTO-д нууц/хувийн талбар гарахгүй. |
| X8 | **Тоглолтын статус**: код `FINISHED`/`ONGOING`, standings `COMPLETED`, Stitch "баталгаажуулах" алхамтай. | Нэг enum `MatchStatus` (§7 M3a, expand/contract миграци; бүх төлвийг нэг дор). Шилжилтийн хугацаанд `FINISHED` ≡ `COMPLETED`. |
| X9 | **Stitch-ийн "Сэт 3:1", "7-оос 4 хожил"** ↔ backend `gamesWonTeam1/2` (гейм) | Нэр томьёог дүрмийн баталгаажуулалтын дараа тогтооно (§9). Шаардлагатай бол `Сэт`→`Гейм` UI текст засна. |
| X10 | **`GET /tournaments/:id/standings` нэр** ↔ бодит хариу нь тоглолтын жагсаалт. | ⚠️ Хариуг бодит standings болгож засна. Одоо энэ endpoint-ыг зөв ашиглаж буй клиент байхгүй (Flutter зөв дууддаггүй) тул эрсдэл бага. |
| X11 | **"Backend-д байхгүй функцийг mock-оор үлдээхгүй"** ↔ 26 Stitch дэлгэцийн 8 нь backend дэмжлэггүй. | Бүгдэд нь API+DB (§7, §8) төлөвлөсөн. Mock огт үлдээхгүй. Харин **ажлын хэмжээ томорно** — §12-т. |
| X12 | **Responsive нэг код** ↔ Stitch дизайн ихэнх нь mobile (PNG өргөн 290–630px), зарим нь desktop (`admin_dashboard`, `athletes`, `groups_draws`, `live_monitor`, `match_schedule`, `protests_protocols`, `referee_management`, `tournaments_2`: өргөн >850px). | 8 desktop дэлгэц = wide layout-ын жишиг. Mobile дэлгэцүүд tablet/desktop-д хоёр багана/Rail-аар өргөтгөгдөнө (Stitch-д байхгүй хувилбарыг `DESIGN.md`-ийн 4/8/12 баганын дүрмээр гаргана). |
| X13 | **Dart SDK `^3.13.5`, Flutter 3.47.7** (энэ машин) ↔ багийн бусад гишүүн/CI. | Flutter хувилбарыг тогтмол (`.fvmrc` эсвэл CI-д pin). |
| X14 | **`@prisma/client` `devDependencies`-д**, Prisma 5.22 + `prisma.config.ts` | Phase 0-д `dependencies` руу шилжүүлж, `prisma.config.ts`-ийн нийцлийг шалгана (файлыг одоо уншаагүй). |
| X15 | `@nestjs/observe` placeholder-ийн бодит байдал | `soft-tennis-backend/package.json`-д `@nestjs/observe ^0.3.0` dependency, `src/app.module.ts`-д import ба `YOUR_APP_KEY` fallback байна. Dependency/module нэрийн түвшинд байгаа нь баталгаатай; build/runtime package validity болон ашиглах/хасах шийдвэр Phase 0-д аюулгүйгээр шалгагдана. Placeholder key-г production config гэж хэрэглэхгүй, жинхэнэ secret-ийг код/тайлан/Git-д оруулахгүй. |

### 2.2 Дутуу мэдээлэл (эхлэхээс өмнө хэрэгтэй)

| ID | Дутуу зүйл | Яагаад чухал |
|---|---|---|
| M-1 | Admin/Referee/Athlete-ийн үндсэн функцүүдийг өмнөх шаардлага, энэ төлөвлөгөө, Stitch дэлгэцээр тодорхойлсон. Харин анхны нарийвчилсан requirement жагсаалтын бүрэн эх энд байхгүй тул бүх нарийн үйлдэл, edge case-ийг баталгаажуулах боломж хязгаарлагдмал. | Q1-ийг бүхэлд нь OPEN гэж үзэхгүй; §10-ын одоогийн матриц үндсэн scope-ийг хамарна. Анхны жагсаалттай тулгахад илрэх тодорхой дутуу функц/acceptance criteria-г л нэмэлтээр OPEN болгоно. |
| M-2 | 🔴 **Албан ёсны Soft Tennis дүрмийн эх сурвалж.** *v2:* судалгаа хийгдсэн ([SOFT_TENNIS_RULES_RESEARCH.md](./SOFT_TENNIS_RULES_RESEARCH.md)): оноолтын үндсэн дүрэм 2004/2011, ISTF сайт, ASTF 2019-д **агуулгаараа адил**. **Гэвч (E1) ISTF-ийн одоогийн хүчинтэй хувилбарын дугаар/огноо ба (E3) Монголын холбооны журам БАТАЛГААЖААГҮЙ**, мөн T1–T8 тайлбарын асуудлууд нээлттэй. | §9.1. E1, E3, T1–T8, GV-ийн нөхцөл хангагдтал ScoringEngine **бичихгүй**. |
| M-3 | **Багийн tie-ийн формат шийдэгдсэн (Q13):** Men's team = Men's doubles → Men's singles → Men's doubles; Women's team = Women's doubles → Women's singles → Women's doubles; Mixed team = Men's doubles → Women's doubles → Mixed doubles. 3-аас 2 хожсон баг tie-г авна; аль нэг баг 2 хожилд хүрмэгц үлдсэн child match-ийг зогсоож болно. | `TeamEncounter`/`TeamTie` + дараалсан 3 child match/rubber (§7). Формат шийдэгдсэн нь бүтэн workflow MVP scope-д багтсан гэсэн үг биш; Q24 тусдаа OPEN, YES шийдвэр ба тусдаа GM/G1 хүртэл M3b хэрэгжүүлэхгүй. |
| M-4 | Чансааны томьёо батлагдаагүй ч **чансаа MVP-ээс хасагдсан**. | MVP-д RankingEntry/API/UI/service байхгүй. Phase 5R нь ирээдүйн тусдаа шийдвэр; томьёоны шийдвэр одоогийн MVP-г блоклохгүй. |
| M-5 | Хэсгийн шатны qualifier count ба bracket үүсгэлт | **Qualifier count OPEN — CHAT EVIDENCE UNAVAILABLE** (§14.4/Q27); v5.5 дахь D36 шууд нотолгоо биш. `advancePerGroup` болон bracket үүсгэлтийг qualifier count баталгаажтал түгжинэ. D25-аар шийдэгдээгүй cohort-ийг автоматаар seed/advance хийхгүй. 3/4 group pairing нь зөвхөн v5.5 төлөвлөгөөний хувилбар; 5+ group, uneven composition, бусад bye/оролцогчдын тооны дүрэм OPEN. |
| M-6 | **Гомдол/протоколын журам** (хугацаа, төлбөр, хэн шийдвэрлэх, протоколын загвар/талбарууд) | `Protest`/`MatchProtocol` талбарууд. |
| ISS-CLAIM | **Referee claim үндсэн урсгал** | D34-өөр шийдэгдсэн: referee өөрөө match сонгоно; нэг match-д ганц referee, DB/backend atomic uniqueness; Admin урьдчилж оноох албагүй. ISS-CLAIM нь requirement issue namespace хэвээр бөгөөд migration M7-тэй холбоогүй. License/rank, unclaim, нэг referee-н simultaneous match count Q28 OPEN. |
| M-15 | Match result canonical migration / integrity | MatchResult Phase 3-аас өмнө M3a-1-д санал болгосон. Legacy score mapping, currentVerified pointer-ийн DB-level status integrity implementation strategy нь schema review/GM-ээс өмнө тодорно; event backfill хийхгүй. |
| M-16 | D35 bracket edge cases | 5+ group pairing, group/entrant count, uneven group composition, single-elimination bracket size/bye/slot дутуу тохиолдол OPEN; эдгээрт bracket автоматаар үүсгэхгүй. |
| M-17 | D37 incident report confirmation effect | Incident report хийх боломж MVP; энэ report result confirmation-ийг хориглох эсэх OPEN; Protest workflow-той нэгтгэхгүй. |
| M-18 | D38 registration duplication | Өөр өөр category-д Athlete оролцохыг зөвшөөрнө. Нэг category дахь давхар registration/pair member overlap-ийн validation/unique constraint OPEN. |
| M-19 | D40 legacy status handling | `WALKOVER/RETIRED/DISQUALIFIED`-г шинэ referee flow үүсгэхгүй, enum утгыг migration-аар устгахгүй. Хуучин мөрийн display/report/lifecycle шийдэгдээгүй. |
| M-8 | Push мэдэгдэл эхний хувилбарт байхгүй; in-app polling. | Push нь MVP-ээс гадуур. Дараа нь тусдаа scope/шийдвэрээр provider, нууц түлхүүр, permission хэлэлцэнэ. |
| M-9 | Web ба API нь нэг үндсэн домэйны subdomain ашиглах архитектур сонгогдсон; бодит домэйн/hosting OPEN. | Web refresh cookie, CORS, HTTPS, CI/CD-ийн production тохиргоо. |
| M-10 | **Android/iOS identifier**: одоо `com.example.soft_tennis_app`; бодит bundle id, апп нэр, дүрс, Apple Developer/Google Play бүртгэл | Release build, signing (Phase 8). |
| M-11 | **macOS/Xcode** — iOS build Windows дээр боломжгүй | CI macOS runner эсвэл Mac төхөөрөмж (§3.7). |
| M-12 | Нэг тэмцээнд олон ангилал дэмжих эсэх шийдэгдсэн: **тийм**. | `TournamentCategory` төлөвлөгөөнд бий. Migration нь өөрийн GM-тэй; M3b-ийн багийн урсгалаас тусад нь авч үзэж болно. |
| M-13 | **Өгөгдлийн хэл/цагийн бүс**: Монгол (UTC+8) цаг; i18n зөвхөн монгол уу? | DateTime-ыг UTC-д хадгалж, UI-д Asia/Ulaanbaatar. |
| M-14 | Статистикийн жагсаалт батлагдсан. | Зөвхөн matches played, wins, losses, games won, games lost, game difference. Win percentage, recent form болон point-level статистик MVP-д байхгүй. Баталгаажсан Match үр дүнгээс тооцно. |

### 2.3 Гурван баримтыг хооронд нь тулгасан үр дүн (v2)

`PROJECT_ANALYSIS.md`, `IMPLEMENTATION_PLAN.md` (v1), `SOFT_TENNIS_RULES_RESEARCH.md`-г хамтад нь хянасан. Зөвхөн энэ файлыг засна; бусдыг өөрчлөөгүй.

| ID | Илэрсэн зөрүү | Шийдвэр / засвар |
|---|---|---|
| C1 | v1 §9.1-ийн "ноорог таамаг" хүснэгт нь судалгаагаар баталгаажсан/баталгаажаагүй хэсгүүдтэй зөрж байсан (жишээ нь "1 эсвэл 2 serve", "N оноо") | §9.1-ийг судалгааны дүгнэлтээр (✅ баталгаатай / ⚠️ T1–T8 / ❓) **солив** |
| C2 | v1 нь ScoringEngine-ийг "дүрэм баталгаажсаны дараа" гэж бүдэг заасан | §9.1: E1 + E3 + T1–T8 + GV гэсэн **тодорхой нөхцөл**; Phase 6B 🔒 |
| C3 | v1-д `M2` дотор RankingEntry болон Phase 5-д ranking орсон | Ranking бүхэлдээ MVP-ээс хасагдсан; M2R/API/UI байхгүй; Phase 5 нь зөвхөн six-field verified statistics |
| C4 | Statistics-ийн source ба undo нөлөө тодорхойгүй | `StatsService` verified Match totals-оос тооцно; 6A MatchEvent нь game-level audit/rebuild source; undo compensation хүчингүй нөлөөг хасна, давхар тоолохгүй |
| C5 | v1 `M3`-т `liveState`, `version` орсон боловч Phase 6-д хэрэгтэй `ruleConfigSnapshot`, scorer lease, `gameScores`, bracket холбоос (`nextMatchId`) **дутуу** | §7.4 gap analysis; M3 → **M3a**, M4 өргөжсөн (санал; migration үүсгээгүй) |
| C6 | v1 Phase 1 нь M4-ийг Phase 6-аас олон сарын өмнө migrate хийхээр байсан (дүрэм/payload тодорхойгүй үед) | M4 → **Phase 6 орох үед (GM-M4)**; M6/M7-ийн Protest/Protocol/Notification нь Phase 7 орох үед |
| C7 | `Tournament.maxGames` ба match бүрийн формат хоорондоо зөрөх эрсдэл | D33-аар шинэ match бүр `Match.bestOfGames`-т 3/5/7/9-ийн нэгийг хадгалж, эхлэхэд snapshot хөлдөөнө; Tournament түвшний хуучин `maxGames` нь шинэ match-ийн authority биш. Хуучин өгөгдлийн mapping-ийг таамгаар хийхгүй, M3a backfill review-д шийднэ |
| C8 | ISTF tie-break эх сурвалжууд зөрүүтэй; product tie-break шийдвэр шаардлагатай байсан | D25-д total wins → total game difference → tied-cohort head-to-head game difference шийдсэн; цааш тэнцвэл unresolved, автомат seeding үгүй (§9.6) |
| C9 | Плангийн Q3, Q13, Q14 нь судалгааны QR1/QR2, QR9, QR10-тай давхцаж байна | §14.2-д зураглал; хариу бөглөөгүй |
| C10 | T1–T8-ийг зөвхөн 2011/2019 материалыг одоогийн дүрэм гэж үзэж шийдэх эрсдэл | E1/E3 баталгаагүй тул T1–T8 таамгаар кодлохгүй; integer score display нь app requirement боловч rules engine lock хэвээр (§9.1/9.4) |
| C11 | `PROJECT_ANALYSIS.md` N10 ("эх сурвалжууд зөрчилдөж байна") хуучирсан: одоо судалгаа гарсан | ⚠️ `PROJECT_ANALYSIS.md`-г **өөрчлөөгүй** (таны хязгаарлалт). Дараа нь шинэчлэх санал: §10.2 N10-г "SOFT_TENNIS_RULES_RESEARCH.md-д тулгасан" гэж |
| C12 | Phase 7 "Статистик нэгтгэл" ба Phase 5 "Статистик" давхцаж байсан | Phase 5 = result-based; Phase 7 = point-level/тайлан (Phase 6B дараа) |
| C13 | Offline scoring-ийн хамгаалалт v1-д 2 мөр байсан (`version`, `clientEventId`) | §9.3-д нарийвчилсан (scorer lease, CAS, идемпотент, queue, conflict, undo дүрэм) |
| C14 | `advanceWinnerToNextStage` (одоогийн код) `createdAt` индексээр дэвшүүлдэг — bye/дахин үүсгэлтэд эмзэг | §7.4: `nextMatchId`/`nextMatchSlot` (M3a) — Phase 6-д ашиглана |
| C15 | **ID давхцал:** security `S1–S6` ба судалгааны эх сурвалж `S1–S3`; gap-ийн `G1–G17` ба зөвшөөрлийн хаалга `G0/G1`; алхамын `S0–S2` | v3: судалгааны эх сурвалж → **SRC-1/2/3**; gap → **GAP-1…17**; алхам → **ST0–ST2** (§9.1, §7.4, §12.4) |
| C16 | v2: `M0` нь `Match.status` (хуучин String) дээр индекс нэмж, `M3a` тэр баганыг орлох → хоёр удаа индекс | v3: статусын индексийг **M0-оос хасаж M3a-ийн contract шатанд** шилжүүлэв (§7.2, §7.5) |
| C17 | Point add нь scoring MVP-ийн зорилт боловч engine хоригтой | 6B нь MVP3-ийн бүрэн дуусах шаардлага бөгөөд GV хүртэл хэрэгжихгүй; 6A нь бие даасан түр game-result workflow, дангаараа MVP3 completion биш |
| C18 | Stats source/undo semantics нэг мөр биш | Verified Match result + 6A event-derived projection; яг зургаан statistic; compensation event-ийг зөв боловсруулж давхар тоолохгүй |
| C19 | Offline queue sync, persistence, takeover хамгаалалт дутуу | Offline auto-send/replay үгүй; logout/restart persist, per-event version/sequence chain, explicit manual sync, conflict UI, takeover audit (§9.3) |
| C20 | MVP дараалал нэг хөгжүүлэгчийн workload-д тохироогүй | MVP1 Phase0–2 → MVP2 Admin → MVP3 Referee/scoring → MVP4 Athlete → MVP5 reports/protests/polling/release; үе бүр тусдаа G1 (§12.4) |
| C21 | v2-ийн M7 нь `DeviceToken` (push)-ыг агуулж байсан | Эхний хувилбарт Notification = in-app polling тул `DeviceToken` **M7-оос хасагдсан**, push нь тусдаа ирээдүйн санал (§7.2) |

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
| Web | Access token-ийг санах ойд | Refresh token зөвхөн **httpOnly + SameSite cookie**; staging/production-д `Secure` заавал, localhost development-д л `Secure=false` | JWT-ийг `localStorage`/IndexedDB-д хадгалахгүй. Refresh token body, JavaScript, log-д гарахгүй. |

- **Web ба mobile-ийн ялгаа (нэг backend, хоёр горим):**

| Асуудал | Web (cookie горим) | Android/iOS (token горим) |
|---|---|---|
| Access token | Санах ойд (reload-д алдагдана; reload-д `/auth/refresh`-ээр сэргээнэ), `Authorization: Bearer` | Secure storage, `Authorization: Bearer` |
| Refresh token | **httpOnly + SameSite cookie** (staging/production-д `Secure`; localhost development-д л `Secure=false`) — JS уншихгүй, response body-д байхгүй | Secure storage; `POST /auth/refresh` body-оор илгээнэ |
| CSRF | Cookie-д суурилсан `/auth/refresh`, `/auth/logout` нь **CSRF-ээс хамгаалагдсан** (SameSite + тусгай header/double-submit токен + `Origin` шалгалт). Бусад endpoint нь Bearer тул CSRF-д өртөхгүй | Хамаарахгүй |
| CORS | `credentials: true`, **тодорхой origin** (wildcard үгүй) | Origin байхгүй → CORS хамаарахгүй |
| Refresh эргэлт | Эргэлттэй; хуучин refresh дахин ашиглагдвал бүх хэлхээг хүчингүй болгоно | Адил |
| Logout | Cookie устгах + сервер дээр хүчингүй болгох | Storage цэвэрлэх + сервер дээр хүчингүй болгох |
| Offline queue-ийн хадгалалт | IndexedDB-д token-оос тусад нь, user/match-аар тусгаарлаж хадгална; queue нь logout/restart-д устахгүй | SQLite/local DB-д token-оос тусад нь, user/match-аар тусгаарлаж хадгална |
| Хэрэгжүүлэлт | `WebCookieSessionStore`; queue нь IndexedDB-д тусдаа, user/match-scoped; **at-rest encryption баталгаагүй** (§3.3 key management OPEN) | `SecureStorageTokenStore`; queue нь тусдаа encrypted local store |

- Web login нь access token-ийг body-д, refresh token-ийг cookie-д буцаана; mobile login refresh token-ийг body-д өгнө. Web refresh/logout cookie ашиглана, mobile refresh/logout token ашиглана. Client горимыг итгэлгүй header-аар сонгохгүй; ялгаатай endpoint-ууд нэг auth service-ийг дуудна.
- `App архитектур.docx`-д “Remember Me” сонголт байна. UI ба session-ийг удаан хадгалах хүсэлт эх шаардлагад бүртгэгдсэн боловч хугацаа, checkbox-ийн default, browser restart/logout/revoke-ийн зан төлөв батлагдаагүй тул **OPEN**. Q1-ийн энэ gap шийдэгдэх хүртэл access/refresh-ийн хугацааг өөрчлөх, refresh token-ийг нэмэлт storage-д хадгалахгүй; “Remember Me”-ийн баталгаатай MVP зан төлөвийг тусгайлан шийдсэний дараа тогтооно.
- **Web орчны тохиргоо (Q8):** development-д зөвхөн `localhost` origin-уудыг allowlist-д оруулж, localhost HTTP-д `Secure=false` cookie-г зөвхөн dev тохиргоогоор зөвшөөрнө (`HttpOnly`, `SameSite=Lax`, CSRF/Origin шалгалт хэвээр). Staging-д HTTPS, тусгай staging origin, `Secure=true`, `HttpOnly`, `SameSite=Lax`; production-д мөн HTTPS, зөвхөн баталгаажсан яг origin-ууд, `Secure=true`, `HttpOnly`, `SameSite=Lax` хэрэглэнэ. `SameSite=None` шаардлага гарвал HTTPS, CSRF хамгаалалт, тусгай шийдвэр шаардана. Нэг орчны сул тохиргоог нөгөөд өвлүүлэхгүй; cookie domain-ийг боломжтой бол host-only байлгана.
- Q8-ийн production domain/hosting OPEN байгаа нь localhost хөгжүүлэлт болон тусдаа staging origin дээр cookie auth/CORS-ийг төлөвлөх, шалгахыг хориглохгүй. Production origin эцэслэх хүртэл production allowlist/deployment тохиргоо л нээлттэй байна.
- Токен: **access 15 минут + refresh (эргэлттэй, hash-ээр DB-д хадгалагдана, олон төхөөрөмж)**. Одоогийн 1 өдрийн JWT-ийг орлоно.
- API ба web нь нэг үндсэн домэйны subdomain ашиглах архитектур сонгогдсон; бодит домэйн/hosting OPEN (Q8). Cookie тохируулах боломжгүй байсан ч `localStorage` fallback хэрэглэхгүй; домэйн/архитектурын шийдвэрийг өөрчилж байж үргэлжлүүлнэ.
- Нэг `AuthRepository` интерфэйс; implementation-ууд: mobile `SecureStorageTokenStore`, web `WebCookieSessionStore`.
- 401 → нэг удаа refresh → амжилтгүй бол logout + `/login`.

**Web offline queue-ийн encryption/key management (OPEN):** IndexedDB нь браузерийн origin storage бөгөөд хэрэглэгчийн төхөөрөмж дээр at-rest encryption баталгаатай гэсэн үг биш. Иймд Web queue-г одоогоор **encrypted гэж нэрлэхгүй/баталгаа өгөхгүй**; access/refresh token, нууц үг, cookie-г queue-д хуулж хадгалахгүй. Хэлэлцэх хувилбар нь WebCrypto AES-GCM data key-г queue ciphertext-тэй хамт хадгалахгүй, зөвхөн тухайн user дахин нэвтэрсний дараа key-г unlock/restore хийх; logout үед in-memory key-г цэвэрлэх боловч queue-г устгахгүй, өөр account-д decrypt/read/sync эрх өгөхгүй. Энэ хувилбарын key wrapping, browser compatibility, recovery, same-origin XSS-ийн эрсдэлийг баталгаажуулаагүй бөгөөд WebCrypto нь same-origin script ашиглахаас хамгаалахгүй. Key management-ийн баталгаатай шийдэл, threat model зөвшөөрөгдөхгүй бол Web offline scoring-ийг G1-ээр нээхгүй; plaintext хадгалалтыг нууцаар encrypted гэж үзэхгүй. Нэг account-аар дахин нэвтрэхэд л queue-г сэргээх журам хэвээр, logout/account switch нь queue-г устгахгүй.

### 3.4 CORS (backend)
- `app.enableCors()` (одоо бүгдэд нээлттэй) → **`CORS_ORIGINS` орчны хувьсагчийн whitelist**, `credentials: true` (cookie сонгосон бол), `methods`, `allowedHeaders: Authorization, Content-Type`.
- Орчин бүр `CORS_ORIGINS`-ийн тусдаа, exact-origin allowlist-тэй: dev `http://localhost:5000` (шаардлагатай бол `127.0.0.1`-ийг тусад нь); staging-д staging HTTPS origin; production-д Q8 баталгаажсаны дараах production HTTPS origin. Wildcard болон бүх орчинд нийтлэг allowlist хэрэглэхгүй.
- Cookie ашиглах web origin-д `credentials: true`; `Access-Control-Allow-Origin: *` хориглоно. Origin шалгалт, CSRF хамгаалалттай. Q8-ийн production domain OPEN нь dev/staging CORS болон authentication тестийг блоклохгүй.
- **Android/iOS нь CORS-д хамаарахгүй** (Origin header байхгүй) — гэхдээ whitelist нь тэднийг хаахгүй байх ёстой (Origin байхгүй хүсэлтийг зөвшөөрнө).
- Preflight (OPTIONS) тест e2e-д.

### 3.5 Permission ба платформын тохиргоо
| Зүйл | Android | iOS | Web |
|---|---|---|---|
| Интернэт | 🔴 **`INTERNET` зөвхөн debug/profile manifest-д байна; main (release) manifest-д ДУТУУ** → release build сүлжээгүй болно. Main-д нэмнэ | — | — |
| HTTP (cleartext) | Android 9+ `http`-ийг хаадаг → dev-д `network_security_config` (зөвхөн debug source set-д `10.0.2.2`/LAN) | ATS: HTTPS заавал; dev-д `NSAllowsLocalNetworking` (зөвхөн debug) | Mixed content: HTTPS web-ээс HTTP API дуудаж болохгүй |
| Зураг (avatar) | Photo Picker (permission хэрэггүй) | `NSPhotoLibraryUsageDescription`, `NSCameraUsageDescription` | `<input type=file>` |
| Push мэдэгдэл (M-8; **ирээдүйн хувилбар**) | `POST_NOTIFICATIONS` (API 33+), FCM — MVP-д permission хүсэхгүй | APNs, Push capability, `UIBackgroundModes` — MVP-д тохируулахгүй | Web Push (service worker) — MVP-д тохируулахгүй; эхний хувилбар in-app polling |
| Файл экспорт (PDF/Excel) | `share_plus`/системийн хадгалалт (storage permission хэрэггүй) | Share sheet | Браузерийн download |
| Апп нэр/id | Phase 0-д development ID `com.example.soft_tennis_app` ашиглаж болно; production ID Q15 шийдэгдсэний дараа | Development bundle ID ашиглаж болно; production bundle ID Q15-ийн дараа | `<title>`, `description`, PWA manifest ("A new Flutter project" солих) |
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

- **Typography:** `DESIGN.md`-ийн 12 түвшнийг `TextTheme`-д. Монгол кирилл, англи хоёуланд Inter нэг font family хэрэглэнэ; тоон өгөгдөлд `FontFeature.tabularFigures()` (Phase 0-д `tnum` болон кирилл рендер шалгана).
- **Фонт стратеги:** Space Grotesk/Plus Jakarta Sans-ийг frontend-ийн үндсэн font болгон хэрэглэхгүй; Stitch-ийн бүтэц/өнгө/spacing-ийг хадгалж, нэг Inter font-оор Flutter native widget-ээр хэрэгжүүлнэ.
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
        └── мэдэгдэл: эхний хувилбарт **in-app polling** (push — эхний хувилбарт ОРОХГҮЙ) ◄──┘
```
- Одоогийн NestJS модулиуд (`auth, tournament, team, match, prisma`) **хадгалагдана**; нэмэх: `config, users, athletes, clubs, registrations, courts, referees, scoring, results, stats, protests, protocols, notifications, reports, audit, health`. **`rankings` модуль нь Phase 5R-д л (Q16-аас хойш)**.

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
- **State management:** Riverpod; feature-first repository/provider бүтэцтэй.
- **Navigation:** `go_router` (Web-ийн URL, deep link, role redirect). Одоогийн `Navigator.pushNamed` + `routes` map-ыг орлоно.
- **Data:** `Repository` → `ApiClient` (dio). DTO → model (`json_serializable`/гар). Бүх `dynamic Map` устгана.
- **Алдаа:** `ApiException(code, message, fieldErrors)`; NestJS `message` массив/String хоёуланг зөв задлах.
- **i18n:** `intl` + ARB (монгол анхдагч), хоосон `l10n` бэлтгэл.

### 5.3 Backend нэмэлт
- Глобал: `ConfigModule` (env validation), `ValidationPipe({whitelist, forbidNonWhitelisted, transform})`, `HttpExceptionFilter` (`throw new Error` → зөв HTTP код), `ClassSerializerInterceptor`/DTO response mapper (password-гүй), `helmet`, rate limit (`@nestjs/throttler`), `/health`, Swagger (dev), `Logger`.
- Бизнес алдаа: `Error` → `NotFound/BadRequest/Conflict/Forbidden`.
- `class-transformer` аль хэдийн dependency-д.
- Тоглолтын live state-ийг **service давхаргад** (transport-ээс хамааралгүй) → polling REST болон дараа нь WebSocket gateway хоёулаа ижил service дуудна (D7).
- **Статистик ба чансаа — тусдаа service (D19):**
  - MVP-д зөвхөн `StatsService` (`src/stats/`) байна: хүчинтэй, хамгийн сүүлд баталгаажсан canonical match result-ээс 5 display group (Matches played; Wins; Losses; Games won / Games lost; Game difference), нийт яг 6 numeric field тооцно. Undo болсон event-ийн нөлөөг хүчингүй болгож, ADMIN correction нь тухайн match-ийн өмнөх verified үр дүнг орлох тул түүхэн event болон зассан дүнг давхар тоолохгүй.
  - Win percentage, recent form, point-level statistic MVP-д орохгүй. `RankingService`, `RankingEntry`, ranking endpoint/UI MVP-д байхгүй; Phase 5R нь ирээдүйн deferred scope.
  - `StatsService` нь ranking-аас үл хамаарна; зөвхөн match бүрийн хүчинтэй canonical verified үр дүнг нэг удаа тооцно. Event log нь audit/rebuild эх сурвалж болохоос Match totals-той давхар нэмэгдэхгүй.
- **Transaction дүрэм:** оноо бичих бүх үйлдэл (event хүлээн авах, `liveState`, `version`, game/match дүн, статус) **нэг DB transaction**-д; нэгийг нь амжилтгүй бол бүгд буцна. Мэдэгдэл/гадаад side-effect нь transaction-ий **дараа** (commit-ий дараа) (§9.3).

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

### 6.1 Public / Private DTO — хувийн мэдээллийн ялгаа

Зарчим: **response бүр allowlist-тэй DTO-оор** (entity-г шууд буцаахгүй). `password`, `tokenHash`, `refreshToken` ямар ч DTO-д **байхгүй**.

| DTO | Хэнд | Агуулж болох | Агуулах ЁСГҮЙ |
|---|---|---|---|
| `PublicUserDto` / `AthletePublicDto` | Нэвтрээгүй, бүх хэрэглэгч (тэмцээний баг/тоглогчийн жагсаалт) | `id`, `name` (эсвэл товчилсон нэр), `gender`, `club` (нэр), `avatarUrl` | `email`, `phone`, `username`, `birthDate`, `role`, `isActive`, `licenseNo`, `lastLoginAt` |
| `PrivateProfileDto` | Зөвхөн **өөрөө** (`/me`) | Public + `email`, `phone`, `birthDate`, `licenseNo`, мэдэгдлийн тохиргоо | `password*`, токен |
| `AdminUserDto` | ADMIN | Private + `role`, `isActive`, `createdAt`, `lastLoginAt` | `password*`, токен |
| `RefereePublicDto` / `RefereeAdminDto` | Бүх / ADMIN | Public: нэр, түвшин; Admin: `licenseNo`, `region`, `rating` | `password*` |

- Entity→DTO хөрвүүлэлт нь `select` allowlist + `ClassSerializerInterceptor` (`@Exclude` default-deny, `@Expose` явуулах) — шинэ талбар нэмэгдэхэд **автоматаар ил болохгүй**.
- e2e: (а) бүх response-д `password`/`tokenHash` түлхүүр рекурсивээр **байхгүй**; (б) anon/USER хэрэглэгч бусдын `email/phone/birthDate`-ийг **харахгүй**; (в) `/me` нь зөвхөн өөрийнхөө private талбарыг буцаана; (г) шинэ талбарыг entity-д нэмж DTO-д нэмэхгүй бол ил гарахгүйг шалгах (regression).
- Статистик/чансаа/standings/live response нь **Public DTO**-г л ашиглана.

---

## 7. Database өргөтгөлийн санал (зөвшөөрөл шаардлагатай)

> ⛔ **Энэ хэсэг нь санал. Schema/migration одоо ӨӨРЧЛӨГДӨӨГҮЙ.** Migration бүрийг **тусад нь, тайлбар + SQL урьдчилан харуулсны дараа** таны зөвшөөрлөөр ажиллуулна.

### 7.1 Migration-ийн дүрэм (Phase 1-ээс)
1. **Expand → Backfill → Contract**: эхлээд нэмэх (nullable/default-тэй), дараа нь өгөгдөл шилжүүлэх, хамгийн сүүлд хуучныг хасах. M3a-ийн эдгээр гурван шат **тус бүр тусдаа migration ба тусдаа GM** байна.
2. Эхлээд **dev DB / түр (shadow) DB**; бодит өгөгдөлтэй DB-д ажиллуулахаас өмнө **бүрэн backup** (`pg_dump`) + сэргээх шалгалт.
3. `prisma migrate dev` (dev), `prisma migrate deploy` (prod). **`db push`, `migrate reset` хэзээ ч бодит DB-д хэрэглэхгүй.**
4. Migration SQL-г гараар хянаж (`--create-only`), өгөгдөл устгах/төрөл өөрчлөх мөр байвал тусад нь батлуулна. Migration бүрийн өмнө backup/restore баталгаажуулалт, rollback/recovery plan болон GM зөвшөөрөл тус тусдаа байна.
5. Тест DB (`DATABASE_URL_TEST`) нь dev DB-ээс **тусдаа**.
6. Одоогийн migration `20261029090409_init`-ийг **өөрчлөхгүй** (зөвхөн шинээр нэмнэ).

### 7.2 Санал болгож буй өөрчлөлтүүд

| Migration | Агуулга | Яагаад | Эрсдэл / нийцэл | Phase |
|---|---|---|---|---|
| **M0 (жижиг)** | `TeamMember @@unique([teamId,userId])`, `TeamMember @@index([userId])` (статистик); `Match` дээр индексүүд `(tournamentId,stage)`, `(startTime)`; `Match.winnerId` → FK `Team` (SET NULL). **`Match.status` дээр индекс энд ҮГҮЙ** — хуучин String багана M3a-д орлогдох тул статусын индексийг M3a-3 (contract)-д шинэ баганад нэмнэ | Давхар гишүүн, статистикийн гүйцэтгэл, бүрэн бүтэн байдал | Одоо байгаа давхардал/хүчингүй `winnerId` байвал амжилтгүй → урьдчилан шалгах SQL. Хамаарал: **байхгүй** (init-ээс) | 1 |
| **M1 Auth/Users** | `User`: `+avatarUrl?`, `+isActive Boolean @default(true)`, `+updatedAt`, `+lastLoginAt?`, шаардлагын тулгалтаар `+phone?` контакт талбар санал болгоно. Шинэ: `RefreshToken(id,userId,tokenHash,expiresAt,revokedAt?,userAgent?,createdAt)`, `PasswordResetToken(id,userId,otpHash,expiresAt,usedAt?,attemptCount,resend metadata)`. Одоо байгаа `name`-ийг first/last болгон салгах эсэхийг schema review-оор шийдэж, талбар устгах/нэр солихыг зөвшөөрөлгүй хийхгүй | Email+password, refresh token, email OTP recovery, deactivate. Phone нь login identifier/SMS OTP биш; Public register зөвхөн `USER` үүсгэнэ | Phone хадгалах, first/last name mapping, public/private талбарын шийдвэр тухайн migration-ийн GM-ээс өмнө батлагдана; OTP-ийн expiry/attempt policy Q25 OPEN | 1 |
| **M2a Athlete/Club** | `Club(id,name unique,city?,logoUrl?)`; `AthleteProfile(userId unique,clubId?,birthDate?,gender?,dominantHand?,licenseNo? unique,bio?)`. **`RankingEntry` ЭНД БАЙХГҮЙ** (M2R-д шилжсэн) | Профайл, клуб, Athlete бүртгэлийн төрсөн огноо/хүйс/клубийн талбар | Шаардлагад байх first/last name, phone-ийн эзэмшигч талбар ба existing `User.name`-тай нийцлийг schema review-оор шийдэж, GM-тэй төлөвлөнө; талбарын утга/validation-ийг таамгаар сонгохгүй; `RankingEntry` үүсгэхгүй | 1 |
| **M2R Чансаа (ирээдүйн, MVP-ээс гадуур)** | **Одоогийн M0–M7 graph-д байхгүй.** `RankingEntry`, ranking service/API/UI-ийн schema дараа нь тусдаа requirement, томьёо, dependency-ээр шинээр төлөвлөгдөнө. | MVP-д ranking байхгүй | Томьёо батлагдаагүй; M2R/GM-M2R үүсгэхгүй. Энэ шийдвэр Phase 5 статистикийг блоклохгүй | Future |
| **M3a Tournament/Match өргөтгөл** | `Tournament`: `+location?`, `+description/guideline?`, `+registrationDeadline?`, `+registrationFee?`, `+organizer/contact fields?`, `+bannerUrl?`, `+ruleConfig Json?` (§9), `+createdById?`. `TournamentRegistration(id,tournamentId,userId?,teamId?,status[PENDING/APPROVED/REJECTED/WITHDRAWN],feeStatus? [ADMIN-set],createdAt)`; uniqueness/index-ийн талбар эцэслээгүй, Q31 OPEN шийдэгдэхээс өмнө `@@unique` constraint зохиохгүй. Payment gateway оролцохгүй. Хосын invitation relation/table шаардлагатай бол энэ migration-д санал болгох ч fields/lifecycle-ийг Q1-ийн OPEN gap шийдэгдтэл эцэслэхгүй. `Court(id,tournamentId,number,name?,isActive) @@unique([tournamentId,number])`. `Match` (**live-биш** талбарууд): `+round Int?`, `+matchNumber Int?`, `+groupName String?`, `+startedAt?`, `+endedAt?`, `+updatedAt`, `+version Int @default(0)` (CAS concurrency revision; event sequence-ээс тусдаа), `+verifiedAt?`, `+verifiedById?`, `+finishedById?`, `+outcomeReason String?` (walkover/retire/DQ шалтгаан), **bracket холбоос:** `+nextMatchId String?` (self-FK), `+nextMatchSlot[TEAM1/TEAM2]?`, `+bracketPosition Int?`, `+isBye Boolean @default(false)`. **`MatchStatus` enum — БҮХ төлөвийг нэг дор тодорхойлно** (дараа нь enum-д утга нэмэхээс зайлсхийх): `SCHEDULED, IN_PROGRESS, AWAITING_VERIFICATION, COMPLETED, CANCELLED, WALKOVER, RETIRED, DISQUALIFIED`. **Гурван тусдаа алхам (тус бүр тусдаа GM):** **M3a-1 expand** (шинэ `statusV2` багана + бусад бүх nullable/default баганууд, хүснэгтүүд, enum — хуучин `status` хэвээр), **M3a-2 backfill** (`PENDING→SCHEDULED`, `ONGOING→IN_PROGRESS`, `FINISHED/COMPLETED→COMPLETED`; өгөгдөл шилжүүлэх), **M3a-3 contract** (код `statusV2` уншиж байгааг баталсны дараа хуучин `status`-ыг хасах/нэр солих + статусын индекс `(tournamentId,statusV2)` нэмэх). Дэлгэрэнгүй §7.5. `Tournament.status`, `Match.stage` мөн enum болгох (сонголт, тусдаа GM) | Тэмцээний дэлгэрэнгүй/хураамжийн мэдээлэл, бүртгэл, court, status, admin result, verification, bracket (C14) | 🟠 Хамгийн эрсдэлтэй: төрөл өөрчлөлт + backfill. Хос invitation болон төлбөрийн `feeStatus` нь schema review, migration-ийн GM-д тусдаа ил тод орно; payment gateway нэмэхгүй. Гурван шат тусдаа; хуучин `scoreHistory`, `gamesWonTeam1/2` хэвээр | 1 |
| **M3b (багийн tie; зөвшөөрөлгүй)** | `TeamEncounter(id,tournamentId,categoryId,team1Id,team2Id,status,winnerTeamId?)`; 3 ordered child `Match`-ийг холбох `EncounterRubber(encounterId,matchId,order[1..3],discipline)`; order бүр давтагдашгүй. `categoryId` нь §7.2-ийн `TournamentCategory`-г FK-ээр заана; `Match.categoryId` болон parent-ийн ангилал ижил байх consistency-г backend/DB түвшинд шалгана. Эрэгтэй: эрэгтэй хос → эрэгтэй ганцаарчилсан → эрэгтэй хос; эмэгтэй: эмэгтэй хос → эмэгтэй ганцаарчилсан → эмэгтэй хос; холимог: эрэгтэй хос → эмэгтэй хос → холимог хос. Эхэлж 2 match хожсон тал tie-г авна; үлдсэн child match зогсож/тоглоогүй байж болно. | Одоогийн ганц `Match`-ийн загвараас багийн tie-г салгах | M-3 format болон M-12 олон ангиллын шийдвэр гарсан боловч **багийн бүтэн урсгал MVP-д орох эсэх Q24 OPEN**. Q24-ийн "тийм" хариу, GM-M3b болон Phase-ийн G1-гүйгээр хэрэгжүүлэхгүй. `*_TEAM`-ийг дэмжээгүй үед 422 буцаана | Q24, тусдаа GM |
| **M4 Live scoring (Phase 6 орох үед, GM-M4)** | `MatchEvent(id,matchId,seq,clientEventId,payloadHash,clientSequence,previousClientEventId,expectedVersion,deviceId,clientCreatedAt,type,payload,createdById,createdAt,undoOfEventId?,source,reason)`; unique `(matchId,seq)` ба `(matchId,clientEventId)`. MVP event types: `MATCH_START, GAME_RESULT` (зөвхөн 6A), `POINT` (зөвхөн GV-ийн дараах 6B), `UNDO, MATCH_FINISH, MATCH_VERIFY, MATCH_REJECT, CORRECTION, INCIDENT_REPORT`. Referee finish confirmation нь result-ийг шууд VERIFIED болгоно; `MATCH_VERIFY/REJECT` нь ADMIN correction proposal-ийн аудит/шийдвэрт ашиглагдаж болохоос referee result-д ADMIN дахин баталгаа шаардахгүй. 6B-д game completion ба game/match score нь `POINT`-ийн deterministic ScoringEngine projection; гараар `GAME_RESULT` event үүсгэхгүй. `INCIDENT_REPORT` нь Protest биш, зөвхөн ADMIN-д эрхтэй харагдана. `Match` дээр `lastEventSeq`, `liveState`, `ruleConfigSnapshot` (үүнд D33 `bestOfGames`), `ruleConfigVersion`, `activeScorerId`, `scorerDeviceId`, `scorerLeaseUntil`; `Match.version` нь event sequence-ээс тусдаа CAS revision. Event immutable; `ON DELETE RESTRICT` | 6A manual game result/confirmation/undo/offline; GV-ийн дараах 6B point input ба engine-derived дүн | Schema санал; зөвхөн Phase 6 G1, GM-M4-ийн дараа. D40 legacy status-уудыг хасахгүй. Timeout/warning/fault/let, WebSocket MVP-д орохгүй; DB guard backend transaction/CAS ба test давхаргатай (§7.6) | 6 (орох үед) |
| **M5 Referee** | `RefereeProfile(userId unique,licenseNo?,level?,region?,rating?)`; `RefereeAssignment(id,matchId,refereeId,role[MAIN/LINE/ASSISTANT],status[REQUESTED/ASSIGNED/DECLINED/COMPLETED],assignedById?,claimedAt?)`; `Match.mainRefereeId?`. D34 self-claim нь atomic assignment үүсгэнэ; DB partial unique болон backend transaction нэг match-д ганц идэвхтэй referee owner байхыг хамгаална. MVP-д зөвхөн нэг `MAIN` referee match-ийн owner/scorer; нэмэлт `LINE/ASSISTANT` assignment урсгал идэвхжихгүй. | Шүүгч өөрөө тоглолт сонгох, optional ADMIN assignment, scorer-ийн эрх | M5 нь `User` ба `Match`-д FK; M1, M3a-1-ийн дараа. Q22 self-claim шийдвэрлэгдсэн; лиценз/eligibility OPEN (Q28). | 1 / 4 |
| **M6a Audit** | `AuditLog(id,actorId?,action,entity,entityId,before Json?,after Json?,ip?,createdAt)` | Аудит (S2 role өөрчлөлт, admin засвар) | Нэмэлт; өсөлт → индекс/хадгалах хугацаа | 1 |
| **M6b Protests/Protocol (v2: Phase 7 орох үед)** | `Protest(id,matchId,filedById,type,description,status[OPEN/REVIEW/ACCEPTED/REJECTED],resolution?,resolvedById?,createdAt,resolvedAt?)`; `MatchProtocol(id,matchId unique,data Json,finalizedAt?,finalizedById?)` | Гомдол, протокол (M-6 журам батлагдсаны дараа) | Нэмэлт; M-6 тодорхойгүй тул хойшлуулсан | 7 (орох үед) |
| **M7 Notifications (Phase 7 орох үед; MVP = in-app polling)** | `Notification(id,userId,type,title,body,data Json?,readAt?,createdAt)`; `NotificationPreference(userId,…)`. **`DeviceToken` (push) эхний хувилбарт ОРОХГҮЙ** — push шаардлагатай бол Q12-ын хариу, шинэ санал, тусдаа GM-ийн зөвшөөрөл авна | Мэдэгдэл (M-8) | Нэмэлт; `User`-ээс л хамаарна | 7 (орох үед) |
| **Seed (migration биш)** | Анхны ADMIN (env-ээс), dev-д жишээ өгөгдөл | X6 | DB-д бичнэ → тусад нь зөвшөөрөл; prod-д жишээ өгөгдөл ОРУУЛАХГҮЙ | 1 |

**`TournamentCategory` schema санал (Q9 шийдвэрийг хэрэгжүүлэх загвар; schema баталгаа биш):**
- `TournamentCategory(id, tournamentId FK -> Tournament.id, name, createdAt)`, `@@unique([tournamentId, name])`; нэг `Tournament` олон category эзэмшинэ. Нэрээс гадуурх ангиллын код/дүрэм/төлбөрийн тусгай талбар шаардлагатай эсэх одоогоор саналд ороогүй.
- `TournamentRegistration.categoryId` нь шинэ бүртгэлд заавал байх FK → `TournamentCategory.id`; нэг бүртгэл нэг category-д хамаарна. `tournamentId`-тай category-ийн tournament таарахыг backend/DB consistency шалгалтаар батална.
- `Match.categoryId` FK → `TournamentCategory.id`; шинээр үүсэх match-д заавал, хуучин мөрүүдийн холбоосыг migration backfill/review-ээр тогтоох хүртэл nullable саналтай. `Match.tournamentId` ба category-ийн `tournamentId` таарах ёстой.
- Q24 тусдаа OPEN хэвээр. Зөвхөн Q24=YES, тусдаа G1 болон GM-M3b-ийн дараа `TeamEncounter.categoryId` мөн энэ model-ийг FK-ээр заана; `TeamEncounter`, `EncounterRubber`-ийн workflow-г энэ санал идэвхжүүлэхгүй. TournamentCategory ба FK өргөтгөлийг M3a schema review-д оруулж, хэрэгжүүлэхийн өмнө тусдаа GM-ээр зөвшөөрнө.

**Fee schema-ийн тодруулга:** M3a мөрөнд дурдсан `registrationFee?` болон `TournamentRegistration.feeStatus?` нь зөвхөн schema candidate. Fee харуулах, ADMIN гар төлөлтийн тэмдэглэгээ, онлайн төлбөрийн gateway нь тусдаа scope; Q1 шийдвэргүй тул fee field/API/UI болон төлөлтийн төлөвийг MVP2-д идэвхжүүлэхгүй. Онлайн gateway нь MVP-д ороогүй. GM-ээс өмнө fee талбарын хэрэглээ зөвшөөрөгдөөгүй хэвээр.

**v5.5 schema нэмэлт/засвар (санал; зөвшөөрөгдсөн schema биш):**
- `Match.bestOfGames` (`3|5|7|9`) нь match бүрт заавал сонгох D33 format; ялалтын босго нь `ceil(bestOfGames/2)` буюу 2/3/4/5 game. `Tournament.maxGames` нь шинэ match-ийн authority биш. Хуучин match-д ямар format өгөхийг өгөгдлөөс таамаглахгүй; mapping-гүй match-ийг тоглуулах/үр дүн гаргахын өмнө шийдвэрлэнэ.
- M3a мөрөнд байгаа `outcomeReason?` нь зөвхөн legacy record-ийг хадгалах/тайлбарлах хэрэгцээ батлагдсан тохиолдолд schema review хийх candidate; D40-өөр шинэ referee result-д WO/RET/DQ сонголт үүсгэхгүй. Хэрэв legacy уншилтад шаардлагагүй бол шинэ field санал болгож үлдээхгүй; хуучин enum/data-г устгах migration хийхгүй.
- `MatchResult`-ийг ADMIN Phase 3 хэрэглэх шаардлагатай тул хүснэгт, `Match.currentVerifiedResultId`, `bestOfGames` талбарыг M3a-1 expand-д (Phase 1) оруулах саналтай; үүнд тусдаа GM-M3a-1 шаардлагатай. M4 (Phase 6) нь event/live-scoring нэмэлт. `MatchResult(id,matchId,revision,source,status,gamesWonTeam1,gamesWonTeam2,bestOfGames,winnerId,submittedById,submittedAt,reason?,verifiedById?,verifiedAt?,supersedesResultId?,sourceEventSeq?)`; `@@unique([matchId,revision])` ба same-match FK target-д `@@unique([matchId,id])` саналтай. `(Match.id,Match.currentVerifiedResultId)` → `(MatchResult.matchId,MatchResult.id)` болон `(MatchResult.matchId,MatchResult.supersedesResultId)` → `(MatchResult.matchId,MatchResult.id)` composite FK нь result pointer/supersedes холбоог тухайн Match-д хязгаарлана. `currentVerifiedResultId` нь зөвхөн тухайн Match-ийн `VERIFIED` row-г заах invariant-тай; target status ба pointer шинэчлэлт нэг transaction-д байна. Status/pointer-ийн cross-row consistency-г DB trigger-аар баталгаажуулах эсвэл backend transaction-г цорын ганц writer болгох аль стратегийг сонгох нь schema review/GM хүртэл OPEN; revision өсөлтийг Match-ийн concurrency lock дотор сериалчилна. Legacy score/history-г verified row болгох mapping OPEN бөгөөд MatchEvent backfill хийхгүй (R17).
- `TournamentGroup(id,tournamentId,categoryId,name,displayOrder)` болон `GroupEntry(id,groupId,registrationId,position)` нь Admin-ийн гараар байгуулсан бүлэг/байрлалыг хадгалах санал. `Match.categoryId`, group relation, bracketPosition, `nextMatchId/nextMatchSlot`-ийн consistency, uniqueness, uneven group болон bye дүрмийг GM-ээс өмнө шийднэ. Энэ нь Q24-ийн TeamEncounter бүрэн workflow-г нээхгүй.
- `TournamentRegistration` дээр tournament-level athlete unique constraint тавихгүй. Athlete өөр өөр category-д оролцож болно; нэг category дахь давхардал, pair composition overlap-ийн uniqueness OPEN тул түүнд constraint сонгохгүй. Багийн eligibility/composition-ийг Admin-аар баталж оруулсан tournament guideline-тай тулган шалгана; дүрмийн бүтэц/талбарын загварыг schema review-оор тогтооно.
- `RefereeAssignment` нь match owner/scorer-ийн эх сурвалж. `Match.mainRefereeId` нь active MAIN assignment-тай таарах compatibility pointer; `Match.activeScorerId` нь lease эзэмшигч бөгөөд тухайн assignment-ийн referee-тэй тэнцүү байна. D34 self-claim нь atomic assignment+owner update; нэг match-д ганц active referee эзэмшигч гэсэн partial unique constraint ба backend transaction/race test-ийг M5/M4 review-д тусгана. Лиценз/зэрэглэл болон referee нэгэн зэрэг хэдэн match claim хийж болох шалгуур OPEN.
- M3a-ийн `status`/`statusV2` синхрончлолын шийдвэр dual-write/dual-read эсвэл түр write-freeze хоёр хувилбарын аль нэгийг migration implementation-оос өмнө сонгох OPEN gate хэвээр (§7.5); backup, unknown-status quarantine, compatibility validation хэвээр.
- D40-ийн `WALKOVER`, `RETIRED`, `DISQUALIFIED` enum утгуудыг хасах migration санал болгохгүй. Шинэ referee workflow тэдгээрийг үүсгэхгүй; хуучин мөрүүдийн lifecycle, display, reporting болон ирээдүйн enum cleanup шийдвэр OPEN.

### 7.3 Хэзээ юуг баталгаажуулах (migration бүрийн тусдаа зөвшөөрлийн хаалга)

> Доорх нэр бүр **санал**. Нэг ч migration **үүсгээгүй, ажиллуулаагүй**. Багц (GM) бүр **тусдаа зөвшөөрөлтэй** (§14.1); нэгийг олгосон нь бусдыг олгосонд тооцогдохгүй. Хамаарал, дараалал: §7.5.

| Багц (GM) | Агуулга | Хэзээ | Урьдчилсан нөхцөл |
|---|---|---|---|
| **GM-M0** | M0 (unique/индекс/FK) | Phase 1 | G1(Phase 1); давхардал/хүчингүй `winnerId` шалгах SQL |
| **GM-M1** | M1 (Auth/Users) | Phase 1 | G1(Phase 1); OTP provider/policy шийдэл баталгаажсан байх |
| **GM-M6a** | M6a (AuditLog) | Phase 1 | — |
| **GM-M2a** | M2a (Club, AthleteProfile) | Phase 1 | — |
| **GM-M3a-1** | M3a **expand** (`statusV2`, TournamentCategory/Group, D33 Match format, canonical MatchResult ба current pointer зэрэг Phase 3 хэрэглэх хүснэгт/баганууд; хуучин `status` хэвээр) | Phase 1 | backup; Q24-ийн TeamEncounter/M3b орохгүй; status synchronization strategy, uniqueness/FK/integrity proposal GM-ээс өмнө шийдэгдсэн байх |
| **GM-M3a-2** | M3a **backfill** (`status → statusV2` өгөгдөл шилжүүлэх) | Phase 1 | GM-M3a-1 ажилласан; backup; dry-run; unknown status quarantine; зөвхөн баталгаажсан mappings |
| **GM-M3a-3** | M3a **contract** (хуучин `status` хасах/нэр солих, статусын индекс) | Phase 1 | Код **зөвхөн** `statusV2`-ыг уншиж байгаа нь баталгаажсан; backfill шалгагдсан; backup |
| **GM-M5** | M5 (Referee assignment ба нэг match-н нэг active referee guard) | Phase 1 / 4 | M1, M3a-1; assignment/claim uniqueness болон `Match.mainRefereeId` integrity review; D34 claim workflow-н implementation нь Phase 4 G1 хүлээнэ; eligibility OPEN |
| **GM-M4** ⛔ | M4 (MatchEvent + liveState + CAS/lease/DB guard, §7.4, §7.6) | **Phase 6A орох үед** | **M3a-3 ба M5 ажилласан**; Phase 6-ын тусдаа G1 + GM-M4. 6B-ийн `POINT` код/API/UI нь тусдаа **GV** хүлээнэ |
| **GM-M6b** ⛔ | M6b (Protest, MatchProtocol) | MVP Phase 7-д байхгүй; дараагийн шатанд scope батлагдвал | Q21/M-6 шаардлага, тусдаа G1 болон тусгай GM |
| **GM-M7** ⛔ | M7 (in-app Notification; polling-only, **push-гүй**) | Phase 7 орох үед | Phase 7-ийн G1; MVP scope нь polling-only |
| **GM-M3b** ⛔ | M3b (TeamEncounter/ordered child match) | MVP-д багтсан тохиолдолд Phase 3/6-ын өмнө | M-3 болон M-12 форматын шийдвэрүүд туссан; **Q24=YES**, M1/M2a/M3a-3, тусдаа G1; M4 event/advancement загвартай нийцүүлэх шалгалт |

- **M0, M1, M6a, M2a, M5** — тусдаа migration/GM; зөвхөн батлагдсан dependency дарааллаар.
- **M3a** — гурван шат тусдаа GM, backup-тай; contract нь *буцаах боломжгүй* (хуучин багана хасах) тул хамгийн сүүлд.
- **M2R/RankingEntry нь MVP migration биш.** Future ranking шаардлага, томьёо батлагдсаны дараа шинээр төлөвлөнө.
- **Seed/bootstrap (GS)** — migration-аас тусдаа зөвшөөрөл; production bootstrap ажиллуулахад ч GS шаардлагатай.

### 7.4 Phase 6-д шаардагдах бүтэц M3/M4-д бүрэн байгаа эсэхийн шалгалт (gap analysis)

v1-ийн `M3` (`version`, `liveState`, `verifiedAt/By`) ба `M4` (`MatchEvent` үндсэн талбарууд) нь Phase 6-ийн **offline/concurrency/bracket** хэрэгцээг **бүрэн хангахгүй** байсан. Доорх нь илэрсэн зөрүү ба санал болгож буй нэмэлт (**санал; зөвшөөрөлгүйгээр migration үүсгэхгүй**). Мөр бүрийн ID нь **GAP-n** (зөвшөөрлийн хаалгын `G0/G1`-тэй андуурахгүйн тулд):

| # | Phase 6-ийн хэрэгцээ | v1 төлөвлөгөөнд | Зөрүү | Санал болгож буй нэмэлт | Багц |
|---|---|---|---|---|---|
| GAP-1 | Event log-ийн цөм (`id, matchId, seq, type, payload, createdBy, createdAt`) | ✔ | — | — | M4 |
| GAP-2 | **Idempotency**: `clientEventId` | `@unique`, nullable (глобал) | ⚠️ Глобал unique нь хэт хатуу/сул; payload өөр байвал илрүүлэх арга байхгүй | `@@unique([matchId, clientEventId])`, NOT NULL (client-origin), `payloadHash` | M4 |
| GAP-3 | **Optimistic lock** (`version`) | `Match.version` (M3) | ⚠️ Phase 3 admin засварт ч хэрэгтэй | `Match.version`-г **M3a**-д concurrency revision болгон ашиглаж, M4-д `lastEventSeq`-ийг тусад нь хадгална; admin өөрчлөлт version-ийг өсгөж болох ч event seq-ийг өөрчлөхгүй | M3a / M4 |
| GAP-4 | **Нэг идэвхтэй оноо бүртгэгч (scorer lease)** | ❌ | 🔴 Байхгүй — хоёр төхөөрөмж зэрэг бичиж болно | `Match.activeScorerId`, `scorerDeviceId`, `scorerLeaseUntil` + CHECK + атомар `UPDATE … WHERE` (§7.6) | M4 |
| GAP-5 | **Offline-ийн ул мөр ба дараалал** | ❌ | 🔴 Нэг суурь хувилбар хангалтгүй; event бүрийн хамаарал алдагдана | `deviceId`, `clientCreatedAt`, event бүрийн `expectedVersion`, `clientSequence`, `previousClientEventId`, server `seq` | M4 |
| GAP-6 | **Undo холбоос** | зөвхөн `UNDO` төрөл | ⚠️ Аль event/үр нөлөөг буцаасныг мэдэхгүй | Immutable compensation event + `undoOfEventId`; өмнөх event устгахгүй | M4 |
| GAP-7 | **ADMIN засвар + шалтгаан** | `CORRECTION` төрөл | ⚠️ Хэн/яагаад | `source[REFEREE/ADMIN]`, `reason`; бас `AuditLog` (M6a) | M4 |
| GAP-8 | **MVP event төрлүүд** | POINT, GAME_START/END, … | ⚠️ Match start/game result/undo/finish/verify дутагдана | Зөвхөн MVP төрлүүдийг M4-д төлөвлөх; WARNING/TIMEOUT/FAULT/LET зэрэг хойшлогдсон үйл явдлыг одоо enum/engine-д нэмэхгүй | M4 |
| GAP-9 | **`liveState` Json** | M3-д | ⚠️ M3-д байх шаардлагагүй (event-тэй салшгүй); бүтэц тодорхойгүй | M4-д шилжүүлж, §9.3-д бүтцийг тодорхойлсон | M4 |
| GAP-10 | **Дүрмийн snapshot** (тоглолт эхлэхэд хөлдөөх) | `Tournament.ruleConfig` л | 🔴 Тэмцээний дүрэм дунд нь өөрчлөгдвөл явагдаж буй тоглолтод нөлөөлнө | `Match.ruleConfigSnapshot`, `ruleConfigVersion` | M4 |
| GAP-11 | **Score projection** | ❌ | ⚠️ Live score болон нийт game статистикт нэгтгэсэн төлөв хэрэгтэй | `liveState` дотор game results/point score; 6A-д referee game winner оруулж, систем зөвхөн тоо/difference-г нэгтгэнэ; 6B-ийн point score зөвхөн GV-ийн дараа | M4 |
| GAP-12 | **Bracket advancement** | код `createdAt` индексээр | 🔴 Bye/дахин үүсгэлт/дарааллын алдаанд эмзэг (C14) | `nextMatchId`, `nextMatchSlot`, `bracketPosition`, `isBye` | **M3a** |
| GAP-13 | **Төлөвийн бүрэн enum** | `statusV2` (утга бүрэн жагсаагаагүй) | ⚠️ Дараа нь утга нэмэхэд enum migration | Бүх 8 төлөв M3a-д | M3a |
| GAP-14 | **Walkover/retire/DQ** | төлөв ба Q байхгүй | ⚠️ Шалтгаан хадгалах газар | `Match.outcomeReason`; албан оноо `gamesWonTeam1/2` (admin заавал оруулна — T8) | M3a |
| GAP-15 | **Finish/verify хэн** | `verifiedBy` | ⚠️ `finishedById` дутуу | `finishedById` | M3a |
| GAP-16 | **Статистик (athlete→match)** | — | ✔ `TeamMember @@unique` (M0) + `Team→Match` ба `winnerId` FK (M0) хангалттай; нэмэлт хүснэгт **хэрэггүй** | — | M0 |
| GAP-17 | **Индекс** | `Match(tournamentId,status)`… (M0) | ⚠️ Статистикийн `TeamMember(userId)`; хуучин `status` дээрх индекс нь contract-д хасагдана | `TeamMember @@index([userId])` (M0); статусын индекс M3a-3-д | M0 / M3a |
| GAP-18 | **Нэг идэвхтэй MAIN оноо бүртгэгч (томилгоо)** | ❌ | 🔴 `RefereeAssignment @@unique([matchId,refereeId,role])` нь нэг тоглолтод хоёр MAIN-г зөвшөөрнө | Partial unique index `(matchId) WHERE role='MAIN' AND status='ASSIGNED'`; `REQUESTED` нь оноо бичих эрх олгохгүй | M5 |
| GAP-19 | **Event өөрчлөгдөхгүй/устахгүй** | backend-ийн дүрэм л | ⚠️ DB-д хамгаалалт байхгүй; мөн `Tournament`/`Match` `ON DELETE CASCADE` нь event-ийг устгана | `MatchEvent`-д UPDATE/DELETE хориглосон trigger; `MatchEvent.matchId` FK `RESTRICT`; тэмцээний хатуу устгал event байвал хориотой (soft delete) | M4 |
| GAP-20 | **Event + `liveState` + `version` нэг transaction** | ❌ | ⚠️ Хэсэгчилсэн бичилт (event байгаа ч `liveState` хуучин) | Backend transaction-д event, CAS version, `lastEventSeq`, `liveState`, Match status/winner-г atomically шинэчилнэ; DB guard дангаараа хангалтгүй (§9.3, §7.6) | M4 (код) |
| GAP-21 | **Finish/verify/bracket effect ба Undo** | ❌ | ⚠️ Event ба advancement салангид бол буцаалт хэсэгчлэн үлдэж болно | Verification + bracket advancement нэг transaction/CAS; Undo compensation event болон downstream bracket reversal хамт амжилттай болох, үгүй бол бүхэлд нь rollback/block | M4 (код) |

**Дүгнэлт:** Phase 6-ийн шаардлагатай бүтэц M3a/M4/M5-д тус тус тодорхойлогдсон: M3a нь match status, optimistic-lock `version`, bracket холбоос; M5 нь нэг MAIN scorer томилгоо; M4 нь immutable `MatchEvent`, per-event client/server sequence холбоос, `liveState`, scorer lease, idempotency ба DB guards. Event ба state-ийн атомик шинэчлэлт, undo, verify/advancement нь backend transaction-д хийгдэнэ. **Энэ нь schema/migration санал; одоогоор schema, migration-д өөрчлөлт ороогүй.**

### 7.5 Migration dependency graph (M0–M7)

**Dependency graph — хатуу dependency-г `→`, санал болгосон serial хийх дарааллыг `┄`-ээр тэмдэглэв. Migration бүр тусдаа GM зөвшөөрөлтэй; зөвшөөрөлгүйгээр үүсгэх/ажиллуулахгүй.**

```text
init (User, Tournament, Team, TeamMember, Match)
 ├── M0
 ├── M1 ──► M6a
 │    ├──► M2a
 │    └──► M3a-1 ──► M3a-2 ──► M3a-3
 │                  │                │
 │                  └──► M5 ◄────────┘ (M5-ийн хатуу Match/User FK dependency нь M3a-1;
 │                                       M3a-3-аас хойш ажиллуулах нь serial зөвлөмж)
 │                              M3a-3 ──► M4 ◄── M5
 │                              M3a-3 ──► M6b ◄── M6a
 ├── M1 ──► M7
 └── M3a-3 + M1 + M2a ──► M3b [зөвхөн Q24=YES, тусдаа GM]
```

M0, M1, M2a, M6a нь M3a-аас schema түвшинд хамаарахгүй; `Tournament.createdById` зэрэг user FK нэмэгдэх тул M3a-1 нь M1-ийн дараа. **M2R/RankingEntry нь M0–M7 dependency graph-д байхгүй, M3b-ийн MVP scope ч OPEN.**

**M3, M4, M5-ийн dependency:**

| Хос | Шийдвэрлэсэн dependency | Тайлбар |
|---|---|---|
| M3a-1 → M3a-2 → M3a-3 | Хатуу, дараалсан | Expand-ийн дараа л backfill; backfill шалгагдаж, application шинэ багана уншдаг болсны дараа contract. |
| M3a-1 → M5 | Хатуу | `RefereeAssignment` нь `Match` ба `User`-д хамаарна. M3a-3-ын дараа M5-ыг ажиллуулах нь санал болгосон serial дараалал боловч schema dependency биш. |
| M3a-3 → M4 | Хатуу | Final `MatchStatus`, CAS `Match.version`, bracket link шаардана. |
| M5 → M4 | Хатуу | M4-ийн scorer lease нь ганц MAIN scorer томилгоо/эрхийн баталгаанд тулгуурлана. |
| M4 ↔ M3b | Шууд schema dependency байхгүй | M3b child match-уудыг `Match` мөрөөр холбох төлөвтэй тул M4-ийн scoring event тэдгээр match-д үйлчилнэ. Хэрэв Q24=YES бол M3b-ийн яг schema-г GM-M3b-ийн өмнө M4 payload/advancement-тай хамт шалгана; хоёр migration-ийг нэг зөвшөөрөлд нэгтгэхгүй. |

**Нэг хөгжүүлэгчийн санал болгосон дараалал:** M0, M1 → M6a, M2a → M3a-1 → M3a-2 → app compatibility deploy/шалгалт → M3a-3 → M5 → (Phase 6-ын өмнө) M4 → (Q24=YES бол) M3b тусдаа төлөвлөгөө/GM. M6b, M7 нь Phase 7-д тус бүрдээ; M2R байхгүй. Дараалал нь зөвшөөрөл биш.

**M3a expand / backfill / contract тус тусдаа:**

| Шат | Агуулга | Unknown status-ийн хамгаалалт | GM |
|---|---|---|---|
| Expand | `statusV2`, бүх nullable/default талбар ба enum; хуучин `status`-ыг хадгална. Хоёр баганыг зэрэг өөрчлөх үед sync хийх арга урьдчилан сонгогдоогүй | Өгөгдлийг хөрвүүлэхгүй, хасахгүй; status synchronization-ийн сонголт батлагдах хүртэл backfill эхлүүлэхгүй | GM-M3a-1 |
| Backfill | Урьдчилан зөвшөөрсөн зөвхөн тодорхой утгуудыг `statusV2` руу зураглаж, row-count/утгыг тулгана. Хуучин `status`/шинэ `statusV2`-ийн synchronization strategy урьдчилан сонгогдсон байна | Танигдаагүй status илэрвэл backfill болон дараагийн алхам **зогсоно**. Түүхий утга, row ID-г quarantine-д хадгална; ADMIN/эрх бүхий хүн утга бүрийн mapping-ийг шийдэж баталгаажуулсны дараа л backfill-ийг үргэлжлүүлнэ. `0`/default болгон хувиргах, таамаг mapping хийхгүй | GM-M3a-2 |
| Contract | Сонгосон compatibility strategy-г validation-аар баталж, код `statusV2`-ыг уншиж байгааг нотолсны дараа хуучин багана/индексийг хасах | Quarantine-д үлдсэн мөр байвал contract хийхгүй; хуучин/шинэ баганын зөрүү байвал мөн зогсоно | GM-M3a-3 |

**Status synchronization — хэрэгжүүлэхийн өмнө шийдэх OPEN сонголт (шийдвэр гэж таамаглаагүй):**
1. **Dual-write/dual-read:** rollout-ийн хугацаанд хуучин ба шинэ баганад нийцтэй бичих/унших; mapping ба зөрүү шалгалттай.
2. **Түр write-freeze:** M3a-2 backfill болон compatibility validation дуусах хүртэл status өөрчилдөг үйлдлийг түр зогсоох.

Expand үед хуучин application `status`-ийг үргэлжлүүлэн ашиглах эсэх, шинэ application `statusV2` руу бичихийг хэзээ эхлүүлэх нь сонгосон хувилбараас хамаарна. Dual-write/read сонговол хоёр талбарын утга нэг transaction-д нийцэж, dual-read-ийн зөрүү хэмжигдэнэ; write-freeze сонговол status өөрчлөх бүх endpoint/job-ийг backfill+validation дуусах хүртэл хаана. Contract нь бүх row-ийн mapping, хоёр талбарын нийцэл, кодын шинэ талбарын хэрэглээ баталгаажсаны дараа л хуучин баганыг хасна. Аль хувилбар сонгох, deployment дараалал, rollback/backup төлөвлөгөө, compatibility test, зөвшөөрөгдсөн status mapping батлагдахаас өмнө M3a-2 backfill эсвэл M3a-3 contract эхлэхгүй; M3a-1/2/3 тус бүр өөрийн GM-тэй хэвээр.

**RankingEntry хүлээх эсэх:** M-4 томьёо батлагдаагүй нь RankingEntry-ийн эцсийн загварыг одоо батлахгүй байх хангалттай шалтгаан. Илүү чухал нь ranking бүхэлдээ MVP-ээс хасагдсан тул M2R migration/API/UI төлөвлөх шаардлагагүй; Phase 5 statistics нь тусдаа `StatsService` ба баталгаажсан тоглолтын үр дүнгээр хэрэгжинэ.

### 7.6 DB-түвшний хамгаалалт (нэг оноо бүртгэгч, event-ийн бүрэн бүтэн байдал)

Эдгээр нь Prisma schema-аар илэрхийлэгдэхгүй хэсгийг migration-д гараар бичсэн SQL (`--create-only`)-аар хамгаална — GM-д SQL-ийг урьдчилан харуулна; Prisma drift-ийг shadow DB дээр шалгана. **Trigger нь нэг хамгаалалтын давхарга төдий**: backend transaction/CAS, unique/FK/CHECK constraint, migration review, integration test, backup/restore шалгалтыг хамтад нь хэрэглэнэ.

| Хамгаалалт | Механизм | Багц |
|---|---|---|
| Нэг тоглолтод нэг идэвхтэй scorekeeper assignment | `RefereeAssignment` partial unique index нь `role='MAIN' AND status='ASSIGNED'` нөхцөлд нэг match-д ганц мөр зөвшөөрнө; claim/takeover backend transaction-д давхар шалгана | M5 |
| Нэг тоглолтод нэг идэвхтэй scorer lease | Нэг `Match.activeScorerId` + атомар CAS lease update, хугацаа/төхөөрөмжтэй; `CHECK`-ээр owner ба expiry-ийн хослолыг хамгаална. Admin takeover хуучин lease-ийг шууд хүчингүй болгож, reason ба хуучин/шинэ owner-ийг audit-д бичнэ | M4 |
| Давхар seq/давхар event үгүй | `@@unique([matchId,seq])`; `@@unique([matchId,clientEventId])`; ижил key + ижил payload retry-г өмнөх хариугаар давтан өгнө, key өөр payload-тай бол татгалзана | M4 |
| Optimistic lock | `UPDATE Match SET version=version+1 … WHERE id=$match AND version=$expected` (CAS); 0 row = `VERSION_CONFLICT`; version нь `lastEventSeq`-ээс тусдаа | M3a/M4 |
| Event өөрчлөгдөхгүй/устахгүй | `BEFORE UPDATE OR DELETE ON "MatchEvent"` trigger → exception; FK `RESTRICT` | M4 |
| Event хүлээн авахдаа idempotency + lease шалгах | Auth/resource access → `clientEventId` ба payload hash idempotency lookup → хуучин ижил event бол өмнөх response → key reuse бол error → дараа нь lease/expectedVersion/CAS → event INSERT → projection update. Idempotency lookup нь retry-ийн lease шалгалтаас өмнө байна (§9.3) | Backend (код) |
| Event projection consistency | Event, `version`, `lastEventSeq`, `liveState`, match result/status болон verify/advancement effect нэг transaction; event write эсвэл projection алдахад бүгд rollback | Backend (код) |

**MAIN referee / scorer-ийн canonical холбоос (schema proposal):** `RefereeAssignment(matchId FK -> Match.id, refereeId FK -> User.id, role, status, ...)` нь тухайн match-д оноо бичих эрхтэй MAIN referee-г тогтоох authoritative assignment. `Match.mainRefereeId` (`User.id` FK; M5-д санал болгоно) нь одоогийн MAIN assignment-ийг хурдан унших compatibility pointer болохоос тусдаа эрхийн эх сурвалж биш; `status='ASSIGNED' AND role='MAIN'` assignment-ын `refereeId`-тэй ижил байх ёстой. `REQUESTED` нь оноо бичих эрх олгохгүй. `Match.activeScorerId` (`User.id` FK; M4-д санал болгоно) нь зөвхөн тухайн үед lease эзэмшиж байгаа scorer-ийг заана, assignment биш; бичих үйлдэл бүрт `activeScorerId = mainRefereeId = RefereeAssignment.refereeId`, assignment идэвхтэй MAIN байх, lease хүчинтэй байхыг backend transaction шалгана. ADMIN takeover нь lease-г шууд цуцалж болно; өөр хүнийг scorer болгох бол MAIN assignment ба `mainRefereeId`-г audit-тай нэг transaction-д сольж, зөвхөн дараа нь шинэ MAIN-д lease олгоно. Аль нэг холбоос зөрсөн/assignment байхгүй бол оноо бичилтийг хориглож `409 NOT_SCORER` буцаана. FK болон partial unique index нь хүчингүй User/Match холбоос, нэгээс олон идэвхтэй MAIN мөрийг хаана; cross-row consistency-г DB trigger/constraint боломж ба backend transaction test-ээр тусад нь батална. `mainRefereeId` болон `activeScorerId`-ийн яг DB constraint хэлбэр schema review-д үлдэж, M5/M4 тус тусын GM шаардлагатай.

---

## 8. API endpoint-ын төлөвлөгөө

Тэмдэглэгээ: **✔ одоо байгаа (хадгална)** · **⚠️ хариуны бүтэц өөрчлөгдөнө** · **🆕 шинэ** · Эрх: `A`=ADMIN, `R`=REFEREE, `U`=USER(тамирчин), `P`=нээлттэй (нэвтрээгүй).

### 8.1 Auth ба хэрэглэгч
| Endpoint | Эрх | Төлөв | Phase |
|---|---|---|---|
| `POST /auth/register` | P | ⚠️ email+password only; client role хүлээн авахгүй, үргэлж `USER` үүсгэнэ | 0/1 |
| `POST /auth/login` | P | ⚠️ `{accessToken,user:{id,name,email,role}}`; web refresh cookie, mobile refresh token body; `password`/hash гарахгүй | 1 |
| Web `POST /auth/refresh`, mobile `POST /auth/refresh` | P / auth | 🆕 Web cookie, mobile token body; нэг auth service | 1 |
| `POST /auth/forgot-password`, `POST /auth/verify-reset-otp`, `POST /auth/reset-password` | P | 🆕 OTP email; 6 оронтой, 5 минут, 3 удаагийн алдааны дараа түр түгжих, resend/rate-limit-ийн нэмэлт бодлого Q25 OPEN; OTP-г hash хадгалж, response-д буцаахгүй | 1 |
| `POST /auth/change-password` | auth | 🆕 | 1 |
| `GET/PATCH /me`, `POST /me/avatar` | auth | 🆕 | 1/5 |
| `GET /users` (хайлт, шүүлт), `GET /users/:id`, `POST /users`, `PATCH /users/:id`, `PATCH /users/:id/role`, `PATCH /users/:id/active` | A; REFEREE эрх батлахад Super Admin | 🆕; approval workflow-ийн нарийвчилсан API/эрхийн загвар OPEN | 1/3 |

### 8.2 Тэмцээн, баг, бүртгэл
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /tournaments` | A | ✔ (+ шинэ талбарууд) |
| `GET /tournaments` | P | ⚠️ `password` хасагдана; pagination/шүүлт; жагсаалтад бүх `matches` оруулахгүй (хэт том) |
| `GET /tournaments/:id` | P | ⚠️ олдохгүй бол 404; detail response-д guideline, location, organizer/contact орно. Fee amount OPEN; төлбөрийн private status-ийг public detail response-д гаргахгүй |
| `PATCH /tournaments/:id`, `DELETE /tournaments/:id` (soft) | A | 🆕 |
| `PATCH /tournaments/:id/status` | A | ✔ (400 алдаа зөв болно) |
| `POST /tournaments/:id/categories`, `GET /tournaments/:id/categories`, `PATCH /tournaments/:id/categories/:categoryId`, `DELETE /tournaments/:id/categories/:categoryId` (soft) | A / P(read) | 🆕 Q9: TournamentCategory; category ID-г registration/match дээр ашиглана. Delete нь холбоотой registration/match байгаа үед хориглогдоно |
| `POST /tournaments/:id/draw-groups` | A | Random draw тусдаа OPEN; D35 MVP mode-д автомат random draw ашиглахгүй, endpoint-ийг идэвхжүүлэхгүй |
| `POST /tournaments/:id/draw-groups/manual`, `POST /tournaments/:id/groups`, `PATCH /groups/:id/entries` | A | Admin бүлэг ба багийн байрлалыг гараар үүсгэнэ/онооно; qualifier count/pairing Q27 OPEN тул standings-to-bracket advancement түгжигдэнэ. 3/4 бүлгийн зураглал v5.5-аас өвлөгдсөн proposal; бусад тоо, unequal composition/bye OPEN |
| `POST /tournaments/:id/bracket/manual` | A | Admin bracket position болон Bye-г гараар заана; duplicate team, omitted team, өөртэйгөө тоглох pairing-ийг reject хийнэ. Зөвхөн шийдэгдсэн slot arrangement-аар bracket үүсгэнэ; бусад bye/slot rule тодорхойгүй бол block (M-16/Q29); random draw үгүй. |
| `POST /tournaments/:id/playoffs` | A | **Түгжээтэй / MVP-д идэвхгүй:** Q27 qualifier count чатны шууд нотолгоогоор баталгаажиж, pairing/edge case шийдэгдсэний дараа тусдаа шийдвэр ба G1/GM-ээр төлөвлөнө. 5+ group/bye/UNRESOLVED автоматаар таамаглахгүй |
| `GET /tournaments/:id/standings` | P | ⚠️ **бодит standings** (X10) |
| `GET /tournaments/:id/bracket` | P | 🆕 |
| `POST /tournaments/:id/registrations` (`categoryId` required), `GET …`, `PATCH …/:rid` (батлах/татгалзах) | U / A | 🆕 `categoryId` нь тухайн Tournament-ийн TournamentCategory-г заана |
| `PATCH /tournaments/:id/registrations/:rid/payment-status` | A | **Proposal:** гадаад сувгийн төлбөрийг Admin гараар батлах; төлбөр баталгаажаагүй registration draw-д орохгүй. Payment proof, allowed transitions, audit/correction нарийвчилсан дүрэм OPEN; gateway байхгүй |
| `POST /tournaments/:id/registrations/:rid/partner-invitation`, `POST /partner-invitations/:id/accept|decline` | U (inviter/invitee) / A | 🆕 MVP зорилт; invitation lifecycle, expiry, duplicate request ба withdrawal OPEN; schema/API contract Phase 1 review ба тусдаа GM-ээс өмнө эцэслэхгүй |
| `POST /teams`, `GET /teams/tournament/:id`, `POST /teams/:id/members`, `GET /teams/:id/members`, `PATCH /teams/:id/group` | A / P | ✔ (⚠️ `password` хасагдана) |
| `DELETE /teams/:id/members/:userId`, `PATCH/DELETE /teams/:id` | A | 🆕 |
| `GET/POST/PATCH /tournaments/:id/courts` | P / A | 🆕 |

### 8.3 Тоглолт, хуваарь, шүүгч
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /matches` (`categoryId`, `bestOfGames` required for new tournament matches) | A | ✔; D33 `bestOfGames ∈ {3,5,7,9}` нь тухайн match-ийн сонголт |
| `POST /tournaments/:id/matches/generate` (группын round-robin; `categoryId` ба match бүрийн `bestOfGames` required) | A | 🆕; `Tournament.maxGames`-аас match format автоматаар хуулбарлахгүй |
| `GET /matches/tournament/:id` | P | ✔ (pagination, шүүлт `status/stage/court/date`) |
| `GET /matches/:id` | P | 🆕 |
| `GET /matches?mine=true` | U,R | 🆕 |
| `GET /matches/available`, `POST /matches/:id/claim` | R | D34: Phase 4 G1/GM-M5-ийн дараа self-claim; нэг match-ийн concurrent claim-ээс зөвхөн нэг нь атомик амжилттай, бусад нь `409 ALREADY_CLAIMED`. Лиценз/зэрэглэлийн шалгуур OPEN; cancel/unclaim lifecycle OPEN |
| `PATCH /matches/:id/schedule` | A | ✔ (давхцал/талбарын зөрчил шалгалт) |
| `POST /matches/schedule/auto` (автомат хуваарь) | A | 🆕 (сонголт) |
| `PATCH /matches/:id/score` | A | Хуучин API-гийн backward-compatible adapter; canonical result use case-ийг дуудна, тусдаа business logic үгүй; referee scoring-д ашиглахгүй |
| `POST /matches/:id/referees`, `DELETE …/:refereeId` | A | 🆕 Phase 3: optional ADMIN assignment; D34-ийн дагуу referee-г заавал урьдчилж томилохгүй |
| `GET /referees`, `GET /referees/:id`, `PATCH /referees/:id` | A / R | 🆕 |

### 8.4 Live scoring, баталгаажуулалт

Тэмдэглэгээ: **6A** = game-түвшний бүртгэл (ScoringEngine-гүй), **6B** = point-түвшний (🔒 GV), **6C** = хойшлуулсан үйл явдал (§9.5). Scoring/finish/incident event command нь `expectedVersion` ба `clientEventId`-тай; ADMIN result verify/reject/correction нь versioned canonical result ба AuditLog-д атомик холбогдоно. Referee finish confirmation нь result-ийг шууд VERIFIED болгох бөгөөд ADMIN verify route дуудахгүй. `reopen` нь event биш, ADMIN-ийн шалтгаантай AuditLog үйлдэл. Lease acquire/renew/release нь тусдаа атомар lease/CAS шалгалттай (§9.3).

| Endpoint | Эрх | Төлөв / Phase |
|---|---|---|
| `POST /matches/:id/scorer-lease` (авах/сунгах), `DELETE …` (тавих) | R(томилогдсон), A(булаах+audit) | 🆕 6A |
| `POST /matches/:id/start` (`ruleConfigSnapshot` ба `bestOfGames` хөлдөөнө, lease шаардана) | R(assignment/claim owner), A | 🆕 6A |
| `POST /matches/:id/events` (нэг event) ба `POST /matches/:id/events:batch` (offline дараалал; зөвхөн шүүгч sync-ийг баталсны дараа; татгалзсан event дээр зогсоно, accepted prefix-ийг буцаана) | lease эзэмшигч R, A | 🆕 6A: `MATCH_START, GAME_RESULT, UNDO, MATCH_FINISH, MATCH_VERIFY, MATCH_REJECT, CORRECTION` · 6B: `POINT` (GV-ийн дараа л) |
| `POST /matches/:id/undo` (= `UNDO` event; `undoOfSeq`) | lease эзэмшигч R, A | 🆕 6A |
| `GET /matches/:id/live?sinceVersion=N` | P | 🆕 6A — polling: canonical live score, court/time, assigned referee name; server-side/service indicator зөвхөн баталгаажсан rule state байвал, эс бөгөөс нууж/unknown гэж үзнэ (Q1/T1–T8/E1/E3); өөрчлөлтгүй бол `304`/`{changed:false}`; WebSocket-д шилжихэд **ижил payload** (D7) |
| `GET /matches/:id/events?afterSeq=N` | A, lease эзэмшигч R (resync) / P(хязгаарлагдмал) | 🆕 6A (түүх, аудит, offline resync) |
| `POST /matches/:id/sync-check` (**read-only** — event бүрийн `clientEventId`, `expectedVersion`, `clientSequence`, predecessor-ийг server version/seq/lease-тэй тулгана; **юу ч бичихгүй**) | lease эзэмшигч R, A | 🆕 6A — хариу: `CLEAN` / `DUPLICATE_PREFIX` / `DIVERGED` / `LOCKED` / `LEASE_LOST` + тайлбар |
| `POST /matches/:id/finish` (`confirmResult=true` шаардлагатай) | lease эзэмшигч R | D37 prompt (“Та энэ тоглолтын үр дүнг баталгаажуулах уу?”)-оос баталсны дараа 6A result D33 game-count босгоор winner гарган шууд `VERIFIED`; ADMIN дахин батлахгүй. 6B result мөн referee confirmation-оор VERIFIED (GV-ийн дараа л) |
| `POST /matches/:id/verify` | A | Phase 3 ADMIN entry/correction-ийн `PENDING` proposal-д л хэрэглэнэ; referee finish confirmation-д хэрэглэхгүй |
| `POST /matches/:id/reject` (заавал `reason`) | A | Phase 3 ADMIN entry/correction proposal-г татгалзана; өмнөх verified pointer-ийг хэвээр хадгална |
| `POST /matches/:id/reopen` | A | 🆕 6A; MatchEvent биш, шалтгаантай AuditLog үйлдэл; өмнөх event устгахгүй |
| `PATCH /matches/:id/result` (result entry/correction proposal; `expectedVersion`, audit) | A | Phase 3: canonical MatchResult `PENDING`; winner D33-ын game count/formataас сервер тооцно; ADMIN verify/reject шаардлагатай |
| `POST /matches/:id/incident-report` (`description`) | lease эзэмшигч R | D37 prompt (“Энэ тоглолтод зөрчил гарсан уу?”)-оос тайлбар ADMIN-д хүргэх; Protest workflow биш. Confirmation-д саад болох эсэх OPEN |
| `GET /matches/:id/incident-reports` | A | Admin D37 incident report-ийг харах; Protest record болгож хувиргахгүй |
| `GET /matches/history?userId=…` | auth | 🆕 Phase 5 |
| `GET /referees/me/matches/history` | R | 🆕 Phase 4; зөвхөн тухайн шүүгчийн бодит assignment ба баталгаажсан result/protocol |

Алдааны код (clientEventId/version): `409 VERSION_CONFLICT` (одоогийн `liveState` буцаана), `409 NOT_SCORER` / `409 LEASE_EXPIRED`, `409 MATCH_LOCKED` (finish/verify-ийн дараа), `422 IDEMPOTENCY_KEY_REUSED` (ижил `clientEventId`, өөр payload), `422 RULE_CONFIG_INCOMPLETE` (6B-д `null` тохиргоотой), `422 TEAM_FORMAT_UNSUPPORTED` (`*_TEAM` — M-3/M-12 шийдэгдтэл), `200 {duplicate:true}` (ижил event давхар ирсэн).

> **Offline-ийн тэмдэглэл:** төхөөрөмжийн queue logout/restart-д хадгалагдана, үүсгэсэн user болон match-д холбогдсон байна; өөр account ашиглахгүй (§9.3). Сүлжээ сэргэсэн ч автоматаар илгээхгүй. Шүүгч `Sync` дарж, эхлээд sync-check-ийн server version/sequence үр дүнг харна. Зөрчилд автоматаар merge/replay/overwrite хийхгүй; гараар шийдвэрлэтэл queue-г хадгална. Онлайн горимд (queue хоосон) event бүр шууд илгээгдэнэ.

### 8.5 Гомдол, протокол, тайлан, мэдэгдэл, статистик
| Endpoint | Эрх | Төлөв |
|---|---|---|
| `POST /matches/:id/protests`, `GET /protests`, `GET /protests/:id`, `PATCH /protests/:id` (шийдвэр) | U,R / A | **DEFERRED** — MVP-д хэрэгжүүлэхгүй; дараагийн шатны Q21/M-6 шийдвэр, тусдаа G1/GM |
| `GET /matches/:id/protocol`, `POST …/finalize`, `GET …/pdf` | R,A / P | **OPEN / MVP-д оруулахгүй** — протоколын шаардлага ба тусгай зөвшөөрөл тодорхойгүй |
| `GET /reports/tournament/:id/results|medals|schedule|referees` (JSON, `?format=pdf|xlsx`), `GET /reports/tournament/:id/club-medals` | A | 🆕 Phase 7; club medal summary нь баталгаажсан placement-ээс, unresolved medal tie-г автомат шийдэхгүй |
| `GET /notifications`, `PATCH /notifications/:id/read`, `POST /notifications/read-all`, `DELETE /notifications/:id`, `GET/PATCH /notifications/preferences` | auth | 🆕 — in-app polling; хэрэглэгч зөвхөн өөрийн мэдэгдлийг устгана; device registration/push endpoint байхгүй |
| `GET /stats/athletes/:id`, `GET /stats/tournaments/:id` (**result-based**, Phase 5; чансаанаас хамааралгүй) | P / auth | 🆕 Phase 5 |
| `GET /rankings?category=&season=` | — | ⛔ MVP API биш; ranking нь бүхэлдээ future/deferred |
| `GET /clubs`, `POST/PATCH /clubs` | P / A | 🆕 |
| `GET /athletes`, `GET /athletes/:id`, `PATCH /athletes/:id` | P(хязгаарлагдмал) / A / өөрөө | 🆕 |
| `GET /dashboard/admin`, `GET /dashboard/referee`, `GET /dashboard/athlete` | A / R / U | 🆕 (нэг хүсэлтээр нэгтгэсэн) |
| `GET /health` | P | 🆕 |

> **Нийцэл:** Одоо байгаа endpoint-ын зам/method-ыг аль болох хадгална. Хариунаас `password`/hash хасах, register role-ийг хаах, standings-ийг бодит болгох зэрэг response/security өөрчлөлтийг API compatibility тестээр батална. Legacy `PATCH /matches/:id/score` нь canonical result use case руу дамжуулах adapter; тусдаа оноо тооцох logic үүсгэхгүй. Хэрэглэгчийн мэдэгдэл устгах нь audit/system log устгахгүй; мэдэгдлийг систем автоматаар устгахгүй, retention хугацаа OPEN. Алдааг 4xx кодоор тодорхой буцаана.

**Canonical result workflow (Phase 3 + 6A + 6B; D33/D37):** Гурван зам нэг `MatchResult` schema/contract ашиглана, харин confirmation эрх нь эх үүсвэрээсээ хамаарна. ADMIN entry/correction нь `PENDING` үүсгэж, ADMIN verify/reject хийнэ. Referee 6A game results-ээ гараар бүртгэсний дараа finish confirmation-д өөрөө баталснаар canonical result шууд `VERIFIED` болно; ADMIN дахин батлахгүй. 6B нь GV-ийн дараа engine-derived game totals/winner-г ижил contract-д оруулж, referee finish confirmation-оор `VERIFIED` болгоно. Клиент `source`, revision/status-ийг сонгохгүй. D33-аар `bestOfGames` 3/5/7/9 ба 2/3/4/5 ялалтын босгоор зөвхөн game totals-оос winner гарна; point-level scoring rule-г эндээс дүгнэхгүй. Phase 3 provenance нь `AuditLog`, Phase 6 нь immutable `MatchEvent`/`POINT` event; event-үүд статистикт canonical result-той давхар тоологдохгүй. Pending ADMIN correction үед өмнөх `currentVerifiedResultId` болон standings/bracket хүчинтэй хэвээр. Баталгаажуулалт, pointer шинэчлэлт, standings/bracket propagation нь нэг transaction ба audit-д холбогдоно; өмнөх MatchEvent устгахгүй.

**Canonical `MatchResult` contract (schema proposal):** `MatchResult(id,matchId FK,revision,source,status,gamesWonTeam1,gamesWonTeam2,bestOfGames,winnerId,submittedById,submittedAt,reason?,verifiedById?,verifiedAt?,supersedesResultId?,sourceEventSeq?)`. `source`-ийг сервер `ADMIN_ENTRY | REFEREE_GAME_RESULTS | ADMIN_CORRECTION | SCORING_ENGINE` гэж тогтооно. `status` нь `PENDING | VERIFIED | REJECTED | SUPERSEDED`. `@@unique([matchId,revision])`; `Match.currentVerifiedResultId` composite same-match FK-ээр хамгаалагдаж, зөвхөн тухайн Match-ийн VERIFIED row-г заах invariant-тай (§7). Revision бүр immutable, correction шинэ revision үүсгэнэ. ADMIN initial entry/correction `PENDING`; ADMIN verify эсвэл reject хийнэ. Referee finish confirmation амжилттай болсны дараа 6A/6B result шууд `VERIFIED`, `verifiedById=refereeId`, `verifiedAt` серверийн timestamp байна; verify ADMIN endpoint шаардахгүй. Pending correction үед өмнөх verified pointer хүчинтэй хэвээр. Reject/re-verify/төлөв шилжилт pointer ба projection update нь атомик байна. `winnerId`-г D33-ын format-аар game totals дээр сервер тооцно: best-of N-д `ceil(N/2)` game хожсон тал; хоёулаа босго хүрээгүй/оролцогч таарахгүй эсвэл totals хүчин төгөлдөр бус бол result батлахгүй. Энэ нь point-level scoring rule биш. Legacy `Match` totals/winner байвал pointer-оос үүсэх compatibility projection болохоос өөр authority биш. Хуучин score-г backfill хийх нь OPEN; M4 event-д хойноос event backfill хийхгүй (R17). 6A `GAME_RESULT` ба 6B `POINT` event нь provenance/audit бөгөөд canonical MatchResult-той статистикт давхар тоологдохгүй.

**API contract:** ADMIN `PATCH /matches/:id/result` нь game totals, reason, expected version авч winner-г D33 format-аар серверт тооцуулсан `PENDING` proposal үүсгэнэ; ADMIN `POST /matches/:id/verify` нь `resultId,expectedVersion`, `POST /matches/:id/reject` нь нэмэлтээр заавал `reason` авна. Referee `POST /matches/:id/finish` нь `confirmResult=true` (батлах сануулгыг UI-д үзүүлсний дараах ил тод үйлдэл) шаарддаг; game totals-ийг event/projection-оос бүрдүүлж, server winner-г тооцоод нэг transaction-д MatchResult-ийг `VERIFIED` болгож, standings/bracket-ийг шинэчилнэ. 6B-д client winner/game totals өгөхгүй, engine projection-оос гаргана (GV-ийн дараа л). `POST /matches/:id/incident-report` нь optional description-ийг ADMIN-д хүргэх тусдаа report үүсгэнэ; incident нь Protest биш. Report нь result confirmation-ийг хориглох эсэх OPEN. ADMIN correction/reject/re-verify нь зөвхөн ADMIN entry/correction-д хамаарна; referee баталсан үр дүнг давхар ADMIN батлуулахгүй. Бүх route/DTO schema нь proposal бөгөөд G1/GM зөвшөөрөл биш.

---

## 9. Live scoring ба Soft Tennis дүрмийн хөдөлгүүр

### 9.1 Дүрмийн баталгаажуулалтын хаалга (D8, D12) — ScoringEngine хориотой

> ⛔ **ScoringEngine (point-түвшний дүрмийн хөдөлгүүр: оноо, deuce/advantage, final game, serve/side) бичихийг ХОРИГЛОСОН хэвээр.** Дараах бүх нөхцөл хангагдаж, таны **GV** зөвшөөрөл ирэх хүртэл: ямар ч `ScoringEngine`/`reduce`/дүрмийн хүснэгт кодод байхгүй, `POINT` event боловсруулдаггүй, 6B-ийн дэлгэц/endpoint хэрэгжихгүй. (Баримт, тестийн *хүснэгт* бэлтгэх нь код биш.)

**GV олгох нөхцөл (бүгд заавал):**

| # | Нөхцөл | Юугаар баталгаажна | Төлөв |
|---|---|---|---|
| GV-1 | **E1** — ISTF-ийн *одоогийн хүчин төгөлдөр* дүрмийн хувилбарын дугаар/огноо | ISTF Secretariat-ын (`softtennisistf@gmail.com`) албан хариу эсвэл огноотой албан ёсны PDF; үүнийг ISTF сайтын текст (SRC-2)-тэй тулгасан тэмдэглэл | ❌ Баталгаажаагүй |
| GV-2 | **E3** — Монголын Софт Теннисний Холбооны журам: байгаа бол өгсөн; байхгүй бол Холбооноос "ISTF дүрмийг шууд мөрдөнө" гэсэн **бичгэн баталгаа** | Таны оруулсан бичиг/баримт | ❌ Баталгаажаагүй |
| GV-3 | Судалгааны **QR1, QR2, QR3, QR8, QR14**-д хариу | Таны хариу | ❌ Хариулагдаагүй |
| GV-4 | **T1–T8** тус бүр: (a) албан ёсоор тайлбарласан эсвэл (b) таны бичгээр "энэ боломжийг идэвхгүй (`null`)" гэж тэмдэглэсэн (§9.4) | Таны шийдвэр/албан тайлбар | ❌ Нээлттэй |
| GV-5 | `ruleConfig` схемийг (SOFT_TENNIS_RULES_RESEARCH.md §9.4) та баталсан | Таны зөвшөөрөл | ❌ |
| GV-6 | 6A ба ScoringEngine-ийн scope-ийг ялгасан Q18 шийдвэр | D26 / Q18: 6A тусдаа, 6B GV-тэй | ✅ Шийдсэн (энэ мөр GV-г олгохгүй) |
| GV-7 | Та **"GV олгов"** гэж тодорхой бичсэн | Таны мессеж | ❌ Олгоогүй |

**Эх сурвалжийн хязгаар:** 2011 оны ISTF PDF, огноогүй ISTF web текст болон ASTF 2019 нь судалгаанд ашиглагдсан; ISTF-ийн одоогийн хүчинтэй хувилбарын хувилбар/огноо, Монголын холбооны хүчин төгөлдөр журам баталгаажаагүй. Иймд эх сурвалжуудын ижил текстийг **одоогийн хүчинтэй дүрэм гэж баталгаажуулж болохгүй**. Холбогдох тодорхой бус зүйл бүр T1–T8 гэж бүртгэгдэнэ.

**Дүрмийн давхарга:** (1) ISTF албан ёсны дүрэм, (2) үндэсний холбооны local rules (E3), (3) тэмцээн бүрийн Guide to Competitions (`ruleConfig` override). Давхарга бүрийг тусад нь тэмдэглэнэ.

**Судалгааны дүгнэлт (v1-ийн "ноорог таамаг" хүснэгтийг орлов):**

| Зүйл | Судалгааны төлөв | Phase 6-д хэрхэн ашиглах |
|---|---|---|
| Point/Game: эхний зорилтот оноо, deuce/advantage, win-by-two | 2011/2019 материалд дүрслэгдсэн ч одоогийн E1/E3 баталгаагүй | Зөвхөн 6B-ийн санал болгосон config; engine-д GV-гүйгээр кодлохгүй |
| Match-ийн нийт game format | D33 баталсан product-level сонголт | Match бүр `bestOfGames ∈ {3,5,7,9}`-ийн нэгийг авна; ялалтын босго 2/3/4/5. Point-level scoring rules-д хамаарахгүй |
| Deciding game | Одоогийн E1/E3, тэмцээний тусгай нөхцөл баталгаагүй | `firstTo=7, winBy=2` нь зөвхөн санал, active/default биш, null хэвээр; GV-ээр батлагдах хүртэл кодлохгүй |
| Сервисийн ээлж/тал солих, singles/doubles-ийн байрлал ба эргэлт | T1–T4, T7 шийдэгдээгүй | T талбарууд `null`; холбогдох заагч, автоматаар солих логик хаалттай |
| Үр дүн/оноог харуулах | Бүтээгдэхүүний шаардлага: дараалсан integer (1,2,3,…), 0/15/30/40 болон advantage/deuce шошгогүй | Харагдацын зорилт гэж баримтжуулна; дүрмийн тооцоолол 6B/GV-ээс өмнө үгүй |
| Walkover/retire/DQ-ийн оноо (T8) | Албан онооны mapping баталгаагүй; D40-өөр шинэ referee result сонголт биш | Автомат X–0/default тоо болон referee UI/API сонголт байхгүй. Legacy status/data-ийн тайлбар, mapping OPEN; enum/data-г устгах migration хийхгүй |
| Warning/timeout/fault/let | Өмнөх хэвлэлд дурдсан боловч одоогийн дүрэм ба аппын хэрэгцээ баталгаагүй | Бүгд Phase 6 MVP-ээс хойш; ямар ч event/таймер/penalty хэрэгжүүлэхгүй |
| Round-robin standings tie-break | Бүтээгдэхүүний шийдвэр D25-д өгөгдсөн; ISTF/холбооны тэмцээний тусгай tie-break-ийг дахин шалгах шаардлага хэвээр | D25-ийн дарааллаар standings тооцно; үлдсэн тэнцээг unresolved болгож, автомат seeding хийхгүй |

**Зөвхөн санал болгож буй `ruleConfig` (хэрэгжүүлэлт/баталгаа биш):**
```json
{
  "scoreDisplay": { "format": "integer_sequence", "traditionalLabels": false },
  "standardGame": { "firstTo": 4, "winBy": 2, "scoreCap": null },
  "decidingGame": null,
  "matchFormat": { "bestOfGames": 3 },
  "serviceRotation": null,
  "courtChange": null,
  "doublesRotation": null,
  "walkoverScoring": null
}
```
`firstTo=7`, `winBy=2` нь deciding game-д зориулсан **батлагдаагүй санал**; JSON жишээний `decidingGame: null` нь идэвхтэй дүрэм бишийг илэрхийлнэ. E1/E3 болон GV-ээр батлагдах хүртэл active/default болгохгүй. D33-ын Best of 3/5/7/9 бол match-level format бөгөөд санал биш; point/game-ийн дотоод дүрэм болон D27/GV түгжээг өөрчлөхгүй.
JSON жишээн дэх `bestOfGames: 3` нь зөвхөн нэг match-ийн жишээ утга; system default биш бөгөөд шинэ match бүр D33-ын дөрвөн сонголтоос утга авна.

### 9.2 Архитектур (дүрмээс хамааралгүй хэсэг)
- **Event sourcing**: scoring event бүр `MatchEvent` (M4, Phase 6 орох үед); `liveState` нь event-үүдийн deterministic projection. 6A нь game winner-ийг гараар бүртгэж, D33-ын `bestOfGames`-д заасан `ceil(N/2)` босгыг хүрмэгц match winner-ийг game totals-оос тооцно; point-level Soft Tennis rule engine ашиглахгүй. **Undo = immutable `UNDO` compensation event.**
- **6B ScoringEngine** нь зөвхөн GV-ийн дараа point-level scoring logic тооцно. 6A-ийн D33 match-level winner threshold-ийг энэ lock-ийг тойрох үндэслэл болгохгүй.
- **6B target behavior (GV-ийн дараа л):** Referee зөвхөн `POINT` бүртгэнэ. Батлагдсан `ruleConfig`-оор ScoringEngine point/game state-ийг тооцож, game дуусмагц game total, match дуусмагц D33 format-ийн дагуух match winner-ийг автоматаар шинэчилнэ; referee/admin гараар `GAME_RESULT` оруулахгүй. Автомат тооцоолол нь referee-ийн explicit finish confirmation-ийг орлохгүй: confirm амжилттай болмогц result `VERIFIED`, ADMIN дахин батлахгүй. `IN_PROGRESS` үед `UNDO` нь point event болон үүнээс үүссэн game/match total, liveState, дараалсан derived state-ийг compensation event-ээр нэг transaction-д атомик буцаана. Баталгаажсаны дараах засвар зөвхөн ADMIN correction/re-verification урсгалаар, bracket зэрэг dependent effect-ийг atomic өөрчилнө. GV олгогдохоос өмнө 6B-ийн engine, endpoint, UI кодлохгүй.
- **Санал болгосон `ruleConfig`**-ийн жишээ дээрх хүснэгтэд; `null` утга нь боломж хаалттай гэсэн үг. Flutter зөвхөн серверийн `liveState`-г харуулна, дүрмийн тооцоог давхар хийхгүй.
- **Concurrency, idempotency, offline**: §9.3-д нарийвчилсан (scorer lease, compare-and-swap, `clientEventId`, offline queue, зөрчил шийдэх, undo дүрэм).
- **Баталгаажуулалтын дараалал**: Referee finish confirmation амжилттай бол `IN_PROGRESS → COMPLETED`; ADMIN entry proposal-д `SCHEDULED/IN_PROGRESS → AWAITING_VERIFICATION → COMPLETED`. `CANCELLED` хэвээр; хуучин `WALKOVER`, `RETIRED`, `DISQUALIFIED` enum/record-ийг шинэ flow үүсгэхгүй бөгөөд legacy handling OPEN (§7.2, D40).
- **Polling → WebSocket**: үйлчлүүлэгчийн `LiveMatchRepository` интерфэйс (`watch(matchId) → Stream<LiveState>`); одоо `PollingLiveRepository` (2–5 сек, app lifecycle-д pause, backoff, `sinceVersion`), дараа `WebSocketLiveRepository` (NestJS Gateway, ижил `LiveState` payload). UI өөрчлөгдөхгүй.
- **Тестүүд**: 6A — хэрэглэгчийн оруулсан game result, undo, duplicate event, verify/advancement atomicity; 6B (GV-ийн дараа л) — table-driven/property test-үүд баталгаажсан албан ёсны жишээнээс.

### 9.3 Offline scoring-ийн хамгаалалт: давхар оноо, concurrency, idempotency, optimistic lock

Зарчим: **сервер л үнэн**; клиент нь *команд* илгээнэ, үр дүнг сервер баталгаажуулна. **Offline үед бүртгэсэн оноо нь сервер рүү ШУУД, АВТОМАТААР илгээгдэхгүй** — төхөөрөмж дээр түр хадгалагдаж, сүлжээ сэргэсний дараа **server version/seq-ийн шалгалт** → **шүүгчийн баталгаа** гэсэн дарааллаар л илгээгдэнэ. Зөрчилд **бүх event-ийг автоматаар replay хийхгүй, оноог автоматаар нэгтгэхгүй (no auto-merge)** — шүүгч гараар шийднэ.

**Хоёр горим:** (а) **Онлайн** — сүлжээтэй, queue хоосон: event бүр шууд, нэг нэгээрээ (`expectedVersion` + `clientEventId`-тэй) илгээгдэнэ; (б) **Offline hold** — сүлжээгүй/хүсэлт амжилтгүй болсон үеэс: event-үүд зөвхөн локал хадгалалтад үлдэж, **илгээгдэхгүй**; сүлжээ сэргэхэд §9.3-ийн 4-р хэсгийн sync урсгалаар. Offline event-ийг серверт автоматаар илгээх, эсвэл зөрчилтэй event-үүдийг автоматаар replay/merge хийхгүй.

**1. Нэг бичигч — scorer lease** (M4: `activeScorerId`, `scorerDeviceId`, `scorerLeaseUntil`)
- `POST /matches/:id/scorer-lease`: томилогдсон/claim хийсэн шүүгч + төхөөрөмж ID. Амжилттай бол TTL (тохиргоотой, санал: 60 сек) хүртэл эзэмшинэ; апп idle/foreground үед heartbeat-аар сунгана.
- Зөвхөн lease эзэмшигч `events`/`undo`/`finish` бичнэ → бусад нь `409 NOT_SCORER`. ADMIN takeover хийхэд DB/backend transaction хуучин lease-ийг тэр даруй revoke хийж, шинэ owner онооно; reason ба хуучин/шинэ owner audit-д орно. Хуучин owner-ийн төхөөрөмж дээрх offline queue өөрчлөгдөхгүй, харин тэр queue-гаар серверт бичих эрх нэн даруй хүчингүй.
- Нэг төхөөрөмж дээр олон tab/цонх (Web): `deviceId` ижил боловч **tab-ийн instance ID**-аар lease нэг л tab-д; бусад tab read-only.
- Lease дууссан үед offline queue-д хуримтлагдсан event-үүд **шууд бичигдэхгүй** — шүүгч дахин lease авч, queue-ээ шалгана.

**2. Optimistic lock — compare-and-swap** (`Match.version` нь concurrency revision; event `seq`-ээс тусдаа)
- Онлайн команд бүр `expectedVersion` (клиентийн сүүлд баталгаажсан server version) авна. Offline queue-ийн **event бүр өөрийн `expectedVersion`, өсөх `clientSequence`, `previousClientEventId` холбоостой**; эхний event нь хадгалсан `baseVersion`-оос, дараагийн бүр нь локал projection version-оос үүснэ. `baseVersion`-ийг дангаар ашиглахгүй.
- Сервер нэг transaction-д `UPDATE Match SET version = version + 1 … WHERE id = ? AND version = expectedVersion` CAS хийнэ → 0 мөр шинэчлэгдвэл **`409 VERSION_CONFLICT` + одоогийн `liveState`, version, lastEventSeq** буцаана. Client sequence ба server `seq` тусдаа.
- M4-ийн `Match.lastEventSeq` нь зөвхөн event-ийн дарааллыг хөтөлнө. Амжилттай бичилт бүр `lastEventSeq + 1`-ийг тухайн `MatchEvent.seq` болгон авна (`@@unique([matchId, seq])` DB түвшинд давхардлыг хориглоно). `Match.version` нь админ засвар зэрэг event-гүй өөрчлөлтөөр өсөж болох тул `seq = version` гэж үзэхгүй.
- Event INSERT, CAS version increment, `lastEventSeq`, `liveState` болон үр дүн/статусын шинэчлэлт нэг DB transaction-д хийгдэнэ; аль нэг нь амжилтгүй бол бүгд rollback. Batch дахь event бүр өмнөх амжилттай event-ийн шинэ version ба seq дээр дараалан шалгагдана; эхний татгалзсан event дээр зогсож, хүлээн авсан угтварыг буцаана (**all-or-nothing биш — хүлээн авсан угтвар хэвээр**; клиент үлдсэнийг гардан шийднэ).

**3. Idempotency — `clientEventId`** (`@@unique([matchId, clientEventId])`, `payloadHash`)
- Клиент event-ийг **товч дарсан агшинд UUID үүсгэж, илгээхээс ӨМНӨ** local-д хадгална.
- Сервер: ижил `(matchId, clientEventId)` + ижил `payloadHash` → **анхны үр дүнг буцаана (`200 {duplicate:true}`)**, шинэ оноо үүсгэхгүй. Ижил ID + өөр payload → `422 IDEMPOTENCY_KEY_REUSED` (код алдаа/хулгай илрүүлэх).
- Сүлжээ тасарч хариу алдагдсан тохиолдолд дахин илгээхэд аюулгүй (retry-safe).

**4. Клиентийн offline queue**
- Бат бөх (durable) хадгалалт: mobile — local DB (SQLite); Web — IndexedDB. App restart/tab хаах, logout, сүлжээ тасрахад queue устахгүй. Queue бүрийг үүсгэсэн user ID болон match ID-д заавал холбоно (device ID дагалдана); өөр account-аар нэвтэрсэн үед өмнөх user-ийн queue харах/ашиглах/sync хийхийг хориглож, зөвхөн анхны user дахин нэвтэрч эрхийн шалгалт давсны дараа үргэлжлүүлнэ. Queue-г шийдэгдээгүй зөрчилтэй үед logout/restart болсон ч устгахгүй. Web IndexedDB queue-ийн at-rest encryption болон key management баталгаагүй/OPEN (§3.3); Web queue-г encrypted гэж батлахгүй, access/refresh token-ийг хадгалахгүй. Хүлээн зөвшөөрөхүйц key management шийдэгдээгүй бол Web offline scoring G1-ээр нээгдэхгүй. Хадгалах сангийн эцсийн санг Phase 6-ийн G1-ээс өмнө шийднэ.
- **Offline hold → sync урсгал (автомат илгээлтгүй):**
  1. Сүлжээ сэргэхэд клиент **зөвхөн уншдаг** `POST /matches/:id/sync-check`-ийг дууддаг (event тус бүрийн `clientEventId`, `expectedVersion`, `clientSequence`, predecessor, payload hash-ийг илгээнэ; **сервер юу ч бичихгүй**). Серверийн `version`, `lastEventSeq`, lease, owner, queue-ийн prefix-ийг шалгаж `CLEAN`, `DUPLICATE_PREFIX`, `DIVERGED`, `LOCKED`, `LEASE_LOST` гэж ангилна.
  2. Шүүгч **үр дүнг харж** (серверийн төлөв, queue-ийн event/sequence, зөрүү) **"Синк хийх" гэж гараар баталгаажуулсны дараа** л `events:batch` илгээгдэнэ. `CLEAN` үед ч баталгаа заавал шаардлагатай.
  3. Илгээлт нь §9.3-ийн 2–3-р хэсгийн шалгалттай (CAS `expectedVersion`, `clientEventId`) нэг transaction-д; шалгалт амжилтгүй бол хүлээн авсан угтвар хэвээр, үлдсэн нь queue-д үлдэнэ.
- **Зөрчил (`DIVERGED` / `409 VERSION_CONFLICT` / `LEASE_LOST`):** queue **frozen**; ямар ч event автоматаар replay/merge/overwrite хийхгүй. Conflict дэлгэц серверийн төлөв ба queue-г харуулна. Шүүгч queue-г хадгалж, ADMIN-д reason-тэй correction хүсэлт гаргах эсвэл сонгосон event бүрийг дахин шалгаж гараар дахин баталгаажуулах боломжтой. Шийдвэр дуусах хүртэл эх queue-г устгах/солихгүй; шийдвэрийг audit-д тэмдэглэнэ. Admin takeover болсон queue-г шинэ scorer-д автоматаар шилжүүлэхгүй. Duplicate гэж баталгаажсан event л queue-ээс хасагдаж болно. Шийдэл бүр audit-д бүртгэгдэнэ.
- Токен/эрх: offline үед access token дуусвал queue хэвээр (устахгүй); сүлжээ сэргэхэд refresh. Refresh амжилтгүй (идэвхгүй/хаагдсан) бол queue хадгалагдаж, админы шийдвэр хүртэл илгээгдэхгүй. Томилгоо offline үед цуцлагдсан бол сервер `403` өгч, event-үүд "татгалзсан" тэмдэгтэй үлдэнэ (хаягдахгүй).
- Queue-ийн нас/хэмжээ хязгаар ба "өгөгдөл илгээгдээгүй" анхааруулга UI-д.

**5. Undo-ийн дүрэм**
- `UNDO` нь өөрөө immutable compensation event (`undoOfEventId`); **буцаасан event-ийг устгахгүй**. Idempotent. **Redo байхгүй** (дахин бүртгэнэ).
- **6A Undo:** буруу `GAME_RESULT` event-ийг compensation event-ээр хүчингүй болгож, холбогдох game totals ба `liveState`-ийг хамт буцаана.
- **6B Undo:** буруу `POINT` event болон түүнээс үүссэн game/match үр дүн, `liveState`, verify/bracket зэрэг dependent effect-ийг хамтад нь буцаана.
- Зөвхөн сүүлийн идэвхтэй (буцаагаагүй) event-ийг буцаана; **тоглолтын статус `IN_PROGRESS` үед л**. `MATCH_FINISH`-ийн дараа шүүгч undo хийж чадахгүй (ADMIN `reopen` + `reason`); `COMPLETED`/verified-ийн дараа зөвхөн ADMIN `CORRECTION`.
- Event log-ийг устгахгүй; compensation, projection, dependent effect-ийн бүх өөрчлөлт нэг DB transaction-д байна. Transaction бүтэлгүйтвэл ямар ч хэсэгчилсэн өөрчлөлт үлдэхгүй.
- Offline үед хийсэн undo нь queue-д ердийн event мэт орно; сервер дээр буцаах гэж буй event аль хэдийн буцаагдсан бол `duplicate`.

**6. Төлөв хамгаалалт**
- `MATCH_LOCKED`: `AWAITING_VERIFICATION`/`COMPLETED`/`CANCELLED`/… төлөвт scorer event бичихгүй.
- Цагийн зөрүү: `clientCreatedAt` нь **зөвхөн мэдээллийн** (дараалал, хүчинтэй байдлыг тодорхойлдоггүй); `seq` нь серверийн.
- Хэт хуучин (жишээ нь >24ц) queue-г сервер **автоматаар хүлээн авахгүй** — ADMIN-ийн шийдвэрээр.

**7. Нэг transaction (event + `liveState` + `version`)**
- Нэг event хүлээн авах бүх алхам — idempotency lookup → эрх/lease/статус шалгах → `version` CAS → `MatchEvent` INSERT → reduce → `liveState`, `lastEventSeq`, result/status update → (verify үед) bracket advancement — **нэг `prisma.$transaction`** (Match мөрийг `SELECT … FOR UPDATE`/CAS-аар түгжинэ). Аль нэг нь амжилтгүй бол бүгд rollback.
- Winner advancement (`nextMatchId/Slot`-ийн бичилт) нь verify-ийн **ижил transaction**-д. Undo нь event, result, downstream bracket slot/статусын reverse effect-ийг хамтад нь хийх; downstream match-д дараагийн event орсон зэрэг аюулгүйгээр буцаах боломжгүй төлөвт transaction бүхэлдээ татгалзаж, correction/manual review шаардана.
- Мэдэгдэл/гадаад side-effect нь **commit-ийн дараа** (outbox/after-commit); transaction дотор сүлжээний дуудлага хийхгүй.
- Batch: event бүр тусдаа transaction (хүлээн авсан угтвар хэвээр үлдэнэ) — all-or-nothing **биш** (§9.3-2).
- `liveState` нь cache: event log-оос **дахин үүсгэх** боломжтой (засварын хэрэгсэл); зөрөх үед event log үнэн.

**8. Хамгаалалтын механизмуудын үүрэг (товч)**
| Механизм | Юунаас хамгаална | Хаана хэрэгжинэ |
|---|---|---|
| **`clientEventId`** (`@@unique(matchId, clientEventId)` + `payloadHash`) | Ижил event давхар илгээгдэх (сүлжээний retry, хариу алдагдах) | DB unique + backend (ижил → өмнөх үр дүн; өөр payload → 422); lookup lease шалгалтаас өмнө |
| **Idempotency** | Retry-г аюулгүй болгох: ижил хүсэлт олон удаа ирсэн ч нэг үр дүн | Backend (`clientEventId` + hash) |
| **Optimistic locking** (`Match.version` CAS, `expectedVersion`) | Өөр бичигч/admin засвар хийсэн суурь дээр хуучин мэдээллээр бичих | DB `UPDATE … WHERE version=` + `@@unique(matchId, seq)` |
| **Scorer lease / нэг идэвхтэй бичигч** | Хоёр төхөөрөмж зэрэг оноо бүртгэх | **DB:** atomic CAS, `CHECK`, `RefereeAssignment` partial unique (§7.6); **backend:** event бүрд owner/lease шалгалт, ADMIN takeover audit |
| **Sync-шалгалт + шүүгчийн баталгаа** | Offline event-ийг сохроор илгээх | Backend (`sync-check`) + Flutter UI |
| **Event immutability** | Түүх засагдах/устах | **DB:** trigger + FK `RESTRICT`; backend: `UNDO` нь шинэ event |

**9. Spectator/polling:** уншигчид бичихгүй; `sinceVersion`, `ETag`; `live` хариу нь `version`-тэй. WebSocket-д шилжихэд `version`/`seq` ижил.

**10. `liveState` Json-ийн бүтэц (санал; M4-д `Match.liveState`)** — event-үүдээс *дахин тооцоолж болох* cache; үнэн нь event log.
- **6A:** `{ version, lastEventSeq, status, ruleConfigVersion, gamesToWin, gamesWon:{team1,team2}, games:[{no, winner, p1?, p2?}], currentGameNo, scorer:{id, leaseUntil}, lockedReason?, updatedAt }`.
- **6B 🔒 (GV-ийн дараа л тодорхойлно):** point-түвшний талбарууд (одоогийн game-ийн оноо, deuce/advantage, final game эсэх, серв/хүлээн авагч, дараагийн тал солих цэг). T1–T4, T7-оос хамаарах талбар нь `null` (§9.4). Бүтцийг одоо **батлахгүй**.
- Клиент нь `liveState`-ийг зөвхөн харуулна; тооцоолохгүй.

**Тестийн матриц (Phase 6A-д):** ижил event 2×/response lost; ижил ID өөр payload; idempotency retry хуучин lease-тэй; хоёр төхөөрөмж зэрэг; takeover хуучин owner-ийг шууд хорих; offline event бүрийн version/sequence chain; queue logout/restart/network loss-оор хадгалагдах; conflict дээр auto-send/replay байхгүй; prefix acceptance-ийн дараах үлдсэн queue; undo давхар; finish/verify-ийн дараа event хориглох; олон web tab; transaction fail үед event/liveState/bracket хэсэгчлэн үлдэхгүй.

### 9.4 T1–T8 (баталгаагүй) — таамгаар хэрэгжүүлэхгүй байх нөхцөл

SOFT_TENNIS_RULES_RESEARCH.md §8-ын T1–T8-ийг **таамгаар хэрэгжүүлэхгүй**. Бүгд `ruleConfig`-д **`null`** (= баталгаагүй) байна. Дүрэм:

1. **`null` утгатай тохиргооноос хамаарах үйлдэл идэвхгүй (блоктой)**; ямар ч "боломжит/нийтлэг" анхдагч утга сонгохгүй.
2. 6B-д `POST /matches/:id/start` нь `ruleConfigSnapshot`-д шаардлагатай талбар `null` бол **`422 RULE_CONFIG_INCOMPLETE`** (аль нь дутууг жагсаана); ADMIN тэмцээний `ruleConfig`-д **тодорхой** утга оруулсны дараа л эхэлнэ.
3. Утгыг (`null`→тодорхой) өөрчлөх нь **таны бичгэн шийдвэр** (T тус бүрээр) + тест хүснэгт + GV шаардана; шийдвэрийг `ruleConfig`-ийн `source` талбарт (хэн, хэзээ, ямар баримт) тэмдэглэнэ.
4. UI нь блоктой боломжийг **нууцгүй**: "Дүрмийн тохиргоо баталгаажаагүй" гэж харуулна (mock/таамаг харуулахгүй).

| ID | Асуудал | Нөлөөлөх боломж | Баталгаажтал (`null`) үеийн төлөв | Идэвхжүүлэхэд хэрэгтэй |
|---|---|---|---|---|
| **T1** | "Сондгой game" = game-ийн дарааллын дугаар уу? | Тал солих сануулга/тэмдэглэл (6B) | Тал солих сануулга **байхгүй**; шүүгч гараар тэмдэглэхгүй | ISTF/chief umpire тайлбар, QR14 |
| **T2** | Final game-ийн анхны сервер хэн бэ | Final game-ийн серверийн заагч (6B) | Final game-д серверийн заагч **харуулахгүй**; (гараар сонгох нь тусдаа шийдвэр) | QR14, E1 |
| **T3** | Final game-ийн 5–8 дугаар цэгийн хүлээн авагч | Хүлээн авагчийн заагч (6B) | Хүлээн авагчийн заагч **харуулахгүй** | QR6, QR14 |
| **T4** | Doubles-д game бүрийн эхэнд серв/хүлээн авах дарааллыг дахин сонгох уу | Game бүрийн өмнөх order оруулах алхам | Order оруулах **шаардахгүй**, шалгахгүй | QR6, QR14 |
| **T5** | Оноог харуулах | Integer дараалал `1,2,3,…`; 0/15/30/40, advantage/deuce label хэрэглэхгүй. Энэ нь UI-ийн шаардлага; албан ёсны rule call биш | UI target шийдэгдсэн; engine болон point event GV хүртэл хаалттай | QR4; GV |
| **T6** | Match үр дүн/scoreboard | 6A game winner/нийлбэр; 6B integer point + game score (GV-ийн дараа) | Зөвхөн server `liveState`; дүрмийн automatic winner calculation 6B/GV хүртэл байхгүй | QR4; GV |
| **T7** | Doubles-д серв/хүлээн авагчаас бусад тоглогчийн байр | Байр хянах | Апп тоглогчийн байрыг **хянахгүй, моделдохгүй** | E1, QR14 |
| **T8** | Walkover/default/retire/DQ-ийн албан оноо | Үр дүн, standings, статистик | D40-өөр шинэ referee flow-д WO/RET/DQ сонголт үгүй; автомат `X–0`/default score үүсгэхгүй. 6A-д ирсэн оролцогчдын game result-ийг шүүгч бүртгэж, өөрөө finish confirmation-оор canonical result-ийг шууд `VERIFIED` болгоно. Хуучин status/data-ийн mapping ба lifecycle OPEN; утга/өгөгдлийг устгахгүй | QR11, E1/E3, GV; D40 |

> ⚠️ Өмнөх 2011/2019 материалд game=4 оноо, deuce/advantage, 7 онооны final game, final game-д 2 оноо тутам serve хийх зэрэг тайлбар бий ч одоогийн E1/E3 албан баталгаа байхгүй тул эдгээрийг батлагдсан дүрэм гэж үзэхгүй, active config/engine-д ашиглахгүй. D33-аар зөвхөн match-level Best of 3/5/7/9 формат батлагдсан; point/game-ийн дотоод дүрэм болон бүх 6B тооцоолол GV хүртэл хаалттай (§9.1).

### 9.5 Phase 6-ийн хүрээ (v5.5): эхний scoring MVP ба хойшлуулсан үйл явдал

**Эхний scoring MVP-ийн хүрээ (таны жагсаалт, яг 7):**
1. **Match start** · 2. **Point add (зөвхөн 6B, GV-ийн дараа)** · 3. **Undo** · 4. **Live score** · 5. **Match finish** · 6. **Result verification/Referee confirmation** · 7. **Winner advancement**.

Бусад бүгд (Timeout, Warning, Service fault, Let, бусад нэмэлт event) **дүрмийн баталгаажуулалт ба таны зөвшөөрөл хүртэл хойшилно (6C)**. **Баталгаажаагүй Soft Tennis дүрмийг кодлохгүй.**

**Хүрээний тусгаарлалт:** "Point add" нь point-түвшний ScoringEngine шаарддаг тул **6B 🔒 GV хүртэл хаалттай**. 6A нь дүрмийн логикгүйгээр referee-гийн бүртгэсэн game winner-ийг хадгалах тусдаа түр deliverable; 6A-г бүрэн scoring систем эсвэл point scoring гэж үзэхгүй. Хэрэглэгчийн зорилго 6A/6B хоёуланг хамарна; **MVP3-ийг бүрэн дууссан гэж үзэхэд 6B заавал шаардлагатай (шийдсэн, Q26)**.

| Шат | 1 Start | 2 Оноо оруулах | 3 Undo | 4 Live score | 5 Finish | 6 Баталгаажуулалт | 7 Advancement | Хаалга |
|---|:-:|---|:-:|---|:-:|:-:|:-:|---|
| **6A (түр deliverable, дүрмийн хөдөлгүүргүй)** | ✔ | Шүүгчийн гараар оруулсан game winner (`GAME_RESULT`); **point add биш** | ✔ (буруу game-result-ийг compensation event-ээр буцаана) | Game winner/нийлбэр | ✔ (finish prompt) | Шүүгчийн confirmation → шууд `VERIFIED` | ✔ | Phase 6 G1 + GM-M4 |
| **6B 🔒 (MVP3-ийн бүрэн зорилго)** | ✔ | `POINT` integer score | ✔ (point event болон түүнээс үүссэн projection/result-ийг буцаана) | Integer points + game | ✔ (finish prompt) | GV-ийн дараа referee confirmation → шууд `VERIFIED` | ✔ | **GV** (E1+E3+T1–T8+GV-1…7) |

> `6A` нь тусдаа G1/GM-M4 зөвшөөрөлтэй эхэлж болно; Q18-ийн шийдвэр нь 6A-г ScoringEngine хоригт хамааруулахгүй гэсэн хэрэглэгчийн шийдвэрээр шийдэгдсэн. Энэ нь Phase 6 эсвэл бусад G1/GM/GV-г олгосон гэсэн үг биш. 6B нь хүссэн scoring зорилго боловч GV хүртэл ямар ч engine, `POINT` API/UI хэрэгжихгүй.

| Дэд үе | Агуулга | Хаалга | Дүрмийн хөдөлгүүр |
|---|---|---|---|
| **6.0** | Орох шалгалт: Phase 6 G1, GM-M4, §9.3 хамгаалалтын загвар, M3a/M5 dependencies; багийн format шийдэгдээгүй/хүрээнд ороогүй бол `TEAM_FORMAT_UNSUPPORTED` | G1(Phase 6) | — |
| **6A** | Lease → start → referee-гийн гараар оруулсан `GAME_RESULT` (зөвхөн game winner; point оноо шаардахгүй/тооцохгүй) → undo compensation → live score/polling → referee finish confirmation → canonical result шууд `VERIFIED` → bracket advancement. ADMIN routine re-verification байхгүй; Admin correction нь canonical result use case-ийг ашиглаж, шинэ revision-ийг ADMIN re-verify хийнэ. Server game/match winner-ийг Soft Tennis point дүрмээр тооцохгүй | Phase 6 G1 + GM-M4 | **Байхгүй** |
| **6B 🔒** | Integer `POINT` event, live point score, game completion, final game, serve/side logic | **GV** | Тийм — GV-гүйгээр код/API/UI бичихгүй |
| **6C** | Warning, timeout, service fault, let болон бусад нэмэлт event; MVP-ийн гадна | Тус тусын G1 + дүрмийн баталгаажуулалт | Хэрэгжүүлэхгүй |

**6A байгаа шалтгаан:** GV удаан хүлээгдэж болзошгүй (E1/E3 гадны хариулт). 6A нь шүүгчийн урсгалыг (claim→бүртгэл→баталгаажуулалт→bracket) дүрмийн хөдөлгүүргүйгээр түр хүрээнд ашиглах боломж олгоно; 6B нь дараа нь **ижил event log, lease, offline queue** дээр нэмэгдэнэ. 6A хүрсэн ч MVP3 бүрэн дууссан гэж тооцохгүй.

**Хойшлуулсан үйл явдлын эрэмбэ (6C):**

| Дэд үе | Агуулга | Хаалга | Дүрмийн хөдөлгүүр |
|---|---|---|---|
| **6.0** | Phase 6-ын зөвшөөрөл, GM-M4 ба concurrency/offline/undo/transaction шалгалт | G1(Phase 6) + GM-M4 | — |
| **6A** | Game winner гараар бүртгэх, undo, live score, referee finish confirmation-оор шууд `VERIFIED` болгох, bracket advancement; ADMIN routine re-verification байхгүй, scoring rules engine байхгүй | G1(Phase 6) + GM-M4 | Үгүй |
| **6B 🔒** | Integer point-by-point scoring; rules, deuce, deciding game, serve/side | GV (§9.1) | GV-гүйгээр хориглоно |
| **6C** | Warning/timeout/fault/let, тусдаа эрэмбэ ба шаардлага баталгаажтал бүрэн хойшлуулна | Ирээдүйн тусдаа G1 | Хэрэгжүүлэхгүй |

**6A ба 6B нь тусдаа хүрээ:** 6A хэрэглэгчийн point-scoring зорилгыг орлохгүй, зөвхөн game-result урсгалын бие даасан түр deliverable. Phase 6 G1/GM-M4 ба 6B GV нь бие биеэ орлохгүй. **MVP3 бүрэн дуусахад 6B шаардлагатай; 6A дууссан гэдгээр MVP3-ийг complete гэж тэмдэглэхгүй. Q26 шийдэгдсэн.**

**Хойшлуулсан үйл явдлын эрэмбэ (6C):**

| Эрэмбэ (санал) | Үйл явдал | Хамаарал | Төлөв |
|---|---|---|---|---|---|
| 1 | Warning | Үр дүн/протоколд нөлөөлж болох; одоогийн дүрэм баталгаагүй | Хойшилсон |
| 2 | Timeout | Дүрэм/хугацаа баталгаагүй; UI ба timer шаардана | Хойшилсон |
| 3 | Service fault | 6B point event-д нэмэлт, T/official rules шалгалт шаардана | Хойшилсон |
| 4 | Let болон бусад | Баталгаагүй event semantics | Хойшилсон |

Бүх 6C нь дүрмийн эх сурвалж/журам баталгаажиж, хүрээ тусад нь зөвшөөрөгдсөний дараа л шинээр төлөвлөгдөнө. Эдгээр event M4-ийн MVP enum-д урьдчилан орохгүй.

### 9.6 Шийдэгдээгүй дүрэм/томьёоны ил тод бүртгэл (таамаглахгүй)

Доорх зүйлсийг **би шийдээгүй, кодлохгүй**. Систем нь тэдгээрийг **ил тод "баталгаагүй" гэж харуулж**, ADMIN-ы тодорхой шийдвэргүйгээр автоматаар шийдэхгүй.

| Зүйл | Төлөв | Системд хэрхэн илэрнэ (mock/таамаггүй) | Шийдвэр хаана |
|---|---|---|---|
| **Чансаа (M-4)** | MVP-ээс хассан; томьёо батлагдаагүй | Ranking model/API/UI/service байхгүй; Phase 5 statistics ranking-аас үл хамаарна | Future scope-ийн тусдаа шийдвэр; MVP-г блоклохгүй |
| **Standings tie-break** | Бүтээгдэхүүний дараалал D25-д шийдэгдсэн | Нийт хожил → нийт game difference → бүх тэнцсэн оролцогчийн дундах head-to-head game difference; дахин тэнцвэл `UNRESOLVED`. Tied cohort unresolved бол playoff seed/advancement автомат хийхгүй | Q14-ийн шийдвэр; group advancement count тусдаа OPEN |
| **Group-аас дэвших тоо** | **OPEN — CHAT EVIDENCE UNAVAILABLE** (§14.4/Q27) | v5.5-ийн яг 2 гэсэн D36 шинэ шууд нотолгоо биш; qualifier count болон 3/4 group pairing-ийг баталгаажтал bracket үүсгэлтийг түгжинэ. D25-аар qualifier unresolved байвал автомат bracket үүсгэхгүй; бусад group count/bye мөн OPEN | Q27/Q29 |
| **T1–T8** | Хэсэгчлэн OPEN; таамаг хэрэглэхгүй | §9.4: `null` талбартай хамаарах feature блоктой; T5 integer display нь хэрэглэгчийн UI шийдвэр, official scoring confirmation биш | E1/E3, QR, GV |
| **E1 / E3** | ❌ | ScoringEngine хаалттай (§9.1) | E1, E3 |
| **Багийн формат (Q13), олон ангилал (Q9)** | Формат/олон ангилал шийдэгдсэн; бүтэн багийн workflow MVP scope-д багтах эсэх OPEN | Men's: MD→MS→MD; Women's: WD→WS→WD; Mixed: MD→WD→XD; 2 wins авмагц үлдсэнийг зогсоож болно. Q24=YES, GM-M3b/G1 хүртэл `TEAM_FORMAT_UNSUPPORTED` | Q13 шийдсэн; Q24 OPEN |
| **Гомдол/протокол (M-6), referee eligibility/claim lifecycle** | M-6 OPEN; D34 self-claim журам шийдсэн | Protest/protocol Q21 OPEN; referee өөрөө claim хийх нь D34, харин eligibility/unclaim зэрэг Q28 OPEN. Standings tie-break D25 эдгээрээс тусдаа | Q21, Q28 |
| **MVP3 completion ба 6B** | Шийдсэн | MVP3 бүрэн дуусахад 6B шаардлагатай; 6A нь тусдаа зөвшөөрлөөр гаргаж болох түр deliverable бөгөөд MVP3 completion биш. GV хүртэл 6B хаалттай тул MVP3 бүрэн дуусаагүй хэвээр | D26; GV |
| **Legacy walkover/retire/DQ status (D40)** | UI workflow-д үгүй; legacy data OPEN | Шинэ referee result-д сонголтгүй; хуучин enum/data-г устгахгүй, mapping/display policy баталгаажаагүй | Q32; T8 зөвхөн хуучин өгөгдлийн тайлбар |

> Энэ жагсаалтад шинэ зүйл нэмэгдвэл (дүрэм, томьёо, журам) эхлээд энд бүртгэж, шийдвэрлэх хүртэл кодлохгүй.

---

## 10. Шаардлагын хамрах хүрээний матриц

> Үндсэн Admin/Referee/Athlete шаардлагууд болон дээрх функцийг матрицад хамруулсан. Анхны нарийвчилсан requirement жагсаалт энэ баримтад бүрэн хуулбарлагдаагүй тул зөвхөн түүнтэй тулгахад илрэх тодорхой дутуу функц, edge case эсвэл acceptance criterion-г OPEN болгоно; Q1 бүхэлдээ OPEN биш.

| Шаардлага | Admin | Referee | Athlete | Stitch дэлгэц | Backend одоо | Шинэ API/DB | Phase |
|---|:-:|:-:|:-:|---|---|---|---|
| Нэвтрэх | ✔ | ✔ | ✔ | `login` | ✔ (хэсэгчлэн) | email+password, web cookie/mobile token refresh (M1) | 1,2 |
| Бүртгүүлэх | Admin үүсгэж болно | — | ✔ | `login` | ✔ (role нүх) | S2; public role үргэлж USER | 0,2 |
| Нууц үг сэргээх | ✔ | ✔ | ✔ | `login` | ❌ | email OTP, M1; provider/policy Q23/Q25 | 1,2 |
| Тэмцээн үүсгэх/удирдах | ✔ | — | харах | `tournaments_1/2`, `admin_dashboard` | ✔ (CRUD дутуу) | M3a | 3 |
| Олон ангилал (`TournamentCategory`) | ✔ | — | category сонгож бүртгүүлэх/харах | `tournaments_1/2` | ❌ | Tournament 1:N Category; Registration ба шинэ Match нэг Category FK-тэй; TeamEncounter-ийн холбоос зөвхөн Q24=YES + тусдаа M3b | 1,3,5 |
| Тэмцээнд бүртгүүлэх, баталгаажуулах | ✔ | — | ✔ | `tournaments_1` | ❌ | M3a `TournamentRegistration` | 3,5 |
| Хосоор бүртгүүлэх, partner invitation | ✔ | — | ✔ | `tournaments_1` | ❌ | M3a-д partner invitation schema/API төлөвлөнө; lifecycle detail Q1 OPEN | 3,5 |
| Баг/хос бүрдүүлэх | ✔ | — | харах | `groups_draws` | ✔ | M0; олон ангилал M12 шийдэгдсэн, TeamEncounter MVP Q24 OPEN | 3 |
| Тэмцээний detail, удирдамж, хураамж, байршил, холбоо барих | ✔ | — | ✔ | `tournaments_1/2` | ⚠️ хэсэгчлэн | M3a; төлбөрийн gateway OPEN, төлбөрийг автоматаар боловсруулахгүй | 3,5 |
| D35 сугалаа/оноолт | ✔ | — | харах | `groups_draws`, `knockout_bracket` | ⚠️ хэсэгчлэн | MVP: single-elimination manual slot + system bracket; эсвэл group/entry manual + 3/4 group D35 pairing. Random draw тусдаа OPEN; 5+ groups/uneven/bye OPEN | 3,6 |
| Хэсгийн шатны оноолт, standings | харах | харах | харах | `group_standings` | ⚠️ буруу | D25: wins→game difference→head-to-head game difference; дахин тэнцвэл unresolved | 3,6A |
| Хасагдах шат / bracket | ✔ | — | харах | `knockout_bracket` | ⚠️ хэсэгчлэн | Single elimination: Admin manual positions/Bye, duplicate/omitted/self-match validation. Group qualifier count Q27 **OPEN — CHAT EVIDENCE UNAVAILABLE**; v5.5 top-2/3/4 pairing зөвхөн баталгаажаагүй proposal; D25 unresolved blocks; бусад bye OPEN; ranking seed future/deferred | 3, 6A |
| Хуваарь, талбай хуваарилалт | ✔ | харах | харах | `match_schedule`, `schedule`, `match_setup` | ✔ (хагас) | `Court` | 3 |
| Шүүгчийн томилгоо | ✔ | харах | — | `referee_management`, `referee_dashboard` | ❌ | M5 | 3,4 |
| Тоглолт claim хийх | — | ✔ өөрөө claim | — | `available_matches`, `claim_match` | ❌ | D34; M5 DB/backend atomic uniqueness, Phase 4 G1; qualification/open eligibility OPEN | 4 |
| Live scoring | засах | ✔ | харах | `live_scoring`, `live_score`, `scoring_details_rules`, `live_monitor` | ⚠️ гараар | M4, §9 — **6A game-түвшин**; point-түвшин 6B 🔒 GV; live view-д referee/court, service indicator зөвхөн баталгаажсан үед | 6 |
| Оноо баталгаажуулах | ADMIN: verify/reject; Referee: confirm | Referee finish confirmation | харах | `result_entry`, referee finish prompt | ❌ | Нэг canonical MatchResult; D37: referee-confirmed result шууд official, ADMIN re-verification үгүй; ADMIN entry/correction тусдаа verify | 3,6A |
| Undo | ✔ | ✔ | — | `live_scoring` | ❌ | M4 (`UNDO` event) | 6A |
| Тоглолтын түүх | ✔ | ✔ | ✔ | `match_history` | ❌ | M3a (үр дүн), M4 (event түүх) | 5 (үр дүн) / 6A (event) |
| Тамирчны бүртгэл/профайл | ✔ | — | ✔ | `athletes`, `athlete_profile` | ❌ | M2a | 5 |
| Клуб | ✔ | — | ✔ | `athlete_profile`, `home` | ❌ | M2a | 5 |
| Чансаа ⛔ | — | — | — | `home`, `athletes` | ❌ | MVP-д RankingEntry/API/service/UI байхгүй; future deferred | — |
| Протокол | — | — | — | — | — | Шаардлага OPEN; MVP-д оруулахгүй | — |
| Гомдол | — | — | — | — | — | DEFERRED; дараагийн шатанд M-6/Q21 | — |
| Тайлан, экспорт, медалийн хүснэгт, club medal summary | ✔ | — | харах | `reports_users`, `group_standings` | ❌ | §11 Phase 7: verified canonical results/bracket-аас тогтоогдох эсвэл тусад нь verified `TournamentPlacement` proposal; зөвхөн VERIFIED placement тоолно. Tie/unresolved шийдэхгүй; persistence хэрэгтэй бол тусдаа GM/G1 | 7 |
| Хэрэглэгчийн удирдлага | ✔ | — | — | `reports_users` | ❌ | `users` | 3 |
| Мэдэгдэл | ✔ | ✔ | ✔ | `home` (шуурхай мэдэгдэл) | ❌ | M7 (**эхний хувилбар: in-app polling**; push үгүй), M-8 | 7 |
| Статистик | ✔ | ✔ | ✔ | `home`, `athlete_profile` | ❌ | 5 display group: Matches played; Wins; Losses; Games won / Games lost; Game difference. Эдгээр нь яг 6 numeric field; зөвхөн UI-ийн локал нэршил OPEN байж болно. Verified canonical result нэг удаа; Win%, recent-5, ranking, point metrics байхгүй | 5 |
| Өдөр тутмын самбар | ✔ | ✔ | ✔ | `admin_dashboard`, `referee_dashboard`, `home` | ❌ | `dashboard` | 3,4,5 |

### 10.1 Эх шаардлагын баримттай тулгалт (v5.5)

Тулгалтын эх сурвалж: `App архитектур.docx` болон `СОФТ ТЕННИСНИЙ ОНОО БҮРТГЭХ ВЕБ АППЛИКЕЙШН ХӨГЖҮҮЛЭХ ТӨСӨЛ.docx`. Энэ нь шаардлагыг төлөвлөгөөнд тусгасан болохоос implementation authorization биш. `MVP` = эхний хувилбарын scope, `Future/deferred` = MVP-ээс хойш, `OPEN` = нарийвчилсан шийдвэр/шаардлага дутуу; аливаа мөр Phase-ийн G1 болон шаардлагатай GM/GS-ийг орлохгүй.

| Функц / эх шаардлага | Төлөв | Хамрах хүрээ, нөхцөл |
|---|---|---|
| Remember Me | **OPEN** | UI сонголт шаардлагад байна; хадгалах хугацаа, default, logout/revoke болон browser/app restart-ийн зан төлөв батлагдаагүй. Refresh token-ийн хугацаа/хадгалалтыг таамгаар өөрчлөхгүй. |
| Athlete бүртгэлийн бүх талбар | **MVP** | Нэр, овог, төрсөн огноо, хүйс, email, утас, password/confirm password, клубийн талбарууд. Нууц үгийн confirm нь клиент validation; phone нь холбоо барих мэдээлэл болохоос login identifier/SMS OTP биш. Public registration role үргэлж `USER`; Admin/Referee role сонголт public form-д байхгүй. `name`-ийг first/last болгон салгах эсэх, утасны баталгаажуулалт, өгөгдлийн Public/Private DTO нь тодорхой implementation-оос өмнө **OPEN**. |
| Олон category-д Athlete бүртгүүлэх | **MVP** | Нэг Athlete өөр өөр нас/хүйс/ганцаар/хос/холимог/насанд хүрэгчдийн category-д зэрэг бүртгүүлж болно; tournament-level нэг бүртгэлийн unique constraint тавихгүй. Багийн eligibility/composition нь Admin-аар баталж оруулсан тухайн tournament guideline-аар шалгагдана. Нэг category дахь давхардал болон pair member overlap **OPEN**; constraint зохиохгүй. |
| Хосоор бүртгүүлэх, partner invitation | **MVP** | Athlete category сонгож partner урих болон бүртгэлийн төлөв харах урсгал. Invitation accept/decline, expiry, давхар хүсэлт ба хоёр тамирчны зөвшөөрлийн нарийн дүрэм **OPEN**; Q24-ийн бүтэн TeamEncounter team workflow-г дахин нээхгүй. |
| Tournament detail: нэр/огноо/байршил/зохион байгуулагч/удирдамж | **MVP** | Нэр, огноо, байршил, зохион байгуулагч, удирдамж, холбоо барих үндсэн дэлгэрэнгүйг харах/ADMIN удирдах. Fee amount болон fee-payment status энэ мөрөнд хамаарахгүй; schema/API нь Phase 1 болон зөвшөөрөгдсөн GM-ээс хамаарна. |
| Fee amount-ийг харуулах | **OPEN** | Tournament detail-д fee amount харуулах эсэх/аль бүртгэлд хамаарах нь шийдэгдээгүй; MVP2-д UI/API/field идэвхжихгүй. |
| Гадаад сувгийн төлбөр ба ADMIN гараар баталгаажуулах | **MVP requirement** | Онлайн gateway MVP-д холбохгүй; гадаад сувгаар төлсөн төлбөрийг Admin гараар баталгаажуулна; төлбөр баталгаажаагүй оролцогчийг draw-д оруулахгүй. Төлбөрийн нотолгоо, төлөвийн lifecycle, correction/audit дэлгэрэнгүй OPEN тул хэрэгжүүлэхийн өмнө баталгаажуулна. |
| Онлайн төлбөрийн gateway | **Future/deferred (MVP-д үгүй)** | Gateway, санхүүгийн баталгаажуулалт/refund болон compliance шаардлага тусдаа шийдвэр ба зөвшөөрөл хүлээнэ; MVP-д төлбөр автоматаар боловсруулахгүй. |
| Athlete live score, referee name, court information | **MVP** | Public live view-д canonical live score, оноосон referee-ийн нэр, талбай/цагийг харуулна; серверийн liveState-г ашиглана. |
| Server side / service indicator | **OPEN** | Давуулалтын ээлж, талбай солих мэдээлэл нь T1–T8/E1/E3 баталгаажуулалт ба GV-ээс хамаарна; баталгаагүй үед харуулах/автоматаар өөрчлөхгүй. |
| Group standings болон bracket | **MVP — хэсэгчилсэн** | Admin group бүрдүүлэлт/placement-ийг гараар хийнэ. Qualifier count **OPEN — CHAT EVIDENCE UNAVAILABLE** (Q27); D36-ийн “эхний 2” болон 3/4 group pairing нь v5.5-аас өвлөгдсөн, баталгаажаагүй төлөвлөгөөний санал. Qualifier count баталгаажтал advancement/bracket үүсгэхгүй; 5+ group, unequal composition, бусад bye болон D25 unresolved qualifier мөн OPEN. |
| Referee match history | **MVP** | Шүүгч өөрийн өмнө шүүсэн тоглолтын жагсаалт болон баталгаажсан протокол/үр дүн харах (MVP-д багтсан Phase 4/5/6A). |
| Referee activity report (ажилласан цаг, үнэлгээ) | **OPEN** | Тоглолтын тоо бол бодит Match өгөгдлөөс тайлагнаж болно; ажилласан цагийн тооцоолох хил, үнэлгээний эх сурвалж/эрх/нууцлал тодорхойгүй. Эдгээрийг таамгаар тооцохгүй. |
| Admin dashboard | **MVP** | Тэмцээн, тамирчин, тоглолтын төлөв, идэвхтэй court, live match зэрэг бодит API агрегат; mock тоо үгүй. |
| Court management | **MVP** | Court үүсгэх/нэрлэх, идэвхтэй/идэвхгүй болгох, tournament-ийн хуваарьт ашиглах. |
| User activation/blocking | **MVP** | Admin хэрэглэгчийг идэвхжүүлэх/идэвхгүй болгох, эрхээр хамгаалах; public registration нь ADMIN/REFEREE role өөрчлөхгүй. Hard-delete-ийн бодлого өмнөх soft-delete шийдвэрээр хэвээр. |
| Random draw | **OPEN; MVP mode биш** | D35-ын хоёр MVP mode-д random draw ашиглахгүй. Single elimination-д Admin manual bracket position өгнө; group+knockout-д бүлэг/бүрэлдэхүүн гараар онооно. Random draw-г тусад нь шаардах эсэх OPEN; давтан draw, history, publish, published draw өөрчлөх/undo-ийн журам мөн OPEN тул endpoint/UI ажиллахгүй. |
| Manual draw / bracket placement | **MVP** | D35: single elimination-д Admin оролцогчдыг bracket slot-д гараар байрлуулж, систем зөвхөн шийдэгдсэн slot arrangement-оор bracket үүсгэнэ; group+knockout-д Admin group үүсгэж, team бүрийг гараар байрлуулна. Validation нь category/registration consistency-г шалгана. Publish болон published placement өөрчлөх/undo журам OPEN. Bye/оролцогчдын бусад хэмжээний дүрэм тодорхойгүй бол үүсгэлтийг блоклож, таамаглахгүй (M-16/Q29). |
| Ranking-based seed | **Future/deferred** | Ranking MVP биш; seed-ийг ranking-аар эрэмбэлэхгүй, `RankingEntry`/ranking API/UI нэмэхгүй. |
| 3/4/5 тамирчинтай group | **OPEN — хэсэгчилсэн** | 3 эсвэл 4 бүлгийн knockout pairing D35-д шийдэгдсэн. Харин group доторх athlete/team count 3/4/5, group тоо, unequal composition, remainder ба round-robin/bye-ийн үүсгэлтийн логик тодорхойгүй хэвээр; таамаглан бүлэг үүсгэхгүй. |
| Medal report болон club medal summary | **MVP — зөвхөн verified placement** | Phase 7 нь verified canonical result болон албан bracket-аас тогтоогдсон эсвэл эрх бүхий хүн баталсан placement-ээс л тайлан гаргана. Placement verification workflow болон tie/unresolved нөхцөл OPEN; тэнцсэн/тогтоогдоогүй байр медаль болон club summary-д автоматаар орохгүй. Хадгалах хүснэгт шаардлагатай бол `TournamentPlacement` зөвхөн schema proposal, M6b/M7-оос тусдаа GM/G1 шаардлагатай. |
| Coach protest эрх | **OPEN** | Шаардлага тамирчин эсвэл дасгалжуулагч гэж заасан. Одоогийн DB role-д Coach байхгүй; Coach-ийг USER-ээр таних/club-аар эрх олгох, хэн нэгний өмнөөс гомдол гаргах эрх ба аудитын бодлого Q21 болон Q1-ийн тодорхой gap шийдэгдэх хүртэл нээлттэй. |
| Referee incident report | **MVP** | D37 finish flow-д “Энэ тоглолтод зөрчил гарсан уу?” prompt, тайлбарыг Admin-д илгээх/харах. Энэ нь M-6 Protest биш. Report нь result confirmation-ийг хориглох эсэх OPEN. |
| Referee өөрөө match авах | **MVP** | D34 self-claim; нэг match-ийг нэг referee хариуцна, backend/DB race хамгаалалттай. License/rank eligibility, нэг referee-н simultaneous match count, unclaim нь OPEN. |
| WO / RET / DQ referee outcome | **MVP-д байхгүй** | D40-өөр finish UI/API эдгээрийг үр дүнгийн сонголт болгохгүй. Existing `MatchStatus` enum/legacy data-г устгах migration хийхгүй; үлдсэн historical lifecycle OPEN. |

---

## 11. Хөгжүүлэлтийн үе шатууд (Phase 0–8)

> Үе шат бүр **өмнөх үе шатын "Дууссан гэж үзэх шалгуур" хангагдаж, таны зөвшөөрөл авсны дараа** эхэлнэ. DB migration бүр тусдаа зөвшөөрөлтэй.

---

### Phase 0 — Архитектур, аюулгүй байдал, бэлтгэл

**Зорилго:** Аюулгүй, тохиргоотой, шалгагдсан суурь. Нууц/код ил байх эрсдэлийг арилгах. DB schema-д ХҮРЭХГҮЙ.

**Хийх ажлууд**
1. Phase 0-д шаардагдах шийдвэрүүдийг §14-өөс шалгах; Admin/Referee/Athlete-ийн үндсэн scope-ийг хадгалж, нарийвчилсан requirement тулгалтаар гарсан тодорхой gap-ийг л бүртгэх. Phase 1–8-ын бусад OPEN асуудлыг тухайн workflow эхлэхээс өмнө шийдүүлэх; M-1/M-2 материал цуглуулах.
2. Monorepo шийдвэрийг дагаж root git history/workspace бүтэц болон `.gitignore`-ийг шалгах; gitleaks.
3. Backend config: `ConfigModule` + env validation; **S3** (JWT secret env), **S4** (ValidationPipe + бүх inline body → DTO), **S2** (register role хаах), **S1** (user select allowlist), **S5(a,b)** (глобал guard, `@Public`), `HttpExceptionFilter`, helmet, throttler, CORS whitelist (§3.4), `/health`.
4. Bootstrap script Phase 0 ажлын хүрээнд бичигдэхгүй; зөвхөн **Phase 0 G1 болон Phase 1 G1-ийн дараа** Phase 1-д бичихээр төлөвлөнө (§11 Phase 1). Production bundle ID/store signing-ийг Q15 шийдэгдсэний дараа л эцэслэнэ; Phase 0-д development App ID ашиглаж болно.
5. Flutter: `lib/core/` бүтэц, `ApiConfig` (`--dart-define`), `config/*.json`, Flutter version pin, `analysis_options.yaml` чангатгах.
6. Inter нэг font family-г Монгол кирилл/англи текст болон `tnum`-ээр рендерлэж шалгах; PDF/export-д ашиглах боломжийг батлах.
7. Платформын тохиргоо: Android main manifest `INTERNET`, debug network security config, iOS `Info.plist` (ATS dev), web `index.html` (title/description/manifest), development app ID. Production bundle ID/store signing нь Q15-ийн шийдвэр хүртэл OPEN (M-10).
8. CI скелетон (analyze/test/build). iOS-ийн macOS runner (M-11).
9. `@prisma/client`-ийг `dependencies` руу, `prisma.config.ts` нийцэл (X14).
10. E1 (ISTF-ийн одоогийн хувилбарын огноо) ба E3 (Монголын холбооны журам)-ыг **лавлах хүсэлт** бэлтгэх (хариу хүлээх — ScoringEngine **хориотой** хэвээр, §9.1); T1–T8-ийг `ruleConfig`-д `null` гэж тэмдэглэх баримт (код биш).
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
- [x] G0 болон Phase 0 G1 олгогдсон. E1/E3 Phase 0-ийн урьдчилсан нөхцөл биш; 6B/GV-ийн урьдчилсан нөхцөл хэвээр.
- [ ] S1–S6-ийн бүх шаардлага баталгаажаагүй: одоогийн unit/e2e тестүүд local болон GitHub CI-д ногоон ч schema-д `User.isActive` байхгүй тул идэвхгүй хэрэглэгчийн шалгалт нээлттэй. Gitleaks CI амжилттай.
- [x] Backend build, unit test (9 suite / 17 test), e2e (7 test) ногоон.
- [x] `flutter analyze`, 3 widget test, web build ногоон.
- [x] Android release APK local build амжилттай; GitHub CI Android build-д `android.permission.INTERNET` шалгалт мөн ногоон.
- [x] GitHub Actions CI run #2 бүх job-оор ногоон: Gitleaks, backend build/unit/e2e, Flutter analyze/test/web/Android, iOS no-codesign build.
- [x] Prisma schema validate болон `prisma generate` амжилттай; backend build мөн шинэ client-тэй амжилттай.
- [x] Phase 0-д schema, migration, seed өөрчлөөгүй/ажиллуулаагүй.

**Явцын тэмдэглэл:** Phase 0-ийн backend аюулгүй байдал, Flutter/platform тохиргоо, font test болон CI workflow-ийн өөрчлөлт хийгдсэн. Android release APK, Prisma generate, backend build амжилттай; backend `/health` HTTP 200 хариулсан. GitHub Actions [run #2](https://github.com/tukatulga666-ui/soft_tennis_app/actions/runs/42942306275) бүх job-оор ногоон. Phase 0 хаагдахад `User.isActive` талбаргүйгээс идэвхгүй хэрэглэгчийн шалгалт шийдэгдээгүй хэвээр. Flutter preview-д DTD hot restart `Bad state: No element` гэж бүтэлгүйтсэн; runtime error query-д алдаа илрээгүй.

---

### Phase 1 — Backend болон Database

**Зорилго:** §7-ийн schema өргөтгөл, §8-ын суурь API (auth, users, clubs, courts, registrations, referees), RBAC resource-level, audit.

**Хийх ажлууд**
1. **Migration зөвшөөрөл** (§7.1, §7.3, §7.5): GM бүр тусдаа: backup → `--create-only` → SQL review → dev/test. Санал болгосон дараалал: M0/M1 → M6a/M2a → M3a-1 expand → M3a-2 backfill → app compatibility validation → M3a-3 contract → M5. M3a backfill-аас өмнө хуучин `status`/шинэ `statusV2` синхрончлох dual-write/read эсвэл түр write-freeze сонголтыг шийдэж, backup/rollback ба compatibility test-ээр батална; сонголтгүйгээр backfill эхлүүлэхгүй (§7.5). M4 Phase 6-д, M6b/M7 Phase 7-д тусдаа GM; M3b зөвхөн Q24=YES, тусдаа GM. M2R үүсгэхгүй. M3a-3 зөвхөн зөвшөөрөгдсөн backfill бүрэн, unknown status quarantine шийдэгдсэн, хуучин/шинэ талбар compatibility validation давсан, код шинэ багана уншдаг болсны дараа.
2. Auth: refresh rotation, logout, email OTP forgot/reset (provider Q23, OTP policy Q25 OPEN), change-password, lockout, `/me`.
3. `users`, `athletes`, `clubs`, `courts`, `registrations`, `referees` модулиуд (CRUD + эрх).
4. `AuditLog` interceptor/service.
5. Бизнес алдаа 4xx, `MatchStatus` enum шилжилт + код.
6. Bootstrap script зөвхөн Phase 0 G1 ба Phase 1 G1 олгогдсоны дараа бичигдэнэ. Тусгаарлагдсан test DB, shared development DB, staging DB, production DB-ийн execution бүр өөрийн тусгай GS-тэй байна; аль нэг орчны GS бусдад үйлчлэхгүй. Production-д ADMIN үүсгэхэд production-scope GS болон deployment owner-ийн нэмэлт approval хоёул шаардлагатай. Нууц утга environment/secret manager-д байна; Git/code/log-д оруулахгүй.
7. Swagger (dev), DTO-ууд, pagination стандарт.
8. Bracket advancement-ийг `nextMatchId/nextMatchSlot` дээр суурилуулахаар бэлтгэх; `PATCH /matches/:id/result` нь canonical result use case байна. Legacy `PATCH /score` нь зөвхөн adapter, тусдаа logic байхгүй.

**Өөрчлөгдөх файлууд:** `prisma/schema.prisma`, `prisma/migrations/*` (**шинээр нэмэгдэнэ, init-г хөндөхгүй**), `prisma/seed.ts`, `src/auth/**`, шинэ `src/{users,athletes,clubs,courts,registrations,referees,audit,mail}/**`, `src/match/**`, `src/tournament/**`, `src/team/**`, `package.json`, `test/**`.

**API endpoint:** §8.1, §8.2 (registrations, courts, PATCH/DELETE), §8.3 (referees, claim суурь), `GET /clubs`, `GET /athletes`.

**Database өөрчлөлт:** M0, M1, M6a, M2a, M3a (expand/backfill/contract — гурван тусдаа GM), M5 (partial unique index) (§7.2, §7.3, §7.5). **M2R (чансаа), M4 (MatchEvent), M6b, M7, M3b энд ОРОХГҮЙ.** Бүх багц **хэрэгжүүлэхээс өмнө тусад нь GM зөвшөөрөл**; migration ажиллуулах нь энэ төлөвлөгөөний хүрээнд хориотой.

**UI дэлгэцүүд:** Байхгүй (Swagger/Postman collection-оор шалгана).

**Тестлэх арга:** Jest unit (service), e2e (тусдаа тест DB, migration-г шинэ DB дээр эхнээс нь ажиллуулах), эрхийн матриц, refresh token эргэлт/хулгайлагдсан token илрүүлэлт, rate-limit, migration-ийн **upgrade тест** (init-ийн өгөгдөлтэй DB → шинэ schema → өгөгдөл хадгалагдсан), backfill-ийн зөв байдал (зөвшөөрсөн status mapping-ууд амжилттай; unknown status илэрвэл backfill fail/зогсож quarantine/manual review үүснэ, `0`/default болгон хувиргахгүй; шийдвэрлэсний дараа л үргэлжилнэ), сонгосон `status`/`statusV2` synchronization strategy-ийн rollout, зөрүү илрүүлэлт, rollback болон compatibility validation; **M5-ийн partial unique index (нэг тоглолтод хоёр идэвхтэй MAIN оруулахад DB татгалзана)**, Public/Private DTO e2e (§6.1).

**Болзошгүй эрсдэл:** enum backfill өгөгдөл алдах (backup + dry-run); unknown status quarantine шийдэгдэхгүй бол backfill/contract зогсох; status synchronization strategy сонгоогүй/алдаатай бол `status` ба `statusV2` зөрөх; M3a-3 (contract) буцаагдахгүй; багийн бүтэн workflow-ийн Q24 OPEN → зөвхөн тухайн боломж блоклогдох; Prisma 5.22 + `prisma.config.ts`; partial unique index/CHECK/trigger нь Prisma schema-д илэрхийлэгдэхгүй → drift шалгалт (shadow DB); `AuditLog` өсөлт; mail provider-гүйгээр сэргээх тест.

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

**Зорилго:** Админ бүх удирдлагын функц: тэмцээн/category, бүртгэл, D35 draw modes, хуваарь, талбай, optional referee assignment, хэрэглэгч, самбар.

**Хийх ажлууд**
1. Admin shell (sidebar), `admin_dashboard` (агрегат `GET /dashboard/admin`: тамирчин, тэмцээн, өнөөдрийн тоглолт, талбайн ачаалал, live).
2. Тэмцээний CRUD + төлөв удирдлага (`tournaments_1/2`); нэг Tournament-д олон `TournamentCategory` удирдах ба registration/match-ийг зөв category-д холбох schema санал §7.2-т. Q24-ийн TeamEncounter workflow-г энэ нь нээхгүй.
3. Бүртгэл батлах/татгалзах; нэг Athlete олон category-д бүртгүүлэхийг зөвшөөрөх; баг/хосын шалгалтыг Admin-аар баталсан tournament guideline-д тулгах. Partner invitation-ийн edge case Q1 OPEN. Бүлгийн тоо/бүрэлдэхүүнийг дурын 3/4/5 сонголтоор автоматаар тогтоохгүй; D35 group mode-д Admin group болон team placement-ийг гараар үүсгэнэ. **Fee amount display OPEN** хэвээр; гадаад сувгаар хийсэн төлбөрийг Admin гараар батлах, төлбөр баталгаажаагүй оролцогчийг draw-оос хасах шаардлага төлөвлөгөөнд байна. Онлайн gateway MVP-д орохгүй; төлбөрийн нотолгоо/lifecycle-ийн нарийвчилсан шийдвэр OPEN.
4. **D35 draw mode:** Admin нэгийг сонгоно. (a) Single elimination: баг/оролцогчийг bracket position-д гараар байрлуулж, Bye-г Admin гараар тохируулна; duplicate team, omitted team, self-match-ийг үүсгэхээс хамгаална. Зөвхөн шийдэгдсэн, бүрэн slot arrangement-аар bracket үүсгэнэ; оролцогчдын тоо/bye/slot-ийн дүрэм тодорхойгүй бол автоматаар шийдэхгүй, үүсгэлтийг блоклоно (M-16/Q29); random draw үгүй. (b) Group + knockout: Admin бүлгүүдээ гараар үүсгэж, баг бүрийг гараар байрлуулна. Qualifier count Q27 **OPEN — CHAT EVIDENCE UNAVAILABLE** тул advancement/bracket үүсгэхгүй. 3/4 бүлгийн pairings болон D36-д байсан “эхний 2” нь v5.5 төлөвлөгөөний баталгаажаагүй санал; шууд чат нотолгоо олдож батлагдах хүртэл ажиллуулахгүй. 5+ бүлэг, бүлгийн/оролцогчийн тооны бусад хэлбэр, тэгш бус бүрэлдэхүүн, бусад bye мөн OPEN. **Random draw** нь эдгээр MVP mode-д ашиглагдахгүй; тусдаа random draw шаардлага OPEN. Давтан өөрчлөлт/history/publish/published bracket-г засах/буцаах журам мөн OPEN.
5. Хуваарь: талбай, цаг, давхцлын шалгалт (`match_schedule`, `match_setup`).
6. Шүүгчийн удирдлага (`referee_management`); REFEREE эрхийг Super Admin баталгаажуулна (approval workflow-ийн нарийвчилсан төлөв/API OPEN); ADMIN assignment боломжтой боловч заавал биш (D34). Referee self-claim Phase 4-тэй; activity report-д бодит match count харуулах, ажилласан цаг/үнэлгээг OPEN нөхцөл шийдэгдтэл тооцохгүй.
7. Хэрэглэгчийн удирдлага (role өөрчлөх, идэвхжүүлэх/идэвхгүй болгох) (`reports_users` хэрэглэгч хэсэг).
8. Mobile/desktop adaptive хүснэгт, форм валидаци, optimistic UI-гүй (аюулгүй) шинэчлэлт.
9. **ADMIN result workflow:** `PATCH /matches/:id/result` нь `gamesWonTeam1/2`, `bestOfGames`, `reason`, `expectedVersion` авч `PENDING` canonical MatchResult үүсгэнэ; winner-ийг D33-ын ялалтын босгоор сервер тооцно, ADMIN verify/reject хийж audit-д хадгална. Баталгаажих хүртэл статистик/standings/bracket-д орохгүй. Correction шинэ revision үүсгэж, re-verification хүртэл өмнөх verified pointer үргэлж хүчинтэй. Referee-ийн D37 finish result нь энэ contract-ийг хэрэглэвч шүүгчийн ил тод confirmation-оор шууд `VERIFIED` болох тул ADMIN дахин батлахгүй (§8.4). Legacy `PATCH /matches/:id/score` зөвхөн ADMIN entry use case adapter; D40 WO/RET/DQ-г сонголт болгохгүй, X–0 гэж автоматаар хувиргахгүй.
10. Playoff qualification-ийн тоо болон pairing нь Q27 **OPEN — CHAT EVIDENCE UNAVAILABLE** тул одоогоор шийдэгдээгүй; qualifier count шийдэгдэж баталгаажтал bracket үүсгэлтийг блоклоно. v5.5 дахь D36 “яг 2”, 3/4 бүлгийн pairing нь одоогоор хэрэгжүүлэх баталгаатай шийдвэр биш. D25 tie-break-аар шийдэгдээгүй qualifier байвал мөн bracket-ийг блоклоно. 5+ бүлэг, бүлгийн бусад тоо/бүрэлдэхүүн болон bye OPEN; эдгээрт систем таамаглахгүй.
11. Single-elimination bracket-ийг Admin-ын гараар байрлуулсан, бүрэн бөгөөд шийдэгдсэн slot-уудаас үүсгэнэ; шаардлагатай slot/bye-ийн дүрэм OPEN бол үүсгэлтийг блоклоно. Group mode-ийн 3/4 group bracket нь D35 pairing болон баталгаажсан үр дүнгээр дараагийн slot-уудыг холбоно. `nextMatchId/nextMatchSlot` ашиглана; bye-ийн бусад нөхцөл OPEN, автоматаар шийдэхгүй.

**Өөрчлөгдөх файлууд:** `lib/features/{admin,tournaments,schedule,referees,users}/**`, `lib/screens/admin/admin_dashboard_screen.dart` (дахин бичих), `lib/screens/match/{match_schedule,match_setup}_screen.dart`, `lib/screens/tournaments/*`, `lib/screens/referee_management_screen.dart`; backend `src/{tournament,team,match,courts,registrations,referees,users,dashboard}/**`.

**API endpoint:** §8.2 (бүгд), §8.3 (`POST /matches`, `PATCH schedule`, optional ADMIN referee assignment), `GET /users`, `PATCH /users/:id/role|active`, `GET /dashboard/admin`, `POST /tournaments/:id/matches/generate`, `PATCH /matches/:id/result`, `POST /matches/:id/verify`, `POST /matches/:id/reject`, `GET /matches/:id/incident-reports` (ADMIN result workflow/incident viewing).

**Database өөрчлөлт:** Шинэ migration **байхгүй** (Phase 1-ийн M3a/M5-ыг ашиглана); M3b батлагдсан бол түүний хэрэгжүүлэлт энд.

**UI дэлгэцүүд:** `admin_dashboard`, `tournaments_1/2`, `groups_draws`, `match_schedule`, `match_setup` (match бүрийн Best-of selector), `referee_management`, `incident_reports`, хэрэглэгчийн жагсаалт/дэлгэрэнгүй, `result_entry`, `result_verification` (ADMIN entry/verify/reject/correction).

**Тестлэх арга:** Widget/golden (3 breakpoint); e2e: Admin tournament/category/registration; нэг Athlete өөр category-д бүртгүүлэх; D35 single-elimination manual placement ба random draw хийгдэхгүй; group mode-д бүлэг/бүрэлдэхүүн гараар үүсгэх, 3/4 бүлгийн pairings яг D35-тай нийцэх; 5+ group/bye/unresolved qualifier дээр автомат bracket үүсэхгүй; давтан draw/history/publish/published-draw өөрчлөх болон random draw OPEN хэвээр, MVP flow биш; fee scope OPEN тул идэвхгүй; ADMIN entry→verify/reject→correction→re-verify, D33 winner computation, verified хүртэл статистик/standings/bracket өөрчлөгдөхгүй, pending correction үед өмнөх pointer хэвээр, audit ба transaction rollback; ADMIN assignment optional; authorization болон FK consistency.

**Болзошгүй эрсдэл:** Q24-өөс хамаарах M3b багийн бүтэн workflow MVP scope-д батлагдаагүй; хуваарийн алгоритм (давхцал, амралтын хугацаа); том хүснэгтийн гүйцэтгэл (pagination); ADMIN-ийн буруу үйлдэл (устгах) → soft delete + audit; desktop layout-ын ажлын хэмжээ.

**Дууссан гэж үзэх шалгуур:** [ ] Админ бүх урсгалыг UI-аас mock-гүй гүйцэтгэнэ; [ ] Stitch admin дэлгэцтэй 3 breakpoint-д нийцнэ (хяналтын жагсаалт); [ ] Эрхийн сөрөг тест ногоон; [ ] Audit log-д админ үйлдэл бүртгэгдсэн.

---

### Phase 4 — Referee

**Зорилго:** Шүүгч өөрийн match-аа жагсаалтаас сонгож өөрөө хариуцах, мөн өөрийн хуваарь/түүхийг удирдах. D34-өөр ADMIN урьдчилан assignment хийх шаардлагагүй; нэг match-ийг нэг referee авна.

**Хийх ажлууд**
1. `referee_dashboard` (`GET /dashboard/referee`): available match list, өөрийн авсан тоглолт, өнөөдрийн хуваарь, бодит activity.
2. `GET /matches/available`-аас сонгож `POST /matches/:id/claim` хийх; DB unique guard болон нэг backend transaction дотор assignment + `mainRefereeId` холбоосыг үүсгэнэ. Давхар request/race үед нэг нь л амжилттай, бусад нь `409 ALREADY_CLAIMED`; Admin assignment байж болох ч заавал урьдчилсан алхам биш. Claim цуцлах/unclaim, нэг referee-д нэгэн зэрэг зөвшөөрөх match-ийн тоо болон licensing/eligibility дүрэм OPEN — тэдгээрийг таамаглаж UI/API нээхгүй.
3. Шүүгчийн профайл; лиценз/зэрэглэлийн мэдээлэл нэмж шалгах шалгуур OPEN, eligibility gate болгож хэрэглэхгүй.
4. Томилгооны мэдэгдэл (Phase 7-тэй холбоно — энд in-app badge).
5. Өөрийн хуваарь, тоглолтын түүх (суурь).

**Өөрчлөгдөх файлууд:** `lib/features/referees/**`, `lib/screens/referee_dashboard_screen.dart`; backend `src/{referees,match}/**` (atomic self-claim, optional ADMIN assignment, assigned/claimed match guard).

**API endpoint:** `GET /dashboard/referee`, `GET /matches?mine=true`, `GET /matches/available`, `POST /matches/:id/claim`, `GET/PATCH /referees/:id`; optional ADMIN endpoints `POST /matches/:id/referees`, `DELETE /matches/:id/referees/:refereeId` нь Phase 3. `DELETE claim`/unclaim lifecycle OPEN. Claim endpoints зөвхөн Phase 4-ийн тусдаа G1 болон GM-M5 зөвшөөрлийн дараа идэвхжинэ; энэ нь Q22 OPEN гэсэн үг биш.

**Database өөрчлөлт:** Шинэ migration байхгүй (M5 Phase 1-д, нэг идэвхтэй MAIN-ийн partial unique index-тэй). ISS-CLAIM/Q22 дүрмээс хамаарч `RefereeAssignment.status`-ийн утга нэмэгдэж болзошгүй — тэгвэл тусад нь зөвшөөрөл.

**UI дэлгэцүүд:** `referee_dashboard` (зөвхөн ADMIN-аас оноосон тоглолт), шүүгчийн профайл. `available_matches`/`claim_match` Q22 шийдвэр ба тусдаа G1 хүртэл UI биш.

**Тестлэх арга:** хоёр referee нэг match-ийг зэрэг claim хийх race test (зөвхөн нэг success, бусад `409`); optional Admin assignment; MAIN assignment, `mainRefereeId`, `activeScorerId` болон lease consistency; эзэмшигч биш scorer write хориг (403/409); widget/golden Android/iOS/Web.

**Болзошгүй эрсдэл:** qualification/license eligibility ба claim cancel/release дүрэм OPEN; нэг referee олон overlapping match claim хийх хязгаар тодорхойгүй; atomic claim race.

**Дууссан гэж үзэх шалгуур:** [ ] referee жагсаалтаас match сонгож авна; [ ] нэг match-д ганц active referee/scorer DB/backend-ээр баталгаатай; [ ] concurrent claim race test ногоон; [ ] optional ADMIN assignment хэвийн; [ ] Stitch `referee_dashboard`-тай нийцсэн. Implementation нь тусдаа Phase 4 G1/GM-M5 хүлээнэ.

---

### Phase 5 — Athlete (чансаагүй; баталгаажсан үр дүнгийн статистик)

**Зорилго:** Тамирчны нүүр, профайл, клуб, бүртгэл, хуваарь, түүх, баталгаажсан үр дүнгээс тооцсон 5 display group/6 numeric statistic: Matches played; Wins; Losses; Games won / Games lost; Game difference. Зөвхөн UI-ийн локал label шаардлагатай бол OPEN. **Чансаа бүхэлдээ MVP-ээс хасагдсан** (future/deferred).

**Гүйцэтгэх дараалал:** MVP 4-д, Admin болон Referee/Live Scoring үндсэн урсгалын дараа. Шаардлага хангасан өгөгдөлгүй үед бодит хоосон төлөв харуулна; mock статистик үүсгэхгүй.

**Хамаарал (тодорхой):**
| Phase 5-ийн хэсэг | Юунаас хамаарна | Хоосон/дутуу үед |
|---|---|---|
| Профайл, клуб, бүртгэл, хуваарь | Phase 1 (M1, M2a, M3a `Registration`), Phase 3 (тэмцээн, хуваарь) | Empty state (mock биш) |
| **Статистик — баталгаажсан match result** | Admin-ийн баталгаажсан үр дүн эсвэл 6A-ийн `MatchEvent`-ээр бүртгэж, verify хийсэн canonical result. Анхны pending result тооцогдохгүй; correction pending үед өмнөх verified result хүчинтэй хэвээр, шинэ correction verify болсны дараа л орлоно | Хангалттай үр дүн байхгүй бол empty state |
| **Статистикийн бүлэглэл** | Бүтэц шийдэгдсэн: 5 display group — Matches played; Wins; Losses; Games won / Games lost; Game difference. Нийт яг 6 numeric field; `Games won / Games lost` нь хоёр талбартай нэг бүлэг. Зөвхөн эдгээрийн Монгол/англи UI label-ийн эцсийн найруулга OPEN байж болно. | Статистикийг шийдсэн 5 бүлэг/6 талбараар тооцож харуулна; display label-ийг таамгаар батлахгүй |
| **`MatchEvent` ба үр дүнгийн эх сурвалж** | Зөвхөн тухайн match-ийн одоогийн хүчинтэй, хамгийн сүүлд баталгаажсан canonical totals-ийг нэг удаа тоолно. `MatchEvent` нь audit/rebuild source; verified Match totals-той давхар нэмэхгүй. Undo хүчингүй event-ийн үр нөлөөг хасна; ADMIN correction өмнөх verified үр дүнг орлоно | Event ба verified result зөрвөл статистикийг чимээгүй тооцохгүй; integrity алдаа/шалгах төлөв |
| **TeamEncounter parent ба child match** | Багийн бүтэн workflow, `TeamEncounter`-ийн семантик болон athlete statistic-д child rubber-ийг тоолох эсэх нь Q24/M3b-ээс хамаарч OPEN. Parent tie-г athlete-ийн бодит match мэт тоолохгүй; нэг бодит child match-ийг parent aggregate болон child result-оор давхар тоолохгүй. Q24/M3b шийдэгдэх хүртэл team encounter-оос athlete statistic гаргахгүй | Team workflow statistic-ийг тодорхой бус үед хойшлуулна; individual verified match statistic хэвийн үргэлжилнэ |
| Чансаа | Эхний хувилбарт байхгүй | Ranking statistic/API/UI гаргахгүй |

**Хийх ажлууд**
1. `home` (`GET /dashboard/athlete`): ирэх тоглолт + countdown, шууд оноо, хувийн статистик, онцлох тэмцээн, шуурхай мэдэгдэл.
2. `athletes` жагсаалт, `athlete_profile` (клуб, түүх, result-based статистик), өөрийн профайл засах (avatar). **Чансааны багана/карт байхгүй.**
3. Тэмцээнд бүртгүүлэх урсгал (`tournaments_1`: ангилал, хос санал болгох).
4. `schedule` (Миний тоглолт / Бүгд / Шууд), `match_history`.
5. **Статистик** (`StatsService`; `GET /stats/athletes/:id`, `/stats/tournaments/:id`): 5 display group — Matches played; Wins; Losses; Games won / Games lost; Game difference — нийт яг 6 numeric field (`Games won` ба `Games lost` тус тусдаа талбар). Баталгаажсан/verified canonical `MatchResult`-ээс тооцно; 6A `MatchEvent` нь аудит эх сурвалж, undo compensation-ууд туссан хүчинтэй verified projection-г л тооцно. Бүлгийн бүтэц OPEN биш; зөвхөн UI label-ийн найруулга OPEN байж болно. Win percentage, recent-5, point statistics, ranking болон дүрмээр таамагласан walkover/DQ mapping байхгүй. Дубль тоглолтын нэг бодит match-ийн үр дүнг оролцогч бүрт нэг удаа тоолно. `TeamEncounter` parent/child counting нь Q24/M3b шийдэгдтэл OPEN; parent aggregate-г match гэж нэмж тоолохгүй, нэг child rubber-ийг давхар тоолохгүй.

**Өөрчлөгдөх файлууд:** `lib/features/{athletes,profile,schedule,stats}/**`; backend `src/{athletes,stats,dashboard}/**`. `rankings` модуль MVP scope-д байхгүй.

**API endpoint:** `GET /dashboard/athlete`, `GET/PATCH /me`, `POST /me/avatar`, `GET /athletes`, `GET /athletes/:id`, `GET /stats/athletes/:id`, `GET /stats/tournaments/:id`, `POST /tournaments/:id/registrations`, `GET /matches?mine=true`, `GET /matches/history`. (**`GET /rankings` байхгүй.**)

**Database өөрчлөлт:** Шинэ migrationгүйгээр M0/M2a/M3a/M4-ийн баталгаажсан үр дүнг уншина. `RankingEntry` үүсгэхгүй. Статистикийн cache/materialized view одоо төлөвлөгдөөгүй; шаардлага гарвал тусдаа GM. Avatar хадгалалт/hosting нь Phase 0 шийдвэр.

**UI дэлгэцүүд:** `home` (**чансааны карт/#3 мэдээлэл ҮГҮЙ**), `athletes` (чансааны багана **үгүй**), `athlete_profile`, `schedule`, `match_history`, `tournaments_1` (бүртгэл).

**Тестлэх арга:** e2e: register→approval→schedule; public/private DTO (бусдын email/төрсөн өдөр/лиценз нууцлал); statistics unit test нь тогтоосон 5 display group/6 numeric field, verified-only, W/L/game totals, difference, undo нөлөө, ADMIN correction хуучин үр дүнг орлох, doubles-ийн athlete бүрт нэг удаагийн тоолол, unverified/unknown outcome-г тооцохгүй байхыг шалгана. Нэг match-ийн event log ба canonical totals-ийг давхар тоолохгүйг regression test хийнэ. TeamEncounter-ийн athlete counting-ийг Q24/M3b шийдвэрээс өмнө идэвхжүүлэхгүйг шалгана. Empty state, golden mobile/tablet.

**Болзошгүй эрсдэл:** Хувийн мэдээлэл (утас/төрсөн огноо) задрах — public DTO; зургийн хадгалалт/хэмжээ; статистикийн query-ийн гүйцэтгэл (индекс, pagination); Phase 6A-ээс өмнө өгөгдөл зөвхөн ADMIN гар оруулгаас (цөөн); Stitch `home` дэх чансааны элементийг хасахад дизайны зөрүү (X-тэмдэглэл: чансаагүй хувилбарыг та батална).

**Дууссан гэж үзэх шалгуур:** [ ] Profile/schedule/statistics бодит API-тай; [ ] Зургаан статистик verified result/event-ээс зөв тоологдож, undo давхар тооцохгүй; [ ] Ranking API/schema/UI/mock байхгүй; [ ] Private DTO тест ногоон; [ ] Empty state болон Stitch layout нийцсэн.

---

### Phase 5R — Чансаа (future/deferred; MVP биш)

Чансааны томьёо батлагдаагүй бөгөөд ranking нь MVP scope-оос хасагдсан. Энэ төлөвлөгөөнд Phase 5R-ийн гүйцэтгэх даалгавар, API, database model, UI, migration, test requirement байхгүй. Ирээдүйд шаардвал томьёо/эх сурвалж, хамрах хүрээ, dependency-г шинээр шийдэж, шинэ төлөвлөгөө ба зөвшөөрлийн хаалгаар оруулна; Q16 шаардлагагүй болсноор MVP блоклогдохгүй.

---

### Phase 6 — Тэмцээн, оноолт, live scoring (v5.5: 6A түр deliverable / 6B 🔒 / 6C deferred)

**Зорилго:** **Match start · 6A manual game result · 6B point add 🔒 · Undo · Live score · referee finish confirmation · verified winner advancement.** 6B-ийн point-level engine болон нэмэлт дүрмийн event-үүд GV-ээс өмнө хаалттай. 6A нь game-level бүртгэл, D33-ын батлагдсан per-Match Best-of формат дээр суурилна.

> ⛔ **ScoringEngine хориотой:** ISTF-ийн одоогийн дүрмийн эх сурвалж/огноо (E1), Монголын холбооны журам (E3), T1–T8-ийн шийдвэр, GV-1…GV-7 бүгд хангагдаж, GV тодорхой олгогдохоос өмнө 6B-ийн engine, `POINT` API/UI огт бичихгүй. 6A нь point scoring биш, G1 + GM-M4-өөр тусад нь зөвшөөрөгдөх game-result бүртгэл юм. Энэ нь Phase 6 зөвшөөрөл олгосон гэсэн үг биш.

**Орох нөхцөл (6.0):** Phase 6-ын тусдаа G1; GM-M4; M3a-3 ба M5 ажилласан; §9.3 safeguards хэрэгжиж шалгагдсан; Phase 3 Admin (тэмцээн/хуваарь/canonical result), Phase 4 Referee self-claim/scorer үндсэн урсгал ажиллаж байгаа. Q24 шийдэгдээгүй үед TeamEncounter бүрэн workflow-г нээхгүй.

**Хийх ажлууд**

*6A — Game-түвшний үндсэн урсгал (дүрмийн хөдөлгүүргүй):*
1. `MatchEvent`, scorer lease, `expectedVersion` CAS, `clientEventId` идемпотент (§9.3), **event+`liveState`+`version` нэг DB transaction**, `sync-check` — backend.
2. `start` → referee `GAME_RESULT`-ээр game winner-үүдийг гараар бүртгэнэ (point/p1/p2 scoring биш) → `UNDO` compensation. `bestOfGames` 3/5/7/9-ийн `ceil(N/2)` босгыг хүрсэн үед finish confirmation prompt харуулна; referee баталснаар canonical MatchResult шууд `VERIFIED`, standings/bracket нэг transaction-д шинэчлэгдэнэ. ADMIN давхар батлахгүй. D37 incident report-ийг optional тусдаа үйлдлээр ADMIN-д илгээнэ; report confirmation-г блоклох эсэх OPEN. ADMIN correction нь шинэ PENDING revision ба ADMIN re-verification-тай, өмнөх verified үр дүн хүчинтэй хэвээр (§8.4).
3. `GET live` (polling, `sinceVersion`, `ETag`) — game-ийн тоо, төлөв, `version`; `LiveMatchRepository` (polling: 2–5с, lifecycle pause/resume, backoff); WebSocket-д шилжих интерфэйс (D7).
4. Referee-confirmed result → `nextMatchId/nextMatchSlot`-ийн дараагийн bracket team-ийг нэг transaction-д шинэчилнэ; ADMIN correction re-verification ч bracket projection-г атомик солино. Standings D25 дарааллаар. Group knockout нь зөвхөн D35-ын 3/4 group зураглалаар үүснэ; D25-аар unresolved qualifier болон бусад group/bye edge case дээр автоматаар таамаглахгүй.
5. Flutter: `live_scoring` (game-түвшний том товчнууд, undo, finish), `live_score` (үзэгч), `result_verification` (ADMIN), `knockout_bracket`, `group_standings`, `match_history`; **offline hold + sync-шалгалт + шүүгчийн баталгаа + зөрчлийн дэлгэц** (§9.3; автомат илгээлтгүй); wake lock, landscape.
6. `live_monitor` (ADMIN, зөвхөн унших).

*6B 🔒 — Point-түвшний оноо бүртгэл (GV-ийн дараа л):*
7. Referee дэлгэцэд point бүрийн `POINT` үйлдэл байна; point бүрийн дараа ScoringEngine зөвхөн GV-approved `ruleConfig`-оор point state-ийг тооцно. Game/match totals, D33 match-format босгоор winner автоматаар тооцогдоно. Finish prompt-д referee батлахад canonical result шууд `VERIFIED`; ADMIN дахин батлахгүй. **6B-д гараар `GAME_RESULT` оруулах UI/API/event байхгүй** (энэ нь зөвхөн 6A). `firstTo=7, winBy=2` deciding-game утга approved rule биш, зөвхөн санал; `null` хэвээр. Point Undo нь point ба үүнээс үүссэн бүх in-progress game/match дүн, liveState-ийг immutable compensation event-ээр нэг transaction-д атомик буцаана; баталгаажсаны дараах засвар зөвхөн эрх бүхий ADMIN correction/re-verify урсгалаар. **GV хүртэл код/API/UI бичихгүй.**

*6C — Хойшлуулсан (§9.5-ын эрэмбээр, тусдаа G1):* `WARNING` → `TIMEOUT` → `FAULT/DOUBLE_FAULT` → `LET`. **Эхний хувилбарт ОРОХГҮЙ.**

**Өөрчлөгдөх файлууд:** backend `src/match/**` (events, lease, verify), `src/tournament/**` (standings, bracket), `src/results/**`; 6B-д `src/scoring/**` (🔒 GV-ийн дараа л үүснэ); Flutter `lib/features/{scoring,standings,bracket,results,live}/**`, `lib/screens/match/match_score_screen.dart`, `lib/screens/standings/standings_screen.dart`; 6B-д `scoring_details_rules_screen.dart`.

**API endpoint:** §8.4 (6A эхлээд; `POINT` нь 6B; 6C төрлүүд хойшлогдсон) + `GET /tournaments/:id/standings` (⚠️ бодит), `GET /tournaments/:id/bracket`, D35/D36 нөхцөл хангагдсан үед `POST /tournaments/:id/playoffs`.

**Database өөрчлөлт:** зөвхөн Phase 6A-ийн G1 болон тусдаа GM-M4-ийн дараа M4. MVP event types-д 6C-ийн warning/timeout/fault/let оруулахгүй. `Match.stage` өөрчлөх бол тусдаа тайлбар/GM шаардлагатай.

**UI дэлгэцүүд:** 6A: `live_scoring` (game-түвшин), `referee_finish_confirmation`, `incident_report`, `live_score`, `live_monitor`, `knockout_bracket`, `group_standings`, `match_history`. ADMIN-ийн `result_verification` нь Phase 3 entry/correction-д; referee finish дээр тусдаа confirmation prompt. 6B 🔒: `scoring_details_rules`, `live_scoring`-ийн point горим.

**Тестлэх арга:** 6A game winner manual entry, undo compensation/immutability, duplicate/idempotency, referee finish confirmation→direct VERIFIED, incident report visibility, ADMIN correction re-verification, bracket advancement rollback, offline conflict, concurrent claim/writer, takeover; Android/iOS/Web integration. 6B зөвхөн GV-ийн дараа — батлагдсан дүрмийн table/property cases, point→automatic game completion→automatic match winner→referee confirmation, no-manual-`GAME_RESULT`, event+projection atomicity, point Undo rollback across all derived state, E1/E3-approved deciding-game/configuration cases (`7/win-by-2` approved гэж урьдчилан үзэхгүй), serve/side/doubles positions if resolved.

**Болзошгүй эрсдэл:** 🔴 Offline-д давхар/зөрсөн оноо (§9.3-аар бууруулсан); 🔴 6B-д T1–T8-ийг таамагласан хэрэгжилт (§9.4-аар хориглосон, `null` ⇒ блок); 6A-ийн game-түвшний оноо нь дүрмээр шалгагдаагүй (зөвхөн тэмдэглэгээ); M-3 багийн формат; polling ачаалал/батарей; үзэгчид хуучин оноо харах (latency); `undo` баталгаажсан тоглолтыг эвдэхгүй байх; bracket bye; цагийн бүс; E1/E3 удаан хугацаанд хариулагдахгүй байх (⇒ 6B хоцрох; MVP 6A дээр баригдана).

**Дууссан гэж үзэх шалгуур:**
- **6A:** [ ] self-claim/optional ADMIN assignment→lease→start→manual game result→undo→finish confirmation→canonical `VERIFIED`→atomic standings/bracket update (ADMIN verification шаардлагагүй); [ ] Phase 3 ADMIN entry болон referee result ижил canonical `MatchResult` schema/status/audit semantics ашигласан; [ ] D33 BO3/5/7/9 winner threshold test; [ ] incident report ADMIN-д хүрнэ, Protest биш; blocking policy OPEN хэвээр; [ ] concurrent claim/scorer race, stale version, duplicate/retry/takeover tests; [ ] offline queue logout/restart/network loss-д хадгалагдаж, network restore auto-send/replay хийхгүй, user-triggered sync/conflict UI; [ ] event/liveState/result/standings/bracket нэг transaction; [ ] compensation event өмнөх event устгахгүй.
- **6B:** [ ] GV олгогдсон (GV-1…GV-7); [ ] ScoringEngine нь албан ёсны/таны баталсан жишээгээр зөв; [ ] Referee зөвхөн point input хийж, engine game/match winner-ийг зөв тооцсон; [ ] гараар `GAME_RESULT` оруулах боломжгүй; [ ] point Undo derived game/match/liveState-г transaction-аар буцаасан; [ ] T1–T8 бүр `null`-тай блоклогдсон эсвэл таны шийдвэрээр идэвхжсэн; [ ] `RULE_CONFIG_INCOMPLETE` тест ногоон.
- **6C:** Тус бүр тусдаа шалгуур (G1-ээр тодорхойлно).

---

### Phase 7 — Тайлан, протокол, мэдэгдэл

**Зорилго:** Тайлан/экспорт, in-app мэдэгдэл, статистикийн нэгтгэл. Protest болон protocol workflow нь шийдвэр/нотолгоо хүртэл MVP-ээс хасагдсан.

**Хийх ажлууд**
1. **Protest workflow DEFERRED:** MVP Phase 7-д гомдол илгээх/шийдвэрлэх/үр дүнд нөлөөлөх урсгалыг хэрэгжүүлэхгүй. Дараагийн шатанд M-6/Q21 журам, эрх, хугацаа, протоколын холболтыг баталж, тусдаа G1/GM авсны дараа төлөвлөнө.
2. **Protocol workflow OPEN, MVP-д оруулахгүй:** талбар, баталгаажуулалт, гарын үсэг/finalize-ийн шаардлага болон тусгай G1/GM тодорхой болоогүй.
3. Тайлан: үр дүн, ангиллын медалийн хүснэгт, клубийн медалийн нэгтгэл, хуваарь, шүүгчийн ажил (`reports_users`). Placement source нь D35 bracket-ийн verified `MatchResult` ба баталгаажсан bracket path; тайланд зөвхөн verified placement тоолно. Tie/UNRESOLVED болон шийдэгдээгүй placement нь medal/club summary-д орохгүй; tie-break зохиохгүй. Placement-ийг хэн/ямар нотолгоогоор батлах workflow OPEN. `TournamentPlacement` (categoryId, registrationId, place, status, verifiedBy/At, sourceMatchId?) нь зөвхөн schema proposal; шаардлагатай бол тусдаа migration, GM ба Phase 7 G1 шаардана. PDF/XLSX экспорт; web-д download, mobile-д share.
4. Мэдэгдэл: **эхний хувилбарт зөвхөн in-app polling** (`GET /notifications` + unread badge). Түүх хадгалах, уншсан/уншаагүйг ялгах, уншсан гэж тэмдэглэх, автоматаар устгахгүй, хэрэглэгч зөвхөн өөрийн мэдэгдлийг устгах. Устгасан мэдэгдэл audit/system log устгахгүй; retention хугацаа OPEN. User-scoped ETag/conditional response, `Cache-Control: private`, lifecycle pause, bounded exponential backoff+jitter, server rate limit, pagination/cursor/unread count. Push/DeviceToken MVP-д байхгүй.
5. Point-level statistics (онооны зөрүү, сервис гэх мэт) MVP-д орохгүй; Q17-ийн шийдвэр нь яг зургаан result-based үзүүлэлтээр хязгаарласан. Ирээдүйн point-level metric бол тусдаа scope/зөвшөөрөл шаардана. **Чансаа энд орохгүй** (Phase 5R).
6. Audit харах дэлгэц (ADMIN).
7. 6C үйл явдлууд (§9.5) нь энэ MVP-ийн заавал хийх ажил биш; тус бүрийн дүрмийн баталгаажуулалт, хэрэглэгчийн шийдвэр, тусдаа G1 зөвшөөрлийн дараа хэрэгжүүлэх санал хэвээр.

**Өөрчлөгдөх файлууд:** backend `src/{reports,notifications,stats,audit}/**`; Flutter `lib/features/{reports,notifications,stats}/**`, `lib/core/platform/file_saver*.dart`.

**API endpoint:** §8.5 бүгд.

**Database өөрчлөлт:** **GM-M7** (Notification) — Phase 7 орох үед, тусдаа зөвшөөрөлтэй (M6a AuditLog Phase 1-д аль хэдийн бий). Protest/M-6 бүрэн workflow DEFERRED тул **GM-M6b-г MVP Phase 7-д ажиллуулахгүй**; Protocol-ийн хэрэгцээ/загвар болон шаардлагатай migration нь OPEN тул тусдаа G1/GM-ээс өмнө шийдэгдсэн гэж үзэхгүй. Баталгаажсан placement-д зориулсан `TournamentPlacement` нь зөвхөн санал; хэрэгтэй гэж батлагдвал M6b/M7-оос тусдаа migration-ийн төлөвлөгөө, GM ба G1 шаардана. `Notification` индекс/хадгалах хугацаа — тусад нь зөвшөөрөл.

**UI дэлгэцүүд:** `reports_users`, мэдэгдлийн төв/тохиргоо, audit. Protest болон protocol дэлгэцийг тусдаа зөвшөөрөл/шийдвэр гарах хүртэл MVP-д оруулахгүй.

**Тестлэх арга:** PDF/XLSX агуулгын шалгалт; Public/Private DTO; in-app polling/read/delete state Android/iOS/Web (хэрэглэгчийн scope, audit/system log үлдэх); conditional ETag/304, backoff, rate-limit, pagination; 500 concurrent viewers load test; PDF/XLSX-д Inter embedded эсэх, Монгол кирилл glyph clipping/font substitution шалгах. Protest e2e нь deferred.

**Болзошгүй эрсдэл:** Монгол кирилл font embedding; polling load/notification delay; 500 viewer-ийн burst load; notification retention шийдэгдээгүй; protocol immutability ба M-6 protest procedure deferred; export data volume/private data leakage.

**Дууссан гэж үзэх шалгуур:** [ ] Deferred Protest workflow MVP acceptance-д тооцогдохгүй; [ ] PDF/XLSX кирилл зөв; [ ] In-app polling мэдэгдлийн history/read/delete нь 3 платформд хэрэглэгчийн scope болон audit log-ийн хамгаалалттай ажилласан; [ ] Stitch `reports_users`-тай нийцсэн.

---

### Phase 8 — Тест, алдаа засвар, deployment

**Зорилго:** Чанар, аюулгүй байдлын эцсийн шалгалт, release.

**Хийх ажлууд**
1. Тестийн бүрэн багц (§13), E2E бүх role, хүртээмж, гүйцэтгэл, ачааллын тест (live polling).
2. Аюулгүй байдлын аудит (S1–S6 дахин, `npm audit`, dependency, OWASP ASVS шалгалт, pen-test checklist); нууц мэдээллийн эцсийн шалгалт.
3. Алдаа засвар, `flutter analyze`/lint цэвэр, deprecated (`withOpacity`) арилгах.
4. Deployment: backend (Docker/hosting M-9), PostgreSQL (backup, `prisma migrate deploy`), HTTPS, CORS prod whitelist, орчны хувьсагч/secret manager, `/health`. `@nestjs/observe ^0.3.0` нь backend manifest-д байна, `src/app.module.ts`-д `YOUR_APP_KEY` placeholder fallback/import байна гэж шалгасан; Phase 0-д build/runtime package validity болон ашиглах/хасах шийдвэрийг шалгана. Placeholder fallback-г production-д ашиглахгүй, бодит key-г код/Git-д хадгалахгүй.
5. Release: Web (static hosting + SPA rewrite), Android (appbundle, signing, Play), iOS (ipa, TestFlight; Apple Developer), апп id/нэр/дүрс (M-10), privacy policy, store мэдээлэл.
6. Баримт: README (backend/app), API (Swagger), ажиллуулах заавар, runbook, rollback, backup/restore.
7. Өгөгдөл: production-д ADMIN үүсгэх/seed хийхэд тусгай GS болон deployment owner-ийн тусгай approval хоёул шаардлагатай; dev өгөгдлийг production-д оруулахгүй. Script бичих эсвэл тусгаарлагдсан test DB-д турших нь production execution зөвшөөрөл биш.

**Өөрчлөгдөх файлууд:** `.github/workflows/**`, `Dockerfile`, `docker-compose*.yml`, `README.md` ×2, `android/app/build.gradle.kts` (signing config; keystore git-д БАЙХГҮЙ), `ios/Runner.xcodeproj` (bundle id), `web/**`, `test/**`, `integration_test/**`, `soft-tennis-backend/test/**`.

**API endpoint:** Шинэ endpoint байхгүй (`/health` бэлэн).

**Database өөрчлөлт:** Шинэ schema өөрчлөлт байхгүй. Prod-д `migrate deploy`, backup/restore, индексийн гүйцэтгэлийн засвар (шаардлагатай бол — тусад нь зөвшөөрөл).

**UI дэлгэцүүд:** Шинэ дэлгэц байхгүй; бүх дэлгэцийн polish, хүртээмж, хоосон/алдааны төлөв.

**Тестлэх арга:** Бүрэн regression; 3 платформын smoke (бодит төхөөрөмж: Android, iPhone, Chrome/Safari/Firefox); ачаалал (жишээ нь 500 үзэгч × polling); security тест; backup→restore дадлага; release candidate-ийг staging-д.

**Болзошгүй эрсдэл:** iOS review/signing; Apple/Google акаунт хоцрох; prod CORS/cookie домэйн; DB migration prod-д; нууц түлхүүр алдагдал; polling-ийн ачаалал → WebSocket эрт шаардлагатай болох; браузерийн CanvasKit ачаалал.

**Дууссан гэж үзэх шалгуур:** [ ] Бүх тест ногоон, `analyze` цэвэр; [ ] Аюулгүй байдлын шалгалтад Critical/High 0; [ ] 3 платформд staging→prod амжилттай; [ ] Backup/restore, rollback батлагдсан; [ ] Баримт бүрэн; [ ] Таны эцсийн хүлээн авалт.

---

## 12. Хамаарал, дараалал, эрсдэлийн нэгтгэл

### 12.1 Хамаарлын граф (v5.5)
```
G0 approval → Phase 0 → Phase 1 (M0/M1/M6a/M2a/M3a-1→2→3/M5, each GM) → Phase 2
                                                        │
                                                        ▼
MVP 1 (Phase 0–2) → MVP 2 (Phase 3: Admin) → MVP 3 (Phase 4 + Phase 6)
                                                   │       ├── 6A: temporary deliverable
                                                   │       └── 6B: required for MVP3 completion; GV-locked
                                                   ▼
                              MVP 4 (Phase 5: profile/schedule/6 statistics)
                                                   │
                                                   ▼
                     MVP 5 (Phase 7: reports/polling → Phase 8 release; Protest deferred)
M3b is optional and blocked on Q24; ranking is future/deferred, not on this graph.
```
- Нэг developer: WIP=1, MVP-үүдийг дараалан; Phase 0/1/2-ийн бодит эхлэл G0/G1 болон тус бүрийн GM/GS зөвшөөрөлтэй.
- Phase 6A нь Phase 3 Admin match/bracket data, Phase 4 MAIN referee, M3a-3, M5, M4-өөс хамаарна. 6B нь дээрхээс гадна E1/E3/T1–T8/GV нөхцөлтэй.
- Phase 5 нь verified match totals болон Phase 6A event provenance-д тулгуурлан 5 display group/6 numeric statistic гаргана; ranking-аас хамаарахгүй.
- Phase 7 MVP reports нь Phase 6 баталгаажсан result болон notification-ийн GM-M7-д хамаарна. Protest/M-6 нь deferred, protocol requirements OPEN тул GM-M6b/Phase 7 G1-ээр MVP-д хэрэгжүүлэхгүй; Q22/ISS-CLAIM нь Phase 4 claim workflow-д хамаарна.

### 12.2 Хаалтууд (blockers)
| Хаалт | Блоклох зүйл | Хэзээ шаардагдах |
|---|---|---|
| E1 + E3 + T1–T8 + GV-1…GV-7 | 6B ScoringEngine/`POINT` feature | 6B-ийг нээхээс өмнө |
| G1(Phase 6) + GM-M4 + M3a-3 + M5 | 6A game-result scoring | Phase 6A эхлэхээс өмнө |
| Q24=YES + GM-M3b + G1 | TeamEncounter/багийн тэмцээний MVP | M3b хэрэгжүүлэх бол |
| Q1-д тулгалтаар илэрсэн тодорхой дутуу функц/acceptance criteria | Зөвхөн тухайн тодорхой gap | Холбогдох Phase G1-ээс өмнө; Q1 бүхэлдээ Phase 0 blocker биш |
| M-9 deploy/production домэйн, Q8 cookie | Production web origin/deployment ба Phase 8; localhost dev болон тусдаа staging auth/CORS тестийг блоклохгүй | Production тохиргоо эцэслэхээс өмнө |
| M-8 ирээдүйн push шийдвэр (Q12) | Одоогийн MVP-д блоклохгүй; push нь in-app polling-оос тусдаа дараагийн хувилбар | Push-ийн scope эхлүүлэхээс өмнө |
| M-11 macOS CI | iOS build | Phase 2 |
| **GM-n зөвшөөрөл** (§7.3) | Багц бүр | Багц бүрээс өмнө |
| Q21 | Protest workflow (DEFERRED); protocol requirements OPEN | Дараагийн шатны scope-оос өмнө; D37 incident report энэ workflow биш |
| Q27/Q29 / D25 | Qualifier count, 3/4 group pairing, 5+ group/bye edge cases эсвэл unresolved qualifier | Qualifier count чатны шууд нотолгоогоор баталгаажих хүртэл group bracket-ийг бүхэлд нь түгжинэ; бусад edge case-ийг тус бүр шийдтэл мөн нээхгүй |
| D34 / Q28 | Referee self-claim eligibility ба lifecycle | Phase 4-ийн G1/GM-M5 зайлшгүй; eligibility/cancel rule шаардагдах UX-ийг нээхээс өмнө |
| Q23/Q25 | Email OTP provider болон security policy | Auth/Phase 1 |
| Q8/Q15 | Production domain/hosting болон production bundle ID/store signing/CI | Production тохиргоо/Phase 8; Q8 нь dev/staging auth-ийг хориглохгүй, development App ID-г Phase 0-д ашиглаж болно |

### 12.3 Эрсдэлийн бүртгэл (дээд)
| # | Эрсдэл | Магадлал | Нөлөө | Бууруулах арга |
|---|---|---|---|---|
| R1 | Soft Tennis дүрмийг буруу хэрэгжүүлэх | Дунд | 🔴 Маш өндөр | §9.1 GV хаалга (E1+E3+T1–T8), `null`⇒блок (§9.4), параметржүүлсэн `ruleConfig`, албан ёсны жишээгээр тест; 6A нь дүрмийн хөдөлгүүргүй |
| R2 | Q13-ын format-аас тусдаа багийн бүтэн workflow (Q24/M3b) дутуу тодорхой байх | Өндөр | Өндөр | Q13 format шийдэгдсэн; Q24-ийн scope шийдвэр, M3b-ийн тусдаа GM/G1 хүртэл workflow-г MVP-д оруулахгүй |
| R3 | Migration өгөгдөл алдах (enum шилжилт) | Бага | 🔴 Өндөр | Expand/contract, backup, dry-run, upgrade тест |
| R4 | Ажлын хэмжээ (26 дэлгэц × 3 платформ × responsive + бүх backend) | Өндөр | Өндөр | Phase-ээр хувааж, дэлгэцийг дахин ашиглах компонент, MVP эрэмбэ (§12.4) |
| R5 | Inter font-ийн Монгол кирилл/PDF rendering | Дунд | Дунд | Phase 0/7-д Flutter/PDF golden, glyph coverage/font embedding шалгах |
| R6 | Web auth cookie/CORS production domain шийдэгдээгүй | Дунд | Өндөр | Q8, exact-origin allowlist, same-site subdomain; localStorage fallback хэрэглэхгүй |
| R7 | iOS build Windows-гүй | Өндөр | Дунд | macOS CI |
| R8 | Токен/нууц алдагдал (хуучин secret ил байсан) | Дунд | Өндөр | S3, secret solih, gitleaks |
| R9 | Polling ачаалал/батарей, ~500 viewer-ийн burst | Дунд | Өндөр | ETag/conditional cache, private cache, cursor, backoff+jitter, rate limit, 500 viewer load test |
| R10 | `ValidationPipe`-аас болж клиент эвдрэх | Бага | Бага | Flutter-тэй зэрэг; e2e |
| R11 | Хувийн мэдээлэл (утас, төрсөн он) задрах | Дунд | Өндөр | Public/Private DTO, e2e |
| R12 | Нарийвчилсан анхны requirement жагсаалттай тулгахад одоогоор үл мэдэгдэх gap гарах | Дунд | Дунд | §10-д батлагдсан үндсэн scope-ийг хадгалж, тулгалтаар гарсан тодорхой gap-ийг л OPEN болгож, холбогдох Phase-ийн өмнө шийдэх |
| R13 | Dependency хувилбарууд (`typescript ^6`, Nest 12, Prisma 5.22+config) ажиллахыг шалгаагүй | Дунд | Дунд | Phase 0-д `build/test` ажиллуулж шалгах |
| R14 | Single-developer/цагийн хязгаар | Өндөр | Өндөр | WIP=1, босоо зүсэлт, MVP 1→5 (§12.4), хасах дараалал |
| R15 | **Offline scoring-д давхар/зөрсөн оноо, scorer takeover** | Дунд | 🔴 Өндөр | Per-event expectedVersion/client sequence/predecessor, no auto-send/replay, manual conflict UI, durable queue across logout/restart, queue user+match binding and account isolation, DB/backend lease+CAS, idempotency-before-lease, takeover audit, atomic transaction |
| R16 | **E1/E3 удаан хариулагдахгүй** → 6B (Point add) хоцрох, MVP3 completion саатах | Өндөр | Өндөр | Phase 0-д хүсэлт/хүлээгдэж буй статусыг бүртгэж болно; E1/E3 эцсийн баталгаа Phase 0-ийн эхлэх нөхцөл биш, харин 6B/GV-ийн зайлшгүй нөхцөл; 6A бол түр deliverable |
| R17 | M4-ийг хойшлуулсан тул Phase 3-ын гар оруулга ба event түүх хоёр өгөгдлийн зам | Дунд | Дунд | Phase 3 үр дүн нь canonical `MatchResult.source=ADMIN_ENTRY` ба `AuditLog` snapshot байна; M4 event-д хойноос нь event backfill хийхгүй. 6A мөн canonical result contract-ийг хэрэглэнэ, харин өөрийн event/audit-аар provenance-оо хадгална; хоёр зам статистикт давхар тоологдохгүй |
| R18 | Чансааг MVP-д санамсаргүй оруулах (scope creep) | Дунд | Дунд | Ranking бүхэлдээ future/deferred; MVP schema/API/UI/service үгүй |
| R19 | 6A-ийн game-түвшний оноо дүрмийн хөдөлгүүрээр шалгагдахгүй, referee entry алдаатай байж болзошгүй | Дунд | Дунд | Referee finish confirmation нь result-ийг шууд `VERIFIED` болгоно (D37); ADMIN routine re-verification хийхгүй. Алдаа засахад ADMIN correction шинэ revision үүсгэж re-verify хийнэ; 6B-д зөвхөн GV-ийн дараа engine game/match total-ийг тооцно |
| R20 | M4/M3a-ийн schema дутуу гарвал 2 дахь migration | Дунд | Дунд | §7.4 gap analysis (энэ шалгалт) + enum төрлүүдийг урьдчилан тодорхойлсон; GM өмнө таны хяналт |
| R21 | **M3a-3 (contract) буцаагдахгүй** | Бага | 🔴 Өндөр | Backup/restore, statusV2 staging compatibility; unknown status quarantine/review; unknown mapping байвал contract хийхгүй; тусдаа GM |
| R22 | **Partial unique/CHECK/trigger нь Prisma schema-д илэрхийлэгдэхгүй** → drift, `migrate dev` зөрчил | Дунд | Дунд | `--create-only` гар SQL, shadow DB дээр drift шалгах, GM-д SQL-ийг харуулах (§7.6) |
| R23 | MVP3 completion нь 6B/GV-ээс хамаарч саатах | Өндөр | Өндөр | Шийдвэр гарсан: 6A нь түр deliverable; 6B дууссаны дараа л MVP3 complete. GV-г орлох хаалгагүй |
| R24 | Багийн tie workflow MVP scope-д байх эсэх тодорхойгүй | Дунд | Дунд | Q13-ын format тогтсон; зөвхөн бүтэн team-workflow scope Q24 OPEN. Q24=YES, тусдаа GM-M3b/G1 хүртэл `TEAM_FORMAT_UNSUPPORTED` |

### 12.4 Нэг хөгжүүлэгчид тохирсон дараалал ба MVP 1–5 (v5.5)

**Ажиллах зарчим (нэг хөгжүүлэгч):**
1. **WIP = 1:** нэг зэрэг нэг Phase/дэд үе. Phase-үүдийг зэрэг эхлүүлэхгүй.
2. **Босоо зүсэлт:** зүсэлт бүр = (зөвшөөрөгдсөн migration) → backend → Flutter → тест → staging-д демо.
3. **Web-first хөгжүүлэлт:** Chrome дээр (hot reload хурдан, Windows) → Android emulator → **iOS-ийг зөвхөн CI macOS-оор milestone бүрт** (M-11). Бүрэн 3 платформын шалгалт MVP бүрийн төгсгөлд.
4. **Just-in-time migration:** M4 Phase 6, M6b/M7 Phase 7; M3b зөвхөн Q24=YES; M2R байхгүй (§7.3/7.5).
5. **Хаалттай зүйлийг хүлээхгүй:** E1/E3-г лавлах явцад GV-гүйгээр хориглосон 6B-ийг эхлүүлэхгүй; зөвшөөрөгдсөн, хараат бус ажлыг л дараа нь төлөвлөнө.
6. **MVP бүрийн эхлэлд, түүнчлэн Phase/migration бүрийн өмнө тусдаа зөвшөөрөл** (G0 → G1 → GM-n → GS/GD/GV).

**MVP дараалал (таны шийдвэр, D20):**

| MVP | Агуулга | Phase | Гаралт | Хаалга / урьдчилсан нөхцөл |
|---|---|---|---|---|
| **MVP 1** | Архитектур, аюулгүй байдал, DB суурь, Flutter theme/navigation/auth | **Phase 0–2**; Phase 1 migration-ууд dependency дагуу, тус тусдаа | Аюулгүй backend + Android/iOS/Web auth shell | G0 → тухайн Phase-ийн G1; GM бүр тусдаа; bootstrap/seed GS; дараагийн Phase тусдаа G1 |
| **MVP 2** | **Admin-ийн тэмцээний үндсэн функцууд**: tournament/category/registration; group/qualifier count шууд баталгаажтал bracket advancement түгжигдэнэ; хуваарь/талбай; referee эрхийн баталгаажуулалт; ADMIN result entry; хэрэглэгчийн удирдлага; гадаад төлбөрийн гараар баталгаажуулалт. Random draw нь MVP mode биш, тусдаа OPEN; repeated draw/history/publish/edit болон fee amount OPEN. Online gateway MVP-д орохгүй. Q24 TeamEncounter workflow DEFERRED; MVP-д орохгүй. | **Phase 3** | Admin удирдлага, D33 Match format, canonical pending result verification; зөвхөн баталгаажсан draw/qualifier-ийн дараах bracket behavior | G1(Phase 3); M3b зөвхөн дараагийн шатны Q24 scope + тусдаа GM/G1 |
| **MVP 3** | Referee self-claim + scoring: Match start, **6A manual game result**, Undo, live score, referee finish confirmation, verified winner advancement; incident report. **Point add зөвхөн 6B-д** | **Phase 4 + Phase 6**; 6A = түр deliverable, 6B = бүрэн point-level зорилго | 6A-д point add байхгүй; D33 format-аар match winner game totals-оос гарна, D37 referee confirmation official болгоно. 6B game/point engine зөвхөн E1/E3, T1–T8, `ruleConfig`, GV-1…GV-7 ба explicit GV дараа. MVP3 бүрэн дуусахад 6B шаардлагатай | Phase 4 G1; Phase 6 G1; GM-M4/M5; 6B-д E1/E3, QR, T1–T8, `ruleConfig` approval, GV-1…GV-7 ба explicit GV |
| **MVP 4** | Athlete profile, schedule, six-field statistics | Phase 5 only | Verified real results; ranking excluded | Phase 5 G1; Phase 3/6 result data prerequisite |
| **MVP 5** | Reports, in-app polling, release; Protest DEFERRED, protocol OPEN/out of scope | Phase 7 → Phase 8; 6C stays outside | MVP reporting/release; Q21/M-6 нь MVP acceptance биш | Phase 7/8 G1, GM-M7, Q8/Q15 where relevant; Protest/protocol-д тусдаа scope/G1/GM |

- **MVP 3 completion шийдэгдсэн:** 6A нь тусдаа G1/GM-M4-өөр гаргаж болох түр game-result deliverable. Гэвч хэрэглэгчийн эхний хувилбарын зорилго 6A + 6B тул 6B дуусаагүй бол MVP3 бүрэн дуусаагүй. Q26 OPEN биш; 6B хэрэгжүүлэлт GV олгогдох хүртэл хоригтой.
- MVP бүрийн дараа **Staging Validation** хийнэ (§12.4.1); үүнийг Phase 8 гэж нэрлэхгүй бөгөөд бүрэн Phase 8 release authorization-ийг орлохгүй.
- **Хасах дараалал (цаг хүрэхгүй бол):** 6C (аль хэдийн MVP биш) → XLSX/PDF-ийн нарийн загвар → desktop/tablet-ийн илүүдэл → `live_monitor`. **Хасахгүй:** MVP1/2, §9.3 safeguards, authentication/RBAC/privacy, Public/Private DTO.
- **Нэмэлт:** MVP 2–3-д Athlete/үзэгчид зориулсан *унших-л* дэлгэцүүд (тэмцээн, хуваарь, live score) шаардлагатай хэмжээгээр Phase 3/6-д орно; тамирчны профайл/статистик нь MVP 4. 6C-ийн event-үүд MVP 5-д автоматаар багтахгүй; тус бүрийн дүрмийн баталгаажуулалт ба G1 зөвшөөрлийг хүлээнэ.

#### 12.4.1 Staging Validation (MVP бүрийн дараах хөнгөн шалгалт)

MVP бүрийн зөвшөөрөгдсөн Phase-ийн шалгуур хангагдсаны дараа staging орчинд зөвхөн тухайн MVP-ийн smoke/regression, role/access, responsive UI, API integration шалгана. Энэ нь Phase 8-ын бүрэн regression/security/load аудит, production migration/deployment, release approval-ийг орлохгүй. Staging-д migration ажиллуулах шаардлагатай бол тухайн migration-ийн GM болон холбогдох Phase G1-ийг урьдчилан авна; bootstrap/seed нь GS-гүйгээр persistent staging DB-д ажиллахгүй. Production нөлөөлөх ямар ч үйлдэл энэ шалгалтын хүрээнд орохгүй.

**Дууссан гэж үзэх шалгуур:** тухайн MVP-ийн staging smoke/regression тайлан хадгалагдсан, илэрсэн blocker-ууд бүртгэгдсэн, Phase 8 release authorization авсан гэж тэмдэглээгүй байх.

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
| **GS** | Seed/bootstrap-ыг тодорхойлсон орчин/өгөгдлийн хүрээнд DB-д ажиллуулах; тусгаарлагдсан test DB, shared dev, staging, production бүрийн зөвшөөрөл тусдаа scope-той. Production ADMIN үүсгэхэд production-scope GS + deployment owner-ийн нэмэлт approval хоёул шаардлагатай. |
| **GD** | Файл устгах/нэр солих (жишээ: `custom_button.dart, custom_card.dart`, `web_entrypoint.dart`, хуучин mock дэлгэц) |
| **GV** | Дүрмийн хөдөлгүүр (ScoringEngine, 6B) бичихийг зөвшөөрөх (§9.1 баталгаажуулалтын дараа) |

**Хаалгуудын одоогийн төлөв:** G0 ✅ · Phase 0 G1 ✅ · Phase 1–8 G1 ❌ · GM-n (бүх migration) ❌ · GS ❌ · GD ❌ · GV ❌. Requirement-level шийдвэр нь тухайн Phase-ийн зөвшөөрлийг орлохгүй.

**Тодруулга (хаалгыг өөрчлөөгүй):**
- **GV** нь §9.1-ийн GV-1…GV-7 нөхцөл (E1/E3, холбоотой QR, T1–T8, `ruleConfig` approval, Q18, explicit GV approval) бүгд хангагдсаны дараа л олгогдоно. 6A нь Phase 6 G1 + GM-M4 шаарддаг, GV-г орлохгүй.
- **GM-n** (§7.3): M0, M1, M2a, M3a-1, M3a-2, M3a-3, M5, M6a, M4, M6b, M7; M3b нь M-3/M-12-д тусгасан шийдвэрийн хүрээнд зөвхөн Q24=YES, M1/M2a/M3a-3 dependencies, M4 compatibility review, тусдаа GM/G1-ийн дараа боломжтой. **M2R/RankingEntry GM байхгүй.** Бүх GM тусдаа бөгөөд нэг ч migration үүсээгүй.
- Phase бүр (6A-г оролцуулан) тусдаа G1 шаардлагатай; Phase 5R нь гүйцэтгэх Phase бус future/deferred note. 6B нь GV-ээр хаалттай, 6C MVP-ээс гадуур.

### 14.2 Шийдэгдсэн ба нээлттэй асуултууд

| ID | Асуулт/шийдвэр | Төлөв ба тогтоосон хариу | Хамаарах |
|---|---|---|---|
| Q1 | Admin/Referee/Athlete-ийн үндсэн функц ба нарийвчилсан acceptance criteria-г тулгах | **Хэсэгчлэн шийдсэн:** §10.1 feature matrix. Remember Me persistence, first/last-name/phone mapping, partner invitation edge cases, fee amount, payment evidence/lifecycle, random draw, draw republish/history/edit, group count/remainder/balancing, referee activity hours/rating, coach protest role OPEN. Гадаад төлбөрийг Admin гараар батлах, баталгаажаагүй оролцогчийг draw-оос хасах шаардлагыг энэ prompt-д заасан; gateway MVP-д үгүй. D35 manual placement/group setup нь v5.5-аас өвлөгдсөн төлөвлөгөө; qualifier count/Q27 **OPEN — CHAT EVIDENCE UNAVAILABLE** тул bracket үүсгэхгүй. Public registration role USER хэвээр. | §10.1; Q27–Q31 |
| Q2 | Кирилл typography | **Шийдсэн:** Inter нэг font family; Монгол/англи рендер тест шаардлагатай | Phase 0 |
| Q3 | Одоогийн ISTF дүрмийн хувилбар/огноо, Монголын холбооны журам | **OPEN:** E1/E3 баталгаажаагүй; 6B ScoringEngine хоригтой | §9, Phase 6 |
| Q4 | Нэвтрэх identifier | **Шийдсэн:** email + password л | Phase 1–2 |
| Q5 | Password recovery суваг | **Шийдсэн:** email OTP; үйлчилгээ үзүүлэгч Q23 болон OTP resend/rate-limit-ийн нэмэлт бодлого Q25-д OPEN | Phase 1–2 |
| Q6 | Эхний ADMIN | **Шийдсэн:** bootstrap script бичих эрх нь Phase 0 G1 ба Phase 1 G1-ийн дараа; test DB, shared dev, staging, production execution тус бүр scope-specific GS-тэй. Production ADMIN-д production GS + deployment owner-ийн тусгай approval | Phase 0–1 |
| Q7 | `USER` role-ийн UI нэр | **Шийдсэн:** DB enum өөрчлөхгүй, UI-д Athlete/Тамирчин | Phase 1–2 |
| Q8 | Domain/hosting | **OPEN:** web/API нь нэг үндсэн домэйны subdomain ашиглах архитектур сонгогдсон; бодит production домэйн, hosting, production origin list шийдэгдээгүй. Энэ нь localhost development болон тусдаа staging auth/CORS тестийг блоклохгүй. localStorage auth fallback үгүй | Phase 0, 2, 8 |
| Q9 | Нэг тэмцээнд олон ангилал | **Шийдсэн:** тийм; `TournamentCategory` төлөвлөгдөнө | M12/Phase 3 |
| Q10 | Flutter state management | **Шийдсэн:** Riverpod | Phase 2 |
| Q11 | Repository structure | **Шийдсэн:** monorepo | Phase 0 |
| Q12 | MVP notification | **Шийдсэн:** in-app polling; push хойшилсон | Phase 7 |
| Q13 | Багийн tie-ийн дараалал/формат | **Шийдсэн:** Men's doubles→Men's singles→Men's doubles; Women's doubles→Women's singles→Women's doubles; Men's doubles→Women's doubles→Mixed doubles. 3-аас 2 хожсон баг tie-г авна; 2 wins-д хүрмэгц үлдсэн child match-ийг зогсоож болно. | M3b model; бүтэн workflow-ийн MVP scope Q24-д тусдаа |
| Q14 | Standings tie-break | **Шийдсэн:** D25-ийн wins → total game difference → tied-cohort head-to-head game difference; дахин тэнцвэл unresolved. Протест болон referee claim eligibility/lifecycle-аас тусдаа | §9.6; Q21/Q28 |
| Q15 | App IDs, store accounts, macOS/iOS release setup | **OPEN** — бодит bundle id, store account/signing, CI runner confirmation | Phase 0, 8 |
| Q16 | Чансаа/томьёо | **Шийдсэн scope:** ranking MVP биш, M-4 томьёо одоо шийдэхгүй; future deferred тул MVP blocker биш | Future |
| Q17 | MVP statistics | **Шийдсэн:** нийт тоглосон тоглолт, хожил, хожигдол, хожсон game, хожигдсон game, game difference — яг зургаа. Зөвхөн хамгийн сүүлд хүчинтэй verified canonical үр дүнгээс; undo-г буцааж тооцно, ADMIN correction хуучин үр дүнг орлоно, нэг match-ийг давхар тоолохгүй. Win%, сүүлийн 5, ranking, point-level statistics MVP-д үгүй. | Phase 5 |
| Q18 | 6A vs ScoringEngine хориг | **Шийдсэн:** game-result-only 6A нь ScoringEngine хоригт хамаарахгүй бөгөөд тусдаа G1/GM-M4 шаардлагатай; 6B point scoring GV-ээр хаалттай | Phase 6 |
| Q19 | Undo semantics | **Шийдсэн:** immutable compensation event; event устгахгүй. 6A буруу `GAME_RESULT` ба totals/projection-ийг буцаана; 6B буруу `POINT` болон түүнээс үүссэн game/match үр дүн, liveState, bracket/dependent effect-ийг атомик буцаана. Transaction бүтэлгүйтвэл хэсэгчилсэн өөрчлөлт үлдэхгүй. | Phase 6 |
| Q20 | Offline sync | **Шийдсэн:** local queue хадгална; автоматаар илгээх/replay/merge/overwrite үгүй; server version/sequence шалгаж, шүүгчийн manual sync/conflict resolution; queue-г шийдэл хүртэл хадгална | §9.3 |
| Q21 | Protest/protocol журам (M-6) | **DEFERRED:** бүтэн workflow дараагийн шатанд. Хугацаа, эрх бүхий шийдвэрлэгч, талбар, протоколын баталгаажуулалт **OPEN** | Phase 7 / дараагийн шат |
| Q22 | Referee claim/assignment журам (ISS-CLAIM) | **Шийдсэн (D34):** referee available list-ээс өөрөө claim хийнэ; нэг match-д ганц referee, давхар claim backend/DB атомик хоригтой; Admin assignment заавал биш. Claim route/UI Phase 4 G1/GM-M5 хүртэл ажиллахгүй. License/rank, unclaim, simultaneous claims per referee нь өөр OPEN асуултууд (§14.2 Q28). | Phase 4 |
| Q23 | Email/OTP delivery provider | **OPEN:** credentials зөвхөн environment/secret manager-д | Phase 1 |
| Q24 | Бүтэн team competition workflow эхний MVP-д багтах эсэх | **DEFERRED:** `TeamEncounter`/M3b, бүртгэл, UI, schedule, дараалсан child match/rubber workflow-г дараагийн шатанд хэлэлцэнэ. Q13-ийн team-tie дараалал/форматыг дахин нээхгүй; ирээдүйн үе шатны нарийвчилсан scope OPEN. | Дараагийн шат |
| Q25 | Password reset OTP expiry, resend, attempt/rate limits | **Хэсэгчлэн шийдсэн:** OTP нь 6 оронтой, 5 минут хүчинтэй, 3 удаагийн алдааны дараа түр түгжинэ, шинэ код өмнөхийг хүчингүй болгоно, hash хэлбэрээр хадгална. Provider, resend/rate-limit-ийн нэмэлт нарийвчилсан бодлого OPEN; OTP log/response-д ил гарахгүй. | Phase 1 |
| Q26 | MVP3 completion-д 6B заавал шаардлагатай эсэх | **Шийдсэн:** тийм. Хэрэглэгчийн зорилго 6A + 6B; 6A нь тусдаа зөвшөөрөлтэй түр deliverable, бүрэн scoring биш. 6B дуусаагүй бол MVP3 бүрэн дуусаагүй; GV хүртэл хаалттай. | MVP3; GV |
| Q27 | Group бүрээс playoff-д дэвших тоо | **OPEN — CHAT EVIDENCE UNAVAILABLE:** v5.5 дахь D36 “яг эхний 2” гэсэн тэмдэглэл эх ярианы шууд нотолгоогоор шалгагдаагүй. Тоог баталгаажтал qualifier-dependent bracket үүсгэхгүй; D25 unresolved cohort мөн автоматаар seed/advance хийхгүй. | Phase 3/6 |
| Q28 | Referee eligibility/claim lifecycle | **OPEN:** лиценз/зэрэглэлийн шалгуур, нэг referee нэгэн зэрэг хэдэн match эзэмшиж болох, claim буцаах/unclaim горим шийдэгдээгүй. D34-ийн нэг-match-н нэг-owner constraint-ийг өөрчлөхгүй. | Phase 4 |
| Q29 | D35 group/bracket edge cases | **OPEN:** 5+ group pairing algorithm; яг бүлэг/entrant count; unequal group composition; single-elimination slot count болон bye-ийн бусад нөхцөл. Зөвхөн 3/4 group pairing D35-д шийдэгдсэн; бусад нөхцөлд автоматаар bracket үүсгэхгүй. | Phase 3/6 |
| Q30 | Referee incident report result confirmation-д нөлөөлөх эсэх | **OPEN:** report-ийг Admin-д хүргэх MVP үйлдэл шийдэгдсэн боловч report байхад referee result confirmation-г хориглох эсэх шийдэгдээгүй. Incident report нь M-6 Protest биш. | Phase 6 |
| Q31 | Нэг category дахь давхардсан Athlete/partner бүртгэл | **OPEN:** category дотор давхар registration, pair member overlap, invitation давхардлын validation/unique constraint шийдэгдээгүй. D38-аар өөр category дахь оролцоог хориглохгүй. | Phase 1/3 |
| Q32 | Legacy `WALKOVER/RETIRED/DISQUALIFIED` status | **OPEN:** шинэ referee workflow-д эдгээр сонголт үгүй; одоо байгаа enum болон өгөгдлийг устгахгүй. Хуучин мөрийг харуулах, тайлагнах, эцэслэх policy шийдэгдээгүй. | Phase 1/3/8 |

### 14.3 Асуултуудын төлөв ба судалгааны QR-тэй зураглал

> ⚠️ Q1–Q32-ийн төлөвийг §14.2 болон v5.6 override §14.4-т тус бүр тэмдэглэв. **OPEN:** Q1-ийн тодорхой gaps, Q3, Q8, Q15, Q21-ийн журам, Q23–Q25-ийн нэмэлт бодлого, Q27 qualifier count, Q28–Q32. Q22-ийн self-claim, Q26 болон зургаан статистикийн төлөвлөгөөний хүрээ хэрэглэгчийн prompt-д дахин заагдсан. Q21/Q24 workflow DEFERRED; Q24-ийн ирээдүйн scope OPEN. Q12-ийн MVP нь in-app polling-only; push тусдаа.

| Төлөвлөгөөний Q | Судалгааны QR/E-тэй хамаарал |
|---|---|
| Q3 (одоогийн дүрмийн эх сурвалж) | **E1**, **E3**, QR1–QR3; баталгаажуулалтгүй тул 6B хаалттай |
| Q13 (багийн формат) | QR9; бүтээгдэхүүний формат шийдэгдсэн, албан дүрмийн хэрэглээ E1/E3-тай тулгах хүртэл хүлээнэ |
| Q14 (standings tie-break) | QR10 нь эх сурвалжийн харьцуулалтад ашиглагдсан; D25 нь бүтээгдэхүүний сонголт |
| Q1 | Зөвхөн анхны шаардлагатай тулгалтаар илрэх тодорхой gap OPEN; үндсэн role/function scope шийдэгдсэн |
| Q8, Q15, Q21, Q23–Q25, Q28–Q32 | Тус бүр §14.2-т **OPEN**; холбоотой scope/процедурын шийдвэр шаардана |
| Q2, Q4–Q7, Q9–Q14, Q16–Q20, Q22, Q26 | §14.2/§14.4-т төлөвлөгөөний хүрээнд шууд заагдсан шийдвэр; холбогдох G1/GM/GV хаалгыг орлохгүй. Q27 OPEN хэвээр (§14.4) |
| E1, E3; QR1–QR3 | ISTF-ийн одоогийн хувилбар ба Монголын холбооны дүрмийн баталгаа дутуу; 6B ScoringEngine-д хориг хэвээр |
| QR4–QR8, QR11–QR15, T1–T8 | ScoringEngine-д хэрэглэхээс өмнө эх сурвалжтай тулган шийдвэрлэнэ; T асуудлыг таамгаар хэрэгжүүлэхгүй |
| Q12 | Notification шийдвэр: MVP нь in-app polling-only; ирээдүйн push тусдаа scope. Soft Tennis QR дугаартай холбоос тогтоогоогүй |
| QR12 | Soft Tennis судалгаанд warning/time-out бүртгэх эсэх тухай scoring асуулт; Q12 notification шийдвэртэй холбоогүй |

---

### 14.4 v5.6 эх сурвалж ба статусын тулгалт

Энэ дэд хэсэг нь v5.5-аас хуулж ирсэн бусад хэсэгт статус зөрсөн тохиолдолд v5.6-ийн хүчинтэй статус болно. Өмнөх ярианы эх сурвалж хайлтаар олдоогүй; v5.5-ийн “Таны шийдвэр” болон D/Q тэмдэглэгээ нь түүхэн баримтын бичвэр боловч энэ шинэчлэлд эх ярианы шууд нотолгоо болж чадахгүй. Иймд §14.4-т шууд дахин заагдаагүй, чатын баталгаанаас хамаарах inherited D/Q шийдвэрүүдийн өнөөгийн статус **OPEN — CHAT EVIDENCE UNAVAILABLE**; v5.5-ийн эх бичвэр нь түүхэн төлөвлөгөөний traceability-д хадгалагдсан, implementation-д дангаар authority болохгүй. Доорх RESOLVED нь одоогийн хэрэглэгчийн prompt-д шууд өгсөн төлөвлөгөөний шаардлагыг л хэлнэ; чатны өмнөх шийдвэрийг шалгасан гэсэн үг.

| Сэдэв | v5.6 статус | Эх сурвалж / хязгаар |
|---|---|---|
| Android, iOS, Web; Flutter; NestJS; PostgreSQL; Prisma; v5.5-ийн архитектур, модуль, phase-ийг суурь болгон хадгалах | **RESOLVED — төлөвлөгөөний суурь** | Энэ шинэчлэлийн хэрэглэгчийн prompt §5; v5.5-ийг үндсэн эх сурвалж болгосон. |
| `MatchResult`, `currentVerifiedResultId`-ийг M3a-1 / Phase 1-д төлөвлөх; Phase 3 Admin ба Phase 6 scoring нэг canonical result contract ашиглах | **RESOLVED — төлөвлөлтийн зарчим** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.1. Үр дүнг баталгаажуулах DB enforcement болон migration батлагдсан гэж үзэхгүй. |
| Same-match FK, VERIFIED-only pointer, revision uniqueness, immutable revisions болон migration-ийн enforcement | **OPEN / PROPOSED** | Хэрэглэгчийн prompt §7.1 эдгээрийг тусгайлан батлуулаагүй бол батлагдсан гэж бичихгүй гэж заасан. GM тус бүр NOT GRANTED. |
| Шүүгч self-claim, тоглолтод нэг үндсэн шүүгч, давхар эзэмшилтээс хамгаалах, Super Admin шүүгчийн эрхийг баталгаажуулах | **RESOLVED — төлөвлөгөөний шаардлага** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.2. Нэг шүүгч зэрэг хэдэн тоглолт хариуцах, license/eligibility болон unclaim-ийн нарийвчилсан журам **OPEN — CHAT EVIDENCE UNAVAILABLE** (Q28). |
| Offline scoring-ийн local encrypted queue; зөвхөн Android/iOS; manual sync; auto-send/replay/merge/overwrite хийхгүй; conflict-ийг Admin шийдвэрлэх | **RESOLVED — төлөвлөгөөний шаардлага** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.3 болон өмнөх өгсөн шаардлагын prompt §4.5. Web offline болон device-to-device sync deferred хэвээр. |
| OTP: 6 оронтой, 5 минут, 3 удаагийн алдааны дараа түр түгжих, шинэ код өмнөхийг хүчингүй болгох, hash хэлбэрээр хадгалах | **RESOLVED — төлөвлөгөөний шаардлага** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.4. OTP provider болон дурдсан хэмжээнээс гаднах нарийвчилсан rate-limit/resend журам нээлттэй бол Q23/Q25-д OPEN хэвээр. |
| MVP-д gateway холбохгүй; гадаад сувгаар төлбөр хүлээн авахыг төлөвлөх; Admin гараар батлах; баталгаажаагүй оролцогчийг draw-д оруулахгүй | **RESOLVED — төлөвлөгөөний шаардлага** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.5. Fee amount, төлбөрийн нотолгоо, төлөвийн нарийвчилсан lifecycle OPEN. |
| Admin Bye-г гараар тохируулах; давхар баг, орхигдсон баг, өөртэйгөө тоглох алдаанаас хамгаалах | **RESOLVED — төлөвлөгөөний шаардлага** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.6. Бусад Bye/slot тоо болон bracket edge case-үүд Q29-ийн хүрээнд **OPEN — CHAT EVIDENCE UNAVAILABLE** хэвээр. |
| Athlete-ийн MVP статистик: Matches played, Wins, Losses, Games won, Games lost, Game difference; ranking нэмэхгүй | **RESOLVED — төлөвлөгөөний хүрээ** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.7 болон v5.5. |
| Notification history, read/unread, read гэж тэмдэглэх, автоматаар устгахгүй, хэрэглэгч өөрийн мэдэгдлийг устгах; audit/system log устахгүй | **RESOLVED — энэ төлөвлөгөөнд өгсөн шаардлага** | Өмнөх өгсөн шаардлагын prompt §5.3. Retention хугацаа OPEN. Мэдэгдэл устгах бүртгэлийг audit-д хэрхэн дүрслэх нарийвчилсан хэлбэрийг шинээр таамаглаагүй. |
| Protest бүрэн workflow болон TeamEncounter бүрэн workflow | **DEFERRED** | Өмнөх өгсөн шаардлагын prompt §6-д Q21, Q24-ийг дараагийн шатанд үлдээсэн. Q21-ийн журам OPEN хэвээр; Q24-ийн ирээдүйн үе шатны нарийвчилсан scope OPEN. Багийн tie-ийн дарааллын шийдвэрийг үүгээр өөрчлөхгүй. |
| Group stage-ээс шалгарах багийн тоо | **OPEN — CHAT EVIDENCE UNAVAILABLE** | Энэ шинэчлэлийн хэрэглэгчийн prompt §8-аар чатны шууд баталгаагүй бол шийдсэн гэж үзэхгүй. v5.5-ийн D36/Q27 бичвэрийг дангаар нь шинэ шууд баталгаа гэж тооцоогүй. |
| Q3 — ISTF-ийн одоогийн дүрэм, Монголын холбооны дүрэм, тэдгээрийн зөрүү; T1–T8/GV нөхцөл | **OPEN — CHAT EVIDENCE UNAVAILABLE** | Хэрэглэгчийн prompt §8; E1/E3/T1–T8 болон GV баталгаажаагүй. ScoringEngine/6B кодын хориг хэвээр. |
| App Store/Play Store release орчин, production domain ба hosting provider | **OPEN — CHAT EVIDENCE UNAVAILABLE** | Хэрэглэгчийн prompt §8; v5.5-ийн Q8/Q15 нээлттэй хэвээр. |
| Club/Coach: нэг клубийн харьяалал, харах эрх, мэдэгдэл, Head/Assistant эрхийн ялгаа, эрх цуцлах/шилжүүлэх, профайлын нууцлал | **OPEN — CHAT EVIDENCE UNAVAILABLE** | Энэ шинэчлэлийн хэрэглэгчийн prompt §7.9-д шалгахыг хүссэн боловч шийдвэрийн эх сурвалж олдоогүй; аль нэг хувилбарыг сонгосон гэж бичихгүй. |
| Q1-ийн нарийвчилсан lifecycle/validation gaps; Q21-ийн нарийвчилсан журам; Q23–Q25-ийн provider болон OTP-ийн дээр жагсаагаагүй нарийвчилсан бодлого; Q28–Q32; v5.5-д OPEN байсан бусад асуудал | **OPEN — CHAT EVIDENCE UNAVAILABLE** (эсвэл v5.5-д OPEN гэж бүртгэсэн хэвээр) | Нэмэлт шууд баталгаа байхгүй; санал болон таамгийг RESOLVED болгохгүй. |
| Баримт бичгийн scope, шинэ файлын нэр, код/DB/schema/migration/seed/dependency/config-д хүрэхгүй байх; G0/G1/GM/GS/GD/GV олгоогүй байх | **RESOLVED — энэ ажлын заавар** | Одоогийн хэрэглэгчийн prompt §§2, 6. Энэ нь хэрэгжүүлэлт эхлүүлэх зөвшөөрөл биш. |

**Хэрэгжүүлэлтийн хамгаалалт:** Хүснэгтэд RESOLVED гэж тэмдэглэсэн нь зөвхөн тухайн шаардлагыг төлөвлөгөөнд хадгалах үндэслэл болно; G1, GM, GS, GD, GV болон deployment зөвшөөрөл олгосон гэсэн утгагүй. Өмнөх ярианы нотолгоо байхгүй асуудлыг энэ баримтаар таамгаар хаахгүй.

---

**Эцсийн төлөв (v5.6):** Зөвхөн төлөвлөгөөний шинэ файл үүсгэж шинэчилсэн; энэ нь хэрэгжүүлэх зөвшөөрөл биш. **G0 олгогдоогүй — Phase 0 эхлээгүй.** Код, database, Prisma schema/migration, seed/bootstrap, dependency, build/config, `.env` болон бусад баримт бичигт өөрчлөлт оруулаагүй. G1, бүх GM, GS, GD, GV **NOT GRANTED** хэвээр. §14.4-т listed асуудлуудаас бусад v5.5 OPEN зүйлс мөн нээлттэй хэвээр; нотолгоогүй түүхэн шийдвэрийг дахин баталгаажсан мэт үзэхгүй. Дараагийн ил тод зөвшөөрөл хүртэл implementation эхлэхгүй.

---

## 15. v1 → v5.6 өөрчлөлтийн бүртгэл

v4/v5/v5.1-ийн өмнөх шийдвэрүүдийг хадгалж, v5.2 болон v5.3-ийн батлагдсан scope/gate-ийг хэвээр авч үлдэв. v5.4-д зөвхөн категори холбоос, fee scope, M3a status synchronization, MAIN scorer source-of-truth, canonical MatchResult, random draw, placement тайлан, Web queue key-management-ийн санал/Open нөхцөлийг тодруулсан.

| # | Шинэчилсэн зүйл | Төлөвлөгөөнд тусгасан шийдэл | Хаана |
|---|---|---|---|
| 1 | Чансаа, статистик | Чансаа MVP-ээс бүрэн хасагдсан; RankingEntry/API/UI/service байхгүй. Phase 5 нь баталгаажсан бодит үр дүнгээс 5 display group/6 numeric field тооцно; M-4 ranking formula future decision хэвээр | §2, §7, §8, §10, Phase 5, §12 |
| 2 | Дүрмийн хөдөлгүүр | E1/E3, T1–T8, GV-1…GV-7 баталгаажаагүй/зөвшөөрөгдөөгүй үед 6B ScoringEngine бичихгүй; 6A game-result урсгал тусдаа G1/GM шаарддаг | §9, Phase 6, §14 |
| 3 | Offline/live scoring | Durable local queue, sync-check, шүүгчийн ил тод баталгаа, manual conflict resolution, per-match event idempotency, CAS optimistic locking, scorer lease, immutable Undo, нэг transaction-ийн хамгаалалтыг тодруулсан | §7, §8, §9 |
| 4 | Migration dependency | M0–M7 dependency ба тусгай зөвшөөрлийг ялгасан; M3a expand/backfill/contract тус тусдаа; M3b conditional; M2R одоогийн graph-оос хасагдсан | §7, §12, §14 |
| 5 | MVP/Phase дараалал | MVP1=Phase0–2; MVP2=Phase3; MVP3=Phase4+6, 6A түр deliverable ба 6B completion шаардлага; MVP4=Phase5; MVP5=Phase7–8. | §11, §12 |
| 6 | Q1, Q13/Q24, Q26 | Q1 үндсэн шаардлага шийдэгдсэн, зөвхөн тулгалтаар олдох нарийн gap OPEN; Q13 формат шийдэгдсэн ба Q24 workflow scope тусдаа OPEN; Q26 шийдэгдсэн — 6Bгүй MVP3 complete биш | §2, §7, §9, §10, §14 |
| 7 | Q17–Q20 | Зургаан verified-result statistic; correction/undo давхар тоолохгүй; 6A/6B Undo ялгаатай; offline queue manual sync/conflict resolution хүртэл хадгалагдана | §5, §9, Phase 5, §14 |
| 8 | Migration safety, Phase 0, backend scope | Unknown status backfill-ийг зогсоож quarantine/manual review-д үлдээнэ, 0/default болгохгүй; backup/rollback/GM тусдаа. E1/E3 баталгаа Phase 0 эхлэхэд биш 6B/GV-д шаардлагатай. Backend implementation нь G1/GM/GS хүлээнэ | §2, §7, Phase 0–1, §14 |
| 9 | Төлөв ба хязгаарлалт | Энэ засвар зөвхөн төлөвлөгөө; G0 болон бусад хаалга олгогдоогүй, Phase 0/хэрэгжүүлэлт/migration эхлээгүй | Гарчиг, §14–15 |
| 10 | Canonical result workflow | Phase 3 ADMIN entry, 6A Referee game result, 6B engine-derived result нэг canonical MatchResult contract ашиглана; verify/reject/correction ба audit ялгаатай; winner-г баталгаагүй дүрмээр таамаглахгүй | §8.4, Phase 3, Phase 6 |
| 11 | Түүхэн (v5.1) — Q22 referee claim | Тухайн хувилбарт Q22 OPEN үед claim API/UI идэвхгүй, түр хугацаанд ADMIN assignment гэж төлөвлөсөн. Үүнийг D34/v5.5 шинэчилж, referee self-claim-ийг шийдсэн; одоогийн төлөв §8.3, Phase 4, §14-т байна | §8.3, Phase 4, §14 |
| 12 | Web auth/CORS орчин | Development, staging, production cookie/CORS тусдаа; Q8 production domain OPEN нь localhost болон staging-г блоклохгүй | §3.3–3.4, §12 |
| 13 | App ID ба bootstrap | Phase 0 development ID зөвшөөрөгдөнө; production ID/signing Q15-ийн дараа. Bootstrap script бичих/test DB-д шалгахыг shared DB execution-ээс салгаж, production ADMIN-д GS + deployment owner approval шаардсан | §3.5, Phase 0–1, Phase 8 |
| 14 | Staging Validation | MVP-ийн дараах хөнгөн шалгалтыг Phase 8 release authorization-оос салгаж тодорхойлсон | §12.4 |
| 15 | TeamEncounter statistics | Q24/M3b шийдэгдэх хүртэл parent/child counting OPEN; нэг бодит child match давхар тоологдохгүй | Phase 5 |
| 16 | 6B point-level scoring | Point бүртгэхэд engine зөвхөн батлагдсан ruleConfig-аар game/match үр дүнг автоматаар бодно; 6B-д manual `GAME_RESULT` байхгүй; point Undo бүх derived state-г атомик буцаана; GV хүртэл хаалттай | §7, §8.4, §9, Phase 6 |
| 17 | Deciding game | First-to-7, win-by-2 нь зөвхөн санал; E1/E3/GV-ээс өмнө батлагдсан дүрэм гэж үзэхгүй, идэвхжүүлэхгүй | §9, Phase 6 |
| 18 | Түүхэн (v5.3) — Draw ба advancement | Тухайн хувилбарт random draw MVP-д орохгүй, manual draw workflow OPEN/идэвхгүй гэж үзсэн. D35/v5.5 нь зөвхөн тодорхой single-elimination болон 3/4-group горимын Admin manual placement/group workflow-г тогтоож, random draw болон бусад bracket edge case-ийг OPEN хэвээр үлдээсэн; D36 qualifier count-ийг яг 2 болгосон | §8.2, §10.1, Phase 3, Q27 |
| 19 | Bootstrap | Script зөвхөн Phase 0/1 G1-ийн дараа бичигдэнэ; test DB/shared dev/staging/production execution бүр тусдаа GS; production ADMIN-д deployment owner approval нэмэгдэнэ | Phase 1, §12, §14 |
| 20 | Эх шаардлагын тулгалт | `App архитектур.docx` болон өмнөх төслийн шаардлагын баримтаас Remember Me, бүртгэл, хос invitation, tournament detail/fee, live score, draw, групп, referee/admin, medal/report, coach protest-ийг MVP/Future/Open-оор ангилав; нарийвчилсан шийдвэргүй хэсэг OPEN | §10.1, Phase 3–7 |
| 21 | Statistics scope | Шийдэгдсэн 5 display group: Matches played; Wins; Losses; Games won / Games lost; Game difference — яг 6 numeric field; зөвхөн UI label OPEN байж болно; ranking, win%, recent-5, point metric MVP биш | §10, Phase 5 |
| 22 | Claim/migration ID namespace | Referee claim-ийн requirement issue `ISS-CLAIM`; Notification schema migration `M7`, approval gate `GM-M7`. Q22 нь Phase 4-өөр хязгаарлагдаж, MVP5 dependency биш | §2, §7, §10, §11, §12, §14 |
| 23 | Q12 ба QR12 | Notification-ийн Q12-ыг Soft Tennis rules research-ийн warning/time-out QR12-оос салгасан; хооронд холбоо гэж үзээгүй | §14.2–14.3 |
| 24 | Түүхэн (v5.4) — MVP2/MVP3 scope | Тухайн хувилбарт manual draw-ийн нарийвчилсан workflow OPEN байсан. D35/v5.5 нь дэмжигдэх bracket горимын manual workflow-г тодорхойлсон; fee/payment-ийн үл шийдэгдсэн хүрээ болон online gateway MVP-д орохгүй хэвээр. `Point add` нь зөвхөн 6B, GV-1…GV-7 ба explicit GV-ийн дараа | §10.1, §12.4 |
| 25 | Offline queue isolation | Logout/restart-д queue хадгалагдана; user ID болон match ID-д холбож, өөр account queue-г ашиглахыг хориглоно | §9.3, §12.3 |
| 26 | Canonical result / event backfill | Phase 3 `ADMIN_ENTRY` canonical MatchResult ба AuditLog snapshot байна; M4 event-д хойноос event backfill хийхгүй; 6A ижил result contract-ийг өөрийн event provenance-той хэрэглэнэ | §8.4, §12.3 |
| 27 | v5.4 cross-section consistency | TournamentCategory 1:N ба Registration/Match/conditional TeamEncounter FK; fee scopes OPEN; M3a status sync OPEN; RefereeAssignment MAIN/source consistency; canonical MatchResult/correction; random draw болон Web offline encryption OPEN; verified placement proposal тусдаа GM | §7.2–7.6, §8.2/8.4/8.5, §10.1, Phase 3/7, §14 |
| 28 | **v5.5 D33–D40 шийдвэр ба зөрчил засвар** | Per-Match Best of 3/5/7/9 формат ба winner threshold (D27/GV өөрчлөхгүй); referee self-claim, DB race guard, Q22 resolved; D35 single-elimination/manual group+knockout mode, 3/4 group pairings; D36 fixed 2 qualifier, Q27 resolved; D37 referee confirmation direct VERIFIED + optional incident report, Protest биш; D38 олон category athlete registration; D39 durable manual-sync queue хэвээр; D40 WO/RET/DQ шинэ UI flow-оос хасаж legacy enum/data-г хадгалах OPEN policy. MatchResult migration-ийг M3a-1/Phase 1-д санал болгож, same-match FK + unique revision; Phase 3/6 canonical result workflow, status transitions, admin/referee permission ялгав. @nestjs/observe manifest/import/placeholder шалгасан; operational validation Phase 0. | §1–2, §7–12, §14–15 |
| 29 | **v5.6 — нотолгооны тулгалт ба шинэ requirements** | v5.5 бүх агуулгыг хадгалж, metadata-г v5.6 болгосон; MatchResult-ийн төлөвлөлтийн зарчим ба DB enforcement-ийн ялгаа, referee/OTP/offline/payment/Bye/statistics/notification шаардлагуудын эх сурвалж ба статусыг §14.4-т тусгасан; Q3, group qualifier count, release/domain, Club/Coach болон чатнаас баталгаажаагүй бусад шийдвэрийг OPEN хэвээр үлдээсэн; Q21/Q24-ийг өгсөн prompt-д заасны дагуу DEFERRED болгосон; бүх approval gate NOT GRANTED. | §14.4–15 |

**v5.5 ажлын хүрээнд өөрчлөгдсөн цорын ганц төслийн файл:** `IMPLEMENTATION_PLAN.md`. **v5.6 ажлын хүрээнд үүсгэсэн цорын ганц файл:** `IMPLEMENTATION_PLAN_v5.6.md`. Код, Flutter, backend, Prisma schema, database/migration, seed/bootstrap, бусад баримт бичиг болон `.env`/secret өөрчлөөгүй; файл устгаагүй, нэр солиогүй, зөөгөөгүй; migration ажиллуулаагүй, dependency суулгаагүй/шинэчлээгүй, commit хийгээгүй. G0/G1/GM/GS/GD/GV бүгд NOT GRANTED.
