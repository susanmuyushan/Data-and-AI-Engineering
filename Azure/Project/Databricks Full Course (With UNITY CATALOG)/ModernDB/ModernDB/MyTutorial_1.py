# Databricks notebook source
storage_account_name = "<storage-account-name>"

storage_account_key = "<STORAGE_ACCOUNT_KEY>"

# COMMAND ----------

spark.conf.set(
    f"fs.azure.account.key.{storage_account_name}.dfs.core.windows.net",
    storage_account_key
)

# COMMAND ----------

# MAGIC %md
# MAGIC ### Scenario_1
# MAGIC **-Managed Catalog**
# MAGIC **-Managed Schema**
# MAGIC **-Managed Table**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE SCHEMA IF NOT EXISTS hive_metastore.man_schema;

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE TABLE IF NOT EXISTS hive_metastore.man_schema.man_table (
# MAGIC     id INT,
# MAGIC     name STRING
# MAGIC )
# MAGIC USING DELTA
# MAGIC LOCATION 'abfss://metastoreroot@<storage-account-name>.dfs.core.windows.net/metadirectory/man_table'

# COMMAND ----------

# MAGIC %md
# MAGIC ### Scenario_2
# MAGIC **-External Catalog**
# MAGIC **-Managed Schema**
# MAGIC **-Managed Table**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC DROP TABLE IF EXISTS hive_metastore.ext_schema.ext_table;

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE TABLE hive_metastore.ext_schema.ext_table (
# MAGIC     id INT,
# MAGIC     name STRING
# MAGIC )
# MAGIC USING DELTA
# MAGIC LOCATION 'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/external_table/ext_table';

# COMMAND ----------

# MAGIC %md
# MAGIC ### VIEWS

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC INSERT INTO hive_metastore.ext_schema.ext_table
# MAGIC VALUES
# MAGIC (1, 'ansh'),
# MAGIC (2, 'lambda'),
# MAGIC (3, 'TedX Speaker');

# COMMAND ----------

# MAGIC %sql
# MAGIC select * from hive_metastore.ext_schema.ext_table

# COMMAND ----------

# MAGIC %md
# MAGIC ### Querying Files using SELECT

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC SELECT *
# MAGIC FROM delta.`abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/external_table/ext_table`;

# COMMAND ----------

# MAGIC %md
# MAGIC ### Permanent VIEWS

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE VIEW hive_metastore.ext_schema.view1
# MAGIC AS
# MAGIC SELECT *
# MAGIC FROM hive_metastore.ext_schema.ext_table
# MAGIC WHERE id = 1;

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC SELECT *
# MAGIC FROM hive_metastore.ext_schema.view1;

# COMMAND ----------

# MAGIC %md
# MAGIC ### Temp VIEWS

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE OR REPLACE TEMP VIEW temp_view AS
# MAGIC SELECT *
# MAGIC FROM hive_metastore.ext_schema.view1;

# COMMAND ----------

# MAGIC %md
# MAGIC ### VOLUMES

# COMMAND ----------

# MAGIC %md
# MAGIC **Creating a directory for volume**

# COMMAND ----------

dbutils.fs.mkdirs(
    "abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/volumes"
)

# COMMAND ----------

# MAGIC %md
# MAGIC **Creating a volume**