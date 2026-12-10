# Session Log
- **Current Step:** Step 4 Complete — Provisioned DynamoDB table `event-rsvp-counts` (`pk` + `sk` composite keys, `PAY_PER_REQUEST`) in `infra/dynamodb.tf`; all 11 Vitest checks passing (`0` Trivy misconfigurations).
- **Next Step:** Step 5 (TDD) — Write failing `infra/tests/rds.test.ts`, then provision the RDS MySQL instance + security group (`infra/rds.tf`) and seed the `events` table.
