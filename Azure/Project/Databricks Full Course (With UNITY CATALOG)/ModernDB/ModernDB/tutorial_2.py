# Databricks notebook source
storage_account_name = "<storage-account-name>"

storage_account_key = "<STORAGE_ACCOUNT_KEY>"


# COMMAND ----------

spark.conf.set(
    f"fs.azure.account.key.{storage_account_name}.dfs.core.windows.net",
    storage_account_key
)

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE TABLE man_table (
# MAGIC     id INT,
# MAGIC     name STRING
# MAGIC )
# MAGIC USING DELTA
# MAGIC LOCATION 'abfss://metastoreroot@<storage-account-name>.dfs.core.windows.net/metadirectory';