#!/bin/sh
# Faz a TV dormir após SLEEP_MIN minutos sem uso. Anota os valores antigos pra desfazer.
# Animações ficam ligadas de propósito: a tela inicial usa elas. Uso: sh scripts/ajustes.sh [IP:porta]
. "$(dirname "$0")/comum.sh"; conectar
[ "$SLEEP_MIN" -gt 0 ] 2>/dev/null || { echo "SLEEP_MIN=0: nada a fazer."; exit 0; }
LOG="$KIT/registros/$(serial)-undo.txt"
old1=$(a settings get system screen_off_timeout | tr -d '\r'); old2=$(a settings get secure sleep_timeout | tr -d '\r')
ms=$((SLEEP_MIN * 60000))
a settings put system screen_off_timeout $ms; a settings put secure sleep_timeout $ms
grep -q '^AJUSTE ' "$LOG" 2>/dev/null || echo "AJUSTE screen_off_timeout=$old1 sleep_timeout=$old2" >> "$LOG"
echo "TV dorme após $SLEEP_MIN min sem uso (antes: tela $old1 ms, sono $old2)."
echo "Se ela dormir assistindo HDMI (console, TV a cabo), aumente SLEEP_MIN ou rode desfazer.sh --so-ajustes."
