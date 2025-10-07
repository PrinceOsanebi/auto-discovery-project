#!/bin/bash
set -e  # Exit the script immediately if any command fails

# Define variables for the S3 bucket, AWS region, and AWS CLI profile
BUCKET_NAME="pmo-remote-state"
AWS_REGION="eu-west-1"
AWS_PROFILE="pmo-admin"

# Inform the user that we are checking if the S3 bucket already exists
echo "Checking if bucket $BUCKET_NAME exists in $AWS_REGION with profile $AWS_PROFILE"

# Check if the bucket exists using AWS CLI; if it exists, skip creation
if aws s3api head-bucket --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" 2>/dev/null; then
  echo "Bucket $BUCKET_NAME already exists, skipping creation."
else
  # If the bucket does not exist, create it in the specified region
  echo "Creating S3 bucket: $BUCKET_NAME in $AWS_REGION"
  aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$AWS_REGION" --profile "$AWS_PROFILE" \
    --create-bucket-configuration LocationConstraint="$AWS_REGION"
  echo "Bucket created."
fi

# Enable versioning on the S3 bucket to keep track of state file changes
echo "Enabling versioning on bucket: $BUCKET_NAME"
aws s3api put-bucket-versioning --bucket "$BUCKET_NAME" --region "$AWS_REGION" --profile "$AWS_PROFILE" \
  --versioning-configuration Status=Enabled

# # Inform the user that Vault and Jenkins will now be provisioned using Terraform
# echo "Creating Vault and Jenkins Server with Terraform"
# cd vault-jenkins  # Change directory to the vault-jenkins Terraform module

# # Export AWS environment variables so Terraform can use them without specifying each time
# export AWS_PROFILE=$AWS_PROFILE
# export AWS_REGION=$AWS_REGION

# # Initialize Terraform (downloads providers and sets up backend)
# terraform init

# # Format Terraform code to maintain consistent style
# terraform fmt --recursive

# # Validate the Terraform configuration to ensure syntax and structure are correct
# terraform validate

# # Apply the Terraform configuration automatically without asking for approval
# terraform apply -auto-approve
