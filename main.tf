provider "aws" {
  region = "us-east-1"
}

module "lambda-polly" {
  source = "./modules/lambda-polly"
  audio_bucket_name = "mimz-audio-bucket"
}

module "api-gateway" {
  source = "./modules/api-gateway"
  api_gateway_name = "text-to-speech-api"
  lambda_invoke_arn = module.lambda-polly.lambda_invoke_arn
}

module "s3-static-site" {
  source          = "./modules/s3-static-site"
  bucket_name     = "tts-azubi-project-mimi-018"
  api_gateway_url = module.api-gateway.rest_api_endpoint
}

module "cloudfront" {
  source              = "./modules/cloudfront"
  bucket_domain_name  = module.s3-static-site.static_site_bucket_domain
  bucket_id           = module.s3-static-site.static_site_bucket_name
  bucket_arn          = module.s3-static-site.static_site_bucket_arn
  price_class         = "PriceClass_100"
  default_root_object = "index.html"
}