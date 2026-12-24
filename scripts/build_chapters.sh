#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
repo_dir=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/contents" "$work/pdfs"
cp latex/*.tex latex/.latexmkrc "$work/"
for style in latex/*.sty; do
  if [[ -f "$style" ]]; then cp "$style" "$work/"; fi
done
cp latex/contents/*.tex "$work/contents/"
ln -s "$repo_dir/latex/Bibliography" "$work/"
if [[ -d latex/figure ]]; then ln -s "$repo_dir/latex/figure" "$work/"; fi
cd "$work/contents"
for chapter in *.tex; do
  latexmk -r ../.latexmkrc "$chapter"
  cp "${chapter%.tex}.pdf" ../pdfs/
done
destination="$repo_dir/build/pdf/chapters"
mkdir -p "$destination"
cp ../pdfs/*.pdf "$destination/"
for pdf in "$destination"/*.pdf; do
  if [[ ! -f "../pdfs/${pdf##*/}" ]]; then
    rm -- "$pdf"
  fi
done
