data "archive_file" "example" {
  type        = "zip"
  source_file = "${path.module}/src/lambda_function.py"
  output_path = "${path.module}/lambda.zip"
}



resource "aws_lambda_function" "th_lamda" {
  filename      = data.archive_file.example.output_path
  function_name = "thumbnail-terraform"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  code_sha256   = data.archive_file.example.output_base64sha256
  memory_size   = 512
  runtime =   "python3.13"
  timeout      = 30
  layers        = [var.layer_arn]
  environment {
    variables = {
      DEST_BUCKET = var.dest_bucket
      TOPIC_ARN  = aws_sns_topic.thumbnail.arn
    }
  }

  tags = {
    type = "terraform"
    project = "thumbnail"
  }
}

