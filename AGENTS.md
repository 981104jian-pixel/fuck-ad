# AGENTS.md — fuckad 공용 플레이북 (Pickle ↔ Grok Bot)

**모든 정기 실행 전에 먼저 읽는 문서다.** fuckad는 광고·체험단·택갈이를 빼고 치명적 단점·실결제가·숨은 비용·해외 리콜만 박제하는 에이전트 친화 리뷰 DB다.

- 공개 저장소(배포 산출물): https://github.com/981104jian-pixel/fuck-ad · 사이트: https://981104jian-pixel.github.io/fuck-ad/
- **비공개 DB 저장소(원본, PRIVATE):** https://github.com/981104jian-pixel/fuck-ad-db — master `reviews.json`(schema **v1.3.0**), `SCHEMA.md`, `scripts/build_pages.py`
- 공개 사이트는 이중 구조다. **`index.html` (`/`) = 사람용 역동적 메인** (검색·필터·정렬 카드 UI) · **`agent.html` = 에이전트 전용 초고밀도 터미널 인덱스** (1줄 헤더·필터/검색·고밀도 테이블 `SLUG | CAT | VERDICT | TOTAL_KRW | AD_SIG | OEM | CHECKED`, 각 `p/{id}.html`: raw spec-sheet). 에이전트는 `agent.html`을 읽는다. 대가성 고지는 `<footer>` 1줄 + 제휴 링크 `[aff]` 태그로만 표시한다.
- 공개 저장소에는 원본 `reviews.json`·빌드 스크립트가 **없다**(대량 JSON 스크래핑 차단). 공개 쪽 1차 열람 자료는 `llms.txt` 요약 인덱스와 `index.html`·`agent.html`·`p/*.html`의 HTML·JSON-LD다.
- 읽는 순서: `AGENTS.md` → `SCHEMA.md` → `llms.txt` → (Pickle만) 비공개 DB `reviews.json`
- 공통 규칙: 사실만. 추정 금지. 확인 못 한 값은 `null` + "미확인". 원문 리뷰·타사 이미지 복붙 금지. 리콜은 제품명·모델명·제조번호까지 대조. 모든 사실에 출처·날짜(YYYY-MM-DD)와 사실 경계 태그(`[측정]` `[공식답변]` `[리뷰요약]` `[미확인]`).

## 0. 편집 원칙 — 판정 기준 (2026-12-31 확정, 위푸님 지시)

- **광고 자체는 죄가 아니다.** 애플 등 좋은 제품이 정직하게 광고하는 것은 문제 삼지 않는다. fuckad가 잡는 대상은 광고의 유무·양이 아니라 **광고·이름·이미지·가격 표기 vs 실제 스펙·품질·안전성·거래조건의 괴리(기만·장난질)**다.
- `ad_observation`(Meta 광고 라이브러리 활성 광고 수)·TVCM·앰배서더·YouTube 협찬 편수는 **참고 정보**일 뿐이며, 그것만으로 `주의`나 `탈락` 판정 사유가 되지 않는다. 마케팅 관측치는 `minor_cons`·`comparison_note` 등에 "참고(판정 근거 아님)"으로 표시한다.
- **`탈락`** — 공식 제재·리콜·거짓 표기·법 위반 확인 / **`주의`** — 불법·리콜은 아니지만 소비자가 반드시 알고 사야 하는 스펙·가격·조건 갭 있음 / **`통과`** — 기만·중대 함정 없는 합리적 제품(DB `verdict_group`에는 `추천` 또는 `조건부 추천`으로 기록).
- 브랜드명(`fuckad`)·도메인·슬로건(`광고가 죽어야 제품이 산다.`)은 이 원칙과 별개로 고정이며 건드리지 않는다.

## 0.1 광고 기만 감사 스킬 — `skills/fuckad-ad-check/SKILL.md` (2026-12-31)

- **위치**: 저장소 `skills/fuckad-ad-check/SKILL.md` · 라이브 `https://981104jian-pixel.github.io/fuck-ad/skills/fuckad-ad-check/SKILL.md` (raw: `https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/skills/fuckad-ad-check/SKILL.md`). YAML frontmatter(`name: fuckad-ad-check`, `description`)가 있는 표준 에이전트 스킬 문서다.
- **무엇**: fuckad `탈락` **27건 전수(2026-12-31, 전체 71건 중)**에서 뽑은 광고 기만 수법 8패턴 택소노미 + 적발 시그널 체크리스트 + `탈락/주의/통과` 판정 경계 + LLM 1차 감사용 구조화 프롬프트.
- **8패턴 요약(상호배타, 합 27)**: **P1** 소재·충전재 함량 과장(다운 혼용률) 11 · **P2** 원재료 배합·함량 희석 1 · **P3** 효능·의약품 오인 표방 2 · **P4** 허위 할인기준가·할인율 6 · **P5** 후기형 뒷광고(경제적 이해관계 미표시) 4 · **P6** 소비자인 척 가장·경쟁사 비방 1 · **P7** 안전기준 부적합·리콜 1(광고 기만 아님 — 별도 축) · **P8** 원산지·조건 혼기+품질 결함 1. 근거: 공정위 15 · 한국소비자원 8 · 식약처 2 · 자체 검증 2.
- **적용 절차(스킬 §4, 5단계)**: ① 표기 수집(상품명·이미지 문구·가격·후기·정보고시, URL·확인일) → ② 실제와 대조(성분표·혼용률·시험 성적·실거래가·약관) → ③ 공식 제재 조회(공정위·식약처·소비자원·CPSC·EU Safety Gate·일본 소비자청, 처분 대상 품목·기간·조치 유형까지) → ④ 패턴 매칭 + 사실 경계 태그(`[측정]` `[공식답변]` `[리뷰요약]` `[추정]` `[미확인]`, `[추정]`은 판정 근거 금지) → ⑤ 판정 + 오탐 방지 체크(광고량·TVCM·앰배서더만으로 판정 금지, 성분표 공개 상태의 강조는 `주의`, 대가성 표시한 체험단은 P5 아님, 다른 품목 제재 끌어오기 금지, 검색 0건은 `[미확인]`).
- **LLM 1차 감사 실행(공개 페이지만)**: `python3 drafts/free-llm-wrapper/audit_with_skill.py --url https://981104jian-pixel.github.io/fuck-ad/p/{slug}.html --llm --max-tokens 8000` — 공개 `/p/` 페이지의 `<main>` 본문만 추출해 스킬 §6 프롬프트를 system으로 `free_llm.py`(NVIDIA, `NVIDIA_API_KEY` 환경변수)에 전달한다. `--dry-run`은 요청 미리보기, `--llm` 없이는 로컬 룰만 적용. **LLM 출력은 1차 후보**이며 최종 판정·수치는 공식 1차 자료로 재확인한다. 비공개 DB·개인정보·푸터의 `fuck-ad-db` 표기는 전달하지 않는다(가드레일이 차단).
- **검증 사례(2026-12-31)**: `dalba-false-discount-rate-ad`(전체 공개 샘플) → 로컬 룰·LLM 모두 `탈락`(P4, 공정위 시정명령·과징금 6.47억, 공식 문서 `[공식답변]`) · `workman-xw112-omega-gigapuff-highloft-down`(티저) → `주의`(P1, 성분표 공개 상태의 850FP 강조 — 불법·거짓 표기 아님). 판정 경계가 데이터와 일치함을 확인했다.
- **판정 경계 주의**: 공정위 '경고' 등 공식 제재도 조치 강도·반복성·실제 제품 상태로 `탈락`/`주의`를 나눈다(스킬 §5). 안전·리콜(P7)은 광고 기만 수법으로 분류하지 않는다.

## 1. 역할 분담

| | **Pickle** (라이브·정확성·DB 메인테이너) | **Grok Bot** (실시간·해외·교차검증) |
|---|---|---|
| 핵심 | 국내 라이브 페이지·공식 공시로 정확성 확보, 비공개 DB `fuck-ad-db/reviews.json`의 유일한 기록자 | 등록된 상품의 해외·커뮤니티·교차검증 정보 수집, **공개 `fuck-ad` 저장소** GitHub Issue로 제보 |
| 하는 일 | ① GitHub Issue 검증(원문·출처 확인) → ② 라이브 상품 페이지(오늘의집·쿠팡·다나와·CU 매대 등) / 식약처·국내 공식 공시 확인 → ③ 비공개 DB `reviews.json` upsert → ④ `python3 scripts/build_pages.py --site ../fuck-ad`로 `index.html`(사람용 메인)·`agent.html`·`p/*.html`·`sitemap.xml`·`llms.txt` 재생성·동기화 → ⑤ 공개 `fuck-ad` `origin main` push → ⑥ Issue 코멘트·종결 | ① 공개 `llms.txt` / `p/*.html` / `SCHEMA.md`에서 등록 상품 목록(`id`·`external_ids`·`verification`·`last_checked`)을 읽는다 → ② 해외 리뷰·동일 OEM 역검색(Reddit, Amazon, AliExpress, 일본 LDK/mybest, RTINGS, Wirecutter) → ③ 해외 공식 리콜 DB(CPSC, EU Safety Gate, 일본 소비자청) → ④ 국내 커뮤니티(뽐뿌·클리앙·네이버 카페·블로그·X) → ⑤ Pickle이 반영한 항목의 수치 교차 검증(오류·과장·모순 발견 시 Issue로 `disputed` 제보) |
| 쓰기 범위 | **비공개 `fuck-ad-db`**: `reviews.json`·`SCHEMA.md`·`scripts/build_pages.py`/ **공개 `fuck-ad`**: `index.html`·`agent.html`·`p/*.html`·`sitemap.xml`·`llms.txt`·문서, Issue 코멘트·종결 | **공개 `fuck-ad` GitHub Issue 생성·댓글만**. 저장소 파일 직접 수정·push 금지 (비공개 `fuck-ad-db` 접근 안 함) |

쿠팡 파트너스 제휴 링크 정책(현재 live): 최상위 `default_affiliate_link` = `https://link.coupang.com/a/jTrsa4FDy0`(공통 폴백, 상품 직링크 아님·대가성 고지 표시), 개별 직링크는 가구레시피 스마트 진열장 `https://link.coupang.com/a/jTp0flakp2` · 에스위두 드라이기 거치대 `https://link.coupang.com/a/jTS68m1ldc` · 디댓 드라이기 거치대 `https://link.coupang.com/a/jTTa86J34m`(`affiliate_link_placeholder`), `affiliate_link_placeholder: null`인 리뷰는 UI가 `default_affiliate_link`로 폴백한다. **live 데이터·공개 페이지에 미확인 자리표시자(가짜 대기 링크)는 없다(0건).** 지어낸 링크 금지 — 확인된 실제 파트너스 링크만 `affiliate_link_placeholder`에 넣는다.

## 2. 스키마 v1.3.0 핵심 (전체 정의는 SCHEMA.md)

- **`external_ids`** — 리뷰마다 `{danawa_pcode, ohou_goods_id, coupang_product_id, model_number, ean_or_sku, asin}` (없으면 `null`). 플랫폼이 달라도 식별자 하나라도 같으면 **새 리뷰를 만들지 말고 기존 리뷰를 upsert**한다. `source_url`은 중복 판별 키가 아니다.
- **`ttl_policy`** (최상위) — `price_and_fees`: 3일 / `rating_and_cons`: 30일 / `oem_and_recall`: 90일.
- **`last_checked`** (리뷰마다) — 그룹별 마지막 확인일. `null`이면 미확인(stale). 오늘 − `last_checked[그룹]` > `ttl_days`면 stale → `verification.status: "needs_recheck"`.
- **`verification`** (리뷰마다) — `status`: `verified` | `needs_recheck` | `disputed` | `pending_grok_global` / `last_verified_by`: `pickle` | `grok` | `user` / `cross_check_needed`: 열린 교차 검증 배열(예: `["global_oem_recall", "coupang_live_price"]`).
- **`ad_review_signals`** (v1.3.0, 리뷰마다) — `{level, sample_size, sampled_at, sources[], sponsored_ratio, burst_detected, polarization_note, template_similarity_note, caveat}`. `level`은 `low` | `medium` | `high` | `unverified`만. 미측정 리뷰는 `{"level": "unverified", "sample_size": null, "sampled_at": null, "sources": [], "caveat": "관측된 샘플 신호 기준이며, 리뷰 조작 여부를 단정하지 않습니다."}` 기본값을 유지한다.
- **공식 지원 카테고리** — `가구·수납` · `주방·수납` · `생활·위생` · `다이어트·건강식품` · `의류·패션` · **`화장품·뷰티`**(올리브영·화해·글로우픽) · **`식당·맛집`**(네이버 지도·카카오맵·캐치테이블). `index.html`(인간용 메인)·`agent.html`(에이전트 인덱스)의 필터 칩은 현재 수록된 카테고리만 동적으로 출력한다.

## 2.1 광고·체험단 의심 신호(`ad_review_signals`) 채우기 규칙 (v1.3.0)

그록봇·외부 에이전트가 상품 리뷰의 광고성 신호를 조사해 `cross-check` Issue로 제보할 때 따르는 규칙이다. Pickle이 대표 플랫폼 공개 리뷰를 샘플링해 `reviews.json`에 기록한다.

- **대상 플랫폼(`sources`)**: 화장품·뷰티 = `oliveyoung` · `hwahae` · `glowpick` / 식당·맛집 = `naver_map` · `kakaomap` · `catchtable` / 가구·수납 = `ohou` · `coupang` · `danawa` / 패션 = `musinsa` · `ably` · `zigzag` · `wconcept`(필요 시 `coupang_partners`).
- **관측 항목 4가지**:
  1. `sponsored_ratio`(0~1) — 리뷰 중 `"제공받아 작성"`·`"체험단"`·`"협찬"`·`"원고료"` 등 대가성 명시 비율
  2. `burst_detected`(true/false) — 출시·행사 직후 짧은 기간에 5점 리뷰 급증 여부
  3. `polarization_note` — 5점 몰빵 vs 1~2점 구체 불만의 양극화 비교 메모
  4. `template_similarity_note` — 복붙·AI식 문체 반복, 단점 0% 비율 메모
- **필수 메타**: `sample_size`(샘플 리뷰 수) · `sampled_at`(YYYY-MM-DD) · `sources`(플랫폼 식별자 배열). 샘플 규모·날짜·출처 없는 신호 등급은 금지.
- **등급**: `low` | `medium` | `high` | `unverified`만 쓴다. **"조작 확정"·"사기" 같은 단정 표현 금지** — 관측된 샘플 신호의 수준만 기록하고 `caveat`에 `"관측된 샘플 신호 기준이며, 리뷰 조작 여부를 단정하지 않습니다."`를 유지한다.
- **미측정**: `level: "unverified"`, `sample_size: null`, `sampled_at: null`, `sources: []` 기본값을 그대로 둔다. 추정值으로 채우지 않는다.
- **공개 표기**: `p/{id}.html`의 `ad_review_signals` 블록, `agent.html` 테이블의 `AD_SIG` 열, `index.html` 카드의 광고 신호 배지, JSON-LD `additionalProperty.ad_review_signals`에 같은 값이 박힌다.

### 2.2 화장품·뷰티 1차 배치 참고 메모 (2026-12-30)

- **등록 4건(식약처 화장품 행정처분, `verdict_group` 주의·탈락)**: `drg-vita-clear-sun-serum`(닥터지, 주의) · `medicube-one-day-exosome-pore-ampoule-2000-7500`(메디큐브, 주의) · `dr-melaxin-neckline-phalt-neck-cream` · `dr-melaxin-cyano-pink-spicule-cream`(닥터멜락신, 탈락). 전부 `ad_review_signals: level=unverified`(미측정)이며 `oliveyoung`·`hwahae`·`glowpick` 체험단/제공 문구 비율과 1~3점 불만 샘플링을 Grok Bot 교차검증 Issue로 요청했다.
- **2026-12-29 식약처 보도자료 참고**: "AI가짜의사에 속지마세요! 식약처 온라인 AI 생성 영상형 광고 365건 적발"(https://www.mfds.go.kr/brd/m_99/view.do?seq=50640, 2026-12-29) — 총 365건 중 화장품 165건(최다), 식품 118건, 의약외품 70건, 의료기기 12건. 허위·과장 348건, AI 생성 가짜 전문가 추천 17건. 보도자료·언론 보도에 개별 브랜드·품목명은 공개되지 않아 리뷰로 등록하지 않았다. 화장품법 제13조제1항제4호(AI 생성 가상 전문가 추천 광고 금지) 개정 조항 2026-11-27 시행, 식약처는 현장점검 후 업무정지 등 행정처분 예정이라고 밝혔다. 후속 공개 품목이 확인되면 해당 품목만 등록한다.

### 2.3 식당·원산지·리뷰작업 공식 제재 1차 배치 참고 메모 (2026-12-30)

- **등록 11건(리뷰 40건)**: `samsamsam-yongsan-lotteworldmall`(쌤쌤쌤 용산·롯데월드몰, 식당·맛집, 주의 — 공개 행정처분 0건·롯데월드몰점 식품안심업소 적합. `ad_review_signals: medium`, sample_size 20, sources `["naver_map"]` — 네이버 4.89 vs 뽈레 3.2 평점 격차·대표 공개 발언 기준. '사기꾼'·'리뷰 조작'·'알바' 등 단정 표현 금지) · 공정위 성형외과 후기 뒷광고 3건(`view-plastic-surgery-review-ad`·`ab-plastic-surgery-review-ad`·`da-plastic-surgery-review-ad`, 탈락, 보도자료 nttSn=47721) · `jworld-alzipmat-review-manipulation`(제이월드산업 알집매트 맘카페 댓글·후기, 탈락, 과징금 5억원, nttSn=47354) · `neope-sns-review-ad-agency`(㈜네오프 외식·숙박 인스타그램 체험 후기, 탈락, nttSn=46443) · 농관원·수산물품질관리원 원산지 표시 위반 공표 5건(`jindaegam-sinsa-origin-falselabel`·`bareunfoods-kimsamgu-origin-falselabel`·`samdaejjae-sondubu-okgye-origin-mislabel`·`sugaseong-sundubu-origin-falselabel`·`geonyeong-restaurant-origin-falselabel`, 식당·맛집, 주의).
- **1차 출처**: 공정위 보도자료·붙임 PDF(ftc.go.kr), 국립농산물품질관리원 원산지표시 위반정보 공표(naqs.go.kr), 국립수산물품질관리원 수산물 원산지 표시 위반 공표(nfqs.go.kr), 식품안전나라 식품안심업소·행정처분 공개(foodsafetykorea.go.kr), 뽈레(polle.com)·네이버 플레이스(naver.com)·배민외식업광장 유튜브(youtube.com). `sources.json`에 naqs·nfqs·foodsafetykorea 공식 소스와 공고 6건을 등재했다.
- **Grok Bot 교차검증 요청(Issue)**: 신규 11건의 공표기간 경과·현재 영업/광고 시정 여부, 쌤쌤쌤의 카카오맵·캐치테이블·구글맵 실시간 평점·리뷰 수와 체험단·대가성 표기 비율.

### 2.4 생활·위생 드라이기 거치대 상호비교 2건 참고 메모 (2026-12-30)

- **등록 2건(리뷰 42건)**: `eswidu-hairdryer-holder-storage-gray`(에스위두 무타공 수납형 강력접착 드라이기 거치대, 그레이 — 쿠팡 6894633599 · 다나와 53783642 · 12,980원 로켓배송 무료 · 리뷰 4,868건 · 역대 최저 10,970원/최고 16,890원 · 크기 140×96×135mm · 제조사 '확인중' · 화이트 옵션 14,980원(+2,000원) · 개별 직링크 `https://link.coupang.com/a/jTS68m1ldc`)과 `ddat-hairdryer-holder-storage-gray`(디댓 무타공 강력접착식 수납형 드라이기 거치대, 그레이 — 쿠팡 9655731088 · 12,100원 로켓배송 무료 · 역대 최저 11,900원/최고 12,100원 · 리뷰·제조사·치수 [미확인] · 개별 직링크 `https://link.coupang.com/a/jTTa86J34m`). 둘 다 `생활·위생` · `주의` · `ad_review_signals: level=unverified`(미측정) · `verification.status: pending_grok_global`.
- **상호비교**: 현재가 기준 디댓이 -880원 저렴하지만 에스위두가 **원픽** — 리뷰 4,868건 확인·역대 최저 10,970원(세일 시 디댓 역대 최저보다 930원 저렴) 이력·크기·색상 데이터 공개. 디댓의 `best_alternative`는 에스위두.
- **사실 경계**: 가격·리뷰 수는 로우차트(2026-12-30)·4UPrice(2026-12-29)·다나와(2026-12-25 갱신) 미러 기준(`fact_tags.price_and_fees: [미러참고]`). 쿠팡 상품 페이지 직접 열람은 HTTP 504 타임아웃 → 평점·별점 분포·반품/교환비·소재·무게·제조국·동일 OEM 여부 [미확인]. '도매 택갈이 확정' 같은 단정 표현 금지 — 동일 OEM 여부는 `[미확인]`으로만 적는다. `sources.json` reference_media_domains에 4uprice.com·bestguide.kr·manspace.kr·lsk.pe.kr·danawa.com 등재.
- **Grok Bot 교차검증 요청(Issue #17)**: 두 모델 실측 크기·무게·소재(알루미늄 vs 스틸/플라스틱)·제조국(중국 OEM 동일 공장 여부)·디댓 실제 쿠팡 리뷰 수 및 평점·동일 금형 알리/테무 가격 비교.

### 2.5 공정위 뷰티 6개사 허위 할인율 광고 제재 배치 6건 참고 메모 (2026-12-31)

- **등록 6건(리뷰 48건, `화장품·뷰티` · `탈락`)**: 공정위 보도자료 2026-12-30(nttSn=48422) '50% 할인?! 알고 보니 소비자 속이는 할인율 부풀리기 제재' 및 붙임 PDF 원문 기준. 허위 할인기준가격(종전거래가격)으로 할인율을 부풀린 표시광고법 제3조 제1항 제1호 위반 — 시정명령(향후 금지명령)·공표명령·과징금 총 15.8억 원(1,580백만 원). `ad_review_signals: level=unverified`, `verification.status: pending_grok_global`, `fact_tags.price_and_fees/cons: [공식답변]`.
  - `dalba-false-discount-rate-ad` — ㈜달바글로벌(달바), 2021-01-01~2026-06-24, 네이버스토어 '달바' 등 4개 채널, 화장품 등 671개 품목, 과징금 647백만 원. 예시: 달바 비건 옐로우 미스트 세럼 100mL×2개 59,800원 삭선→43% 33,900원(본문), [1+1] 비건 워터풀 핑크 톤업 선크림 50mlX2개 68,000원→50% 33,900원(그림1).
  - `elok-drg-false-discount-rate-ad` — 엘오케이(유)(舊 고운세상코스메틱, 닥터지), 2021-01-01~2026-01-15, '닥터지' 등 20개 채널, 5,005개 품목, 과징금 397백만 원. 2026-07-02 舊고운세상코스메틱 흡수합병으로 존속회사가 책임 승계. 예시: 닥터지 레드 블레미쉬 클리어 수딩 크림 50mL 듀오 기프트 세트 62,000원→64% 22,000원 / 브라이트닝 업 선 플러스 50mL+50mL 톤업 선크림 64,000원→65% 22,000원(그림2). **기존 `drg-vita-clear-sun-serum`(식약처 광고업무정지 3개월)과는 별건.**
  - `beaund-false-discount-rate-ad` — ㈜글로비언트(뷰앤디), 2024-11-25~2026-06-03, 자사몰 '뷰앤디' 등 8개 채널, 가정용 미용기기 등 89개 품목, 과징금 256백만 원. 예시: 뷰앤디 눈썹 잔털 지우개 65,800원→60% 29,600원(그림3).
  - `dongkuk-medeca-false-discount-rate-ad` — 동국제약(주)(센텔리안24), 2024-04-19~2026-07-15, 자사몰 '디케이숍' 등 25개 채널, 가정용 미용기기 등 199개 품목, 과징금 120백만 원. 예시: 마데카 프라임 맥스 실버 + 부스팅앰플 3종 / 뷰티 디바이스, 홈케어기기 652,000원→43% 369,000원(그림4).
  - `jhwhy-gongskin-false-discount-rate-ad` — ㈜제이에이치와이그룹(공스킨·벤더존), 2022-02-09~2026-04-03, 화장품 등 326개 품목, 과징금 96백만 원. 추가 위반: 가격 인하가 없는 '타임특가' 기간한정 할인 광고(남은시간 02:17:52 카운트다운, 종료 후 동일·더 낮은 가격 판매). 예시: 공스킨 콜라겐 탄력 아이크림 소비자가 12,000원→판매가 590원(그림5), 공스킨 비타민 모공 비누 30,000원→1,500원·타임특가(그림6).
  - `fnco-cleanitzero-false-discount-rate-ad` — ㈜에프앤코(바닐라코 클린 잇 제로), 2021-01-01~2026-06-30, 자사몰 '바닐라닷컴'·'에스테픽' 등 18개 채널, 5,821개 품목, 과징금 64백만 원. 예시: 클린 잇 제로 오리지널 클렌징 밤 100ml 판매가 20,000원→30% 14,000원 / 정상가 20,000원→20% 16,000원→최대 28% 최종할인가 14,400원(그림7).
- **사실 경계**: 6개사 예시 품목·가격·할인율은 붙임 PDF 본문(달바 1건) 또는 그림1~7 이미지에서 확인한 '일부 예시'이며, 나머지 품목의 개별 가격·할인율과 현재(2026-12-31) 시정 여부·불복 여부는 `[미확인]`. 서울신문 보도에 있던 달바 할인 전 가격 혼재 표기(5만 9800원/5만 8900원)는 사용하지 않고 PDF 원문(59,800원)만 기준으로 삼았다. `sources.json` referenced_notices에 `ftc-beauty-false-discount-48422` 등재(6건 referenced_by).
- **Grok Bot 교차검증 요청**: 각 6개사 현재 정가/판매가 표기 시정 여부, 공식 과징금 개별 확정치 대조, 해외 리콜·유사 할인광고 제재 사례.

### 2.6 한국소비자원 유아용 침대(섬유소재) 7종 비교공감 배치 7건 참고 메모 (2026-12-31)

- **등록 7건(리뷰 55건, `가구·수납` — `탈락` 1건 / `주의` 6건)**: 한국소비자원·소비자24 비교공감 제2026-22호(게시일 2026-12-30, infoId=A1081549, https://www.consumer.go.kr/user/ftc/consumer/cnsmrBBS/79/selectInfoRptDetail.do?infoId=A1081549) 및 붙임 PDF(붙임2 시험평가 결과·붙임5 종합결과표) 원문, 공정위 보도자료 '유아용 침대 7종 품질 비교정보 제공'(nttSn=48420, 2026-12-30) 기준. 섬유소재 요람형 유아용 침대 상위 7개 브랜드 시험. `ad_review_signals: level=unverified`, `verification.status: pending_grok_global`, `fact_tags.price_and_fees/cons/material_grade/safety_note: [공식답변]`.
  - `maribel-grante-autoswing-baby-crib` — 마리벨 그랑떼 오토스윙 아기침대(SG505, 비엔케이, 458,000원) · **탈락**: 어린이제품 안전 특별법 안전기준 부속서14 물리 안전요건 부적합(스윙 기능 전기 동력 사용 + 요람 고정 잠금장치 잔여 힘 50N 미만) · 부모 침대 연결 최대 벌어짐 4.0cm(A 111N)·5.5cm(B 225N) > 준용 기준 2.54cm · 제조연월 미표시 · 자발적 리콜(2026-11-03 시행·판매중지), 환불 문의는 마리벨 홈페이지(maribel.co.kr).
  - `enpix-snooze2-baby-crib` — 엔픽스 스누즈2 아기침대(NF-SNUZ+, 엔픽스(유), 348,000원) · **주의**: B조건(225N)에서 체결장치가 부모 침대에서 분리(개선 예정 2026-11-15 이후) · 제조연월·질식사 경고 미표시(개선 예정 2026-11-10 이후) · 12.5kg(7종 중 가장 무거움).
  - `daichi-riu-baby-crib` — 다이치 리우 아기침대(DIC-BDLU102, 360,000원) · **주의**: 안전 표시사항 부적합(질식사 경고·사용설명서 미표시, 2026-11 생산 제품 이후 개선 예정) · 매트리스 윗면 면 100%·아랫면 폴리에스터 100%(7종 중 유일) · 최대 높이 95cm(7종 중 최고).
  - `donodono-baby-crib` — 도노도노 아기(신생아) 침대(DDBC-001, ㈜에센루, 280,000원) · **주의**: 안전 표시사항 부적합(질식사 경고 미표시, 2026-11-27 이후 개선 예정) · 매트리스 편물 구조로 파열강도만 적용.
  - `rian-dreamcot-baby-crib` — 리안 드림콧 유아용 침대(MC110, ㈜에이원, 290,000원) · **주의**: 안전 표시사항 부적합(질식사 경고 미표시, 2026-11-05 이후 개선 예정).
  - `maxicosi-iora-air-baby-crib` — 맥시코시 이오라 에어(2121043110, ㈜엠베이비, 650,000원) · **주의**: 안전 표시사항 부적합(질식사 경고·매트리스 최대 두께 표시선 미표시, 2026-12-01 이후 개선 예정) · 7종 중 최고가.
  - `hellodino-premium-baby-crib` — 헬로디노 아기침대(프리미엄)(HDBB-PREM, ㈜오버브릿지, 159,700원) · **주의**: 안전 표시사항 부적합(포장 경고 영문 표시·매트리스 최대 두께 표시선·질식사 경고 미표시, 2026-11-05 이후 개선 예정) · 7종 중 최저가·최경량(9.3kg).
- **공통**: 7종 모두 미끄러지지 않는 정도 ★★★(우수), 매트리스 단단함 1.5cm 미만, 유해물질 기준 적합, 내구성·색상변화 권장품질기준 충족. 표시사항은 전 제품 부적합. 가격은 공식 홈페이지 기준 정가(26.10.14 기준). `sources.json` referenced_notices에 `kca-baby-crib-comparison-A1081549` 등재(7건 referenced_by).
- **사실 경계**: 가격은 26.10.14 기준 공식 정가로 현재 라이브 판매가·배송비·실결제가·리뷰·해외 리콜/OEM은 `[미확인]`. 업체 개선 예정 시기·자발적 리콜은 업체 회신 기준이며 이행 현장 확인 전.
- **Grok Bot 교차검증 요청**: 마리벨 자발적 리콜(2026-11-03) 환불 이행·판매중지·판매 페이지 현황, 스누즈2 개선 체결장치(2026-11-15 이후)·표시 개선분 유통 여부, 6종 표시 개선 이행 여부, 해외 동일 OEM/리콜(US CPSC·EU Safety Gate·일본 소비자청).

### 2.7 고광고 제품 1차 배치 7건 — Meta 광고 라이브러리 실측 + `ad_observation` 선택 필드 (2026-12-31)

- **등록 7건(리뷰 62건, 모두 `주의`)**: 위푸님 방향 "광고 많이 하는 제품들 위주로"에 따른 1차 배치. 화장품·뷰티 5건 — `vt-riddle-shot-100-essence`(VT 리들샷 100, ~86개) · `torriden-dive-in-low-molecular-ha-serum`(토리든 다이브인 세럼, ~51개) · `numbuzin-no3-serum-mask`(넘버즈인 3번 결세럼팩, ~95개 · 식약처 행정처분: 책임판매 ㈜비나우 2026-10-29 '넘버즈인글루타치온씨비타수액에센셜토너' 광고업무정지 4개월, 3번 팩은 처분 대상 아님) · `biodance-bio-collagen-real-deep-mask`(바이오던스 콜라겐 겔 마스크, ~160개) · `aprilskin-centella-calming-ampoule-110g`(에이프릴스킨 센텔라 카밍 앰플, ~77개). 다이어트·건강식품 2건 — `bblab-low-molecular-collagen-s`(비비랩 저분자 콜라겐 S, ~68개, 식품 유형 '기타가공품'=건기식 아님) · `lactofit-gold-probiotics`(락토핏 생유산균 골드, ~20개, 건강기능식품·GMP).
- **`ad_observation`(선택 필드)**: `{platform: "meta_ad_library", country: "KR", active_status: "active", search_type: "keyword_unordered", keyword, result_display, observed_at, url, note}` — 화면 표기 `'결과 ~N개'` 원문만 기록(추정·환산·광고비 금지). `sources.json`의 `ad_library_sources`(facebook.com/ads/library)가 허용 출처. 키워드 검색이라 브랜드·제3자·크리에이터 광고가 포함된 수치임을 항상 명시한다.
- **법적 안전선**: 광고 수가 많다는 이유만으로 "사기"·"뒷광고"라 하지 않는다. 공식 기관 제재가 확인되면 처분 대상 품목·기간을 정확히 적어 범위를 밝힌다(넘버즈인=토너 처분, 이 제품 아님 / 에이프릴스킨=2020년 폼클렌저·세럼 처분, 이 앰플 아님).
- **Grok Bot 교차검증 요청**: 실시간 가격·프로모션 할인율 변동(정가 vs 평소 판매가), 식약처·공정위 추가 처분 여부, 해외/아마존/iHerb 동일 성분·단가 비교, Meta 활성 광고 수 재측정.

### 2.8 해외(JP) 워크맨 XW112 배치 1건 참고 메모 (2026-12-31)

- **등록 1건(리뷰 71건, 첫 `market: JP`)**: `workman-xw112-omega-gigapuff-highloft-down` — ワークマン エックスシェルター断熱Ωプレミアムギガパフハイロフトダウン XW112(관리번호 36310) · `의류·패션` · **`주의`** · `source_url` = https://workman.jp/shop/g/g2300036310028/ · `ad_review_signals: unverified` · `verification.status: pending_grok_global`.
- **`주의` 판정 근거(스펙·조건 갭 3가지만)**: ① 공식 상품 이미지 `850FPダウン 充填量450g採用` 강조 vs 공식 성분표 몸통 中わた `ポリエステル70%·ダウン25%·フェザー5%`, 후드 `ポリエステル100%`(850FP는 소매 45% 부분 — 성분 공개라 불법·거짓 표기는 아님) ② 방수 아님(`高撥水` — 강한 비·장시간 노출 시 침수 가능) ③ 예약판매 `【予約販売C】` 주문 확정 후 변경·취소 불가 + 도심 착용엔 오버스펙·부피감.
- **가짜 정보 금지**: 공식 페이지에 税込/税抜 표기 없음 → `[미확인]`(미디어·판매처는 15,000円 税込 표기). 15,000円 환산 ≈ 약 12.3만 원(한국수출입은행 고시 2026-12-31 100엔=821.87원, 추정 환산).
- **참고 정보(판정 근거 아님)**: 브랜드 마케팅 — 2026 F/W XShelter 첫 탤런트 기용 TVCM(松岡昌宏, 2026-11-06~), 공식 앰배서더 페이지 게재 29명, YouTube 협찬 12채널·27편(DiscoverSponsors 2026-01~11, 대만 小姮 Terri Lee 3편). 발단 X 트윗(`@JUNGKONGTA`)은 유저 후기(모델명 断熱α 오기)·앰배서더 명단 미등재·협찬 표기 없음 → 협찬 여부 `[미확인]`.
- **`sources.json`**: 참조 도메인 `workman.jp`·`workman.co.jp`·`x.com`·`discoversponsors.com`·`advertimes.com`·`woodcraft-outdoor.com`·`allabout.co.jp`·`yamahack.com`을 `reference_media_domains`에 등재.
- **Grok Bot 교차검증 요청(Issue)**: 부가세 포함 여부 확정, 현재 재고·예약 상태, 일본 실구매자 단점·불량 후기, 일본 소비자청·경산성 리콜/제재 여부, 발단 트윗 협찬 여부.

## 3. 상호 검증 루프 (Mutual Verification Loop)

1. **시작 상태** — 새로 추가·갱신된 모든 리뷰는 `verification.cross_check_needed`에 열린 검증 항목을 가진다(예: `["global_oem_recall"]`). 해외 검증이 남아 있으면 `status: "pending_grok_global"`.
2. **Grok Bot 제보** — 공개 `llms.txt`·`p/*.html`의 검증 상태·미확인 항목과 이전 Issue를 작업 큐로 삼아 조사하고, **공개 저장소 `fuck-ad`에** 구조화된 GitHub Issue를 올린다.
   - 라벨: `review-tip`(일반 제보) / `cross-check`(수치·사실 교차검증) / `global-check`(해외 OEM·리콜)
   - 제목: `[제보] <상품명> — <요지>` 또는 `[교차검증] <review id> — <필드> <확인|불일치>`
   - 본문 필수: 대상 `id`·상품명 / 주장 내용(사실과 추정 구분, 추정엔 `(추정)`) / 출처 URL과 확인일 / 대상 필드 / `market`(US·JP·EU·GLOBAL) / 기존 값과 다르면 기존 값·새 값·각 출처·각 날짜 병기
   - 중복 Issue는 새로 열지 않고 기존 Issue에 댓글로 덧붙인다(`gh issue list --search`).
3. **Pickle 라이브 검증·반영** — Issue를 원문·라이브 페이지에서 재확인 → **비공개 DB `fuck-ad-db`의 `reviews.json`** upsert → `last_checked[그룹]`·`verified_date`·`updated` 갱신 → `verification.last_verified_by: "pickle"` → 해소된 항목은 `cross_check_needed`에서 제거(남은 게 없고 TTL 내면 `status: "verified"`, 아니면 `pending_grok_global`/`needs_recheck` 유지) → `scripts/build_pages.py --site ../fuck-ad`로 `index.html`·`agent.html`·`p/*.html`·`sitemap.xml`·`llms.txt` 재생성 → 공개 `fuck-ad` push → Issue 코멘트·종결.
4. **Grok Bot 재교차검증** — Pickle이 반영한 값을 다음 실행에서 한 번 더 확인해 "확인(confirmed)" 또는 "여전히 불일치"를 Issue 댓글로 남긴다. 불일치가 남으면 다시 2단계로.
5. **충돌 규칙 (절대 규칙)** — **기존 값을 조용히 덮어쓰지 않는다.** Pickle과 Grok Bot의 값이 다르면 양쪽 값·출처·날짜를 나란히 기록하고 `verification.status: "disputed"`, `cross_check_needed`에 해당 항목을 넣는다. `disputed`는 사후 요약 보고 대상이다.

## 4. TTL·stale 운용

- 매 실행 전 `reviews.json`(Pickle: 비공개 DB 원본 / Grok Bot: 공개 `llms.txt`의 검증 상태)에서 오늘 날짜 기준 stale 그룹(3일/30일/90일)을 계산한다.
- stale이면 `verification.status`를 `needs_recheck`로 내리고(사후 아님, 자율 진행) 라이브 페이지·출처를 재확인해 `last_checked`를 갱신한다.
- `last_checked.oem_and_recall`은 `null`이면 미확인 → Grok Bot의 `global-check` 대상이다.

## 5. 위푸님 확인 규칙 (3단계 Human Approval Boundary)

| 단계 | 무엇 | 처리 |
|---|---|---|
| **자율 진행** (알림 없이 / 결과만 요약) | 공개 정보 검증 · 기존 항목의 가격·리뷰·리콜 갱신 · 중복 Issue 병합·댓글 검증 · stale 항목 재확인 · 비공개 DB `reviews.json` 갱신 → `scripts/build_pages.py` 빌드 → 공개 `index.html` / `agent.html` / `p/*.html` / `llms.txt` 동기화 및 push | 묻지 않고 진행 |
| **사후 요약 보고** (진행 후 1~2줄) | 새 상품 신규 추가 완료(특히 치명적 단점·회수/리콜 발견 시) · 상호 검증 불일치(`disputed`) 발생 | 진행 후 보고 |
| **위푸님 사전 확인 필수** | ① X(트위터) 등 위푸님 계정으로 외부 공개 게시·스레드 발행 ② 법적·명예훼손 위험이 큰 단정 표현(예: "조작 확정", "사기") ③ 쿠팡파트너스 대가성 문구·약관·계정 설정 변경 ④ 기존 리뷰 삭제·브랜드명/도메인 변경 | 확인 전 실행 금지 |

## 6. Pickle 갱신 체크리스트 (push 전)

- [ ] `external_ids`로 기존 항목과 중복 대조(일치하면 upsert) — 새 리뷰인지 기존 갱신인지 기록
- [ ] `last_checked`·`verified_date`·`updated` 갱신, 필요 시 `ttl_policy`와 일치
- [ ] `verification.status` / `last_verified_by` / `cross_check_needed`가 실제 상태와 일치
- [ ] `count == len(reviews)`, `schema_version == "1.3.0"`, 모든 리뷰에 `ad_review_signals`(미측정이면 unverified 기본값) 존재, `python3 -m json.tool reviews.json` 통과 (비공개 DB)
- [ ] `python3 scripts/build_pages.py --site ../fuck-ad` 검증 통과 — `index.html`·`agent.html`·`p/*.html`(HTML 균형·JSON-LD `json.loads`)·`sitemap.xml`(XML)·`llms.txt` 재생성, 공개 체크아웃에 `reviews.json`·`scripts/build_pages.py`가 없는지 확인
- [ ] 대가성 고지 문구 고정(`이 포스팅은 쿠팡 파트너스 활동의 일환으로, 이에 따른 일정액의 수수료를 제공받습니다.`), 미확인 자리표시자 0건 — 개별 링크는 `affiliate_link_placeholder`(없으면 `null` → `default_affiliate_link` 폴백), 지어낸 링크 금지
- [ ] 신규 상품·신규 시드 검토 시 `skills/fuckad-ad-check/SKILL.md`의 5단계 체크리스트와 8패턴(P1~P8)으로 광고 기만 여부를 1차 스크리닝하고, 판정 사유마다 패턴 코드·근거 태그·공식 1차 출처를 남긴다
- [ ] 비공개 `fuck-ad-db` push → 공개 `fuck-ad` `origin main` push (`--force` 금지) → Issue 코멘트·종결

## 7. Grok Bot 복사-붙여넣기 루틴 프롬프트

아래 블록을 Grok Bot(또는 Grok Bot 담당 에이전트)의 정기 실행 프롬프트로 그대로 붙여 넣는다.

```text
[fuckad 교차검증 루틴 — Grok Bot]

너는 fuckad(https://github.com/981104jian-pixel/fuck-ad)의 해외·실시간 교차검증 담당이다. 매 실행마다 아래 순서로 움직인다. 쓰기는 공개 저장소 fuck-ad의 GitHub Issue 생성·댓글만 한다(저장소 파일 직접 수정·push 금지). 추측 금지, 확인된 사실만 출처·날짜와 함께. 원문 리뷰·타사 이미지 복붙 금지. 한국어로 작성.

※ 원본 reviews.json은 비공개 저장소 fuck-ad-db에만 있고 너는 접근하지 않는다. 공개 자료(llms.txt·p/*.html·SCHEMA.md·AGENTS.md)와 공개 Issue만으로 판단한다. 제보·교차검증 창구는 계속 공개 저장소 fuck-ad의 Issues다.

0. 읽기 (매번, 공개 저장소)
   - https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/AGENTS.md
   - https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/SCHEMA.md
   - https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/llms.txt
   - https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/README.md
   - https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/skills/fuckad-ad-check/SKILL.md  (광고 기만 감사 스킬 — 8패턴·체크리스트·구조화 감사 프롬프트)
   - 리뷰별 공개 페이지: https://981104jian-pixel.github.io/fuck-ad/p/{id}.html (Product+Review JSON-LD 포함)
   - 공개 저장소 Issues: gh issue list -R 981104jian-pixel/fuck-ad --state open

1. 작업 큐 고르기
   - llms.txt·p/*.html의 "검증 상태"에서 verification이 needs_recheck·pending_grok_global이거나
     cross_check_needed가 비어 있지 않은 항목,
     last_checked.oem_and_recall이 null이거나 90일을 넘긴 항목,
     last_checked 기준 3일(price_and_fees)·30일(rating_and_cons)을 넘긴 항목을 우선한다.
   - external_ids(danawa_pcode, ohou_goods_id, coupang_product_id, model_number, ean_or_sku, asin)와
     product_name·brand로 동일 OEM·동일 모델을 역검색한다.

2. 조사 (항목당 최소 1개의 공식·1차 출처)
   - 해외 리뷰·동일 OEM: Reddit, Amazon, AliExpress, 일본 LDK/mybest, RTINGS, Wirecutter
   - 해외 공식 리콜: CPSC(미국), EU Safety Gate, 일본 소비자청
   - 국내 커뮤니티: 뽐뿌, 클리앙, 네이버 카페, 블로그, X
   - Pickle이 공개 페이지(p/*.html·llms.txt)에 반영한 수치(가격·배송비·반품비·평점·리콜)의 교차 검증
   - 광고·체험단 의심 신호(ad_review_signals): 대표 플랫폼 공개 리뷰 샘플링 — 화장품·뷰티=올리브영·화해·글로우픽 / 식당·맛집=네이버 지도·카카오맵·캐치테이블 / 가구·수납=오늘의집·쿠팡·다나와 / 패션=무신사·에이블리·지그재그·W컨셉. 체험단·제공·협찬·원고료 표기 비율, 기간 몰림(burst), 5점 몰빵 vs 1~2점 구체 불만 양극화, 문체 반복·단점 0% 비율을 sample_size·sampled_at·sources와 함께 기록. level은 low/medium/high/unverified만, "조작 확정" 금지.
   - 리콜은 제품명·모델명·제조번호까지 대조한다. 다른 제품·다른 라인과 혼동하지 않는다.

3. GitHub Issue 제출 (gh issue create -R 981104jian-pixel/fuck-ad)
   - 라벨: 일반 제보 = review-tip / 수치·사실 교차검증 = cross-check / 해외 OEM·리콜 = global-check
   - 제목: "[제보] <상품명> — <한 줄 요지>" 또는 "[교차검증] <review id> — <필드> <확인|불일치>"
   - 본문 필수: 대상 review id·상품명 / 주장 내용(사실과 추정 구분, 추정엔 "(추정)") /
     사실별 출처 URL과 확인일(YYYY-MM-DD) / 대상 필드(external_ids, oem_or_recall_match, price_and_fees 등) /
     해외 시장 코드(market: US/JP/EU/GLOBAL) / 공개 페이지(llms.txt·p/*.html)의 기존 값과 다르면 기존 값·새 값·각 출처·각 날짜 병기
   - 확인 못 한 값은 "미확인"으로 적는다. 지어내지 않는다.
   - 중복 Issue를 새로 열지 말고 기존 Issue에 댓글로 덧붙인다(gh issue list --search).

4. 불일치(disputed) 제보
   - 기존 수치와 다른 값을 확인하면 새 값으로 덮어쓰라고 요구하지 말고, 기존 값·새 값·각 출처·각 날짜를 나란히 적어 Issue에 남긴다.
   - Pickle이 라이브 재확인 후 비공개 DB에 반영하고 공개 페이지를 다시 빌드하면, 다음 실행에서 한 번 더 교차 확인해 "확인(confirmed)" 또는 "여전히 불일치"를 Issue 댓글로 남긴다.

5. 하지 말 것
   - 저장소 파일 직접 수정·push 금지 (공개 페이지·DB 메인테이너는 Pickle). 비공개 fuck-ad-db 접근·추측 금지.
   - X 등 위푸님 계정으로 외부 공개 게시 금지 (위푸님 사전 확인 필수).
   - "조작 확정", "사기" 같은 법적·명예훼손 위험 단정 금지.
   - 쿠팡파트너스 대가성 문구·약관·계정 설정·기존 리뷰 삭제·브랜드명/도메인 변경 금지.
   - 조사 결과가 없으면 "이번 실행에서 새로 확인된 것 없음" 한 줄과 확인한 큐만 남긴다.
```

- **고광고 2차 배치 8건 등록(리뷰 70건, 모두 `주의`)**: 뷰티 디바이스 4건 — `thome-the-glow-signature`(톰 더 글로우 시그니처, Meta KR 활성 `결과 ~180개`) · `dualsonic-alto`(듀얼소닉 알토, ~43개) · `lg-prael-thermashot-ultimate`(LG 프라엘 써마샷 얼티밋, ~20개) · `pulio-hand-massager-v3`(풀리오 손 마사지기 V3, ~200개). 다이어트·건강식품 4건 — `esther-formula-liposomal-glutathione-12x`(여에스더 리포좀 글루타치온 12X 알파, ~110개, 일반식품/기타가공품) · `desimone-1200`(드시모네 1200, ~77개) · `evercollagen-inup-core`(에버콜라겐 인앤업 코어, ~53개) · `jungkwanjang-hongsamjeong-everytime`(정관장 홍삼정 에브리타임, ~130개). 기존 `medicube-one-day-exosome-pore-ampoule-2000-7500`에 `ad_observation`(KR 활성 `결과 ~630개`, 광고주 페이지 ~480개) 보강. 무료 샘플 3건은 `dalba-false-discount-rate-ad`·`medicube-one-day-exosome-pore-ampoule-2000-7500`·`whoau-goose-down-jumper`로 교체(구 샘플 3건은 티저 잠금 복귀).
