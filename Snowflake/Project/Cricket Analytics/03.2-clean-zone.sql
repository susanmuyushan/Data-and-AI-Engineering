USE ROLE SYSADMIN;
USE WAREHOUSE YUSHAN_WH;
USE SCHEMA CRICKET.CLEAN;

-- version1 lets extract the elements from the innings array
SELECT
    m.info:match_type_number::INT AS match_type_number,
    m.innings
FROM cricket.raw.match_raw_tbl m
WHERE match_type_number = 4673;


-- v2
SELECT
    m.info:match_type_number::INT AS match_type_number,
    i.value:team::TEXT AS team_name,
    i.*
FROM cricket.raw.match_raw_tbl m,
LATERAL FLATTEN (input => m.innings) i
WHERE match_type_number = 4673;

-- v3
SELECT
    m.info:match_type_number::INT AS match_type_number,
    i.value:team::TEXT AS team_name,
    o.value:over::INT AS over,
    d.value:bowler::TEXT AS bowler,
    d.value:batter::TEXT AS batter,
    d.value:non_striker::TEXT AS non_striker,
    d.value:runs.batter::TEXT AS runs,
    d.value:runs.extras::TEXT AS extras,
    d.value:runs.total::TEXT AS total
FROM cricket.raw.match_raw_tbl m,
LATERAL FLATTEN (input => m.innings) i,
LATERAL FLATTEN (input => i.value:overs) o,
LATERAL FLATTEN (input => o.value:deliveries) d
WHERE match_type_number = 4673;

-- v4
SELECT
    m.info:match_type_number::INT AS match_type_number,
    i.value:team::TEXT AS team_name,
    o.value:over::INT AS over,
    d.value:bowler::TEXT AS bowler,
    d.value:batter::TEXT AS batter,
    d.value:non_striker::TEXT AS non_striker,
    d.value:runs.batter::TEXT AS runs,
    d.value:runs.extras::TEXT AS extras,
    d.value:runs.total::TEXT AS total
FROM cricket.raw.match_raw_tbl m,
LATERAL FLATTEN (input => m.innings) i,
LATERAL FLATTEN (input => i.value:overs) o,
LATERAL FLATTEN (input => o.value:deliveries) d
WHERE match_type_number = 4673;

-- v4
SELECT
    m.info:match_type_number::INT AS match_type_number,
    i.value:team::TEXT AS team_name,
    o.value:over::INT+1 AS over,
    d.value:bowler::TEXT AS bowler,
    d.value:batter::TEXT AS batter,
    d.value:non_striker::TEXT AS non_striker,
    d.value:runs.batter::TEXT AS runs,
    d.value:runs.extras::TEXT AS extras,
    d.value:runs.total::TEXT AS total,
    e.key::TEXT AS extra_type,
    e.value::NUMBER AS extra_runs

FROM cricket.raw.match_raw_tbl m,
LATERAL FLATTEN (input => m.innings) i,
LATERAL FLATTEN (input => i.value:overs) o,
LATERAL FLATTEN (input => o.value:deliveries) d,
LATERAL FLATTEN (input => d.value:extras, outer => TRUE) e
WHERE match_type_number = 4673;

-- v5
SELECT
    m.info:match_type_number::INT AS match_type_number,
    i.value:team::TEXT AS team_name,
    o.value:over::INT + 1 AS over,
    d.value:bowler::TEXT AS bowler,
    d.value:batter::TEXT AS batter,
    d.value:non_striker::TEXT AS non_striker,
    d.value:runs.batter::TEXT AS runs,
    d.value:runs.extras::TEXT AS extras,
    d.value:runs.total::TEXT AS total,
    e.key::TEXT AS extra_type,
    e.value::NUMBER AS extra_runs,
    w.value:player_out::TEXT AS player_out,
    w.value:kind::TEXT AS player_out_kind,
    w.value:fielders::VARIANT AS player_out_fielders
FROM cricket.raw.match_raw_tbl m,
LATERAL FLATTEN (input => m.innings) i,
LATERAL FLATTEN (input => i.value:overs) o,
LATERAL FLATTEN (input => o.value:deliveries) d,
LATERAL FLATTEN (input => d.value:extras, outer => TRUE) e,
LATERAL FLATTEN (input => d.value:wickets, outer => TRUE) w
WHERE match_type_number = 4673;


-- v6
CREATE OR REPLACE TRANSIENT TABLE cricket.clean.delivery_clean_tbl AS

SELECT
    m.info:match_type_number::INT AS match_type_number,
    i.value:team::TEXT AS team_name,
    o.value:over::INT + 1 AS over,
    d.value:bowler::TEXT AS bowler,
    d.value:batter::TEXT AS batter,
    d.value:non_striker::TEXT AS non_striker,
    d.value:runs.batter::TEXT AS runs,
    d.value:runs.extras::TEXT AS extras,
    d.value:runs.total::TEXT AS total,
    e.key::TEXT AS extra_type,
    e.value::NUMBER AS extra_runs,
    w.value:player_out::TEXT AS player_out,
    w.value:kind::TEXT AS player_out_kind,
    w.value:fielders::VARIANT AS player_out_fielders,
    m.stg_file_name,
    m.stg_file_row_number,
    m.stg_file_hashkey,
    m.stg_modified_ts
FROM cricket.raw.match_raw_tbl m,
LATERAL FLATTEN (input => m.innings) i,
LATERAL FLATTEN (input => i.value:overs) o,
LATERAL FLATTEN (input => o.value:deliveries) d,
LATERAL FLATTEN (input => d.value:extras, outer => TRUE) e,
LATERAL FLATTEN (input => d.value:wickets, outer => TRUE) w;

select distinct match_type_number from delivery_clean_tbl;

DESC TABLE cricket.clean.delivery_clean_tbl;

-- add not null and fk relationships

ALTER TABLE cricket.clean.delivery_clean_tbl
MODIFY COLUMN match_type_number SET NOT NULL;

ALTER TABLE cricket.clean.delivery_clean_tbl
MODIFY COLUMN team_name SET NOT NULL;

ALTER TABLE cricket.clean.delivery_clean_tbl
MODIFY COLUMN over SET NOT NULL;

ALTER TABLE cricket.clean.delivery_clean_tbl
MODIFY COLUMN bowler SET NOT NULL;

ALTER TABLE cricket.clean.delivery_clean_tbl
MODIFY COLUMN batter SET NOT NULL;

ALTER TABLE cricket.clean.delivery_clean_tbl
MODIFY COLUMN non_striker SET NOT NULL;

-- fk relationship
ALTER TABLE cricket.clean.delivery_clean_tbl
ADD CONSTRAINT fk_delivery_match_id
FOREIGN KEY (match_type_number)
REFERENCES cricket.clean.match_detail_clean (match_type_number);

select get_ddl('table','delivery_clean_tbl')