import os
from pyspark.sql.functions import col, explode, lit, to_timestamp
from utils.spark_session import get_spark

DATA_ROOT = os.environ["DATA_ROOT"]
BRONZE_INPUT = f"{DATA_ROOT}/bronze/external_api/posts"
BRONZE_OUTPUT = f"{DATA_ROOT}/bronze/posts_parquet"

spark = get_spark("bronze_ingest")

raw = spark.read.option("multiline", "true").json(BRONZE_INPUT)

meta = (
    raw
    .select(
        col("metadata.source").alias("source"),
        to_timestamp(col("metadata.ingested_at")).alias("ingested_at")
    )
    .limit(1)
    .collect()[0]
)

df = (
    raw
    .select(explode(col("data")).alias("row"))
    .select(
        col("row.id").cast("int").alias("id"),
        col("row.userId").cast("int").alias("user_id"),
        col("row.title").cast("string").alias("title"),
        col("row.body").cast("string").alias("body"),
        lit(meta["source"]).alias("source"),
        lit(meta["ingested_at"]).alias("ingested_at")
    )
    .withColumn("ingest_date", col("ingested_at").cast("date").cast("string"))
)

(
    df.write
    .mode("append")
    .partitionBy("ingest_date")
    .parquet(BRONZE_OUTPUT)
)

spark.stop()
