# AdMob: o que criar no console e onde pôr os IDs

Os anúncios do CapiFind! são de verdade desde a versão 0.2.0 (Google
Mobile Ads, mesma conta AdMob do CapiBlocks, editor
`ca-app-pub-2477171262502738`). Os apps e os blocos do CapiFind! já existem no AdMob e os IDs estão no
código (tabela abaixo). Para lembrar:

- depuração (e compilações com `--dart-define=ADMOB_TESTE=true`) usam os
  blocos de teste do Google ("Test Ad");
- compilações de lançamento usam os blocos de verdade: **nunca clique
  nos próprios anúncios** (veja o aviso abaixo).

**Antes de enviar uma versão de produção**, rode:

```bash
dart run tool/verificar_ids.dart
```

Ele sai com erro e lista cada marcador `TODO_...` ou ID de teste que
sobrou. O CI não roda essa verificação (de propósito: o CI compila com os
marcadores).

## Onde cada ID entra (um lugar por valor)

| Valor | Arquivo | Hoje |
|---|---|---|
| ID do app Android (`ca-app-pub-...~...`) | `android/app/src/main/AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`) | `ca-app-pub-2477171262502738~5237570021` |
| ID do app iOS (`ca-app-pub-...~...`) | `ios/Runner/Info.plist` (`GADApplicationIdentifier`) | `ca-app-pub-2477171262502738~6421165890` |
| Premiado Android | `lib/services/config_anuncios.dart` → `premiadoAndroid` | `…/8855757546` |
| Intersticial Android | `lib/services/config_anuncios.dart` → `intersticialAndroid` | `…/4916512536` |
| Premiado iOS | `lib/services/config_anuncios.dart` → `premiadoIos` | `…/8400461976` |
| Intersticial iOS | `lib/services/config_anuncios.dart` → `intersticialIos` | `…/9570073417` |

Os IDs não são segredo (ficam visíveis dentro de qualquer app publicado).

## 1. Criar os apps e os blocos no AdMob

https://admob.google.com, com a conta da CHS CONSULTORIA LTDA.

1. **Apps → Adicionar app → Android**. Se ainda não estiver na Play Store
   (produção), responda que **não foi publicado**; o vínculo com a loja é
   feito depois. Nome: `CapiFind!`.
2. No app Android, **Blocos de anúncios → Adicionar**:
   - **Premiado** (com recompensa), nome sugerido `CapiFind Android -
     Premiado (dica e lupa)`. Recompensa: `1` `dica` (o valor do console não
     é usado pelo jogo; quem decide o prêmio é o app).
   - **Intersticial**, nome sugerido `CapiFind Android - Entre fases`.
3. Repita para **iOS** (app `CapiFind!`, ainda não publicado na App
   Store): `CapiFind iOS - Premiado (dica e lupa)` e `CapiFind iOS -
   Entre fases`.
4. Mande para o Claude (ou troque você mesmo nos arquivos da tabela):
   - os 2 IDs de app (`ca-app-pub-2477171262502738~0000000000`);
   - os 4 IDs de bloco (`ca-app-pub-2477171262502738/0000000000`).

> Nunca clique nos seus próprios anúncios reais. Para testar, use uma
> compilação de depuração, uma feita com `--dart-define=ADMOB_TESTE=true`
> ou cadastre o seu celular em **Configurações → Dispositivos de teste**.

## 2. Privacidade e mensagens (consentimento e ATT)

O app usa a mensagem de consentimento do Google (UMP): ela aparece sozinha
onde a lei exige, e **nenhum anúncio é pedido antes da resposta**. Nas
configurações do jogo aparece **"Opções de privacidade"** quando o UMP diz
que o jogador precisa poder mudar a escolha.

Em **Privacidade e mensagens**, para os dois apps do CapiFind!:

1. **GDPR (Europa, Reino Unido, Suíça)**: crie e publique a mensagem.
   Política de privacidade: `https://capitermas.vercel.app/privacidade`.
2. **Regulamentações estaduais dos EUA**: crie e publique a mensagem.
3. **IDFA (iOS)**: crie e publique a mensagem explicativa de rastreamento.
   É ela que mostra o pedido de rastreamento da Apple (ATT); o app não
   chama o ATT por conta própria (como o CapiBlocks). O texto do pedido do
   sistema está no `Info.plist` (`NSUserTrackingUsageDescription`, base em
   inglês) e, por idioma, em `ios/Runner/<idioma>.lproj/InfoPlist.strings`.
   Sem a mensagem de IDFA publicada, o pedido nunca aparece e o iPhone
   nunca entrega o IDFA; nesse caso responda na App
   Store que o app **não** rastreia.

## 3. app-ads.txt

A linha do Google para a conta é:

```
google.com, pub-2477171262502738, DIRECT, f08c47fec0942fa0
```

- O AdMob procura o arquivo na raiz do **site do desenvolvedor** informado
  na Play Console e na App Store. Se for `https://www.chstech.dev.br` (como
  no CapiBlocks), a linha **já está lá** (mesmo editor) e não há nada a
  fazer.
- Se o site informado for o do jogo, o arquivo já vai junto:
  `web/app-ads.txt` é publicado em `https://capitermas.vercel.app/app-ads.txt`
  no próximo deploy do site.

## 4. Depois que o app estiver nas lojas

Em **Apps → CapiFind! → Configurações do app**, vincule cada app à sua
loja (`com.capifind.app`). O AdMob revisa o app; até terminar, os
anúncios ficam limitados.

## Como o app usa os anúncios (resumo técnico)

- `lib/services/anuncios.dart`: `PoliticaDeAnuncios` (sem banner, nada na
  partida, intersticial só entre fases, nunca antes da fase 6 nem nos
  primeiros 5 minutos, 6 minutos entre anúncios de tela cheia, nunca para
  "Sem anúncios" ou Clube) e `AnunciosReais`, que aplica a política e pede
  à entrega.
- Exceção ao "nada na partida": o **premiado pedido pelo jogador** pode
  aparecer durante a partida. É o mesmo bloco premiado para tudo (dica,
  lupa, as ajudas de `lib/core/ajudas.dart` e liberar o "marcar automático" na fase, para quem não é do Clube;
  regra em `lib/core/automatico.dart`); o prêmio é decidido pelo app.
- `lib/services/admob_sdk.dart`: a entrega pelo SDK (consentimento,
  pré-carregamento de um premiado e um intersticial, validade de 55 min).
- Premiado sem vídeo (rede, sem preenchimento): aviso amigável, sem
  recompensa. Intersticial sem anúncio pronto: simplesmente não aparece.
- Público de 13+ (não é app infantil): `maxAdContentRating: PG`, como no
  CapiBlocks; sem `tagForChildDirectedTreatment`.
- Web (site de demonstração): sem AdMob. Nenhum intersticial; "Ver anúncio"
  vira "Ganhar 1 dica" / "Continuar (+1 lupa)" / "Liberar nesta fase", sem
  vídeo.
