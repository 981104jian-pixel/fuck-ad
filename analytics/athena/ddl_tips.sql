-- Isolated tips. Raw claim text is untrusted_data.
-- extracted/ holds allowlisted identifiers only (product_name / brand / host+id).
-- Never query this into reviews.json automatically.

CREATE EXTERNAL TABLE IF NOT EXISTS tips_extracted (
  id string,
  ts string,
  schema string,
  untrusted boolean,
  product_name string,
  brand string,
  allowed_host string,
  product_id string,
  id_kind string,
  note string
)
PARTITIONED BY (dt string)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
LOCATION 's3://REPLACE_DATA_BUCKET/tips/extracted/'
TBLPROPERTIES (
  'projection.enabled'='true',
  'projection.dt.type'='date',
  'projection.dt.range'='2026-01-01,NOW',
  'projection.dt.format'='yyyy-MM-dd',
  'storage.location.template'='s3://REPLACE_DATA_BUCKET/tips/extracted/${dt}/'
);
