-----------------------------------------
--CETAS (CREATE EXTERNAL TABLE AS SELECT)
-----------------------------------------
CREATE EXTERNAL TABLE revenue_cetas
WITH
(
    LOCATION='cetas_revenue',
    DATA_SOURCE=raw_ext_source,
    FILE_FORMAT=parquet_format
)
AS
SELECT *
FROM OPENROWSET(
    BULK 'revenue/revenue_star.csv',
    DATA_SOURCE = 'raw_ext_source',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW=TRUE
) AS query1;
