#!/usr/bin/env bash
# Keep the manual path behind the same staging/tests/rollback gates as a main push.
set -euo pipefail
repo=nkhoit/spire-archive
gh workflow run deploy.yml --repo "$repo" --ref main
echo "Follow the staging and production results at https://github.com/$repo/actions/workflows/deploy.yml"
