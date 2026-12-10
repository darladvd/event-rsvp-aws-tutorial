# Terraform Infrastructure for AWS Full-Stack RSVP App

This folder provisions the complete serverless AWS architecture from Darla's [AWS Full Stack Tutorial](https://www.youtube.com/watch?v=nvNqfgojocs) using Infrastructure as Code (Terraform) instead of manual AWS Console clicks.

## What Gets Created
- **S3 + CloudFront (`main.tf`, `cloudfront.tf`)**: Private S3 bucket secured with Origin Access Control (OAC) serving the static frontend over HTTPS.
- **DynamoDB (`dynamodb.tf`)**: On-demand `event-rsvp-counts` table (`pk` and `sk` keys) for attendee RSVPs and Yes/No counts.
- **RDS MySQL (`rds.tf`)**: Free-Tier `db.t3.micro` MySQL 8.0 database (`events_db`) for static event details.
- **Lambda + API Gateway (`lambda.tf`, `apigateway.tf`)**: Node.js 22.x backend function wired to an HTTP API with CORS and 5 REST routes.

## Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform) (`>= 1.5.0`)
- [AWS CLI](https://aws.amazon.com/cli/) configured (`aws configure`)
- Node.js (`>= 20`) and `pnpm` (or `npm`)
## Quick Start

1. **Stage the Lambda deployment bundle:**
   ```bash
   mkdir -p infra/.build/lambda
   cp index.js package.json infra/.build/lambda/
   pnpm --dir infra/.build/lambda install --prod --node-linker=hoisted
   ```

2. **Initialize and deploy AWS resources:**
   *(Optional: edit `infra/variables.tf` if you want `ap-southeast-1` instead of `us-east-2`.)*
   ```bash
   cd infra
   terraform init
   terraform apply
   ```

3. **Seed the MySQL `events` table:**
   ```bash
   node scripts/seed-db.mjs
   ```

4. **Connect the frontend to your live API Gateway URL:**
   Copy `api_gateway_url` from `terraform output`, paste it into `API_BASE_URL` at the top of `../utils.js`, and re-run `terraform apply` to upload the updated file to S3.

5. **Run the Vitest infrastructure suite:**
   ```bash
   pnpm install
   pnpm test
   ```

## Clean Up (Avoid Ongoing Charges)
```bash
cd infra
terraform destroy
```
