# tv-detox-kit

Tudo o que foi feito em duas TVs **TCL com Android TV** (9 e 11), empacotado para repetir em outra TV:
limpeza de apps, a tela inicial redesenhada, o menu **Opcionais** com liga/desliga pela tela e o ajuste de sono.

![A tela inicial do kit, como desenhada no mockup](design/mockup-tela-inicial.png)

Baseado no [tv-detox](https://github.com/Ansub/tv-detox) (licença MIT, em `app/LICENSE`). O commit de
partida está em `app/BASE_COMMIT.txt`. As mudanças na tela inicial estão em `app/src`.

> **Por sua conta e risco.** Desligar apps de sistema já fez algumas TVs travarem no logo ou
> reiniciarem sem parar. Tudo aqui *desliga* (não apaga) e fica anotado, e `desfazer.sh` volta tudo.
> Mas faça uma leva por vez, reiniciando e testando entre elas.

## Com uma IA (Claude Code, Codex)

Abra a IA dentro desta pasta. Ela lê sozinha o `AGENTS.md` (o Claude Code chega nele pelo `CLAUDE.md`),
que tem o roteiro, as regras de segurança e a regra de **sempre oferecer o toggle na TV** para cada app
que ela propuser desligar. Depois é só colar:

```text
Quero usar este kit na minha TV <marca e modelo>. Siga o AGENTS.md.
Os apps que eu uso são: <seus apps>.
```

## O que tem aqui

| Arquivo | Para quê |
|---|---|
| `config.env` | Padrões: apps da tela inicial (em ordem), minutos até dormir, caminhos das ferramentas |
| `config.local.env` | Só no seu PC: o IP da sua TV e o que mais mudar (crie você) |
| `AGENTS.md`, `CLAUDE.md` | Instruções para a IA: roteiro, segurança e a escolha entre desligar de vez ou virar toggle |
| `desligar.txt` | Apps a desligar, em levas, com o que cada um é (`[toggle]` = sugerido como toggle na TV) |
| `opcionais.txt` | Toggles padrão da seção Opcionais (cada TV ganha a sua lista em `registros/`) |
| `manter.txt` | Apps que **nunca** são desligados, mesmo se aparecerem em `desligar.txt` |
| `scripts/analisar.sh` | Só lê: modelo, memória, quem salvou o Wi-Fi e o que das listas existe na TV |
| `scripts/limpar.sh` | Leva por leva, pergunta de cada app: desligar de vez, virar toggle na TV ou manter. Anota tudo em `registros/` |
| `scripts/reiniciar-e-checar.sh` | Espera 30 s, reinicia e confere se ligou, a tela, a rede, as entradas e a memória |
| `scripts/tela.sh` | Compila e instala a tela inicial com os toggles desta TV, e faz o botão Home abrir ela |
| `scripts/ajustes.sh` | Faz a TV dormir após `SLEEP_MIN` minutos parada |
| `scripts/desfazer.sh` | Religa tudo o que foi anotado e volta a tela antiga (`--so-ajustes`: só o tempo de sono) |
| `scripts/tv-toggle` | Liga/desliga cast, voz e celular-como-controle pelo notebook |
| `app/` | Código da tela inicial (Java, Android) com o visual novo e o menu Opcionais |
| `design/` | O mockup (`mockup/*.dc.html`) e capturas da tela final na TV |
| `registros/` | Só no seu PC: um arquivo por TV (`<serial>-undo.txt`) com o que foi desligado e os valores antigos |

## Preparar o notebook (uma vez)

1. **adb** (sem precisar de sudo): baixe o platform-tools oficial do Google para `~/.local/opt`:
   ```sh
   mkdir -p ~/.local/opt && cd ~/.local/opt
   curl -fsSLO https://dl.google.com/android/repository/platform-tools-latest-linux.zip
   python3 -m zipfile -e platform-tools-latest-linux.zip . && rm platform-tools-latest-linux.zip
   ```
2. **Java 17** e o **Android SDK** (platform 34, build-tools 34.0.0). Com o Java 21 a compilação quebra
   (o `d8` dá `NullPointerException`). Os caminhos ficam em `config.env`.
3. Opcional: `ln -s "$PWD/scripts/tv-toggle" ~/.local/bin/tv-toggle`.

## Numa TV nova

1. **Na TV:** Configurações → Preferências do dispositivo → Sobre → aperte **Build** 7 vezes. Depois, em
   **Opções do desenvolvedor**, ligue a **Depuração USB** (e a **Depuração de rede**, se existir).
2. **Achar o IP:** Configurações → Rede → status da conexão. Se a TV estiver em outra rede (por exemplo,
   atrás do modem enquanto o notebook está atrás de um roteador), o IP ainda funciona, desde que seja alcançável.
3. **Configurar:** crie `config.local.env` com `TV=ip:5555` (e, se quiser, `APPS=...` e `SLEEP_MIN=...`). Ele fica fora do git e vale por cima do `config.env`.
4. **Analisar** (não muda nada):
   ```sh
   sh scripts/analisar.sh
   ```
   Na primeira vez a TV pergunta **"Permitir depuração?"**: marque "Sempre permitir" e aperte **Permitir**.
   Leia a saída com calma:
   - **Quem salvou o Wi-Fi:** se for um app (por exemplo `com.google.android.tungsten.setupwraith`), ele
     não pode ser desligado, senão a TV esquece a rede. O `limpar.sh` já pula esse app.
   - **Google TV:** se aparecer o aviso, leia antes o README do tv-detox sobre `GOOGLE_TV=1`.
   - **Apps da marca fora das listas:** pesquise antes de acrescentar em `desligar.txt`. Na dúvida, deixe ligado.
5. **Limpar, uma leva por vez, reiniciando entre elas:**
   ```sh
   sh scripts/limpar.sh
   sh scripts/reiniciar-e-checar.sh
   ```
6. **Tela inicial:**
   ```sh
   sh scripts/tela.sh
   sh scripts/reiniciar-e-checar.sh
   ```
7. **Sono:** `sh scripts/ajustes.sh`.
8. **No fim, desligue a Depuração USB na TV.** Com ela ligada, outros aparelhos da rede podem pedir para
   controlar a TV. Os opcionais continuam funcionando pela tela da TV. Só `tv-toggle`, `desfazer.sh` e
   `tela.sh` precisam da depuração ligada, e aí é só religar na hora.

Qualquer script aceita outro IP como primeiro argumento: `sh scripts/analisar.sh 192.168.1.50:5555`.

## A tela inicial

| Mockup | Na TV, com o kit |
|---|---|
| ![Mockup da tela inicial](design/mockup-tela-inicial.png) | ![A tela instalada numa TCL](design/tela-final-spotify.png) |

O mockup foi desenhado num canvas do Claude (os arquivos estão em `design/mockup/`). Na TV, os logos são os
banners de cada app e os ícones são os da própria TV; o resto segue o mockup.

- **Fundo:** grafite sólido `#0E0D0C` (papel de parede "Charcoal", o novo padrão). Os outros fundos
  continuam em Configurações → Plano de fundo.
- **Relógio:** Roboto Light 204 px (a fonte já vem na TV, então não pesa), data acima (`#B9B2A8`) e uma
  saudação abaixo (`#8F887E`) que muda sozinha: Bom dia, Boa tarde ou Boa noite.
- **Seus apps:** banners 16:9. O selecionado cresce 10% e ganha um contorno `#F4F1EC`; os outros ficam a 80%.
- **Brilho:** uma luz suave da cor do banner do app selecionado (calculada do próprio banner), a 22%.
  É uma imagem de 128×128 desenhada uma vez e só movida, para não pesar em TV fraca.
- **Cartões de baixo:** HDMI, Play Store, Configurações (fundo `rgba(255,255,255,.05)`, borda `.08`) e
  **Adicionar app** (transparente, borda tracejada). Ícones da própria TV.
- **Rodapé:** "**OK** abre   **Segure OK** para mover, trocar ou remover".
- **Configurações → Opcionais:** liga/desliga de recursos pela tela, explicado abaixo.

Medido na primeira TCL: ~30 MB de memória e 3–6% de quadros lentos ao passear pelos apps, igual à tela
original do tv-detox.

## Opcionais: ligar e desligar pela tela

Qualquer app que o kit desliga pode virar um **toggle na TV**: continua desligado (não roda e não ocupa
memória), mas aparece na tela inicial em **Configurações → Opcionais**, onde dá para ligar e desligar pelo
controle, sem notebook. O `limpar.sh` pergunta isso de cada app:

```text
  com.google.android.katniss  busca por voz
    [d/t/m] (sugestão: t)
```

`d` desliga de vez, `t` desliga e vira toggle, `m` mantém ligado. A sugestão vem de `desligar.txt`. Os
toggles de cada TV ficam em `registros/<serial>-opcionais.txt`, e o `tela.sh` monta a seção com eles. Rode
o `tela.sh` de novo sempre que a lista mudar.

Por padrão, três recursos que ficam rodando o tempo todo viram toggle:

| Toggle | App | O que deixa de funcionar quando desligado |
|---|---|---|
| **Transmitir do celular** | `com.google.android.apps.mediashell` | Mandar vídeo do celular para a TV (Chromecast embutido) |
| **Busca por voz** | `com.google.android.katniss` | O botão de microfone do controle |
| **Celular como controle** | `com.google.android.tv.remote.service` | Usar o app Google TV do celular como controle e teclado |

| Mockup | Na TV |
|---|---|
| ![Mockup da seção Opcionais](design/mockup-opcionais.png) | ![Seção Opcionais na TV](design/tv-opcionais.png) |

**Para ligar ou desligar, pelo controle:**

1. Na tela inicial, abra **Configurações → Opcionais**. Cada item mostra se está **Ligado** ou **Desligado**.
2. Aperte **OK** no recurso. Abre a página dele nas Configurações do Android.
3. Escolha **Ativar** (ou **Desativar**) e aperte Voltar para retornar à tela inicial.

![Página do recurso com o botão Ativar](design/tv-ativar.png)

**Por que dois passos e não um botão só:** o Android não deixa um app comum (como esta tela inicial) ligar
ou desligar outro app; só o próprio sistema ou o adb podem. Por isso a seção mostra o estado e leva
direto à página do sistema, onde o botão **Ativar/Desativar** funciona sem notebook e sem depuração.

**Pelo notebook,** com a Depuração USB ligada, `scripts/tv-toggle` faz o mesmo:

```sh
scripts/tv-toggle status        # mostra os três
scripts/tv-toggle cast on       # liga Transmitir do celular
scripts/tv-toggle voz off       # desliga Busca por voz
scripts/tv-toggle celular on    # liga Celular como controle
TV=192.168.1.50:5555 scripts/tv-toggle status   # outra TV
```

Observações:

- A seção só lista os apps que existem na TV. Se nenhum existir, ela some do menu.
- Os três acima aparecem com nome em português; qualquer outro app aparece com o nome que o Android dá a ele.
- O `tv-toggle` do notebook conhece só os três padrão; para os outros, use `adb shell pm enable|disable-user --user 0 <pacote>`.
- Se a atualização de um deles foi removida para liberar espaço (como na segunda TCL), ao ligar a Play Store
  baixa a atualização de novo, desde que haja espaço livre.
- Os textos estão em português e inglês; nos outros idiomas da TV aparecem em inglês.

## O que aprendemos na primeira TCL (RT41K, Android TV 9, 1,4 GB)

- **Antes e depois:** 635 MB livres no início e ~740 MB depois. A TV também passou a usar ~150 MB a menos de swap.
- **`com.tcl.tv` e `com.tcl.tvinput` ficam ligados:** sem eles o HDMI para de funcionar.
- **`com.tcl.appstatecontroller` religa a conta TCL (`com.tcl.usercenter`) a cada boot.** Não desligue
  esse controlador: ele também desliga a propaganda de boot. A conta TCL usa só ~7 MB, deixe estar.
- **`com.tcl.copydatatotv` é PERSISTENT:** o Android não deixa desligar.
- **Animações do sistema ficam ligadas:** a tela inicial usa elas, e a medição mostrou que não pesam.
- **Sono de 5 min:** se a TV dormir enquanto você assiste algo pelo HDMI (console, TV a cabo), aumente
  `SLEEP_MIN` e rode `ajustes.sh` de novo, ou use `desfazer.sh --so-ajustes`.
- **OLED:** mantenha o protetor de tela ligado. Esta TV é LED, então não importa aqui.

## O que aprendemos na segunda TCL (MT9221, Android TV 11, 1 GB)

- **Disco quase cheio impede instalar a tela:** o Android só instala com uns 10% livres (~277 MB nesta TV).
  `adb shell pm trim-caches 999G` limpa os caches com segurança. Se não bastar, remova as atualizações de um
  opcional já desligado, sempre **com o nome do pacote** (sem pacote, o comando remove as atualizações de
  TODOS os apps de sistema): `adb shell pm uninstall-system-updates com.google.android.apps.mediashell`.
  Isso liberou 113 MB. Depois desligue o app de novo, porque ele volta ligado.
- **A TCL religa a Alexa (`com.tcl.smartalexa`) a cada boot.** Ela fica parada e não gasta memória, deixe estar.
- **Rakuten TV e Stan já vêm desligados pela TCL** (fora da região). O adb nem consegue mudar o estado deles.
- **`com.tcl.guard` e `com.tcl.system.server` são PERSISTENT.** `com.tcl.ttvs` (~40 MB) pode ser desligado.
- **Sem `com.tcl.appstatecontroller`** nesta TV: a conta TCL ficaria desligada.

## Se algo der errado

- **Travou no logo ou fica reiniciando:** se o adb ainda conecta, rode `sh scripts/desfazer.sh`. Se não
  conecta, siga a seção de ajuda do README do tv-detox.
- **HDMI não troca:** `adb shell pm enable com.tcl.tv`.
- **Religar um app específico:** `adb -s <ip>:5555 shell pm enable <pacote>`. A lista está em `registros/`.
