#!/bin/sh
# (APPS= no build: o build.sh do app lê APPS como caminho de arquivo, não como lista.)
# Compila a tela inicial (app/) e instala na TV com os apps de config.env. Desliga a tela antiga
# (menos em Google TV, que o install.sh protege). Uso: sh scripts/tela.sh [IP:porta]
. "$(dirname "$0")/comum.sh"; conectar
printf '%s\n' $(echo "$APPS" | tr ',' ' ') > "$KIT/app/apps.txt"
# Toggles da seção Opcionais: os desta TV (limpar.sh anota em registros/), senão o padrão do kit.
OPC="$KIT/registros/$(serial)-opcionais.txt"; [ -f "$OPC" ] || OPC="$KIT/opcionais.txt"
echo "Toggles em Configurações > Opcionais ($(basename "$OPC")):"; pacotes "$OPC" | sed 's/^/  /'
( cd "$KIT/app" && APPS= OPTIONAL="$OPC" JAVA_HOME="$JAVA17" ANDROID_HOME="$ANDROID_SDK" sh build.sh ) || exit 1
PATH="$(dirname "$ADB"):$PATH" YES=1 sh "$KIT/app/install.sh" "$TV" "$APPS" </dev/null
echo "Home abre: $(a cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -1 | tr -d '\r')"
