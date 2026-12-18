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
# MAGIC ### Delta Table

# COMMAND ----------

# MAGIC %sql
# MAGIC create table hive_metastore.man_schema.deltatbl
# MAGIC (
# MAGIC     id INT,
# MAGIC     name STRING,
# MAGIC     city STRING
# MAGIC )
# MAGIC using delta
# MAGIC LOCATION 'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/deltalake/deltatbl'

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC ALTER TABLE hive_metastore.man_schema.deltatbl
# MAGIC SET TBLPROPERTIES ('delta.enableDeletionVectors' = false);

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC INSERT INTO hive_metastore.man_schema.deltatbl
# MAGIC VALUES
# MAGIC (1, 'aa', 'delhi'),
# MAGIC (2, 'bb', 'london'),
# MAGIC (3, 'cc', 'sydney');

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC DESCRIBE EXTENDED hive_metastore.man_schema.deltatbl;

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC SELECT *
# MAGIC FROM hive_metastore.man_schema.deltatbl;

# COMMAND ----------

# MAGIC %md
# MAGIC **UPDATE IN DELTA TABLE**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC UPDATE hive_metastore.man_schema.deltatbl
# MAGIC SET city = 'toronto'
# MAGIC WHERE id = 1;

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC DESCRIBE HISTORY hive_metastore.man_schema.deltatbl;

# COMMAND ----------

# MAGIC %md
# MAGIC **Time Travel**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC RESTORE hive_metastore.man_schema.deltatbl
# MAGIC TO VERSION AS OF 2;

# COMMAND ----------

# MAGIC %md
# MAGIC **Deletion Vector**

# COMMAND ----------

# MAGIC %sql
# MAGIC create table hive_metastore.man_schema.deltatbl2
# MAGIC (
# MAGIC     id INT,
# MAGIC     name STRING,
# MAGIC     city STRING
# MAGIC )
# MAGIC using delta
# MAGIC LOCATION 'abfss://mycontainer@<storage-account-name>.dfs.core.windows.net/deltalake/deltatbl2'

# COMMAND ----------

# MAGIC %sql
# MAGIC INSERT INTO hive_metastore.man_schema.deltatbl2
# MAGIC VALUES
# MAGIC (1, 'aa', 'delhi'),
# MAGIC (2, 'bb', 'london'),
# MAGIC (3, 'cc', 'sydney');

# COMMAND ----------

# MAGIC %md
# MAGIC **Update in Deletion Vector Table**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC UPDATE hive_metastore.man_schema.deltatbl2
# MAGIC SET city = 'seattle'
# MAGIC WHERE id = 1;

# COMMAND ----------

# MAGIC %md
# MAGIC ### OPTIMIZE IN DELTA TABLE

# COMMAND ----------

# MAGIC %sql
# MAGIC DESCRIBE HISTORY hive_metastore.man_schema.deltatbl2;

# COMMAND ----------

# MAGIC %sql
# MAGIC optimize hive_metastore.man_schema.deltatbl2;

# COMMAND ----------

# MAGIC %md
# MAGIC ### Deep Clone vs Shallow Clone

# COMMAND ----------

# MAGIC %md
# MAGIC **Deep Clone**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE TABLE hive_metastore.man_schema.deepclonetbl
# MAGIC DEEP CLONE hive_metastore.man_schema.deltatbl;

# COMMAND ----------

# MAGIC %sql
# MAGIC select * from hive_metastore.man_schema.deepclonetbl

# COMMAND ----------

# MAGIC %sql
# MAGIC select * from hive_metastore.man_schema.deltatbl

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC describe history hive_metastore.man_schema.deepclonetbl

# COMMAND ----------

# MAGIC %sql
# MAGIC describe extended hive_metastore.man_schema.deltatbl

# COMMAND ----------

# MAGIC %md
# MAGIC **Shallow Clone**

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE TABLE hive_metastore.man_schema.shallowtbl
# MAGIC SHALLOW CLONE hive_metastore.man_schema.man_table;

# COMMAND ----------

# MAGIC %sql
# MAGIC describe extended hive_metastore.man_schema.shallowtbl