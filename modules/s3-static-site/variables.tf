variable "bucket_name" {
    description = "Name of the S3 for the static website"
    type        = string
}

variable "api_gateway_url" {
    description = "API Gateway URL for the text-to-speech service"
    type        = string
}