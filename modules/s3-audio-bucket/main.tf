resource "aws_s3_bucket" "tts_audio" {
    bucket = var.s3_audio_bucket
    force_destroy = true

    tags = {
        Name        = "tts_audio"
        Environment = var.environment
    }
}

#Bucket Versioning#
resource "aws_s3_bucket_versioning" "tts_audio" {
    bucket = aws_s3_bucket.tts_audio.id

    versioning_configuration {
        status = "Enabled"
    }
}

#CORS policy#
resource "aws_s3_bucket_cors_configuration" "tts_audio" {
    bucket = aws_s3_bucket.tts_audio.id

    cors_rule {
        allowed_methods = ["GET"]
        allowed_origins = ["*"]
        allowed_headers = ["*"]
        expose_headers  = ["Etag"]
        max_age_seconds = 3000
    }
}

#Public Access Block#
resource "aws_s3_bucket_public_access_block" "tts_audio" {
    bucket = aws_s3_bucket.tts_audio.id

    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
}

#Server-side Encryption#
resource "aws_s3_bucket_server_side_encryption_configuration" "tts_audio" {
    bucket = aws_s3_bucket.tts_audio.id

    rule {
        apply_server_side_encryption_by_default {
            sse_algorithm = "AES256"
        }
    }
}

#Lifecycle Expiration#
rule {
    id     = "expire-audio"
    status = "Enabled"

    expiration {
        days = 30
    }
}

 #Outputs#
 output "audio_bucket_name" {
    description = "The name of the S3 bucket for storing synthesized audio files"
    value       = aws_s3_bucket.tts_audio.bucket
 }

 output "audio_bucket_arn" {
    description = "The ARN of the S3 bucket for storing synthesized audio files"
    value       = aws_s3_bucket.tts_audio.arn
 }
