# CapiFind! — instruções para o Claude Code

CapiFind! ("Encontre o capi"): puzzle de lógica no tabuleiro com capivaras
escondidas, em Flutter (iPhone, Android e web). O jogo se chamava
CapiTermas: o repositório, o pacote Dart (`capi_termas`) e o site
(capitermas.vercel.app) mantêm o nome antigo. Regras do jogo, comandos e
publicação do site: veja o `README.md`.

## Fluxo de trabalho

- **Nada vai direto para `main`.** Toda mudança vai numa branch
  (`claude/<assunto>`) e entra por pull request, com o **CI verde**.
- Antes de abrir o PR: `dart format lib test tool`, `flutter analyze` e
  `flutter test`.
- Textos para o jogador, documentação e mensagens de commit/PR em
  português.
- **Lojas:** o envio é pelos workflows `iOS: TestFlight` e `Android: Play
  Store` (Actions → Run workflow). **Teste interno e TestFlight podem ser
  enviados sem perguntar.** **Produção (Play Store ou App Store) só depois
  de o Carlos confirmar no chat, a cada versão** (e com as notas de
  `distribution/whatsnew/` revisadas). Para produção na Play, promova a
  versão já testada (`promover-para-producao`), sem compilar de novo.
- Cada envio à Play precisa de um número novo depois do `+` no
  `pubspec.yaml`; o build do TestFlight é o número da execução do
  workflow. Passo a passo e secrets: `docs/publicacao.md`.
- Textos e capturas da App Store: workflow `iOS: ficha da App Store`
  (`fastlane deliver`, nunca envia para revisão), a partir de
  `docs/loja/app-store.md`; detalhes no fim desse arquivo.

## Pontos de atenção

- O jogo fala português, inglês, espanhol, francês, alemão e italiano.
  **Todo texto que o jogador vê passa por `tr('texto em português')`** (ou
  `trN` para plural), com a tradução em `lib/l10n/`. O teste
  `test/traducoes_test.dart` falha se faltar tradução em algum idioma ou
  se uma tela não couber, e `test/glifos_test.dart` se a fonte não tiver
  um caractere: rode-os ao criar ou mudar texto. Idioma novo: veja o
  comentário do `enum Idioma` em `lib/l10n/idioma.dart`.
- Anúncios seguem `PoliticaDeAnuncios` em `lib/services/anuncios.dart`: sem
  banner, nada durante a partida, intersticial só entre fases, nunca antes
  da fase 6 nem nos primeiros 5 minutos, 6 minutos entre anúncios, nunca
  para quem comprou "Sem anúncios" ou é do Clube. Exceção: o anúncio
  **premiado pedido pelo jogador** pode aparecer durante a partida (dica,
  lupa, ajudas e liberar o "marcar automático" na fase).
- O "marcar automático" é do Clube: a regra fica em
  `lib/core/automatico.dart` (grátis para todos até a fase
  `ultimaFaseComAutomaticoGratis`; fora isso, anúncio premiado libera só
  naquela partida; "Sem anúncios" sozinho não dá direito; fase do dia não
  é grátis).
- Ajudas de consumo (Achar capi, Folhinhas, Voltar erro): regra e
  estoque inicial em `lib/core/ajudas.dart`: quem começa ganha uma de cada
  e uma dica, nada além disso (decisão do Carlos). Sem estoque, o jogador vê um
  vídeo premiado; o Clube usa sem limite. Vencer um Desafio pela primeira
  vez dá uma só ajuda, em rodízio. Não há moeda no jogo, e o tabuleiro
  nunca começa com casas entregues (sem pedras nem laranjas): decisão do
  Carlos.
  Achar capi e Folhinhas contam como dica nas estrelas. Desfazer é livre.
- A primeira vitória é guiada (aprovado pelo Carlos em 27/12/2026): na fase 1,
  até o jogador vencer uma vez, a próxima casa certa brilha, de graça e
  sem contar como dica (`partidaGuiada` em `lib/screens/jogo.dart`,
  `Partida.guia`). Nela, o segundo toque vale mesmo devagar.
- Anúncios (AdMob) e compras (`in_app_purchase`) são de verdade desde a
  0.2.0 (`docs/admob.md`, `docs/compras.md`); a versão simulada fica só
  para os testes e a web em depuração. IDs do AdMob num lugar só
  (`lib/services/config_anuncios.dart`, o manifesto e o `Info.plist`):
  **antes de enviar à produção, `dart run tool/verificar_ids.dart` tem de
  passar**. Mudou o que os anúncios ou as compras coletam? Atualize junto
  `web/privacidade/`, `web/termos/`, `ios/Runner/PrivacyInfo.xcprivacy` e
  `docs/loja/formularios.md`. Não acrescente SDKs nem permissões que o
  jogo não usa.
- Estatísticas de uso (Firebase Analytics): `Estatisticas.evento(...)`, em
  `lib/services/estatisticas.dart`; eventos, consentimento e como ligar em
  `docs/estatisticas.md`. Sem a configuração do Firebase nada é medido.
  O jogador desliga em Configurações → Estatísticas de uso (ligada por
  padrão, como no CapiHard). Evento novo entra na tabela de lá; se mudar
  o que é coletado, atualize a seção 5 de `web/privacidade/`.
- Mudou o gerador ou a curva de fases? `dart run tool/gerar_fases.dart`
  regenera `assets/fases.json` (toda fase com solução única, só lógica).
- Ícone e abertura saem de `tool/gerar_icone.py`; não edite os PNGs à mão.
- Álbum de capis: cada Desafio vencido revela uma capi
  (`lib/core/album.dart`); é só coleção, sem vantagem, e sai das fases
  concluídas. As imagens (`assets/album/`) saem de `tool/gerar_boia.py` e
  `tool/gerar_album.py`; não as edite à mão.
- Áudio: as trilhas (`assets/audio/musica/menu.mp3` e `fases.mp3`) saem de
  `tool/gerar_musica.py` e os efeitos (`assets/audio/*.wav`) de
  `tool/gerar_sons.py` (Python com numpy e ffmpeg); são originais, não
  edite nem troque os arquivos à mão. Quem toca é `lib/services/audio.dart`
  (menu fora da partida, fases dentro; nos testes, o `MotorMudo`).
- O app abre pela tela de carregamento (`lib/screens/carregamento.dart`),
  no mesmo pêssego da abertura nativa.
- **Nunca mude `com.capifind.app`** (Android e iOS) nem gere outra chave
  de envio do Android. Chaves e senhas nunca entram no repositório.

## Titular

CHS CONSULTORIA LTDA (marca CHS TECH), contato@chstech.dev.br,
https://www.chstech.dev.br. Time da Apple: `AJJKP7NQYU`.
