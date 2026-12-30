#!/bin/bash
set -euo pipefail
umask 077

root=$(cd -- "$(dirname -- "$0")" && pwd -P)
if [[ $# != 1 || ! -f "$1" ]]; then
  printf 'Usage: bash build.sh /private/path/to/plans.html\n' >&2
  exit 2
fi

input_dir=$(cd -- "$(dirname -- "$1")" && pwd -P)
if [[ "$input_dir" == "$root" || "$input_dir" == "$root/"* ]]; then
  printf 'Keep the plaintext input outside the repository.\n' >&2
  exit 2
fi
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
cp -- "$input_dir/$(basename -- "$1")" "$temp/index.html"
cd -- "$temp"

if [[ -n "${STATICRYPT_BIN:-}" ]]; then
  builder=("$STATICRYPT_BIN")
else
  builder=(npx --yes --ignore-scripts staticrypt@3.5.4)
fi
"${builder[@]}" index.html --config false --directory encrypted --remember=false \
  --template-title 'Avalon Vitality — Growth Plans' \
  --template-instructions 'Enter the shared password to read.' \
  --template-button 'Open plans' \
  --template-error 'That password did not open the plans.' \
  --template-color-primary '#5c412d' --template-color-secondary '#ebdfcb'

node --input-type=module - "$root/index.html" <<'JS'
import { readFileSync, renameSync, writeFileSync } from 'node:fs';
const html = readFileSync('encrypted/index.html', 'utf8');
if (!html.includes('id="staticrypt-form"') || !html.includes('</head>')) {
  throw new Error('StatiCrypt did not generate the expected login page.');
}
writeFileSync('encrypted/publish.html', html.replace(
  '</head>', '    <meta name="robots" content="noindex,nofollow,noarchive">\n    </head>',
));
writeFileSync(process.argv[2] + '.new', readFileSync('encrypted/publish.html'), { flag: 'wx', mode: 0o644 });
renameSync(process.argv[2] + '.new', process.argv[2]);
JS
