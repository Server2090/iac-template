#!/usr/bin/env bash
# scripts/test.sh — the full test, in order. Stops at the first failure.
# Run it from the repo folder on your laptop VM:
#
#   ./scripts/test.sh                 # asks for the sudo password on each run
#   ./scripts/test.sh -K -v           # any extra options go to every ansible-playbook
#
# Unix style: this script does no work itself; it just chains small tools.
set -euo pipefail

echo "== 1. Lint: is the YAML and Ansible code clean?"
yamllint .
ansible-lint

echo "== 2. Syntax check"
ansible-playbook site.yml --syntax-check "$@"

echo "== 3. Apply"
ansible-playbook site.yml "$@"

echo "== 4. Apply again: must change NOTHING (idempotence)"
ansible-playbook site.yml "$@" | tee /tmp/second-run.txt
grep -q "changed=0.*failed=0" /tmp/second-run.txt

echo "== 5. Verify the real server state"
ansible-playbook tests/verify.yml "$@"

echo "ALL TESTS PASSED"
