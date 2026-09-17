#!/usr/bin/env bash
set -euo pipefail

# Idempotent bootstrap for the AI Engineering Bootcamp Python environment.
# Safe to run repeatedly and on a bare checkout that has no manifest yet.

# 1. Install uv (fast Python package & virtualenv manager) system-wide so it is
#    always on PATH for every agent shell. Skipped when already present.
if ! command -v uv >/dev/null 2>&1; then
  echo "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh \
    | sudo env UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh
fi
uv --version

# 2. Install project dependencies when the repository defines them. Each branch
#    is idempotent; the final branch keeps setup green on an empty repo.
if [ -f uv.lock ] || [ -f pyproject.toml ]; then
  echo "Found pyproject.toml/uv.lock -> uv sync"
  uv sync
elif [ -f requirements.txt ]; then
  echo "Found requirements.txt -> uv venv + uv pip install"
  uv venv
  uv pip install -r requirements.txt
else
  echo "No Python manifest yet (pyproject.toml/requirements.txt); nothing to install."
fi
