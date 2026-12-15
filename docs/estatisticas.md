# Estatísticas de uso (Firebase Analytics)

O jogo registra eventos anônimos (`lib/services/estatisticas.dart`) para
saber onde as pessoas param, quanto demoram e se voltam. O padrão é o do
CapiHard: os mesmos nomes de eventos, o mesmo serviço e a mesma forma de
configurar.

> **Hoje nada é medido.** O CapiFind! ainda não tem app registrado no
> Firebase, e `lib/services/firebase_config.dart` está vazio de propósito.
> Enquanto estiver assim, o Firebase nem abre: o jogo compila, roda e
> passa nos testes igual. Para ligar, siga "Como ligar", abaixo. Não
> precisa de código novo.

## Eventos

| Evento | Quando | Dados |
|---|---|---|
| `abertura` | a tela inicial apareceu | `ms` (do início do app até ali), `primeira` (1 = ainda não viu as regras) |
| `tutorial_begin` | o primeiro cartão das regras apareceu (primeira fase jogada) | — |
| `tutorial_complete` | fechou o último cartão das regras | — |
| `level_start` | começou uma fase, ou recomeçou do zero depois de ficar sem lupas | `mode` (`campanha`, `diaria`), `level` (1 a 60; a fase do dia não tem) |
| `level_end` | a tentativa terminou | `mode`, `level`, `success`, `fim` (`venceu`, `recomecou`, `saiu`), `seconds`, `erros`, `dicas` |
| `reward_ad` | pediu um vídeo premiado | `onde` (`dica`, `lupa`, `automatico`), `success` (1 = viu até o fim; 0 = fechou antes ou não havia vídeo) |
| `interstitial_ad` | apareceu um anúncio entre fases | — |

Onde cada um sai no código:

- `abertura`: `lib/main.dart` (`aoAbrir`).
- `tutorial_*`, `level_*` e `reward_ad`: `lib/screens/jogo.dart`.
- `interstitial_ad`: `lib/services/anuncios.dart` (só quando o anúncio
  apareceu de verdade).

`level_end` não sai se o celular fechar o app no meio da fase: a
desistência é `level_start` sem `level_end`, mais os `saiu`. "Reiniciar"
(limpar o tabuleiro, com o tempo correndo) não conta como outra tentativa.
Os cartões das pedras e das laranjas não contam como tutorial. O Firebase
mede sozinho a primeira abertura, as sessões, a retenção, o país e o
aparelho.

`seconds`, `erros`, `dicas` e `ms` são números (métricas); o resto vai como
texto (dimensões), com sim/não como `1`/`0`. Nenhum evento leva nome,
e-mail, localização nem identificador da pessoa.

## Consentimento

- A coleta nasce **desligada** no Android (`AndroidManifest.xml`) e no
  iPhone (`Info.plist`), e os sinais de anúncio ficam sempre negados: as
  estatísticas nunca alimentam anúncios.
- O jogo só liga a coleta **depois** da mensagem de consentimento do Google
  (UMP, a mesma dos anúncios), e **só onde ela não é exigida**
  (`medicaoPermitidaCom`, em `lib/services/admob_sdk.dart`). No Espaço
  Econômico Europeu, no Reino Unido, na Suíça e onde mais houver mensagem
  configurada no AdMob, **nada é medido**, qualquer que seja a resposta.
  O que aconteceu antes de o consentimento responder espera numa fila e
  sai, ou é jogado fora, conforme a resposta.
- Motivo: o CapiFind! não tem a chave "Estatísticas de uso" que o CapiHard
  e o CapiBlocks têm nos Ajustes, então a pessoa não teria como recusar.
  Consequência: **Portugal e o resto da Europa ficam fora dos números**.
  Para medir lá também, o caminho é criar a chave nas configurações (texto
  novo, em seis idiomas) e trocar a regra.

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

Em `lib/services/firebase_config.dart`:

| Campo | No `google-services.json` (Android) | No `GoogleService-Info.plist` (iOS) |
|---|---|---|
| `_numero` | `project_info.project_number` | `GCM_SENDER_ID` |
| `_projeto` | `project_info.project_id` | `PROJECT_ID` |
| `apiKey` | `client[0].api_key[0].current_key` | `API_KEY` |
| `appId` | `client[0].client_info.mobilesdk_app_id` | `GOOGLE_APP_ID` |

Depois crie `android/app/src/main/res/values/firebase.xml` com os valores
do **Android** (o Analytics do Android lê daqui ao abrir, antes do Dart;
sem o `google_app_id` ele se desliga sem avisar):

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="google_app_id" translatable="false">(appId do Android)</string>
    <string name="gcm_defaultSenderId" translatable="false">(_numero)</string>
    <string name="project_id" translatable="false">(_projeto)</string>
    <string name="google_api_key" translatable="false">(apiKey do Android)</string>
</resources>
```

Esses dois arquivos **vão para o git**, por pull request. O teste
`test/estatisticas_test.dart` confere que o `firebase.xml` bate com o
`firebase_config.dart` (e que ele não existe enquanto a configuração
estiver vazia). O iPhone não precisa de arquivo: recebe os valores pelo
Dart.

### 3. Antes de enviar a versão às lojas

Ligar as estatísticas muda o que o app coleta. No mesmo pull request:

- `web/privacidade/index.html`: a seção 3 diz "Não usamos ferramentas de
  estatística próprias", nos três idiomas. Passa a ser falso: descrever o
  Firebase Analytics (eventos anônimos de uso, sem anúncios, fora dos
  lugares onde há mensagem de consentimento).
- `ios/Runner/PrivacyInfo.xcprivacy`: acrescentar "interação com o
  produto" para análise, sem vínculo com a identidade e sem rastreamento.
- `docs/loja/formularios.md` e os formulários das lojas (Segurança dos
  dados, na Play; Privacidade do app, na App Store): as interações no app
  passam a ser coletadas também pelo próprio jogo, para análise.

### 4. Conferir que está medindo

Com a versão instalada (teste interno ou TestFlight), jogue uma fase e veja
os eventos chegando em Firebase → Analytics → **DebugView** (ou em
"Tempo real", depois de alguns minutos). Se nada aparecer no Android,
confira o `firebase.xml`.

### 5. Definições personalizadas e o painel diário

1. No Google Analytics da propriedade nova, **Administrador → Definições
   personalizadas**: dimensões de evento `level`, `mode`, `success`, `fim`,
   `onde` e `primeira`; métricas `seconds`, `erros`, `dicas` e `ms`. Sem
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
`test/estatisticas_test.dart` confere cada evento no ponto certo, a regra
do consentimento e que sem configuração nada quebra.
