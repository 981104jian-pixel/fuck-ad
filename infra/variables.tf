variable "aws_region" {
  type        = string
  description = "Primary region for S3, Lambda, API Gateway, Athena, Budgets."
  default     = "ap-northeast-2"
}

variable "name_prefix" {
  type        = string
  description = "Short prefix for resource names (S3 buckets append a random suffix)."
  default     = "fuckad"
}

variable "enable_waf" {
  type        = bool
  description = "Attach AWS WAF to CloudFront. Default off (WAF is ~$5+/mo [추정])."
  default     = false
}

variable "domain_name" {
  type        = string
  description = "Optional custom domain (e.g. fuckad.kr). Empty = CloudFront default domain only. Domain purchase is out of scope."
  default     = ""
}

variable "hosted_zone_id" {
  type        = string
  description = "Route 53 hosted zone ID. Used only when domain_name is set."
  default     = ""
}

variable "budget_alert_email" {
  type        = string
  description = "If set, create an AWS Budget ($5 default) with an email alarm. Empty = skip (owner must still watch costs)."
  default     = ""
}

variable "budget_limit_usd" {
  type        = string
  description = "Monthly AWS Budget limit in USD."
  default     = "5"
}

variable "github_org_repo" {
  type        = string
  description = "GitHub repository allowed to assume the OIDC deploy role (org/name)."
  default     = "981104jian-pixel/fuck-ad"
}

variable "github_oidc_branch" {
  type        = string
  description = "Git ref (branch) allowed to assume the OIDC deploy role."
  default     = "main"
}

variable "create_github_oidc_provider" {
  type        = bool
  description = "Create the GitHub OIDC provider. Set false if the account already has token.actions.githubusercontent.com."
  default     = true
}

variable "enable_telegram" {
  type        = bool
  description = "Lambda ENABLE_TELEGRAM. Default false: no Telegram secrets required."
  default     = false
}

variable "telegram_secret_arn" {
  type        = string
  description = "Secrets Manager ARN holding TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID JSON. Used only when enable_telegram=true. Do not put the secret value here."
  default     = ""
}

variable "tip_auto_create_issue" {
  type        = bool
  description = "Optional GitHub Issue auto-create from tips. Default off."
  default     = false
}

variable "tip_daily_cap" {
  type        = number
  description = "Max accepted tips per UTC day before 429."
  default     = 200
}

variable "api_throttle_rate" {
  type        = number
  description = "API Gateway default stage rate limit (req/s)."
  default     = 10
}

variable "api_throttle_burst" {
  type        = number
  description = "API Gateway default stage burst."
  default     = 20
}

variable "lambda_reserved_concurrency" {
  type        = number
  description = "Lambda reserved concurrency cap (DoS / cost)."
  default     = 5
}

variable "log_retention_days" {
  type        = number
  description = "S3 lifecycle expiration for CloudFront access logs and Athena results."
  default     = 90
}

variable "cloudfront_price_class" {
  type        = string
  description = "CloudFront price class. PriceClass_200 covers Asia (KR) without global PoPs."
  default     = "PriceClass_200"
}

variable "log_output_format" {
  type        = string
  description = "CloudFront standard logs v2 output format. parquet matches the official Athena DDL; json avoids Parquet conversion charges."
  default     = "parquet"
}

variable "athena_bytes_scanned_cutoff" {
  type        = number
  description = "Athena workgroup per-query bytes-scanned cutoff (cost guardrail). Default 1 GiB."
  default     = 1073741824
}
