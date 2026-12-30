import io
import os
from urllib.parse import unquote_plus

import boto3
from botocore.config import Config
from PIL import Image, ImageOps

REGION = os.environ["AWS_REGION"]
DEST_BUCKET = os.environ["DEST_BUCKET"]   # S3-2
TOPIC_ARN = os.environ["TOPIC_ARN"]

s3 = boto3.client(
    "s3",
    region_name=REGION,
    endpoint_url=f"https://s3.{REGION}.amazonaws.com",
    config=Config(signature_version="s3v4", s3={"addressing_style": "virtual"}),
)
sns = boto3.client("sns")

def lambda_handler(event, context):
    for record in event["Records"]:
        source_bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])

        # Safety: never write back into the source bucket
        if source_bucket == DEST_BUCKET:
            continue
        if not key.lower().endswith((".jpg", ".jpeg", ".png")):
            print(f"Skipped: {key}")
            continue

        # 1. Read the original
        body = s3.get_object(Bucket=source_bucket, Key=key)["Body"].read()

        # 2. Resize
        img = Image.open(io.BytesIO(body))
        fmt = img.format
        img = ImageOps.exif_transpose(img)
        img.thumbnail((200, 200))

        out = io.BytesIO()
        img.save(out, format=fmt)

        # 3. Save to S3-2
        s3.put_object(
            Bucket=DEST_BUCKET,
            Key=key,
            Body=out.getvalue(),
            ContentType=Image.MIME[fmt],
        )

        # 4. Pre-signed URL, valid for 15 minutes
        url = s3.generate_presigned_url(
            "get_object",
            Params={"Bucket": DEST_BUCKET, "Key": key},
            ExpiresIn=900,
        )

        # 5. Publish to SNS
        sns.publish(
            TopicArn=TOPIC_ARN,
            Subject="New thumbnail is ready",
            Message=f"File: {key}\n\nDownload (valid 15 minutes):\n{url}",
        )
