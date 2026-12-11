#!/usr/bin/env bash
set -euo pipefail

npm install --global --cache /tmp/codex-npm-cache @openai/codex
rm -rf /tmp/codex-npm-cache
