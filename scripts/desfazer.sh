#!/bin/sh
# Religa tudo que o kit desligou nesta TV e volta a tela antiga. Com --so-ajustes, só volta o tempo de sono.
# Uso: sh scripts/desfazer.sh [IP:porta] [--so-ajustes]
. "$(dirname "$0")/comum.sh"; conectar
LOG="$KIT/registros/$(serial)-undo.txt"
[ -f "$LOG" ] || { echo "Sem registro desta TV ($LOG)."; exit 1; }
aj=$(grep '^AJUSTE ' "$LOG" | head -1)
if [ -n "$aj" ]; then
  v1=$(echo "$aj" | sed -n 's/.*screen_off_timeout=\([-0-9]*\).*/\1/p'); v2=$(echo "$aj" | sed -n 's/.*sleep_timeout=\([-0-9]*\).*/\1/p')
  [ -n "$v1" ] && a settings put system screen_off_timeout "$v1"; [ -n "$v2" ] && a settings put secure sleep_timeout "$v2"
  echo "Tempo de sono voltou ao original."
fi
[ "$2" = "--so-ajustes" ] && exit 0
perguntar "Religar todos os apps anotados em $(basename "$LOG") e voltar a tela antiga?" || exit 0
grep -E '^[0-9]{4}-' "$LOG" | awk '{print $2}' | while read -r p; do a pm enable "$p" >/dev/null 2>&1 && echo "  $p: religado"; done
PATH="$(dirname "$ADB"):$PATH" sh "$KIT/app/undo.sh" "$TV"
