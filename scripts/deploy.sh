#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

printf '\n━━━ pl-sql-aws · Oracle RDS + PL/SQL pipeline ━━━\n\n'
printf 'Provisions an Oracle RDS instance on AWS (~$0.20/hr).\n'
printf 'Provisioning takes 15-40 minutes and cannot be safely interrupted.\n\n'
read -rp 'Proceed? (y/N): ' _ans
[[ "${_ans:-n}" =~ ^[Yy] ]] || { echo 'Aborted.'; exit 0; }

exec "$ROOT_DIR/scripts/infra-up.sh"
