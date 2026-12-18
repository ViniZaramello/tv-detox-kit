#!/bin/sh
# Desliga os apps de desligar.txt, uma leva por vez, perguntando antes de cada leva.
# Nunca desliga o que está em manter.txt, o que é PERSISTENT, nem o app que salvou o Wi-Fi.
# Anota tudo em registros/<serial>-undo.txt (desfazer.sh usa esse arquivo).
# Uso: sh scripts/limpar.sh [IP:porta]
. "$(dirname "$0")/comum.sh"; conectar
LOG="$KIT/registros/$(serial)-undo.txt"; touch "$LOG"
wifi=$(a dumpsys wifi | grep -oE 'cname=[^ ]+' | sed 's/cname=//; s/:.*//' | sort -u)
manter=$(pacotes "$KIT/manter.txt")
todos=$(a pm list packages | sed 's/package://' | tr -d '\r')
echo "Memória antes:"; a 'grep -E "MemAvailable|SwapFree" /proc/meminfo'
leva=""; lista=""
fazer_leva() {
  [ -z "$lista" ] && return
  echo; echo "== $leva"; echo "$lista" | sed 's/^/  /'
  if ! perguntar "Desligar esta leva?"; then echo "Pulei."; return; fi
  echo "$lista" | while read -r p; do
    if echo "$manter" | grep -qx "$p"; then echo "  $p: em manter.txt, pulei"; continue; fi
    if echo "$wifi" | grep -qx "$p"; then echo "  $p: salvou o Wi-Fi, pulei"; continue; fi
    if a dumpsys package "$p" | grep -m1 pkgFlags | grep -q PERSISTENT; then echo "  $p: PERSISTENT, pulei"; continue; fi
    r=$(a pm disable-user --user 0 "$p" 2>&1 | tr -d '\r')
    case "$r" in *disabled-user*) echo "  $p: desligado"; echo "$(date +%F) $p" >> "$LOG" ;; *) echo "  $p: falhou ($r)" ;; esac
  done
  echo "Agora reinicie e teste a TV antes da próxima leva: sh scripts/reiniciar-e-checar.sh $TV"
  perguntar "Seguir pra próxima leva sem reiniciar?" || exit 0
}
while IFS= read -r line; do
  case "$line" in
    "## "*) fazer_leva; leva=${line#\#\# }; lista="" ;;
    \#*|"") ;;
    *) p=$(echo "$line" | sed 's/#.*//' | tr -d ' \t\r'); [ -n "$p" ] && echo "$todos" | grep -qx "$p" && lista="${lista:+$lista
}$p" ;;
  esac
done < "$KIT/desligar.txt"
fazer_leva
echo; echo "Registro: $LOG"
