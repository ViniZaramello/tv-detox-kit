#!/bin/sh
# Só lê: modelo, memória, tela inicial, quem salvou o Wi-Fi, e o que das listas existe nesta TV.
# Uso: sh scripts/analisar.sh [IP:porta]
. "$(dirname "$0")/comum.sh"; conectar
echo "== TV"
echo "Marca/modelo: $(a getprop ro.product.brand | tr -d '\r') $(a getprop ro.product.model | tr -d '\r')  ($(a getprop persist.tcl.client_type | tr -d '\r'))"
echo "Android: $(a getprop ro.build.version.release | tr -d '\r')   Tela: $(a getprop sys.display-size | tr -d '\r')"
a 'grep -E "MemTotal|MemAvailable|SwapTotal|SwapFree" /proc/meminfo'
echo "Tela inicial: $(a cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -1 | tr -d '\r')"
a pm list packages | grep -q com.google.android.apps.tv.launcherx && echo "ATENÇÃO: é Google TV. Leia o README do tv-detox sobre GOOGLE_TV=1 antes."
echo; echo "== Quem salvou o Wi-Fi (esse app nunca pode ser desligado)"
a dumpsys wifi | grep -oE 'cname=[^ ]+' | sort -u
echo; echo "== Das listas, nesta TV"
todos=$(a pm list packages | sed 's/package://' | tr -d '\r')
off=$(a pm list packages -d | sed 's/package://' | tr -d '\r')
pacotes "$KIT/desligar.txt" | while read -r p; do
  if ! echo "$todos" | grep -qx "$p"; then st="não existe"
  elif echo "$off" | grep -qx "$p"; then st="já desligado"
  elif a dumpsys package "$p" | grep -m1 pkgFlags | grep -q PERSISTENT; then st="ligado (PERSISTENT: não dá pra desligar)"
  else st="ligado"; fi
  printf "  %-55s %s\n" "$p" "$st"
done
echo; echo "== Apps de sistema da marca que não estão em nenhuma lista (revise antes)"
conhecidos=$( (pacotes "$KIT/desligar.txt"; pacotes "$KIT/manter.txt") )
echo "$todos" | grep -E '^com\.(tcl|mediatek|realtek|hisense|philips|sony|xiaomi|mitv|oneplus|heytap)\.' | while read -r p; do
  echo "$conhecidos" | grep -qx "$p" || echo "  $p"
done
