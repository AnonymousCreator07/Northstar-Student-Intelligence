"""AWS Glue PySpark reference job. Inputs are contract-validated at the boundary."""
import sys
import boto3
import hashlib
import hmac
import json
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from pyspark.sql import functions as F
from pyspark.sql.types import DecimalType, IntegerType

args = getResolvedOptions(sys.argv, ["JOB_NAME", "SOURCE_PATH", "CURATED_PATH", "RUN_ID", "TOKEN_SECRET_ARN", "QUARANTINE_PATH"])
sc = SparkContext.getOrCreate()
glue = GlueContext(sc)
spark = glue.spark_session
job = Job(glue)
job.init(args["JOB_NAME"], args)

raw = (spark.read.option("header", True).option("mode", "PERMISSIVE")
       .csv(args["SOURCE_PATH"]))
required = {"source_student_id", "school_code", "term_code", "grade_level",
            "subject_code", "score_percent", "attendance_rate", "event_date"}
missing = required - set(raw.columns)
if missing:
    raise ValueError(f"Contract missing columns: {sorted(missing)}")

typed = (raw.withColumn("grade_level", F.col("grade_level").cast(IntegerType()))
         .withColumn("score_percent", F.col("score_percent").cast(DecimalType(5, 2)))
         .withColumn("attendance_rate", F.col("attendance_rate").cast(DecimalType(5, 4)))
         .withColumn("event_date", F.to_date("event_date", "yyyy-MM-dd")))
valid = (F.col("source_student_id").isNotNull() & F.col("school_code").isNotNull()
         & F.col("grade_level").between(0, 12) & F.col("event_date").isNotNull()
         & (F.col("score_percent").isNull() | F.col("score_percent").between(0, 100))
         & (F.col("attendance_rate").isNull() | F.col("attendance_rate").between(0, 1)))
good = typed.filter(valid).dropDuplicates(["source_student_id", "school_code", "term_code", "subject_code", "event_date"])
bad = typed.filter(~valid).withColumn("reject_reason", F.lit("required_or_range_validation"))

# Retrieve a high-entropy HMAC key from Secrets Manager using the Glue job role.
# Scope and rotate keys per environment; keep the re-identification map separately.
secret_text = boto3.client("secretsmanager").get_secret_value(SecretId=args["TOKEN_SECRET_ARN"])["SecretString"]
token_key = json.loads(secret_text)["hmac_key"].encode("utf-8")
def tokenize(school, source_id):
    payload = f"{school}:{source_id}".encode("utf-8")
    return hmac.new(token_key, payload, hashlib.sha256).hexdigest()
tokenize_udf = F.udf(tokenize)

curated = (good.withColumn("student_key", tokenize_udf("school_code", "source_student_id"))
           .drop("source_student_id")
           .withColumn("ingest_run_id", F.lit(args["RUN_ID"]))
           .withColumn("academic_year", F.concat(F.year("event_date"), F.lit("-"),
                      (F.year("event_date") + 1)))
           .withColumn("ingest_date", F.current_date()))

(curated.write.mode("append").format("parquet").partitionBy("school_code", "academic_year", "ingest_date")
 .save(args["CURATED_PATH"]))
bad_count = bad.count()
if bad_count:
    (bad.drop("source_student_id").write.mode("append").format("parquet")
     .save(args["QUARANTINE_PATH"]))
# Emit counts only; never include student identifiers in logs.
print(f"run_id={args['RUN_ID']} valid={good.count()} rejected={bad_count}")
job.commit()
