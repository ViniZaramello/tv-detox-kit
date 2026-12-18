#!/bin/sh
# Espera 30 s, reinicia a TV e confere: ligou, qual tela abre, Wi-Fi, entradas e memória.
. "$(dirname "$0")/comum.sh"; conectar
echo "Esperando 30 s e reiniciando. Não mexa na TV."; sleep 30; "$ADB" -s "$TV" reboot; sleep 25
i=0; until [ "$(a getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
  "$ADB" connect "$TV" >/dev/null 2>&1; sleep 5; i=$((i+1))
  [ $i -gt 40 ] && { echo "A TV não voltou em ~4 min. Veja o README (Se algo der errado)."; exit 1; }
done
echo "Ligou. Esperando 60 s pra estabilizar..."; sleep 60
echo "Na tela: $(a dumpsys window | grep -m1 mCurrentFocus | sed 's/.* u0 //; s/}//')"
a dumpsys connectivity | grep -q 'state: CONNECTED/CONNECTED' && echo "Rede: conectada" || echo "Rede: SEM CONEXÃO"
echo "Entradas: $(a dumpsys tv_input | grep -oE 'HW[0-9]+' | sort -u | wc -l)"
a 'grep -E "MemAvailable|SwapFree" /proc/meminfo'
