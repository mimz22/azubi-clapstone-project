output "api_gateway_url" {
  description = "Invoke URL for the API Gateway endpoint"
  value       = module.api-gateway.rest_api_endpoint
}

output "frontend_url" {
  description = "URL of the hosted frontend website"
  value       = module.s3-static-site.static_site_endpoint
}

output "cloudfront_url" {
  description = "CloudFront distribution URL"
  value       = module.cloudfront.cloudfront_domain
}
