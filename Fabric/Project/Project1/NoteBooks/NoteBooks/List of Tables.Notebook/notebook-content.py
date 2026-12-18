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
import sempy.fabric as fabric

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

workspaceId = fabric.get_workspace_id()
print(workspaceId)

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

listItems = spark.createDataFrame(
    fabric.list_items(workspace=workspaceId)
)

df_WorkspaceNotebook = (
    listItems
    .filter(col("Type") == "Notebook")
    .withColumnRenamed("Id", "ItemGUID")
)

display(df_WorkspaceNotebook)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

list_of_tables = [
    (1, "Fact_Encounters"), 
    (2, "Dim_Patients"), 
    (3, "Dim_Payers"), 
    (4, "Dim_Procedures")
]

schema = StructType([
    StructField("ID", IntegerType(), False),
    StructField("Notebook_Name", StringType(), False)
])

df_tables_to_run = spark.createDataFrame(
    data=list_of_tables,
    schema=schema
)

display(df_tables_to_run)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# list_of_tables = [(1, "Encounters"),
#                   (2, "Patients"),
#                   (3, "Payers"), (4, "Procedures")
#                  ]

# schema = StructType([
#     StructField("ID", IntegerType(), False),
#     StructField("Notebook_Name", StringType(), False)
# ])

# df_tables_to_run = spark.createDataFrame(
#     data=list_of_tables,
#     schema=schema
# )

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_NotebookMasterList = (
    df_WorkspaceNotebook
    .filter(
        expr("`Display Name` like 'Dim_%' OR `Display Name` like 'Fact_%'")
    )
    .withColumn(
        "Run_Priority",
        when(
            expr("`Display Name` like 'Dim_%'"),
            lit(1)
        ).otherwise(lit(2))
    )
    .withColumnRenamed("Display Name", "NotebookName")
    .withColumnRenamed("Workspace Id", "WorkspaceId")
    .withColumnRenamed("Folder Id", "FolderId")
)

df_NotebookMasterList.show()

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# .join(
#     df_WorkspaceNotebook.alias("w"),
#     col("T.Notebook_Name") == col("w.Display Name")
# )
# .select(
#     "T.ID",
#     "Notebook_Name",
#     col("ItemGUID").alias("Notebook_GUID"),
# )

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_NotebookMasterList.show()

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

df_NotebookMasterList.write \
    .format("delta") \
    .mode("overwrite") \
    .option("overwriteSchema", "true") \
    .save(f"{lakehouse_silver_path}/Tables/NotebooksToRun")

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
