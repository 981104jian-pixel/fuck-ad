# CloudFront Standard Logs v2 via CloudWatch vended-log delivery (us-east-1).
# Official field names (hyphenated / W3C): date, time, x-edge-location, sc-bytes,
# c-ip, cs-method, cs(Host), cs-uri-stem, sc-status, cs(Referer), cs(User-Agent), ...
# Athena parquet columns use underscores: cs_host, cs_user_agent, ...
# See https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/standard-logs-reference.html
# and https://docs.aws.amazon.com/athena/latest/ug/create-cloudfront-table-partition-parquet.html

locals {
  cf_v2_record_fields = [
    "date",
    "time",
    "x-edge-location",
    "sc-bytes",
    "c-ip",
    "cs-method",
    "cs(Host)",
    "cs-uri-stem",
    "sc-status",
    "cs(Referer)",
    "cs(User-Agent)",
    "cs-uri-query",
    "cs(Cookie)",
    "x-edge-result-type",
    "x-edge-request-id",
    "x-host-header",
    "cs-protocol",
    "cs-bytes",
    "time-taken",
    "x-forwarded-for",
    "ssl-protocol",
    "ssl-cipher",
    "x-edge-response-result-type",
    "cs-protocol-version",
    "fle-status",
    "fle-encrypted-fields",
    "c-port",
    "time-to-first-byte",
    "x-edge-detailed-result-type",
    "sc-content-type",
    "sc-content-len",
    "sc-range-start",
    "sc-range-end",
  ]
}

resource "aws_cloudwatch_log_delivery_source" "cf" {
  provider     = aws.us_east_1
  name         = "${local.name}-cf-access-${random_id.suffix.hex}"
  log_type     = "ACCESS_LOGS"
  resource_arn = aws_cloudfront_distribution.site.arn
}

resource "aws_cloudwatch_log_delivery_destination" "cf_s3" {
  provider      = aws.us_east_1
  name          = "${local.name}-cf-s3-${random_id.suffix.hex}"
  output_format = var.log_output_format
  delivery_destination_configuration {
    destination_resource_arn = "${aws_s3_bucket.logs.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/CloudFront"
  }
}

resource "aws_cloudwatch_log_delivery" "cf" {
  provider                 = aws.us_east_1
  delivery_source_name     = aws_cloudwatch_log_delivery_source.cf.name
  delivery_destination_arn = aws_cloudwatch_log_delivery_destination.cf_s3.arn
  record_fields            = local.cf_v2_record_fields
  s3_delivery_configuration {
    # Keep path = AWSLogs/{account}/CloudFront/{DistributionId}/{yyyy}/{MM}/{dd}/{HH}/
    # to match the official Athena parquet partition-projection template
    # (not Hive key=value prefixes).
    enable_hive_compatible_path = false
    suffix_path                 = "/{DistributionId}/{yyyy}/{MM}/{dd}/{HH}"
  }
}
