# aws-pl-sql

Short example that provisions Amazon RDS for Oracle, creates a PL/SQL stored procedure, and runs a minimal data test with cursor-based aggregation.

Quickstart (copy/paste):

```bash
# IMPORTANT: infra-up may take 15-40+ minutes while RDS Oracle is created.
./scripts/infra-up.sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip==26.0.1
python -m pip install -r requirements.txt
python app/create_proc.py
# Optional cleanup when done:
./scripts/infra-down.sh
```

## What This Creates

- Amazon RDS for Oracle Standard Edition 2 (`oracle-se2`)
- Dedicated VPC with two public subnets and internet gateway
- Security Group opening TCP 1521 to your current public IP
- DB subnet group using the two created subnets

## Prerequisites

- AWS credentials configured for your target account
- Python 3.10+
- macOS + Homebrew (for automatic install of missing `terraform` and `aws` from infra scripts)

## Bring Infra Up

```bash
./scripts/infra-up.sh
```

This writes connection settings into `.env.rds` and auto-installs missing `terraform`/`aws` on macOS when possible.
RDS Oracle provisioning is slow by default and often takes 15-40+ minutes.
After create completes, view the DB in AWS Console (same account/region): https://us-east-1.console.aws.amazon.com/rds/home?region=us-east-1#databases:

If you cancel `infra-up` with Ctrl-C:

1. Wait 1-2 minutes for Terraform to exit cleanly.
2. Re-run `./scripts/infra-up.sh`.
3. If state/resources look inconsistent, run `./scripts/infra-down.sh` and then `./scripts/infra-up.sh`.

## First Python Test (Procedure + Table + Cursor Aggregate)

One-time setup:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip==26.0.1
python -m pip install -r requirements.txt
```

Create/run test (repeatable):

```bash
python app/create_proc.py
```

If you see `Missing required environment variable: DB_HOST` (or missing `.env.rds`), run `./scripts/infra-up.sh` first.

What the script does:

- Creates/replaces procedure `hello_aws_plsql`
- Creates table `sales_demo`
- Inserts sample rows
- Uses a cursor to fetch grouped aggregates (`COUNT`, `SUM`, `AVG`)

Expected output (sample):

```text
Hello Bikram from Amazon RDS for Oracle
Aggregated sales by category:
- books: rows=2, total=34.50, avg=17.25
- cloud: rows=2, total=150.00, avg=75.00
- snacks: rows=1, total=8.75, avg=8.75
```

## Tear Infra Down

```bash
./scripts/infra-down.sh
```

## Notes

- RDS for Oracle is not free-tier in most cases. Tear down promptly when done.
- For team/shared usage, replace the dynamic IP rule with a stricter known CIDR range.
