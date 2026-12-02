#!/bin/bash
# 2/12/2026: tiene aggiornato https://gabbyfy.github.io/quadro (link fisso per Espo).
# Ogni minuto (LaunchAgent it.bravosite.link-fisso): prende l'indirizzo attuale del tunnel dal log,
# controlla che risponda davvero (200 o 401) e, se è cambiato, lo scrive in link.json e fa push.
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
cd "$HOME/Progetti/quadro-link" || exit 1
LOG="/Users/gabbo/BravoSite/quadro/log/tunnel.log"
L=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' "$LOG" 2>/dev/null | tail -1)
[ -n "$L" ] || exit 0
C=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "$L/")
[ "$C" = "200" ] || [ "$C" = "401" ] || exit 0
grep -q "\"$L\"" link.json 2>/dev/null && exit 0
printf '{"link": "%s"}\n' "$L" > link.json
git add link.json && git commit -qm "Link aggiornato $(date '+%d/%m %H:%M')" && git push -q origin main
echo "$(date '+%d/%m %H:%M') link aggiornato: $L" >> aggiorna.log
