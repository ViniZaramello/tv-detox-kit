# Instruções para a IA que usar este kit

Este kit limpa uma Android TV (testado em TCL com Android TV 9 e 11), instala uma tela inicial nova e
deixa recursos opcionais ligáveis pela própria TV. Fale com o dono em português simples, sem jargão.

## Antes de tudo

1. Diga, com palavras simples, que isso desliga apps de sistema e tem risco: algumas TVs já travaram no
   logo ou ficaram reiniciando, e você é uma IA e pode errar. `scripts/desfazer.sh` e os registros em
   `registros/` religam tudo. Peça para ele confirmar que quer seguir.
2. Leia o `README.md` inteiro, em especial as seções "O que aprendemos" de cada TCL.

## Roteiro

1. **Conectar:** ajude a ligar a Depuração USB (README, "Numa TV nova") e a achar o IP. Crie
   `config.local.env` com `TV=ip:5555`. O adb fica em `~/.local/opt/platform-tools/adb` (veja o README).
2. **Analisar:** `sh scripts/analisar.sh`. Isso só lê. Explique o resultado: memória, disco, se é Google TV,
   quem salvou o Wi-Fi e os apps da marca que não estão nas listas.
3. **Listar os apps** em três grupos, em linguagem simples: seguros para desligar, necessários para a TV e
   apps que o dono usa. Pergunte quais apps ele usa e em que ordem vão na tela inicial.
4. **Limpar, uma leva por vez, com a escolha de toggle (abaixo):** `sh scripts/limpar.sh`. Depois de cada
   leva, espere 30 s e rode `sh scripts/reiniciar-e-checar.sh`.
5. **Tela inicial:** `APPS="pacote1,pacote2" sh scripts/tela.sh`. Rode de novo sempre que a lista de
   toggles mudar, para a seção Opcionais mostrar os novos.
6. **Sono:** pergunte e rode `sh scripts/ajustes.sh`. Deixe as animações ligadas, porque a tela usa elas.
7. **No fim,** lembre o dono de desligar a Depuração USB.

## Toggle na TV: ofereça sempre, mesmo que ninguém peça

Para **cada** app que você propuser desligar, ofereça as duas formas e explique a diferença:

- **Desligar de vez:** o app some e só volta pelo notebook (adb ou `desfazer.sh`). Combina com lixo que
  ninguém vai querer de volta: coleta de dados, demonstração de loja, propaganda, recomendações.
- **Desligar e deixar como toggle na TV:** o app também fica desligado (não roda e não ocupa memória), mas
  aparece na tela inicial em **Configurações → Opcionais**, onde o dono liga e desliga pelo controle, sem
  notebook. Combina com recursos que alguém pode querer um dia: transmitir do celular, busca por voz,
  celular como controle, Alexa, assistente, YouTube Music, Play Filmes e Games, galeria, Modo ambiente,
  TalkBack.

A sugestão de cada app está em `desligar.txt`: `[toggle]` no comentário sugere toggle, o resto sugere
desligar de vez. Para um app fora da lista, decida pelo mesmo critério e diga por quê.

O `limpar.sh` já pergunta isso app por app (`d` = de vez, `t` = toggle, `m` = manter). Se você desligar à
mão em vez de usar o script:
- anote em `registros/<serial>-undo.txt` (uma linha `AAAA-MM-DD pacote`), que o `desfazer.sh` lê;
- se o dono escolher toggle, acrescente o pacote em `registros/<serial>-opcionais.txt`;
- depois rode `scripts/tela.sh` para a seção Opcionais mostrar os toggles.

O serial é `adb shell getprop ro.serialno`. O padrão de toggles, quando a TV ainda não tem um arquivo
próprio, é `opcionais.txt`.

Explique também por que são dois passos na TV: o Android não deixa um app comum ligar ou desligar outro.
Por isso a seção mostra se cada recurso está ligado e o OK abre a página dele nas Configurações, com o
botão **Ativar/Desativar**.

## Regras de segurança

- Peça aprovação antes de **cada** mudança na TV. Desligue (`pm disable-user --user 0`), nunca desinstale.
- Nunca desligue nada de `manter.txt`, nada marcado como PERSISTENT, nem o app que salvou o Wi-Fi
  (o `analisar.sh` mostra qual é). Na dúvida, deixe ligado.
- Google TV (`com.google.android.apps.tv.launcherx`): nunca desligue a tela inicial dele. Leia o README do
  tv-detox sobre `GOOGLE_TV=1` antes de qualquer coisa.
- Não mostre nem publique o IP, o serial ou os registros das TVs. `config.local.env` e `registros/` ficam
  fora do git.

## Casos que já conhecemos

- **Disco quase cheio** (o Android recusa instalar a tela): `adb shell pm trim-caches 999G`. Se não bastar,
  com aprovação, `pm uninstall-system-updates <pacote>` de um opcional **já desligado**, sempre com o nome
  do pacote (sem ele, o comando remove as atualizações de **todos** os apps de sistema). Depois desligue o
  app de novo, porque ele volta ligado.
- **A TCL religa sozinha** a conta TCL (RT41K, pelo `com.tcl.appstatecontroller`) e a Alexa (MT9221) a cada
  boot. Eles ficam parados; não brigue com isso.
- **HDMI:** `com.tcl.tv` e `com.tcl.tvinput` (ou `com.mediatek.*` em TCL MediaTek) ficam sempre ligados.
- **Compilar a tela:** Java 17. Com o Java 21 o `d8` quebra.
- **adb shell dentro de `while read`:** use `</dev/null` no adb, senão ele come o resto da lista.
