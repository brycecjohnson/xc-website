#!/bin/bash

# AWS S3 Static Website Deployment Script
# Deploys the Skyview XC website to S3 and invalidates CloudFront cache
# 
# Prerequisites:
#   - AWS CLI installed and configured (aws configure)
#   - IAM permissions limited to this bucket and distribution (see CLAUDE.md)
#
# Usage: 
#   bash scripts/deploy-s3.sh
#   or: npm run deploy-s3
#
# Environment variables (optional - defaults shown below)

# Stop on the first error, unset variable or failed pipeline
set -euo pipefail

BUCKET_NAME="${BUCKET_NAME:-skyview-xc-team}"
REGION="${AWS_REGION:-us-east-1}"
CLOUDFRONT_DISTRIBUTION_ID="${CLOUDFRONT_DISTRIBUTION_ID:-E31P5TNTOVU0J5}"
CLOUDFRONT_DOMAIN="${CLOUDFRONT_DOMAIN:-d9mvm5wuesb39.cloudfront.net}"

echo "🚀 Deploying to AWS S3..."

# Create the bucket only if AWS says it doesn't exist (404). Any other failure,
# such as expired credentials or no access (403), stops the deploy.
if ! HEAD_ERROR=$(aws s3api head-bucket --bucket "$BUCKET_NAME" 2>&1 >/dev/null); then
    if [[ "$HEAD_ERROR" != *"(404)"* ]]; then
        echo "❌ Could not check bucket $BUCKET_NAME: $HEAD_ERROR" >&2
        exit 1
    fi

    echo "Creating bucket $BUCKET_NAME..."
    aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION"
    
    # Enable static website hosting
    aws s3 website "s3://$BUCKET_NAME/" --index-document index.html --error-document error.html
    
    # Set bucket policy for public read access
    aws s3api put-bucket-policy --bucket "$BUCKET_NAME" --policy '{
        "Version": "2012-10-17",
        "Statement": [
            {
                "Sid": "PublicReadGetObject",
                "Effect": "Allow",
                "Principal": "*",
                "Action": "s3:GetObject",
                "Resource": "arn:aws:s3:::'$BUCKET_NAME'/*"
            }
        ]
    }'
fi

# Sync newsletters folder
aws s3 sync newsletters/ "s3://$BUCKET_NAME/newsletters/" --delete

# Sync styles folder
aws s3 sync styles/ "s3://$BUCKET_NAME/styles/" --delete

# Sync scripts folder (only client-side JS)
aws s3 cp scripts/theme-toggle.js "s3://$BUCKET_NAME/scripts/theme-toggle.js"

# Upload all HTML files, and the PDFs they link to, in root directory
for file in *.html *.pdf; do
    if [ -f "$file" ]; then
        echo "Uploading $file..."
        aws s3 cp "$file" "s3://$BUCKET_NAME/$file"
    fi
done

# Invalidate CloudFront cache to show new content immediately
echo "🔄 Invalidating CloudFront cache..."
aws cloudfront create-invalidation --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" --paths "/*" > /dev/null

echo "✅ Deployment complete!"
echo "🌐 S3 Website URL: http://$BUCKET_NAME.s3-website-$REGION.amazonaws.com"
echo "🔒 HTTPS Website URL: https://$CLOUDFRONT_DOMAIN"
echo "📄 HTTPS Newsletter URL: https://$CLOUDFRONT_DOMAIN/newsletters/week4-newsletter.html"
echo ""
echo "⚡ Note: CloudFront may take 5-15 minutes to fully propagate changes globally."