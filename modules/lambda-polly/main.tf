resource "aws_iam_role" "lambda_role" {
    name = "lambda-polly-role"
    
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Action = "sts:AssumeRole"
            Effect = "Allow"
            Principal = {
                Service = "lambda.amazonaws.com"
            }
        }]
    })
}

resource "aws_iam_role_policy" "lambda_policy" {
    name = "lambda-polly-policy"
    role = aws_iam_role.lambda_role.id
    
    policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
            {
                Effect = "Allow"
                Action = [
                    "logs:CreateLogGroup",
                    "logs:CreateLogStream",
                    "logs:PutLogEvents"
                ]
                Resource = "arn:aws:logs:*:*:*"
            },
            {
                Effect = "Allow"
                Action = [
                    "polly:SynthesizeSpeech"
                ]
                Resource = "*"
            },
            {
                Effect = "Allow"
                Action = [
                    "s3:PutObject",
                    "s3:GetObject"
                ]
                Resource = "arn:aws:s3:::${var.audio_bucket_name}/*"
            }
        ]
    })
}

data "archive_file" "lambda_zip" {
    type        = "zip"
    source_file = "${path.module}/lambda-polly.py"
    output_path = "${path.module}/lambda-polly.zip"
}

resource "aws_lambda_function" "text_to_speech" {
    filename         = data.archive_file.lambda_zip.output_path
    function_name    = "text-to-speech"
    role            = aws_iam_role.lambda_role.arn
    handler         = "lambda-polly.lambda_handler"
    runtime         = "python3.9"
    
    environment {
        variables = {
            AUDIO_BUCKET_NAME = var.audio_bucket_name
        }
    }
}

resource "aws_s3_bucket" "audio_bucket" {
    bucket = var.audio_bucket_name
}

resource "aws_lambda_permission" "api_gateway" {
    statement_id  = "AllowExecutionFromAPIGateway"
    action        = "lambda:InvokeFunction"
    function_name = aws_lambda_function.text_to_speech.function_name
    principal     = "apigateway.amazonaws.com"
}