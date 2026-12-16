// Textos da partida, dos tutoriais e das dicas (core/solver.dart), por
// chave em português (veja lib/l10n/idioma.dart).

const Map<String, String> enJogo = {
  // Tela da partida (screens/jogo.dart).
  'Fase {n}': 'Level {n}',
  'Cadê as capivaras?': 'Where are the capybaras?',
  'As capivaras se esconderam nos blocos coloridos! Cada cor esconde uma '
          'capivara só, e também tem uma em cada linha e em cada coluna. '
          'Nenhuma encosta na outra, nem na diagonal.\n\nVocê tem 3 lupas: '
          'procurar onde não tem capivara custa uma lupa.':
      'The capybaras are hiding in the colorful blocks! Each color hides '
      'just one capybara, and there’s also one in every row and every '
      'column. None of them touch, not even diagonally.\n\nYou have 3 '
      'magnifiers: looking where there’s no capybara costs one magnifier.',
  '1 toque: aqui não tem capi': '1 tap: no capy here',
  'Toque uma vez numa casa para deixar uma folhinha: é o seu sinal de que '
          'ali não tem capivara. Toque de novo para tirar a folhinha. '
          'Arrastando o dedo, você deixa folhinhas em várias casas de uma '
          'vez.\n\nExperimente na casa acima!':
      'Tap a square once to leave a leaf: it’s your sign that there’s no '
      'capybara there. Tap again to remove the leaf. Drag your finger to '
      'leave leaves on several squares at once.\n\nTry it on the square '
      'above!',
  '2 toques: achei o capi!': 'Double tap: found the capy!',
  'Sabe onde a capivara está? Toque duas vezes rápido na casa e ela '
          'aparece. Cuidado: se não tiver capivara ali, você perde uma '
          'lupa.\n\nExperimente na casa acima!':
      'Know where a capybara is? Double-tap that square quickly and it pops '
      'out. Careful: if there’s no capybara there, you lose a '
      'magnifier.\n\nTry it on the square above!',
  '1 toque': '1 tap',
  '2 toques': 'Double tap',
  'Laranjas que contam': 'Counting oranges',
  'O número da laranja diz quantas capivaras há nas 8 casas em volta dela. '
          'A laranja ocupa a casa: ali não cabe capivara.':
      'The number on an orange tells how many capybaras are in the 8 squares '
      'around it. The orange takes up its square: no capybara fits there.',
  'Achar capi': 'Find capy',
  'Folhinhas': 'Leaves',
  'Voltar erro': 'Undo miss',
  'Mostra onde está uma das capivaras que faltam. Nas estrelas, conta como uma dica.': 'Shows where one of the missing capybaras is. It counts as a hint for your stars.',
  'Deixa folhinhas em várias casas onde não tem capivara. Nas estrelas, conta como uma dica.': 'Drops leaves on several squares with no capybara. It counts as a hint for your stars.',
  'Apaga um erro desta partida: a lupa volta e ele não conta nas estrelas.': 'Erases one mistake from this game: the magnifier comes back and it won’t count against your stars.',
  'uma capivara achada': 'one capybara found',
  'folhinhas no tabuleiro': 'leaves on the board',
  'a sua lupa de volta': 'your magnifier back',
  '{ajuda}, sem limite': '{ajuda}, unlimited',
  '{ajuda}, {n} em estoque': '{ajuda}, {n} left',
  'Nenhum erro para apagar. Continue assim!':
      'No mistakes to erase. Keep it up!',
  'Erro apagado: a lupa voltou!': 'Mistake erased: your magnifier is back!',
  'Trocar {n} laranjas': 'Trade {n} oranges',
  'Você tem {n}': 'You have {n}',
  'Ver anúncio e usar': 'Watch ad and use',
  'Ganhar e usar': 'Get one and use it',
  'Usar agora': 'Use now',
  '1 lupa': '1 magnifier',
  '1 dica': '1 hint',
  'Não tem capi aqui!': 'No capy here!',
  'Tudo certo por aqui! Continue assim.': 'All good so far! Keep it up.',
  'Acabaram as dicas': 'Out of hints',
  'Quer ganhar mais uma dica?': 'Want to get another hint?',
  'Ver anúncio para ganhar 1 dica': 'Watch an ad to get 1 hint',
  'Ver anúncio: +1 dica': 'Watch ad: +1 hint',
  'Ir à loja': 'Go to the shop',
  'Agora não': 'Not now',
  'esconde fácil': 'easy hide',
  'bem escondido': 'well hidden',
  'escondidíssimo': 'super hidden',
  'Tempo {t}': 'Time {t}',
  'Desfazer': 'Undo',
  'Dica, ilimitadas': 'Hint, unlimited',
  'Dica, {n} em estoque': 'Hint, {n} left',
  'Dica': 'Hint',
  'Reiniciar': 'Restart',
  'Marcar automático ligado': 'Auto-mark on',
  'Marcar automático desligado': 'Auto-mark off',
  'Automático': 'Auto',
  // Automático do Clube (screens/jogo.dart).
  'Marcar automático, recurso do Clube': 'Auto-mark, a Club feature',
  'o Automático nesta fase': 'auto-mark for this level',
  'Automático liberado nesta fase!': 'Auto-mark unlocked for this level!',
  'Ver anúncio e liberar o Automático nesta fase':
      'Watch an ad to unlock auto-mark for this level',
  'Liberar o Automático nesta fase': 'Unlock auto-mark for this level',
  'É do Clube CapiFind. Veja um anúncio para usar nesta fase.':
      'It’s a CapiFind Club feature. Watch an ad to use it on this level.',
  'É do Clube CapiFind.': 'It’s a CapiFind Club feature.',
  'Ver anúncio': 'Watch ad',
  'Liberar nesta fase': 'Unlock for this level',
  'Conhecer o Clube': 'See the Club',
  'Recomeçar a fase?': 'Restart the level?',
  'O tabuleiro fica limpo. O tempo, os erros e as lupas continuam como '
          'estão.':
      'The board is cleared. Your time, mistakes and magnifiers stay as they '
      'are.',
  'Cancelar': 'Cancel',
  'Recomeçar': 'Restart',
  'Achou todas as capivaras!': 'You found every capybara!',
  'Sem lupas: escolha como continuar.':
      'Out of magnifiers: choose how to go on.',
  'Uma por linha, coluna e cor. A laranja conta as capivaras em volta.':
      'One per row, column and color. Oranges count nearby capybaras.',
  'Uma capivara por linha, coluna e cor, sem encostar.':
      'One capybara per row, column and color, never touching.',
  'Capivaras {a} de {b}': 'Capybaras {a} of {b}',
  'Dica: {texto}': 'Hint: {texto}',
  'Aplicar': 'Apply',
  'Fechar dica': 'Close hint',
  'Fechar': 'Close',
  'Entendi': 'Got it',
  'Entendi!': 'Got it!',
  'Continuar (+1 lupa)': 'Continue (+1 magnifier)',
  'Ver anúncio e continuar (+1 lupa)':
      'Watch an ad and continue (+1 magnifier)',
  'Acabaram as lupas!': 'Out of magnifiers!',
  'As capivaras continuam escondidas.': 'The capybaras are still hiding.',
  'Continuar': 'Continue',
  'Ver anúncio e continuar': 'Watch ad and continue',
  '+1 lupa': '+1 magnifier',
  'Recomeçar a fase': 'Restart the level',
  'lupas {qtd} de {total}': 'magnifiers {qtd} of {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'Row {n} has only one open square left: the capybara is there.',
  'A cor {cor} só tem uma casa livre: a capivara está aqui.':
      'The {cor} color has only one open square left: the capybara is here.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'Column {n} has only one open square left: the capybara is there.',
  'Esta laranja já tem zero capivaras em volta: as outras casas ao redor '
          'ficam vazias.':
      'This orange has zero capybaras around it: the squares around it stay '
      'empty.',
  'Esta laranja já tem todas as capivaras em volta: as outras casas ao '
          'redor ficam vazias.':
      'This orange already has all its capybaras: the other squares around '
      'it stay empty.',
  'Esta laranja precisa de {n} em volta e só sobraram essas casas: todas '
          'recebem capivara.':
      'This orange needs {n} around it and only these squares are left: '
      'they all hide a capybara.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'If a capybara sat on this square, another part of the grid would have '
      'no room left. So this square stays empty.',
  'Se uma capivara ficasse nesta casa, a linha {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'If a capybara sat on this square, row {n} would have no room left. So '
      'this square stays empty.',
  'Se uma capivara ficasse nesta casa, a coluna {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'If a capybara sat on this square, column {n} would have no room left. '
      'So this square stays empty.',
  'Se uma capivara ficasse nesta casa, uma laranja ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'If a capybara sat on this square, an orange could no longer be '
      'satisfied. So this square stays empty.',
  'As casas livres da cor {cor} estão todas na linha {n}. A capivara da linha {n} é dessa cor, então o resto da linha {n} fica vazio.': 'All the open squares of the {cor} color are in row {n}. Row {n}’s capybara is {cor}, so the rest of row {n} stays empty.',
  'As casas livres da cor {cor} estão todas na coluna {n}. A capivara da coluna {n} é dessa cor, então o resto da coluna {n} fica vazio.': 'All the open squares of the {cor} color are in column {n}. Column {n}’s capybara is {cor}, so the rest of column {n} stays empty.',
  'As casas livres da linha {n} são todas da cor {cor}. A capivara da cor {cor} está na linha {n}, então o resto da cor {cor} fica vazio.': 'All the open squares of row {n} are {cor}. The {cor} capybara is in row {n}, so the rest of the {cor} color stays empty.',
  'As casas livres da coluna {n} são todas da cor {cor}. A capivara da cor {cor} está na coluna {n}, então o resto da cor {cor} fica vazio.': 'All the open squares of column {n} are {cor}. The {cor} capybara is in column {n}, so the rest of the {cor} color stays empty.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas linhas. As duas capivaras dessas linhas são delas: o resto fica vazio.': 'The {cor} and {cor2} colors only fit in the same two rows. Both capybaras of those rows belong to them: the rest stays empty.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas colunas. As duas capivaras dessas colunas são delas: o resto fica vazio.': 'The {cor} and {cor2} colors only fit in the same two columns. Both capybaras of those columns belong to them: the rest stays empty.',
  'Se uma capivara ficasse nesta casa, a cor {cor} ficaria sem lugar possível. Então esta casa fica vazia.': 'If a capybara sat on this square, the {cor} color would have no room left. So this square stays empty.',

  // Nomes das cores do tabuleiro (core/puzzle.dart, nomesDasCores).
  'azul': 'blue',
  'amarela': 'yellow',
  'rosa': 'pink',
  'verde': 'green',
  'lilás': 'lilac',
  'pêssego': 'peach',
  'verde-água': 'aqua',
  'azul-escura': 'dark blue',
  'bege': 'beige',
  'magenta': 'magenta',
};

const Map<String, String> esJogo = {
  // Tela da partida (screens/jogo.dart).
  'Fase {n}': 'Nivel {n}',
  'Cadê as capivaras?': '¿Dónde están las capibaras?',
  'As capivaras se esconderam nos blocos coloridos! Cada cor esconde uma '
          'capivara só, e também tem uma em cada linha e em cada coluna. '
          'Nenhuma encosta na outra, nem na diagonal.\n\nVocê tem 3 lupas: '
          'procurar onde não tem capivara custa uma lupa.':
      '¡Las capibaras se escondieron en los bloques de colores! Cada color '
      'esconde una sola capibara, y también hay una en cada fila y en cada '
      'columna. Ninguna toca a otra, ni siquiera en diagonal.\n\nTienes 3 '
      'lupas: buscar donde no hay capibara cuesta una lupa.',
  '1 toque: aqui não tem capi': '1 toque: aquí no hay capi',
  'Toque uma vez numa casa para deixar uma folhinha: é o seu sinal de que '
          'ali não tem capivara. Toque de novo para tirar a folhinha. '
          'Arrastando o dedo, você deixa folhinhas em várias casas de uma '
          'vez.\n\nExperimente na casa acima!':
      'Toca una casilla una vez para dejar una hojita: es tu señal de que '
      'ahí no hay capibara. Vuelve a tocarla para quitar la hojita. Si '
      'arrastras el dedo, dejas hojitas en varias casillas a la '
      'vez.\n\n¡Pruébalo en la casilla de arriba!',
  '2 toques: achei o capi!': 'Doble toque: ¡encontré al capi!',
  'Sabe onde a capivara está? Toque duas vezes rápido na casa e ela '
          'aparece. Cuidado: se não tiver capivara ali, você perde uma '
          'lupa.\n\nExperimente na casa acima!':
      '¿Sabes dónde está la capibara? Toca la casilla dos veces rápido y '
      'aparece. Cuidado: si ahí no hay capibara, pierdes una '
      'lupa.\n\n¡Pruébalo en la casilla de arriba!',
  '1 toque': '1 toque',
  '2 toques': 'Doble toque',
  'Laranjas que contam': 'Naranjas que cuentan',
  'O número da laranja diz quantas capivaras há nas 8 casas em volta dela. '
          'A laranja ocupa a casa: ali não cabe capivara.':
      'El número de la naranja dice cuántas capibaras hay en las 8 casillas '
      'a su alrededor. La naranja ocupa su casilla: ahí no cabe capibara.',
  'Achar capi': 'Hallar capi',
  'Folhinhas': 'Hojitas',
  'Voltar erro': 'Borrar error',
  'Mostra onde está uma das capivaras que faltam. Nas estrelas, conta como uma dica.': 'Muestra dónde está una de las capibaras que faltan. Para las estrellas, cuenta como una pista.',
  'Deixa folhinhas em várias casas onde não tem capivara. Nas estrelas, conta como uma dica.': 'Deja hojitas en varias casillas sin capibara. Para las estrellas, cuenta como una pista.',
  'Apaga um erro desta partida: a lupa volta e ele não conta nas estrelas.': 'Borra un error de esta partida: la lupa vuelve y no cuenta para las estrellas.',
  'uma capivara achada': 'una capibara encontrada',
  'folhinhas no tabuleiro': 'hojitas en el tablero',
  'a sua lupa de volta': 'tu lupa de vuelta',
  '{ajuda}, sem limite': '{ajuda}, sin límite',
  '{ajuda}, {n} em estoque': '{ajuda}, {n} disponibles',
  'Nenhum erro para apagar. Continue assim!':
      'No hay errores que borrar. ¡Sigue así!',
  'Erro apagado: a lupa voltou!': 'Error borrado: ¡la lupa volvió!',
  'Trocar {n} laranjas': 'Cambiar {n} naranjas',
  'Você tem {n}': 'Tienes {n}',
  'Ver anúncio e usar': 'Ver anuncio y usar',
  'Ganhar e usar': 'Obtener y usar',
  'Usar agora': 'Usar ahora',
  '1 lupa': '1 lupa',
  '1 dica': '1 pista',
  'Não tem capi aqui!': '¡Aquí no hay capi!',
  'Tudo certo por aqui! Continue assim.': '¡Todo bien por aquí! Sigue así.',
  'Acabaram as dicas': 'Se acabaron las pistas',
  'Quer ganhar mais uma dica?': '¿Quieres ganar otra pista?',
  'Ver anúncio para ganhar 1 dica': 'Ver un anuncio para ganar 1 pista',
  'Ver anúncio: +1 dica': 'Ver anuncio: +1 pista',
  'Ir à loja': 'Ir a la tienda',
  'Agora não': 'Ahora no',
  'esconde fácil': 'fácil de hallar',
  'bem escondido': 'bien escondido',
  'escondidíssimo': 'escondidísimo',
  'Tempo {t}': 'Tiempo {t}',
  'Desfazer': 'Deshacer',
  'Dica, ilimitadas': 'Pista, ilimitadas',
  'Dica, {n} em estoque': 'Pista, te quedan {n}',
  'Dica': 'Pista',
  'Reiniciar': 'Reiniciar',
  'Marcar automático ligado': 'Marcado automático activado',
  'Marcar automático desligado': 'Marcado automático desactivado',
  'Automático': 'Automático',
  // Automático do Clube (screens/jogo.dart).
  'Marcar automático, recurso do Clube': 'Marcado automático, función del Club',
  'o Automático nesta fase': 'el marcado automático en este nivel',
  'Automático liberado nesta fase!':
      '¡Marcado automático activado en este nivel!',
  'Ver anúncio e liberar o Automático nesta fase':
      'Ver un anuncio para activar el marcado automático en este nivel',
  'Liberar o Automático nesta fase':
      'Activar el marcado automático en este nivel',
  'É do Clube CapiFind. Veja um anúncio para usar nesta fase.':
      'Es del Club CapiFind. Mira un anuncio para usarlo en este nivel.',
  'É do Clube CapiFind.': 'Es del Club CapiFind.',
  'Ver anúncio': 'Ver anuncio',
  'Liberar nesta fase': 'Activar en este nivel',
  'Conhecer o Clube': 'Conocer el Club',
  'Recomeçar a fase?': '¿Reiniciar el nivel?',
  'O tabuleiro fica limpo. O tempo, os erros e as lupas continuam como '
          'estão.':
      'El tablero queda limpio. El tiempo, los errores y las lupas siguen '
      'igual.',
  'Cancelar': 'Cancelar',
  'Recomeçar': 'Reiniciar',
  'Achou todas as capivaras!': '¡Encontraste todas las capibaras!',
  'Sem lupas: escolha como continuar.': 'Sin lupas: elige cómo seguir.',
  'Uma por linha, coluna e cor. A laranja conta as capivaras em volta.':
      'Una por fila, columna y color. La naranja cuenta las capibaras '
      'vecinas.',
  'Uma capivara por linha, coluna e cor, sem encostar.':
      'Una capibara por fila, columna y color, sin tocarse.',
  'Capivaras {a} de {b}': 'Capibaras {a} de {b}',
  'Dica: {texto}': 'Pista: {texto}',
  'Aplicar': 'Aplicar',
  'Fechar dica': 'Cerrar pista',
  'Fechar': 'Cerrar',
  'Entendi': 'Entendido',
  'Entendi!': '¡Entendido!',
  'Continuar (+1 lupa)': 'Continuar (+1 lupa)',
  'Ver anúncio e continuar (+1 lupa)': 'Ver un anuncio y continuar (+1 lupa)',
  'Acabaram as lupas!': '¡Se acabaron las lupas!',
  'As capivaras continuam escondidas.': 'Las capibaras siguen escondidas.',
  'Continuar': 'Continuar',
  'Ver anúncio e continuar': 'Ver anuncio y continuar',
  '+1 lupa': '+1 lupa',
  'Recomeçar a fase': 'Reiniciar el nivel',
  'lupas {qtd} de {total}': 'lupas {qtd} de {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'A la fila {n} le queda una sola casilla libre: la capibara está ahí.',
  'A cor {cor} só tem uma casa livre: a capivara está aqui.':
      'Al color {cor} le queda una sola casilla libre: la capibara está aquí.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'A la columna {n} le queda una sola casilla libre: la capibara está '
      'ahí.',
  'Esta laranja já tem zero capivaras em volta: as outras casas ao redor '
          'ficam vazias.':
      'Esta naranja tiene cero capibaras alrededor: las casillas a su '
      'alrededor quedan vacías.',
  'Esta laranja já tem todas as capivaras em volta: as outras casas ao '
          'redor ficam vazias.':
      'Esta naranja ya tiene todas sus capibaras: las demás casillas a su '
      'alrededor quedan vacías.',
  'Esta laranja precisa de {n} em volta e só sobraram essas casas: todas '
          'recebem capivara.':
      'Esta naranja necesita {n} alrededor y solo quedan estas casillas: '
      'en todas hay capibara.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'Si una capibara estuviera en esta casilla, otra parte del tablero se '
      'quedaría sin lugar posible. Así que esta casilla queda vacía.',
  'Se uma capivara ficasse nesta casa, a linha {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Si una capibara estuviera en esta casilla, la fila {n} se quedaría '
      'sin lugar posible. Así que esta casilla queda vacía.',
  'Se uma capivara ficasse nesta casa, a coluna {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Si una capibara estuviera en esta casilla, la columna {n} se quedaría '
      'sin lugar posible. Así que esta casilla queda vacía.',
  'Se uma capivara ficasse nesta casa, uma laranja ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Si una capibara estuviera en esta casilla, una naranja ya no podría '
      'cumplirse. Así que esta casilla queda vacía.',
  'As casas livres da cor {cor} estão todas na linha {n}. A capivara da linha {n} é dessa cor, então o resto da linha {n} fica vazio.': 'Las casillas libres del color {cor} están todas en la fila {n}. La capibara de la fila {n} es de ese color, así que el resto de la fila {n} queda vacío.',
  'As casas livres da cor {cor} estão todas na coluna {n}. A capivara da coluna {n} é dessa cor, então o resto da coluna {n} fica vazio.': 'Las casillas libres del color {cor} están todas en la columna {n}. La capibara de la columna {n} es de ese color, así que el resto de la columna {n} queda vacío.',
  'As casas livres da linha {n} são todas da cor {cor}. A capivara da cor {cor} está na linha {n}, então o resto da cor {cor} fica vazio.': 'Las casillas libres de la fila {n} son todas del color {cor}. La capibara del color {cor} está en la fila {n}, así que el resto del color {cor} queda vacío.',
  'As casas livres da coluna {n} são todas da cor {cor}. A capivara da cor {cor} está na coluna {n}, então o resto da cor {cor} fica vazio.': 'Las casillas libres de la columna {n} son todas del color {cor}. La capibara del color {cor} está en la columna {n}, así que el resto del color {cor} queda vacío.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas linhas. As duas capivaras dessas linhas são delas: o resto fica vazio.': 'Los colores {cor} y {cor2} solo caben en las mismas dos filas. Las dos capibaras de esas filas son suyas: el resto queda vacío.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas colunas. As duas capivaras dessas colunas são delas: o resto fica vazio.': 'Los colores {cor} y {cor2} solo caben en las mismas dos columnas. Las dos capibaras de esas columnas son suyas: el resto queda vacío.',
  'Se uma capivara ficasse nesta casa, a cor {cor} ficaria sem lugar possível. Então esta casa fica vazia.': 'Si una capibara estuviera en esta casilla, el color {cor} se quedaría sin lugar posible. Así que esta casilla queda vacía.',

  // Nomes das cores do tabuleiro (core/puzzle.dart, nomesDasCores).
  'azul': 'azul',
  'amarela': 'amarillo',
  'rosa': 'rosa',
  'verde': 'verde',
  'lilás': 'lila',
  'pêssego': 'melocotón',
  'verde-água': 'verde agua',
  'azul-escura': 'azul oscuro',
  'bege': 'beige',
  'magenta': 'magenta',
};
