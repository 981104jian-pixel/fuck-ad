data "archive_file" "api" {
  type        = "zip"
  source_dir  = "${path.module}/lambda"
  output_path = "${path.module}/build/api.zip"
  excludes    = ["tests", "tests/*", "__pycache__", "**/__pycache__", "*.pyc"]
}

resource "aws_iam_role" "lambda_api" {
  name = "${local.name}-lambda-api-${random_id.suffix.hex}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "lambda_api" {
  name = "data-bucket-and-logs"
  role = aws_iam_role.lambda_api.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Sid      = "S3DataWrite"
          Effect   = "Allow"
          Action   = ["s3:PutObject", "s3:GetObject", "s3:HeadObject", "s3:ListBucket"]
          Resource = [aws_s3_bucket.data.arn, "${aws_s3_bucket.data.arn}/*"]
        },
        {
          Sid      = "Logs"
          Effect   = "Allow"
          Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
          Resource = "arn:${data.aws_partition.current.partition}:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.name}-api-*"
        }
      ],
      var.enable_telegram && var.telegram_secret_arn != "" ? [
        {
          Sid      = "TelegramSecretRead"
          Effect   = "Allow"
          Action   = ["secretsmanager:GetSecretValue"]
          Resource = [var.telegram_secret_arn]
        }
      ] : []
    )
  })
}

resource "aws_cloudwatch_log_group" "lambda_api" {
  name              = "/aws/lambda/${local.name}-api-${random_id.suffix.hex}"
  retention_in_days = 14
}

resource "aws_lambda_function" "api" {
  function_name                  = "${local.name}-api-${random_id.suffix.hex}"
  role                           = aws_iam_role.lambda_api.arn
  handler                        = "handler.lambda_handler"
  runtime                        = "python3.12"
  filename                       = data.archive_file.api.output_path
  source_code_hash               = data.archive_file.api.output_base64sha256
  timeout                        = 10
  memory_size                    = 128
  reserved_concurrent_executions = var.lambda_reserved_concurrency
  architectures                  = ["arm64"]
  depends_on                     = [aws_cloudwatch_log_group.lambda_api]

  environment {
    variables = {
      DATA_BUCKET           = aws_s3_bucket.data.id
      ENABLE_TELEGRAM       = var.enable_telegram ? "true" : "false"
      TIP_AUTO_CREATE_ISSUE = var.tip_auto_create_issue ? "true" : "false"
      TELEGRAM_SECRET_ARN   = var.enable_telegram ? var.telegram_secret_arn : ""
      TIP_DAILY_CAP         = tostring(var.tip_daily_cap)
      BEACON_MAX_BYTES      = "1024"
      TIP_MAX_BYTES         = "2048"
      CORS_ORIGINS = join(",", compact(concat([
        "https://${aws_cloudfront_distribution.site.domain_name}"
      ], local.extra_cors)))
    }
  }
}

# Optional: later swap Lambda PUT for Firehose when beacon volume grows.
# Keeping direct PutObject is simpler and cheaper at low QPS [추정].
