#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "=== Cleanup Scanner ==="

issues=0
warnings=0

read_manifest_files() {
  ruby -rjson -e '
    key = ARGV.fetch(0)
    data = JSON.parse(File.read(".harness/harness_manifest.json"))
    data.fetch(key).each { |file| puts file }
  ' "$1"
}

required_files=()
while IFS= read -r file; do
  required_files+=("$file")
done < <(read_manifest_files "cleanup_required_files")

for file in "${required_files[@]}"; do
  if [[ -f "$file" ]]; then
    echo "[OK] $file"
  else
    echo "[FAIL] Missing file: $file"
    issues=$((issues + 1))
  fi
done

if ruby scripts/harness-context.rb validate; then
  echo "[OK] Canonical state and generated continuity views are synchronized"
else
  echo "[FAIL] Structured harness state validation failed"
  issues=$((issues + 1))
fi

feature_state="$(ruby scripts/harness-context.rb cleanup-state)"
IFS='|' read -r active_ids_csv in_progress_count next_planned_id next_planned_name done_ids_csv active_dependency_ids_csv next_dependency_ids_csv <<< "$feature_state"

contains_csv() {
  local csv="$1"
  local needle="$2"
  [[ ",$csv," == *",$needle,"* ]]
}

echo "[OK] In-progress feature count: $in_progress_count"
if [[ -n "$next_planned_id" ]]; then
  echo "[OK] Next dependency-eligible feature: $next_planned_id $next_planned_name"
fi

base_url_state="$(python3 - <<'PY2'
from pathlib import Path

lines = Path('app/build.gradle.kts').read_text().splitlines()
current = None
debug = ''
release = ''
for raw_line in lines:
    stripped = raw_line.strip()
    if stripped == 'debug {':
        current = 'debug'
        continue
    if stripped == 'release {':
        current = 'release'
        continue
    if current and stripped.startswith('buildConfigField("String", "BASE_URL"'):
        parts = stripped.split('\\"')
        value = parts[1] if len(parts) > 1 else ''
        if current == 'debug':
            debug = value
        elif current == 'release':
            release = value
    if current and stripped == '}':
        current = None
print(f'{debug}|{release}')
PY2
)"
IFS='|' read -r debug_base_url release_base_url <<< "$base_url_state"

if [[ "$debug_base_url" == "http://10.0.2.2:5015/" ]]; then
  echo "[OK] Debug BASE_URL matches emulator local backend target"
else
  echo "[FAIL] Debug BASE_URL mismatch: expected http://10.0.2.2:5015/, found '$debug_base_url'"
  issues=$((issues + 1))
fi

if [[ "$release_base_url" == https://* && "$release_base_url" != *"10.0.2.2"* && "$release_base_url" != *"localhost"* ]]; then
  echo "[OK] Release BASE_URL stays off local cleartext hosts"
else
  echo "[FAIL] Release BASE_URL should be non-local HTTPS, found '$release_base_url'"
  issues=$((issues + 1))
fi

if command -v rg >/dev/null 2>&1; then
  manifest_check_cmd=(rg -q 'networkSecurityConfig="@xml/debug_network_security_config"' app/src/debug/AndroidManifest.xml)
else
  manifest_check_cmd=(grep -q 'networkSecurityConfig="@xml/debug_network_security_config"' app/src/debug/AndroidManifest.xml)
fi

if "${manifest_check_cmd[@]}"; then
  echo "[OK] Debug manifest points to debug network security config"
else
  echo "[FAIL] Debug manifest is missing the debug network security config reference"
  issues=$((issues + 1))
fi

local_domains="$(python3 - <<'PY2'
from pathlib import Path
import re

text = Path('app/src/debug/res/xml/debug_network_security_config.xml').read_text()
domains = re.findall(r'<domain[^>]*>([^<]+)</domain>', text)
print(','.join(domains))
PY2
)"
if [[ "$local_domains" == "10.0.2.2,localhost" || "$local_domains" == "localhost,10.0.2.2" ]]; then
  echo "[OK] Debug cleartext config is limited to approved local hosts"
else
  echo "[FAIL] Debug cleartext domains should be only 10.0.2.2 and localhost, found '$local_domains'"
  issues=$((issues + 1))
fi

session_check_reason=""
if contains_csv "$active_ids_csv" "ST-03"; then
  session_check_reason="active sign-in scope"
elif [[ "$next_planned_id" == "ST-03" ]]; then
  session_check_reason="next planned sign-in scope"
elif contains_csv "$done_ids_csv" "ST-03"; then
  session_check_reason="completed sign-in scope"
elif contains_csv "$active_dependency_ids_csv" "ST-03" || contains_csv "$next_dependency_ids_csv" "ST-03"; then
  session_check_reason="current auth dependency on sign-in"
fi

if [[ -n "$session_check_reason" ]]; then
  if command -v rg >/dev/null 2>&1; then
    session_artifact_count="$( (rg -l 'DataStore|accessToken|tokenType|expiresAt|UserSession|Session' core/storage domain/auth data/auth feature/auth --glob '*.kt' --glob '*.kts' 2>/dev/null || true) | wc -l | tr -d ' ')"
  else
    session_artifact_count="$(
      find core/storage domain/auth data/auth feature/auth \( -name '*.kt' -o -name '*.kts' \) -type f \
        -exec grep -lE 'DataStore|accessToken|tokenType|expiresAt|UserSession|Session' {} + 2>/dev/null \
        | wc -l \
        | tr -d ' '
    )"
  fi
  if [[ "$session_artifact_count" -gt 0 ]]; then
    echo "[OK] Session-related auth artifacts detected for $session_check_reason ($session_artifact_count files)"
  else
    echo "[FAIL] ST-03/session-dependent scope requires session/token persistence artifacts, but none were detected"
    issues=$((issues + 1))
  fi
else
  echo "[INFO] Session/token persistence checks skipped: current scope does not require them yet"
fi

runtime_outputs=()
while IFS= read -r file; do
  runtime_outputs+=("$file")
done < <(read_manifest_files "runtime_agent_outputs")

stale_outputs=()
for output in "${runtime_outputs[@]}"; do
  if [[ -f "$output" && -n "$(tr -d '[:space:]' < "$output")" ]]; then
    stale_outputs+=("$output")
  fi
done

if [[ "${#stale_outputs[@]}" -eq 0 ]]; then
  echo "[OK] No stale runtime handoff files"
else
  echo "[WARN] Non-empty runtime handoff files detected:"
  for output in "${stale_outputs[@]}"; do
    echo "  - $output"
  done
  warnings=$((warnings + 1))
fi

if [[ "$issues" -eq 0 ]]; then
  echo "=== Result: CLEAN (${warnings} warning(s)) ==="
else
  echo "=== Result: $issues blocking issue(s), ${warnings} warning(s) ==="
  exit 1
fi
