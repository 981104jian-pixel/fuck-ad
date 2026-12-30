-- Human click events from POST /e (JSONL gzip). No IP, no UA.
-- Replace REPLACE_DATA_BUCKET after apply (terraform output data_bucket).

CREATE EXTERNAL TABLE IF NOT EXISTS beacon_events (
  ts string,
  event string,
  slug string
)
PARTITIONED BY (dt string, hour string)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
LOCATION 's3://REPLACE_DATA_BUCKET/beacon/'
TBLPROPERTIES (
  'projection.enabled'='true',
  'projection.dt.type'='date',
  'projection.dt.range'='2026-01-01,NOW',
  'projection.dt.format'='yyyy-MM-dd',
  'projection.hour.type'='integer',
  'projection.hour.range'='0,23',
  'projection.hour.digits'='2',
  'storage.location.template'='s3://REPLACE_DATA_BUCKET/beacon/dt=${dt}/hour=${hour}/'
);
