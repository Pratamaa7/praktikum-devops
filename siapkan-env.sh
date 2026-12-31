#!/usr/bin/env bash
# siapkan-env.sh - menyiapkan konfigurasi environment secara IMPERATIVE
set -euo pipefail
ENVIRONMENTS="${ENVIRONMENTS:-staging production}"
for env in $ENVIRONMENTS; do
  mkdir -p "deploy/$env"
  printf 'APP_PORT=8080\nIMAGE=sentra:1.0.0\n' > "deploy/$env/app.env"
  echo "disiapkan: deploy/$env/app.env"
done
