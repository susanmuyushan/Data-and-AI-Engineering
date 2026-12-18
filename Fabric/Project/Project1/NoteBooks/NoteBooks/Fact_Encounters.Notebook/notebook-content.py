# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   },
# META   "dependencies": {
# META     "lakehouse": {
# META       "default_lakehouse": "cfa06ff5-6963-4c90-bb6e-ada818d859a4",
# META       "default_lakehouse_name": "CCS_Silver",
# META       "default_lakehouse_workspace_id": "4e0a1be1-e8ea-4fc0-96dd-80c095c9af03",
# META       "known_lakehouses": [
# META         {
# META           "id": "cfa06ff5-6963-4c90-bb6e-ada818d859a4"
# META         }
# META       ]
# META     },
# META     "environment": {
# META       "environmentId": "643fb4c3-a58d-8d9f-4fdc-4ef682782942",
# META       "workspaceId": "00000000-0000-0000-0000-000000000000"
# META     }
# META   }
# META }

# CELL ********************

from pyspark.sql.functions import *
from pyspark.sql.types import *
from pyspark.sql.window import Window

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_encounters=spark.read.csv("Files/encounters.csv",header=True)
#abfss://CCS_DemoYushan@onelake.dfs.fabric.microsoft.com/CCS_Silver.Lakehouse/Files/encounters.csv

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

display(df_encounters)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_encounters.columns

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_encounters_transformed=df_encounters\
    .withColumn("Admitted_days",datediff(to_date("STOP"),to_date("START")))\
    .withColumn("MIN_ENCOUNTER_DATE",min("START").over(Window.partitionBy("PATIENT").orderBy("START")))\
    .withColumn("FIRST_ENCOUNTER_FLAG",when(col("MIN_ENCOUNTER_DATE")==(col("START")),lit(1)).otherwise(lit(0)))\
    .drop("MIN_ENCOUNTER_DATE")
display(df_encounters_transformed)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# Move
df_encounters_transformed.write \
    .format("delta") \
    .mode("overwrite") \
    .save(
        "abfss://CCS_DemoYushan@onelake.dfs.fabric.microsoft.com/"
        "CCS_Gold.Lakehouse/Tables/Lab/lab_encounters"
    )

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# Move
df_encounters_transformed.write \
    .format("delta") \
    .mode("overwrite") \
    .save(
        "abfss://CCS_DemoYushan@onelake.dfs.fabric.microsoft.com/"
        "CCS_Gold.Lakehouse/Tables/dbo/Encounter_transformed"
    )

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

#Move
lakehouse_gold=spark.conf.get('spark.executorEnv.lakehouse_gold') 
print(lakehouse_gold)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

#Move
df_encounters_transformed.write.format("delta").mode("overwrite").save(f"{lakehouse_gold}/Tables/dbo/Encounter_transformed_different")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

lakehouse_gold = spark.conf.get(
    "spark.executorEnv.lakehouse_gold"
)

df_encounters_transformed.write \
    .format("delta") \
    .mode("overwrite") \
    .save(
        f"{lakehouse_gold}/Tables/dbo/Encounter_transformed_different"
    )

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
