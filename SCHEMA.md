# SCHEMA.md — fuckad 리뷰 스키마·검증 규칙

**fuckad** — 광고·체험단·택갈이 빼고 치명적 단점·실결제가·숨은 비용·해외 리콜만 박제하는 에이전트 친화 리뷰 DB.

fuckad의 1차 데이터 소스는 비공개 DB 저장소 `981104jian-pixel/fuck-ad-db`(PRIVATE)의 `reviews.json`(schema v1.3.0, UTF-8, 통화 KRW)이다. 원본 `reviews.json`과 빌드 스크립트 `scripts/build_pages.py`는 비공개 저장소에만 두고, 공개 저장소 `981104jian-pixel/fuck-ad`에는 배포 산출물(`index.html`·`p/*.html`·`sitemap.xml`·`llms.txt`)만 커밋한다(대량 JSON 스크래핑 차단). 이 문서는 필드 의미, 사실 경계 태그, upsert 키(`external_ids`)·신선도 정책(`ttl_policy`/`last_checked`)·상호 검증 상태(`verification`)·광고·체험단 의심 신호(`ad_review_signals`)·공식 지원 카테고리·휴먼 승인 경계(위푸님 확인 규칙)를 정의한다. 공개 `index.html`은 에이전트 전용 초고밀도 터미널 인덱스(고밀도 테이블·JSON-LD `ItemList`)이고, 각 `p/{id}.html`은 raw spec-sheet이며, 둘 다 같은 값을 정적으로 내장한다. 운용 절차(역할 분담·상호 검증 루프)는 [AGENTS.md](AGENTS.md)에 있다.

## 최상위 구조

| 필드 | 타입 | 설명 |
|---|---|---|
| `schema_version` | string | 스키마 버전 (현재 `1.3.0`) |
| `site` | string | 사이트 이름 (`fuckad`) |
| `tagline` | string | 사이트 부제 (한 줄 소개) |
| `language` | string | `ko` |
| `currency` | string | `KRW` |
| `updated` | string (YYYY-MM-DD) | 데이터 마지막 갱신일 |
| `disclosure` | string | 쿠팡 파트너스 대가성 고지 문구 (모든 리뷰 페이지 상단 고지와 동일) |
| `partners_id` | string | 쿠팡 파트너스 ID (`AF1950582`) |
| `default_affiliate_link` | string \| null | (선택) 쿠팡 파트너스 공통 폴백 링크 (`https://link.coupang.com/a/jTrsa4FDy0`, AF1950582). 개별 상품 링크가 없는 리뷰(`affiliate_link_placeholder`가 `null`이거나 대기 중)를 위한 실시간 가격·대체품 확인용 링크이며 특정 상품 직링크가 아니다. UI는 폴백 링크임을 명시해 표기한다 |
| `affiliate_disclosure` | string \| null | (선택) `default_affiliate_link`의 성격과 대가성 고지 문구 |
| `count` | integer | `reviews` 배열 길이 |
| `ttl_policy` | object | 필드 그룹별 신선도 TTL(일). `{"price_and_fees": {"ttl_days": 3}, "rating_and_cons": {"ttl_days": 30}, "oem_and_recall": {"ttl_days": 90}}` |
| `reviews` | object[] | 리뷰 객체 배열 |

## 리뷰 객체 필드

모든 리뷰는 아래 키를 빠짐없이 같은 이름으로 가진다. 값이 없으면 `null`(숫자·문자열) 또는 `[]`(배열)로 둔다.

| 필드 | 타입 | 단위/형식 | 설명 |
|---|---|---|---|
| `id` | string | kebab-case | 고유 슬러그 (URL·에이전트 참조용) |
| `category` | string | | 분류 (공식 지원: `가구·수납`, `주방·수납`, `생활·위생`, `다이어트·건강식품`, `의류·패션`, `화장품·뷰티`, `식당·맛집` — 아래 '공식 지원 카테고리' 참조) |
| `market` | string (enum) | `KR` \| `US` \| `JP` \| `EU` \| `GLOBAL` | 검증 기준 시장. 국내 제품·국내 채널 검증은 `KR`. 해외 제품·글로벌 교차 검증은 해당 시장 코드 |
| `verdict_group` | string | | 필터용 결론 그룹: `추천` / `조건부 추천` / `주의` / `탈락` |
| `product_name` | string | | 제품명 (검증한 옵션명 포함) |
| `brand` | string | | 브랜드 |
| `external_ids` | object | `{danawa_pcode, ohou_goods_id, coupang_product_id, model_number, ean_or_sku, asin}` — 각 값은 string \| null | 플랫폼 간 중복 판별·upsert 키. 다른 플랫폼 URL로 들어와도 식별자 하나라도 일치하면 같은 리뷰로 병합한다 |
| `source_platform` | string | | 검증에 쓴 판매 채널과 교차 확인 경로 |
| `source_url` | string \| null | URL | 원문 상품 페이지 URL (비제휴 원문 링크) |
| `verified_date` | string | YYYY-MM-DD | 검증일 |
| `last_checked` | object | `{price_and_fees, rating_and_cons, oem_and_recall}` → YYYY-MM-DD \| null | 필드 그룹별 마지막 확인일. `null`이면 그 그룹은 아직 한 번도 확인하지 않은 것 |
| `verification` | object | `{status, last_verified_by, cross_check_needed}` | 상호 검증 상태 (아래 `verification` 규칙) |
| `verdict` | string | | 표시용 결론 한 줄 |
| `listed_price_krw` | integer \| null | 원 | 리스트에 노출된 대표가 |
| `listed_coupon_price_krw` | integer \| null | 원 | 대표가에 쿠폰을 적용한 가격 (확인된 경우) |
| `actual_option_price_krw` | integer \| null | 원 | 실제로 선택해야 하는 옵션의 가격 |
| `actual_option_coupon_price_krw` | integer \| null | 원 | 실제 옵션가에 쿠폰을 적용한 가격 |
| `shipping_fee_krw` | integer \| null | 원 | 상품가 외 별도 배송비 (착불 포함) |
| `actual_total_krw` | integer \| null | 원 | 실결제 총액 = 옵션가(쿠폰가) + 별도 배송비 |
| `return_fee_krw` | integer \| null | 원 | 단순변심 반품비 |
| `exchange_fee_krw` | integer \| null | 원 | 교환비 |
| `material_grade` | string \| null | | 소재 등급·소재·인증 요약 |
| `delivery_type` | string \| null | | 배송 방식 (예: 업체직접배송 착불, 오프라인 매대 구매) |
| `eta_note` | string \| null | | 제작·배송 기간과 도착 예정 메모 |
| `rating` | number \| null | 5점 만점 | 원 채널 평균 평점 |
| `review_count` | integer \| null | 건 | 원 채널 리뷰 수 |
| `low_star_count` | integer \| null | 건 | 1~2점(저점) 리뷰 수 |
| `rating_distribution` | object \| null | `{"5":n,"4":n,"3":n,"2":n,"1":n}` | 별점 분포 |
| `bait_patterns` | string[] | | 대표가·옵션가·배송비 등 미끼 패턴 |
| `fatal_cons` | string[] | | 치명 단점 (구매를 막거나 비용이 큰 것) |
| `minor_cons` | string[] | | 사소한 단점 |
| `who_should_skip` | string[] | | 비추천 대상 (기록된 사실에서 파생한 편집 요약) |
| `who_should_buy` | string[] | | 추천 대상 (기록된 사실에서 파생한 편집 요약) |
| `pre_check_on_arrival` | string[] | | 수령 직후 점검 항목 |
| `best_alternative` | object[] | `{name, price_note, url, note}` | 대안 — `url`·`note`는 없으면 `null` |
| `comparison_note` | string \| null | | 교차 채널 가격 비교 메모 |
| `safety_note` | string \| null | | 안전·회수 관련 공식 사실 메모 |
| `oem_or_recall_match` | string \| null | | 해외 동일 OEM 모델·가격·리콜(CPSC·EU Safety Gate·일본 소비자청 등) 교차 검증 결과. 검증하지 않았으면 `null`, 부분 확인이면 확인된 공식 사실과 "해외 리콜/OEM 교차 검증은 미확인"을 함께 적는다 |
| `evidence_basis` | string | | 검증 근거 출처 요약 |
| `unverified_fields` | string[] | | 검증하지 못한 항목 (추정 금지) |
| `fact_tags` | object | 필드 그룹 → 태그 | 사실 경계 태그 매핑 (예: `"price_and_fees": "[측정]"`) |
| `ad_review_signals` | object | `{level, sample_size, sampled_at, sources, sponsored_ratio, burst_detected, polarization_note, template_similarity_note, caveat}` | (v1.3.0) 광고·체험단 의심 신호. 관측된 샘플 신호 수준만 기록하며 "조작 확정" 같은 단정은 금지. 미측정 시 `{level: "unverified", sample_size: null, sampled_at: null, sources: [], caveat: "관측된 샘플 신호 기준이며, 리뷰 조작 여부를 단정하지 않습니다."}` 기본값 (아래 `ad_review_signals` 규칙 참조) |
| `affiliate_link_placeholder` | string \| null | | 제휴 링크. 확인된 실제 쿠팡 파트너스 상품 링크가 있으면 그 URL, 확인된 개별 상품 링크가 없으면 `null`. `null`이라도 `external_ids.coupang_product_id`가 있는 리뷰는 UI에서 최상위 `default_affiliate_link`로 폴백하고 폴백 링크임을 표시한다. 파트너스 대상이 아닌 리뷰도 `null`(UI: 제휴 링크 없음) |
| `ad_observation` | object \| null (선택) | `{platform, country, active_status, search_type, keyword, result_display, observed_at, url, note}` | Meta 광고 라이브러리 공개 조회 실측치(선택 필드, 2026-12-31 추가). 고광고 제품 배치에서만 채운다. 미관측 리뷰는 이 키가 없거나 `null`. 광고비·지출액은 기록하지 않고 화면 표기의 활성 광고 수·관측일·검색 URL만 남긴다 (아래 `ad_observation` 규칙 참조) |

### `market` 허용 값
| 값 | 의미 |
|---|---|
| `KR` | 한국 시장 (국내 판매 채널·국내 공시 기준 검증) |
| `US` | 미국 시장 (Amazon·Reddit·CPSC 등) |
| `JP` | 일본 시장 (일본 소비자청·LDK·mybest 등) |
| `EU` | 유럽연합 시장 (EU Safety Gate 등) |
| `GLOBAL` | 특정 시장에 속하지 않는 글로벌·다국가 교차 검증 |

### `oem_or_recall_match` 규칙
- 해외 동일 OEM 모델, 해외 가격, 해외 리콜 여부를 **공식 출처로 확인했을 때만** 사실을 적는다. 추정·유사 모델 짐작으로 채우지 않는다.
- 아직 해외 교차 검증을 하지 않았으면 `null`로 두고, UI에서는 `미확인`으로 표시한다. (`fact_tags.oem_or_recall_match`는 `[미확인]`)
- 부분 확인(예: 국내 식약처 회수 공시만 확인)이면 확인된 사실과 `해외 리콜/OEM 교차 검증은 미확인` 문구를 함께 적고, `fact_tags.oem_or_recall_match`는 `[공식답변]`으로 둔다.
- 해외 리콜은 반드시 제품명·모델명·제조번호까지 대조한다. 다른 제품·다른 라인의 리콜을 혼동하지 않는다.

### 공식 지원 카테고리 (`category`)
| 카테고리 | 대표 리뷰 소스 | 비고 |
|---|---|---|
| `가구·수납` | 오늘의집·쿠팡·다나와 | 기존 |
| `주방·수납` | 오늘의집·쿠팡·다나와 | 기존 |
| `생활·위생` | CU 매대·글로우픽·식약처 공시 | 기존 |
| `다이어트·건강식품` | 쿠팡·lowchart·올리브영 | 기존 |
| `의류·패션` | 소비자원·공정위 적발 건, 패션 플랫폼(더블유컨셉·무신사·에이블리·지그재그) | v1.2.0~1.3.0 추가 |
| `화장품·뷰티` | **올리브영 · 화해 · 글로우픽** · 식약처 행정처분 공개 | v1.3.0 확장 · 식약처 화장품 행정처분 1차 배치 4건(2026-12-30) |
| `식당·맛집` | **네이버 지도 · 카카오맵 · 캐치테이블** | v1.3.0 확장 |

- `index.html`의 분류 필터 칩은 현재 수록된 카테고리만 동적으로 출력한다. 수록이 없어도 위 공식 지원 카테고리는 새 리뷰 추가 시 그대로 쓸 수 있다.
- `ad_review_signals.sources`에 쓰는 알려진 출처 식별자: `oliveyoung`, `hwahae`, `glowpick`, `naver_map`, `kakaomap`, `catchtable`, `ohou`, `coupang`, `danawa`, `musinsa`, `ably`, `zigzag`, `wconcept`, `coupang_partners`.

### `ad_review_signals` 규칙 (v1.3.0 — 광고·체험단 의심 신호)
대표 플랫폼 공개 리뷰를 샘플링해 **관측된 신호의 수준**만 기록한다. 리뷰 조작·대가성 여부를 단정하지 않는다.

| 키 | 타입 | 설명 |
|---|---|---|
| `level` | enum: `low` \| `medium` \| `high` \| `unverified` | 관측된 의심 신호 수준. **`"조작 확정"`·`"사기"` 같은 단정 표현 금지** |
| `sample_size` | integer \| null | 샘플한 리뷰 건수 |
| `sampled_at` | string(YYYY-MM-DD) \| null | 샘플링한 날짜 |
| `sources` | string[] | 샘플 출처 식별자 (예: `["oliveyoung", "hwahae", "glowpick", "naver_map", "kakaomap", "catchtable", "ohou", "coupang"]`) |
| `sponsored_ratio` | number(0~1) \| null | `"제공받아 작성"`, `"체험단"`, `"협찬"`, `"원고료"` 등 대가성 명시 리뷰 비율 |
| `burst_detected` | boolean \| null | 출시·행사 직후 짧은 기간에 5점 리뷰가 급증했는지 |
| `polarization_note` | string \| null | 5점 몰빵 vs 1~2점 구체 불만의 양극화 비교 메모 |
| `template_similarity_note` | string \| null | 복붙·AI식 문체 반복, 단점 0% 비율 등 반복 패턴 메모 |
| `caveat` | string | 기본값 `"관측된 샘플 신호 기준이며, 리뷰 조작 여부를 단정하지 않습니다."` |

- **미측정 기본값**: `{"level": "unverified", "sample_size": null, "sampled_at": null, "sources": [], "sponsored_ratio": null, "burst_detected": null, "polarization_note": null, "template_similarity_note": null, "caveat": "관측된 샘플 신호 기준이며, 리뷰 조작 여부를 단정하지 않습니다."}` — 현재 수록 15건(기본 4건·구스다운 7종·화장품 행정처분 4건)은 미측정 상태이므로 이 기본값을 채운다. **추측 값으로 채우지 않는다.**
- `level`이 `unverified`가 아니면 `sample_size`·`sampled_at`·`sources`를 반드시 함께 기록한다(샘플 없는 신호 등급 금지).
- 5가지 관측 신호: ① 대가성 표기 비율(`sponsored_ratio`) ② 짧은 기간 몰림(`burst_detected`) ③ 5점 몰빵 vs 1~2점 구체 불만 양극화(`polarization_note`) ④ 문체 반복·단점 0% 비율(`template_similarity_note`) ⑤ 샘플 규모·출처(`sample_size`·`sampled_at`·`sources`).
- 법적 안전선: `"조작 확정"`, `"사기"` 등 명예훼손 위험 단정 표현은 쓰지 않는다. 공개 리뷰 원문을 그대로 복사하지 않고 집계·요약만 적는다.
- 공개 페이지 표기: `p/{id}.html`의 `ad_review_signals` 키-값 블록과 `index.html` 테이블의 `AD_SIG` 열(`low`·`medium`·`high`·`unverified`), JSON-LD `additionalProperty.ad_review_signals`에 같은 값이 들어간다.

### `ad_observation` 규칙 (선택 필드 — Meta 광고 라이브러리 활성 광고 실측)
`sources.json`의 `ad_library_sources`(`meta_ad_library`, `facebook.com/ads/library`, 국가 `KR`, 비로그인 공개 조회)만 근거로 쓴다. **허용 출처는 Meta 광고 라이브러리 공개 조회 화면뿐이다.**

| 키 | 타입 | 설명 |
|---|---|---|
| `platform` | string | `"meta_ad_library"` 고정 |
| `country` | string | `"KR"` 고정 |
| `active_status` | string | `"active"` 고정 (활성 광고만) |
| `search_type` | enum | `keyword_unordered` \| `keyword_exact_phrase` \| `page` |
| `keyword` | string | 검색창에 넣은 값(브랜드·제품명 원문) |
| `result_display` | string | 화면에 표시된 결과 수 표기를 **그대로** 적는다(예: `"결과 ~86개"`). 추정·환산 금지 |
| `observed_at` | string(YYYY-MM-DD) | 관측일 |
| `url` | string(https) | 실제로 연 Meta 광고 라이브러리 검색 URL (`facebook.com/ads/library` 경로만) |
| `note` | string \| null | 수치의 한계 메모(키워드 검색이라 브랜드·제3자 언급이 포함됨, 광고비가 아님 등) |

- **금지**: 지출액·광고비 추정, 화면에 없는 정확한 개수 창작, 다른 국가·비활성 광고 수, "조작 확정" 같은 단정.
- 키워드 검색(`keyword_unordered`) 결과는 브랜드 자체 광고와 제3자·크리에이터 광고가 섞이므로 "**키워드 일치 활성 광고 수**"로만 표기한다. 브랜드 페이지(`page`) 단위로 측정했으면 `search_type: "page"`로 남긴다.
- 판정 그룹: 공식 기관(공정위·식약처·소비자원 등) 제재가 확인되면 그 범위를 명시해 `탈락` 또는 `주의`로 적고, 제재가 없으면 관측치만 담아 `주의`로 둔다. 광고 수가 많다는 이유만으로 `"사기"`·`"뒷광고"`로 단정하지 않는다.
- 검증: `validate_db.py`가 `ad_observation`이 있으면 `platform`·`country`·`active_status`·`search_type`·`result_display`·`observed_at`·`url`(facebook.com/ads/library, https)을 검사한다.

### `external_ids` 규칙 (upsert·중복 병합 키)
- 같은 상품이 오늘의집·다나와·쿠팡·아마존 등 여러 URL로 제보되어도 `external_ids`의 식별자(또는 `id`)가 하나라도 일치하면 **새 리뷰를 만들지 말고 기존 리뷰를 갱신(upsert)**한다. `source_url`은 중복 판별 기준이 아니다.
- 모든 값은 문자열(string) \| null이다. URL·페이지에서 직접 확인하지 못한 식별자는 `null`로 두고 추정으로 채우지 않는다.
- 새 리뷰를 추가하기 전에 `external_ids`·`product_name`·`brand`로 기존 항목과 대조한다.

### `ttl_policy` · `last_checked` (신선도·stale 규칙)
최상위 `ttl_policy`가 필드 그룹별 TTL(일)을 정의하고, 각 리뷰의 `last_checked`가 그룹별 마지막 확인일을 기록한다.

| 그룹 | `ttl_days` | 대상 필드 |
|---|---|---|
| `price_and_fees` | `3` | `listed_price_krw`, `listed_coupon_price_krw`, `actual_option_price_krw`, `actual_option_coupon_price_krw`, `shipping_fee_krw`, `actual_total_krw`, `return_fee_krw`, `exchange_fee_krw`, `delivery_type`, `eta_note`, `bait_patterns` |
| `rating_and_cons` | `30` | `rating`, `review_count`, `low_star_count`, `rating_distribution`, `fatal_cons`, `minor_cons` |
| `oem_and_recall` | `90` | `oem_or_recall_match`, `safety_note` |

- **stale 판정**: 오늘 날짜 − `last_checked[그룹]` > `ttl_policy[그룹].ttl_days` 이면 stale. `last_checked[그룹]`이 `null`이면 미확인(stale과 동일하게 취급)이다.
- stale 그룹이 하나라도 있으면 `verification.status`를 `needs_recheck`로 내리고 `verification.cross_check_needed`에 해당 그룹(예: `price_and_fees_stale`)을 적는다.
- 확인 후에는 `last_checked[그룹]`을 확인일(YYYY-MM-DD)로 갱신한다. 새로 확인한 값은 같은 날짜에 `verified_date`도 갱신한다.

### `verification` 규칙 (상호 검증 상태)
| 필드 | 타입 | 허용 값 |
|---|---|---|
| `status` | enum | `verified` \| `needs_recheck` \| `disputed` \| `pending_grok_global` |
| `last_verified_by` | enum | `pickle` \| `grok` \| `user` |
| `cross_check_needed` | string[] | 아직 열려 있는 교차 검증 항목 (예: `["global_oem_recall", "coupang_live_price"]`) |

- **`verified`** — 등록된 그룹이 모두 TTL 내이고 열린 이의가 없는 상태.
- **`needs_recheck`** — TTL이 지났거나 라이브 재확인이 필요한 상태.
- **`disputed`** — Pickle과 Grok Bot(또는 제보자)의 값·해석이 충돌한 상태. 양쪽 값·출처·날짜를 병기한다.
- **`pending_grok_global`** — 국내(KR) 라이브 검증은 끝났고 해외 OEM·리콜 교차 검증(Grok Bot)을 기다리는 상태.
- `cross_check_needed`는 소문자 snake_case 식별자의 배열이다. 알려진 식별자: `global_oem_recall`, `coupang_live_price`, `danawa_price`, `rating_recount`. 해소되면 배열에서 제거한다.
- 값이 충돌할 때 기존 값을 조용히 덮어쓰지 않는다. 기존 값과 새 값을 각각 출처·날짜와 함께 기록하고 `status`를 `disputed`로 둔다.
- 위키·이슈에서 확인된 사실만으로 `verified`로 올리지 않는다. 라이브 페이지·공식 공시 재확인 후에만 `verified`가 된다.

### 위푸님 확인 규칙 (3단계 Human Approval Boundary)
에이전트(Pickle·Grok Bot)가 fuckad를 갱신할 때 지키는 승인 경계.

| 단계 | 무엇 | 처리 |
|---|---|---|
| **자율 진행** | 공개 정보 검증 · 기존 항목의 가격·리뷰·리콜 갱신 · 중복 Issue 병합 및 댓글 검증 · stale 항목 재확인 · 비공개 `reviews.json` 갱신 → `scripts/build_pages.py` 빌드 → 공개 `index.html` / `p/*.html` / `llms.txt` 동기화 및 push | 묻지 않고 진행. 결과만 요약 |
| **사후 요약 보고** | 새 상품 신규 추가 완료(특히 치명적 단점·회수/리콜 발견 시) · 상호 검증 불일치(`disputed`) 발생 | 진행 후 1~2줄로 보고 |
| **위푸님 사전 확인 필수** | ① X(트위터) 등 위푸님 계정으로 외부 공개 게시·스레드 발행 ② 법적·명예훼손 위험이 큰 단정 표현(예: "조작 확정", "사기") ③ 쿠팡파트너스 대가성 문구·약관·계정 설정 변경 ④ 기존 리뷰 삭제·브랜드명/도메인 변경 | 확인 전에는 하지 않는다 |

### null 규칙
- `null`은 "0원", "무료", "없음"이 아니라 **"미확인 또는 해당 없음"**이다.
- 실제로 0원이면 반드시 `0`으로 기록한다. 기록이 없으면 `null`로 둔다.
- 어떤 경우에도 추정값이나 다른 상품의 수치로 `null`을 채우지 않는다.

## 사실 경계 태그
`fact_tags`와 본문 표기에 쓰는 태그. 새 사실을 만들지 않기 위한 표시다.

| 태그 | 의미 | 예 |
|---|---|---|
| `[측정]` | 검증일에 라이브 페이지·매대에서 직접 확인한 값 | 대표가·옵션가·배송비·평점 분포 |
| `[공식답변]` | 판매자·제조사·정부기관의 공식 답변/공시 | E1 등급 Q&A 답변, 식약처 공시, CPSC/EU Safety Gate 공시 |
| `[리뷰요약]` | 실제 구매 후기(원문·미러)를 요약한 내용 | 흔들림·기스·흡수력 지적 |
| `[미확인]` | 검증하지 못한 항목 | 타임아웃된 라이브 결제가, 해외 리콜/OEM 미교차 검증 |

## 편집 원칙 — 판정 기준 (2026-12-31 확정)
- **광고 자체는 죄가 아니다.** 애플 등 좋은 제품이 정직하게 광고하는 것은 문제 삼지 않는다. fuckad가 잡는 대상은 광고의 유무·양이 아니라 **광고·이름·이미지·가격 표기 vs 실제 스펙·품질·안전성·거래조건의 괴리(기만·장난질)**다.
- `ad_observation`(Meta 광고 라이브러리 활성 광고 수)·TVCM·앰배서더·YouTube 협찬 편수는 **참고 정보**일 뿐이며, 그것만으로 `주의`나 `탈락` 판정 사유가 되지 않는다. 마케팅 관측치는 `minor_cons`·`comparison_note` 등에 "참고(판정 근거 아님)"으로 표시한다.
- **`탈락`** — 공식 제재·리콜·거짓 표기·법 위반이 확인된 건
- **`주의`** — 불법·리콜은 아니지만, 소비자가 반드시 알고 사야 하는 스펙·가격·조건 갭이 있는 건
- **`통과`** — 기만·중대 함정이 없는 합리적 제품. DB의 `verdict_group`에는 `추천` 또는 `조건부 추천`으로 기록한다.

## 판정 그룹 (`verdict_group`)
- **추천** (`통과`) — 확인된 치명 단점이 용도·가격 대비 감수 가능한 수준
- **조건부 추천** (`통과`) — 특정 조건(옵션·총액 수용, 수령 점검 가능 등)에서만 구매 권장
- **주의** — 불법·리콜은 아니지만 소비자가 반드시 알고 사야 하는 스펙·가격·조건 갭(표기와 실제의 괴리·거래조건 함정)이 있는 경우, 또는 식약처 행정처분(광고업무정지) 등 공식 제재 이력이 있어 구매 전 확인이 필요한 경우(예: 식약처 화장품 행정처분 1차 배치)
- **탈락** — 공식 제재·리콜·거짓 표기·법 위반이 확인된 경우, 또는 핵심 요구 조건을 못 채우거나 치명 단점이 큰 경우(반복 처분 이력이 있는 법인의 광고 위반 품목 포함)

## 해외 정보 수집 소스 (제보·검증용)
- 커뮤니티·후기: Reddit, Amazon 리뷰, 글로벌 X, 국내 커뮤니티(뽐뿌·클리앙·카페·블로그)
- 공식 리콜·안전: CPSC(미국), EU Safety Gate, 일본 소비자청
- 비교·실측 매체: LDK, mybest, RTINGS, Wirecutter
- 위 소스에서 확인한 내용도 다른 사실과 같은 기준(검증일·출처·태그)으로 기록한다. 제보만으로는 확정하지 않는다.

## 검증 규칙 (기여·갱신 시)
1. 모든 가격·옵션 수치는 검증일에 라이브 페이지에서 직접 확인하고, 확인 경로와 날짜를 `evidence_basis`에 적는다.
2. 대표가와 실제 옵션가가 다르면 둘 다 기록한다. `actual_total_krw`는 옵션가(쿠폰가) + 별도 배송비로 계산하고 계산식을 남긴다.
3. 후기에서 온 내용은 `[리뷰요약]`으로만 적고, 원문 문구를 그대로 복사하지 않는다(요약·해석만).
4. 타사 상품 이미지, 리뷰 문구, 크롤링 스크린샷을 저장하거나 게시하지 않는다.
5. 공식 회수·안전 정보는 제품명과 제조번호까지 대조해 다른 제품과 혼동하지 않는다.
6. 확인하지 못한 필드는 `null`로 두고 `unverified_fields`에 적는다. `[미확인]` 태그를 붙인다.
7. 제휴 링크를 지어내지 않는다. 확인된 실제 쿠팡 파트너스 링크만 `affiliate_link_placeholder`와 공개 페이지(`index.html`·`p/*.html`)에 넣는다(현재 개별 직링크: 가구레시피 `https://link.coupang.com/a/jTp0flakp2`). 확인된 개별 상품 링크가 없으면 `affiliate_link_placeholder`는 `null`로 둔다(미확인 자리표시자는 live 데이터에서 쓰지 않는다). 이때 UI는 최상위 `default_affiliate_link`(공통 폴백 링크)로 연결하되 상품 직링크가 아닌 폴백·검색 링크임을 명시하고, 파트너스 대상이 아닌 리뷰는 제휴 링크 없음으로 표기한다.
8. 대가성 고지 문구를 모든 리뷰 페이지 상단에 고정한다: `이 포스팅은 쿠팡 파트너스 활동의 일환으로, 이에 따른 일정액의 수수료를 제공받습니다.`
9. `who_should_skip`·`who_should_buy`·`pre_check_on_arrival`은 기록된 사실에서 파생한 편집 요약이며 새 사실을 만들지 않는다.
10. 리뷰를 추가·수정하면 `updated`와 `count`를 갱신하고, `scripts/build_pages.py --site ../fuck-ad`로 `p/*.html`·`sitemap.xml`을 재생성한 뒤 공개 `index.html` 내장 카드·JSON-LD·`llms.txt`도 같은 값으로 맞춘다.
11. 외부에서 들어온 제보(GitHub Issue)는 검증 전에는 데이터로 쓰지 않는다. Issue → 검증 → `reviews.json` 반영 순서를 지킨다.
12. 해외 정보는 `market`과 `oem_or_recall_match`에 반영하고, 확인하지 못한 해외 항목은 `null` + `미확인`으로 남긴다. 해외 소스에서 확인한 사실도 `evidence_basis`에 출처와 날짜를 적는다.
13. 외부 URL로 들어온 제보가 기존 항목과 `external_ids`·`product_name`·`brand`에서 일치하면 새 리뷰를 추가하지 말고 기존 리뷰를 upsert한다.
14. 값이 충돌하면 기존 값을 조용히 덮어쓰지 말고 양쪽 값·출처·날짜를 병기하고 `verification.status`를 `disputed`로 둔다.
15. TTL이 지난 그룹은 `needs_recheck`로 내리고, 라이브 재확인 후 `last_checked`·`verified_date`를 갱신한다.
16. 모든 갱신은 위푸님 확인 규칙(3단계)을 따른다. 사전 확인 필수 항목은 확인 전 실행하지 않는다.
17. 운용 절차·역할 분담·Grok Bot 루틴 프롬프트는 [AGENTS.md](AGENTS.md)를 따른다.
18. 광고·체험단 의심 신호(`ad_review_signals`)는 관측 샘플의 `sample_size`·`sampled_at`·`sources`와 함께만 기록하고, `level`은 `low`/`medium`/`high`/`unverified`만 쓴다. 미측정이면 기본값(`unverified`)을 그대로 두며 추정으로 채우지 않는다. "조작 확정"·"사기" 같은 단정 표현은 금지한다.
19. 판정은 광고의 유무·양이 아니라 표기(광고·이름·이미지·가격)와 실제 스펙·품질·안전성·거래조건의 괴리, 또는 공식 제재·리콜로만 한다. TVCM·앰배서더·YouTube 협찬 편수·활성 광고 수는 참고 정보로만 기록하고 `주의`·`탈락` 판정 사유로 쓰지 않는다.
