#!/usr/bin/env bash
set -euo pipefail

print_recovery_hint() {
  echo ""
  echo "Interrupt detected. Oracle RDS creation often takes 15-40+ minutes." >&2
  echo "Recovery: wait 1-2 minutes, then rerun ./scripts/infra-up.sh." >&2
  echo "If state/resources look inconsistent, run ./scripts/infra-down.sh, then ./scripts/infra-up.sh." >&2
}

trap 'print_recovery_hint' INT

print_attention_banner() {
  # Amber warning color (#D97706), similar to high-visibility CLI warnings.
  local color='\033[38;2;217;119;6m'
  local bold='\033[1m'
  local reset='\033[0m'

  printf "\n${bold}${color}==> Heads-up:${reset}${color} Oracle RDS provisioning usually takes 15-40+ minutes.${reset}\n"
  printf "${color}==> Avoid Ctrl-C unless needed. If interrupted, rerun ./scripts/infra-up.sh.${reset}\n\n"
}

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="$ROOT_DIR/infra"

"$ROOT_DIR/scripts/bootstrap-deps.sh" terraform aws

MY_IP="$(curl -fsSL https://checkip.amazonaws.com || true)"
if [[ -n "$MY_IP" ]]; then
  ALLOWED_CIDR="${MY_IP}/32"
else
  ALLOWED_CIDR="0.0.0.0/0"
fi

echo "Using allowed_cidr=$ALLOWED_CIDR"

print_attention_banner

cd "$INFRA_DIR"
terraform init
terraform apply -auto-approve -var "allowed_cidr=$ALLOWED_CIDR"

DB_HOST="$(terraform output -raw db_endpoint)"
DB_PORT="$(terraform output -raw db_port)"
DB_SERVICE="$(terraform output -raw db_name)"
DB_USER="$(terraform output -raw db_username)"
DB_PASSWORD="$(terraform output -raw db_password)"

cat > "$ROOT_DIR/.env.rds" <<EOF
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
DB_SERVICE=$DB_SERVICE
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
EOF

echo "Wrote connection values to $ROOT_DIR/.env.rds"
