#REST API
resource "aws_api_gateway_rest_api" "text_to_speech_api" {
    name = var.api_gateway_name
    description = "REST API for Text-to-Speech Lambda"
}

#Resource /synthesize
resource "aws_api_gateway_resource" "synthesize" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    parent_id = aws_api_gateway_rest_api.text_to_speech_api.root_resource_id
    path_part = "synthesize"
}

#Method 
resource "aws_api_gateway_method" "post_synthesize" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = "POST"
    authorization = "NONE"
}

#Method response (POST)
resource "aws_api_gateway_method_response" "post_response" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = aws_api_gateway_method.post_synthesize.http_method
    status_code = "200"

    response_parameters = {
        "method.response.header.Access-Control-Allow-Origin" = true
    }
}

#Lamba Integration
resource "aws_api_gateway_integration" "lambda_integration" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = aws_api_gateway_method.post_synthesize.http_method
    integration_http_method = "POST"
    type = "AWS_PROXY"
    uri = var.lambda_invoke_arn
}



#CORS
resource "aws_api_gateway_method" "options" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = "OPTIONS"
    authorization = "NONE"
}

#Method response (OPTIONS)
resource "aws_api_gateway_method_response" "options_response" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = aws_api_gateway_method.options.http_method
    status_code = "200"

    response_models = {
        "application/json" = "Empty"
    }

    response_parameters = {
        "method.response.header.Access-Control-Allow-Headers" = true
        "method.response.header.Access-Control-Allow-Methods" = true
        "method.response.header.Access-Control-Allow-Origin"  = true
    }
}

#Integration (OPTIONS)
resource "aws_api_gateway_integration" "options_integration" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = aws_api_gateway_method.options.http_method
    type = "MOCK"
    passthrough_behavior = "WHEN_NO_MATCH"
    
    request_templates = {
        "application/json" = "{\"statusCode\": 200}"
    }
}

#Integration response
resource "aws_api_gateway_integration_response" "options_integration_response" {
    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id
    resource_id = aws_api_gateway_resource.synthesize.id
    http_method = aws_api_gateway_method.options.http_method
    status_code = aws_api_gateway_method_response.options_response.status_code

    response_parameters = {
        "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
        "method.response.header.Access-Control-Allow-Methods" = "'OPTIONS,POST'"
        "method.response.header.Access-Control-Allow-Origin"  = "'*'"
    }
    
    depends_on = [aws_api_gateway_integration.options_integration]
}

#Deployment 
resource "aws_api_gateway_deployment" "deployment" {
    depends_on = [
        aws_api_gateway_integration.lambda_integration,
        aws_api_gateway_integration.options_integration,
        aws_api_gateway_method_response.options_response,
        aws_api_gateway_integration_response.options_integration_response
    ]

    rest_api_id = aws_api_gateway_rest_api.text_to_speech_api.id

    triggers = {
        redeployment = sha1(jsonencode([
            aws_api_gateway_resource.synthesize.id,
            aws_api_gateway_method.post_synthesize.id,
            aws_api_gateway_method.options.id,
            aws_api_gateway_integration.lambda_integration.id,
            aws_api_gateway_integration.options_integration.id,
            aws_api_gateway_integration_response.options_integration_response.id,
        ]))
    }

    lifecycle {
        create_before_destroy = true
    }
}

#Stage 
resource "aws_api_gateway_stage" "prod" {
    deployment_id = aws_api_gateway_deployment.deployment.id
    rest_api_id   = aws_api_gateway_rest_api.text_to_speech_api.id
    stage_name    = "prod"
}


