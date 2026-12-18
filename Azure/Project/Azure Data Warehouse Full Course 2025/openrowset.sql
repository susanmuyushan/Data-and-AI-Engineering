-- Create a database master key if one does not already exist, using your own password.
-- This key is used to encrypt the credential secret in next step.
create master key ENCRYPTION By PASSWORD='<YOUR_MASTER_KEY_PASSWORD>'
--------------------
--create credential
--------------------
CREATE DATABASE SCOPED CREDENTIAL managed_identity_cred
WITH IDENTITY = 'Managed Identity';
--------------------------------
--Create External Data Source
--------------------------------
create external data SOURCE raw_ext_source
with
(
    LOCATION='https://<storage-account>.dfs.core.windows.net/raw',
    CREDENTIAL=managed_identity_cred
)
--------------------------------
--Create External File Format
--------------------------------
-- Create an external file format for DELIMITED (CSV/TSV) files.
CREATE EXTERNAL FILE FORMAT file_format_name
WITH (
        FORMAT_TYPE = DELIMITEDTEXT,
        FORMAT_OPTIONS ( FIELD_TERMINATOR='')
    );

--------------------------------
--Openrowset Function
--------------------------------
SELECT *
FROM OPENROWSET(
    BULK 'revenue/revenue_star.csv',
    DATA_SOURCE = 'raw_ext_source',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW=TRUE
) AS query1;

--------------------------------
--Create PARQUET File Format
--------------------------------
CREATE EXTERNAL FILE FORMAT parquet_format
WITH (
        FORMAT_TYPE = PARQUET,
        DATA_COMPRESSION='org.apache.hadoop.io.compress.SnappyCodec'
    );



