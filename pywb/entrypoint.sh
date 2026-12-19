#!/usr/bin/env sh
set -eu

mkdir -p /app/data
cd /app/data

IMPORT_ROOT="/app/imports"
IMPORT_STATE="/app/data/.auto-imported-warcs.txt"
CUSTOM_TEMPLATE_SRC_DIR="/opt/pywb-templates"
CUSTOM_TEMPLATE_DST_DIR="/app/data/templates"

init_collection() {
  collection="$1"
  if [ ! -d "collections/$collection" ]; then
    wb-manager init "$collection"
  fi
}

resolve_collection() {
  file_path="$1"
  case "$file_path" in
    */SPD/*) echo "SPD" ;;
    */Gewerkschaften/*) echo "Gewerkschaften" ;;
    */Sonstige/*) echo "Sonstige" ;;
    *) echo "Sonstige" ;;
  esac
}

import_file() {
  file_path="$1"

  if grep -Fqx "$file_path" "$IMPORT_STATE"; then
    return 0
  fi

  collection="$(resolve_collection "$file_path")"
  echo "Auto-Import: $file_path -> $collection"

  if wb-manager add "$collection" "$file_path"; then
    echo "$file_path" >> "$IMPORT_STATE"
  else
    echo "Auto-Import Fehler: Konnte $file_path nicht in $collection importieren" >&2
    return 1
  fi
}

scan_and_import() {
  if [ ! -d "$IMPORT_ROOT" ]; then
    return 0
  fi

  find "$IMPORT_ROOT" -type f \( -name "*.warc" -o -name "*.warc.gz" -o -name "*.wacz" \) | while IFS= read -r warc_file; do
    import_file "$warc_file" || true
  done
}

start_import_watcher() {
  interval="${AUTO_IMPORT_INTERVAL_SECONDS:-30}"
  while true; do
    scan_and_import
    sleep "$interval"
  done
}

init_collection "SPD"
init_collection "Gewerkschaften"
init_collection "Sonstige"

mkdir -p "$CUSTOM_TEMPLATE_DST_DIR"
cp -R "$CUSTOM_TEMPLATE_SRC_DIR"/. "$CUSTOM_TEMPLATE_DST_DIR"/

touch "$IMPORT_STATE"
start_import_watcher &

exec wayback -p 8080
