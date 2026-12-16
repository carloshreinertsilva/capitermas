# Publicação: o primeiro envio ao TestFlight e ao teste interno da Play

Passo a passo do que o Carlos precisa fazer **à mão**, em ordem, para o
CapiFind! chegar ao TestFlight (iPhone) e ao teste interno da Google Play.
Depois do primeiro envio, os workflows do GitHub fazem o resto.

O projeto já está pronto para isso: identificador `com.capifind.app` no
Android e no iOS, assinatura do Android lendo a chave de envio, assinatura
do iOS feita pelo próprio workflow, ícones, abertura, páginas de
privacidade e termos, e os textos das lojas em `docs/loja/`.

---

## 0. Antes de tudo

1. **Repositório no GitHub** (privado), com este projeto na `main`.
2. **Site no ar**, porque as duas lojas pedem a URL da política de
   privacidade:
   ```bash
   flutter build web --release
   cp vercel.json build/web/
   vercel deploy build/web --prod
   ```
   Crie o projeto da Vercel com o nome `capitermas`, para o endereço ser
   `https://capitermas.vercel.app` (é o que está nos textos das lojas). Se
   ficar outro, troque o endereço em `docs/loja/*.md`. Confira que abrem:
   `/privacidade` e `/termos`.

---

## 1. Apple (TestFlight)

### 1.1 Chave da API do App Store Connect (3 secrets)

O workflow usa a API da Apple para criar, a cada envio, o certificado e o
perfil de assinatura "CapiTermas CI" (e apagá-los no fim). A chave é da
conta, não do app: **dá para usar a mesma do CapiBlocks**.

- Se você ainda tem o arquivo `AuthKey_XXXXXXXX.p8` do CapiBlocks: use-o.
- Se não tem (o GitHub não deixa ler um secret de volta): App Store Connect
  → **Usuários e acesso → Integrações → App Store Connect API → Chaves da
  equipe → +**, função **Admin**. Baixe o `.p8` (só dá para baixar uma
  vez) e guarde num lugar seguro.

| Secret no GitHub | De onde vem |
|---|---|
| `ASC_ISSUER_ID` | O "ID do emissor" no topo da página de chaves da API |
| `ASC_KEY_ID` | O "ID da chave" na linha da chave |
| `ASC_KEY_P8` | O conteúdo inteiro do arquivo `.p8` (com as linhas `-----BEGIN PRIVATE KEY-----` e `-----END PRIVATE KEY-----`) |

Cadastre em: repositório no GitHub → **Settings → Secrets and variables →
Actions → New repository secret**.

### 1.2 Registrar o identificador do app

developer.apple.com → **Certificates, IDs & Profiles → Identifiers → +** →
**App IDs** → **App**:

- Description: `CapiFind`
- Bundle ID: **Explicit**, `com.capifind.app`
- Capabilities: não marque nada (o app não usa nenhuma).

(O workflow também registra o identificador sozinho se ele não existir,
mas o App Store Connect só deixa criar o app depois que ele existe.)

### 1.3 Criar o app no App Store Connect

App Store Connect → **Apps → + → Novo app**:

- Plataforma: **iOS**
- Nome: `CapiFind!` (o nome precisa ser único na App Store; se estiver
  ocupado, use o nome com o subtítulo, como em `docs/loja/app-store.md`)
- Idioma principal: **Português (Brasil)**
- ID do pacote: `com.capifind.app`
- SKU: `capifind-ios`
- Acesso: completo

Não precisa preencher a ficha da loja para o TestFlight interno. Para
deixar adiantado, use `docs/loja/app-store.md` e `docs/loja/formularios.md`.

### 1.4 Enviar ao TestFlight

GitHub → **Actions → iOS: TestFlight → Run workflow** (branch `main`).
Leva uns 20 a 30 minutos. O número do build é o número da execução do
workflow; a versão (por exemplo `0.2.0`) vem do `pubspec.yaml`.

Depois que a Apple processar o build (de 10 a 30 minutos, chega um
e-mail): App Store Connect → o app → **TestFlight → Testes internos → +**,
crie um grupo, adicione os testadores (pessoas da equipe da conta) e o
build. Eles instalam pelo app TestFlight.

> Testadores **externos** (fora da equipe) exigem a revisão beta da Apple
> e a ficha de privacidade preenchida. Veja `docs/loja/formularios.md`
> (privacidade, anúncios e compras) antes disso.

Se o workflow falhar com limite de certificados: a conta tem um número
máximo de certificados de distribuição. O workflow revoga o seu no fim,
mas uma execução interrompida pode deixar um para trás; apague em
developer.apple.com → Certificates (os de nome "CapiTermas CI" ou
"CapiBlocks CI" que não estejam em uso). Evite rodar o TestFlight do
CapiBlocks e do CapiTermas ao mesmo tempo.

### 1.5 Ficha da App Store (textos e capturas)

Os textos e as capturas da página da App Store vão pelo workflow **iOS:
ficha da App Store** (`fastlane deliver`, sem binário e sem enviar para
revisão), com a mesma chave do TestFlight. Como usar e o que continua à
mão: `docs/loja/app-store.md`, seção "Envio da ficha pelo GitHub Actions".

---

## 2. Google Play (teste interno)

### 2.1 Chave de envio (4 secrets)

A Play Store exige que o `.aab` seja assinado com uma chave sua (a *chave
de envio*); com a "Assinatura de apps do Google Play", a Google guarda a
chave final. **É uma chave nova, só do CapiTermas** (não use a do
CapiBlocks).

1. No PowerShell, na pasta do projeto (precisa do Android Studio, que traz
   o `keytool`):
   ```powershell
   powershell -ExecutionPolicy Bypass -File tool\gerar_chave_android.ps1
   ```
2. Ele cria `%USERPROFILE%\capitermas-chave\capitermas-upload.jks` e
   `capitermas-upload.base64.txt`. **Guarde o `.jks` e a senha** num
   gerenciador de senhas e numa cópia de segurança. Nunca no repositório
   (o `.gitignore` já bloqueia `*.jks` e `key.properties`).
3. Secrets no GitHub:

| Secret | Valor |
|---|---|
| `CAPI_KEYSTORE_BASE64` | conteúdo de `capitermas-upload.base64.txt` |
| `CAPI_KEYSTORE_PASSWORD` | a senha |
| `CAPI_KEY_PASSWORD` | a mesma senha |
| `CAPI_KEY_ALIAS` | `upload` |

Para gerar um `.aab` assinado no seu computador, crie `android/key.properties`
(fica fora do git):

```
storeFile=C:/Users/<você>/capitermas-chave/capitermas-upload.jks
storePassword=<senha>
keyAlias=upload
keyPassword=<senha>
```

### 2.2 Criar o app na Play Console

Play Console → **Criar app**:

- Nome: `CapiFind! Puzzle de Tabuleiro`
- Idioma padrão: **Português (Brasil) – pt-BR**
- **Jogo**, **Gratuito**
- Aceite as declarações.

No **Painel**, preencha as tarefas de "Configurar o app" com as respostas
de `docs/loja/formularios.md`: política de privacidade
(`https://capitermas.vercel.app/privacidade`), acesso ao app, anúncios
(**Sim**, desde a 0.2.0), ID de publicidade, classificação de conteúdo, público-alvo,
segurança dos dados, apps governamentais, recursos financeiros, saúde. E a
**Página principal da loja** com os textos de `docs/loja/play.md` e o ícone
`docs/loja/icone-512.png`, o recurso gráfico `docs/loja/banner-1024x500.png`
e as capturas de `docs/loja/capturas/play/<idioma>/` (como refazê-los: veja
o `README.md`).

### 2.3 Primeiro envio: à mão

A API da Play só aceita envios depois que o app tem **um** `.aab` enviado
pela Play Console. Então o primeiro vai à mão:

1. Com os 4 secrets cadastrados, rode o **CI** na `main` (Actions → CI →
   Run workflow) e baixe o artefato **capitermas-aab** (o job "Android
   (.aab)"). Ele sai assinado com a chave de envio. (Ou gere no seu
   computador com o `key.properties`: `flutter build appbundle --release`.)
2. Play Console → **Testar e lançar → Teste interno → Criar nova versão**.
3. Aceite a **Assinatura de apps do Google Play** (chave gerenciada pela
   Google).
4. Envie o `app-release.aab`, cole as notas de
   `distribution/whatsnew/whatsnew-pt-BR`, **Salvar → Revisar → Lançar**.
5. Aba **Testadores**: crie uma lista com os e-mails e copie o link de
   participação para os testadores.

### 2.4 Conta de serviço (1 secret) e os próximos envios

O workflow **Android: Play Store** usa uma conta de serviço do Google
Cloud. **Dá para usar a mesma do CapiBlocks** (play-publicador):

1. Play Console → **Usuários e permissões** → a conta de serviço (o e-mail
   `...@...iam.gserviceaccount.com`) → **Permissões do app → Adicionar
   app → CapiFind!**, com: ver informações do app, lançar em faixas de
   teste, lançar em produção, gerenciar versões de teste.
2. Secret `PLAY_SERVICE_ACCOUNT_JSON` = o conteúdo inteiro do arquivo JSON
   da chave da conta de serviço. Se você não tem mais o arquivo: Google
   Cloud Console → IAM → Contas de serviço → a conta → **Chaves → Adicionar
   chave → JSON**.
3. Teste: **Actions → Android: Play Store → Run workflow → faixa
   `verificar`**. Deve terminar com "Chave ok".
4. Próximos envios: **suba o número depois do `+`** no `pubspec.yaml`
   (o primeiro foi `0.1.0+1`, o próximo `0.1.0+2`...), atualize
   `distribution/whatsnew/` e rode o workflow com a faixa **`internal`**.

Para produção (só com a confirmação do Carlos): **`promover-para-producao`**
leva a versão que está no teste interno para produção, sem compilar de novo.

---

## 3. Resumo dos secrets do GitHub

| Secret | Usado por | Origem |
|---|---|---|
| `ASC_ISSUER_ID` | iOS: TestFlight e iOS: ficha da App Store | App Store Connect → Integrações → API (igual ao CapiBlocks) |
| `ASC_KEY_ID` | iOS: TestFlight e iOS: ficha da App Store | idem |
| `ASC_KEY_P8` | iOS: TestFlight e iOS: ficha da App Store | arquivo `.p8` da chave (igual ao CapiBlocks) |
| `PLAY_SERVICE_ACCOUNT_JSON` | Android: Play Store | JSON da conta de serviço (pode ser a do CapiBlocks, com acesso ao CapiTermas) |
| `CAPI_KEYSTORE_BASE64` | CI e Android: Play Store | `tool/gerar_chave_android.ps1` (chave **nova**, do CapiTermas) |
| `CAPI_KEYSTORE_PASSWORD` | CI e Android: Play Store | a senha escolhida |
| `CAPI_KEY_ALIAS` | CI e Android: Play Store | `upload` |
| `CAPI_KEY_PASSWORD` | CI e Android: Play Store | a mesma senha |

Se os dois jogos ficarem numa organização do GitHub, os 4 secrets da Apple
e o da Play podem ser secrets da organização, compartilhados; os
`CAPI_KEY*` têm de ser do repositório (cada jogo tem a sua chave).

---

## 4. O que NÃO pode mudar depois do primeiro envio

- **O identificador `com.capifind.app`** (`applicationId` no Android,
  bundle id no iOS). Outro identificador é outro app para as lojas.
- **A chave de envio do Android** (`capitermas-upload.jks` e a senha). Se
  ela se perder, a troca só sai pelo suporte do Google e demora. Guarde
  bem; não rode `gerar_chave_android.ps1` de novo.
- **Gratuito na Play Store**: um app publicado como gratuito nunca pode
  virar pago (a receita vem de anúncios e compras dentro do app).
- **Os números de versão só sobem**: o número depois do `+` no
  `pubspec.yaml` (Android) a cada envio, e o build do iOS (é o número da
  execução do workflow, que já só cresce). Um número usado não volta.
- **SKU da App Store** (`capifind-ios`) e o **time da Apple**
  (`AJJKP7NQYU`): não mudam.
- Quando forem criados, **os IDs dos produtos e das assinaturas**
  (`clube_mensal`, `clube_anual`, `sem_anuncios`, `dicas_5`, `dicas_20`, `ajudas_5` em
  `lib/services/loja.dart`): um ID usado não pode ser reaproveitado, nem
  depois de apagado.

Podem mudar à vontade: nome exibido, textos e imagens das lojas, ícone,
versão (`0.1.0`), idiomas da ficha.

---

## 5. Antes de ir além do teste interno

- Capturas de tela (iPhone e Android) e o recurso gráfico 1024×500: já
  estão em `docs/loja/` (nos seis idiomas); suba-os nas fichas.
- Anúncios e compras de verdade (0.2.0): criar os apps e blocos no AdMob
  e trocar os IDs (`docs/admob.md`; `dart run tool/verificar_ids.dart`
  tem de passar), criar os produtos e assinaturas nas lojas
  (`docs/compras.md`) e responder os formulários de
  `docs/loja/formularios.md`.
