import os
from pyspark.sql import Window
from pyspark.sql.functions import col, row_number
from utils.spark_session import get_spark

DATA_ROOT = os.environ["DATA_ROOT"]
BRONZE_INPUT = f"{DATA_ROOT}/bronze/posts_parquet"
SILVER_OUTPUT = f"{DATA_ROOT}/silver/posts"

spark = get_spark("silver_transform")

bronze = spark.read.parquet(BRONZE_INPUT)

window = (
    Window
    .partitionBy("id")
    .orderBy(col("ingested_at").desc())
)

deduped = (
    bronze
    .withColumn("rn", row_number().over(window))
    .filter(col("rn") == 1)
    .drop("rn")
    .filter(col("user_id").isNotNull())
)

(
    deduped
    .write
    .mode("overwrite")
    .parquet(SILVER_OUTPUT)
)

spark.stop()
