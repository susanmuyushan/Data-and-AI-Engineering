# Databricks notebook source
# MAGIC %md
# MAGIC ### Scenario_1
# MAGIC **-Managed Catalog**
# MAGIC **-Managed Schema**
# MAGIC **-Managed Table**

# COMMAND ----------

# MAGIC %md
# MAGIC **Managed Catalog**

# COMMAND ----------

# MAGIC %sql
# MAGIC create catalog man_cate
# MAGIC

# COMMAND ----------

# MAGIC %md
# MAGIC **Managed Schema/Database**

# COMMAND ----------

# MAGIC %sql
# MAGIC create schema man_cata.man_schema

# COMMAND ----------

# MAGIC %md
# MAGIC **Managed Table**

# COMMAND ----------

# MAGIC %sql
# MAGIC create table man_cata.man_schema.man_table(
# MAGIC     id int,
# MAGIC     name string
# MAGIC )
# MAGIC using delta

# COMMAND ----------

# MAGIC %md
# MAGIC ### Scenario_2
# MAGIC **-External Catalog**
# MAGIC **-Managed Schema**
# MAGIC **-Managed Table**

# COMMAND ----------

# MAGIC %sql
# MAGIC create catalog ext_cata
# MAGIC managed location 'abfs.azure.account.key.{storage_account_name}.dfs.core.windows.net'

# COMMAND ----------

# MAGIC %sql
# MAGIC create schema ext_ccata.man_schema