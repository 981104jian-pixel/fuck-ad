locals {
  name = var.name_prefix

  use_custom_domain = var.domain_name != "" && var.hosted_zone_id != ""

  github_sub = "repo:${var.github_org_repo}:ref:refs/heads/${var.github_oidc_branch}"

  # Filled after CloudFront exists (see outputs / api.tf). Placeholder origins
  # are replaced by the distribution domain; custom domain added when set.
  extra_cors = local.use_custom_domain ? ["https://${var.domain_name}"] : []

  allowlist_keys = [
    "index.html",
    "agent.html",
    "llms.txt",
    "sitemap.xml",
    "robots.txt",
    "SCHEMA.md",
    "AGENTS.md",
    "LICENSE",
    ".nojekyll",
    "404.html",
  ]

  deny_keys = [
    "reviews.json",
    "scripts/",
    ".github/",
    "infra/",
  ]
}
