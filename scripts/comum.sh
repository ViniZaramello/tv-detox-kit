# Carregado pelos outros scripts. Não rode sozinho.
KIT=$(cd "$(dirname "$0")/.." && pwd)
# APPS=... sh scripts/tela.sh usa outra lista sem mexer em config.env (cada TV tem a sua).
_apps="$APPS"; . "$KIT/config.env"
[ -f "$KIT/config.local.env" ] && . "$KIT/config.local.env"
[ -n "$_apps" ] && APPS="$_apps"
[ -n "$1" ] && TV="$1"
[ -x "$ADB" ] || ADB=adb
command -v "$ADB" >/dev/null 2>&1 || { echo "adb não encontrado. Veja o README (Preparar o notebook)." >&2; exit 1; }
# </dev/null: adb shell lê a entrada e, dentro de um laço "while read", comeria o resto da lista.
a() { "$ADB" -s "$TV" shell "$@" </dev/null; }
conectar() {
  "$ADB" connect "$TV" >/dev/null 2>&1
  [ "$("$ADB" -s "$TV" get-state 2>/dev/null)" = device ] && return 0
  echo "Aguardando você tocar em Permitir na TV (\"Permitir depuração?\")..."
  i=0; while [ $i -lt 30 ]; do
    sleep 3; "$ADB" connect "$TV" >/dev/null 2>&1
    [ "$("$ADB" -s "$TV" get-state 2>/dev/null)" = device ] && return 0; i=$((i+1))
  done
  echo "Não consegui conectar em $TV. A Depuração USB está ligada? O IP está certo?" >&2; exit 1
}
perguntar() { printf "%s [s/N] " "$1"; read r </dev/tty || r=n; case "$r" in s|S|sim|y|Y) return 0 ;; *) return 1 ;; esac; }
serial() { a getprop ro.serialno | tr -d '\r\n' | tr -c 'A-Za-z0-9_-' '_' ; }
pacotes() { grep -v '^[[:space:]]*#' "$1" | sed 's/#.*//' | tr -d ' \t\r' | grep -v '^$'; }
