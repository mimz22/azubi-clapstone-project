# AWS Text-to-Speech Application

A serverless text-to-speech application built with AWS services and Terraform.

## Architecture

- **Frontend**: Static website hosted on S3 with CloudFront CDN
- **API**: AWS API Gateway with Lambda integration
- **Text-to-Speech**: AWS Polly service
- **Storage**: S3 bucket for audio files
- **Infrastructure**: Terraform for IaC

## Architecture Diagram
![Architecture Diagram](./architecture_diagram/Capstone%20Project%20Mimi-Page-1.drawio.png)

## Features

- Convert text to speech using AWS Polly
- Multiple voice options (Joanna, Matthew, Ivy, Justin)
- Audio playback and download
- Responsive web interface
- Serverless architecture

## Prerequisites

- AWS CLI configured
- Terraform installed
- AWS account with appropriate permissions

## Deployment

1. Clone the repository
2. Navigate to the Terraform directory
3. Initialize Terraform:
   ```bash
   terraform init
   ```
4. Deploy the infrastructure:
   ```bash
   terraform apply
   ```

## Usage

1. Visit the CloudFront URL provided in Terraform outputs
2. Enter text in the textarea
3. Select a voice from the dropdown
4. Click "Convert to Speech"
5. Play or download the generated audio

## Infrastructure Components

### Modules

- `lambda-polly`: Lambda function for text-to-speech processing
- `api-gateway`: REST API with CORS configuration
- `s3-static-site`: Static website hosting
- `cloudfront`: CDN distribution

### AWS Services Used

- AWS Lambda
- AWS Polly
- AWS S3
- AWS API Gateway
- AWS CloudFront
- AWS IAM

## Outputs

- `cloudfront_url`: Main application URL
- `api_gateway_url`: API endpoint
- `frontend_url`: S3 website URL

## Clean Up

To destroy all resources:
```bash
terraform destroy
```