// Textos da loja, do catálogo (services/loja.dart) e do anúncio simulado,
// por chave em português (veja lib/l10n/idioma.dart). Os preços não são
// traduzidos: na versão real vêm das lojas, já no formato do jogador.

const Map<String, String> enLoja = {
  // Catálogo (services/loja.dart).
  'Clube CapiFind · mensal': 'CapiFind Club · monthly',
  'Clube CapiFind · anual': 'CapiFind Club · yearly',
  'Sem anúncios, dicas ilimitadas, marcar automático e todas as fases do dia anteriores.':
      'No ads, unlimited hints, auto-mark and every past Daily Puzzle.',
  'Sem anúncios': 'No ads',
  'Compra única: nunca mais aparece anúncio entre as fases.':
      'One-time purchase: no more ads between levels, ever.',
  '5 dicas': '5 hints',
  'Um empurrãozinho para as fases difíceis.':
      'A little nudge for the tough levels.',
  '20 dicas': '20 hints',
  'Estoque farto de dicas.': 'A big stash of hints.',
  'Pacote de ajudas': 'Helper pack',
  '5 de cada: Achar capi, Folhinhas e Voltar erro.':
      '5 of each: Find capy, Leaves and Undo miss.',
  '{preco} por mês': '{preco} per month',
  '{preco} por ano': '{preco} per year',

  // Loja (screens/loja.dart).
  'Nenhuma compra para restaurar.': 'No purchases to restore.',
  'Compras restauradas: {n}.': 'Purchases restored: {n}.',
  'Pronto: {produto}!': 'All set: {produto}!',
  'Clube CapiFind': 'CapiFind Club',
  'Sem anúncios · dicas e ajudas ilimitadas · marcar automático · todas as fases do dia anteriores': 'No ads · unlimited hints and helpers · auto-mark · every past Daily Puzzle',
  'Você já é do Clube CapiFind': 'You’re already in the CapiFind Club',
  'Você já é do clube. Boa procura!':
      'You’re already in the club. Happy hunting!',
  'Assinar {produto}, {preco}': 'Subscribe to {produto}, {preco}',
  'Plano anual': 'Yearly plan',
  'Plano mensal': 'Monthly plan',
  'Renova automaticamente. Cancele quando quiser.':
      'Renews automatically. Cancel anytime.',
  'Dicas e ajudas': 'Hints and helpers',
  '{produto}, já comprado': '{produto}, already purchased',
  'Comprar {produto}, {preco}': 'Buy {produto}, {preco}',
  'Comprado': 'Purchased',
  'Compra simulada — confirmar?': 'Simulated purchase — confirm?',
  'Nenhum valor será cobrado: isto é só um protótipo.':
      'You won’t be charged: this is just a prototype.',
  'Cancelar compra': 'Cancel purchase',
  'Confirmar compra': 'Confirm purchase',
  'Confirmar': 'Confirm',

  // Anúncio simulado (services/anuncios.dart).
  'Anúncio (simulado)': 'Ad (simulated)',
  'Assista até o fim para ganhar {premio}.':
      'Watch to the end to get {premio}.',
  'Aqui entraria um anúncio entre as fases.':
      'An ad between levels would show here.',
  'Pronto!': 'Done!',
  'Fechar anúncio': 'Close ad',
  // Compras de verdade (screens/loja.dart).
  'Não deu para falar com a loja. Tente de novo mais tarde.':
      'Couldn’t reach the store. Please try again later.',
  'As compras só podem ser feitas no app para Android e iPhone.':
      'Purchases are only available in the Android and iPhone app.',
  'O valor é cobrado na sua conta Apple ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período, a menos que seja cancelada pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele em Ajustes › seu nome › Assinaturas.':
      'Payment is charged to your Apple Account at confirmation. The '
      'subscription renews automatically at the same price and period '
      'unless cancelled at least 24 hours before the end of the current '
      'period. Manage or cancel in Settings › your name › Subscriptions.',
  'O valor é cobrado na sua conta do Google Play ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período até você cancelar. Gerencie ou cancele no Google Play › Perfil › Pagamentos e assinaturas › Assinaturas.':
      'Payment is charged to your Google Play account at confirmation. The '
      'subscription renews automatically at the same price and period until '
      'you cancel. Manage or cancel in Google Play › Profile › Payments & '
      'subscriptions › Subscriptions.',
  'Pagamento pendente: o item chega assim que a loja aprovar.':
      'Payment pending: you’ll get the item as soon as the store approves it.',
  'Não deu para concluir a compra. Tente de novo.':
      'The purchase couldn’t be completed. Please try again.',
  'Este item não está disponível agora. Tente mais tarde.':
      'This item isn’t available right now. Please try later.',
  'A loja não respondeu. Confira a conexão e tente de novo.':
      'The store didn’t answer. Check your connection and try again.',
  '{produto}, seu plano atual': '{produto}, your current plan',
  'Ver preço': 'See price',
  'Conectando à loja…': 'Connecting to the store…',
  'Seu plano atual': 'Your current plan',
  'Gerenciar assinatura': 'Manage subscription',
  'Aguarde…': 'Please wait…',

  // Anúncios de verdade (services/anuncios.dart).
  'Carregando vídeo': 'Loading video',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'No video available right now. Please try again in a moment.',
  'Ganhar 1 dica': 'Get 1 hint',
};

const Map<String, String> esLoja = {
  // Catálogo (services/loja.dart).
  'Clube CapiFind · mensal': 'Club CapiFind · mensual',
  'Clube CapiFind · anual': 'Club CapiFind · anual',
  'Sem anúncios, dicas ilimitadas, marcar automático e todas as fases do dia anteriores.':
      'Sin anuncios, pistas ilimitadas, marcado automático y todos los '
      'niveles del día anteriores.',
  'Sem anúncios': 'Sin anuncios',
  'Compra única: nunca mais aparece anúncio entre as fases.':
      'Pago único: nunca más verás anuncios entre niveles.',
  '5 dicas': '5 pistas',
  'Um empurrãozinho para as fases difíceis.':
      'Una ayudita para los niveles difíciles.',
  '20 dicas': '20 pistas',
  'Estoque farto de dicas.': 'Un buen montón de pistas.',
  'Pacote de ajudas': 'Paquete de ayudas',
  '5 de cada: Achar capi, Folhinhas e Voltar erro.':
      '5 de cada: Hallar capi, Hojitas y Borrar error.',
  '{preco} por mês': '{preco} al mes',
  '{preco} por ano': '{preco} al año',

  // Loja (screens/loja.dart).
  'Nenhuma compra para restaurar.': 'No hay compras para restaurar.',
  'Compras restauradas: {n}.': 'Compras restauradas: {n}.',
  'Pronto: {produto}!': '¡Listo: {produto}!',
  'Clube CapiFind': 'Club CapiFind',
  'Sem anúncios · dicas e ajudas ilimitadas · marcar automático · todas as fases do dia anteriores': 'Sin anuncios · pistas y ayudas ilimitadas · marcado automático · todos los niveles del día anteriores',
  'Você já é do Clube CapiFind': 'Ya eres del Club CapiFind',
  'Você já é do clube. Boa procura!': 'Ya eres del club. ¡Buena búsqueda!',
  'Assinar {produto}, {preco}': 'Suscribirse a {produto}, {preco}',
  'Plano anual': 'Plan anual',
  'Plano mensal': 'Plan mensual',
  'Renova automaticamente. Cancele quando quiser.':
      'Se renueva automáticamente. Cancela cuando quieras.',
  'Dicas e ajudas': 'Pistas y ayudas',
  '{produto}, já comprado': '{produto}, ya comprado',
  'Comprar {produto}, {preco}': 'Comprar {produto}, {preco}',
  'Comprado': 'Comprado',
  'Compra simulada — confirmar?': 'Compra simulada: ¿confirmar?',
  'Nenhum valor será cobrado: isto é só um protótipo.':
      'No se cobrará nada: esto es solo un prototipo.',
  'Cancelar compra': 'Cancelar compra',
  'Confirmar compra': 'Confirmar compra',
  'Confirmar': 'Confirmar',

  // Anúncio simulado (services/anuncios.dart).
  'Anúncio (simulado)': 'Anuncio (simulado)',
  'Assista até o fim para ganhar {premio}.':
      'Míralo hasta el final para ganar {premio}.',
  'Aqui entraria um anúncio entre as fases.':
      'Aquí aparecería un anuncio entre niveles.',
  'Pronto!': '¡Listo!',
  'Fechar anúncio': 'Cerrar anuncio',
  // Compras de verdade (screens/loja.dart).
  'Não deu para falar com a loja. Tente de novo mais tarde.':
      'No se pudo contactar con la tienda. Inténtalo más tarde.',
  'As compras só podem ser feitas no app para Android e iPhone.':
      'Las compras solo están disponibles en la app para Android y iPhone.',
  'O valor é cobrado na sua conta Apple ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período, a menos que seja cancelada pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele em Ajustes › seu nome › Assinaturas.':
      'El pago se carga a tu cuenta de Apple al confirmar. La suscripción '
      'se renueva automáticamente con el mismo precio y período, salvo que '
      'la canceles al menos 24 horas antes del fin del período actual. '
      'Gestiónala o cancélala en Ajustes › tu nombre › Suscripciones.',
  'O valor é cobrado na sua conta do Google Play ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período até você cancelar. Gerencie ou cancele no Google Play › Perfil › Pagamentos e assinaturas › Assinaturas.':
      'El pago se carga a tu cuenta de Google Play al confirmar. La '
      'suscripción se renueva automáticamente con el mismo precio y período '
      'hasta que la canceles. Gestiónala o cancélala en Google Play › Perfil '
      '› Pagos y suscripciones › Suscripciones.',
  'Pagamento pendente: o item chega assim que a loja aprovar.':
      'Pago pendiente: recibirás el artículo en cuanto la tienda lo apruebe.',
  'Não deu para concluir a compra. Tente de novo.':
      'No se pudo completar la compra. Inténtalo de nuevo.',
  'Este item não está disponível agora. Tente mais tarde.':
      'Este artículo no está disponible ahora. Inténtalo más tarde.',
  'A loja não respondeu. Confira a conexão e tente de novo.':
      'La tienda no respondió. Revisa la conexión e inténtalo de nuevo.',
  '{produto}, seu plano atual': '{produto}, tu plan actual',
  'Ver preço': 'Ver precio',
  'Conectando à loja…': 'Conectando con la tienda…',
  'Seu plano atual': 'Tu plan actual',
  'Gerenciar assinatura': 'Gestionar suscripción',
  'Aguarde…': 'Espera…',

  // Anúncios de verdade (services/anuncios.dart).
  'Carregando vídeo': 'Cargando video',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'No hay ningún video disponible ahora. Inténtalo en un momento.',
  'Ganhar 1 dica': 'Conseguir 1 pista',
};
