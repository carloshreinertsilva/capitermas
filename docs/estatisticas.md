# Estatísticas de uso (Firebase Analytics)

O jogo registra eventos anônimos (`lib/services/estatisticas.dart`) para
saber onde as pessoas param, quanto demoram e se voltam. O padrão é o do
CapiHard: os mesmos nomes de eventos, o mesmo serviço e a mesma forma de
configurar.

> **Configurado em 15/12/2026:** projeto `capifind` no Firebase (apps
> Android e iOS `com.capifind.app`), propriedade 570023179 no Google
> Analytics. Passa a medir na primeira versão publicada com esta
> configuração (0.3.2). As etapas 1, 2, 3 e 5 de "Como ligar" estão feitas
> e conferidas em 15/12/2026 (formulários das lojas, política no ar,
> definições personalizadas e acesso do painel diário) e ficam como
> referência. Falta a etapa 4: ver os eventos chegando.

## Eventos

| Evento | Quando | Dados |
|---|---|---|
| `abertura` | a tela inicial apareceu | `ms` (do início do app até ali), `primeira` (1 = ainda não viu as regras) |
| `tutorial_begin` | o primeiro cartão das regras apareceu (primeira fase jogada) | — |
| `tutorial_complete` | fechou o último cartão das regras | — |
| `level_start` | começou uma fase, ou recomeçou do zero depois de ficar sem lupas | `mode` (`campanha`, `diaria`), `level` (1 a 60; a fase do dia não tem) |
| `level_end` | a tentativa terminou | `mode`, `level`, `success`, `fim` (`venceu`, `recomecou`, `saiu`), `seconds`, `erros`, `dicas` |
| `reward_ad` | pediu um vídeo premiado | `onde` (`dica`, `lupa`, `automatico` e as ajudas `capi`, `folhas`, `volta`), `success` (1 = viu até o fim; 0 = fechou antes ou não havia vídeo) |
| `interstitial_ad` | apareceu um anúncio entre fases | — |
| `ad_revenue` | o AdMob informou quanto um anúncio rendeu (`onPaidEvent`) | `value` (na moeda, já dividido por 1.000.000), `currency` (código da moeda), `formato` (`recompensado`, `intersticial`), `precisao` (`estimated`, `precise`, `publisherProvided`, `unknown`) |

Onde cada um sai no código:

- `abertura`: `lib/main.dart` (`aoAbrir`).
- `tutorial_*`, `level_*` e `reward_ad`: `lib/screens/jogo.dart`.
- `interstitial_ad`: `lib/services/anuncios.dart` (só quando o anúncio
  apareceu de verdade).
- `ad_revenue`: `lib/services/admob_sdk.dart`, pela função
  `registrarReceitaDeAnuncio` de `lib/services/anuncios.dart`. É a
  estimativa do AdMob por impressão, como no CapiWisp!; o painel diário
  soma o `value`. Se um dia o AdMob for vinculado ao Firebase, o Google
  passa a mandar também `ad_impression` com o mesmo valor: não somar os
  dois.

**Primeira vitória:** `level_end` com `level` 1 e `fim` = `venceu` sobre
`level_start` com `level` 1, por versão do app. Da 0.4.1 em diante a fase 1
é guiada até a primeira vitória; antes, 17 de 199 venciam (18 a
26/12/2026). O primeiro alvo é metade.

`level_end` não sai se o celular fechar o app no meio da fase: a
desistência é `level_start` sem `level_end`, mais os `saiu`. "Reiniciar"
(limpar o tabuleiro, com o tempo correndo) não conta como outra tentativa.
O Firebase
mede sozinho a primeira abertura, as sessões, a retenção, o país e o
aparelho.

`seconds`, `erros`, `dicas`, `ms` e `value` são números (métricas); o resto vai como
texto (dimensões), com sim/não como `1`/`0`. Nenhum evento leva nome,
e-mail, localização nem identificador da pessoa.

## A chave "Estatísticas de uso"

A regra é a do CapiHard, sem diferença por país:

- **Configurações → Estatísticas de uso** (`lib/screens/configuracoes.dart`),
  uma chave com o subtítulo "Anônimas: ajudam a achar as fases em que as
  pessoas travam.", nos seis idiomas. Rótulo de acessibilidade:
  "Estatísticas de uso ligado" / "desligado".
- **Nasce ligada** (`Progresso.estatisticas`, guardada em
  `shared_preferences` na chave `estatisticas`). Quem desliga não é mais
  medido, e a escolha vale nas próximas aberturas.
- **Europa:** igual ao resto do mundo. A chave nasce ligada no Espaço
  Econômico Europeu, no Reino Unido e na Suíça também, e a mensagem de
  consentimento do Google (UMP) **não** liga nem desliga as estatísticas:
  ela cuida só dos anúncios. É a mesma escolha do CapiHard (coleta por
  padrão, com saída nos Ajustes e na política de privacidade); se um dia for preciso pedir antes na Europa, é aqui que
  muda (`main.dart`, onde `Estatisticas.iniciar` recebe `ligada`).
- A chave **só aparece onde há para onde mandar** (`Estatisticas.existe`):
  Android e iPhone com o Firebase configurado. Na web, nos testes e
  enquanto `firebase_config.dart` estiver vazio, ela não aparece.
- A coleta nasce **desligada** no Android (`AndroidManifest.xml`) e no
  iPhone (`Info.plist`): nada sai antes de o jogo ler a escolha do
  jogador (`aoAbrir`, em `lib/main.dart`). O que aconteceu até ali espera
  numa fila de no máximo 50 eventos e é jogado fora se a chave estiver
  desligada. Os sinais de anúncio ficam sempre negados: as estatísticas
  nunca alimentam anúncios.

## Como ligar (Carlos)

Os dois arquivos que o console do Firebase oferece para baixar **não
entram no repositório nem nos secrets do GitHub Actions** (estão no
`.gitignore`). Como no CapiHard, só os valores de dentro deles são
copiados para o código: são identificadores, não segredos, e vão dentro de
qualquer app publicado. O CI não muda.

### 1. Criar o projeto e os apps no Firebase

1. Em https://console.firebase.google.com, **Adicionar projeto** (por
   exemplo "CapiFind"), com o **Google Analytics ativado**, na mesma conta
   do Analytics dos outros jogos. Isso cria uma propriedade nova no GA.
2. No projeto, **Adicionar app → Android**: pacote `com.capifind.app`.
   Baixe o `google-services.json`. Pule os passos de "adicionar o SDK".
3. **Adicionar app → iOS**: ID do pacote `com.capifind.app`. Baixe o
   `GoogleService-Info.plist`. Pule os passos de SDK.

### 2. Copiar os valores

São **seis valores**: dois do projeto e, para cada plataforma, uma chave de
API e um ID do app. Todos entram em `lib/services/firebase_config.dart`;
os quatro do Android entram também no `firebase.xml`.

| # | Valor | Onde achar | Entra em `lib/services/firebase_config.dart` |
|---|---|---|---|
| 1 | Número do projeto | `google-services.json` → `project_info.project_number` (igual a `GCM_SENDER_ID` no `GoogleService-Info.plist`) | linha 15, `_numero` |
| 2 | ID do projeto | `google-services.json` → `project_info.project_id` (igual a `PROJECT_ID` no plist) | linha 18, `_projeto` |
| 3 | Chave de API do Android | `google-services.json` → `client[0].api_key[0].current_key` | linha 22, `apiKey` de `android` |
| 4 | ID do app Android | `google-services.json` → `client[0].client_info.mobilesdk_app_id` (formato `1:<número>:android:<hex>`) | linha 24, `appId` de `android` |
| 5 | Chave de API do iOS | `GoogleService-Info.plist` → `API_KEY` | linha 31, `apiKey` de `ios` |
| 6 | ID do app iOS | `GoogleService-Info.plist` → `GOOGLE_APP_ID` (formato `1:<número>:ios:<hex>`) | linha 33, `appId` de `ios` |

Confira antes de copiar: no `google-services.json`,
`client[0].client_info.android_client_info.package_name` tem de ser
`com.capifind.app`; no plist, `BUNDLE_ID` também (a linha 36,
`iosBundleId`, já está certa e não muda). Os valores 1 e 2 são os mesmos
nos dois arquivos.

Depois crie `android/app/src/main/res/values/firebase.xml` (arquivo novo)
com os valores do **Android**: o Analytics do Android lê daqui ao abrir,
antes do Dart, e sem o `google_app_id` ele se desliga sem avisar.

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="google_app_id" translatable="false">(valor 4)</string>
    <string name="gcm_defaultSenderId" translatable="false">(valor 1)</string>
    <string name="project_id" translatable="false">(valor 2)</string>
    <string name="google_api_key" translatable="false">(valor 3)</string>
</resources>
```

Esses dois arquivos **vão para o git**, por pull request. O teste
`test/estatisticas_test.dart` confere que o `firebase.xml` bate com o
`firebase_config.dart` (e que ele não existe enquanto a configuração
estiver vazia). O iPhone não precisa de arquivo: recebe os valores pelo
Dart. Nada mais muda: `AndroidManifest.xml`, `Info.plist`, Gradle e o CI
já estão prontos (o plugin `google-services` do Gradle não é usado).

### 3. Antes de enviar a versão às lojas

O que o app declara já está pronto para as estatísticas ligadas:

- `web/privacidade/index.html`, seção 5 (português, inglês e espanhol):
  o que o Firebase Analytics registra e como desligar. A página
  **não** é publicada sozinha com a `main`: publique o site (README, "Site
  (Vercel)") e confira que está no ar antes de enviar a versão.
- `ios/Runner/PrivacyInfo.xcprivacy`: interação com o produto e ID do
  dispositivo, para análise, sem vínculo com a identidade e sem
  rastreamento.
- `docs/loja/formularios.md`: o que muda em Segurança dos dados (Play) e
  em Privacidade do app (App Store), marcado com "(estatísticas)". **Os
  formulários das lojas são preenchidos à mão**, na Play Console e no App
  Store Connect, antes de a versão com o Firebase configurado ir à
  produção.
- Notas da versão (`distribution/whatsnew/`): a chave nova aparece para o
  jogador; vale uma linha quando a versão for fechada.

### 4. Conferir que está medindo

Com a versão instalada (teste interno ou TestFlight), jogue uma fase e veja
os eventos chegando em Firebase → Analytics → **DebugView** (ou em
"Tempo real", depois de alguns minutos). Se nada aparecer no Android,
confira o `firebase.xml`.

### 5. Definições personalizadas e o painel diário

1. No Google Analytics da propriedade nova, **Administrador → Definições
   personalizadas**: dimensões de evento `level`, `mode`, `success`, `fim`,
   `onde`, `primeira`, `formato` e `precisao`; métricas `seconds`,
   `erros`, `dicas` e `ms`. (`value` e `currency` são parâmetros que o
   Analytics já conhece: não precisam de cadastro.) Sem
   isso os eventos chegam, mas os dados não aparecem nos relatórios nem na
   API (e só valem dali em diante).
2. **Administrador → Gerenciamento de acesso da propriedade → +**: adicione
   `capiblocks-estatisticas@capiblocks.iam.gserviceaccount.com` com o papel
   **Leitor**. É a conta de serviço que o painel diário já usa nos outros
   jogos; ela só lê.
3. Anote o **ID da propriedade** (Administrador → Detalhes da propriedade)
   e passe para o painel.

## Testes

Nos testes, um destino falso (`EstatisticasDeTeste`) guarda os eventos:
`Estatisticas.iniciar(ligada: true, criar: () async => destino)`.
`test/estatisticas_test.dart` confere cada evento no ponto certo, a chave
das Configurações (padrão, persistência, os seis idiomas) e que sem
configuração nada quebra.
