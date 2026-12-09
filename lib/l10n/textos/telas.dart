// Textos das telas de menu (início, fases, fase do dia, vitória,
// configurações), por chave em português (veja lib/l10n/idioma.dart).

const Map<String, String> enTelas = {
  // Comuns.
  'Voltar': 'Back',
  'Fases': 'Levels',
  'Loja': 'Shop',
  'Fase do dia': 'Daily Puzzle',
  '{n} dia seguido': '{n}-day streak',
  '{n} dias seguidos': '{n}-day streak',
  '{n} estrela': '{n} star',
  '{n} estrelas': '{n} stars',
  '{n} laranja': '{n} orange',
  '{n} laranjas': '{n} oranges',
  '{n} dica': '{n} hint',
  '{n} dicas': '{n} hints',
  'Dicas ilimitadas': 'Unlimited hints',
  'Não deu para abrir a página. Tente de novo mais tarde.':
      'Couldn’t open the page. Please try again later.',

  // Dias da semana (l10n/idioma.dart).
  'segunda': 'Monday',
  'terça': 'Tuesday',
  'quarta': 'Wednesday',
  'quinta': 'Thursday',
  'sexta': 'Friday',
  'sábado': 'Saturday',
  'domingo': 'Sunday',

  // Início (screens/inicio.dart).
  'Uma capivara por banho': 'One capybara per bath',
  'Capivara relaxando nas termas': 'Capybara relaxing in the hot springs',
  'Jogar · Todas as fases concluídas': 'Play · All levels complete',
  'Jogar · Fase {n}': 'Play · Level {n}',
  'Jogar · Fases': 'Play · Levels',
  'Fase do dia, {n} dia seguido': 'Daily Puzzle, {n}-day streak',
  'Fase do dia, {n} dias seguidos': 'Daily Puzzle, {n}-day streak',
  'Feita hoje · {n} dia seguido': 'Done today · {n}-day streak',
  'Feita hoje · {n} dias seguidos': 'Done today · {n}-day streak',
  '{n} dia seguido · não perca!': '{n}-day streak · keep it going!',
  '{n} dias seguidos · não perca!': '{n}-day streak · keep it going!',
  'Uma fase nova todo dia': 'A new puzzle every day',

  // Fases (screens/fases.dart e blocos em servicos.dart; "Pedras no
  // caminho" e "Laranjas flutuantes" estão em textos/jogo.dart).
  '{bloco} · fases {de} a {ate}': '{bloco} · levels {de} to {ate}',
  'Fase {fase}, {n} estrela': 'Level {fase}, {n} star',
  'Fase {fase}, {n} estrelas': 'Level {fase}, {n} stars',
  'Fase {fase}, liberada': 'Level {fase}, unlocked',
  'Fase {fase}, bloqueada': 'Level {fase}, locked',
  'Conclua a fase {n} para avançar.': 'Finish level {n} to move on.',
  'Primeiros banhos': 'First dips',
  'Águas mornas': 'Warm waters',
  'Termas grandes': 'Big hot springs',
  'Fonte fervente': 'Boiling spring',
  'Grade 5×5': '5×5 grid',
  'Grade 6×6': '6×6 grid',
  'Grade 8×8': '8×8 grid',
  'Grade 9×9': '9×9 grid',
  'Aparecem as pedras': 'Rocks show up',
  'Aparecem as laranjas': 'Oranges show up',

  // Fase do dia (screens/diaria.dart).
  'Hoje, {dia}': 'Today, {dia}',
  '{data} · grade {n}×{n}': '{data} · {n}×{n} grid',
  'Feita em {tempo}': 'Done in {tempo}',
  'Jogar a fase de hoje': 'Play today’s puzzle',
  'Jogar de novo a fase de hoje': 'Play today’s puzzle again',
  'Jogar a de hoje': 'Play today’s',
  'Jogar de novo': 'Play again',
  'Últimos 7 dias': 'Last 7 days',
  'Clube': 'Club',
  'Fase do dia {data}': 'Daily Puzzle {data}',
  'só para o Clube das Termas': 'Hot Springs Club only',

  // Vitória (screens/vitoria.dart).
  'CapiTermas · Fase do dia {data}': 'CapiTermas · Daily Puzzle {data}',
  '{estrelas} em {tempo}': '{estrelas} in {tempo}',
  '{n} dia seguido nas termas!': '{n}-day streak at the hot springs!',
  '{n} dias seguidos nas termas!': '{n}-day streak at the hot springs!',
  'Texto copiado! É só colar onde quiser.':
      'Copied! Paste it wherever you like.',
  'Fase do dia concluída!': 'Daily Puzzle complete!',
  'Que banho!': 'What a soak!',
  'Fase {n} concluída': 'Level {n} complete',
  'Capivara comemorando': 'Capybara celebrating',
  'Tempo': 'Time',
  'Erros': 'Mistakes',
  'Dicas usadas': 'Hints used',
  'Novo recorde!': 'New record!',
  'Laranjas ganhas': 'Oranges earned',
  'Dias seguidos': 'Day streak',
  'Próxima fase': 'Next level',
  'Ver fases': 'See levels',
  'Compartilhar': 'Share',
  'Início': 'Home',

  // Configurações (screens/configuracoes.dart).
  'Configurações': 'Settings',
  'Como jogar': 'How to play',
  'Ponha uma capivara em cada linha, em cada coluna e em cada piscina '
          'colorida.':
      'Place one capybara in every row, every column and every colored pool.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'Capybaras can’t touch each other, not even diagonally.',
  'Pedra: ali não cabe capivara.': 'Rock: no capybara fits there.',
  'Laranja: o número conta as capivaras nas 8 casas em volta. A laranja '
          'ocupa a casa.':
      'Orange: the number counts the capybaras in the 8 squares around it. '
      'The orange takes up its square.',
  'Um toque numa casa marca uma ondinha (sem capivara); outro toque tira. '
          'Dois toques rápidos põem a capivara. Arraste o dedo para marcar '
          'várias ondinhas.':
      'Tap a square once to mark a ripple (no capybara); tap again to '
      'remove it. Double-tap quickly to place a capybara. Drag your finger '
      'to mark lots of ripples.',
  'Você tem 3 gotas de água quente: capivara na casa errada não fica, a '
          'casa ganha ondinha e você perde uma gota. Sem gotas, dá para '
          'continuar com um anúncio ou recomeçar.':
      'You have 3 drops of hot water: a capybara on the wrong square won’t '
      'stay, the square gets a ripple and you lose a drop. Out of drops, '
      'you can continue by watching an ad or start over.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Stars: 3 with no mistakes or hints, 2 with just one mistake or hint, '
      '1 with more than that.',
  'Fechar como jogar': 'Close how to play',
  'Marcar automático': 'Auto-mark',
  'Ao pôr uma capivara, as casas que ela descarta ganham ondinha.':
      'When you place a capybara, the squares it rules out get a ripple.',
  'Som': 'Sound',
  'Efeitos sonoros do jogo.': 'Game sound effects.',
  'Restaurar compras': 'Restore purchases',
  'Termos de Uso': 'Terms of Use',
  'Política de Privacidade': 'Privacy Policy',
  'CapiTermas · versão {versao}': 'CapiTermas · version {versao}',
  'Opções de privacidade': 'Privacy options',
  '{titulo} ligado': '{titulo} on',
  '{titulo} desligado': '{titulo} off',
  'Idioma': 'Language',
  'Idioma: {nome}': 'Language: {nome}',
};

const Map<String, String> esTelas = {
  // Comuns.
  'Voltar': 'Volver',
  'Fases': 'Niveles',
  'Loja': 'Tienda',
  'Fase do dia': 'Nivel del día',
  '{n} dia seguido': '{n} día seguido',
  '{n} dias seguidos': '{n} días seguidos',
  '{n} estrela': '{n} estrella',
  '{n} estrelas': '{n} estrellas',
  '{n} laranja': '{n} naranja',
  '{n} laranjas': '{n} naranjas',
  '{n} dica': '{n} pista',
  '{n} dicas': '{n} pistas',
  'Dicas ilimitadas': 'Pistas ilimitadas',
  'Não deu para abrir a página. Tente de novo mais tarde.':
      'No se pudo abrir la página. Inténtalo de nuevo más tarde.',

  // Dias da semana (l10n/idioma.dart).
  'segunda': 'lunes',
  'terça': 'martes',
  'quarta': 'miércoles',
  'quinta': 'jueves',
  'sexta': 'viernes',
  'sábado': 'sábado',
  'domingo': 'domingo',

  // Início (screens/inicio.dart).
  'Uma capivara por banho': 'Una capibara por baño',
  'Capivara relaxando nas termas': 'Capibara relajándose en las aguas termales',
  'Jogar · Todas as fases concluídas': 'Jugar · Todos los niveles completos',
  'Jogar · Fase {n}': 'Jugar · Nivel {n}',
  'Jogar · Fases': 'Jugar · Niveles',
  'Fase do dia, {n} dia seguido': 'Nivel del día, {n} día seguido',
  'Fase do dia, {n} dias seguidos': 'Nivel del día, {n} días seguidos',
  'Feita hoje · {n} dia seguido': 'Hecho hoy · {n} día seguido',
  'Feita hoje · {n} dias seguidos': 'Hecho hoy · {n} días seguidos',
  '{n} dia seguido · não perca!': '{n} día seguido · ¡no lo pierdas!',
  '{n} dias seguidos · não perca!': '{n} días seguidos · ¡no los pierdas!',
  'Uma fase nova todo dia': 'Un nivel nuevo cada día',

  // Fases (screens/fases.dart e blocos em servicos.dart; "Pedras no
  // caminho" e "Laranjas flutuantes" estão em textos/jogo.dart).
  '{bloco} · fases {de} a {ate}': '{bloco} · niveles {de} a {ate}',
  'Fase {fase}, {n} estrela': 'Nivel {fase}, {n} estrella',
  'Fase {fase}, {n} estrelas': 'Nivel {fase}, {n} estrellas',
  'Fase {fase}, liberada': 'Nivel {fase}, desbloqueado',
  'Fase {fase}, bloqueada': 'Nivel {fase}, bloqueado',
  'Conclua a fase {n} para avançar.': 'Completa el nivel {n} para avanzar.',
  'Primeiros banhos': 'Primeros baños',
  'Águas mornas': 'Aguas tibias',
  'Termas grandes': 'Grandes aguas termales',
  'Fonte fervente': 'Fuente hirviente',
  'Grade 5×5': 'Tablero 5×5',
  'Grade 6×6': 'Tablero 6×6',
  'Grade 8×8': 'Tablero 8×8',
  'Grade 9×9': 'Tablero 9×9',
  'Aparecem as pedras': 'Aparecen las piedras',
  'Aparecem as laranjas': 'Aparecen las naranjas',

  // Fase do dia (screens/diaria.dart).
  'Hoje, {dia}': 'Hoy, {dia}',
  '{data} · grade {n}×{n}': '{data} · tablero {n}×{n}',
  'Feita em {tempo}': 'Hecho en {tempo}',
  'Jogar a fase de hoje': 'Jugar el nivel de hoy',
  'Jogar de novo a fase de hoje': 'Jugar de nuevo el nivel de hoy',
  'Jogar a de hoje': 'Jugar el de hoy',
  'Jogar de novo': 'Jugar de nuevo',
  'Últimos 7 dias': 'Últimos 7 días',
  'Clube': 'Club',
  'Fase do dia {data}': 'Nivel del día {data}',
  'só para o Clube das Termas': 'solo para el Club de Aguas Termales',

  // Vitória (screens/vitoria.dart).
  'CapiTermas · Fase do dia {data}': 'CapiTermas · Nivel del día {data}',
  '{estrelas} em {tempo}': '{estrelas} en {tempo}',
  '{n} dia seguido nas termas!': '¡{n} día seguido en las aguas termales!',
  '{n} dias seguidos nas termas!': '¡{n} días seguidos en las aguas termales!',
  'Texto copiado! É só colar onde quiser.':
      '¡Texto copiado! Pégalo donde quieras.',
  'Fase do dia concluída!': '¡Nivel del día completado!',
  'Que banho!': '¡Qué baño!',
  'Fase {n} concluída': 'Nivel {n} completado',
  'Capivara comemorando': 'Capibara celebrando',
  'Tempo': 'Tiempo',
  'Erros': 'Errores',
  'Dicas usadas': 'Pistas usadas',
  'Novo recorde!': '¡Nuevo récord!',
  'Laranjas ganhas': 'Naranjas ganadas',
  'Dias seguidos': 'Días seguidos',
  'Próxima fase': 'Siguiente nivel',
  'Ver fases': 'Ver niveles',
  'Compartilhar': 'Compartir',
  'Início': 'Inicio',

  // Configurações (screens/configuracoes.dart).
  'Configurações': 'Ajustes',
  'Como jogar': 'Cómo jugar',
  'Ponha uma capivara em cada linha, em cada coluna e em cada piscina '
          'colorida.':
      'Pon una capibara en cada fila, en cada columna y en cada piscina de '
      'color.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'Las capibaras no pueden tocarse, ni siquiera en diagonal.',
  'Pedra: ali não cabe capivara.': 'Piedra: ahí no cabe una capibara.',
  'Laranja: o número conta as capivaras nas 8 casas em volta. A laranja '
          'ocupa a casa.':
      'Naranja: el número cuenta las capibaras en las 8 casillas a su '
      'alrededor. La naranja ocupa su casilla.',
  'Um toque numa casa marca uma ondinha (sem capivara); outro toque tira. '
          'Dois toques rápidos põem a capivara. Arraste o dedo para marcar '
          'várias ondinhas.':
      'Un toque en una casilla marca una ondita (sin capibara); otro toque '
      'la quita. Dos toques rápidos ponen la capibara. Arrastra el dedo '
      'para marcar varias onditas.',
  'Você tem 3 gotas de água quente: capivara na casa errada não fica, a '
          'casa ganha ondinha e você perde uma gota. Sem gotas, dá para '
          'continuar com um anúncio ou recomeçar.':
      'Tienes 3 gotas de agua caliente: una capibara en la casilla '
      'equivocada no se queda, la casilla recibe una ondita y pierdes una '
      'gota. Sin gotas, puedes seguir viendo un anuncio o empezar de nuevo.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Estrellas: 3 sin errores ni pistas, 2 con un solo error o pista, 1 '
      'con más que eso.',
  'Fechar como jogar': 'Cerrar cómo jugar',
  'Marcar automático': 'Marcado automático',
  'Ao pôr uma capivara, as casas que ela descarta ganham ondinha.':
      'Al poner una capibara, las casillas que descarta reciben una ondita.',
  'Som': 'Sonido',
  'Efeitos sonoros do jogo.': 'Efectos de sonido del juego.',
  'Restaurar compras': 'Restaurar compras',
  'Termos de Uso': 'Términos de uso',
  'Política de Privacidade': 'Política de privacidad',
  'CapiTermas · versão {versao}': 'CapiTermas · versión {versao}',
  'Opções de privacidade': 'Opciones de privacidad',
  '{titulo} ligado': '{titulo} activado',
  '{titulo} desligado': '{titulo} desactivado',
  'Idioma': 'Idioma',
  'Idioma: {nome}': 'Idioma: {nome}',
};
