#!/usr/bin/env bash
# provision.sh - menyediakan infrastruktur (OpenTofu/Terraform), lalu mengonfigurasinya (Ansible).
#   ./provision.sh                  apply meminta konfirmasi "yes"
#   AUTO_APPROVE=1 ./provision.sh   tanpa konfirmasi (hanya untuk lab atau CI setelah plan diperiksa)
#   IAC=terraform ./provision.sh    memakai Terraform
set -euo pipefail
cd "$(dirname "$0")"
IAC="${IAC:-tofu}"
APPROVE=""
[ "${AUTO_APPROVE:-0}" = "1" ] && APPROVE="-auto-approve"

echo "== [1/2] Provisioning: $IAC apply"
"$IAC" -chdir=infra init -input=false >/dev/null
"$IAC" -chdir=infra apply -input=false $APPROVE

echo "== [2/2] Konfigurasi: ansible-playbook"
cd ansible
ansible-playbook site.yml
