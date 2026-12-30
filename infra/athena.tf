resource "aws_athena_workgroup" "fuckad" {
  name = "${local.name}-${random_id.suffix.hex}"

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = false
    bytes_scanned_cutoff_per_query     = var.athena_bytes_scanned_cutoff
    result_configuration {
      output_location = "s3://${aws_s3_bucket.logs.id}/athena-results/"
      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }
}

resource "aws_athena_database" "fuckad" {
  name   = replace("${local.name}_${random_id.suffix.hex}", "-", "_")
  bucket = aws_s3_bucket.logs.id
}

# Named queries: CloudFront v2 parquet DDL uses official Athena column names
# (underscored). SQL files live in analytics/athena/ and are also registered
# here so the owner can open them in the Athena console after apply.

resource "aws_athena_named_query" "ddl_cf" {
  name      = "${local.name}-ddl-cloudfront-v2"
  database  = aws_athena_database.fuckad.name
  workgroup = aws_athena_workgroup.fuckad.name
  query     = <<-SQL
CREATE EXTERNAL TABLE IF NOT EXISTS ${aws_athena_database.fuckad.name}.cloudfront_logs_v2 (
  `date` string,
  `time` string,
  `x_edge_location` string,
  `sc_bytes` string,
  `c_ip` string,
  `cs_method` string,
  `cs_host` string,
  `cs_uri_stem` string,
  `sc_status` string,
  `cs_referer` string,
  `cs_user_agent` string,
  `cs_uri_query` string,
  `cs_cookie` string,
  `x_edge_result_type` string,
  `x_edge_request_id` string,
  `x_host_header` string,
  `cs_protocol` string,
  `cs_bytes` string,
  `time_taken` string,
  `x_forwarded_for` string,
  `ssl_protocol` string,
  `ssl_cipher` string,
  `x_edge_response_result_type` string,
  `cs_protocol_version` string,
  `fle_status` string,
  `fle_encrypted_fields` string,
  `c_port` string,
  `time_to_first_byte` string,
  `x_edge_detailed_result_type` string,
  `sc_content_type` string,
  `sc_content_len` string,
  `sc_range_start` string,
  `sc_range_end` string
)
PARTITIONED BY (
  distributionid string,
  year int,
  month int,
  day int,
  hour int
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
STORED AS INPUTFORMAT 'org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat'
OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat'
LOCATION 's3://${aws_s3_bucket.logs.id}/AWSLogs/${data.aws_caller_identity.current.account_id}/CloudFront/'
TBLPROPERTIES (
  'projection.enabled'='true',
  'projection.distributionid.type'='enum',
  'projection.distributionid.values'='${aws_cloudfront_distribution.site.id}',
  'projection.year.type'='integer',
  'projection.year.range'='2026,2030',
  'projection.month.type'='integer',
  'projection.month.range'='1,12',
  'projection.month.digits'='2',
  'projection.day.type'='integer',
  'projection.day.range'='1,31',
  'projection.day.digits'='2',
  'projection.hour.type'='integer',
  'projection.hour.range'='0,23',
  'projection.hour.digits'='2',
  'storage.location.template'='s3://${aws_s3_bucket.logs.id}/AWSLogs/${data.aws_caller_identity.current.account_id}/CloudFront/$${distributionid}/$${year}/$${month}/$${day}/$${hour}/'
)
SQL
}

resource "aws_athena_named_query" "ddl_beacon" {
  name      = "${local.name}-ddl-beacon"
  database  = aws_athena_database.fuckad.name
  workgroup = aws_athena_workgroup.fuckad.name
  query     = <<-SQL
CREATE EXTERNAL TABLE IF NOT EXISTS ${aws_athena_database.fuckad.name}.beacon_events (
  ts string,
  event string,
  slug string
)
PARTITIONED BY (dt string, hour string)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
STORED AS INPUTFORMAT 'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION 's3://${aws_s3_bucket.data.id}/beacon/'
TBLPROPERTIES (
  'projection.enabled'='true',
  'projection.dt.type'='date',
  'projection.dt.range'='2026-01-01,NOW',
  'projection.dt.format'='yyyy-MM-dd',
  'projection.hour.type'='integer',
  'projection.hour.range'='0,23',
  'projection.hour.digits'='2',
  'storage.location.template'='s3://${aws_s3_bucket.data.id}/beacon/dt=$${dt}/hour=$${hour}/',
  'compression.type'='GZIP'
)
SQL
}
