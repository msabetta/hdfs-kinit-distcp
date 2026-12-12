#!/usr/bin/env bash
# Esegue kinit con il keytab hdfs.keytab della cartella distcp più recente
# in /var/run/cloudera-scm-agent/process, usando il secondo principal del keytab.
set -euo pipefail

BASE_DIR="${BASE_DIR:-/var/run/cloudera-scm-agent/process}"
PATTERN="${PATTERN:-*distcp*}"

DIR=$(find "$BASE_DIR" -mindepth 1 -maxdepth 1 -type d -name "$PATTERN" -printf '%T@ %p\n' \
      | sort -rn | sed -n '1p' | cut -d' ' -f2-)
[ -n "$DIR" ] || { echo "ERRORE: nessuna cartella '$PATTERN' in $BASE_DIR" >&2; exit 1; }

KEYTAB="$DIR/hdfs.keytab"
[ -r "$KEYTAB" ] || { echo "ERRORE: keytab non leggibile: $KEYTAB" >&2; exit 1; }

PRINCIPAL=$(klist -kt "$KEYTAB" | awk '/^ *[0-9]+ /{n++} n==2{print $NF; exit}')
[ -n "$PRINCIPAL" ] || { echo "ERRORE: secondo principal non trovato in $KEYTAB" >&2; exit 1; }

echo "Cartella:  $DIR"
echo "Keytab:    $KEYTAB"
echo "Principal: $PRINCIPAL"

kinit -kt "$KEYTAB" "$PRINCIPAL"
echo "kinit eseguito."
