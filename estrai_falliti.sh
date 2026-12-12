#!/usr/bin/env bash
# Estrae dal nohup.out dello script di migrazione i path marcati FALLITO
# e li scrive in un file, uno per riga (path senza namenode).
# Uso: ./estrai_falliti.sh nohup.out [output.txt]
set -euo pipefail

INPUT="${1:?uso: $0 nohup.out [output.txt]}"
OUTPUT="${2:-path_falliti.txt}"

grep -E '^\+ echo .FALLITO: ' "$INPUT" \
  | sed -E "s/^\+ echo 'FALLITO: //; s/'\$//" \
  | sort -u > "$OUTPUT"

echo "Path falliti: $(wc -l < "$OUTPUT") -> $OUTPUT"
