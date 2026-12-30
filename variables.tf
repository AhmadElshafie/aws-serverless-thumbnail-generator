variable "region" {
  type        = string
  description = "AWS region for the web server"
  default     = "us-north-1"
}

variable "dest_bucket" {
  type        = string
  description = "Name of the S3 bucket for the backend"
  default     = ""
}

variable "topic_arn" {
  type        = string
  description = "ARN of the SNS topic for notifications"
  default     = ""
}

variable "layer_arn" {
  type        = string
  description = "ARN of the Lambda layer for the function"
  default     = ""
}


variable "notification_email" {
  type        = string
  description = "Email address that receives thumbnail notifications"
}
