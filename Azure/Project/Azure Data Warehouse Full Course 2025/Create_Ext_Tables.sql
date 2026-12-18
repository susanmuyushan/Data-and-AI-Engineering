DROP EXTERNAL FILE FORMAT file_format_name;
CREATE EXTERNAL FILE FORMAT csv_format
WITH
(
    FORMAT_TYPE = DELIMITEDTEXT,
    FORMAT_OPTIONS
    (
        FIELD_TERMINATOR = ',',
        FIRST_ROW = 2,
        USE_TYPE_DEFAULT = FALSE,
        PARSER_VERSION = '2.0'
    )
);
-------------------------
--CREATE EXTERNAL TABLE
-------------------------

CREATE EXTERNAL TABLE revenue_ext_table
(
    Dealer_ID VARCHAR(4000),
    Model_ID VARCHAR(4000),
    Branch_ID VARCHAR(4000),
    Date_ID VARCHAR(4000),
    Units_Sold VARCHAR(4000),
    Revenue VARCHAR(4000)
)
WITH
(
    LOCATION = 'revenue',
    DATA_SOURCE = raw_ext_source,
    FILE_FORMAT= csv_format
)

select * from revenue_ext_table