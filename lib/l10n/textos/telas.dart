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
  'Encontre o capi': 'Find the capy',
  'Capivara espiando atrás dos blocos coloridos':
      'Capybara peeking out from behind colorful blocks',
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
  'Quintal': 'Backyard',
  'Jardim': 'Garden',
  'Pomar': 'Orchard',
  'Bosque': 'Woods',
  'Labirinto': 'Maze',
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
  'só para o Clube CapiFind': 'CapiFind Club only',

  // Vitória (screens/vitoria.dart).
  'CapiFind! · Fase do dia {data}': 'CapiFind! · Daily Puzzle {data}',
  '{estrelas} em {tempo}': '{estrelas} in {tempo}',
  '{n} dia seguido achando capivaras!': '{n}-day capy-finding streak!',
  '{n} dias seguidos achando capivaras!': '{n}-day capy-finding streak!',
  'Texto copiado! É só colar onde quiser.':
      'Copied! Paste it wherever you like.',
  'Fase do dia concluída!': 'Daily Puzzle complete!',
  'Achou todos!': 'Found them all!',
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
  'As capivaras estão escondidas nos blocos coloridos. Cada cor esconde '
          'uma capivara só, e tem também uma em cada linha e em cada coluna.':
      'The capybaras are hiding in the colorful blocks. Each color hides '
      'just one capybara, and there’s also one in every row and every '
      'column.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'Capybaras can’t touch each other, not even diagonally.',
  'Pedra: ali não cabe capivara.': 'Rock: no capybara fits there.',
  'Laranja: o número conta as capivaras nas 8 casas em volta. A laranja '
          'ocupa a casa.':
      'Orange: the number counts the capybaras in the 8 squares around it. '
      'The orange takes up its square.',
  'Um toque: aqui não tem capi. A casa ganha uma folhinha; toque de novo '
          'para tirar.':
      'One tap: no capy here. The square gets a leaf; tap again to remove '
      'it.',
  'Dois toques rápidos: achei o capi! A capivara aparece na casa.':
      'Quick double tap: found the capy! The capybara shows up on the '
      'square.',
  'Arraste o dedo para deixar folhinhas em várias casas.':
      'Drag your finger to leave leaves on several squares.',
  'Com leitor de tela: ativar a casa deixa ou tira a folhinha, e a ação de '
          'toque longo põe a capivara.':
      'With a screen reader: activating a square leaves or removes a leaf, '
      'and the long-press action places a capybara.',
  'Você tem 3 lupas: capivara na casa errada não fica, a casa ganha '
          'folhinha e você perde uma lupa. Sem lupas, dá para continuar com '
          'um anúncio ou recomeçar.':
      'You have 3 magnifiers: a capybara on the wrong square won’t stay, the '
      'square gets a leaf and you lose a magnifier. Out of magnifiers, you '
      'can continue by watching an ad or start over.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Stars: 3 with no mistakes or hints, 2 with just one mistake or hint, '
      '1 with more than that.',
  'Fechar como jogar': 'Close how to play',
  'Marcar automático': 'Auto-mark',
  'Recurso do Clube: grátis até a fase {n}; depois, um anúncio libera em cada fase.': 'Club feature: free up to level {n}; after that, an ad unlocks it for each level.',
  'Ao pôr uma capivara, as casas que ela descarta ganham folhinha.':
      'When you place a capybara, the squares it rules out get a leaf.',
  'Som': 'Sound',
  'Estatísticas de uso': 'Usage statistics',
  'Anônimas: ajudam a achar as fases em que as pessoas travam.':
      'Anonymous: they help us find the levels where people get stuck.',
  'Efeitos sonoros do jogo.': 'Game sound effects.',
  'Música': 'Music',
  'Música de fundo do jogo.': 'Background music.',

  // Tela de carregamento (screens/carregamento.dart).
  'Não deu para carregar o jogo.': 'Couldn’t load the game.',
  'Tentar de novo': 'Try again',
  'Carregando o jogo': 'Loading the game',
  'Restaurar compras': 'Restore purchases',
  'Termos de Uso': 'Terms of Use',
  'Política de Privacidade': 'Privacy Policy',
  'CapiFind! · versão {versao}': 'CapiFind! · version {versao}',
  'Opções de privacidade': 'Privacy options',
  '{titulo} ligado': '{titulo} on',
  '{titulo} desligado': '{titulo} off',
  'Idioma': 'Language',
  'Idioma: {nome}': 'Language: {nome}',

  // Mais jogos (screens/mais_jogos.dart e core/mais_jogos.dart).
  'Mais jogos': 'More games',
  'Siga o Capi': 'Follow Capi',
  'Já conhece nossos outros jogos?': 'Have you met our other games?',
  'Baixar': 'Download',
  'Baixar {jogo}': 'Download {jogo}',
  'Conhecer': 'Check it out',
  'Conhecer {jogo}': 'Check out {jogo}',
  'Abrir o Instagram do Capi': 'Open Capi’s Instagram',
  'Abrir o TikTok do Capi': 'Open Capi’s TikTok',
  'Encaixe blocos, faça combos e desafie os amigos':
      'Fit blocks, make combos and challenge your friends',
  'Uma lagoa nova por dia, igual para todo mundo':
      'A new lagoon every day, the same for everyone',
  '200 fases de desviar. Até qual você chega?':
      '200 dodging levels. How far can you get?',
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
  'Encontre o capi': 'Encuentra al capi',
  'Capivara espiando atrás dos blocos coloridos':
      'Capibara asomándose detrás de bloques de colores',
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
  'Quintal': 'Patio',
  'Jardim': 'Jardín',
  'Pomar': 'Huerto',
  'Bosque': 'Bosque',
  'Labirinto': 'Laberinto',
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
  'só para o Clube CapiFind': 'solo para el Club CapiFind',

  // Vitória (screens/vitoria.dart).
  'CapiFind! · Fase do dia {data}': 'CapiFind! · Nivel del día {data}',
  '{estrelas} em {tempo}': '{estrelas} en {tempo}',
  '{n} dia seguido achando capivaras!':
      '¡{n} día seguido encontrando capibaras!',
  '{n} dias seguidos achando capivaras!':
      '¡{n} días seguidos encontrando capibaras!',
  'Texto copiado! É só colar onde quiser.':
      '¡Texto copiado! Pégalo donde quieras.',
  'Fase do dia concluída!': '¡Nivel del día completado!',
  'Achou todos!': '¡Los encontraste!',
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
  'As capivaras estão escondidas nos blocos coloridos. Cada cor esconde '
          'uma capivara só, e tem também uma em cada linha e em cada coluna.':
      'Las capibaras están escondidas en los bloques de colores. Cada color '
      'esconde una sola capibara, y también hay una en cada fila y en cada '
      'columna.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'Las capibaras no pueden tocarse, ni siquiera en diagonal.',
  'Pedra: ali não cabe capivara.': 'Piedra: ahí no cabe una capibara.',
  'Laranja: o número conta as capivaras nas 8 casas em volta. A laranja '
          'ocupa a casa.':
      'Naranja: el número cuenta las capibaras en las 8 casillas a su '
      'alrededor. La naranja ocupa su casilla.',
  'Um toque: aqui não tem capi. A casa ganha uma folhinha; toque de novo '
          'para tirar.':
      'Un toque: aquí no hay capi. La casilla recibe una hojita; vuelve a '
      'tocarla para quitarla.',
  'Dois toques rápidos: achei o capi! A capivara aparece na casa.':
      'Doble toque rápido: ¡encontré al capi! La capibara aparece en la '
      'casilla.',
  'Arraste o dedo para deixar folhinhas em várias casas.':
      'Arrastra el dedo para dejar hojitas en varias casillas.',
  'Com leitor de tela: ativar a casa deixa ou tira a folhinha, e a ação de '
          'toque longo põe a capivara.':
      'Con lector de pantalla: activar una casilla deja o quita la hojita, y '
      'la acción de mantener pulsado pone la capibara.',
  'Você tem 3 lupas: capivara na casa errada não fica, a casa ganha '
          'folhinha e você perde uma lupa. Sem lupas, dá para continuar com '
          'um anúncio ou recomeçar.':
      'Tienes 3 lupas: una capibara en la casilla equivocada no se queda, la '
      'casilla recibe una hojita y pierdes una lupa. Sin lupas, puedes '
      'seguir viendo un anuncio o empezar de nuevo.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Estrellas: 3 sin errores ni pistas, 2 con un solo error o pista, 1 '
      'con más que eso.',
  'Fechar como jogar': 'Cerrar cómo jugar',
  'Marcar automático': 'Marcado automático',
  'Recurso do Clube: grátis até a fase {n}; depois, um anúncio libera em cada fase.': 'Función del Club: gratis hasta el nivel {n}; después, un anuncio la desbloquea en cada nivel.',
  'Ao pôr uma capivara, as casas que ela descarta ganham folhinha.':
      'Al poner una capibara, las casillas que descarta reciben una hojita.',
  'Som': 'Sonido',
  'Estatísticas de uso': 'Estadísticas de uso',
  'Anônimas: ajudam a achar as fases em que as pessoas travam.':
      'Anónimas: ayudan a encontrar los niveles donde la gente se atasca.',
  'Efeitos sonoros do jogo.': 'Efectos de sonido del juego.',
  'Música': 'Música',
  'Música de fundo do jogo.': 'Música de fondo del juego.',

  // Tela de carregamento (screens/carregamento.dart).
  'Não deu para carregar o jogo.': 'No se pudo cargar el juego.',
  'Tentar de novo': 'Intentar de nuevo',
  'Carregando o jogo': 'Cargando el juego',
  'Restaurar compras': 'Restaurar compras',
  'Termos de Uso': 'Términos de uso',
  'Política de Privacidade': 'Política de privacidad',
  'CapiFind! · versão {versao}': 'CapiFind! · versión {versao}',
  'Opções de privacidade': 'Opciones de privacidad',
  '{titulo} ligado': '{titulo} activado',
  '{titulo} desligado': '{titulo} desactivado',
  'Idioma': 'Idioma',
  'Idioma: {nome}': 'Idioma: {nome}',

  // Mais jogos (screens/mais_jogos.dart e core/mais_jogos.dart).
  'Mais jogos': 'Más juegos',
  'Siga o Capi': 'Sigue a Capi',
  'Já conhece nossos outros jogos?': '¿Ya conoces nuestros otros juegos?',
  'Baixar': 'Descargar',
  'Baixar {jogo}': 'Descargar {jogo}',
  'Conhecer': 'Conocer',
  'Conhecer {jogo}': 'Conocer {jogo}',
  'Abrir o Instagram do Capi': 'Abrir el Instagram de Capi',
  'Abrir o TikTok do Capi': 'Abrir el TikTok de Capi',
  'Encaixe blocos, faça combos e desafie os amigos':
      'Encaja bloques, haz combos y desafía a tus amigos',
  'Uma lagoa nova por dia, igual para todo mundo':
      'Una laguna nueva cada día, igual para todos',
  '200 fases de desviar. Até qual você chega?':
      '200 niveles de esquivar. ¿Hasta cuál llegas?',
};
