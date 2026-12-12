#!/usr/bin/env bash
# Rilancia distcp sui path elencati in un file (uno per riga, path assoluto HDFS).
# Controlla il ticket prima di ogni job e, se scaduto, richiama kinit_distcp.sh.
# Esito di ogni path registrato in $LOG_ESITI.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LISTA="${1:?uso: $0 path_falliti.txt}"

SRC_NN="${SRC_NN:-hdfs://hdfscdp.fsisilon.siiau.local:8020}"
DST_NN="${DST_NN:-hdfs://au-dfs-prod}"
MAPPERS="${MAPPERS:-20}"
LOG_DIR="${LOG_DIR:-/tmp/distcp_logs}"
LOG_ESITI="${LOG_ESITI:-esiti_distcp_$(date +%Y%m%d_%H%M%S).log}"

mkdir -p "$LOG_DIR"
ok=0; ko=0

while IFS= read -r path || [ -n "$path" ]; do
    [ -z "$path" ] && continue
    case "$path" in \#*) continue ;; esac

    # Controllo ticket, rinnovo se necessario
    if ! "$HERE/check_ticket.sh" >/dev/null 2>&1; then
        echo "Ticket non valido, eseguo kinit..."
        if ! "$HERE/kinit_distcp.sh"; then
            echo "ERRORE: kinit fallita, interrompo." >&2
            break
        fi
    fi

    nome=$(echo "$path" | tr '/' '_' | sed 's/^_//')
    echo "$(date '+%F %T') INIZIO $path" | tee -a "$LOG_ESITI"

    if hadoop distcp \
        -Dipc.client.fallback-to-simple-auth-allowed=true \
        -update -skipcrccheck -m "$MAPPERS" -strategy dynamic \
        -log "$LOG_DIR/$nome" \
        "${SRC_NN}${path}" "${DST_NN}${path}" > "$LOG_DIR/$nome.stdout" 2>&1; then
        ok=$((ok+1))
        echo "$(date '+%F %T') OK $path" | tee -a "$LOG_ESITI"
    else
        ko=$((ko+1))
        echo "$(date '+%F %T') FALLITO $path (vedi $LOG_DIR/$nome.stdout)" | tee -a "$LOG_ESITI"
    fi
done < "$LISTA"

echo "Riepilogo: OK=$ok FALLITI=$ko (esiti in $LOG_ESITI)"
[ "$ko" -eq 0 ]
