# AWS WAF is OPTIONAL and default-off. Enabling it is a cost decision
# (~$5/mo webACL + $1/mo per rule [추정]) — only after traffic exists
# and the owner approves.

resource "aws_wafv2_web_acl" "cf" {
  count    = var.enable_waf ? 1 : 0
  provider = aws.us_east_1
  name     = "${local.name}-cf-${random_id.suffix.hex}"
  scope    = "CLOUDFRONT"

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = false
    metric_name                = "${local.name}cf"
    sampled_requests_enabled   = false
  }

  rule {
    name     = "AWSManagedCommon"
    priority = 1
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "common"
      sampled_requests_enabled   = false
    }
  }
}
