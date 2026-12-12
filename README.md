# hdfs-kinit-distcp

Script di supporto per operazioni distcp su cluster Cloudera CDP con autenticazione Kerberos.

## Script

| Script | Funzione |
|---|---|
| `kinit_distcp.sh` | kinit con `hdfs.keytab` della cartella distcp più recente, usando il secondo principal |
| `check_ticket.sh` | verifica ticket Kerberos; exit 0 ok, 1 scaduto, 2 in scadenza (soglia `SOGLIA_MIN`, default 60) |
| `estrai_falliti.sh` | estrae i path `FALLITO` da un `nohup.out` in un file di lista |
| `rilancia_distcp.sh` | rilancia distcp sui path di una lista, rinnovando il ticket quando serve |

## Flusso tipico

```bash
./estrai_falliti.sh nohup.out path_falliti.txt
./kinit_distcp.sh
./rilancia_distcp.sh path_falliti.txt
```

Variabili utili: `SRC_NN`, `DST_NN`, `MAPPERS`, `LOG_DIR`, `LOG_ESITI`, `BASE_DIR`, `PATTERN`, `SOGLIA_MIN`.

## Avvertenze

- I keytab non vanno mai committati (vedi `.gitignore`).
- Serve accesso in lettura alla cartella dei processi Cloudera e i comandi `kinit`, `klist`, `hadoop` nel PATH.
- Lo script di rilancio usa `hadoop distcp` con le stesse opzioni del job originale; verificale prima di lanciarlo su produzione.
