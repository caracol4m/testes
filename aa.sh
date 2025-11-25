#!/bin/bash

WEBHOOK="https://discord.com/api/webhooks/1369830457872486490/K6OFM49CJSth1QDcB9xV99cYYEuO8Ahp9gznh2czev2xUu6J-SRwnQV3K9SWBamtg3NE"
OUTDIR="/tmp"
DATE=$(date +"%Y-%m-%d_%H-%M")
OUTNAME="fght_$DATE.tar"
FINAL="$OUTDIR/$OUTNAME"

# Extensões ignoradas
EXCLUDES=(
  "*.jpg" "*.jpeg" "*.png" "*.gif" "*.webp"
  "*.mp4" "*.avi" "*.mov" "*.mkv"
  "*.pdf"
)

# Criar parâmetros do tar
EXCLUDE_ARGS=()
for e in "${EXCLUDES[@]}"; do
    EXCLUDE_ARGS+=(--exclude="$e")
done

send_msg() {
  curl -s -H "Content-Type: application/json" \
    -X POST -d "{\"content\": \"$1\"}" "$WEBHOOK" >/dev/null 2>&1
}

send_msg "🚀 **Iniciando backup** /bigshop + /bigbang ➜ /tmp  
Ignorando imagens, vídeos e PDFs.  
Divisão em partes de **2GB**.  
Backup: \`$OUTNAME\`"

# Gera o TAR ignorando erros
(  
    tar czf - /bigshop /bigbang "${EXCLUDE_ARGS[@]}" --ignore-failed-read 2>/dev/null \
    | split -b 2G - "$FINAL.part."
) && SUCCESS=1 || SUCCESS=0

if [ "$SUCCESS" -eq 1 ]; then
  send_msg "✅ **Backup finalizado com sucesso!**  
Arquivos gerados: \`$OUTNAME.part.*\`  
Local: \`/tmp\`"
else
  send_msg "⚠️ **Backup terminou com ERROS**, mas parte dos arquivos foi salva.  
Verifique os arquivos em \`/tmp\`."
fi
