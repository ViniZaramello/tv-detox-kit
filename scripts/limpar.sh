#!/bin/sh
# Desliga os apps de desligar.txt, uma leva por vez. Para cada app pergunta o que fazer:
#   d = desligar de vez (só volta por adb ou desfazer.sh)
#   t = desligar e deixar como toggle na TV (Configurações > Opcionais, liga/desliga pelo controle)
#   m = manter ligado
# A sugestão de cada app vem de desligar.txt: [toggle] no comentário sugere t, o resto sugere d.
# Nunca desliga o que está em manter.txt, o que é PERSISTENT, nem o app que salvou o Wi-Fi.
# Anota em registros/<serial>-undo.txt (desfazer.sh) e os toggles em registros/<serial>-opcionais.txt
# (tela.sh monta a seção com eles). Uso: sh scripts/limpar.sh [IP:porta]
. "$(dirname "$0")/comum.sh"; conectar
S=$(serial); LOG="$KIT/registros/$S-undo.txt"; OPC="$KIT/registros/$S-opcionais.txt"; touch "$LOG"
# Primeira vez: os toggles desta TV começam com os padrão do kit que ainda estão desligados aqui.
if [ ! -f "$OPC" ]; then
  { echo "# Toggles da seção Opcionais nesta TV (tela.sh usa este arquivo)."
    pacotes "$KIT/opcionais.txt" | while read -r p; do a pm list packages -d | grep -qx "package:$p" && echo "$p"; done; } > "$OPC"
fi
wifi=$(a dumpsys wifi | grep -oE 'cname=[^ ]+' | sed 's/cname=//; s/:.*//' | sort -u)
manter=$(pacotes "$KIT/manter.txt")
todos=$(a pm list packages | sed 's/package://' | tr -d '\r')
desligados=$(a pm list packages -d | sed 's/package://' | tr -d '\r')
novos_toggles=0
echo "Memória antes:"; a 'grep -E "MemAvailable|SwapFree" /proc/meminfo'
echo "Para cada app: d = desligar de vez, t = desligar e deixar como toggle na TV, m = manter. Enter = sugestão."

desligar() { # $1 pacote; devolve 0 se desligou
  r=$(a pm disable-user --user 0 "$1" 2>&1 | tr -d '\r')
  case "$r" in *disabled-user*) echo "$(date +%F) $1" >> "$LOG"; return 0 ;; *) echo "    falhou: $r"; return 1 ;; esac
}
fazer_leva() {
  [ -z "$lista" ] && return
  echo; echo "== $leva"
  perguntar "Revisar esta leva?" || { echo "Pulei."; return; }
  echo "$lista" | while IFS='|' read -r p desc sug; do
    if echo "$manter" | grep -qx "$p"; then echo "  $p: em manter.txt, pulei"; continue; fi
    if echo "$wifi" | grep -qx "$p"; then echo "  $p: salvou o Wi-Fi, pulei"; continue; fi
    if a dumpsys package "$p" | grep -m1 pkgFlags | grep -q PERSISTENT; then echo "  $p: PERSISTENT, pulei"; continue; fi
    ja=""; echo "$desligados" | grep -qx "$p" && ja=" (já desligado)"
    printf "  %s  %s%s\n    [d/t/m] (sugestão: %s) " "$p" "$desc" "$ja" "$sug"
    read r </dev/tty || r=m; [ -z "$r" ] && r=$sug
    case "$r" in
      d|D) [ -n "$ja" ] && echo "    já estava desligado" || { desligar "$p" && echo "    desligado"; }
           if grep -qx "$p" "$OPC"; then  # era toggle: sai da seção Opcionais
             grep -vx "$p" "$OPC" > "$OPC.tmp" && mv "$OPC.tmp" "$OPC"; echo "    tirado dos toggles"; echo x >> "$KIT/registros/.$S-novos"
           fi ;;
      t|T) if [ -n "$ja" ] || desligar "$p"; then
             if grep -qx "$p" "$OPC"; then echo "    já é toggle em Opcionais"
             else echo "$p" >> "$OPC"; echo "    desligado, vira toggle em Opcionais"; echo x >> "$KIT/registros/.$S-novos"; fi
           fi ;;
      *) echo "    mantido" ;;
    esac
  done
  echo "Reinicie e teste antes da próxima leva: sh scripts/reiniciar-e-checar.sh $TV"
  perguntar "Seguir pra próxima leva sem reiniciar?" || fim
}
fim() {
  echo; echo "Registro: $LOG"
  if [ -s "$KIT/registros/.$S-novos" ]; then
    rm -f "$KIT/registros/.$S-novos"
    echo "Toggles mudaram ($(basename "$OPC")). Rode 'sh scripts/tela.sh $TV' para eles aparecerem em Configurações > Opcionais."
  fi
  exit 0
}
leva=""; lista=""
while IFS= read -r line; do
  case "$line" in
    "## "*) fazer_leva; leva=${line#\#\# }; lista="" ;;
    \#*|"") ;;
    *) p=$(echo "$line" | sed 's/#.*//' | tr -d ' \t\r')
       desc=$(echo "$line" | sed -n 's/^[^#]*#[[:space:]]*//p' | sed 's/[[:space:]]*\[toggle\]//')
       sug=d; case "$line" in *"[toggle]"*) sug=t ;; esac
       [ -n "$p" ] && echo "$todos" | grep -qx "$p" && lista="${lista:+$lista
}$p|$desc|$sug" ;;
  esac
done < "$KIT/desligar.txt"
fazer_leva
fim
