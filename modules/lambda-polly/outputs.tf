output "lambda_invoke_arn" {
    value = aws_lambda_function.text_to_speech.invoke_arn
}