# Private generator hook (fuck-ad-db `scripts/build_pages.py`)

Public pages in this repo are **build output**. After this PR, every generated HTML file must include (relative path adjusted for `/` vs `/p/`):

```html
<script src="analytics/endpoints.js"></script>
<script src="analytics/beacon.js"></script>
<script src="analytics/tip.js"></script>
```

From `p/*.html` use `../analytics/…`.

Required stable hooks (do not rename):

- `#copyPrompt` — prompt copy (`prompt_copy`)
- `#copyUrl` — llms.txt copy (`llms_copy`)
- `a[rel~="sponsored"]` — Coupang Partners click (`affiliate_click`)
- `#idx tbody tr[data-id]` — agent table navigation (`agent_link_click`)
- links to `github.com/981104jian-pixel/fuck-ad/issues` — open in-page tip modal

`llms.txt` human-main one-liner should read:

> 인간용 메인 페이지: [index.html](index.html) (움직이는 에이전트 샘플 액션 + 원클릭 연결) · 에이전트용 초고밀도 터미널 인덱스: [agent.html](agent.html) (전체 표) …

Keep the Coupang Partners disclosure (AF1950582). Never emit `reviews.json` or `scripts/` into the public site.
