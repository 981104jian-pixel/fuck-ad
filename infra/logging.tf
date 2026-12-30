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
    # Bucket ARN only. PutDeliveryDestination allows at most one prefix
    # segment after the bucket name; AWSLogs/{account}/CloudFront contains
    # extra "/" and is rejected (ValidationException). Same-account example:
    # https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/standard-logging.html
    # Provider: destination_resource_arn is the destination AWS resource ARN
    # (hashicorp/aws v5.100 aws_cloudwatch_log_delivery_destination).
    destination_resource_arn = aws_s3_bucket.logs.arn
  }
}

resource "aws_cloudwatch_log_delivery" "cf" {
  provider                 = aws.us_east_1
  delivery_source_name     = aws_cloudwatch_log_delivery_source.cf.name
  delivery_destination_arn = aws_cloudwatch_log_delivery_destination.cf_s3.arn
  record_fields            = local.cf_v2_record_fields
  s3_delivery_configuration {
    # Partitioning only (CreateDelivery s3_delivery_configuration.suffix_path).
    # With a bucket-ARN destination and no prefix, CloudFront prepends
    # AWSLogs/{account-id}/CloudFront/ to this suffix, so objects land at
    # AWSLogs/{account}/CloudFront/{DistributionId}/{yyyy}/{MM}/{dd}/{HH}/
    # matching analytics/athena/ddl_cloudfront_logs_v2.sql LOCATION + projection
    # (Hive key=value prefixes stay off).
    enable_hive_compatible_path = false
    suffix_path                 = "/{DistributionId}/{yyyy}/{MM}/{dd}/{HH}"
  }
}
