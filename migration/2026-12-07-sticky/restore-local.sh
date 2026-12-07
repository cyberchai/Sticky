#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ]; then
  echo "Usage: bash restore-local.sh /path/to/sticky-recovery-password.txt [destination-directory]" >&2
  exit 1
fi
backup_dir="$(cd "$(dirname "$0")" && pwd)"
restore_dir="${2:-$(cd "$backup_dir/../.." && pwd)}"
restore_tmp="$(mktemp -d)"
trap 'rm -rf "$restore_tmp"' EXIT
(cd "$backup_dir" && shasum -a 256 -c SHA256SUMS)
cat "$backup_dir"/sticky-local.tar.gz.enc.part* > "$restore_tmp/backup.enc"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 \
  -in "$restore_tmp/backup.enc" -out "$restore_tmp/backup.tar.gz" -pass "file:$1"
mkdir -p "$restore_dir"
tar -xzf "$restore_tmp/backup.tar.gz" -C "$restore_dir"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 \
  -in "$backup_dir/postgres-logical.sql.enc" -out "$restore_dir/.data/postgres-logical.sql" -pass "file:$1"
echo "Restored Sticky local files to $restore_dir"
