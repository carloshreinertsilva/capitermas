// Textos da partida, dos tutoriais e das dicas (core/solver.dart), por
// chave em português (veja lib/l10n/idioma.dart).

const Map<String, String> enJogo = {
  // Tela da partida (screens/jogo.dart).
  'Fase {n}': 'Level {n}',
  'Bem-vindo às termas!': 'Welcome to the hot springs!',
  'Ponha uma capivara em cada linha, em cada coluna e em cada piscina '
          'colorida. Capivaras não podem encostar uma na outra, nem na '
          'diagonal.\n\nToque numa casa para marcar uma ondinha (aqui não tem '
          'capivara); toque de novo para tirar. Para pôr a capivara, toque '
          'duas vezes rápido. Arraste o dedo para marcar várias ondinhas.\n\n'
          'Você tem 3 gotas de água quente: capivara na casa errada custa uma '
          'gota.':
      'Place one capybara in every row, every column and every colored '
      'pool. Capybaras can’t touch each other, not even diagonally.\n\n'
      'Tap a square to mark a ripple (no capybara here); tap again to '
      'remove it. To place a capybara, double-tap quickly. Drag your finger '
      'to mark lots of ripples.\n\n'
      'You have 3 drops of hot water: a capybara on the wrong square costs '
      'one drop.',
  'Pedras no caminho': 'Rocks in the way',
  'Numa casa com pedra não cabe capivara. Ela continua contando como parte '
          'da linha, da coluna e da piscina.':
      'No capybara fits on a square with a rock. It still counts as part of '
      'its row, column and pool.',
  'Laranjas flutuantes': 'Floating oranges',
  'O número da laranja diz quantas capivaras há nas 8 casas em volta dela. '
          'A laranja ocupa a casa: ali não cabe capivara.':
      'The number on an orange tells how many capybaras are in the 8 squares '
      'around it. The orange takes up its square: no capybara fits there.',
  '1 gota': '1 drop',
  '1 dica': '1 hint',
  'Tudo certo por aqui! Continue assim.': 'All good so far! Keep it up.',
  'Acabaram as dicas': 'Out of hints',
  'Quer ganhar mais uma dica?': 'Want to get another hint?',
  'Ver anúncio para ganhar 1 dica': 'Watch an ad to get 1 hint',
  'Ver anúncio: +1 dica': 'Watch ad: +1 hint',
  'Ir à loja': 'Go to the shop',
  'Agora não': 'Not now',
  'água morna': 'warm water',
  'água quente': 'hot water',
  'água fervendo': 'boiling water',
  'Tempo {t}': 'Time {t}',
  'Desfazer': 'Undo',
  'Dica, ilimitadas': 'Hint, unlimited',
  'Dica, {n} em estoque': 'Hint, {n} left',
  'Dica': 'Hint',
  'Reiniciar': 'Restart',
  'Marcar automático ligado': 'Auto-mark on',
  'Marcar automático desligado': 'Auto-mark off',
  'Automático': 'Auto',
  'Recomeçar a fase?': 'Restart the level?',
  'O tabuleiro fica limpo. O tempo, os erros e as gotas continuam como '
          'estão.':
      'The board is cleared. Your time, mistakes and drops stay as they are.',
  'Cancelar': 'Cancel',
  'Recomeçar': 'Restart',
  'Todas as capivaras no seu banho!': 'Every capybara in its bath!',
  'Sem gotas: escolha como continuar.': 'Out of drops: choose how to go on.',
  'Uma por linha, coluna e piscina. A laranja conta as capivaras em volta.':
      'One per row, column and pool. Oranges count nearby capybaras.',
  'Uma capivara por linha, coluna e piscina, sem encostar.':
      'One capybara per row, column and pool, never touching.',
  'Capivaras {a} de {b}': 'Capybaras {a} of {b}',
  'Capivaras: {a} / {b}': 'Capybaras: {a} / {b}',
  'Dica: {texto}': 'Hint: {texto}',
  'Aplicar': 'Apply',
  'Fechar dica': 'Close hint',
  'Fechar': 'Close',
  'Entendi': 'Got it',
  'Entendi!': 'Got it!',
  'Continuar (+1 gota)': 'Continue (+1 drop)',
  'Ver anúncio e continuar (+1 gota)': 'Watch an ad and continue (+1 drop)',
  'A água esfriou!': 'The water got cold!',
  'Acabaram as gotas de água quente.': 'You ran out of hot water drops.',
  'Continuar': 'Continue',
  'Ver anúncio e continuar': 'Watch ad and continue',
  '+1 gota': '+1 drop',
  'Recomeçar a fase': 'Restart the level',
  'gotas {qtd} de {total}': 'drops {qtd} of {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Nesta piscina só sobrou uma casa livre: a capivara fica ali.':
      'This pool has only one open square left: the capybara goes there.',
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'Row {n} has only one open square left: the capybara goes there.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'Column {n} has only one open square left: the capybara goes there.',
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
      'they all get a capybara.',
  'As casas livres desta piscina estão todas na linha {n}. A capivara da '
          'linha {n} é dela, então o resto da linha {n} fica vazio.':
      'All the open squares of this pool are in row {n}. Row {n}’s capybara '
      'belongs to this pool, so the rest of row {n} stays empty.',
  'As casas livres desta piscina estão todas na coluna {n}. A capivara da '
          'coluna {n} é dela, então o resto da coluna {n} fica vazio.':
      'All the open squares of this pool are in column {n}. Column {n}’s '
      'capybara belongs to this pool, so the rest of column {n} stays empty.',
  'As casas livres da linha {n} estão todas na mesma piscina. A capivara '
          'dessa piscina fica na linha {n}, então o resto da piscina fica '
          'vazio.':
      'All the open squares of row {n} are in the same pool. That pool’s '
      'capybara goes in row {n}, so the rest of the pool stays empty.',
  'As casas livres da coluna {n} estão todas na mesma piscina. A capivara '
          'dessa piscina fica na coluna {n}, então o resto da piscina fica '
          'vazio.':
      'All the open squares of column {n} are in the same pool. That pool’s '
      'capybara goes in column {n}, so the rest of the pool stays empty.',
  'Estas duas piscinas só cabem nas mesmas duas linhas. As duas capivaras '
          'dessas linhas são delas: o resto fica vazio.':
      'These two pools only fit in the same two rows. Both capybaras of '
      'those rows belong to them: the rest stays empty.',
  'Estas duas piscinas só cabem nas mesmas duas colunas. As duas capivaras '
          'dessas colunas são delas: o resto fica vazio.':
      'These two pools only fit in the same two columns. Both capybaras of '
      'those columns belong to them: the rest stays empty.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'If a capybara sat on this square, another part of the grid would have '
      'no room left. So this square stays empty.',
  'Se uma capivara ficasse nesta casa, uma piscina ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'If a capybara sat on this square, a pool would have no room left. So '
      'this square stays empty.',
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
};

const Map<String, String> esJogo = {
  // Tela da partida (screens/jogo.dart).
  'Fase {n}': 'Nivel {n}',
  'Bem-vindo às termas!': '¡Bienvenido a las aguas termales!',
  'Ponha uma capivara em cada linha, em cada coluna e em cada piscina '
          'colorida. Capivaras não podem encostar uma na outra, nem na '
          'diagonal.\n\nToque numa casa para marcar uma ondinha (aqui não tem '
          'capivara); toque de novo para tirar. Para pôr a capivara, toque '
          'duas vezes rápido. Arraste o dedo para marcar várias ondinhas.\n\n'
          'Você tem 3 gotas de água quente: capivara na casa errada custa uma '
          'gota.':
      'Pon una capibara en cada fila, en cada columna y en cada piscina de '
      'color. Las capibaras no pueden tocarse, ni siquiera en diagonal.\n\n'
      'Toca una casilla para marcar una ondita (aquí no hay capibara); '
      'vuelve a tocarla para quitarla. Para poner la capibara, toca dos '
      'veces rápido. Arrastra el dedo para marcar varias onditas.\n\nTienes 3 gotas de agua caliente: una capibara en '
      'la casilla equivocada cuesta una gota.',
  'Pedras no caminho': 'Piedras en el camino',
  'Numa casa com pedra não cabe capivara. Ela continua contando como parte '
          'da linha, da coluna e da piscina.':
      'En una casilla con piedra no cabe una capibara. Igual cuenta como '
      'parte de su fila, su columna y su piscina.',
  'Laranjas flutuantes': 'Naranjas flotantes',
  'O número da laranja diz quantas capivaras há nas 8 casas em volta dela. '
          'A laranja ocupa a casa: ali não cabe capivara.':
      'El número de la naranja dice cuántas capibaras hay en las 8 casillas '
      'a su alrededor. La naranja ocupa su casilla: ahí no cabe capibara.',
  '1 gota': '1 gota',
  '1 dica': '1 pista',
  'Tudo certo por aqui! Continue assim.': '¡Todo bien por aquí! Sigue así.',
  'Acabaram as dicas': 'Se acabaron las pistas',
  'Quer ganhar mais uma dica?': '¿Quieres ganar otra pista?',
  'Ver anúncio para ganhar 1 dica': 'Ver un anuncio para ganar 1 pista',
  'Ver anúncio: +1 dica': 'Ver anuncio: +1 pista',
  'Ir à loja': 'Ir a la tienda',
  'Agora não': 'Ahora no',
  'água morna': 'agua tibia',
  'água quente': 'agua caliente',
  'água fervendo': 'agua hirviendo',
  'Tempo {t}': 'Tiempo {t}',
  'Desfazer': 'Deshacer',
  'Dica, ilimitadas': 'Pista, ilimitadas',
  'Dica, {n} em estoque': 'Pista, te quedan {n}',
  'Dica': 'Pista',
  'Reiniciar': 'Reiniciar',
  'Marcar automático ligado': 'Marcado automático activado',
  'Marcar automático desligado': 'Marcado automático desactivado',
  'Automático': 'Automático',
  'Recomeçar a fase?': '¿Reiniciar el nivel?',
  'O tabuleiro fica limpo. O tempo, os erros e as gotas continuam como '
          'estão.':
      'El tablero queda limpio. El tiempo, los errores y las gotas siguen '
      'igual.',
  'Cancelar': 'Cancelar',
  'Recomeçar': 'Reiniciar',
  'Todas as capivaras no seu banho!': '¡Todas las capibaras en su baño!',
  'Sem gotas: escolha como continuar.': 'Sin gotas: elige cómo seguir.',
  'Uma por linha, coluna e piscina. A laranja conta as capivaras em volta.': 'Una por fila, columna y piscina. La naranja cuenta las capibaras vecinas.',
  'Uma capivara por linha, coluna e piscina, sem encostar.':
      'Una capibara por fila, columna y piscina, sin tocarse.',
  'Capivaras {a} de {b}': 'Capibaras {a} de {b}',
  'Capivaras: {a} / {b}': 'Capibaras: {a} / {b}',
  'Dica: {texto}': 'Pista: {texto}',
  'Aplicar': 'Aplicar',
  'Fechar dica': 'Cerrar pista',
  'Fechar': 'Cerrar',
  'Entendi': 'Entendido',
  'Entendi!': '¡Entendido!',
  'Continuar (+1 gota)': 'Continuar (+1 gota)',
  'Ver anúncio e continuar (+1 gota)': 'Ver un anuncio y continuar (+1 gota)',
  'A água esfriou!': '¡El agua se enfrió!',
  'Acabaram as gotas de água quente.':
      'Se acabaron las gotas de agua caliente.',
  'Continuar': 'Continuar',
  'Ver anúncio e continuar': 'Ver anuncio y continuar',
  '+1 gota': '+1 gota',
  'Recomeçar a fase': 'Reiniciar el nivel',
  'gotas {qtd} de {total}': 'gotas {qtd} de {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Nesta piscina só sobrou uma casa livre: a capivara fica ali.':
      'A esta piscina le queda una sola casilla libre: la capibara va ahí.',
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'A la fila {n} le queda una sola casilla libre: la capibara va ahí.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'A la columna {n} le queda una sola casilla libre: la capibara va ahí.',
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
      'todas llevan capibara.',
  'As casas livres desta piscina estão todas na linha {n}. A capivara da '
          'linha {n} é dela, então o resto da linha {n} fica vazio.':
      'Las casillas libres de esta piscina están todas en la fila {n}. La '
      'capibara de la fila {n} es suya, así que el resto de la fila {n} '
      'queda vacío.',
  'As casas livres desta piscina estão todas na coluna {n}. A capivara da '
          'coluna {n} é dela, então o resto da coluna {n} fica vazio.':
      'Las casillas libres de esta piscina están todas en la columna {n}. La '
      'capibara de la columna {n} es suya, así que el resto de la columna '
      '{n} queda vacío.',
  'As casas livres da linha {n} estão todas na mesma piscina. A capivara '
          'dessa piscina fica na linha {n}, então o resto da piscina fica '
          'vazio.':
      'Las casillas libres de la fila {n} están todas en la misma piscina. '
      'La capibara de esa piscina va en la fila {n}, así que el resto de la '
      'piscina queda vacío.',
  'As casas livres da coluna {n} estão todas na mesma piscina. A capivara '
          'dessa piscina fica na coluna {n}, então o resto da piscina fica '
          'vazio.':
      'Las casillas libres de la columna {n} están todas en la misma '
      'piscina. La capibara de esa piscina va en la columna {n}, así que el '
      'resto de la piscina queda vacío.',
  'Estas duas piscinas só cabem nas mesmas duas linhas. As duas capivaras '
          'dessas linhas são delas: o resto fica vazio.':
      'Estas dos piscinas solo caben en las mismas dos filas. Las dos '
      'capibaras de esas filas son suyas: el resto queda vacío.',
  'Estas duas piscinas só cabem nas mesmas duas colunas. As duas capivaras '
          'dessas colunas são delas: o resto fica vazio.':
      'Estas dos piscinas solo caben en las mismas dos columnas. Las dos '
      'capibaras de esas columnas son suyas: el resto queda vacío.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'Si una capibara estuviera en esta casilla, otra parte del tablero se '
      'quedaría sin lugar posible. Así que esta casilla queda vacía.',
  'Se uma capivara ficasse nesta casa, uma piscina ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Si una capibara estuviera en esta casilla, una piscina se quedaría '
      'sin lugar posible. Así que esta casilla queda vacía.',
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
};
