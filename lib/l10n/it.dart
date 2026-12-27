// Traduções em italiano (tu), pela chave em português. Um arquivo só por
// idioma: as seções seguem as de textos/telas.dart, textos/jogo.dart e
// textos/loja.dart.

/// Traduções em italiano, pela chave em português.
const Map<String, String> it = {
  // ---------- Telas (textos/telas.dart) ----------
  // Comuns.
  'Voltar': 'Indietro',
  'Fases': 'Livelli',
  'Loja': 'Negozio',
  'Fase do dia': 'Sfida del giorno',
  '{n} dia seguido': '{n} giorno di fila',
  '{n} dias seguidos': '{n} giorni di fila',
  '{n} estrela': '{n} stella',
  '{n} estrelas': '{n} stelle',
  '{n} dica': '{n} indizio',
  '{n} dicas': '{n} indizi',
  'Dicas ilimitadas': 'Indizi illimitati',
  'Não deu para abrir a página. Tente de novo mais tarde.':
      'Impossibile aprire la pagina. Riprova più tardi.',

  // Dias da semana (l10n/idioma.dart).
  'segunda': 'lunedì',
  'terça': 'martedì',
  'quarta': 'mercoledì',
  'quinta': 'giovedì',
  'sexta': 'venerdì',
  'sábado': 'sabato',
  'domingo': 'domenica',

  // Início (screens/inicio.dart).
  'Encontre o capi': 'Trova il capi',
  'Capivara espiando atrás dos blocos coloridos':
      'Capibara che sbircia da dietro i blocchi colorati',
  'Jogar · Todas as fases concluídas': 'Gioca · Tutti i livelli completati',
  'Jogar · Fase {n}': 'Gioca · Livello {n}',
  'Jogar · Fases': 'Gioca · Livelli',
  'Fase do dia, {n} dia seguido': 'Sfida del giorno, {n} giorno di fila',
  'Fase do dia, {n} dias seguidos': 'Sfida del giorno, {n} giorni di fila',
  'Feita hoje · {n} dia seguido': 'Fatta oggi · {n} giorno di fila',
  'Feita hoje · {n} dias seguidos': 'Fatta oggi · {n} giorni di fila',
  '{n} dia seguido · não perca!': '{n} giorno di fila · non mollare!',
  '{n} dias seguidos · não perca!': '{n} giorni di fila · non mollare!',
  'Uma fase nova todo dia': 'Un livello nuovo ogni giorno',

  // Fases (screens/fases.dart e blocos em servicos.dart).
  '{bloco} · fases {de} a {ate}': '{bloco} · livelli da {de} a {ate}',
  'Fase {fase}, {n} estrela': 'Livello {fase}, {n} stella',
  'Fase {fase}, {n} estrelas': 'Livello {fase}, {n} stelle',
  'Fase {fase}, liberada': 'Livello {fase}, sbloccato',
  'Fase {fase}, bloqueada': 'Livello {fase}, bloccato',
  'Conclua a fase {n} para avançar.':
      'Completa il livello {n} per andare avanti.',
  'Quintal': 'Cortile',
  'Jardim': 'Giardino',
  'Pomar': 'Frutteto',
  'Bosque': 'Boschetto',
  'Labirinto': 'Labirinto',
  'Desafio': 'Sfida',
  'Desafio vencido!': 'Sfida vinta!',
  'Para aquecer': 'Per scaldarsi',
  'Grades até 8×8': 'Griglie fino a 8×8',
  'Grades até 10×10': 'Griglie fino a 10×10',
  'Para quem já é craque': 'Per veri campioni',
  'Grades até 9×9': 'Griglie fino a 9×9',

  // Fase do dia (screens/diaria.dart).
  'Hoje, {dia}': 'Oggi, {dia}',
  '{data} · grade {n}×{n}': '{data} · griglia {n}×{n}',
  'Feita em {tempo}': 'Fatta in {tempo}',
  'Jogar a fase de hoje': 'Gioca la sfida di oggi',
  'Jogar de novo a fase de hoje': 'Rigioca la sfida di oggi',
  'Jogar a de hoje': 'Gioca la sfida',
  'Jogar de novo': 'Rigioca',
  'Últimos 7 dias': 'Ultimi 7 giorni',
  'Clube': 'Club',
  'Fase do dia {data}': 'Sfida del {data}',
  'só para o Clube CapiFind': 'solo per il Club CapiFind',

  // Vitória (screens/vitoria.dart).
  'CapiFind! · Fase do dia {data}': 'CapiFind! · Sfida del {data}',
  '{estrelas} em {tempo}': '{estrelas} in {tempo}',
  '{n} dia seguido achando capivaras!':
      '{n} giorno di fila a trovare capibara!',
  '{n} dias seguidos achando capivaras!':
      '{n} giorni di fila a trovare capibara!',
  'Texto copiado! É só colar onde quiser.':
      'Testo copiato! Incollalo dove vuoi.',
  'Fase do dia concluída!': 'Sfida del giorno completata!',
  'Achou todos!': 'Trovati tutti!',
  'Fase {n} concluída': 'Livello {n} completato',
  'Capivara comemorando': 'Capibara che festeggia',
  'Tempo': 'Tempo',
  'Erros': 'Errori',
  'Dicas usadas': 'Indizi usati',
  'Novo recorde!': 'Nuovo record!',
  'Prêmio: {ajuda}': 'Premio: {ajuda}',
  'Dias seguidos': 'Giorni di fila',
  'Próxima fase': 'Livello successivo',
  'Ver fases': 'Vedi i livelli',
  'Compartilhar': 'Condividi',
  'Início': 'Home',

  // Configurações (screens/configuracoes.dart).
  'Configurações': 'Impostazioni',
  'Como jogar': 'Come si gioca',
  'As capivaras estão escondidas nos blocos coloridos. Cada cor esconde '
          'uma capivara só, e tem também uma em cada linha e em cada coluna.':
      'I capibara si nascondono nei blocchi colorati. Ogni colore nasconde '
      'un solo capibara, e ce n’è anche uno in ogni riga e in ogni colonna.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'I capibara non possono toccarsi, nemmeno in diagonale.',
  'Um toque: aqui não tem capi. A casa ganha uma folhinha; toque de novo '
          'para tirar.':
      'Un tocco: qui niente capi. La casella riceve una fogliolina; tocca di '
      'nuovo per toglierla.',
  'Dois toques rápidos: achei o capi! A capivara aparece na casa.':
      'Doppio tocco veloce: trovato il capi! Il capibara appare nella '
      'casella.',
  'Arraste o dedo para deixar folhinhas em várias casas.':
      'Trascina il dito per mettere foglioline su più caselle.',
  'Com leitor de tela: ativar a casa deixa ou tira a folhinha, e a ação de '
          'toque longo põe a capivara.':
      'Con lo screen reader: attivare una casella mette o toglie la '
      'fogliolina, e l’azione di pressione prolungata mette un capibara.',
  'Você tem 3 lupas: capivara na casa errada não fica, a casa ganha '
          'folhinha e você perde uma lupa. Sem lupas, dá para continuar com '
          'um anúncio ou recomeçar.':
      'Hai 3 lenti: un capibara nella casella sbagliata non resta, la '
      'casella riceve una fogliolina e perdi una lente. Senza lenti puoi '
      'continuare con una pubblicità o ricominciare.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Stelle: 3 senza errori né indizi, 2 con un solo errore o indizio, 1 '
      'con di più.',
  'Fechar como jogar': 'Chiudi Come si gioca',
  'Marcar automático': 'Segna in automatico',
  'Recurso do Clube: grátis até a fase {n}; depois, um anúncio libera em cada fase.': 'Funzione del Club: gratis fino al livello {n}; poi una pubblicità la sblocca a ogni livello.',
  'Ao pôr uma capivara, as casas que ela descarta ganham folhinha.':
      'Quando metti un capibara, le caselle che esclude ricevono una '
      'fogliolina.',
  'Som': 'Suono',
  'Estatísticas de uso': 'Statistiche di utilizzo',
  'Anônimas: ajudam a achar as fases em que as pessoas travam.':
      'Anonime: aiutano a trovare i livelli in cui le persone si bloccano.',
  'Efeitos sonoros do jogo.': 'Effetti sonori del gioco.',
  'Música': 'Musica',
  'Música de fundo do jogo.': 'Musica di sottofondo del gioco.',

  // Tela de carregamento (screens/carregamento.dart).
  'Não deu para carregar o jogo.': 'Impossibile caricare il gioco.',
  'Tentar de novo': 'Riprova',
  'Carregando o jogo': 'Caricamento del gioco',
  'Restaurar compras': 'Ripristina acquisti',
  'Termos de Uso': 'Termini d’uso',
  'Política de Privacidade': 'Informativa sulla privacy',
  'CapiFind! · versão {versao}': 'CapiFind! · versione {versao}',
  'Opções de privacidade': 'Opzioni privacy',
  '{titulo} ligado': '{titulo} attivato',
  '{titulo} desligado': '{titulo} disattivato',
  'Idioma': 'Lingua',
  'Idioma: {nome}': 'Lingua: {nome}',

  // ---------- Partida (textos/jogo.dart) ----------
  'Fase {n}': 'Livello {n}',
  'Cadê as capivaras?': 'Dove sono i capibara?',
  'As capivaras se esconderam nos blocos coloridos! Cada cor esconde uma '
          'capivara só, e também tem uma em cada linha e em cada coluna. '
          'Nenhuma encosta na outra, nem na diagonal.\n\nVocê tem 3 lupas: '
          'procurar onde não tem capivara custa uma lupa.':
      'I capibara si sono nascosti nei blocchi colorati! Ogni colore '
      'nasconde un solo capibara, e ce n’è anche uno in ogni riga e in ogni '
      'colonna. Nessuno tocca un altro, nemmeno in diagonale.\n\nHai 3 '
      'lenti: cercare dove non c’è un capibara costa una lente.',
  'Cor {cor}: só sobrou esta casa. Toque 2 vezes nela!':
      'Colore {cor}: resta solo questa casella. Toccala 2 volte!',
  'Linha {n}: só sobrou esta casa. Toque 2 vezes nela!':
      'Riga {n}: resta solo questa casella. Toccala 2 volte!',
  'Tem capi aqui! Toque 2 vezes na casa que brilha.':
      'Qui c’è un capi! Tocca 2 volte la casella che brilla.',
  'Isso! Agora toque de novo na mesma casa.':
      'Sì! Ora tocca di nuovo la stessa casella.',
  '1 toque: aqui não tem capi': '1 tocco: qui niente capi',
  'Toque uma vez numa casa para deixar uma folhinha: é o seu sinal de que '
          'ali não tem capivara. Toque de novo para tirar a folhinha. '
          'Arrastando o dedo, você deixa folhinhas em várias casas de uma '
          'vez.\n\nExperimente na casa acima!':
      'Tocca una casella una volta per mettere una fogliolina: è il tuo '
      'segnale che lì non c’è un capibara. Tocca di nuovo per toglierla. '
      'Trascinando il dito, metti foglioline su più caselle in una '
      'volta.\n\nProva sulla casella qui sopra!',
  '2 toques: achei o capi!': 'Doppio tocco: trovato il capi!',
  'Sabe onde a capivara está? Toque duas vezes rápido na casa e ela '
          'aparece. Cuidado: se não tiver capivara ali, você perde uma '
          'lupa.\n\nExperimente na casa acima!':
      'Sai dov’è il capibara? Tocca due volte veloce la casella e appare. '
      'Attenzione: se lì non c’è un capibara, perdi una lente.\n\nProva '
      'sulla casella qui sopra!',
  '1 toque': '1 tocco',
  '2 toques': 'Doppio tocco',
  'Achar capi': 'Trova capi',
  'Folhinhas': 'Foglioline',
  'Voltar erro': 'Togli errore',
  'Mostra onde está uma das capivaras que faltam. Nas estrelas, conta como uma dica.': 'Mostra dov’è uno dei capibara che mancano. Per le stelle vale come un indizio.',
  'Deixa folhinhas em várias casas onde não tem capivara. Nas estrelas, conta como uma dica.': 'Lascia foglioline su varie caselle senza capibara. Per le stelle vale come un indizio.',
  'Apaga um erro desta partida: a lupa volta e ele não conta nas estrelas.': 'Cancella un errore di questa partita: la lente torna e l’errore non conta per le stelle.',
  'uma capivara achada': 'un capibara trovato',
  'folhinhas no tabuleiro': 'foglioline sulla griglia',
  'a sua lupa de volta': 'la tua lente',
  '{ajuda}, sem limite': '{ajuda}, senza limiti',
  '{ajuda}, {n} em estoque': '{ajuda}, {n} disponibili',
  'Nenhum erro para apagar. Continue assim!':
      'Nessun errore da cancellare. Continua così!',
  'Erro apagado: a lupa voltou!': 'Errore cancellato: la lente è tornata!',
  'Ver anúncio e usar': 'Guarda la pubblicità e usa',
  'Ganhar e usar': 'Ottieni e usa',
  'Usar agora': 'Usa ora',
  '1 lupa': '1 lente',
  '1 dica': '1 indizio',
  'Não tem capi aqui!': 'Qui niente capi!',
  'Tudo certo por aqui! Continue assim.': 'Tutto a posto! Continua così.',
  'Acabaram as dicas': 'Indizi finiti',
  'Quer ganhar mais uma dica?': 'Vuoi un altro indizio?',
  'Ver anúncio para ganhar 1 dica': 'Guarda una pubblicità per 1 indizio',
  'Ver anúncio: +1 dica': 'Pubblicità: +1 indizio',
  'Ir à loja': 'Vai al negozio',
  'Agora não': 'Non ora',
  'esconde fácil': 'facile da trovare',
  'bem escondido': 'ben nascosto',
  'escondidíssimo': 'nascostissimo',
  'Tempo {t}': 'Tempo {t}',
  'Desfazer': 'Annulla',
  'Dica, ilimitadas': 'Indizio, illimitati',
  'Dica, {n} em estoque': 'Indizio, ne restano {n}',
  'Dica': 'Indizio',
  'Reiniciar': 'Ricomincia',
  'Marcar automático ligado': 'Segna in automatico attivato',
  'Marcar automático desligado': 'Segna in automatico disattivato',
  'Automático': 'Auto',
  // Automático do Clube (screens/jogo.dart).
  'Marcar automático, recurso do Clube':
      'Segna in automatico, funzione del Club',
  'o Automático nesta fase': 'il segna in automatico per questo livello',
  'Automático liberado nesta fase!':
      'Segna in automatico sbloccato per questo livello!',
  'Ver anúncio e liberar o Automático nesta fase': 'Guarda una pubblicità per sbloccare il segna in automatico in questo livello',
  'Liberar o Automático nesta fase':
      'Sblocca il segna in automatico in questo livello',
  'É do Clube CapiFind. Veja um anúncio para usar nesta fase.': 'È una funzione del Club CapiFind. Guarda una pubblicità per usarla in questo livello.',
  'É do Clube CapiFind.': 'È una funzione del Club CapiFind.',
  'Ver anúncio': 'Guarda la pubblicità',
  'Liberar nesta fase': 'Sblocca in questo livello',
  'Conhecer o Clube': 'Scopri il Club',
  'Recomeçar a fase?': 'Ricominciare il livello?',
  'O tabuleiro fica limpo. O tempo, os erros e as lupas continuam como '
          'estão.':
      'La griglia si svuota. Tempo, errori e lenti restano come sono.',
  'Cancelar': 'Annulla',
  'Recomeçar': 'Ricomincia',
  'Achou todas as capivaras!': 'Hai trovato tutti i capibara!',
  'Sem lupas: escolha como continuar.': 'Niente lenti: scegli come continuare.',
  'Uma capivara por linha, coluna e cor, sem encostar.':
      'Un capibara per riga, colonna e colore, senza toccarsi.',
  'Capivaras {a} de {b}': 'Capibara {a} di {b}',
  'Dica: {texto}': 'Indizio: {texto}',
  'Aplicar': 'Applica',
  'Fechar dica': 'Chiudi indizio',
  'Fechar': 'Chiudi',
  'Entendi': 'Capito',
  'Entendi!': 'Capito!',
  'Continuar (+1 lupa)': 'Continua (+1 lente)',
  'Ver anúncio e continuar (+1 lupa)':
      'Guarda una pubblicità e continua (+1 lente)',
  'Acabaram as lupas!': 'Lenti finite!',
  'As capivaras continuam escondidas.': 'I capibara sono ancora nascosti.',
  'Continuar': 'Continua',
  'Ver anúncio e continuar': 'Guarda la pubblicità e continua',
  '+1 lupa': '+1 lente',
  'Recomeçar a fase': 'Ricomincia il livello',
  'lupas {qtd} de {total}': 'lenti {qtd} di {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'Nella riga {n} è rimasta una sola casella libera: il capibara è lì.',
  'A cor {cor} só tem uma casa livre: a capivara está aqui.':
      'Il colore {cor} ha una sola casella libera: il capibara è qui.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'Nella colonna {n} è rimasta una sola casella libera: il capibara è '
      'lì.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'Se un capibara fosse in questa casella, un’altra parte della griglia '
      'resterebbe senza posto. Quindi questa casella resta vuota.',
  'Se uma capivara ficasse nesta casa, a linha {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Se un capibara fosse in questa casella, la riga {n} resterebbe senza '
      'posto. Quindi questa casella resta vuota.',
  'Se uma capivara ficasse nesta casa, a coluna {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Se un capibara fosse in questa casella, la colonna {n} resterebbe '
      'senza posto. Quindi questa casella resta vuota.',
  'As casas livres da cor {cor} estão todas na linha {n}. A capivara da linha {n} é dessa cor, então o resto da linha {n} fica vazio.':
      'Le caselle libere del colore {cor} sono tutte nella riga {n}. Il '
      'capibara della riga {n} è di questo colore, quindi il resto della '
      'riga {n} resta vuoto.',
  'As casas livres da cor {cor} estão todas na coluna {n}. A capivara da coluna {n} é dessa cor, então o resto da coluna {n} fica vazio.':
      'Le caselle libere del colore {cor} sono tutte nella colonna {n}. Il '
      'capibara della colonna {n} è di questo colore, quindi il resto della '
      'colonna {n} resta vuoto.',
  'As casas livres da linha {n} são todas da cor {cor}. A capivara da cor {cor} está na linha {n}, então o resto da cor {cor} fica vazio.':
      'Le caselle libere della riga {n} sono tutte del colore {cor}. Il '
      'capibara del colore {cor} è nella riga {n}, quindi il resto del '
      'colore {cor} resta vuoto.',
  'As casas livres da coluna {n} são todas da cor {cor}. A capivara da cor {cor} está na coluna {n}, então o resto da cor {cor} fica vazio.':
      'Le caselle libere della colonna {n} sono tutte del colore {cor}. Il '
      'capibara del colore {cor} è nella colonna {n}, quindi il resto del '
      'colore {cor} resta vuoto.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas linhas. As duas capivaras dessas linhas são delas: o resto fica vazio.':
      'I colori {cor} e {cor2} stanno solo nelle stesse due righe. I due '
      'capibara di quelle righe sono loro: il resto è vuoto.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas colunas. As duas capivaras dessas colunas são delas: o resto fica vazio.':
      'I colori {cor} e {cor2} stanno solo nelle stesse due colonne. I due '
      'capibara di quelle colonne sono loro: il resto è vuoto.',
  'Se uma capivara ficasse nesta casa, a cor {cor} ficaria sem lugar possível. Então esta casa fica vazia.':
      'Se un capibara fosse in questa casella, il colore {cor} resterebbe '
      'senza posto. Quindi questa casella resta vuota.',

  // Nomes das cores do tabuleiro (core/puzzle.dart, nomesDasCores).
  'azul': 'blu',
  'amarela': 'giallo',
  'rosa': 'rosa',
  'verde': 'verde',
  'lilás': 'lilla',
  'pêssego': 'pesca',
  'verde-água': 'acquamarina',
  'azul-escura': 'blu scuro',
  'bege': 'beige',
  'magenta': 'magenta',

  // ---------- Loja (textos/loja.dart) ----------
  // Catálogo (services/loja.dart).
  'Clube CapiFind · mensal': 'Club CapiFind · mensile',
  'Clube CapiFind · anual': 'Club CapiFind · annuale',
  'Sem anúncios, dicas ilimitadas, marcar automático e todas as fases do dia anteriores.':
      'Niente pubblicità, indizi illimitati, segna in automatico e tutte '
      'le sfide del giorno passate.',
  'Sem anúncios': 'Senza pubblicità',
  'Compra única: nunca mais aparece anúncio entre as fases.':
      'Acquisto unico: mai più pubblicità tra un livello e l’altro.',
  '5 dicas': '5 indizi',
  'Um empurrãozinho para as fases difíceis.':
      'Una spintarella per i livelli difficili.',
  '20 dicas': '20 indizi',
  'Estoque farto de dicas.': 'Una bella scorta di indizi.',
  'Pacote de ajudas': 'Pacchetto di aiuti',
  '5 de cada: Achar capi, Folhinhas e Voltar erro.':
      '5 di ognuno: Trova capi, Foglioline e Togli errore.',
  '{preco} por mês': '{preco} al mese',
  '{preco} por ano': '{preco} all’anno',

  // Loja (screens/loja.dart).
  'Nenhuma compra para restaurar.': 'Nessun acquisto da ripristinare.',
  'Compras restauradas: {n}.': 'Acquisti ripristinati: {n}.',
  'Pronto: {produto}!': 'Fatto: {produto}!',
  'Clube CapiFind': 'Club CapiFind',
  'Sem anúncios · dicas e ajudas ilimitadas · marcar automático · todas as fases do dia anteriores': 'Niente pubblicità · indizi e aiuti illimitati · segna in automatico · tutte le sfide del giorno passate',
  'Você já é do Clube CapiFind': 'Fai già parte del Club CapiFind',
  'Você já é do clube. Boa procura!': 'Fai già parte del club. Buona caccia!',
  'Assinar {produto}, {preco}': 'Abbonati a {produto}, {preco}',
  'Plano anual': 'Piano annuale',
  'Plano mensal': 'Piano mensile',
  'Renova automaticamente. Cancele quando quiser.':
      'Si rinnova automaticamente. Annulla quando vuoi.',
  'Dicas e ajudas': 'Indizi e aiuti',
  '{produto}, já comprado': '{produto}, già acquistato',
  'Comprar {produto}, {preco}': 'Acquista {produto}, {preco}',
  'Comprado': 'Acquistato',
  'Compra simulada — confirmar?': 'Acquisto simulato — confermi?',
  'Nenhum valor será cobrado: isto é só um protótipo.':
      'Non ti verrà addebitato nulla: è solo un prototipo.',
  'Cancelar compra': 'Annulla acquisto',
  'Confirmar compra': 'Conferma acquisto',
  'Confirmar': 'Conferma',

  // Anúncio simulado (services/anuncios.dart).
  'Anúncio (simulado)': 'Pubblicità (simulata)',
  'Assista até o fim para ganhar {premio}.':
      'Guarda fino alla fine per ottenere {premio}.',
  'Aqui entraria um anúncio entre as fases.':
      'Qui ci sarebbe una pubblicità tra un livello e l’altro.',
  'Pronto!': 'Fatto!',
  'Fechar anúncio': 'Chiudi pubblicità',
  // Compras de verdade (screens/loja.dart).
  'Não deu para falar com a loja. Tente de novo mais tarde.':
      'Impossibile contattare lo store. Riprova più tardi.',
  'As compras só podem ser feitas no app para Android e iPhone.':
      'Gli acquisti si fanno solo nell’app per Android e iPhone.',
  'O valor é cobrado na sua conta Apple ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período, a menos que seja cancelada pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele em Ajustes › seu nome › Assinaturas.':
      'L’importo viene addebitato sul tuo Account Apple alla conferma. '
      'L’abbonamento si rinnova automaticamente allo stesso prezzo e per lo '
      'stesso periodo, a meno che non venga annullato almeno 24 ore prima '
      'della fine del periodo in corso. Gestiscilo o annullalo in '
      'Impostazioni › il tuo nome › Abbonamenti.',
  'O valor é cobrado na sua conta do Google Play ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período até você cancelar. Gerencie ou cancele no Google Play › Perfil › Pagamentos e assinaturas › Assinaturas.':
      'L’importo viene addebitato sul tuo account Google Play alla '
      'conferma. L’abbonamento si rinnova automaticamente allo stesso prezzo '
      'e per lo stesso periodo finché non lo annulli. Gestiscilo o '
      'annullalo in Google Play › Profilo › Pagamenti e abbonamenti › '
      'Abbonamenti.',
  'Pagamento pendente: o item chega assim que a loja aprovar.':
      'Pagamento in sospeso: riceverai l’articolo appena lo store lo '
      'approva.',
  'Não deu para concluir a compra. Tente de novo.':
      'Non è stato possibile completare l’acquisto. Riprova.',
  'Este item não está disponível agora. Tente mais tarde.':
      'Questo articolo ora non è disponibile. Riprova più tardi.',
  'A loja não respondeu. Confira a conexão e tente de novo.':
      'Lo store non ha risposto. Controlla la connessione e riprova.',
  '{produto}, seu plano atual': '{produto}, il tuo piano attuale',
  'Ver preço': 'Vedi prezzo',
  'Conectando à loja…': 'Connessione allo store…',
  'Seu plano atual': 'Il tuo piano attuale',
  'Gerenciar assinatura': 'Gestisci abbonamento',
  'Aguarde…': 'Attendi…',

  // Anúncios de verdade (services/anuncios.dart).
  'Carregando vídeo': 'Caricamento video',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'Nessun video disponibile ora. Riprova tra poco.',
  'Ganhar 1 dica': 'Ottieni 1 indizio',

  // Mais jogos (screens/mais_jogos.dart e core/mais_jogos.dart).
  'Mais jogos': 'Altri giochi',
  'Siga o Capi': 'Segui Capi',
  'Já conhece nossos outros jogos?': 'Conosci già i nostri altri giochi?',
  'Baixar': 'Scarica',
  'Baixar {jogo}': 'Scarica {jogo}',
  'Conhecer': 'Scopri',
  'Conhecer {jogo}': 'Scopri {jogo}',
  'Abrir o Instagram do Capi': 'Apri l’Instagram di Capi',
  'Abrir o TikTok do Capi': 'Apri il TikTok di Capi',
  'Encaixe blocos, faça combos e desafie os amigos':
      'Incastra i blocchi, fai combo e sfida i tuoi amici',
  'Uma lagoa nova por dia, igual para todo mundo':
      'Una laguna nuova ogni giorno, uguale per tutti',
  '200 fases de desviar. Até qual você chega?':
      '200 livelli da schivare. Fin dove arrivi?',

  // Álbum de capis (screens/album.dart e core/album.dart).
  'Álbum de capis': 'Album di capi',
  'Álbum completo!': 'Album completo!',
  '{n} de {total} achadas': '{n} di {total} trovate',
  'Cada Desafio vencido revela uma capi.': 'Ogni Sfida vinta rivela una capi.',
  'Capi ainda escondida, {fase}': 'Capi ancora nascosta, {fase}',
  'Vença o Desafio da fase {n} para achar esta capi.':
      'Vinci la Sfida del livello {n} per trovare questa capi.',
  'Esconderijo': 'Nascondiglio',
  'Nova no álbum: {capi}': 'Nuova nell’album: {capi}',
  'Capi da Roça': 'Capi di Campagna',
  'Atrás do espantalho': 'Dietro lo spaventapasseri',
  'Capi Chef': 'Capi Chef',
  'Dentro do panelão de sopa': 'Dentro il pentolone',
  'Capi de Férias': 'Capi in Vacanza',
  'No meio das boias da piscina': 'Tra i salvagenti della piscina',
  'Capi da Obra': 'Capi in Cantiere',
  'Embaixo do carrinho de mão': 'Sotto la carriola',
  'Capi Pirata': 'Capi Pirata',
  'No baú do tesouro': 'Nel baule del tesoro',
  'Capi de Inverno': 'Capi d’Inverno',
  'Atrás do boneco de neve': 'Dietro il pupazzo di neve',
  'Capi Florida': 'Capi Fiorita',
  'No canteiro de margaridas': 'Tra le margherite',
  'Capi Detetive': 'Capi Detective',
  'Bem atrás de você': 'Proprio dietro di te',
  'Capi Mágica': 'Capi Magica',
  'Atrás de uma nuvem de fumaça': 'Dietro una nuvola di fumo',
  'Super Capi': 'Super Capi',
  'No alto do prédio mais alto': 'In cima al palazzo più alto',
  'Capi das Nuvens': 'Capi delle Nuvole',
  'Na nuvem mais fofa do céu': 'Sulla nuvola più soffice',
  'Capi Real': 'Capi Reale',
  'Atrás do trono': 'Dietro il trono',
};
