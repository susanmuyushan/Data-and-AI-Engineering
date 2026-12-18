# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   },
# META   "dependencies": {}
# META }

# CELL ********************

from pyspark.sql.functions import *
from pyspark.sql.types import *

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

lakehouse_silver_path = spark.conf.get("spark.executorEnv.lakehouse_silver")

print(lakehouse_silver_path)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_patients = spark.read.csv(
    f"{lakehouse_silver_path}/Files/patients.csv",
    header=True
)

display(df_patients.limit(5))

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_patients_transformed = (
    df_patients
    .withColumn(
        "AGE",
        (
            when(
                col("DEATHDATE").isNotNull(),
                datediff(to_date("DEATHDATE"), to_date("BIRTHDATE")) / 365
            )
            .otherwise(
                datediff(current_date(), to_date("BIRTHDATE")) / 365
            )
        ).cast("integer")
    )
    .drop("SUFFIX", "BIRTHPLACE")
)

display(df_patients_transformed.limit(3))

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

lakehouse_gold_path = spark.conf.get("spark.executorEnv.lakehouse_gold")

print(lakehouse_gold_path)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_patients_transformed.write \
    .format("delta") \
    .mode("overwrite") \
    .option("overwriteSchema", "true") \
    .save(f"{lakehouse_gold_path}/Tables/dbo/Patients")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

notebookutils.notebook.exit("Completed")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
