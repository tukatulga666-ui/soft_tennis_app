# Soft Tennis онооны системийн дүрмийн судалгааны тайлан

> **Статус: ЗӨВХӨН СУДАЛГАА.** Огноо: 2026-11-01.
> Энэ тайлангийн үеэр код, backend, Flutter, DB, Prisma schema/migration/seed, мөн `IMPLEMENTATION_PLAN.md`, `PROJECT_ANALYSIS.md` файлуудад **хүрээгүй**. Зөвхөн энэ шинэ тайланг үүсгэсэн.
> Эх сурвалжуудын түр хуулбар (PDF, текст) нь төслийн хавтсаас **гадуур**, session-ийн `files/` хавтсанд хадгалагдсан.
> **Таны зөвшөөрөлгүйгээр дүрмийн хөдөлгүүрийн код бичиж эхлэхгүй.**

---

## 1. Товч дүгнэлт

1. **Таны өгсөн PDF нь "2011 оны дүрэм" биш, 2004 оны дүрэм юм.** Нүүр хуудсанд: *"As approved by ISTF, to be effective as of January 1, 2004 … 1st Edition 2011 … Published by ASTFI (India)"*. 2011 нь Энэтхэгийн холбооны хэвлэлийн он; дүрмийн хүчин төгөлдөр огноо нь 2004.
2. **ISTF-ийн албан ёсны сайт** (`softtennis-istf.com/technical-rules/`) одоогоор дүрмийн бүтэн текстийг агуулж байна (2026-11-01-нд уншсан). **Гэвч тэнд хэвлэлийн дугаар, батлагдсан/хүчин төгөлдөр огноо ХАРАГДАХГҮЙ.** Иймд "энэ нь одоогийн хүчин төгөлдөр хувилбар" гэдгийг **бүрэн баталгаажуулж чадаагүй.**
3. Гуравдахь эх сурвалж: **ASTF-ийн "International Rules for Competitions (revised in 2019)"** — огноотой, нэр нь "revised in 2019". Өгүүллийн дугаар шинэчлэгдсэн ч **оноолтын өгүүллүүдийн текст ISTF сайттай үгчлэн таардаг.**
4. **Оноолтод хамаарах үндсэн дүрэм (point/game, deuce/advantage, 7 онооны final game, 3/5/7/9 game, serve/side change, singles/doubles) 2004 (2011 хэвлэл), ISTF сайт, ASTF 2019 — гурван эх сурвалжид агуулгаараа ӨӨРЧЛӨГДӨӨГҮЙ** байна. Өөрчлөлт нь голдуу тоног төхөөрөмж, талбайн хэмжээ, албан тушаалтны чиглэл, ранжирын tie-break-ийн дараалал зэрэг оноолтоос гадуур зүйлс.
5. **Байхгүй/баталгаагүй:** оноо дуудах glossary (Love/15/30/40 эсвэл 1/2/3), Монголын Холбооны дотоод журам, ISTF-ийн хэвлэлийн огноо, doubles тоглогчдын "серв/хүлээн авагчийн бус" байрлалын албан ёсны заалт. Эдгээрийг **таамаглаагүй.**
6. Интернет дэх хоёрдогч эх сурвалж (hobby сайт, AI хураангуй)-ууд **албан ёсны текстээс зөрж байна** (жишээ нь "нэг л serve", "7 оноотой сэт, best-of-3"). Тэдгээрийг **үндэслэл болгоогүй.**

---

## 2. Ашигласан эх сурвалжууд

| ID | Эх сурвалж (нэр) | Хувилбар / хэвлэл | Огноо | Холбоос | Төрөл ба найдвартай байдал | Хэрхэн ашигласан |
|---|---|---|---|---|---|---|
| **S1** | *Rules of Soft Tennis* ("As approved by ISTF … effective January 1, 2004, including Guidelines for Umpiring"), ed. Hasmukh Vegda, 1st Edition, published by Amateur Soft Tennis Federation of India (ASTFI) | **1st Edition 2011** (дүрэм: **2004 оноос хүчин төгөлдөр**); агуулгад "Proposed Revisions" (Chart 1–2) орсон. SHA-256: `F662A1B9…06096277` | Хэвлэл 2011; дүрэм 2004-01-01 | https://softtennis.in/assets/softtennis_pdf/ISTF_Rules.pdf | **Албан ёсны ISTF дүрмийн үндэслэлтэй хуулбар** (үндэсний холбоо хэвлэсэн). Гэвч хуучирсан байж болно | **Үндсэн эх сурвалж** (таны заавар). Текстийг `pypdf`-ээр бүрэн задалсан |
| **S2** | *Technical Rules* — ISTF албан ёсны вэб сайт (Doubles, Singles, Umpiring, Operations of Competitions) | **Хэвлэлийн дугаар/батлагдсан огноо заагаагүй.** Өгүүллийн дугаар S1-тэй адил (Net=12, Ball=13, Final game=18, Change=32). Сайтын "©2026" | Уншсан: **2026-11-01** (HTTP `Date: Sun, 01 Nov 2026`) | https://softtennis-istf.com/technical-rules/ (холбоос: https://softtennis-istf.com/play/rules-and-equipment/) | **Албан ёсны байгууллагын сайт — гэхдээ тухайн текстийн хувилбар/огноо тодорхойгүй.** Сайт өөрөө "latest officially approved ISTF rules … shall prevail" гэж анхааруулна | **"Одоогийн ISTF" гэж хамгийн ойр эх сурвалж.** Хувилбарыг баталгаажаагүй |
| **S3** | *International Rules for Competitions — DOUBLES / SINGLES* **(revised in 2019)** — Asian Soft Tennis Federation (astf.asia) | **Revised in 2019** (файлын нэр). PDF metadata: үүсгэсэн 2021-08-30; 11 хуудас. SHA-256: `60AE98A1…2CB2066` | 2019 (засвар); файл 2021 | https://astf.asia/files/10_Rules_for_Competition_(revised_in_2019)_b.pdf | Баталсан бүс нутгийн холбооны нийтлэл ("International Rules"). Өгүүллийн дугаар шинэчлэгдсэн боловч **дотоод лавлагаа (Article 18.1, 21, 29(1)) хуучин дугаараараа үлдсэн** — хагас засвар | Огноотой "шинэ" хувилбарын жишиг; S1/S2-той тулгасан |
| **S4** | *Guide to the 2nd India International Soft Tennis Championship* (зохион байгуулагчийн журмын жишээ) | 2025 оны тэмцээн (2025-03-16…22); PDF-ийн огноо 2024-11-29 | 2024-11 | https://astf.asia/files/2025/2025_W1_Guideline.pdf | Тухайн тэмцээний журам (ISTF дүрэм биш) | **"Зохион байгуулагчийн тусгай журам"-ын бодит жишээ** (§6) |
| S5 | andys.pro "Basic Rules / Scoring System in Soft Tennis" | Хувилбар/огноо байхгүй | — | https://soft-tennis.andys.pro/basics/rules/ , …/scores/ | Албан бус, **албан ёсны текстээс зөрж байна** ("7 оноотой сэт", "нэг serve", "best-of-3") | ❌ **Ашиглаагүй**; зөрчлийн жишээ болгон тэмдэглэв |
| S6 | Хайлтын AI хураангуйнууд (Bing-ээс) | — | 2026-11-01 | — | Зарим нь "зөвхөн нэг serve", "2 онооны зөрүүтэй 4 оноо" гэх мэт **буруу** мэдээлэлтэй | ❌ **Ашиглаагүй** |

> Монголын Софт Теннисний Холбооны дотоод дүрэм/журмыг хайхад **олдсонгүй** → баталгаагүй (§7).
> ISTF-ийн нууц/хаалттай (members-only) албан ёсны PDF байж болзошгүй; сайтад "латест хувилбарыг ISTF Secretariat-аас (softtennisistf@gmail.com) авна" гэсэн лавлагаа бий. Би тэдэнтэй холбоо барьж **чадаагүй.**

---

## 3. Хувилбарын асуудал — "2011" ба "одоогийн" ISTF дүрэм

| Асуулт | Дүгнэлт | Баталгаа |
|---|---|---|
| S1 хэзээ хүчин төгөлдөр болсон бэ? | **2004-01-01** (нүүр хуудас) | ✅ S1 |
| S1-ийн 2011 хэвлэл юу гэсэн үг вэ? | ASTFI-ийн 1st Edition, Энэтхэгт хэвлэсэн. ISTF-ийн **2011 оны шинэ дүрэм биш**. Агуулгад "Proposed Revisions" (Chart 1, 2) бий | ✅ S1 |
| ISTF сайтын текст аль хувилбар вэ? | **Тодорхойгүй.** Өгүүллийн дугаар S1-тэй адил, текст нь S3 (2019)-тэй оноолтод таарна; гэвч өгүүллийн дугаар S3 (2019)-ээс ялгаатай (S3-д Illuminance, ceiling height 2 шинэ өгүүлэл нэмэгдсэн) | ⚠️ Баталгаагүй |
| Одоогийн албан ёсны хэвлэл гарсан эсэх? | S2 нь ISTF-ийн өөрийн сайт тул хамгийн ойр. Гэвч S3-ийн (2019) нэмэлтүүд S2-д байхгүй → S2 нь S3-аас **хуучин эсвэл өөр хөдөлгүүртэй** байж болзошгүй | ⚠️ ISTF-ээс лавлах шаардлагатай |
| Оноолтод хамаарах өөрчлөлт байна уу? | **Олдсонгүй** (S1 ↔ S2 ↔ S3: агуулгаараа адил) | ✅ Гурван эх сурвалжийг ойлгож тулгасан |

**Хэрхэн тулгасан:** S1 (бүрэн текст, ~87 KB), S2 (бүрэн Doubles+Singles+Umpiring+Operations, ~69 KB), S3 (11 хуудас Competition Rules) — өгүүлэл бүрээр уншиж, оноолт/serve/side/singles-тэй холбоотой өгүүллүүдийг мөр мөрөөр харьцуулсан.

---

## 4. Дүрэм тус бүрийн шалгалт

Тэмдэглэгээ: **S1** = 2004/2011, **S2** = ISTF сайт, **S3** = ASTF 2019. Өгүүллийн дугаар: `S1 / S2 / S3`.

### 4.1 Point болон Game-ийн оноолт — Article 18 / 18 / 20

| Зүйл | Дүрэм (3 эх сурвалж адил) |
|---|---|
| Game хожих | Game-д **эхлээд 4 оноо** авсан тал game-ийг хожно ("A pair who has first won four points in a game shall win the game") |
| Оноо тэнцэх | Хоёр тал **3 оноотой** болбол **deuce** (§4.2) |
| Оноо дуудах (Love/15/30/40 эсвэл 1,2,3) | ❌ **Заагаагүй.** Дүрэм "points" гэж тоолдог. Дуудлагын glossary ("Umpire's Terms and Score Counting") нь **хавсралт хуудсанд** байх бөгөөд S1/S2/S3-ын задалсан текстэд **ороогүй** → **баталгаагүй** |
| Оноо ялагдах тохиолдлууд | Art 35 / 35 / 37 — Out, Two bounces, Net touch, Dribble/Carry, Tip, Interfere гэх мэт (цэг бүрийн шалтгаан). Серв: Fault, Double fault (Art 25–27) |
| Тоглолтын оноо | Game-ийн тоо (`games won`). Оноо (points) нь ranking tie-break-д ашиглагдана (Art 10 Operations) |

### 4.2 Deuce / Advantage — Article 18.1 / 18.1 / 20.1

- Хоёр тал **3–3** → **"deuce"**.
- Deuce-ийн дараа 1 оноо авсан тал **advantage** авна; **дараагийн оноог ч** авбал game хожно.
- Advantage-тай талын эсрэг тал дараагийн оноог авбал **дахин deuce**.
- **Дээд хязгаар (cap) заагаагүй** — зөрүү 2 гарах хүртэл үргэлжилнэ.
- Хүчин төгөлдөр байдал: ✅ **S1 = S2 = S3** (үг дамжуулан адил).
- **Үр дагавар:** game = `max(a,b) ≥ 4` ба `|a−b| ≥ 2`. (Энэ нь дүрмийн текстээс гарсан *логик дүгнэлт*; дүрэм өөрөө томьёо өгөөгүй.)

### 4.3 7 онооны шийдвэрлэх game (final game) — Article 18.2 / 18.2 / 20.2

| Зүйл | Дүрэм |
|---|---|
| Эхлэх нөхцөл | Хоёр тал **N/2-ийн хагас** game хожсон үед: **3-game match: 1–1**, **5-game: 2–2**, **7-game: 3–3**, **9-game: 4–4** → дараагийн (сүүлийн) game нь **final game** |
| Хожих оноо | **7 оноо** ("Notwithstanding Article 18.1 … 7 points … shall win the game and the match") — энэ үед 4-оноо/3–3 deuce дүрэм **үйлчлэхгүй** |
| Тэнцэх | **6–6** → **deuce**, дараа нь энгийн advantage (18.1(1),(2)) |
| Дээд хязгаар | Заагаагүй |
| Үр дагавар | Final game-д 7-6 хожил **боломжгүй** (6–6 нь deuce) → 7–≤5 эсвэл deuce-ийн дараа 2 онооны зөрүү |
| **15-point match** | Final game нь 15 оноо, **14–14 → deuce** (Art 18.3). Хуучин (S1) ба шинэ (S2/S3)-д адил |
| Хүчин төгөлдөр байдал | ✅ **S1 = S2 = S3**. S1 нь "the following shall be called the final game", S2/S3 нь "the following **7th** game" — **7-game match-ийн хувьд агуулга адил**; бусад формат "same procedures" |

### 4.4 3, 5, 7, 9 game-ийн формат — Article 17 / 17 / 19, Art 19 / 19 / 21

| Формат | Хожих game | Final game эхлэх оноо | Эх сурвалж |
|---|---|---|---|
| 3-game | 2 | 1–1 | Art 17.2, 18.2 |
| 5-game | 3 | 2–2 | Art 17.2, 18.2 |
| **7-game** | **4** | **3–3** | Art 17.1 ("7 or 9 in principle"), 18.2 |
| **9-game** | **5** | **4–4** | Art 17.1, 18.2 |
| 15-point match | 15 оноо | 14–14 deuce | Art 17.2, 18.3 |
| 3-set / 5-set | Set = 15 оноо **эсвэл** 3/5/7/9 game; олонхийг нь хожсон тал | — | Art 17.2, 19.2 |

- **"7 эсвэл 9 game нь *зарчмын хувьд* (in principle)"**; 3/5-game, 15-point, set-тэй тоглолт **"болно"** (can be played). Тэмцээнд аль нь хэрэглэгдэхийг **зохион байгуулагч шийднэ** (Operations Art 9: *"The number of games in a match shall be decided by the host/managing organizations … in the guide"*).
- **Singles: "7 game *in principle*"** (Singles Art 4 / 5 / 5). **Doubles:** 7 эсвэл 9.
- Match-ийн ялагч: **олонхи game-ийг эхэлж хожсон** (Art 19.1).
- Энэ нь таны backend-ийн `maxGames` (3/5/7/9 гэж сэтгэгдэлд бичсэн) утгатай **таарч байна** — гэхдээ 15-point, set формат `maxGames`-д багтахгүй.
- ✅ **S1 = S2 = S3**.

### 4.5 Үйлчилгээний (serve) ээлж солигдох — Article 32.1/32.2, 24, 29

**(a) Энгийн game (final game-аас бусад)** — Art 32.1 / 32.1 / 34.1
- Servers/receivers **game бүр дууссаны дараа солигдоно** ("alternate serving at the completion of each game, except for the final game").
- **Singles:** серв хийж буй тоглогч **нэг game-ийн турш** серв хийнэ; дараагийн game-д эсрэг тал (Singles Art 3.1 / 4.1 / 4).
- **Doubles:** серв хийх *талын* **хоёр тоглогч 2 оноо тутамд ээлжлэнэ** ("Each player of Servers … shall alternately serve for two consecutive points", Art 24.2 / 24.2 / 26.2), **game дотор** анхны дараалал өөрчлөгдөхгүй.
- Серв хийх талбай: **баруун → зүүн → баруун…** цэг бүрээр (Art 24.1) — ("diagonally opposite service court, starting from the right … and then from the left").

**(b) Final game** — Art 32.2 / 32.2 / 34.2
- Хоёр тал **2 оноо тутамд** серв солилцоно ("alternate serving for every two points").
- **Doubles-ийн 8 онооны эргэлт** (Art 32.2(1)–(6)):

| Оноо | Серв хийгч | Хүлээн авагч (дүрмээр заасан хэмжээгээр) |
|---|---|---|
| 1–2 | Серв хийх эрхтэй талын **тоглогч A1** (аль нэг нь) | Эсрэг талын хүлээн авагчид Art 29-ийн дагуу баруун/зүүн ээлжээр |
| 3–4 | Анхны хүлээн авсан талын **нэг тоглогч B1** (аль нэг нь) | "A-ийн 1–2-д серв хийсэн тоглогчдын **аль нэг** нь 3-р оноог хүлээн авна" |
| 5–6 | A талын **нөгөө** тоглогч **A2** | (дүрмээр тодорхой заагаагүй) |
| 7–8 | B талын **нөгөө** тоглогч **B2** | (дүрмээр тодорхой заагаагүй) |
| 9+ | Дээрх **1–8-ын дарааллаар давтана** (Art 32.2(6)); "order … shall not be changed during a game" (32.2(7)) | |

- **Singles final game:** хоёр тоглогч **2 оноо тутамд** серв ээлжилнэ; эхний сервийг дүрмээр серв эрхтэй тоглогч эхэлнэ (Singles Art 3.2 / 4 / 4.2).
- **Final game-д хэн эхэлж серв хийх вэ?** "Серв хийх эрхтэй талын тоглогч" ("in accordance with the rules") гэж заасан бөгөөд энгийн game-үүдийн serve солилт (Art 32.1) үргэлжилнэ гэж **ойлгогдох** боловч **нэг тодорхой өгүүлэл үүнийг шууд хэлээгүй** → ⚠️ **тайлбар** (§8).
- ✅ **S1 = S2 = S3** (өгүүллийн дугаар л өөр).

### 4.6 Талбайн тал (side/end) солигдох — Article 32 / 32 / 34

| Нөхцөл | Дүрэм |
|---|---|
| Энгийн game-ууд | **"Сондгой game" дууссан бүрт** тал солино ("change sides at every time the odd games completed") — 1, 3, 5, 7… дахь game-ийн дараа |
| Final game | **Эхний 2 оноо**-ны дараа, дараа нь **4 оноо тутамд** (2, 6, 10, 14… оноо) тал солино |
| Final game-ийн өмнө амралт | "Let's Play": тал солихдоо / final game эхлэхийн өмнө **1 минутаас** илүү саатуулж **болохгүй** (Art 15(2)). Final game-ийн **тал солих үед амрах нь хориотой** (Art 15(2)-⑤) |
| Short match (15-point) | ⚠️ Art 15(2) нь "short match-д 10 оноо дууссаны дараа тал солих" гэж **дам** дурдсан; тал солих шууд өгүүлэл олдсонгүй (Art 32.2 final game-тэй адил гэж ойлгогдоно) |
| Тоглолт түр зогсоод үргэлжлүүлэх | Өөр талбай/дараа өдөр бол **тал сонгох эрхтэй** тал (match эхлэхэд сонгох эрхтэй байсан) сонгоно; **ижил өдөр, ижил талбайд** бол өмнөх талууд хэвээр (Art 44 / 44 / 46) |
- ⚠️ **"Odd games" тайлбар:** "1-р, 3-р, 5-р… game" гэж **game-ийн дарааллын дугаараар** ойлгогдох боловч (хоёр талын хожсон game-ийн нийлбэр) дүрэмд **тусдаа тодорхойлоогүй** → §8-д асуулт.
- ✅ **S1 = S2 = S3**.

### 4.7 Singles болон Doubles-ийн ялгаа

| Зүйл | Doubles | Singles | Эх сурвалж |
|---|---|---|---|
| Талбайн өргөн | **10.97 м** | **8.23 м** | Art 5 / Singles Art 1–3 |
| Тоглогчийн тоо | 2 pair × 2 тоглогч | 1 vs 1 | Art 16.2 |
| Match game тоо | **7 эсвэл 9** | **7 (зарчмын хувьд)** | Art 17 / Singles Art 5 |
| Энгийн game-ийн serve | Талын хоёр тоглогч **2 оноо тутамд** ээлжилнэ | Нэг тоглогч **game бүхэлд** серв хийнэ; game бүрт эсрэг тал | Art 24.2 / Singles Art 4 |
| Final game-ийн serve | 4 тоглогч, 8 онооны эргэлт | 2 тоглогч, **2 оноо тутамд** ээлж | Art 32.2 / Singles Art 4.2 |
| Хүлээн авагчийн байр | Хос бүрийн хүлээн авагч **баруун эсвэл зүүн** serve court-д тогтмол (game дотор) | Нэг тоглогч | Art 29 |
| Бусад | Doubles-д partner-ийн "Interfere" алдаа (Art 30(3),(4)) | Байхгүй | Art 30 |
| Дүрмийн хамрах хүрээ | Үндсэн | "The rules for the doubles shall be applied for the matters not specified" | Singles Art 1 |
| Оноо, deuce, final game, side change | **Адилхан** | **Адилхан** | Singles Art 5 |

### 4.8 Doubles-ийн тоглогчдын байрлал ба эргэлт

| Асуудал | Дүрэм | Баталгаа |
|---|---|---|
| Серверийн байр | **Base line-ийн ард**, center mark ба sideline-ийн *төсөөллийн үргэлжлэл*-ийн хооронд (S2: "behind the base line and between…"; S1: "behind the middle of base line and within the outcourt area between…") | ✅ (S1/S2 өгүүлэмж ялгаатай — §6 #8) |
| Серв хийх талбай | Баруун → зүүн ээлжээр, диагональ | ✅ Art 24.1 |
| Серв хийгчдийн дараалал | Талын 2 тоглогч **2 оноо тутамд**; дараалал **game дотор** өөрчлөгдөхгүй. "Initial order … in the same one game" гэснээс **game бүрийн эхэнд** дараалал дахин сонгогдохыг *зөвшөөрч байгаа мэт* харагддаг | ⚠️ Шууд заагаагүй |
| Хүлээн авагчдын дараалал | Хүлээн авагч бүр **баруун эсвэл зүүн** service court-д хүлээн авна; **game дотор өөрчлөгдөхгүй**; эхний оноо **баруунд**, дараа зүүнд | ✅ Art 29 |
| Хүлээн авагчийн partner | Серв хүлээн авагчийн хамтрагч **service court-д хүрвэл** (хүлээн авахаас өмнө) эсвэл серв түүнд шууд хүрвэл **оноо алдана** ("Interfere") | ✅ Art 30(3),(4) |
| Серв-хүлээн авагчаас бусад тоглогчдын байр (base line-аас гадна гэх мэт) | **Хоёр хувилбарт хэлэх тусдаа өгүүлэл олдсонгүй.** S1-ийн Chart 2 (#3): *"Positions of players other than server and serve-receiver: Current = Out of base lines [restricted]; **Revised = Free (restrictions removed)**"* | ⚠️ "Revised" нь S1-ийн хуудсанд "санал" гэж гарсан. Одоогийн хүчинтэй эсэхийг **баталгаажуулах боломжгүй** |
| Final game-д тоглогчийн дараалал | §4.5(b) хүснэгт; "order of serve and receive in the pair shall not be changed during a game" | ⚠️ 5–8-р онооны хүлээн авагч тодорхой заагаагүй |
| Алдаатай дараалал | Алдаа **олдсон цэгээс** засна; өмнөх оноо хүчинтэй. Цэг явагдаж байвал дуусгаад **дараагийн цэгээс** засна; 1-р серв fault болсны дараа олдвол **шууд** засаад **1-р сервээс** дахин эхэлнэ (Art 33 / 33 / 35) | ✅ |

---

## 5. Оноо тэнцсэн үед тоглолт хэрхэн шийдэгдэх вэ

| Түвшин | Тохиолдол | Шийдэл (дүрмийн дагуу) |
|---|---|---|
| Game | 3–3 | **Deuce** → advantage → зөрүү 2 хүртэл. Cap байхгүй (Art 18.1) |
| Match | N/2 game тэнцсэн (3–3 / 4–4 …) | **Final game** — 7 оноо; 6–6 → deuce (Art 18.2). **Match дотор тэнцэх (draw) боломжгүй**, учир нь game-ийн тоо **сондгой**; final game нь шийдвэрлэнэ |
| 15-point match | 14–14 | Deuce (Art 18.3) |
| Round-robin: win ratio тэнцсэн 2 баг | Тэдний **хоорондын тоглолтын ялагч** дээгүүр (Art 10(1)) |
| 3+ баг тэнцсэн | Эдгээр багуудын **хоорондох тоглолтуудын win ratio** (Art 10(2)) |
| Дээрх боломжгүй бол | **S2 (ISTF сайт):** (individual) *games won − lost*, дараа нь *points won − lost*; (team) *matches won − lost*, *games*, *points*. **S1 (2004):** *matches won − lost*, *games won − lost*, *points won − lost* (дараалал нь ялгаатай — §6 `#11`) |
| Бүгд тэнцвэл | **Зохион байгуулагч** сугалаа эсвэл өөр аргаар шийдэнэ (Art 10(4)) |
| Тоглолт зогссон / retired | Opponent **хожно**; retire хийсэн талын авсан **оноо, game үлдэнэ** (Art 39 / 12); round-robin дахь retire-ийн үр дүн "zero score"-ээр тооцогдож болно (Art 11) |
| 3 warning | **Red card** → disqualification, эсрэг тал хожно (S1 Art 42.2(3); S2 Art 42.2(2); S3 Art 44.2(2)) |

---

## 6. 2011 (2004) болон одоогийн дүрмийн харьцуулалт

**S1** = 2004/2011 хэвлэл · **S2** = ISTF сайт (undated) · **S3** = ASTF 2019. Баталгаа: ✅ эх сурвалжаар шалгасан · ⚠️ шалгасан боловч тайлбар хэрэгтэй.

| # | Зүйл | S1 (2004/2011) | S2 (ISTF сайт) | S3 (2019) | Оноолтод нөлөөлөх үү? |
|---|---|---|---|---|---|
| 1 | Game = 4 оноо, deuce 3–3, advantage | Адил | Адил | Адил | ❌ Өөрчлөлтгүй ✅ |
| 2 | Final game = 7 оноо, 6–6 deuce; 3/5/7/9 дүрэм | Адил | Адил (+ "7th game", "Notwithstanding") | Адил | ❌ Агуулга адил ✅ |
| 3 | 15-point match (15, 14–14 deuce) | Бий | Бий | Бий | ❌ ✅ |
| 4 | Serve солилт (game бүр, final 2 оноо) | Адил | Адил | Адил | ❌ ✅ |
| 5 | Side change (сондгой game; final 2 → 4) | Адил | Адил | Адил | ❌ ✅ |
| 6 | 1-р/2-р serve, double fault, let, no count | Бий | Бий | Бий | ❌ ✅ |
| 7 | Хүлээн авагчийн order, Art 29(5) "breach of order → Interfere" | (5) байхгүй | **(5) нэмэгдсэн** | Нэмэгдсэн | ✅ **Бага**: дараалал зөрчсөн цэгийн оноо алдах дүрэм (SRC-д тусгах боломжтой) |
| 8 | Серверийн байр | "behind the **middle of** base line and within the outcourt area between…" | "behind the base line and between…" | Адил S2 | ⚠️ Оноолтод **үгүй** (ref-д л) |
| 9 | Error in order (Art 33) | Нэг догол мөр | **3 төрөлд** (change service/side, partner rotation, court selection) тодорхойлсон | Адил S2 | ❌ Агуулга төстэй |
| 10 | Warning (Yellow): хамрах өгүүлэл | Art **15, 38, 40** | Art **38, 40** | 38, 40 | ❌ (15 нь хасагдсан — conduct) |
| 11 | Round-robin ranking tie-break | *Matches won−lost*, *games*, *points* (3-р шатлал) | Individual: *games*, *points*; Team: *matches*, *games*, *points*. **Адил оноотой хоёр баг → 10(1)** буцаан хэрэглэнэ | (S3-д ороогүй) | ✅ **Тийм (ranking)** |
| 12 | Withdraw (Art 39) өгөгдөл | "points & games … effective" зөвхөн (2)-д | **Бүх тохиолдолд** | Адил | ✅ **Бага:** retire-ийн оноо хадгалах |
| 13 | Disqualification (Red card = 3 warning) | "Player" / "same one player" **+ team order алдаа** | "**pair**", team заалт хасагдсан | "pair" | ⚠️ Doubles-д ижил |
| 14 | Protest / coaching | Chart 2: *Protest* Allowed → **Not allowed (inquiry only)**; *Coaching* Allowed → **Not allowed** | Art 38, 40: advice **хориотой**, protest **хориотой** | Адил | ❌ (ref-ийн үйл ажиллагаа) |
| 15 | Бөмбөгний bounce | 75–80 см | **70–80 см** | 70–80 см | ❌ Тоног төхөөрөмж |
| 16 | Бөмбөгний диаметр | 6.6 см | 6.6 ± 0.1 см | Адил | ❌ |
| 17 | Net metal cord | 4.5 **cm** (typo) | 4.5 **mm** | 4.5 mm | ❌ |
| 18 | Outcourt | >8 м / >6 м | >8 м / >6 м | **6.4 м / 3.66 м (recommended)** | ❌ |
| 19 | Umpire chair | 1.5 м | 1.5 м | **1.5–2.44 м** | ❌ |
| 20 | Illuminance, ceiling height | Байхгүй | Байхгүй | **Нэмэгдсэн (500 lux; 9.14 м/4.87 м)** | ❌ |
| 21 | Surface | "artificial grass" | "**sanded** artificial grass" | Адил S2 | ❌ |
| 22 | Line width (non-base) | Заагаагүй | Заагаагүй | **2.5–5 см** | ❌ |
| 23 | Өгүүллийн дугаар | Net=12, Ball=13, Match=16 | Адил S1 | **+2 (Net=14, Ball=15, Match=18)** | ⚠️ Дугаар *лавлагаа* хийхэд ашиглана |
| 24 | Дотоод лавлагаа | Зөв | Зөв | ⚠️ **Хуучин дугаараа хадгалсан** (жишээ: "Article 21" ≠ шинэ 23) | Баримтын чанар |

**Дүгнэлт:** *Оноолт, deuce/advantage, final game, formats, serve/side солилт* — **гурван эх сурвалжид өөрчлөлтгүй.** Өөрчлөлтүүд тоног төхөөрөмж, талбай, зохион байгуулалт, warning/disqualification-ийн томъёолол, ranking tie-break дараалалд л байна.

---

## 7. Албан ёсны дүрэм ба зохион байгуулагчийн тусгай журам

| Давхарга | Жишээ / агуулга | Эх сурвалж |
|---|---|---|
| **1. ISTF албан ёсны дүрэм** (Rules for Competitions: Doubles + Singles; Rules for Umpiring; Rules for Operations) | Оноолт, deuce, final game, serve/side, singles/doubles | S1, S2, S3 |
| **2. Үндэсний холбооны дотоод дүрэм ("local rules")** | Operations Art 8(1): дотоод дүрмийг *"national competitions-д"* хэрэглэж болно — **заавал guide-д бичнэ**. **Монгол Улсад** байгаа эсэхийг **олж чадсангүй** | S1/S2 Art 8 |
| **3. Тэмцээний зохион байгуулагчийн журам ("Guide to Competitions")** | Тэмцээний нэр, хугацаа, төрөл, формат, шалгаруулах арга, ranking, draw, ball брэнд, торгууль зэрэг. **Дүрэмд заасан "зохион байгуулагч шийднэ" өгүүллүүд:** match-ийн game-ийн тоо (Art 9), эрх олгох/орлуулах (Art 6, 7), хэлбэр (tournament/round robin/combination), багийн тоглолтын дараалал, tie-break-ийн эцсийн хэлбэр (Art 10(4)), warm-up-ыг товчлох | S1/S2 Operations Art 2, 5–10 |
| **Жишээ (S4, 2025):** | • "Competition shall be conducted in accordance with the effective Rules of Soft Tennis of ISTF"<br>• **Doubles: best of 9 games; Singles: best of 7 games**<br>• Team tie: **(1) doubles – (2) singles – (3) doubles**, 3 тоглолт; **2 хожсон баг ялна, үлдсэн тоглолт тоглогдохгүй**; нэг тоглогч tie-д зөвхөн **1** тоглолт<br>• Бүх тоглолт **knock-out**<br>• Entry, байршил, ball, торгууль | S4 |

**Хэрэглээний дүгнэлт:** `ruleConfig` нь **албан ёсны суурь + тэмцээн тус бүрийн override** гэсэн хоёр давхарга байх ёстой (§9.4). Ямар override-ыг **Монголын тэмцээн** хэрэглэдгийг та баталгаажуулах шаардлагатай.

---

## 8. Дүрмийн *тайлбар*-ын асуудлууд (текстэд шууд заагаагүй)

| # | Асуудал | Эх сурвалжид юу байгаа вэ | Төлөв |
|---|---|---|---|
| T1 | "**Сондгой game**" = game-ийн дарааллын дугаар (1,3,5…) уу? | Зөвхөн "every time the odd games completed" | ⚠️ Дарааллын дугаараар гэж ойлгоход нийцнэ; албан ёсны тайлбар шаардлагатай |
| T2 | Final game-ийн **анхны серверийг** хэрхэн тодорхойлох вэ | "either of the pair who has the right to be servers in accordance with the rules" | ⚠️ Серв-солилтын дарааллыг үргэлжлүүлэх гэж ойлгогдоно; тодорхой заагаагүй |
| T3 | Final game-ийн **5–8 дугаар цэгийн хүлээн авагч** | Зөвхөн 3-р цэгийн хүлээн авагч тодорхой | ⚠️ Art 29-ийн баруун/зүүн эргэлтээр |
| T4 | Doubles-д game бүрийн эхэнд **серв/хүлээн авах дарааллыг дахин сонгож болох уу?** | "initial order … not changed **in the same one game**" | ⚠️ Хүлээн зөвшөөрч байгаа мэт ойлгогдоно; шууд заалт алга |
| T5 | **Тоолох дуудлага** (Love/15/30/40 vs 1/2/3) | Glossary хавсралт — **ороогүй** | ❌ Баталгаагүй |
| T6 | "**Match дууссан**" үеийн оноо хэрхэн *харуулах* (X–Y) | Chair umpire: "…with the score 7 to 4" (games) | ✅ Game-ийн тоо |
| T7 | Doubles-ийн хүлээн авагчаас бусад тоглогчийн байр | Chart 2 #3 ("Revised: Free"); тусдаа өгүүлэл олдсонгүй | ⚠️ |
| T8 | Walkover/default-ийн **оноо** (X–0?) | Opponent "regarded as having won"; retire-ийн оноо үлдэнэ; "R", "D" тэмдэглэгээ | ⚠️ Оноог хэрхэн бүртгэх нь заагаагүй |
| T9 | Final game-д advantage-ийн **дээд хязгаар** | Байхгүй | ✅ Cap байхгүй |
| T10 | Match-ийн *ялагч* final game-д ойлгогдох уу (match хожих) | "shall win the game **and the match**" | ✅ |

---

## 9. Төгсгөл

### 9.1 Баталгаатай дүрмүүд (S1 + S2 + S3 гурвуулаа адил, мөр мөрөөр шалгасан)

1. **Game:** эхлээд 4 оноо авсан тал хожно (Art 18.1 / 18.1 / 20.1).
2. **Deuce/Advantage:** 3–3 → deuce; advantage; зөрүү 2 хүртэл; cap байхгүй.
3. **Final game:** хоёр тал match-ийн хагас game хожсон үед (3-game 1–1, 5-game 2–2, 7-game 3–3, 9-game 4–4); 7 оноо; 6–6 → deuce, дараа нь advantage; хожсон тал match-ийг хожно.
4. **15-point match:** final game 15 оноо, 14–14 → deuce.
5. **Match формат:** 7 эсвэл 9 game *in principle*; 3/5-game, 15-point, 3/5-set боломжтой; match = олонхи game-ийг эхэлж хожих; game-ийн тоо **зохион байгуулагчийн шийдвэр**; singles 7 *in principle*.
6. **Serve солилт:** энгийн game бүрийн дараа servers/receivers солигдоно; **final game-д 2 оноо тутамд**.
7. **Doubles серв:** серв хийх талын 2 тоглогч **2 оноо тутамд ээлжилнэ**; game дотор дараалал өөрчлөгдөхгүй; серв баруун→зүүн, диагональ.
8. **Doubles final game:** 8 онооны эргэлт (Art 32.2) ба давтагдана.
9. **Side change:** сондгой game дууссаны дараа; final game-д **эхний 2 оноо**, дараа нь **4 оноо тутамд**; 1 минутын "Let's Play"; final game-ийн тал солих үед амрахгүй.
10. **Singles:** doubles-ийн дүрмийг хамруулна; энгийн game бүрт нэг тоглогч, final game-д 2 оноо тутамд ээлж; талбайн өргөн 8.23 м.
11. **Серв (ref-д хамаатай):** **1-р, 2-р серв** (fault → 2-р серв; хоёулаа fault → double fault, оноо алдана); let → тухайн серв дахин; **no count** → 1-р сервээс дахин.
12. **Retirement/withdraw:** opponent хожно; авсан оноо, game үлдэнэ.
13. **Warning:** Yellow card; **3 warning (match дотор, нэг pair/player) → Red card → disqualification** (эх сурвалж бүрт "pair"/"player" ялгаатай).
14. **Ranking tie-break:** head-to-head → бүлгийн win ratio → (games diff → points diff; team-д matches diff-ээр эхэлнэ); эцэст нь зохион байгуулагч.
15. **Time-out (гэмтэл):** 5 минут/удаа, нэг тоглогчид match дотор **хамгийн ихдээ 2 удаа**.

### 9.2 Нэмэлт эх сурвалж шаардлагатай дүрмүүд

| # | Зүйл | Яагаад | Юугаар баталгаажуулах |
|---|---|---|---|
| E1 | **ISTF-ийн *одоогийн* албан ёсны хувилбарын дугаар/огноо** | S2-д огноо байхгүй; S3 (2019) S2-оос ялгаатай нэмэлттэй | ISTF Secretariat (`softtennisistf@gmail.com`) — хамгийн сүүлд батлагдсан Rules-ийн PDF, огноо |
| E2 | **Оноо дуудах glossary** (Love/15/30/40 vs тоо) | Дүрмийн текстэд ороогүй хавсралт | ISTF "Glossary of Umpire's Terms and Score Counting" |
| E3 | **Монголын Софт Теннисний Холбооны журам** | Олдсонгүй | Холбоо / тэмцээний "Guide" |
| E4 | T1 "сондгой game" | Тайлбар | ISTF Umpiring guideline эсвэл chief umpire |
| E5 | T2 final game-ийн анхны сервер | Тайлбар | Мөн |
| E6 | T3/T4 хүлээн авагч, game бүрийн дарааллын сонголт | Тайлбар | Мөн |
| E7 | T7 doubles тоглогчийн байр | S1 Chart 2 "Revised" эсэх | ISTF |
| E8 | T8 walkover/default-ийн оноо | Заагаагүй | ISTF/Холбоо |
| E9 | **Багийн тэмцээний формат** | S1/S2 "singles/doubles-ийн хослол", S4 жишээ D-S-D; Монголд? | Таны тэмцээний журам |
| E10 | **Хэсгийн шатны эрэмбэ (W/L, tie-break) ба дэвшилт** | S1/S2 дүрэм бий; Монголд ялгаатай байж болно | Холбоо / Guide |

### 9.3 Апп-д хэрэглэхээс өмнө танаар шийдвэрлүүлэх асуултууд

| ID | Асуулт | Санал |
|---|---|---|
| **QR1** | Аль хувилбарыг **суурь** болгох вэ: ISTF сайтын одоогийн текст (S2, undated), эсвэл ASTF 2019 (S3)? ISTF Secretariat-аас огноо авах уу? | S2 суурь; E1-г эрт лавлах |
| **QR2** | Монголын Холбооны дотоод дүрэм/журам байна уу? Байвал өгнө үү | — |
| **QR3** | Tournament-аар ямар format хэрэглэх вэ (singles 7, doubles 7/9 …)? 3/5-game, **15-point**, **set** формат хэрэгтэй юу? | 3/5/7/9 game; 15-point ба set-ийг *дараа* |
| **QR4** | Оноог UI-д **тоо (0,1,2,3)** эсвэл **Love/15/30/40**-өөр харуулах вэ? Монголоор аль нэр томьёо ("deuce", "advantage") | Тоо (дүрмийн албан ёсны "points") + тохиргоо |
| **QR5** | Оноолт бүртгэх **нарийвчлал**: зөвхөн цэгийн ялагч уу, эсвэл **serve (1-р/2-р fault), let, no-count, warning, time-out** бүртгэх үү? | MVP: цэг + undo; ref-ийн үйл явдлыг (fault/let/warning) *Phase 7*-д |
| **QR6** | Апп **хэн серв хийж, хэн хүлээн авч буйг** автоматаар хөтлөх үү (Doubles-ийн 8 онооны эргэлт, сануулга)? Тийм бол game бүрийн эхэнд **серв/хүлээн авах дарааллыг** шүүгч оруулах уу? | Тийм (сануулга); T2–T4 баталгаажсаны дараа |
| **QR7** | **Талбай солих** сануулга/автомат тэмдэглэл хэрэгтэй юу? | Сануулга (хориглох биш) |
| **QR8** | **Final game** ямар format-д хэрэгжих вэ (бүгдэд)? Хэсгийн шатанд ч гэж үү, эсвэл зөвхөн хасагдах шатанд уу? (Дүрэмд ялгаа байхгүй) | Бүх шатанд адил |
| **QR9** | **Багийн тэмцээн** (`*_TEAM`): tie-ийн format (D–S–D, S–D–S …), хэдэн хожил tie хожих, үлдсэн тоглолтыг тоглох эсэх | Та тайлбарла |
| **QR10** | **Round-robin tie-break:** S2 дарааллыг (head-to-head → games diff → points diff) мөрдөх үү? Хэсгээс хэдэн баг дэвших вэ? | S2 дараалал; дэвшилт — та |
| **QR11** | **Walkover/retire/default:** оноог хэрхэн бүртгэх вэ (жишээ нь X–0 албан үр дүн)? "R"/"D" тэмдэглэгээ? | Тусдаа төлөв (`WALKOVER`, `RETIRED`, `DISQUALIFIED`) + албан оноо — та тодруулна |
| **QR12** | **Warning (Yellow/Red)** ба **time-out (5 мин × 2)** апп-д бүртгэх үү? | Бүртгэх (Phase 7) |
| **QR13** | Оноо засах (correction) үед ямар эрхтэй хүн? Баталгаажсаны дараа ADMIN-ы засвар зөвшөөрөх үү? | ADMIN + шалтгаан + audit |
| **QR14** | **Final game-ийн хэн эхлэх (T2)** болон **"сондгой game" (T1)** тайлбарыг ямар эх сурвалжаар баталгаажуулах вэ? | ISTF/Umpire chief |
| **QR15** | Хэлний нэр томьёо: Монгол хэлний албан ёсны орчуулга (deuce, advantage, game, set, fault, let…) байна уу? | Та өгнө |

### 9.4 Санал болгож буй онооны системийн тохиргоо — `ruleConfig` **(ЗӨВХӨН САНАЛ, хэрэгжүүлээгүй)**

> ⚠️ Энэ бол **хөдөлгүүрийн код биш**, зөвхөн тохиргооны **загварын санал**. Утга бүр хажууд нь баталгаажилтын түвшинтэй. Таны зөвшөөрөл болон QR/E-үүд хариулагдсаны дараа л батална.
> `"verified"`: ✅ = S1+S2+S3 гурвуулаа адил · ⚠️ = тайлбар шаардлагатай · ❓ = эх сурвалж олдоогүй (таамаглаагүй, `null`).

```json
{
  "ruleSet": {
    "id": "ISTF-doubles-singles",
    "baseSource": "ISTF Rules of Soft Tennis (S2, edition/date UNVERIFIED); cross-checked S1 (2004/2011) and S3 (2019)",
    "editionDate": null,
    "verified": "edition: ❓"
  },

  "match": {
    "format": "GAMES",
    "gamesInMatch": 7,
    "allowedGamesInMatch": [3, 5, 7, 9],
    "defaultByEvent": { "SINGLES": 7, "DOUBLES": 7, "TEAM_TIE_MATCH": null },
    "gamesToWin": "ceil(gamesInMatch / 2)",
    "supportedAlternativeFormats": ["POINTS_15", "SETS_3", "SETS_5"],
    "enabledAlternativeFormats": [],
    "verified": "3/5/7/9, majority-of-games: ✅ | defaultByEvent: ❓ (organizer decides)"
  },

  "game": {
    "pointsToWin": 4,
    "winBy": 2,
    "deuceAt": 3,
    "advantage": true,
    "maxPoints": null,
    "pointDisplay": "NUMERIC",
    "displayOptions": ["NUMERIC", "LOVE_15_30_40"],
    "verified": "points/deuce/advantage/no-cap: ✅ | pointDisplay calls: ❓ (glossary not in sources)"
  },

  "finalGame": {
    "enabled": true,
    "startsWhenGamesWonEach": "(gamesInMatch - 1) / 2",
    "pointsToWin": 7,
    "winBy": 2,
    "deuceAt": 6,
    "advantage": true,
    "maxPoints": null,
    "appliesToStages": "ALL",
    "verified": "✅ (appliesToStages: ❓ organizer)"
  },

  "serve": {
    "attemptsPerPoint": 2,
    "doubleFaultLosesPoint": true,
    "letReplaysSameServeAttempt": true,
    "noCountRestartsWithFirstServe": true,
    "service": {
      "normalGame": {
        "changeServingSideEvery": "GAME",
        "doubles": { "playerAlternationEveryPoints": 2, "orderFixedWithinGame": true },
        "singles": { "sameServerForWholeGame": true }
      },
      "finalGame": {
        "changeServingSideEveryPoints": 2,
        "doubles": {
          "pointsPerServe": 2,
          "rotationCycleLength": 8,
          "serverSequence": ["A1", "B1", "A2", "B2"],
          "receiverSequenceKnownFor": "point 3 only (partial)",
          "firstServer": "pair that holds the service right (resolution of T2 pending)"
        },
        "singles": { "pointsPerServe": 2, "alternate": true }
      },
      "serviceCourtAlternation": "RIGHT_THEN_LEFT_PER_POINT",
      "receiverCourtFixedWithinGame": true
    },
    "verified": "faults/let/no-count/2-point rotation/8-point cycle: ✅ | firstServer in final game, receivers 5–8: ⚠️ (T2, T3)"
  },

  "changeEnds": {
    "normalGame": { "afterOddGameNumber": true, "interpretation": "game ordinal (1,3,5,...)" },
    "finalGame": { "afterPoints": [2], "thenEveryPoints": 4 },
    "shortMatch15": { "afterPoints": [10], "verified": "⚠️ indirect reference only" },
    "restRule": { "maxSecondsAtChange": 60, "noRestInFinalGameChange": true },
    "verified": "✅ rule text | 'odd games' interpretation: ⚠️ (T1)"
  },

  "doubles": {
    "playersPerSide": 2,
    "requireServeOrderBeforeEachGame": null,
    "requireReceiveOrderBeforeEachGame": null,
    "otherPlayerPositionRestricted": null,
    "verified": "❓ (T4, T7)"
  },

  "outcomes": {
    "matchDrawPossible": false,
    "walkover": { "winner": "OPPONENT", "recordedScore": null },
    "retirement": { "winner": "OPPONENT", "keepWonPointsAndGames": true, "recordedScore": null },
    "disqualification": { "winner": "OPPONENT", "afterWarnings": 3 },
    "verified": "winner/keep points/3 warnings: ✅ | recordedScore: ❓ (T8, QR11)"
  },

  "timeAndConduct": {
    "letsPlaySeconds": 60,
    "injuryTimeoutMinutes": 5,
    "injuryTimeoutMaxPerPlayerPerMatch": 2,
    "warmupMinutes": 1,
    "verified": "✅"
  },

  "standings": {
    "winRatioFirst": true,
    "tieBreakOrder": ["HEAD_TO_HEAD", "GROUP_WIN_RATIO", "GAMES_DIFF", "POINTS_DIFF"],
    "tieBreakOrderTeam": ["HEAD_TO_HEAD", "GROUP_WIN_RATIO", "MATCHES_DIFF", "GAMES_DIFF", "POINTS_DIFF"],
    "finalFallback": "ORGANIZER_DECIDES",
    "advancePerGroup": null,
    "verified": "tie-break order per S2: ✅ (S1 differs for individual — see §6 #11) | advancePerGroup: ❓"
  },

  "overrides": {
    "level": "TOURNAMENT",
    "source": "Guide to Competitions",
    "editable": ["match.gamesInMatch", "match.defaultByEvent", "standings.tieBreakOrder", "standings.advancePerGroup", "finalGame.appliesToStages", "outcomes.*.recordedScore"],
    "note": "Organizer overrides must be written in the Guide (Operations Art 8). Mongolian federation rules: UNVERIFIED (E3)."
  }
}
```

**Тохиргооны хэрэглээний зарчмууд (санал):**
1. Дүрмийн хөдөлгүүр *цэвэр функц* байх ба **бүх параметрийг `ruleConfig`-оос** авна (хатуу кодлохгүй).
2. `null` утга = *баталгаагүй* → хөдөлгүүр энэ утгатай үед **таамаглахгүй**, шүүгчид сануулж/хориглож, админаас тодорхой тохиргоо шаардна.
3. Тэмцээн бүр өөрийн `ruleConfig` snapshot-ийг **тоглолт эхлэхэд хадгална** (дүрэм дунд нь өөрчлөгдөхөөс сэргийлнэ).
4. `editionDate`-ийг E1 хариулагдсаны дараа нөхнө.

---

## 10. Хавсралт — өгүүллийн дугаар харьцуулалт

| Сэдэв | S1 (2004/2011) | S2 (ISTF сайт) | S3 (2019) |
|---|---|---|---|
| Court / Net / Ball | 5 / 12 / 13 | 5 / 12 / 13 | 5 / 14 / 15 |
| Match (doubles) | 16 | 16 | 18 |
| Games in a match | 17 | 17 | 19 |
| Win/loss of a game (deuce, final game) | 18 | 18 | 20 |
| Win/loss of a match | 19 | 19 | 21 |
| Serve / Player to serve / Fault / Let / Double fault | 20 / 24 / 25 / 26 / 27 | 20 / 24 / 25 / 26 / 27 | 22 / 26 / 27 / 28 / 29 |
| Receiving order | 29 | 29 | 31 |
| Change of serve/receive/side | 32 | 32 | 34 |
| Error in order | 33 | 33 | 35 |
| No count / Time / Prohibitions | 36 / 37 / 38 | 36 / 37 / 38 | 38 / 39 / 40 |
| Withdraw / Protest / Warning / Disqualification | 39 / 40 / 41 / 42 | 39 / 40 / 41 / 42 | 41 / 42 / 43 / 44 |
| Suspension & resumption | 44 | 44 | 46 |
| **Singles:** Serve & receive / Match | 3 / 4 | 4 / 5 | 4 / 5 |
| Operations: special cases / methods / ranking | 8 / 9 / 10 | 8 / 9 / 10 | (ороогүй) |

---

**Эцсийн төлөв:** Судалгаа дууссан. Дүрмийн хөдөлгүүр, `ruleConfig`, DB, backend, Flutter-д **ямар ч өөрчлөлт хийгээгүй.**
Таны **QR1–QR15** хариу болон **E1 (ISTF-ийн одоогийн хувилбарын огноо)** баталгаажсаны дараа, мөн таны **тусгай зөвшөөрлөөр** л дүрмийн хөдөлгүүрийн хэрэгжүүлэлтийг эхлүүлнэ.
