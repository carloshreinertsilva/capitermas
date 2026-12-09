# Formulários das lojas — CapiTermas

Respostas sugeridas para os questionários da Play Console e do App Store
Connect, baseadas no que o app faz **hoje** (versão 0.1.0): sem SDK de
anúncios, sem Firebase, sem compras reais (anúncios e loja são simulados),
sem conta, sem permissões, progresso só no aparelho (`shared_preferences`).

> **Quando o AdMob ou as compras de verdade entrarem, estas respostas
> mudam** (veja a seção "Depois" de cada formulário) e a página
> `web/privacidade` tem de ser atualizada antes do envio.

---

## Google Play

### Segurança dos dados (Conteúdo do app → Segurança dos dados)

**Agora (0.1.x, anúncios e compras simulados):**

| Pergunta | Resposta |
|---|---|
| O app coleta ou compartilha algum dos tipos de dados do usuário exigidos? | **Não** |
| (as demais perguntas somem quando a resposta é "Não") | |

Por quê: o app não faz nenhuma chamada de rede com dados do jogador. O
progresso fica em `SharedPreferences` no aparelho; dados que nunca saem do
aparelho não contam como "coletados" para o Google.

**Depois (com Google AdMob e Google Play Billing):**

| Pergunta | Resposta |
|---|---|
| Coleta ou compartilha dados? | **Sim** |
| Criptografados em trânsito? | **Sim** |
| Forma de pedir a exclusão? | **Sim**: desinstalar apaga os dados do jogo; dados de anúncios são geridos na conta Google (Configurações → Google → Anúncios) |
| Localização aproximada | Coletada e compartilhada · Publicidade, Prevenção de fraudes · obrigatória |
| ID do dispositivo ou outros IDs (ID de publicidade) | Coletado e compartilhado · Publicidade, Análise, Prevenção de fraudes · obrigatório |
| Interações no app | Coletadas e compartilhadas · Publicidade, Análise · obrigatórias |
| Registros de falhas e diagnóstico | Coletados e compartilhados · Análise, Prevenção de fraudes · obrigatórios |
| Histórico de compras | Coletado · Funcionalidade do app (entregar e restaurar compras) · obrigatório |

Fonte oficial do Google: https://developers.google.com/admob/android/privacy/play-data-disclosure

### Classificação de conteúdo (questionário IARC)

- E-mail: `contato@chstech.dev.br`
- Categoria: **Jogo**
- Violência, sangue, medo, sexo/nudez, linguagem ofensiva, drogas/álcool/tabaco: **Não** em todas.
- Jogos de azar ou simulação de apostas: **Não** (gotas e dicas são do próprio quebra-cabeça; nada é sorteado).
- Os usuários interagem ou trocam conteúdo entre si? **Não**.
- Compartilha a localização do usuário? **Não**.
- Permite comprar produtos digitais? **Não** agora; **Sim** quando a loja de verdade entrar (refaça o questionário).
- Resultado esperado: **Livre (L)** no Brasil, **PEGI 3**, **ESRB Everyone**.

### Público-alvo e conteúdo

- Faixas etárias: **13–15, 16–17 e 18+** (como no CapiBlocks). Marcar menores
  de 13 põe o app no programa "Families", que restringe anúncios e exige
  SDKs certificados. **Decisão do Carlos**: se quiser crianças como público,
  o AdMob terá de ser configurado para conteúdo infantil.
- "O app pode atrair crianças sem querer?": **Sim** (capivaras fofas). O
  Google só mostra um aviso; não obriga o programa Families.

### Anúncios

- "Seu app contém anúncios?": **Não** enquanto os anúncios forem simulados.
  Mude para **Sim** na versão que trouxer o AdMob (antes de enviar).

### Acesso ao app

- **Todas as funcionalidades estão disponíveis sem restrições** (sem login).

### Outros

- App de notícias? **Não** · Governamental / saúde / COVID? **Não** · Serviços financeiros? **Não** · ID de publicidade (Android 13+): **Não** usa agora; **Sim** com o AdMob (o SDK declara a permissão `AD_ID` sozinho).

---

## App Store Connect

### Privacidade do app (App Privacy)

**Agora:** "Você ou seus parceiros coletam dados deste app?" → **Não, não
coletamos dados deste app**. Resultado na página da App Store: "Dados não
coletados".

**Depois (com AdMob e compras pela App Store):**

| Tipo de dado | Uso | Vinculado à identidade? | Usado para rastrear? |
|---|---|---|---|
| Identificadores › ID do dispositivo (IDFA, só se o jogador permitir no aviso do iPhone) | Publicidade de terceiros | Não | **Sim** |
| Localização › Aproximada (IP) | Publicidade de terceiros | Não | Sim |
| Uso › Interação com o produto / Dados de publicidade | Publicidade de terceiros, Análise | Não | Sim |
| Diagnóstico › Dados de falhas e desempenho | Análise | Não | Não |
| Compras › Histórico de compras | Funcionalidade do app | Não | Não |

Com o IDFA, o app passa a precisar de `NSUserTrackingUsageDescription` no
`Info.plist`, do pedido de rastreamento (ATT) e de atualizar
`ios/Runner/PrivacyInfo.xcprivacy` (o SDK do Google traz o seu próprio).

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
- Notas sugeridas (em inglês): "CapiTermas is an offline logic puzzle. No
  account is needed. Ads and purchases in this build are placeholders for
  future versions and do not charge anything."
- Contato: Carlos, `contato@chstech.dev.br`.

> Atenção: a Apple recusa apps com compras **simuladas** que pareçam reais
> (diretriz 3.1.1) e às vezes telas de anúncio falsas. Antes de mandar a
> primeira versão **para a revisão da App Store** (o TestFlight interno não
> passa por revisão), esconda a loja e os anúncios simulados ou troque pelos
> de verdade.
