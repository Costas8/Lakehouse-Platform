import os
from pyspark.sql.functions import count, current_timestamp
from utils.spark_session import get_spark, jdbc_options

DATA_ROOT = os.environ["DATA_ROOT"]
SILVER_INPUT = f"{DATA_ROOT}/silver/posts"
GOLD_OUTPUT = f"{DATA_ROOT}/gold/user_post_metrics"

spark = get_spark("gold_aggregate")

silver = spark.read.parquet(SILVER_INPUT)

gold = (
    silver
    .groupBy("user_id")
    .agg(count("*").alias("post_count"))
    .withColumn("computed_at", current_timestamp())
)

print("===== GOLD DATA PREVIEW =====")
print("ROW COUNT:", gold.count())
gold.orderBy("user_id").show(truncate=False)
print("===== END GOLD DATA =====")

gold.write.mode("overwrite").parquet(GOLD_OUTPUT)

gold.write \
    .format("jdbc") \
    .options(**jdbc_options()) \
    .option("dbtable", "analytics.user_post_metrics") \
    .mode("overwrite") \
    .save()

spark.stop()
