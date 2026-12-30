# AWS Serverless Thumbnail Generator

Terraform project that creates a thumbnail for each image uploaded to S3 and sends an email with a download link.

![Architecture](docs/architecture.jpeg)

## How it works

1. An image is uploaded under `images/` in the source bucket.
2. S3 invokes the Lambda function.
3. Lambda resizes the image and saves it to the destination bucket.
4. Lambda publishes a presigned URL (valid for 15 minutes) to SNS, which emails it.

## Layout

| Path | Contents |
|---|---|
| `*.tf` | Terraform: IAM, Lambda, S3 trigger, SNS, backend |
| `src/` | Lambda source code |
| `policies/` | IAM policy documents |
| `docs/` | Architecture diagram |

## Deploy

The source bucket, destination bucket and Pillow layer must already exist. Bucket names and ARNs in `s3.tf`, `backend.tf` and `policies/permissions.json` are specific to one account, so change them for yours.

Create `terraform.tfvars`:

```hcl
dest_bucket        = "your-destination-bucket"
layer_arn          = "arn:aws:lambda:REGION:ACCOUNT:layer:NAME:VERSION"
notification_email = "you@example.com"
```

Then run:

```bash
terraform init
terraform apply
```

Confirm the SNS subscription from the email you receive.
