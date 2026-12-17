USE ROLE SYSADMIN;
USE WAREHOUSE YUSHAN_WH;

-- Let's create a database called cricket & 4 schemas
CREATE DATABASE IF NOT EXISTS CRICKET;

CREATE OR REPLACE SCHEMA CRICKET.LAND;
CREATE OR REPLACE SCHEMA CRICKET.RAW;
CREATE OR REPLACE SCHEMA CRICKET.CLEAN;
CREATE OR REPLACE SCHEMA CRICKET.CONSUMPTION;

SHOW SCHEMAS IN DATABASE CRICKET;

-- change context
USE SCHEMA CRICKET.LAND;

-- json file format
CREATE OR REPLACE FILE FORMAT CRICKET.LAND.MY_JSON_FORMAT
    TYPE = JSON
    NULL_IF = ('\\n', 'null', '')
    STRIP_OUTER_ARRAY = TRUE
    COMMENT = 'Json File Format with outer stip array flag true';

-- creating an internal stage
CREATE OR REPLACE STAGE CRICKET.LAND.MY_STG;

-- lets list the internal stage
LIST @CRICKET.LAND.MY_STG;

-- check if data is being loaded or not
LIST @MY_STG/cricket/json/;



-- quick check if data is coming correctly or not
SELECT
    t.$1:meta::variant AS meta,
    t.$1:info::variant AS info,
    t.$1:innings::array AS innings,
    metadata$filename AS file_name,
    metadata$file_row_number int,
    metadata$file_content_key text,
    metadata$file_last_modified stg_modified_ts
FROM @my_stg/cricket/json/1384401.json (file_format => 'my_json_format') t;










