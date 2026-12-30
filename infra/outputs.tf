output "cloudfront_domain" {
  description = "CloudFront default domain. Site URL is https://<this>/"
  value       = aws_cloudfront_distribution.site.domain_name
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.site.id
}

output "site_bucket" {
  value = aws_s3_bucket.site.id
}

output "logs_bucket" {
  value = aws_s3_bucket.logs.id
}

output "data_bucket" {
  value = aws_s3_bucket.data.id
}

output "api_base_url" {
  description = "HTTP API base (no trailing slash). Beacon: POST {api_base_url}/e  Tip: POST {api_base_url}/tip"
  value       = aws_apigatewayv2_api.http.api_endpoint
}

output "beacon_endpoint" {
  value = "${aws_apigatewayv2_api.http.api_endpoint}/e"
}

output "tip_endpoint" {
  value = "${aws_apigatewayv2_api.http.api_endpoint}/tip"
}

output "athena_workgroup" {
  value = aws_athena_workgroup.fuckad.name
}

output "athena_database" {
  value = aws_athena_database.fuckad.name
}

output "github_deploy_role_arn" {
  description = "Set GitHub Actions variable AWS_DEPLOY_ROLE_ARN to this value."
  value       = aws_iam_role.gha_deploy.arn
}

output "custom_domain" {
  value = local.use_custom_domain ? var.domain_name : null
}

output "tips_s3_prefixes" {
  description = "Allowlist-only promotion paths. Raw tip text never goes to reviews.json."
  value = {
    raw        = "s3://${aws_s3_bucket.data.id}/tips/raw/"
    pending    = "s3://${aws_s3_bucket.data.id}/tips/pending/"
    quarantine = "s3://${aws_s3_bucket.data.id}/tips/quarantine/"
    extracted  = "s3://${aws_s3_bucket.data.id}/tips/extracted/"
    processed  = "s3://${aws_s3_bucket.data.id}/tips/processed/"
  }
}
