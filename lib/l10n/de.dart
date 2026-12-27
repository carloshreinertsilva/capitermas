// Traduções em alemão (du), pela chave em português. Um arquivo só por
// idioma: as seções seguem as de textos/telas.dart, textos/jogo.dart e
// textos/loja.dart. O alemão costuma sair longo: o teste de telas
// (test/traducoes_test.dart) mede se tudo cabe.

/// Traduções em alemão, pela chave em português.
const Map<String, String> de = {
  // ---------- Telas (textos/telas.dart) ----------
  // Comuns.
  'Voltar': 'Zurück',
  'Fases': 'Level',
  'Loja': 'Shop',
  'Fase do dia': 'Tagesrätsel',
  '{n} dia seguido': '{n} Tag in Folge',
  '{n} dias seguidos': '{n} Tage in Folge',
  '{n} estrela': '{n} Stern',
  '{n} estrelas': '{n} Sterne',
  '{n} dica': '{n} Tipp',
  '{n} dicas': '{n} Tipps',
  'Dicas ilimitadas': 'Unbegrenzte Tipps',
  'Não deu para abrir a página. Tente de novo mais tarde.':
      'Die Seite lässt sich nicht öffnen. Versuch es später noch mal.',

  // Dias da semana (l10n/idioma.dart).
  'segunda': 'Montag',
  'terça': 'Dienstag',
  'quarta': 'Mittwoch',
  'quinta': 'Donnerstag',
  'sexta': 'Freitag',
  'sábado': 'Samstag',
  'domingo': 'Sonntag',

  // Início (screens/inicio.dart).
  'Encontre o capi': 'Finde das Capi',
  'Capivara espiando atrás dos blocos coloridos':
      'Capybara lugt hinter bunten Blöcken hervor',
  'Jogar · Todas as fases concluídas': 'Spielen · Alle Level geschafft',
  'Jogar · Fase {n}': 'Spielen · Level {n}',
  'Jogar · Fases': 'Spielen · Level',
  'Fase do dia, {n} dia seguido': 'Tagesrätsel, {n} Tag in Folge',
  'Fase do dia, {n} dias seguidos': 'Tagesrätsel, {n} Tage in Folge',
  'Feita hoje · {n} dia seguido': 'Heute gelöst · {n} Tag in Folge',
  'Feita hoje · {n} dias seguidos': 'Heute gelöst · {n} Tage in Folge',
  '{n} dia seguido · não perca!': '{n} Tag in Folge · dranbleiben!',
  '{n} dias seguidos · não perca!': '{n} Tage in Folge · dranbleiben!',
  'Uma fase nova todo dia': 'Jeden Tag ein neues Rätsel',

  // Fases (screens/fases.dart e blocos em servicos.dart).
  '{bloco} · fases {de} a {ate}': '{bloco} · Level {de} bis {ate}',
  'Fase {fase}, {n} estrela': 'Level {fase}, {n} Stern',
  'Fase {fase}, {n} estrelas': 'Level {fase}, {n} Sterne',
  'Fase {fase}, liberada': 'Level {fase}, freigeschaltet',
  'Fase {fase}, bloqueada': 'Level {fase}, gesperrt',
  'Conclua a fase {n} para avançar.': 'Schaff Level {n}, um weiterzukommen.',
  'Quintal': 'Hinterhof',
  'Jardim': 'Garten',
  'Pomar': 'Obstgarten',
  'Bosque': 'Wäldchen',
  'Labirinto': 'Labyrinth',
  'Desafio': 'Herausforderung',
  'Desafio vencido!': 'Herausforderung gemeistert!',
  'Para aquecer': 'Zum Aufwärmen',
  'Grades até 8×8': 'Raster bis 8×8',
  'Grades até 10×10': 'Raster bis 10×10',
  'Para quem já é craque': 'Für echte Könner',
  'Grades até 9×9': 'Raster bis 9×9',

  // Fase do dia (screens/diaria.dart).
  'Hoje, {dia}': 'Heute, {dia}',
  '{data} · grade {n}×{n}': '{data} · Raster {n}×{n}',
  'Feita em {tempo}': 'Gelöst in {tempo}',
  'Jogar a fase de hoje': 'Heutiges Rätsel spielen',
  'Jogar de novo a fase de hoje': 'Heutiges Rätsel nochmal spielen',
  'Jogar a de hoje': 'Heute spielen',
  'Jogar de novo': 'Nochmal spielen',
  'Últimos 7 dias': 'Letzte 7 Tage',
  'Clube': 'Club',
  'Fase do dia {data}': 'Tagesrätsel {data}',
  'só para o Clube CapiFind': 'nur für den CapiFind-Club',

  // Vitória (screens/vitoria.dart).
  'CapiFind! · Fase do dia {data}': 'CapiFind! · Tagesrätsel {data}',
  '{estrelas} em {tempo}': '{estrelas} in {tempo}',
  '{n} dia seguido achando capivaras!': '{n} Tag in Folge Capybaras gefunden!',
  '{n} dias seguidos achando capivaras!':
      '{n} Tage in Folge Capybaras gefunden!',
  'Texto copiado! É só colar onde quiser.':
      'Text kopiert! Füg ihn ein, wo du willst.',
  'Fase do dia concluída!': 'Tagesrätsel gelöst!',
  'Achou todos!': 'Alle gefunden!',
  'Fase {n} concluída': 'Level {n} geschafft',
  'Capivara comemorando': 'Capybara jubelt',
  'Tempo': 'Zeit',
  'Erros': 'Fehler',
  'Dicas usadas': 'Tipps genutzt',
  'Novo recorde!': 'Neuer Rekord!',
  'Prêmio: {ajuda}': 'Belohnung: {ajuda}',
  'Dias seguidos': 'Tage in Folge',
  'Próxima fase': 'Nächstes Level',
  'Ver fases': 'Alle Level',
  'Compartilhar': 'Teilen',
  'Início': 'Start',

  // Configurações (screens/configuracoes.dart).
  'Configurações': 'Einstellungen',
  'Como jogar': 'Anleitung',
  'As capivaras estão escondidas nos blocos coloridos. Cada cor esconde '
          'uma capivara só, e tem também uma em cada linha e em cada coluna.':
      'Die Capybaras verstecken sich in den bunten Blöcken. Jede Farbe '
      'versteckt genau ein Capybara, und auch in jeder Zeile und jeder '
      'Spalte ist genau eins.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'Capybaras dürfen sich nicht berühren, auch nicht diagonal.',
  'Um toque: aqui não tem capi. A casa ganha uma folhinha; toque de novo '
          'para tirar.':
      'Einmal tippen: Hier ist kein Capi. Das Feld bekommt ein Blatt; tipp '
      'nochmal, um es wegzunehmen.',
  'Dois toques rápidos: achei o capi! A capivara aparece na casa.':
      'Schnell doppeltippen: Capi gefunden! Das Capybara erscheint auf dem '
      'Feld.',
  'Arraste o dedo para deixar folhinhas em várias casas.':
      'Zieh mit dem Finger, um Blätter auf mehrere Felder zu legen.',
  'Com leitor de tela: ativar a casa deixa ou tira a folhinha, e a ação de '
          'toque longo põe a capivara.':
      'Mit Screenreader: Aktivierst du ein Feld, legst oder entfernst du ein '
      'Blatt; die Aktion für langes Drücken setzt ein Capybara.',
  'Você tem 3 lupas: capivara na casa errada não fica, a casa ganha '
          'folhinha e você perde uma lupa. Sem lupas, dá para continuar com '
          'um anúncio ou recomeçar.':
      'Du hast 3 Lupen: Ein Capybara auf dem falschen Feld bleibt nicht, das '
      'Feld bekommt ein Blatt und du verlierst eine Lupe. Ohne Lupen kannst '
      'du mit Werbung weiterspielen oder neu anfangen.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Sterne: 3 ohne Fehler und Tipps, 2 mit nur einem Fehler oder Tipp, 1 '
      'bei mehr.',
  'Fechar como jogar': 'Anleitung schließen',
  'Marcar automático': 'Auto-Markieren',
  'Recurso do Clube: grátis até a fase {n}; depois, um anúncio libera em cada fase.': 'Club-Funktion: bis Level {n} gratis; danach schaltet eine Werbung sie pro Level frei.',
  'Ao pôr uma capivara, as casas que ela descarta ganham folhinha.':
      'Setzt du ein Capybara, bekommen die Felder, die es ausschließt, ein '
      'Blatt.',
  'Som': 'Sound',
  'Estatísticas de uso': 'Nutzungsstatistik',
  'Anônimas: ajudam a achar as fases em que as pessoas travam.':
      'Anonym: Sie zeigen uns, bei welchen Leveln Leute hängen bleiben.',
  'Efeitos sonoros do jogo.': 'Soundeffekte im Spiel.',
  'Música': 'Musik',
  'Música de fundo do jogo.': 'Hintergrundmusik im Spiel.',

  // Tela de carregamento (screens/carregamento.dart).
  'Não deu para carregar o jogo.': 'Das Spiel konnte nicht geladen werden.',
  'Tentar de novo': 'Nochmal versuchen',
  'Carregando o jogo': 'Spiel wird geladen',
  'Restaurar compras': 'Käufe wiederherstellen',
  'Termos de Uso': 'Nutzungsbedingungen',
  'Política de Privacidade': 'Datenschutzerklärung',
  'CapiFind! · versão {versao}': 'CapiFind! · Version {versao}',
  'Opções de privacidade': 'Datenschutzoptionen',
  '{titulo} ligado': '{titulo} an',
  '{titulo} desligado': '{titulo} aus',
  'Idioma': 'Sprache',
  'Idioma: {nome}': 'Sprache: {nome}',

  // ---------- Partida (textos/jogo.dart) ----------
  'Fase {n}': 'Level {n}',
  'Cadê as capivaras?': 'Wo sind die Capybaras?',
  'As capivaras se esconderam nos blocos coloridos! Cada cor esconde uma '
          'capivara só, e também tem uma em cada linha e em cada coluna. '
          'Nenhuma encosta na outra, nem na diagonal.\n\nVocê tem 3 lupas: '
          'procurar onde não tem capivara custa uma lupa.':
      'Die Capybaras haben sich in den bunten Blöcken versteckt! Jede Farbe '
      'versteckt genau ein Capybara, und auch in jeder Zeile und jeder '
      'Spalte ist eins. Keins berührt ein anderes, auch nicht '
      'diagonal.\n\nDu hast 3 Lupen: Suchst du, wo kein Capybara ist, '
      'kostet das eine Lupe.',
  'Cor {cor}: só sobrou esta casa. Toque 2 vezes nela!':
      'Farbe {cor}: Nur dieses Feld ist übrig. Tipp 2× darauf!',
  'Linha {n}: só sobrou esta casa. Toque 2 vezes nela!':
      'Zeile {n}: Nur dieses Feld ist übrig. Tipp 2× darauf!',
  'Tem capi aqui! Toque 2 vezes na casa que brilha.':
      'Hier ist ein Capi! Tipp 2× auf das leuchtende Feld.',
  'Isso! Agora toque de novo na mesma casa.':
      'Ja! Tipp noch einmal auf dasselbe Feld.',
  '1 toque: aqui não tem capi': '1× tippen: Hier ist kein Capi',
  'Toque uma vez numa casa para deixar uma folhinha: é o seu sinal de que '
          'ali não tem capivara. Toque de novo para tirar a folhinha. '
          'Arrastando o dedo, você deixa folhinhas em várias casas de uma '
          'vez.\n\nExperimente na casa acima!':
      'Tipp einmal auf ein Feld, um ein Blatt hinzulegen: Dein Zeichen, dass '
      'dort kein Capybara ist. Tipp nochmal, um das Blatt wegzunehmen. Ziehst '
      'du mit dem Finger, legst du Blätter auf mehrere Felder auf '
      'einmal.\n\nProbier’s oben am Feld aus!',
  '2 toques: achei o capi!': 'Doppeltippen: Capi gefunden!',
  'Sabe onde a capivara está? Toque duas vezes rápido na casa e ela '
          'aparece. Cuidado: se não tiver capivara ali, você perde uma '
          'lupa.\n\nExperimente na casa acima!':
      'Weißt du, wo das Capybara ist? Tipp schnell zweimal auf das Feld, und '
      'es taucht auf. Vorsicht: Ist dort keins, verlierst du eine '
      'Lupe.\n\nProbier’s oben am Feld aus!',
  '1 toque': '1× tippen',
  '2 toques': 'Doppeltippen',
  'Achar capi': 'Capy finden',
  'Folhinhas': 'Blätter',
  'Voltar erro': 'Fehler weg',
  'Mostra onde está uma das capivaras que faltam. Nas estrelas, conta como uma dica.': 'Zeigt, wo eines der fehlenden Capybaras steckt. Bei den Sternen zählt das als Tipp.',
  'Deixa folhinhas em várias casas onde não tem capivara. Nas estrelas, conta como uma dica.': 'Legt Blätter auf mehrere Felder ohne Capybara. Bei den Sternen zählt das als Tipp.',
  'Apaga um erro desta partida: a lupa volta e ele não conta nas estrelas.': 'Löscht einen Fehler aus dieser Runde: Die Lupe kommt zurück und er zählt nicht bei den Sternen.',
  'uma capivara achada': 'ein gefundenes Capybara',
  'folhinhas no tabuleiro': 'Blätter auf dem Spielfeld',
  'a sua lupa de volta': 'deine Lupe zurück',
  '{ajuda}, sem limite': '{ajuda}, unbegrenzt',
  '{ajuda}, {n} em estoque': '{ajuda}, {n} übrig',
  'Nenhum erro para apagar. Continue assim!':
      'Kein Fehler zum Löschen. Weiter so!',
  'Erro apagado: a lupa voltou!': 'Fehler gelöscht: Die Lupe ist zurück!',
  'Ver anúncio e usar': 'Werbung ansehen und nutzen',
  'Ganhar e usar': 'Holen und nutzen',
  'Usar agora': 'Jetzt nutzen',
  '1 lupa': '1 Lupe',
  '1 dica': '1 Tipp',
  'Não tem capi aqui!': 'Hier ist kein Capi!',
  'Tudo certo por aqui! Continue assim.': 'Bisher alles richtig! Weiter so.',
  'Acabaram as dicas': 'Keine Tipps mehr',
  'Quer ganhar mais uma dica?': 'Willst du noch einen Tipp?',
  'Ver anúncio para ganhar 1 dica': 'Werbung ansehen für 1 Tipp',
  'Ver anúncio: +1 dica': 'Werbung: +1 Tipp',
  'Ir à loja': 'Zum Shop',
  'Agora não': 'Jetzt nicht',
  'esconde fácil': 'leicht zu finden',
  'bem escondido': 'gut versteckt',
  'escondidíssimo': 'super versteckt',
  'Tempo {t}': 'Zeit {t}',
  'Desfazer': 'Rückgängig',
  'Dica, ilimitadas': 'Tipp, unbegrenzt',
  'Dica, {n} em estoque': 'Tipp, noch {n}',
  'Dica': 'Tipp',
  'Reiniciar': 'Neustart',
  'Marcar automático ligado': 'Auto-Markieren an',
  'Marcar automático desligado': 'Auto-Markieren aus',
  'Automático': 'Auto',
  // Automático do Clube (screens/jogo.dart).
  'Marcar automático, recurso do Clube': 'Auto-Markieren, Club-Funktion',
  'o Automático nesta fase': 'Auto-Markieren für dieses Level',
  'Automático liberado nesta fase!': 'Auto-Markieren für dieses Level frei!',
  'Ver anúncio e liberar o Automático nesta fase':
      'Werbung ansehen und Auto-Markieren für dieses Level freischalten',
  'Liberar o Automático nesta fase':
      'Auto-Markieren für dieses Level freischalten',
  'É do Clube CapiFind. Veja um anúncio para usar nesta fase.': 'Das gehört zum CapiFind-Club. Sieh dir Werbung an, um es in diesem Level zu nutzen.',
  'É do Clube CapiFind.': 'Das gehört zum CapiFind-Club.',
  'Ver anúncio': 'Werbung ansehen',
  'Liberar nesta fase': 'Für dieses Level freischalten',
  'Conhecer o Clube': 'Zum Club',
  'Recomeçar a fase?': 'Level neu starten?',
  'O tabuleiro fica limpo. O tempo, os erros e as lupas continuam como '
          'estão.':
      'Das Spielfeld wird geleert. Zeit, Fehler und Lupen bleiben, wie sie '
      'sind.',
  'Cancelar': 'Abbrechen',
  'Recomeçar': 'Neu starten',
  'Achou todas as capivaras!': 'Du hast alle Capybaras gefunden!',
  'Sem lupas: escolha como continuar.':
      'Keine Lupen mehr: Wie willst du weitermachen?',
  'Uma capivara por linha, coluna e cor, sem encostar.':
      'Ein Capybara pro Zeile, Spalte und Farbe, ohne Berührung.',
  'Capivaras {a} de {b}': 'Capybaras {a} von {b}',
  'Dica: {texto}': 'Tipp: {texto}',
  'Aplicar': 'Anwenden',
  'Fechar dica': 'Tipp schließen',
  'Fechar': 'Schließen',
  'Entendi': 'Verstanden',
  'Entendi!': 'Alles klar!',
  'Continuar (+1 lupa)': 'Weiter (+1 Lupe)',
  'Ver anúncio e continuar (+1 lupa)': 'Werbung ansehen und weiter (+1 Lupe)',
  'Acabaram as lupas!': 'Keine Lupen mehr!',
  'As capivaras continuam escondidas.': 'Die Capybaras sind noch versteckt.',
  'Continuar': 'Weiter',
  'Ver anúncio e continuar': 'Werbung ansehen und weiter',
  '+1 lupa': '+1 Lupe',
  'Recomeçar a fase': 'Level neu starten',
  'lupas {qtd} de {total}': 'Lupen {qtd} von {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'In Zeile {n} ist nur noch ein Feld frei: Dort ist das Capybara.',
  'A cor {cor} só tem uma casa livre: a capivara está aqui.':
      'Die Farbe {cor} hat nur noch ein freies Feld: Hier ist das Capybara.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'In Spalte {n} ist nur noch ein Feld frei: Dort ist das Capybara.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'Säße hier ein Capybara, hätte ein anderer Teil des Rasters keinen '
      'Platz mehr. Also bleibt dieses Feld leer.',
  'Se uma capivara ficasse nesta casa, a linha {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Säße hier ein Capybara, hätte Zeile {n} keinen Platz mehr. Also '
      'bleibt dieses Feld leer.',
  'Se uma capivara ficasse nesta casa, a coluna {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Säße hier ein Capybara, hätte Spalte {n} keinen Platz mehr. Also '
      'bleibt dieses Feld leer.',
  'As casas livres da cor {cor} estão todas na linha {n}. A capivara da linha {n} é dessa cor, então o resto da linha {n} fica vazio.':
      'Die freien Felder der Farbe {cor} liegen alle in Zeile {n}. Das '
      'Capybara von Zeile {n} hat diese Farbe, also bleibt der Rest von '
      'Zeile {n} leer.',
  'As casas livres da cor {cor} estão todas na coluna {n}. A capivara da coluna {n} é dessa cor, então o resto da coluna {n} fica vazio.':
      'Die freien Felder der Farbe {cor} liegen alle in Spalte {n}. Das '
      'Capybara von Spalte {n} hat diese Farbe, also bleibt der Rest von '
      'Spalte {n} leer.',
  'As casas livres da linha {n} são todas da cor {cor}. A capivara da cor {cor} está na linha {n}, então o resto da cor {cor} fica vazio.':
      'Die freien Felder von Zeile {n} haben alle die Farbe {cor}. Das '
      'Capybara der Farbe {cor} ist in Zeile {n}, also bleibt der Rest der '
      'Farbe {cor} leer.',
  'As casas livres da coluna {n} são todas da cor {cor}. A capivara da cor {cor} está na coluna {n}, então o resto da cor {cor} fica vazio.':
      'Die freien Felder von Spalte {n} haben alle die Farbe {cor}. Das '
      'Capybara der Farbe {cor} ist in Spalte {n}, also bleibt der Rest der '
      'Farbe {cor} leer.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas linhas. As duas capivaras dessas linhas são delas: o resto fica vazio.':
      'Die Farben {cor} und {cor2} passen nur in dieselben zwei Zeilen. Die '
      'beiden Capybaras dieser Zeilen gehören ihnen: Der Rest bleibt leer.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas colunas. As duas capivaras dessas colunas são delas: o resto fica vazio.':
      'Die Farben {cor} und {cor2} passen nur in dieselben zwei Spalten. Die '
      'beiden Capybaras dieser Spalten gehören ihnen: Der Rest bleibt leer.',
  'Se uma capivara ficasse nesta casa, a cor {cor} ficaria sem lugar possível. Então esta casa fica vazia.':
      'Säße hier ein Capybara, hätte die Farbe {cor} keinen Platz mehr. Also '
      'bleibt dieses Feld leer.',

  // Nomes das cores do tabuleiro (core/puzzle.dart, nomesDasCores).
  'azul': 'Blau',
  'amarela': 'Gelb',
  'rosa': 'Rosa',
  'verde': 'Grün',
  'lilás': 'Lila',
  'pêssego': 'Pfirsich',
  'verde-água': 'Aquamarin',
  'azul-escura': 'Dunkelblau',
  'bege': 'Beige',
  'magenta': 'Magenta',

  // ---------- Loja (textos/loja.dart) ----------
  // Catálogo (services/loja.dart).
  'Clube CapiFind · mensal': 'CapiFind-Club · monatlich',
  'Clube CapiFind · anual': 'CapiFind-Club · jährlich',
  'Sem anúncios, dicas ilimitadas, marcar automático e todas as fases do dia anteriores.':
      'Keine Werbung, unbegrenzte Tipps, Auto-Markieren und alle '
      'früheren Tagesrätsel.',
  'Sem anúncios': 'Ohne Werbung',
  'Compra única: nunca mais aparece anúncio entre as fases.':
      'Einmalkauf: Nie wieder Werbung zwischen den Leveln.',
  '5 dicas': '5 Tipps',
  'Um empurrãozinho para as fases difíceis.':
      'Ein kleiner Schubs für knifflige Level.',
  '20 dicas': '20 Tipps',
  'Estoque farto de dicas.': 'Ein großer Vorrat an Tipps.',
  'Pacote de ajudas': 'Hilfe-Paket',
  '5 de cada: Achar capi, Folhinhas e Voltar erro.':
      'Je 5: Capy finden, Blätter und Fehler weg.',
  '{preco} por mês': '{preco} pro Monat',
  '{preco} por ano': '{preco} pro Jahr',

  // Loja (screens/loja.dart).
  'Nenhuma compra para restaurar.': 'Keine Käufe zum Wiederherstellen.',
  'Compras restauradas: {n}.': 'Käufe wiederhergestellt: {n}.',
  'Pronto: {produto}!': 'Fertig: {produto}!',
  'Clube CapiFind': 'CapiFind-Club',
  'Sem anúncios · dicas e ajudas ilimitadas · marcar automático · todas as fases do dia anteriores': 'Keine Werbung · unbegrenzte Tipps und Hilfen · Auto-Markieren · alle früheren Tagesrätsel',
  'Você já é do Clube CapiFind': 'Du bist schon im CapiFind-Club',
  'Você já é do clube. Boa procura!':
      'Du bist schon im Club. Viel Spaß beim Suchen!',
  // Começa com texto fixo: o teste de telas acha o botão pelo começo.
  'Assinar {produto}, {preco}': 'Abonnieren: {produto}, {preco}',
  'Plano anual': 'Jahresabo',
  'Plano mensal': 'Monatsabo',
  'Renova automaticamente. Cancele quando quiser.':
      'Verlängert sich automatisch. Jederzeit kündbar.',
  'Dicas e ajudas': 'Tipps und Hilfen',
  '{produto}, já comprado': '{produto}, schon gekauft',
  'Comprar {produto}, {preco}': 'Kaufen: {produto}, {preco}',
  'Comprado': 'Gekauft',
  'Compra simulada — confirmar?': 'Simulierter Kauf – bestätigen?',
  'Nenhum valor será cobrado: isto é só um protótipo.':
      'Es wird nichts berechnet: Das ist nur ein Prototyp.',
  'Cancelar compra': 'Kauf abbrechen',
  'Confirmar compra': 'Kauf bestätigen',
  'Confirmar': 'Bestätigen',

  // Anúncio simulado (services/anuncios.dart).
  'Anúncio (simulado)': 'Werbung (simuliert)',
  'Assista até o fim para ganhar {premio}.':
      'Schau bis zum Ende, um {premio} zu bekommen.',
  'Aqui entraria um anúncio entre as fases.':
      'Hier käme Werbung zwischen den Leveln.',
  'Pronto!': 'Fertig!',
  'Fechar anúncio': 'Werbung schließen',
  // Compras de verdade (screens/loja.dart).
  'Não deu para falar com a loja. Tente de novo mais tarde.':
      'Der Store ist nicht erreichbar. Versuch es später noch mal.',
  'As compras só podem ser feitas no app para Android e iPhone.':
      'Käufe gibt es nur in der App für Android und iPhone.',
  'O valor é cobrado na sua conta Apple ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período, a menos que seja cancelada pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele em Ajustes › seu nome › Assinaturas.':
      'Die Zahlung wird bei Bestätigung über deinen Apple Account '
      'abgerechnet. Das Abo verlängert sich automatisch zum selben Preis und '
      'Zeitraum, wenn es nicht mindestens 24 Stunden vor Ende des aktuellen '
      'Zeitraums gekündigt wird. Verwalten oder kündigen unter Einstellungen '
      '› dein Name › Abonnements.',
  'O valor é cobrado na sua conta do Google Play ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período até você cancelar. Gerencie ou cancele no Google Play › Perfil › Pagamentos e assinaturas › Assinaturas.':
      'Die Zahlung wird bei Bestätigung über dein Google Play-Konto '
      'abgerechnet. Das Abo verlängert sich automatisch zum selben Preis und '
      'Zeitraum, bis du es kündigst. Verwalten oder kündigen unter Google '
      'Play › Profil › Zahlungen und Abos › Abos.',
  'Pagamento pendente: o item chega assim que a loja aprovar.':
      'Zahlung ausstehend: Du bekommst den Artikel, sobald der Store sie '
      'bestätigt.',
  'Não deu para concluir a compra. Tente de novo.':
      'Der Kauf hat nicht geklappt. Versuch es noch mal.',
  'Este item não está disponível agora. Tente mais tarde.':
      'Dieser Artikel ist gerade nicht verfügbar. Versuch es später.',
  'A loja não respondeu. Confira a conexão e tente de novo.':
      'Der Store antwortet nicht. Prüf deine Verbindung und versuch es '
      'noch mal.',
  '{produto}, seu plano atual': '{produto}, dein aktuelles Abo',
  'Ver preço': 'Preis ansehen',
  'Conectando à loja…': 'Verbindung zum Store…',
  'Seu plano atual': 'Dein aktuelles Abo',
  'Gerenciar assinatura': 'Abo verwalten',
  'Aguarde…': 'Moment…',

  // Anúncios de verdade (services/anuncios.dart).
  'Carregando vídeo': 'Video wird geladen',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'Gerade ist kein Video verfügbar. Versuch es gleich noch mal.',
  'Ganhar 1 dica': '1 Tipp holen',

  // Mais jogos (screens/mais_jogos.dart e core/mais_jogos.dart).
  'Mais jogos': 'Mehr Spiele',
  'Siga o Capi': 'Folge Capi',
  'Já conhece nossos outros jogos?': 'Kennst du schon unsere anderen Spiele?',
  'Baixar': 'Installieren',
  'Baixar {jogo}': '{jogo} installieren',
  'Conhecer': 'Ansehen',
  'Conhecer {jogo}': '{jogo} ansehen',
  'Abrir o Instagram do Capi': 'Capis Instagram öffnen',
  'Abrir o TikTok do Capi': 'Capis TikTok öffnen',
  'Encaixe blocos, faça combos e desafie os amigos':
      'Blöcke einpassen, Combos landen und Freunde herausfordern',
  'Uma lagoa nova por dia, igual para todo mundo':
      'Jeden Tag eine neue Lagune, für alle dieselbe',
  '200 fases de desviar. Até qual você chega?':
      '200 Level voller Ausweichmanöver. Wie weit kommst du?',

  // Álbum de capis (screens/album.dart e core/album.dart).
  'Álbum de capis': 'Capy-Album',
  'Álbum completo!': 'Album komplett!',
  '{n} de {total} achadas': '{n} von {total} gefunden',
  'Cada Desafio vencido revela uma capi.':
      'Jede geschaffte Herausforderung zeigt ein Capy.',
  'Capi ainda escondida, {fase}': 'Capy noch versteckt, {fase}',
  'Vença o Desafio da fase {n} para achar esta capi.':
      'Schaff die Herausforderung in Level {n}, um dieses Capy zu finden.',
  'Esconderijo': 'Versteck',
  'Nova no álbum: {capi}': 'Neu im Album: {capi}',
  'Capi da Roça': 'Bauernhof-Capy',
  'Atrás do espantalho': 'Hinter der Vogelscheuche',
  'Capi Chef': 'Koch-Capy',
  'Dentro do panelão de sopa': 'Im großen Suppentopf',
  'Capi de Férias': 'Urlaubs-Capy',
  'No meio das boias da piscina': 'Zwischen den Schwimmringen',
  'Capi da Obra': 'Bau-Capy',
  'Embaixo do carrinho de mão': 'Unter der Schubkarre',
  'Capi Pirata': 'Piraten-Capy',
  'No baú do tesouro': 'In der Schatztruhe',
  'Capi de Inverno': 'Winter-Capy',
  'Atrás do boneco de neve': 'Hinter dem Schneemann',
  'Capi Florida': 'Blumen-Capy',
  'No canteiro de margaridas': 'Im Gänseblümchenbeet',
  'Capi Detetive': 'Detektiv-Capy',
  'Bem atrás de você': 'Direkt hinter dir',
  'Capi Mágica': 'Zauber-Capy',
  'Atrás de uma nuvem de fumaça': 'Hinter einer Rauchwolke',
  'Super Capi': 'Super-Capy',
  'No alto do prédio mais alto': 'Auf dem höchsten Hochhaus',
  'Capi das Nuvens': 'Wolken-Capy',
  'Na nuvem mais fofa do céu': 'Auf der flauschigsten Wolke',
  'Capi Real': 'Königs-Capy',
  'Atrás do trono': 'Hinter dem Thron',
};
