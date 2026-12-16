# Formulários das lojas — CapiFind!

Respostas sugeridas para os questionários da Play Console e do App Store
Connect, baseadas no que o app faz **desde a versão 0.2.0**: anúncios do
Google AdMob (premiado e intersticial, com a mensagem de consentimento do
Google), compras e assinaturas pelas lojas (`in_app_purchase`), sem
conta, sem permissões pedidas ao jogador, progresso só no
aparelho (`shared_preferences`). Veja `docs/admob.md` e `docs/compras.md`.

**Estatísticas de uso (Firebase Analytics, `docs/estatisticas.md`):** as
respostas abaixo já contam com elas, e valem a partir da versão em que o
Firebase for configurado (até lá o app não coleta nada por conta própria,
e as respostas antigas continuam certas). O que muda nos formulários está
marcado com **(estatísticas)**. Resumo:

- **Play, Segurança dos dados:** os tipos de dados são os mesmos que o
  AdMob já obrigava a declarar; muda a origem e a finalidade. "Interações
  no app" e "ID do dispositivo ou outros IDs" passam a ser coletados também
  pelo próprio jogo, para **Análise**: confira se "Análise" está marcada
  nos dois. Continuam "obrigatórios": a chave Configurações → Estatísticas
  de uso desliga o Firebase, mas o AdMob coleta os mesmos tipos (como no
  CapiHard). A pergunta sobre exclusão de dados ganha a chave e o e-mail.
- **App Store, Privacidade do app:** em "Identificadores › ID do
  dispositivo" e "Uso › Interação com o produto", marcar também a
  finalidade **Análise** (Analytics), não vinculada à identidade; a parte
  de análise não é rastreamento. O `PrivacyInfo.xcprivacy` já declara as
  duas.
- **Política de privacidade** (`web/privacidade`, seção 5): publicada no
  site antes de a versão chegar às lojas.

> Antes de enviar uma versão de produção: `dart run tool/verificar_ids.dart`
> (os IDs do AdMob) e as páginas `web/privacidade` e `web/termos`
> publicadas no site.

---

## Google Play

### Segurança dos dados (Conteúdo do app → Segurança dos dados)

| Pergunta | Resposta |
|---|---|
| Coleta ou compartilha algum dos tipos de dados exigidos? | **Sim** |
| Todos os dados são criptografados em trânsito? | **Sim** |
| O app permite criar conta? | **Não** (sem conta e sem login com contas externas) |
| Oferece um jeito de pedir a exclusão dos dados? (opcional) | **Não**: o jogo não tem conta nem servidor próprio; desinstalar apaga os dados do jogo, e os dados de anúncios são geridos na conta Google (Configurações → Google → Anúncios) e em Configurações → Opções de privacidade, no jogo. **(estatísticas)** As estatísticas de uso são desligadas em Configurações → Estatísticas de uso, e a exclusão das já registradas pode ser pedida a contato@chstech.dev.br (a política de privacidade diz isso) |
| Localização aproximada | Coletada e compartilhada · Publicidade ou marketing, Prevenção de fraudes e, só na coleta, Análise **(estatísticas**: o Firebase deduz a região pelo IP**)** · obrigatória (não opcional) · processada temporariamente: não |
| ID do dispositivo ou outros IDs (ID de publicidade; **(estatísticas)** e o identificador da instalação que o Firebase usa) | Coletado e compartilhado · Publicidade ou marketing, Análise, Prevenção de fraudes · obrigatório |
| Interações no app (atividade no app; **(estatísticas)** também as fases, o tempo, os erros e as dicas que o próprio jogo registra) | Coletadas e compartilhadas · Publicidade ou marketing, Análise · obrigatórias |
| Registros de falhas e Diagnóstico (informações e desempenho do app) | Coletados e compartilhados · Análise, Prevenção de fraudes · obrigatórios |
| Histórico de compras (informações financeiras) | Coletado (não compartilhado) · Funcionalidade do app (entregar e restaurar compras) e Análise **(estatísticas**: o Firebase registra sozinho os eventos de compra**)** · obrigatório |

Tudo o que é "coletado e compartilhado" vem do SDK do Google Mobile Ads;
o histórico de compras vem do Google Play Billing, no aparelho. Fonte
oficial do Google:
https://developers.google.com/admob/android/privacy/play-data-disclosure
(confira na hora de enviar: o Google atualiza essa lista).

**(estatísticas)** As interações no app e o identificador da instalação
vão também para o Firebase Analytics, só para análise (nunca para
anúncios). A lista do Google para o Firebase:
https://firebase.google.com/docs/android/play-data-disclosure (confira na
hora de enviar); a do Analytics fica em
https://support.google.com/analytics/answer/11582702. Formulário da Play
atualizado com tudo isto em 15/12/2026. O jogador pode desligar as estatísticas, mas a coleta
segue declarada como obrigatória, porque o AdMob coleta os mesmos tipos.

### Classificação de conteúdo (questionário IARC)

- E-mail: `contato@chstech.dev.br`
- Categoria: **Jogo**
- Violência, sangue, medo, sexo/nudez, linguagem ofensiva, drogas/álcool/tabaco: **Não** em todas.
- Jogos de azar ou simulação de apostas: **Não** (lupas e dicas são do próprio quebra-cabeça; nada do que se ganha ou compra é sorteado).
- Os usuários interagem ou trocam conteúdo entre si? **Não**.
- Compartilha a localização do usuário? **Não**.
- Permite comprar produtos digitais? **Sim** (refaça o questionário na versão 0.2.0 se ele foi respondido com "Não").
- Dentro de compras digitais: só **Compras de bens digitais**; itens
  aleatórios (caixas de itens) **Não**; troca de itens entre jogadores **Não**.
- Resultado obtido em 9/12/2026: **PEGI 3**, **ESRB Everyone**, **USK 0**,
  **IARC 3+** e, no Brasil, **14 anos** (a única resposta "Sim" foi a de
  compras digitais; as demais foram "Não").

### Público-alvo e conteúdo

- Faixas etárias: **13–15, 16–17 e 18+** (como no CapiBlocks; decisão do
  Carlos: não é app infantil). Marcar menores de 13 põe o app no programa
  "Families", que restringe anúncios e exige SDKs certificados. O app pede
  ao AdMob só anúncios de classificação **PG** (público geral).
- "O app pode atrair crianças sem querer?": **Sim** (os personagens são
  capivaras desenhadas). O Google só mostra um aviso; não obriga o
  programa Families. A ficha fala de puzzle de lógica para quem gosta de
  raciocinar, sem apelo infantil (outro app do mesmo dono foi recusado
  por "público-alvo impreciso" com ficha de aparência infantil).

### Anúncios

- "Seu app contém anúncios?": **Sim**.

### Acesso ao app

- **Sim, parte do app é restrita**: o jogo não tem login, mas o conteúdo pago
  (Sem anúncios, Clube, dicas) depende de compra. Na Play Console, uma
  entrada "No login - in-app purchases only", sem usuário nem senha, com a
  explicação (em inglês) de que não há conta e de que o conteúdo pago é
  liberado pelo Google Play Billing, que os revisores podem testar com uma
  conta de teste de licença.

### Status de comerciante e Termos de Serviço

- "Seu status de comerciante se aplica a este app?": **Sim** (herdado da
  conta da CHS).
- Termos de Serviço: `https://capitermas.vercel.app/termos/`.

### Outros

- **ID de publicidade** (Conteúdo do app → ID de publicidade): "O app usa
  um ID de publicidade?" **Sim**. Finalidades: **Publicidade ou marketing**
  (e Análise, Prevenção de fraudes, como o SDK do Google). A permissão
  `com.google.android.gms.permission.AD_ID` vem do SDK do AdMob.
- App de notícias? **Não** · Governamental / saúde / COVID? **Não** ·
  Serviços financeiros? **Não**.
- **Compras no app**: a ficha mostra "Contém anúncios" e "Compras no app"
  sozinha, a partir dos produtos criados (veja `docs/compras.md`).

---

## App Store Connect

### Privacidade do app (App Privacy)

"Você ou seus parceiros coletam dados deste app?" → **Sim**.

| Tipo de dado | Uso | Vinculado à identidade? | Usado para rastrear? |
|---|---|---|---|
| Identificadores › ID do dispositivo (IDFA, só se o jogador permitir no pedido do iPhone; **(estatísticas)** e o identificador da instalação, para análise) | Publicidade de terceiros, **Análise (estatísticas)** | Não | **Sim** (só a parte de publicidade) |
| Localização › Aproximada (IP) | Publicidade de terceiros, **Análise (estatísticas)** | Não | Sim (só a parte de publicidade) |
| Uso › Interação com o produto / Dados de publicidade (**(estatísticas)** a interação com o produto também é coletada pelo próprio jogo) | Publicidade de terceiros, Análise | Não | Sim (só a parte de publicidade) |
| Diagnóstico › Dados de falhas e desempenho | Análise | Não | Não |
| Compras › Histórico de compras | Funcionalidade do app, **Análise (estatísticas)** | Não | Não |

"Rastreamento = Sim" vale **se a mensagem de IDFA estiver publicada no
AdMob** (é ela que mostra o pedido de rastreamento; o `Info.plist` já tem
`NSUserTrackingUsageDescription` e os `SKAdNetworkItems` do Google). Sem a
mensagem de IDFA, o app nunca recebe o IDFA: responda que **não** rastreia.
O `ios/Runner/PrivacyInfo.xcprivacy` declara o histórico de compras e,
**(estatísticas)** para análise, a interação com o produto e o ID do
dispositivo (sem vínculo com a identidade e sem rastreamento); os dados de
anúncio vêm no manifesto do próprio SDK do Google.

### Classificação etária (Age Rating)

Responda **Nenhum** / **Não** em tudo: violência (desenho/realista),
temas adultos, horror, palavrões, conteúdo sexual, drogas, simulação de
apostas, concursos, acesso irrestrito à web, conteúdo gerado por usuários,
mensagens entre usuários. Controles parentais: não. Resultado: **4+**.

### Criptografia (Export Compliance)

Já respondida no `Info.plist`: `ITSAppUsesNonExemptEncryption = false` (o
app não usa criptografia além da do sistema). O TestFlight não pergunta a
cada envio.

### Informações para a revisão

- Login: **não é necessário**.
- Notas para a revisão (campo **Notes**, em inglês; cabem nos 4.000
  caracteres). Copie o bloco:

```text
CapiFind! is a logic puzzle game (deduction on a board). No account or login is needed and no sample files are required.

IN-APP PURCHASES (6 products, all in the Shop)
From the main menu, tap "Shop" (one tap). The Shop screen shows, from top to bottom:
1. "Restore purchases" button, right below the top bar (visible without scrolling). It also exists in Main menu > "Settings".
2. CapiFind Club (auto-renewable subscriptions, same subscription group):
   - clube_mensal: "CapiFind Club · monthly" (1 month)
   - clube_anual: "CapiFind Club · yearly" (1 year)
   Below the two plans: price per period, auto-renewal and cancellation terms, and links to the Terms of Use, the Privacy Policy and "Manage subscription".
3. sem_anuncios: "No ads" (non-consumable).
4. Under "Hints and helpers": dicas_5 "5 hints", dicas_20 "20 hints" and ajudas_5 "Helper pack" (5 each of Find capy, Leaves and Undo miss), all consumables.
Every product always has an active button. If the App Store has not returned the products yet, the screen shows "Connecting to the store..." (up to 20 seconds) and then "The store didn't answer" with a "Try again" button; tapping any product asks the App Store again.
The Club gives: no ads, unlimited hints and helpers, auto-mark (when a capybara is placed, the squares it rules out get a leaf automatically) and every past Daily Puzzle.

ADS AND TRACKING
Ads come from Google AdMob. Interstitials appear only between levels, never before level 6 nor in the first 5 minutes of a session. Rewarded videos appear only when the player asks for one (a hint, a helper, +1 magnifier, or auto-mark for one level).
The app does not call App Tracking Transparency by itself: on the first launch, Google's User Messaging Platform (AdMob SDK) shows the consent form where the law requires it and, on iOS, its explanation message followed by the system App Tracking Transparency prompt. The player may decline both; the game works the same.
Because the app is not published yet, AdMob may not serve ads to it during review. In that case "No video available right now" appears when a rewarded video is requested, and no interstitial is shown. This is expected; the rest of the game works normally.

CONTACT
contato@chstech.dev.br
```
- Contato: Carlos, `contato@chstech.dev.br`.

> A loja simulada só existe em compilações de depuração; as versões
> enviadas às lojas usam as compras de verdade. Antes da primeira revisão
> da App Store, crie as compras e o grupo de assinaturas no App Store
> Connect e envie-os junto com a versão (`docs/compras.md`).
