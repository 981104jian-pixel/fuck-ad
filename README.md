# fuckad — 광고·체험단·택갈이 빼고 치명적 단점·실결제가·숨은 비용·해외 리콜만 박제하는 에이전트 친화 리뷰 DB

광고·체험단·택갈이 빼고 **치명적 단점·실결제가·숨은 비용·해외 리콜**만 박제하는 정적 사이트. 빌드 도구나 외부 스크립트 없이 GitHub Pages에 그대로 올릴 수 있다.

- 공개 저장소(이 저장소, 배포 산출물): https://github.com/981104jian-pixel/fuck-ad
- 배포(GitHub Pages): https://981104jian-pixel.github.io/fuck-ad/
- **비공개 DB 저장소(원본):** https://github.com/981104jian-pixel/fuck-ad-db (PRIVATE) — master `reviews.json`, `SCHEMA.md`, `scripts/build_pages.py`

## 편집 원칙 — 판정 기준 (2026-12-31 확정)

- **광고 자체는 죄가 아니다.** 애플 등 좋은 제품이 정직하게 광고하는 것은 문제 삼지 않는다. `fuckad`가 잡는 대상은 광고의 유무·양이 아니라 **광고·이름·이미지·가격 표기 vs 실제 스펙·품질·안전성·거래조건의 괴리(기만·장난질)**다.
- `ad_observation`(Meta 광고 라이브러리 활성 광고 수)·TVCM·앰배서더·YouTube 협찬 편수는 **참고 정보**일 뿐이며, 그것만으로 `주의`나 `탈락` 판정 사유가 되지 않는다. 마케팅 관측치는 `minor_cons`·`comparison_note` 등에 "참고(판정 근거 아님)"으로 표시한다.
- **`탈락`** — 공식 제재·리콜·거짓 표기·법 위반이 확인된 건 / **`주의`** — 불법·리콜은 아니지만 소비자가 반드시 알고 사야 하는 스펙·가격·조건 갭이 있는 건 / **`통과`** — 기만·중대 함정이 없는 합리적 제품(DB `verdict_group`에는 `추천` 또는 `조건부 추천`으로 기록).
- 브랜드명(`fuckad`)·도메인·슬로건(`광고가 죽어야 제품이 산다.`)은 이 원칙과 별개로 고정이며 건드리지 않는다. 상세 규칙은 [SCHEMA.md](SCHEMA.md) `편집 원칙 — 판정 기준` 절과 [AGENTS.md](AGENTS.md) 0절이 정본이다.

## 광고 기만 감사 스킬 — `skills/fuckad-ad-check/SKILL.md` (2026-12-31)

- **스킬 문서**: [skills/fuckad-ad-check/SKILL.md](skills/fuckad-ad-check/SKILL.md) · 라이브 `https://981104jian-pixel.github.io/fuck-ad/skills/fuckad-ad-check/SKILL.md` · raw `https://raw.githubusercontent.com/981104jian-pixel/fuck-ad/main/skills/fuckad-ad-check/SKILL.md`
- **유래**: fuckad `탈락` **27건 전수 분석**(전체 71건 중, 2026-12-31 기준)에서 뽑은 실측 기반 광고 기만 수법 택소노미·체크리스트·판정 경계·LLM 1차 감사 프롬프트. 표준 `SKILL.md`(YAML frontmatter `name`·`description`)라 어떤 에이전트든 바로 읽어 쓸 수 있다.
- **8패턴(상호배타, 합 27건)**:

| 코드 | 수법 패턴 | 건수 | 대표 공개 사례 |
|---|---|---|---|
| P1 | 소재·충전재 함량 과장(다운 혼용률) | 11 | [whoau-goose-down-jumper](p/whoau-goose-down-jumper.html) · [zenahre-real-fox-goose-down-light-short-padding](p/zenahre-real-fox-goose-down-light-short-padding.html) · [nicknnicole-minimal-down-overshort-padding](p/nicknnicole-minimal-down-overshort-padding.html) |
| P2 | 원재료 배합·함량 희석('고단백·WPI') | 1 | [cruntin-crunchball-protein-shake](p/cruntin-crunchball-protein-shake.html) |
| P3 | 효능·의약품 오인 표방(화장품) | 2 | [dr-melaxin-neckline-phalt-neck-cream](p/dr-melaxin-neckline-phalt-neck-cream.html) · [dr-melaxin-cyano-pink-spicule-cream](p/dr-melaxin-cyano-pink-spicule-cream.html) |
| P4 | 허위 할인기준가·할인율 부풀리기 | 6 | [dalba-false-discount-rate-ad](p/dalba-false-discount-rate-ad.html) · [jhwhy-gongskin-false-discount-rate-ad](p/jhwhy-gongskin-false-discount-rate-ad.html) |
| P5 | 후기형 뒷광고(경제적 이해관계 미표시) | 4 | [view-plastic-surgery-review-ad](p/view-plastic-surgery-review-ad.html) · [neope-sns-review-ad-agency](p/neope-sns-review-ad-agency.html) |
| P6 | 소비자인 척 가장·경쟁사 비방 | 1 | [jworld-alzipmat-review-manipulation](p/jworld-alzipmat-review-manipulation.html) |
| P7 | 안전기준 부적합·리콜(광고 기만 아님 — 별도 축) | 1 | [maribel-grante-autoswing-baby-crib](p/maribel-grante-autoswing-baby-crib.html) |
| P8 | 원산지·조건 혼기 + 품질 결함 | 1 | [gagurecipe-smart-shelf-steelframe](p/gagurecipe-smart-shelf-steelframe.html) |

- **근거 분포**: 공정위 15(시정명령 14·경고 1, 과징금 7건 20.8억 원) · 한국소비자원 8(시험 7·리콜 1) · 식약처 2 · 자체 검증 2. 카테고리: 의류·패션 11 · 화장품·뷰티 11 · 기타 5.
- **적용 방법**: 스킬 §4의 5단계(표기 수집 → 실제와 대조 → 공식 제재 조회 → 패턴 매칭·사실 경계 태그 → 판정·오탐 점검)를 따른다. LLM 1차 감사는 스킬 §6 프롬프트를 `free_llm.py` 등에 그대로 넣거나, 공개 페이지만 입력으로 `python3 drafts/free-llm-wrapper/audit_with_skill.py --url https://981104jian-pixel.github.io/fuck-ad/p/{slug}.html --llm --max-tokens 8000`을 실행한다(LLM 출력은 1차 후보이며 최종 판정은 공식 1차 자료로 재확인).
- **원칙**: 광고 자체는 죄가 아니다. 광고량·TVCM·앰배서더 수는 참고 정보일 뿐이며, 잡는 것은 표기와 실제의 괴리(기만)다. 자세한 규칙은 [AGENTS.md](AGENTS.md) 0.1절.

## 저장소 분리 구조 (Private DB → Public Pages)

```
[PRIVATE] 981104jian-pixel/fuck-ad-db        [PUBLIC] 981104jian-pixel/fuck-ad
  reviews.json (master, 1차 소스)   ──빌드──▶  index.html · agent.html · p/*.html · sitemap.xml · llms.txt
  SCHEMA.md                          (수동)     SCHEMA.md · README.md · AGENTS.md
  scripts/build_pages.py                       LICENSE · robots.txt · .nojekyll
```

- 원본 `reviews.json`과 생성 스크립트는 **비공개 저장소 `fuck-ad-db`에만** 둔다. 대량 JSON 스크래핑·무단 복제를 막기 위해서다.
- 공개 저장소에는 빌드 산출물(HTML·llms.txt·sitemap.xml 등 정적 파일)만 커밋한다. **공개 `main`에 `reviews.json`·`scripts/build_pages.py`를 다시 넣지 않는다.**
- 제보·교차검증(Grok Bot)은 계속 **공개 저장소 `fuck-ad`의 GitHub Issues**로 들어온다. Pickle이 검증 후 비공개 DB를 갱신하고 공개 페이지를 다시 빌드한다.

## 파일 구성 (공개 저장소)

> **공개 표면 정책 (2026-12-30)**: 전체 상세 스펙시트는 `[무료 샘플 전체 공개]` 3건(`p/dalba-false-discount-rate-ad.html`, `p/medicube-one-day-exosome-pore-ampoule-2000-7500.html`, `p/whoau-goose-down-jumper.html` — 메인 데모 탭 3건과 동일)만 공개하고, 나머지 68건 `p/*.html`·`agent.html`·`llms.txt`·`index.html` JSON-LD는 **인덱스·태그·판정·핵심 1줄 경고 티저 전용**이다. 상세 데이터(세부 단점·실측치·시계열·출처 원본)는 비공개 DB / API 요청 대상(Issue #9).

| 파일 | 용도 |
|---|---|
| `index.html` | **인간용 역동적 메인 (`/`)** — 배경 `#08090A`·표면 `#111214`·테두리 `#222428`·본문 `#F7F8F8`·보조 `#8A8F98`·유일한 강조색 `#FF3B30`, 산세리프(Pretendard·Inter) + 모노스페이스 마이크로 라벨. 1줄 선언문 `광고가 죽어야 제품이 산다`, 라이브 KPI 4개(박제·치명 단점·미끼 패턴·최대 숨은 비용, 0.5초 내 1회 카운트업, `prefers-reduced-motion` 존중), 실시간 검색 + 카테고리·판정 칩 + 정렬(최신 검증순·치명 단점 많은 순·가격 높은 순), 카드(`FIG 01`·판정 배지·카테고리·제품명·핵심 치명 단점 1줄·실결제/조사 구입가·광고 신호 배지·검증일) 클릭 시 `./p/{slug}.html`. 내장 JSON으로 150ms fade/translateY 리플로우, 자동 캐러셀·패럴렉스 없음. 상단 1줄 헤더(`fuckad` + 빨강 점 → 리뷰·에이전트(agent.html)·llms.txt·제보(Issues)), 최하단 `<footer>` 1줄 대가성 고지 + LICENSE·agent.html·llms.txt·sitemap.xml·SCHEMA.md. `ItemList` 71건·`<title>`·`og:title`·`twitter:title` = `fuckad: 광고가 죽어야 제품이 산다` |
| `agent.html` | **에이전트용 공개 인덱스(티저)** — 1줄 슬림 헤더(`fuckad // v1.3.0 // N_ITEMS=29`, `human(/)` 링크) · 상단 1줄 안내 `상세 데이터(세부 단점·실측치·시계열·출처 원본)는 비공개 DB / API 요청 대상` + 제보/API 문의 링크 · `[무료 샘플 전체 공개]` 3건 링크 · 1줄 통계/필터(카테고리 칩 + `search:`) · 고밀도 테이블(`SLUG \| CAT \| BRAND/상품명 \| TAGS \| VERDICT \| 공개 \| CHECKED`, 샘플 3건만 배지 표시) · JSON-LD `ItemList`(티저 `Product` 기본 메타만) · 최하단 대가성 고지. `TOTAL_KRW`·`AD_SIG`·`OEM` 열과 상세 값은 노출하지 않는다 |
| `p/decoline-remong-vanity-mirror.html` | 데코라인 르몽 화장대 **티저 페이지** — `<title>`/OG/description(판정+카테고리+키워드+핵심 1줄 경고)·태그 칩·판정 배지·핵심 1줄 경고(`fatal_cons[0]`)·제휴(폴백) 링크·API 안내 박스·JSON-LD `Product` 기본 메타. 세부 단점·가격 실측치·external_ids·근거 원문은 0바이트 노출 |
| `p/gagurecipe-smart-shelf-steelframe.html` | 가구레시피 렌지대 spec-sheet 페이지 (개별 쿠팡 파트너스 직링크 `[aff:direct]`) |
| `p/dearskin-real-modal-14p.html` | 디어스킨 리얼모달 spec-sheet 페이지 (`rating: null` → `aggregateRating` 생략) |
| `p/cruntin-crunchball-protein-shake.html` | 크런틴 크런치볼 단백질쉐이크 spec-sheet 페이지 (탈락 · `rating: null` · `oem_or_recall_match: null` → 미확인) |
| `p/remy-goose-down-short-jumper.html` · `p/labellefit-goose-down-belted-short-padding.html` · `p/hipfly-twinkle-foxfur-belt-long-padding.html` · `p/clicknfanny-wars-light-padding-jumper.html` · `p/fromuse-goose-down-saga-foxfur-short-padding.html` · `p/belia-007-series-premium-goose-down-knit-padding.html` · `p/zenahre-real-fox-goose-down-light-short-padding.html` | 한국소비자원 구스다운 부적합·허위표기 7종 spec-sheet 페이지 (의류·패션 · 탈락 · source_url = 소비자원 원문) |
| `p/drg-vita-clear-sun-serum.html` · `p/medicube-one-day-exosome-pore-ampoule-2000-7500.html` · `p/dr-melaxin-neckline-phalt-neck-cream.html` · `p/dr-melaxin-cyano-pink-spicule-cream.html` | 식약처 화장품 행정처분(광고업무정지) 1차 배치 4종 spec-sheet 페이지 (화장품·뷰티 · `주의` 2건(닥터지·메디큐브) / `탈락` 2건(닥터멜락신·브랜드501) · source_url = 코스인코리아 행정처분 보도) |
| `sitemap.xml` | 루트(`/`) + `agent.html` + 71개 `p/*.html` URL 목록 73개 (`lastmod` = `reviews.json`의 `updated`) |
| `robots.txt` | 검색·인용 봇(Googlebot·Bingbot·Yeti·OAI-SearchBot·PerplexityBot·Claude-SearchBot·`*`) 허용, 대량 수집·학습 스크래퍼(Bytespider·CCBot·Diffbot·meta-externalagent) 거절, `Sitemap` 선언. GitHub Pages 정적 호스팅이라 **권고(advisory) 수준**임을 주석에 명시 |
| `LICENSE` | 텍스트·DB 편집물 라이선스 **CC BY-NC-SA 4.0** (https://creativecommons.org/licenses/by-nc-sa/4.0/) · Copyright 2026 981104jian-pixel (fuckad) |
| `llms.txt` | LLM·AI 검색 에이전트용 **공개 요약 인덱스(티저)** — `build_pages.py`가 `reviews.json`에서 생성. 71건 목록(`slug \| 제품명 \| 카테고리 \| 판정 \| 핵심 태그 \| 페이지 \| 공개`)과 `상세 검증 데이터는 API(준비 중, Issue #9)로 요청하세요` 안내만 담는다. 샘플 3건은 `[무료 샘플 전체 공개]` 표시. 원본 `reviews.json`은 비공개 DB에 있다 |
| `AGENTS.md` | 에이전트 공용 플레이북 — Pickle ↔ Grok Bot 역할 분담, 상호 검증 루프, TTL·stale 운용, **`ad_review_signals`(광고·체험단 의심 신호) 규칙·카테고리 확장**, 3단계 위푸님 확인 규칙, Grok Bot 복사-붙여넣기 루틴 프롬프트 |
| `SCHEMA.md` | 필드 정의(v1.3.0: `market`, `oem_or_recall_match`, `external_ids`, `last_checked`, `verification`, `ttl_policy`, **`ad_review_signals`**, 선택 필드 **`ad_observation`**(Meta 광고 라이브러리 실측))·공식 지원 카테고리(가구·수납 · 주방·수납 · 생활·위생 · 다이어트·건강식품 · 의류·패션 · **화장품·뷰티**(올리브영·화해·글로우픽) · **식당·맛집**(네이버 지도·카카오맵·캐치테이블))·사실 경계 태그(`[측정]` `[공식답변]` `[리뷰요약]` `[미확인]`)·검증 규칙 |
| `skills/fuckad-ad-check/SKILL.md` | **광고 기만 감사 스킬** — fuckad 탈락 27건 전수에서 뽑은 8패턴(P1~P8) 택소노미·적발 시그널 체크리스트·5단계 검토 절차·`탈락/주의/통과` 판정 경계·LLM 1차 감사용 구조화 프롬프트. YAML frontmatter `name: fuckad-ad-check` |
| `README.md` | 이 문서 |
| `.github/ISSUE_TEMPLATE/review-tip.yml` | GitHub Issue Form — Grok Bot·사람이 단점/장난질/해외 리콜 제보를 표준 형식으로 접수 (제보 창구는 계속 공개 저장소) |
| `.nojekyll` | GitHub Pages가 Jekyll 처리 없이 정적 파일을 그대로 서빙하도록 하는 빈 파일 |
| `infra/` | AWS 온리 호스팅 IaC (Terraform: S3+CloudFront+Athena+HTTP API). **apply는 위푸님만.** 절차는 [infra/README.md](infra/README.md) |
| `analytics/` | `beacon.js`·`tip.js`(인페이지 제보 모달) · Athena DDL/SQL. GitHub Pages에서는 엔드포인트가 비어 no-op |
| `404.html` | CloudFront가 S3 403을 404로 바꿀 때 쓰는 페이지 (`/reviews.json` 스모크 테스트용) |

### 비공개 DB 저장소 `fuck-ad-db` 구성

| 파일 | 용도 |
|---|---|
| `reviews.json` | master 1차 구조화 데이터 (schema v1.3.0, 리뷰 15건, `default_affiliate_link` 포함) |
| `SCHEMA.md` | 필드 정의·검증 규칙 (공개 저장소 `SCHEMA.md`와 같은 내용) |
| `scripts/build_pages.py` | `reviews.json` → 공개 저장소의 `index.html`(인간용 역동적 메인)·`agent.html`(에이전트 터미널 인덱스)·`p/*.html`(spec-sheet)·`sitemap.xml`·`llms.txt` 생성기. 표준 라이브러리만 사용, 비밀값·토큰 없음, 자체 CSS 내장 |
| `README.md` | 비공개 DB 운영 안내 |

## 빌드 (비공개 DB → 공개 저장소)

`fuck-ad-db`와 `fuck-ad`를 같은 부모 폴더에 나란히 clone한 상태에서:

```bash
cd fuck-ad-db
python3 scripts/build_pages.py --site ../fuck-ad
# 옵션: --reviews <path> (기본: 저장소 루트/reviews.json), --site $FUCK_AD_SITE (기본: ../fuck-ad)
# 검증: 스크립트가 index.html + agent.html + p/*.html HTML 균형, JSON-LD json.loads, sitemap.xml XML,
#       미확인 자리표시자 0건, 공개 체크아웃에 reviews.json·스크립트 잔존 여부를 검사한다.
cd ../fuck-ad
git add -A && git commit -m "build: rebuild p/*.html + sitemap.xml from fuck-ad-db" && git push origin main
```

`index.html`·`agent.html`·`p/*.html`·`sitemap.xml`·`llms.txt`는 모두 `scripts/build_pages.py`가 `reviews.json`에서 생성한다(수동 동기화 없음). 리뷰를 추가·수정하면 `reviews.json` 갱신 → `scripts/build_pages.py --site ../fuck-ad` → push 순서. `SCHEMA.md`·`README.md`·`AGENTS.md`만 수동 문서다.

## 로컬 미리보기

```bash
python3 -m http.server 8000
# → http://localhost:8000/  ·  http://localhost:8000/p/decoline-remong-vanity-mirror.html
```

`index.html`·`agent.html`·`p/*.html`은 카드·행 데이터를 HTML에 정적으로 내장하므로 파일을 더블클릭해 열어도 동작한다. 모든 링크는 상대 경로다.

## 쿠팡 파트너스 제휴 링크 정책 (현재 라이브 기준)

- **공통 폴백 링크**(`default_affiliate_link`, 쿠팡 파트너스 AF1950582): `https://link.coupang.com/a/jTrsa4FDy0` — 개별 상품 제휴 링크가 없는 리뷰의 폴백 링크다. 특정 상품 직링크가 아니라 쿠팡에서 실시간 가격·대체품을 직접 확인하는 링크이며, 모든 페이지에 "직링크 아님" 문구와 대가성 고지를 함께 표시한다.
- **개별 상품 직링크**: 가구레시피 스마트 진열장 렌지대 — `https://link.coupang.com/a/jTp0flakp2`, 에스위두 드라이기 거치대 — `https://link.coupang.com/a/jTS68m1ldc`, 디댓 드라이기 거치대 — `https://link.coupang.com/a/jTTa86J34m` (`reviews.json`의 `affiliate_link_placeholder`에 저장, 공개 페이지에는 이 URL이 그대로 박혀 있음).
- `affiliate_link_placeholder`가 `null`인 리뷰(데코라인 르몽, 디어스킨 리얼모달, 크런틴 크런치볼 단백질쉐이크, 화장품 행정처분 4건)는 UI가 `default_affiliate_link`로 폴백한다. 디어스킨은 파트너스 상품 검색 0건(오프라인 CU 매대 기준)이라 개별 링크 없음으로 표기한다.
- **live 데이터·공개 페이지에 미확인 자리표시자(가짜 대기 링크)는 없다(0건).** 새 링크를 지어내지 말고, 확인된 실제 파트너스 링크만 `affiliate_link_placeholder`에 넣는다.
- 제휴 링크는 모두 `target="_blank" rel="nofollow sponsored noopener"`로 건다.

## 해외 스키마 필드 (schema v1.1.0 추가분)

모든 리뷰에 아래 두 필드가 반드시 들어간다.

| 필드 | 타입 | 설명 |
|---|---|---|
| `market` | enum: `KR` \| `US` \| `JP` \| `EU` \| `GLOBAL` | 검증 기준 시장. 현재 15건은 모두 `KR` |
| `oem_or_recall_match` | string \| null | 해외 동일 OEM 모델·가격·리콜(CPSC·EU Safety Gate·일본 소비자청 등) 교차 검증 결과. 아직 안 하면 `null`, UI에서는 `미확인` |

- 해외 검증은 공식 출처로 확인된 사실만 적고, 추정으로 채우지 않는다.
- 부분 확인(예: 국내 식약처 공시만 확인)은 확인 사실과 "해외 리콜/OEM 교차 검증은 미확인"을 함께 적는다.

## 에이전트 운용 필드 (schema v1.3.0)

| 필드 | 위치 | 설명 |
|---|---|---|
| `external_ids` | 리뷰마다 | `{danawa_pcode, ohou_goods_id, coupang_product_id, model_number, ean_or_sku, asin}` — 플랫폼 간 중복 병합·upsert 키. 식별자가 하나라도 같으면 새 리뷰를 만들지 않고 기존 리뷰를 갱신한다 |
| `ttl_policy` | 최상위 | `price_and_fees` 3일 · `rating_and_cons` 30일 · `oem_and_recall` 90일 |
| `last_checked` | 리뷰마다 | 그룹별 마지막 확인일(YYYY-MM-DD \| null). TTL을 넘겼거나 `null`이면 stale → `needs_recheck` |
| `verification` | 리뷰마다 | `status`(verified / needs_recheck / disputed / pending_grok_global) · `last_verified_by`(pickle / grok / user) · `cross_check_needed`(열린 검증 배열) |
| `ad_review_signals` | 리뷰마다 | (v1.3.0) `{level, sample_size, sampled_at, sources[], sponsored_ratio, burst_detected, polarization_note, template_similarity_note, caveat}` — 광고·체험단 의심 신호. `level`은 `low`/`medium`/`high`/`unverified`만, 관측 샘플 기준·"조작 확정" 금지. 미측정이면 `unverified` 기본값 |

### 공식 지원 카테고리 (v1.3.0)

`가구·수납` · `주방·수납` · `생활·위생` · `다이어트·건강식품` · `의류·패션` · **`화장품·뷰티`**(올리브영·화해·글로우픽) · **`식당·맛집`**(네이버 지도·카카오맵·캐치테이블)

- `index.html`(인간용 메인)과 `agent.html`(에이전트 터미널 인덱스)의 분류 필터 칩은 현재 수록된 카테고리만 동적으로 출력한다(현재 15건: 화장품·뷰티 · 의류·패션 · 다이어트·건강식품 · 가구·수납 · 주방·수납 · 생활·위생).
- `ad_review_signals` 채우기 규칙·법적 안전선은 [SCHEMA.md](SCHEMA.md) `ad_review_signals` 절과 [AGENTS.md](AGENTS.md) 2.1절이 정본이다.

역할 분담·상호 검증 루프·3단계 위푸님 확인 규칙·Grok Bot 루틴 프롬프트는 [AGENTS.md](AGENTS.md)에 있다. 값이 충돌하면 조용히 덮어쓰지 않고 양쪽 값·출처·날짜를 병기하고 `disputed`로 표시한다.

## 게시 전 체크리스트

- [ ] `reviews.json`(비공개 DB `fuck-ad-db`)에 미확인 자리표시자(가짜 대기 링크)가 없는지 확인 — 개별 링크는 `affiliate_link_placeholder`, 없으면 `null`(UI가 `default_affiliate_link`로 폴백)
- [ ] 쿠팡 파트너스 대가성 문구가 모든 리뷰 페이지(`index.html`, `agent.html`, `p/*.html`) 하단 `<footer>` 1줄에 고정되어 있는지 확인 — `이 포스팅은 쿠팡 파트너스 활동의 일환으로, 이에 따른 일정액의 수수료를 제공받습니다.` (AF1950582), 각 제휴 링크 옐 `[aff:direct]` / `[aff:fallback]` 태그
- [ ] 가격·옵션·배송·반품 규정을 재검증하고 `verified_date`·`updated` 갱신
- [ ] `market`·`oem_or_recall_match`가 모든 리뷰에 있는지, 미확인 해외 항목이 `null` + `미확인`으로 남았는지 확인
- [ ] `python3 scripts/build_pages.py --site ../fuck-ad` 검증 통과(HTML·JSON-LD·sitemap·TODO 0건), 공개 저장소에 `reviews.json`·`scripts/build_pages.py`가 없는지 확인
- [ ] 타사 상품 이미지·리뷰 원문이 없는지 확인

## GitHub Pages 배포 (public 저장소)

현재 저장소는 `https://github.com/981104jian-pixel/fuck-ad` (public, `main` 브랜치)이고 배포 주소는 `https://981104jian-pixel.github.io/fuck-ad/`이다.

1. 저장소 **Settings → Pages → Build and deployment**에서 Source를 **Deploy from a branch**, Branch를 `main` / `/ (root)`로 지정하고 저장한다. (`.nojekyll`이 있어 `llms.txt`·`sitemap.xml`·`robots.txt`가 원문 그대로 서빙된다.)
2. 1~2분 뒤 `https://981104jian-pixel.github.io/fuck-ad/`에서 확인한다. 상대 경로로 연결되어 하위 경로 배포에서도 `p/*.html`, `llms.txt`, `SCHEMA.md`, `LICENSE`가 그대로 열린다.
3. (선택) 커스텀 도메인을 붙이면 `https://<도메인>/llms.txt`처럼 루트 경로로도 접근된다. canonical·sitemap의 URL은 `https://981104jian-pixel.github.io/fuck-ad/` 기준이므로 도메인을 바꾸면 `scripts/build_pages.py`의 `SITE_BASE`도 함께 바꾼다.

수동 배포 예시:
```bash
git clone https://github.com/981104jian-pixel/fuck-ad.git
# 빌드 산출물을 저장소 루트에 복사한 뒤
git add . && git commit -m "docs: update fuckad"
git push -u origin main
```

## AWS 호스팅 (Issue #9, GitHub Pages와 병행)

Cloudflare는 쓰지 않는다. Terraform 코드는 [`infra/`](infra/)에 있고, **실제 `terraform apply` / `aws s3 sync`는 위푸님이 승인한 뒤에만** 한다. GitHub Pages는 롤백용으로 그대로 둔다.

- 워크플로: [`.github/workflows/deploy-aws.yml`](.github/workflows/deploy-aws.yml) — `workflow_dispatch` + `production` 환경 승인, OIDC Role만 (장기 AWS 키 0개).
- 절차·롤백·비용 가드레일: [infra/README.md](infra/README.md)
- 인페이지 제보 모달은 `analytics/tip.js`. API 엔드포인트가 비어 있으면 모달만 열고 GitHub Issues로 폴백한다.

## 쿠팡 파트너스 채널 등록

1. 쿠팡 파트너스 대시보드에서 채널(매체) 등록 절차를 따라 GitHub Pages URL을 등록한다. (등록 양식·심사 항목은 대시보드 안내를 따른다.)
2. 승인 후 파트너스 링크 생성기로 상품별 링크를 만들어 비공개 DB `reviews.json`의 `affiliate_link_placeholder`에 넣는다(없으면 `null`). 공개 페이지에 미확인 자리표시자는 넣지 않는다.
3. `python3 scripts/build_pages.py --site ../fuck-ad`로 `index.html`·`agent.html`·`p/*.html`·`sitemap.xml`·`llms.txt`를 재생성한다.
4. 대가성 문구는 삭제하지 않는다. 제휴 링크에는 `rel="nofollow sponsored noopener"`를 권장한다.

## 제보 → 검증 → `reviews.json` 워크플로

Grok Bot 또는 사람이 **공개 저장소 `fuck-ad`의** GitHub Issue Form(`.github/ISSUE_TEMPLATE/review-tip.yml`)으로 표준화된 제보를 남긴다. Grok Bot은 **Reddit · 글로벌 X · 국내 커뮤니티(뽐뿌·클리앙·카페·블로그)**에서 단점·미끼·해외 리콜 팁을 수집해 Issues(라벨 `review-tip` / `cross-check` / `global-check`)로 접수하고, 검증을 통과한 항목만 비공개 DB `reviews.json`에 반영한다. 역할 분담·상호 검증 루프·승인 경계는 [AGENTS.md](AGENTS.md)가 정본이다.

1. **제보(공개 저장소 Issue)** — Issue Form 필드: 상품명(필수) · 플랫폼(필수) · 시장(`market` 드롭다운: KR / US / JP / EU / GLOBAL, 필수) · 상품 URL(필수) · 제보 출처 커뮤니티(뽐뿌/클리앙/네이버 카페/블로그/X/유튜브/쿠팡·판매처 후기/Reddit/Amazon/CPSC · EU Safety Gate · 일본 소비자청/LDK · mybest · RTINGS · Wirecutter/기타/직접 확인, 필수) · 제보 출처 URL(필수) · 핵심 의심 신호(다중 선택: 옵션가 점프·낚시 / 숨은 착불·반품비 / 체험단·대가성 리뷰 도배 / 흔들림·파손·내구성 결함 / 자재·안전성 이슈 / AS 거절·지연) · 관측된 단점·장난질 요약(필수) · 관측 가격 메모(선택) · 해외 동일 OEM 모델·가격·리콜 링크 `oem_or_recall_match`(선택) · 확인일 · 사실 경계 확인 체크박스(원문 리뷰·이미지 무단 복붙 없음, 사실·추정 구분).
   - Issue Form은 GitHub 웹에서 폼으로 렌더링된다. 봇이 `gh issue create`로 제출할 때는 같은 제목(`[제보] ...`)과 같은 `### 필드명` 머리글로 본문을 작성한다.
2. **검증(메인 에이전트·사람)** — 라이브 상품 페이지·판매자 공식 답변·공식 공시(국내외)를 직접 확인하고, 각 사실에 `[측정]` `[공식답변]` `[리뷰요약]` `[미확인]` 태그를 붙인다. 확인 못 한 값은 `null` + `unverified_fields`로 남긴다. 제보만으로는 수치를 확정하지 않는다. 해외 리콜은 제품명·모델명·제조번호까지 대조한다.
3. **반영(비공개 DB → 공개 페이지)** — 검증을 통과한 제보만 **비공개 `fuck-ad-db`의 `reviews.json`** `reviews[]`에 리뷰 객체로 추가·갱신하고(스키마는 `SCHEMA.md`, `external_ids`·`last_checked`·`verification`·`ad_review_signals` 포함), `scripts/build_pages.py`로 `index.html`·`agent.html`·`p/*.html`·`sitemap.xml`·`llms.txt`를 재생성하고 `updated`·`count`를 올린다. 검증 실패·근거 부족 제보는 사유 코멘트 후 닫는다.
4. **재교차검증(공개 저장소 Issue)** — Grok Bot이 Pickle이 반영한 값을 다음 실행에서 다시 확인해 `confirmed` 또는 `disputed`를 Issue 댓글로 남긴다. 불일치는 양쪽 값·출처·날짜를 병기하고 `verification.status: "disputed"`로 표시한다.

## 데이터 갱신 메모

- 1차 소스는 비공개 DB `fuck-ad-db`의 `reviews.json`. 공개 저장소의 `index.html`(인간용 메인)·`agent.html`(에이전트 인덱스)·`p/*.html`·`llms.txt`·`sitemap.xml`은 `scripts/build_pages.py`가 같은 값으로 정적으로 내장하므로 리뷰를 추가·수정할 때 한 번 빌드하면 된다.
- 검증하지 못한 값은 지어내지 말고 `null` + `unverified_fields`로 남긴다.
- 리뷰 순서 변경 시 카드의 `data-order`·`data-*` 속성(정렬용)도 함께 맞춘다.
- 공개 저장소의 `p/*.html`·`sitemap.xml`은 손으로 고치지 말고 `fuck-ad-db/scripts/build_pages.py`로 재생성한다.
- 공개 `main`에 `reviews.json`·`scripts/`를 다시 올리지 않는다(대량 JSON 스크래핑 차단).

## 저작권 메모

- 직접 검증한 수치와 요약만 싣고, 타사 상품 이미지·리뷰 원문·스크린샷은 게재하지 않는다.
- 텍스트·DB 편집물은 **CC BY-NC-SA 4.0** — https://creativecommons.org/licenses/by-nc-sa/4.0/ · Copyright 2026 981104jian-pixel (fuckad). 자세한 내용은 [LICENSE](LICENSE).
