# CapiFind!

**Encontre o capi!** Puzzle de lógica no tabuleiro, com capivaras
escondidas, em Flutter, para iPhone, Android e navegador. Publicado por
CHS CONSULTORIA LTDA (CHS TECH).

O nome do jogo mudou de CapiTermas para CapiFind!; o repositório, o pacote
Dart (`capi_termas`) e o endereço do site (capitermas.vercel.app)
continuam com o nome antigo.

## O jogo

Cada fase é um tabuleiro de blocos coloridos. As capivaras estão
escondidas: **uma em cada linha, em cada coluna e em cada cor**, sem que
duas se encostem (nem na diagonal).

- **1 toque** numa casa deixa uma folhinha ("aqui não tem capi"); outro
  toque tira. Arrastar o dedo deixa folhinhas em várias casas.
- **2 toques rápidos** (até 350 ms) acham o capi: a capivara aparece.

- **Pedras** ocupam a casa: ali não entra capivara.
- **Laranjas** têm um número: quantas capivaras estão nas 8 casas em volta.
- **3 lupas** por fase: procurar a capivara onde ela não está custa uma
  lupa (aparece o balão "Não tem capi aqui!"). Sem lupas, dá para
  continuar (anúncio premiado ou Clube) ou recomeçar.
- **Dicas** mostram a próxima casa certa e explicam o raciocínio.
- **60 fases de campanha** e uma **fase do dia**. Toda fase tem solução
  única e sai só com lógica (conferido pelo gerador).
- Idiomas: português, inglês, espanhol, francês, alemão e italiano
  (`lib/l10n/`; as páginas de privacidade e termos seguem só em
  português, inglês e espanhol).
- Anúncios do Google AdMob (premiado e intersticial, com consentimento
  UMP) e compras das lojas (`in_app_purchase`) desde a 0.2.0: veja
  `docs/admob.md` e `docs/compras.md`. A política de quando um anúncio pode
  aparecer está em `PoliticaDeAnuncios` (`lib/services/anuncios.dart`). No
  site (web) não há anúncios nem loja. Estatísticas de uso (Firebase
  Analytics) prontas, mas sem medir nada até o Firebase ser configurado;
  o jogador desliga em Configurações → Estatísticas de uso:
  `docs/estatisticas.md`.

## Rodar

Precisa do Flutter 3.47 (o mesmo do CI, `FLUTTER_VERSION` em
`.github/workflows/ci.yml`).

```bash
flutter pub get
flutter run                 # celular ou emulador conectado
flutter run -d chrome       # navegador
```

O Android SDK desta máquina fica em `D:\Claude\android-sdk`.

## Testar

```bash
dart format lib test tool   # formatação (o CI recusa código fora do padrão)
flutter analyze
flutter test
```

`--dart-define=TESTE=true` liga a árvore de acessibilidade para testes
automáticos no navegador.

## Gerar as fases

```bash
dart run tool/gerar_fases.dart
```

Gera e confere (solução única, resolvível só com lógica) as fases da
campanha e as fases do dia, e escreve `assets/fases.json`.

## Ícone e tela de abertura

```bash
python tool/gerar_icone.py   # precisa do Pillow: pip install pillow
```

Desenha o ícone (blocos coloridos e uma lupa grande com a capivara de
`assets/capi/filhote.webp` na lente) e gera todos os tamanhos: lojas (`docs/loja/`), iOS
(`AppIcon` e `LaunchImage`), Android (ícone comum, adaptativo e abertura) e
web (`web/icons`, `web/favicon.png`).

## Capturas de tela e recurso gráfico das lojas

```bash
python tool/gerar_capturas.py --playwright <pasta do Playwright>
python tool/gerar_banner.py
```

O primeiro compila a web com `--dart-define=TESTE=true`, joga de verdade no
Chromium (Playwright, instalado numa pasta fora do repositório; veja o
topo do script) e monta as capturas da Play (1080 × 1920) e da App Store
(1290 × 2796) nos seis idiomas, em `docs/loja/capturas/`. `--idiomas
pt-BR,de-DE` refaz só alguns; `--sem-build` reaproveita o `build/web`;
`--so-compor` só remonta as imagens (por exemplo, depois de mudar uma
frase em `FRASES`). O segundo desenha `docs/loja/banner-1024x500.png`.

## Site (Vercel)

O jogo também roda no navegador, e o mesmo site publica as páginas que as
lojas pedem: `web/privacidade/` e `web/termos/` (português, inglês e
espanhol na mesma página).

```bash
flutter build web --release
cp vercel.json build/web/   # no PowerShell: Copy-Item vercel.json build/web/
vercel deploy build/web --prod
```

`vercel.json` liga as URLs limpas (`/privacidade`, `/termos`) e impede o
cache dos arquivos de entrada do Flutter (para a versão nova aparecer na
hora). Endereço previsto: https://capitermas.vercel.app.

## Publicar nas lojas

- Identificador nos dois sistemas: **`com.capifind.app`** (nunca muda
  depois do primeiro envio).
- iOS: workflow **iOS: TestFlight** (Actions → Run workflow).
- Android: workflow **Android: Play Store** (faixas `verificar`,
  `internal`, `production`, `promover-para-producao`).
- Passo a passo do primeiro envio (o que fazer à mão nas lojas e os
  secrets do GitHub): [`docs/publicacao.md`](docs/publicacao.md).
- Textos das lojas: [`docs/loja/`](docs/loja/). Notas da versão da Play
  Store: [`distribution/whatsnew/`](distribution/whatsnew/).
