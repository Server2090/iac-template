#!/usr/bin/env bash
# scripts/test.sh — the full test, in order. Stops at the first failure.
# Run it from the repo folder on the control node:  ./scripts/test.sh
set -euo pipefail

echo "== 1. Lint: is the YAML and Ansible code clean?"
yamllint .
ansible-lint

echo "== 2. Syntax check"
ansible-playbook site.yml --syntax-check

echo "== 3. Apply"
ansible-playbook site.yml

echo "== 4. Apply again: must change NOTHING (idempotence)"
ansible-playbook site.yml | tee /tmp/second-run.txt
grep -q "changed=0.*failed=0" /tmp/second-run.txt

echo "== 5. Verify the real server state"
ansible-playbook tests/verify.yml

echo "ALL TESTS PASSED"
