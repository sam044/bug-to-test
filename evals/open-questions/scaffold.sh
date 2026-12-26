#!/usr/bin/env bash
# Creates sample-repo, with one commit, in the empty eval workspace.
set -euo pipefail

git init --quiet sample-repo
cd sample-repo
echo "sample file" > sample.txt
git add sample.txt
git -c user.name=Sample -c user.email=sample@example.com commit --quiet -m "Add sample file"
