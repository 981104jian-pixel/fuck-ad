-- CloudFront Standard Logs v2 → Athena (Parquet + partition projection)
-- Official sources:
--   field names (delivery / W3C): https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/standard-logs-reference.html
--     date, time, x-edge-location, sc-bytes, c-ip, cs-method, cs(Host), cs-uri-stem,
--     sc-status, cs(Referer), cs(User-Agent), cs-uri-query, cs(Cookie), ...
--   Athena parquet columns (underscored): https://docs.aws.amazon.com/athena/latest/ug/create-cloudfront-table-partition-parquet.html
--     cs(Host) → cs_host ; cs(User-Agent) → cs_user_agent ; cs(Referer) → cs_referer ; cs(Cookie) → cs_cookie
-- Do not invent field names. Replace LOCATION / projection.distributionid.values after apply
-- (terraform output logs_bucket, cloudfront_distribution_id, caller account).
-- Object key layout (CloudFront Standard Logs v2, destination = bucket ARN only):
--   AWSLogs/{account-id}/CloudFront/{DistributionId}/{yyyy}/{MM}/{dd}/{HH}/
-- AWS prepends AWSLogs/{account-id}/CloudFront/ when the delivery destination has no
-- prefix; infra/logging.tf suffix_path supplies /{DistributionId}/{yyyy}/{MM}/{dd}/{HH}.

CREATE EXTERNAL TABLE IF NOT EXISTS cloudfront_logs_v2 (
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
LOCATION 's3://REPLACE_LOGS_BUCKET/AWSLogs/REPLACE_ACCOUNT_ID/CloudFront/'
TBLPROPERTIES (
  'projection.enabled'='true',
  'projection.distributionid.type'='enum',
  'projection.distributionid.values'='REPLACE_DISTRIBUTION_ID',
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
  'storage.location.template'='s3://REPLACE_LOGS_BUCKET/AWSLogs/REPLACE_ACCOUNT_ID/CloudFront/${distributionid}/${year}/${month}/${day}/${hour}/'
);
