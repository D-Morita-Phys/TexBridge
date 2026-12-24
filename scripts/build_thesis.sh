#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_dir="$(cd -- "$script_dir/.." && pwd)"
cd "$repo_dir/latex"
latexmk main.tex
mkdir -p "$repo_dir/build/pdf"
cp main.pdf "$repo_dir/build/pdf/thesis.pdf"
