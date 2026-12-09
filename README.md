# CapiTermas

Quebra-cabeça de lógica com capivaras nas termas, em Flutter, para iPhone,
Android e navegador. Publicado por CHS CONSULTORIA LTDA (CHS TECH).

## O jogo

Cada fase é um tabuleiro dividido em piscinas termais. O jogador põe
**uma capivara em cada linha, em cada coluna e em cada piscina**, sem que
duas se encostem (nem na diagonal).

- **Pedras** ocupam a casa: ali não entra capivara.
- **Laranjas** têm um número: quantas capivaras estão nas 8 casas em volta.
- **3 gotas de água quente** por fase: cada capivara posta onde não deve
  custa uma gota. Sem gotas, dá para continuar (anúncio premiado ou Clube)
  ou recomeçar.
- **Dicas** mostram a próxima casa certa e explicam o raciocínio.
- **60 fases de campanha** e uma **fase do dia**. Toda fase tem solução
  única e sai só com lógica (conferido pelo gerador).
- Idiomas: português, inglês e espanhol.
- Anúncios do Google AdMob (premiado e intersticial, com consentimento
  UMP) e compras das lojas (`in_app_purchase`) desde a 0.2.0: veja
  `docs/admob.md` e `docs/compras.md`. A política de quando um anúncio pode
  aparecer está em `PoliticaDeAnuncios` (`lib/services/anuncios.dart`). No
  site (web) não há anúncios nem loja. Sem Firebase.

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

Desenha o ícone (a capivara de `assets/capi/filhote_dormindo.webp` numa
piscina termal) e gera todos os tamanhos: lojas (`docs/loja/`), iOS
(`AppIcon` e `LaunchImage`), Android (ícone comum, adaptativo e abertura) e
web (`web/icons`, `web/favicon.png`).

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

- Identificador nos dois sistemas: **`com.capitermas.app`** (nunca muda
  depois do primeiro envio).
- iOS: workflow **iOS: TestFlight** (Actions → Run workflow).
- Android: workflow **Android: Play Store** (faixas `verificar`,
  `internal`, `production`, `promover-para-producao`).
- Passo a passo do primeiro envio (o que fazer à mão nas lojas e os
  secrets do GitHub): [`docs/publicacao.md`](docs/publicacao.md).
- Textos das lojas: [`docs/loja/`](docs/loja/). Notas da versão da Play
  Store: [`distribution/whatsnew/`](distribution/whatsnew/).
