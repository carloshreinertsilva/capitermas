# Compras: o que criar na Play Console e no App Store Connect

Desde a versão 0.2.0 as compras são de verdade (`in_app_purchase`: Google
Play Billing no Android, StoreKit 2 no iPhone). Os ids dos produtos são os
do código (`lib/services/loja.dart`) e **precisam ser iguais nas lojas**.

## Os produtos

| Id | Tipo | Preço (BRL) | O que entrega |
|---|---|---|---|
| `sem_anuncios` | Não consumível (Play: produto no app) | R$ 14,90 | Nunca mais intersticial |
| `clube_mensal` | Assinatura com renovação automática, 1 mês | R$ 9,90/mês | Clube CapiFind |
| `clube_anual` | Assinatura com renovação automática, 1 ano | R$ 59,90/ano | Clube CapiFind |
| `dicas_5` | Consumível (Play: produto no app) | R$ 4,90 | +5 dicas |
| `dicas_20` | Consumível (Play: produto no app) | R$ 12,90 | +20 dicas |
| `ajudas_5` | Consumível (Play: produto no app) | R$ 9,90 (US$ 1,99) | +5 de cada ajuda: Achar capi, Folhinhas e Voltar erro |

Clube CapiFind: sem anúncios, dicas e ajudas ilimitadas, marcar automático,
continuar sem anúncio quando as lupas acabam e todas as fases do dia
anteriores (a tela da loja e as fichas citam os quatro primeiros). O preço
que o jogador vê é **o que a loja devolve** (na moeda dele). Enquanto a
loja não respondeu, o botão mostra "Ver preço": o preço em reais do código
só aparece na loja simulada (testes e web em depuração).

Descrição do Clube no app (`lib/services/loja.dart`, mesma nos dois
planos): "Sem anúncios, dicas ilimitadas, marcar automático e todas as
fases do dia anteriores." Use o mesmo texto nas lojas.

## Google Play Console

Pré-requisito: o app precisa ter um `.aab` **com a permissão de cobrança**
(`com.android.vending.BILLING`, que vem do `in_app_purchase`) enviado a
alguma faixa (o teste interno serve) antes de a Play deixar criar
produtos. E o perfil de pagamentos (conta do comerciante) ativo.

1. **Monetizar → Produtos → Produtos no app → Criar produto**, quatro vezes:
   - `sem_anuncios` — nome "Sem anúncios", descrição "Compra única: nunca
     mais aparece anúncio entre as fases.", R$ 14,90, **Ativo**.
   - `dicas_5` — "5 dicas", "Um empurrãozinho para as fases difíceis.",
     R$ 4,90.
   - `dicas_20` — "20 dicas", "Estoque farto de dicas.", R$ 12,90.
   - `ajudas_5` — "Pacote de ajudas", "5 de cada: Achar capi, Folhinhas e
     Voltar erro.", R$ 9,90 no Brasil e US$ 1,99 nos EUA (desde a 0.4.0).
     **Tem de existir nas lojas antes de a 0.4.0 ir para produção**: sem
     ele, a tela da Loja avisa que a loja não respondeu.
   (Na Play, consumível ou não é decidido pelo app: o jogo consome as
   dicas depois de entregá-las; o "Sem anúncios" nunca é consumido.)
2. **Monetizar → Produtos → Assinaturas → Criar assinatura**, duas:
   - Id `clube_mensal`, nome "Clube CapiFind · mensal". **Plano básico**:
     id sugerido `mensal`, renovação automática, período **1 mês**, preço
     R$ 9,90, período de carência padrão. **Ative** o plano básico.
   - Id `clube_anual`, nome "Clube CapiFind · anual". Plano básico `anual`,
     renovação automática, **1 ano**, R$ 59,90. Ative.
   - Não crie ofertas (teste grátis, desconto) por enquanto: o app mostra e
     compra o **plano básico**. Se criar uma oferta depois, o app continua
     escolhendo o plano básico.
   - Benefícios a listar na ficha: "Sem anúncios", "Dicas ilimitadas",
     "Marcar automático", "Todas as fases do dia anteriores".
3. Converta os preços para outros países com **"Atualizar preços
   internacionais"** (a Play sugere pelo câmbio) ou deixe só onde o app é
   vendido.
4. **Testadores de licença** (Configuração → Teste de licença): inclua o seu
   e-mail para comprar sem cobrança nas faixas de teste.

## App Store Connect (quando o iOS for além do TestFlight)

1. **Contratos** de apps pagos assinados e dados bancários e fiscais
   completos (sem isso as compras não aparecem nem no sandbox).
2. **Compras dentro do app → +**: `sem_anuncios` (**Não consumível**),
   `dicas_5`, `dicas_20` e `ajudas_5` (**Consumível**), com nome, descrição, preço e a
   captura de tela da loja do jogo para a revisão.
3. **Assinaturas → Grupo de assinaturas** "Clube CapiFind", com
   `clube_mensal` (1 mês, R$ 9,90) e `clube_anual` (1 ano, R$ 59,90). No
   mesmo grupo, o jogador troca de plano sem pagar duas vezes. Ordem de
   nível: anual e mensal no mesmo nível.
4. Na ficha do app, a **Política de Privacidade**
   (`https://capitermas.vercel.app/privacidade`) e os **Termos de Uso**
   (EULA: `https://capitermas.vercel.app/termos`, ou o EULA padrão da Apple
   na descrição). A tela da loja do jogo já mostra preço, período,
   renovação automática, como cancelar e os dois links (diretriz 3.1.2).
5. Envie as compras **junto com a versão** para a revisão.

## Como o app trata as compras

- `lib/services/loja_lojas.dart` (`LojaDasLojas`): consulta os produtos,
  compra, entrega, conclui (`completePurchase`), consome os consumíveis no
  Android **depois** de entregar (no iPhone o StoreKit consome) e restaura.
- Nada é entregue sem a loja dizer "comprado". Pendente (boleto, Pix,
  aprovação dos pais): avisa e entrega quando a loja aprovar, mesmo que o
  jogo esteja fechado nessa hora (chega na próxima abertura).
- Cada compra de dicas é entregue uma vez só (o id da transação fica
  guardado).
- **Restaurar compras** (loja e configurações): no iPhone pergunta antes à
  App Store (`AppStore.sync`, pode pedir a senha do Apple ID), como a Apple
  espera; traz de volta o "Sem anúncios" e o Clube.
- Loja indisponível ou produto que não veio (diretriz 2.1(b) da Apple: as
  compras têm de estar sempre alcançáveis): os 5 produtos continuam na
  tela, com botão ativo e "Ver preço". "Conectando à loja…" enquanto
  espera (até 20 s, `LojaDasLojas.limiteDaConsulta`); depois, um aviso
  com "Tentar de novo". Tocar num produto que não veio pergunta à loja de
  novo e, sem resposta, avisa por cima da tela. Nada fica carregando para
  sempre. O caminho do revisor está em `test/revisao_lojas_test.dart`.
- "Restaurar compras" fica no topo da loja (diretriz 3.1.1), logo abaixo
  da barra, e também nas configurações.
- Quem já é do Clube continua vendo os dois planos; o atual aparece
  marcado ("Seu plano atual") quando a loja diz qual é. O link
  "Gerenciar assinatura" abre a página de assinaturas da App Store ou do
  Google Play.
- **Web** (site de demonstração): não há loja. Os itens aparecem; tocar
  neles avisa "As compras só podem ser feitas no app para Android e
  iPhone". A loja simulada (diálogo "Compra simulada") só existe em
  depuração e nos testes; numa compilação de lançamento nada é entregue
  sem loja.
- O que a loja simulada "vendeu" até a 0.1.x (só testadores) é apagado ao
  atualizar; compras de verdade voltam pela loja.

## Validade da assinatura sem servidor (limitação conhecida)

O jogo não tem servidor para validar recibos. A validade do Clube vem da
própria loja, no aparelho:

- **A cada abertura** (e ao restaurar), o app pergunta à loja pelas compras
  **em vigor** (`restorePurchases`: no Android, a consulta de compras do
  Google Play, que só devolve assinaturas ativas, inclusive as canceladas
  que ainda não venceram; no iPhone, `Transaction.currentEntitlements` do
  StoreKit 2, que não pede senha).
- Se a loja respondeu e a assinatura **não veio**, o Clube acaba na hora.
- Se veio, o Clube fica valendo por mais **7 dias** a partir dali
  (`toleranciaDoClube`), para o jogo funcionar sem internet.
- Sem resposta da loja (sem internet), vale o último prazo guardado.

Consequências:

- Quem cancela ou pede reembolso pode manter o Clube por até 7 dias se
  ficar sem internet; ao abrir com internet, acaba.
- Quem joga sem internet por mais de 7 dias perde o Clube até abrir com
  internet (aí volta sozinho).
- Não há verificação de fraude no servidor (recibo forjado em aparelho com
  root/jailbreak). Para um jogo deste porte é aceitável; se um dia houver
  servidor, ele deve validar os recibos (Google Play Developer API / App
  Store Server API) e receber as notificações de assinatura.
- O "Sem anúncios" nunca é retirado pela ausência na consulta (para não
  sumir de quem trocou de conta da loja no aparelho); só volta por
  restaurar.
