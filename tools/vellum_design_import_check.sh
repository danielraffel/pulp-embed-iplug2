#!/usr/bin/env bash
set -euo pipefail

input=${1:?DesignIR input is required}
sdk=${VELLUM_SDK_DIR:-}
if [[ -z "$sdk" ]]; then
  echo "VELLUM_SDK_DIR is required for the Vellum design-import check" >&2
  exit 1
fi
emit="$sdk/bin/vellum-design-emit"
if [[ ! -x "$emit" ]]; then
  echo "Vellum SDK has no executable vellum-design-emit: $emit" >&2
  exit 1
fi
[[ -s "$input" ]] || { echo "DesignIR input is missing or empty: $input" >&2; exit 1; }
out=$(mktemp "${TMPDIR:-/tmp}/vellum-import.XXXXXX.cpp")
trap 'rm -f "$out"' EXIT
"$emit" --source-type design-ir --input "$input" --emit cpp --output "$out" --strict-fidelity
[[ -s "$out" ]] || { echo "Vellum emitted an empty design" >&2; exit 1; }
echo "Vellum design import passed: $input"
