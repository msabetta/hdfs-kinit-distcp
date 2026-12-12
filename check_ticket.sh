#!/usr/bin/env bash
# Verifica che esista un ticket Kerberos valido e quanto manca alla scadenza.
# Exit 0 = ok, 1 = scaduto/assente, 2 = scade entro la soglia (default 60 minuti).
set -uo pipefail

SOGLIA_MIN="${SOGLIA_MIN:-60}"

if ! klist -s 2>/dev/null; then
    echo "NON VALIDO: nessun ticket Kerberos attivo"
    exit 1
fi

# Riga del TGT: "MM/DD/YY HH:MM:SS  MM/DD/YY HH:MM:SS  krbtgt/..."
SCADENZA=$(klist | awk '/krbtgt/{print $3, $4; exit}')
if [ -z "$SCADENZA" ]; then
    echo "ATTENZIONE: impossibile leggere la scadenza del TGT"
    exit 1
fi

# Converte MM/DD/YY HH:MM:SS in formato leggibile da date
ISO=$(echo "$SCADENZA" | awk '{split($1,d,"/"); print "20"d[3]"-"d[1]"-"d[2]" "$2}')
EXP_EPOCH=$(date -d "$ISO" +%s)
NOW_EPOCH=$(date +%s)
MIN_RESIDUI=$(( (EXP_EPOCH - NOW_EPOCH) / 60 ))

if [ "$MIN_RESIDUI" -le 0 ]; then
    echo "SCADUTO il $ISO"
    exit 1
elif [ "$MIN_RESIDUI" -le "$SOGLIA_MIN" ]; then
    echo "IN SCADENZA: $MIN_RESIDUI minuti residui (scadenza $ISO)"
    exit 2
fi

echo "OK: $MIN_RESIDUI minuti residui (scadenza $ISO)"
exit 0
