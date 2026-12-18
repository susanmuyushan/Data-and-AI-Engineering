# Databricks notebook source
storage_account_name = "<storage-account-name>"

storage_account_key = "<STORAGE_ACCOUNT_KEY>"

# COMMAND ----------

spark.conf.set(
    f"fs.azure.account.key.{storage_account_name}.dfs.core.windows.net",
    storage_account_key
)

# COMMAND ----------

from pyspark.sql.functions import *

# COMMAND ----------

# MAGIC %md
# MAGIC ### AutoLoader

# COMMAND ----------

# MAGIC %md
# MAGIC **Streaming Dataframe**

# COMMAND ----------

df = spark.readStream.format('cloudfiles') \
    .option('cloudFiles.format', 'parquet') \
    .option(
        'cloudFiles.schemaLocation',
        'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/autosink/check'
    ) \
    .load(
        'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/autosource'
    )

# COMMAND ----------

df.writeStream.format('parquet') \
    .option(
        'checkpointLocation',
        'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/autosink/check'
    ) \
    .trigger(processingTime='10 seconds') \
    .start(
        'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/autosink/data'
    )

# COMMAND ----------

