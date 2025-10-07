#!/bin/bash
set -e  # Exit the script immediately if any command fails

# # Inform the user that the script will delete Jenkins and Vault servers
# echo "Deleting Jenkins and Vault server"
# cd vault-jenkins  # Change to the directory containing the Terraform configuration for Vault and Jenkins

# # Initialize Terraform (downloads providers and sets up backend)
# terraform init

# # Format Terraform files for consistency
# terraform fmt --recursive

# # Destroy the infrastructure without asking for manual confirmation
# terraform destroy -auto-approve

# Variables for the S3 bucket and AWS settings
BUCKET_NAME="pmo-remote-state"
AWS_REGION="eu-west-1"
AWS_PROFILE="pmo-admin"

# Check if the S3 bucket exists before attempting deletion
echo "Checking if bucket $BUCKET_NAME exists before deletion..."

if aws s3api head-bucket --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" 2>/dev/null; then
  # If the bucket exists, proceed with deleting its contents and the bucket itself
  echo "Bucket $BUCKET_NAME exists. Proceeding with deletion of objects and bucket..."

  # Notify the user that bucket content deletion is irreversible
  echo "Deleting all objects in $BUCKET_NAME. This process is irreversible..."

  # Retrieve all versions and delete markers from the bucket
  DELETE_LIST=$(aws s3api list-object-versions \
    --bucket "$BUCKET_NAME" \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION" \
    --output json)

  # Extract the objects to delete in a format usable by aws s3api delete-objects
  OBJECTS_TO_DELETE=$(echo "$DELETE_LIST" | jq '{
    Objects: (
      [.Versions[]?, .DeleteMarkers[]?]  # Combine versions and delete markers
      | map({Key: .Key, VersionId: .VersionId})
    ),
    Quiet: true
  }')

  # Count the number of objects found for deletion
  NUM_OBJECTS=$(echo "$OBJECTS_TO_DELETE" | jq '.Objects | length')

  # Delete objects only if there are any
  if [ "$NUM_OBJECTS" -gt 0 ]; then
    echo "Deleting $NUM_OBJECTS objects from bucket: $BUCKET_NAME..."
    aws s3api delete-objects \
      --bucket "$BUCKET_NAME" \
      --delete "$OBJECTS_TO_DELETE" \
      --region "$AWS_REGION" \
      --profile "$AWS_PROFILE"
    echo "Object deletion complete."
  else
    # If no objects found, skip deletion
    echo "No objects or versions found in $BUCKET_NAME."
  fi

  # Attempt to delete the empty bucket
  echo "Deleting bucket: $BUCKET_NAME..."
  aws s3api delete-bucket \
    --bucket "$BUCKET_NAME" \
    --region "$AWS_REGION" \
    --profile "$AWS_PROFILE"

  # Confirm successful deletion
  echo "Bucket $BUCKET_NAME deleted successfully."

else
  # Skip deletion if bucket does not exist
  echo "Bucket $BUCKET_NAME does not exist. Skipping deletion."
fi
