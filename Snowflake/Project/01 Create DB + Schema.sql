-- SWIGGY Snowflake project - 01 Create DB + Schema

-- SWIGGY Snowflake project - 01 Location Dimension
-- Reorganized study version based on the referenced Medium tutorial.

USE ROLE SYSADMIN;

CREATE WAREHOUSE IF NOT EXISTS YUSHAN_WH
  COMMENT = 'Ad hoc warehouse for the Swiggy project'
  WAREHOUSE_SIZE = 'X-SMALL'
  AUTO_RESUME = TRUE
  AUTO_SUSPEND = 60
  ENABLE_QUERY_ACCELERATION = FALSE
  WAREHOUSE_TYPE = 'STANDARD'
  MIN_CLUSTER_COUNT = 1
  MAX_CLUSTER_COUNT = 1
  SCALING_POLICY = 'STANDARD'
  INITIALLY_SUSPENDED = TRUE;

CREATE DATABASE IF NOT EXISTS SWIGGY;
USE DATABASE SWIGGY;
CREATE SCHEMA IF NOT EXISTS STAGE_SCH;
CREATE SCHEMA IF NOT EXISTS CLEAN_SCH;
CREATE SCHEMA IF NOT EXISTS CONSUMPTION_SCH;
CREATE SCHEMA IF NOT EXISTS COMMON;

use schema stage_sch

CREATE FILE FORMAT IF NOT EXISTS STAGE_SCH.CSV_FILE_FORMAT
  TYPE = 'CSV'
  COMPRESSION = 'AUTO' ---让 Snowflake 自动判断文件有没有被压缩，以及是什么压缩格式。
  FIELD_DELIMITER = ','
  RECORD_DELIMITER = '\n'
  SKIP_HEADER = 1  ---跳过文件开头的 1 行
  FIELD_OPTIONALLY_ENCLOSED_BY = '\042' --- FIELD_OPTIONALLY_ENCLOSED_BY = '"'. Eg. Atlanta, GA NOT "Atlanta, GA"
  NULL_IF = ('\\N'); --- 文件里的 \N 当成 NULL

CREATE STAGE IF NOT EXISTS STAGE_SCH.CSV_STG
  DIRECTORY = (ENABLE = TRUE) --- 开启 Directory Table 功能，让 Snowflake 可以记录 Stage 里有哪些文件及其 metadata
  COMMENT = 'Internal stage used by the Swiggy tutorial';

CREATE OR REPLACE TAG COMMON.PII_POLICY_TAG 
  ALLOWED_VALUES 'PII', 'PRICE', 'SENSITIVE', 'EMAIL' ---Tag 以后只能被设置成这 4 种值之一
  COMMENT = 'Classification tag used by the project';

CREATE OR REPLACE MASKING POLICY COMMON.PII_MASKING_POLICY ---Masking Policy（数据脱敏策略）
AS (PII_TEXT STRING) RETURNS STRING -> '** PII **';

-- COMMON.PII_MASKING_POLICY Policy 名字，在 COMMON Schema 下
-- PII_TEXT STRING 接收原字段值，类型必须是 STRING
-- RETURNS STRING 返回结果也是 STRING
-- -> '** PII **' 不管原值是什么，都返回 ** PII **

CREATE OR REPLACE MASKING POLICY COMMON.EMAIL_MASKING_POLICY
AS (EMAIL_TEXT STRING) RETURNS STRING -> '** EMAIL **';

CREATE OR REPLACE MASKING POLICY COMMON.PHONE_MASKING_POLICY
AS (PHONE_TEXT STRING) RETURNS STRING -> '** PHONE **';


--Loading data and validating the data
--root location
list @stage_sch.csv_stg;
list @stage_sch.csv_stg/initial ;


-- SQL Command to check the data in stage location
SELECT
    t.$1::TEXT AS locationid,
    t.$2::TEXT AS city,
    t.$3::TEXT AS state,
    t.$4::TEXT AS zipcode,
    t.$5::TEXT AS activeflag,
    t.$6::TEXT AS createddate,
    t.$7::TEXT AS modifieddate
FROM @stage_sch.csv_stg/initial/location
    (FILE_FORMAT => 'stage_sch.csv_file_format') t;