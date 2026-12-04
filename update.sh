#!/bin/bash
# Publish local edits to the live site: check, commit everything, push to main.
# Usage: ./update.sh ["commit message"]
set -euo pipefail
cd "$(dirname "$0")"

msg="${1:-Update site content}"
cv_pdf="assets/pdfs/cv/AmaneKubo_CV.pdf"

# 1. YAML must parse, or the GitHub Pages build fails.
if ! ruby --disable-gems -ryaml -e '(Dir["_data/*.yml"] + ["_config.yml"]).each { |f| YAML.load_file(f) }'; then
  echo "Error: a YAML file has a syntax error (see above). Nothing was pushed." >&2
  exit 1
fi

# 2. The public CV must not contain a phone number.
if command -v pdftotext >/dev/null && [ -f "$cv_pdf" ] &&
   pdftotext "$cv_pdf" - | grep -qE '0[0-9]{1,3}-[0-9]{2,4}-[0-9]{4}'; then
  echo "Error: $cv_pdf looks like it contains a phone number. Nothing was pushed." >&2
  exit 1
fi

# 3. Commit and push.
git add -A
if git diff --cached --quiet; then
  echo "No changes to publish."
  exit 0
fi
git status --short
git commit -q -m "$msg"
git push
echo "Pushed. The live site updates in a few minutes: https://okomenama.github.io"
