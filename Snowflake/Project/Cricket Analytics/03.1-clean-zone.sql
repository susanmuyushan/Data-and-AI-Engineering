USE ROLE SYSADMIN;
USE WAREHOUSE YUSHAN_WH;
USE SCHEMA CRICKET.CLEAN;

-- step-1
-- the meta column has no real domain value, and it just captures the JSON file version,
-- since it is an object data type.
-- here is the select statement that can extract each element.
-- extract element from object data type

SELECT
    META['data_version']::TEXT AS DATA_VERSION,
    META['created']::DATE AS CREATED,
    META['revision']::NUMBER AS REVISION
FROM CRICKET.RAW.MATCH_RAW_TBL;


-- step-2 extract elements from info column that is of variant data type
-- it has lot of important information.. and we need to analyse them.

SELECT
    INFO:match_type_number::INT AS MATCH_TYPE_NUMBER,
    INFO:match_type::TEXT AS MATCH_TYPE,
    INFO:season::TEXT AS SEASON,
    INFO:team_type::TEXT AS TEAM_TYPE,
    INFO:overs::TEXT AS OVERS,
    INFO:city::TEXT AS CITY,
    INFO:venue::TEXT AS VENUE
FROM CRICKET.RAW.MATCH_RAW_TBL;


-- explain the json file before coming to this query
CREATE OR REPLACE TRANSIENT TABLE CRICKET.CLEAN.MATCH_DETAIL_CLEAN AS
select
    info:match_type_number::int as match_type_number, 
    info:event.name::text as event_name,
    case
    when 
        info:event.match_number::text is not null then info:event.match_number::text
    when 
        info:event.stage::text is not null then info:event.stage::text
    else
        'NA'
    end as match_stage,   
    info:dates[0]::date as event_date,
    date_part('year',info:dates[0]::date) as event_year,
    date_part('month',info:dates[0]::date) as event_month,
    date_part('day',info:dates[0]::date) as event_day,
    info:match_type::text as match_type,
    info:season::text as season,
    info:team_type::text as team_type,
    info:overs::text as overs,
    info:city::text as city,
    info:venue::text as venue, 
    info:gender::text as gender,
    info:teams[0]::text as first_team,
    info:teams[1]::text as second_team,
    case 
        when info:outcome.winner is not null then 'Result Declared'
        when info:outcome.result = 'tie' then 'Tie'
        when info:outcome.result = 'no result' then 'No Result'
        else info:outcome.result
    end as matach_result,
    case 
        when info:outcome.winner is not null then info:outcome.winner
        else 'NA'
    end as winner,   

    info:toss.winner::text as toss_winner,
    initcap(info:toss.decision::text) as toss_decision,
    --
    stg_file_name ,
    stg_file_row_number,
    stg_file_hashkey,
    stg_modified_ts
    from 
    cricket.raw.match_raw_tbl;


    -- extract players
-- version-1
SELECT
    RAW.INFO:match_type_number::INT AS MATCH_TYPE_NUMBER,
    RAW.INFO:players,
    RAW.INFO:teams
FROM CRICKET.RAW.MATCH_RAW_TBL RAW;

-- version2
SELECT
    RAW.INFO:match_type_number::INT AS MATCH_TYPE_NUMBER,
    RAW.INFO:players,
    RAW.INFO:teams
FROM CRICKET.RAW.MATCH_RAW_TBL RAW
WHERE MATCH_TYPE_NUMBER = 4691;

-- version3
SELECT
    RAW.INFO:match_type_number::INT AS MATCH_TYPE_NUMBER,
    P.*
    -- P.KEY::TEXT AS COUNTRY
FROM CRICKET.RAW.MATCH_RAW_TBL RAW,
LATERAL FLATTEN (INPUT => RAW.INFO:players) P
WHERE MATCH_TYPE_NUMBER = 4691;

-- version 4
SELECT
    RAW.INFO:match_type_number::INT AS MATCH_TYPE_NUMBER,
    P.KEY::TEXT AS COUNTRY,
    TEAM.*
    -- TEAM.VALUE::TEXT AS PLAYER_NAME
FROM CRICKET.RAW.MATCH_RAW_TBL RAW,
LATERAL FLATTEN (INPUT => RAW.INFO:players) P,
LATERAL FLATTEN (INPUT => P.VALUE) TEAM
WHERE MATCH_TYPE_NUMBER = 4691;

-- version 5 - create table for player
CREATE OR REPLACE TABLE CRICKET.CLEAN.PLAYER_CLEAN_TBL AS

SELECT
    RAW.INFO:match_type_number::INT AS MATCH_TYPE_NUMBER,
    P.KEY::TEXT AS COUNTRY,
    TEAM.VALUE::TEXT AS PLAYER_NAME,
    STG_FILE_NAME,
    STG_FILE_ROW_NUMBER,
    STG_FILE_HASHKEY,
    STG_MODIFIED_TS
FROM CRICKET.RAW.MATCH_RAW_TBL RAW,
LATERAL FLATTEN (INPUT => RAW.INFO:players) P,
LATERAL FLATTEN (INPUT => P.VALUE) TEAM;

-- lets desc table
DESC TABLE CRICKET.CLEAN.PLAYER_CLEAN_TBL;

SELECT GET_DDL('table', 'cricket.clean.player_clean_tbl');

-- add not null and fk relationships
ALTER TABLE CRICKET.CLEAN.PLAYER_CLEAN_TBL
MODIFY COLUMN MATCH_TYPE_NUMBER SET NOT NULL;

ALTER TABLE CRICKET.CLEAN.PLAYER_CLEAN_TBL
MODIFY COLUMN COUNTRY SET NOT NULL;

ALTER TABLE CRICKET.CLEAN.PLAYER_CLEAN_TBL
MODIFY COLUMN PLAYER_NAME SET NOT NULL;

ALTER TABLE CRICKET.CLEAN.MATCH_DETAIL_CLEAN
ADD CONSTRAINT PK_MATCH_TYPE_NUMBER
PRIMARY KEY (MATCH_TYPE_NUMBER);

-- fk relationship
ALTER TABLE CRICKET.CLEAN.PLAYER_CLEAN_TBL
ADD CONSTRAINT FK_MATCH_ID
FOREIGN KEY (MATCH_TYPE_NUMBER)
REFERENCES CRICKET.CLEAN.MATCH_DETAIL_CLEAN (MATCH_TYPE_NUMBER);

