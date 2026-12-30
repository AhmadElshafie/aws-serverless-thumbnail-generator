resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.th_lamda.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::ahmed-elshafie-latee-first-bucket"
}

resource "aws_s3_bucket_notification" "trigger" {
  bucket = "ahmed-elshafie-latee-first-bucket"

  lambda_function {
    lambda_function_arn = aws_lambda_function.th_lamda.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "images/"
  }

  depends_on = [aws_lambda_permission.allow_s3]
}