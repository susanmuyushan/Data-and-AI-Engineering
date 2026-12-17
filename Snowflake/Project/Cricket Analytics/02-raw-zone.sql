USE ROLE SYSADMIN;
USE WAREHOUSE YUSHAN_WH;
USE SCHEMA CRICKET.RAW;

-- lets create a table inside the raw layer
CREATE OR REPLACE TRANSIENT TABLE CRICKET.RAW.MATCH_RAW_TBL (
    META OBJECT NOT NULL,
    INFO VARIANT NOT NULL,
    INNINGS ARRAY NOT NULL,
    STG_FILE_NAME TEXT NOT NULL,
    STG_FILE_ROW_NUMBER INT NOT NULL,
    STG_FILE_HASHKEY TEXT NOT NULL,
    STG_MODIFIED_TS TIMESTAMP NOT NULL
)
COMMENT = 'This is raw table to store all the json data file with root elements extracted';

DESC FILE FORMAT CRICKET.LAND.JSON_FF;

-- we have total 2411 JSON files.
COPY INTO CRICKET.RAW.MATCH_RAW_TBL
FROM
(
    SELECT
        t.$1:meta::object AS meta,
        t.$1:info::variant AS info,
        t.$1:innings::array AS innings,
        metadata$filename,
        metadata$file_row_number,
        metadata$file_content_key,
        metadata$file_last_modified
    FROM @CRICKET.LAND.MY_STG/cricket/json (FILE_FORMAT => 'CRICKET.LAND.MY_JSON_FORMAT') t
)
ON_ERROR = CONTINUE;

-- lets execute the count
SELECT COUNT(*)
FROM CRICKET.RAW.MATCH_RAW_TBL;

-- lets run top 10 records
SELECT *
FROM CRICKET.RAW.MATCH_RAW_TBL LIMIT 10;

-- lets review the copy tab to see how it looks like