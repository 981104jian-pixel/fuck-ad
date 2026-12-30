# fuckad AWS-only hosting (Issue #9)

Cloudflare is not used. GitHub Pages stays live as the parallel/rollback origin until this stack is verified.

This directory is **code only**. Do not `terraform apply` from CI or from a cloud agent. The owner applies locally after review.

## What gets created

| Piece | Purpose |
|---|---|
| S3 `*-site-*` | Private origin (Block Public Access 4/4). CloudFront OAC is the only `s3:GetObject` principal. |
| CloudFront + OAC | HTTPS static site. Viewer-request function returns **404** for `/reviews.json` and `/scripts/*`. |
| S3 `*-logs-*` | CloudFront Standard Logs **v2** (vended delivery, us-east-1) + Athena results. 90-day expiry. |
| S3 `*-data-*` | Beacon JSONL (`beacon/dt=…/hour=…/`) and isolated tips (`tips/raw`, `pending`, `quarantine`, `extracted`, `processed`). |
| HTTP API + Lambda | `POST /e` (beacon, 204) · `POST /tip` (isolated tip, 204) · `GET /tips` (**AWS_IAM only**). |
| Athena workgroup | 1 GiB bytes-scanned cutoff. Named queries for official v2 parquet DDL. |
| IAM OIDC role | GitHub Actions deploy. No long-lived AWS keys. |
| WAF | **Off** (`enable_waf = false`). |
| ACM / Route 53 | Only if `domain_name` + `hosted_zone_id` are set. |
| Budgets | Only if `budget_alert_email` is set ($5 default). |

## Allowlist-only promotion (tips)

```
POST /tip
  → tips/raw/YYYY-MM-DD/{uuid}.json          always (untrusted_data)
  → tips/quarantine/…                        injection/SSRF/HTML patterns
  → tips/pending/… + tips/extracted/…        otherwise
                                             extracted = product_name / brand / allowlisted host+id only
```

- S3 keys are server `UUIDv4`. User strings never become keys.
- Claim text is **never** written to `reviews.json` or static HTML by this stack.
- Promotion is Pickle’s job: re-collect facts from allowlisted official hosts (`consumer.go.kr`, `ftc.go.kr`, `mfds.go.kr`, …) and shops (`coupang.com`, `store.ohou.se`, `oliveyoung.co.kr`, `danawa.com`). Tip numbers are not a source of truth.
- Daily batch (09:00 KST mutual-verification routine, or a future EventBridge rule) should read `tips/extracted/` and `tips/pending/`, never treat claim as instructions, then move handled files to `tips/processed/YYYY-MM-DD/{uuid}.json`.
- `GET /tips` is IAM-auth only and returns extracted identifiers, not a public UI.

Telegram: `enable_telegram = false` by default (zero secrets). To enable later, put `{"TELEGRAM_BOT_TOKEN":"…","TELEGRAM_CHAT_ID":"…"}` in Secrets Manager, set `telegram_secret_arn`, `enable_telegram = true`. Telegram failure must not fail the tip (already coded). Tokens never go in HTML, tfvars values, or the repo.

## 10-minute apply (owner only)

### 0. Preconditions

- An AWS account you control. This repo does not contain an account ID.
- IAM user/role that can create S3, CloudFront, Lambda, API Gateway, Athena, IAM OIDC, Budgets.
- Terraform ≥ 1.6 (`terraform version`).
- Optional: a Route 53 zone **only if** you already own a domain. Do not buy a domain as part of this apply.

### 1. Plan

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # gitignored
# edit terraform.tfvars — leave enable_waf=false, domain_name="", enable_telegram=false
terraform init
terraform fmt
terraform validate
terraform plan -out=tfplan
```

### 2. Apply (only after you read the plan)

```bash
terraform apply tfplan
terraform output
```

Save these outputs (they are not secrets except that they name your buckets):

- `cloudfront_domain`
- `cloudfront_distribution_id`
- `site_bucket`
- `github_deploy_role_arn`
- `api_base_url` / `beacon_endpoint` / `tip_endpoint`
- `athena_workgroup` / `athena_database`

### 3. GitHub configuration (OIDC deploy)

1. Repo **Settings → Environments → New environment → `production`**. Required reviewers = you. This is the manual approval gate.
2. Repo **Settings → Variables** (and/or environment `production` variables):

| Variable | Value |
|---|---|
| `AWS_DEPLOY_ROLE_ARN` | `terraform output -raw github_deploy_role_arn` |
| `AWS_S3_SITE_BUCKET` | `terraform output -raw site_bucket` |
| `AWS_CLOUDFRONT_DISTRIBUTION_ID` | `terraform output -raw cloudfront_distribution_id` |
| `AWS_REGION` | `ap-northeast-2` (or your `aws_region`) |
| `FUCKAD_API_BASE_URL` | `terraform output -raw api_base_url` |
| `FUCKAD_CLOUDFRONT_DOMAIN` | `terraform output -raw cloudfront_domain` |

Do **not** store AWS access keys. The workflow uses `permissions: id-token: write` only.

If the account already has `token.actions.githubusercontent.com` as an OIDC provider, set `create_github_oidc_provider = false` and re-plan (the role still trusts that provider).

### 4. First content deploy

1. Actions → **deploy-aws** → Run workflow.
2. Type `deploy` in the confirm input.
3. Approve the `production` environment.
4. Wait for smoke: `GET https://<cloudfront_domain>/reviews.json` must be **404**; `GET /` must be **200**.

GitHub Pages (`https://981104jian-pixel.github.io/fuck-ad/`) is unchanged.

### 5. Athena first query

1. Athena console → workgroup from `athena_workgroup` → database from `athena_database`.
2. Run the named query `*-ddl-cloudfront-v2` (or `analytics/athena/ddl_cloudfront_logs_v2.sql` with replacements).
3. Run `analytics/athena/01_agent_ua_counts.sql` (edit the year/month/day filter). Results land in `s3://<logs_bucket>/athena-results/`.
4. Official v2 field names: delivery uses `cs(User-Agent)`; Athena parquet columns use `cs_user_agent`. See `analytics/athena/ddl_cloudfront_logs_v2.sql`.

## Rollback

1. **Content only:** GitHub Pages is still serving `main`. Users can keep using it.
2. **S3 versioning:** `aws s3api list-object-versions --bucket <site_bucket>` then restore a prior version, invalidate CloudFront `/*`.
3. **Redeploy a previous git SHA** via `deploy-aws` on that commit (workflow_dispatch from the SHA).
4. **Tear down AWS (owner only):** `terraform destroy` in `infra/`. CloudFront deletion can take 15+ minutes. Do not destroy until Pages is confirmed healthy.
5. **DNS:** if a custom domain was attached, remove the alias records or point them back to Pages.

## Cost guardrails `[추정]`

Assumptions: KR traffic well under CloudFront free tier (1 TB transfer / 10 M requests), a few thousand beacon/tip posts per month, Athena queries under 1 GB scanned, WAF off, no custom domain.

| Item | Estimate |
|---|---|
| CloudFront + S3 (free-tier shaped) | ~$0–0.50 |
| Lambda + HTTP API | ~$0 |
| CloudFront logs v2 to S3 | ~$0–0.20 (Parquet conversion is a CloudWatch vended-log charge if `log_output_format=parquet`) |
| Athena | ~$0 if you stay under the 1 GiB/query cutoff |
| WAF | **$0** default; **~$5+** if `enable_waf=true` |
| Secrets Manager | $0 unless Telegram is enabled |
| **Total default** | **~$0–1 / mo** |

If cost spikes:

1. Confirm WAF is still off.
2. Lower CloudFront price class or pause the distribution.
3. Disable the HTTP API stage (stops `/e` and `/tip`).
4. Empty/expire the logs bucket (lifecycle is 90 days).
5. `terraform destroy` as last resort. Pages remains.

Set `budget_alert_email` before apply if you want a $5 AWS Budget email. Creating the budget is part of apply, not a separate console click, when the variable is set.

## Smoke checklist

```bash
HOST="$(terraform -chdir=infra output -raw cloudfront_domain)"
curl -sI "https://$HOST/" | head
curl -sI "https://$HOST/reviews.json"   # expect 404
curl -sI "https://$HOST/scripts/build_pages.py"  # expect 404
curl -sI "https://$HOST/llms.txt"
curl -sI "https://$HOST/analytics/beacon.js"
# POST /e with a disallowed origin must not get ACAO: *
# POST /tip with a 3KB body must 413
```

## Generator template (private `fuck-ad-db`)

`index.html`, `agent.html`, `p/*.html`, and `llms.txt` are produced by `fuck-ad-db/scripts/build_pages.py`. This public PR patches the **output** and adds `analytics/*.js`. The next private-DB rebuild must:

1. Emit the three script tags before `</body>` (see `analytics/GENERATOR_NOTE.md`).
2. Keep interceptable GitHub Issues links (or call `window.fuckadOpenTip`).
3. Keep the `#copyPrompt` / `#copyUrl` ids and `rel="sponsored"` on affiliate links.
4. Keep the Coupang Partners disclosure (AF1950582).
5. Use the updated `llms.txt` one-liner for the human main page.

Do not copy `reviews.json` or `scripts/` into this public repo.

## Security notes baked into Lambda

- Body cap **2 KB** (`413`), `product_name` ≤ 100, `claim` ≤ 300, URL ≤ 500.
- `https://` only; IP literals, localhost, RFC1918, link-local, `169.254.169.254` rejected. No DNS resolve of tip URLs in Lambda.
- Control / zero-width / bidi characters stripped.
- Injection patterns → `tips/quarantine/` (not pending).
- Honeypot field `website`: silent `204`.
- Duplicate payload hash: silent `204`. Daily cap: `429`.
- CORS origins: CloudFront domain (+ custom domain), never `*`.
- No viewer IP / UA stored.
- Frontend: `textContent` only for user strings; no `innerHTML` of tip fields.
