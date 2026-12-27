// Traduções em francês (tutoiement), pela chave em português. Um arquivo
// só por idioma: as seções seguem as de textos/telas.dart, textos/jogo.dart
// e textos/loja.dart. Antes de ! ? : ; vai um espaço comum, não o
// inseparável: a fonte dos títulos (Lilita One) não tem esse caractere.

/// Traduções em francês, pela chave em português.
const Map<String, String> fr = {
  // ---------- Telas (textos/telas.dart) ----------
  // Comuns.
  'Voltar': 'Retour',
  'Fases': 'Niveaux',
  'Loja': 'Boutique',
  'Fase do dia': 'Défi du jour',
  '{n} dia seguido': '{n} jour d’affilée',
  '{n} dias seguidos': '{n} jours d’affilée',
  '{n} estrela': '{n} étoile',
  '{n} estrelas': '{n} étoiles',
  '{n} dica': '{n} indice',
  '{n} dicas': '{n} indices',
  'Dicas ilimitadas': 'Indices illimités',
  'Não deu para abrir a página. Tente de novo mais tarde.':
      'Impossible d’ouvrir la page. Réessaie plus tard.',

  // Dias da semana (l10n/idioma.dart).
  'segunda': 'lundi',
  'terça': 'mardi',
  'quarta': 'mercredi',
  'quinta': 'jeudi',
  'sexta': 'vendredi',
  'sábado': 'samedi',
  'domingo': 'dimanche',

  // Início (screens/inicio.dart).
  'Encontre o capi': 'Trouve le capi',
  'Capivara espiando atrás dos blocos coloridos':
      'Capybara qui regarde derrière les blocs colorés',
  'Jogar · Todas as fases concluídas': 'Jouer · Tous les niveaux terminés',
  'Jogar · Fase {n}': 'Jouer · Niveau {n}',
  'Jogar · Fases': 'Jouer · Niveaux',
  'Fase do dia, {n} dia seguido': 'Défi du jour, {n} jour d’affilée',
  'Fase do dia, {n} dias seguidos': 'Défi du jour, {n} jours d’affilée',
  'Feita hoje · {n} dia seguido': 'Fait aujourd’hui · {n} jour d’affilée',
  'Feita hoje · {n} dias seguidos': 'Fait aujourd’hui · {n} jours d’affilée',
  '{n} dia seguido · não perca!': '{n} jour d’affilée · continue !',
  '{n} dias seguidos · não perca!': '{n} jours d’affilée · continue !',
  'Uma fase nova todo dia': 'Un nouveau niveau chaque jour',

  // Fases (screens/fases.dart e blocos em servicos.dart).
  '{bloco} · fases {de} a {ate}': '{bloco} · niveaux {de} à {ate}',
  'Fase {fase}, {n} estrela': 'Niveau {fase}, {n} étoile',
  'Fase {fase}, {n} estrelas': 'Niveau {fase}, {n} étoiles',
  'Fase {fase}, liberada': 'Niveau {fase}, débloqué',
  'Fase {fase}, bloqueada': 'Niveau {fase}, verrouillé',
  'Conclua a fase {n} para avançar.': 'Termine le niveau {n} pour avancer.',
  'Quintal': 'Cour',
  'Jardim': 'Jardin',
  'Pomar': 'Verger',
  'Bosque': 'Bois',
  'Labirinto': 'Labyrinthe',
  'Desafio': 'Défi',
  'Desafio vencido!': 'Défi relevé !',
  'Para aquecer': 'Pour s’échauffer',
  'Grades até 8×8': 'Grilles jusqu’à 8×8',
  'Grades até 10×10': 'Grilles jusqu’à 10×10',
  'Para quem já é craque': 'Pour les vrais as',
  'Grades até 9×9': 'Grilles jusqu’à 9×9',

  // Fase do dia (screens/diaria.dart).
  'Hoje, {dia}': 'Aujourd’hui, {dia}',
  '{data} · grade {n}×{n}': '{data} · grille {n}×{n}',
  'Feita em {tempo}': 'Fait en {tempo}',
  'Jogar a fase de hoje': 'Jouer le défi du jour',
  'Jogar de novo a fase de hoje': 'Rejouer le défi du jour',
  'Jogar a de hoje': 'Jouer le défi',
  'Jogar de novo': 'Rejouer',
  'Últimos 7 dias': '7 derniers jours',
  'Clube': 'Club',
  'Fase do dia {data}': 'Défi du {data}',
  'só para o Clube CapiFind': 'réservé au Club CapiFind',

  // Vitória (screens/vitoria.dart).
  'CapiFind! · Fase do dia {data}': 'CapiFind! · Défi du {data}',
  '{estrelas} em {tempo}': '{estrelas} en {tempo}',
  '{n} dia seguido achando capivaras!':
      '{n} jour d’affilée à trouver des capybaras !',
  '{n} dias seguidos achando capivaras!':
      '{n} jours d’affilée à trouver des capybaras !',
  'Texto copiado! É só colar onde quiser.':
      'Texte copié ! Colle-le où tu veux.',
  'Fase do dia concluída!': 'Défi du jour réussi !',
  'Achou todos!': 'Tous trouvés !',
  'Fase {n} concluída': 'Niveau {n} terminé',
  'Capivara comemorando': 'Capybara qui fait la fête',
  'Tempo': 'Temps',
  'Erros': 'Erreurs',
  'Dicas usadas': 'Indices utilisés',
  'Novo recorde!': 'Nouveau record !',
  'Prêmio: {ajuda}': 'Récompense : {ajuda}',
  'Dias seguidos': 'Jours d’affilée',
  'Próxima fase': 'Niveau suivant',
  'Ver fases': 'Voir les niveaux',
  'Compartilhar': 'Partager',
  'Início': 'Accueil',

  // Configurações (screens/configuracoes.dart).
  'Configurações': 'Réglages',
  'Como jogar': 'Comment jouer',
  'As capivaras estão escondidas nos blocos coloridos. Cada cor esconde '
          'uma capivara só, e tem também uma em cada linha e em cada coluna.':
      'Les capybaras se cachent dans les blocs colorés. Chaque couleur cache '
      'un seul capybara, et il y en a aussi un par ligne et par colonne.',
  'Capivaras não podem encostar uma na outra, nem na diagonal.':
      'Les capybaras ne se touchent jamais, même en diagonale.',
  'Um toque: aqui não tem capi. A casa ganha uma folhinha; toque de novo '
          'para tirar.':
      'Un appui : pas de capi ici. La case reçoit une feuille ; appuie '
      'encore pour l’enlever.',
  'Dois toques rápidos: achei o capi! A capivara aparece na casa.':
      'Double appui rapide : capi trouvé ! Le capybara apparaît sur la case.',
  'Arraste o dedo para deixar folhinhas em várias casas.':
      'Fais glisser ton doigt pour poser des feuilles sur plusieurs cases.',
  'Com leitor de tela: ativar a casa deixa ou tira a folhinha, e a ação de '
          'toque longo põe a capivara.':
      'Avec un lecteur d’écran : activer une case pose ou enlève une '
      'feuille, et l’action d’appui long place un capybara.',
  'Você tem 3 lupas: capivara na casa errada não fica, a casa ganha '
          'folhinha e você perde uma lupa. Sem lupas, dá para continuar com '
          'um anúncio ou recomeçar.':
      'Tu as 3 loupes : un capybara sur la mauvaise case ne reste pas, la '
      'case reçoit une feuille et tu perds une loupe. Sans loupes, tu peux '
      'continuer avec une pub ou recommencer.',
  'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais '
          'que isso.':
      'Étoiles : 3 sans erreur ni indice, 2 avec une seule erreur ou un seul '
      'indice, 1 au-delà.',
  'Fechar como jogar': 'Fermer Comment jouer',
  'Marcar automático': 'Marquage auto',
  'Recurso do Clube: grátis até a fase {n}; depois, um anúncio libera em cada fase.': 'Réservé au Club : gratuit jusqu’au niveau {n} ; ensuite, une pub le débloque à chaque niveau.',
  'Ao pôr uma capivara, as casas que ela descarta ganham folhinha.':
      'Quand tu poses un capybara, les cases qu’il exclut reçoivent une '
      'feuille.',
  'Som': 'Son',
  'Estatísticas de uso': 'Statistiques d’utilisation',
  'Anônimas: ajudam a achar as fases em que as pessoas travam.':
      'Anonymes : elles aident à repérer les niveaux où les gens bloquent.',
  'Efeitos sonoros do jogo.': 'Effets sonores du jeu.',
  'Música': 'Musique',
  'Música de fundo do jogo.': 'Musique de fond du jeu.',

  // Tela de carregamento (screens/carregamento.dart).
  'Não deu para carregar o jogo.': 'Impossible de charger le jeu.',
  'Tentar de novo': 'Réessayer',
  'Carregando o jogo': 'Chargement du jeu',
  'Restaurar compras': 'Restaurer les achats',
  'Termos de Uso': 'Conditions d’utilisation',
  'Política de Privacidade': 'Politique de confidentialité',
  'CapiFind! · versão {versao}': 'CapiFind! · version {versao}',
  'Opções de privacidade': 'Options de confidentialité',
  '{titulo} ligado': '{titulo} activé',
  '{titulo} desligado': '{titulo} désactivé',
  'Idioma': 'Langue',
  'Idioma: {nome}': 'Langue : {nome}',

  // ---------- Partida (textos/jogo.dart) ----------
  'Fase {n}': 'Niveau {n}',
  'Cadê as capivaras?': 'Où sont les capybaras ?',
  'As capivaras se esconderam nos blocos coloridos! Cada cor esconde uma '
          'capivara só, e também tem uma em cada linha e em cada coluna. '
          'Nenhuma encosta na outra, nem na diagonal.\n\nVocê tem 3 lupas: '
          'procurar onde não tem capivara custa uma lupa.':
      'Les capybaras se sont cachés dans les blocs colorés ! Chaque couleur '
      'cache un seul capybara, et il y en a aussi un dans chaque ligne et '
      'chaque colonne. Aucun ne touche un autre, même en diagonale.\n\nTu '
      'as 3 loupes : chercher là où il n’y a pas de capybara coûte une loupe.',
  'Cor {cor}: só sobrou esta casa. Toque 2 vezes nela!':
      'Couleur {cor} : il ne reste que cette case. Appuie 2 fois dessus !',
  'Linha {n}: só sobrou esta casa. Toque 2 vezes nela!':
      'Ligne {n} : il ne reste que cette case. Appuie 2 fois dessus !',
  'Tem capi aqui! Toque 2 vezes na casa que brilha.':
      'Un capi est ici ! Appuie 2 fois sur la case qui brille.',
  'Isso! Agora toque de novo na mesma casa.':
      'Oui ! Appuie encore sur la même case.',
  '1 toque: aqui não tem capi': '1 appui : pas de capi ici',
  'Toque uma vez numa casa para deixar uma folhinha: é o seu sinal de que '
          'ali não tem capivara. Toque de novo para tirar a folhinha. '
          'Arrastando o dedo, você deixa folhinhas em várias casas de uma '
          'vez.\n\nExperimente na casa acima!':
      'Appuie une fois sur une case pour y poser une feuille : c’est ton '
      'signe qu’il n’y a pas de capybara. Appuie encore pour l’enlever. En '
      'faisant glisser ton doigt, tu poses des feuilles sur plusieurs cases '
      'd’un coup.\n\nEssaie sur la case ci-dessus !',
  '2 toques: achei o capi!': 'Double appui : capi trouvé !',
  'Sabe onde a capivara está? Toque duas vezes rápido na casa e ela '
          'aparece. Cuidado: se não tiver capivara ali, você perde uma '
          'lupa.\n\nExperimente na casa acima!':
      'Tu sais où est le capybara ? Appuie deux fois vite sur la case et il '
      'apparaît. Attention : s’il n’y a pas de capybara, tu perds une '
      'loupe.\n\nEssaie sur la case ci-dessus !',
  '1 toque': '1 appui',
  '2 toques': 'Double appui',
  'Achar capi': 'Trouver',
  'Folhinhas': 'Feuilles',
  'Voltar erro': 'Effacer',
  'Mostra onde está uma das capivaras que faltam. Nas estrelas, conta como uma dica.': 'Montre où se cache un des capybaras restants. Pour les étoiles, cela compte comme un indice.',
  'Deixa folhinhas em várias casas onde não tem capivara. Nas estrelas, conta como uma dica.': 'Pose des feuilles sur plusieurs cases sans capybara. Pour les étoiles, cela compte comme un indice.',
  'Apaga um erro desta partida: a lupa volta e ele não conta nas estrelas.': 'Efface une erreur de cette partie : la loupe revient et l’erreur ne compte pas pour les étoiles.',
  'uma capivara achada': 'un capybara trouvé',
  'folhinhas no tabuleiro': 'des feuilles sur la grille',
  'a sua lupa de volta': 'ta loupe',
  '{ajuda}, sem limite': '{ajuda}, illimité',
  '{ajuda}, {n} em estoque': '{ajuda}, {n} en stock',
  'Nenhum erro para apagar. Continue assim!':
      'Aucune erreur à effacer. Continue comme ça !',
  'Erro apagado: a lupa voltou!': 'Erreur effacée : la loupe est revenue !',
  'Ver anúncio e usar': 'Voir la pub et utiliser',
  'Ganhar e usar': 'Obtenir et utiliser',
  'Usar agora': 'Utiliser',
  '1 lupa': '1 loupe',
  '1 dica': '1 indice',
  'Não tem capi aqui!': 'Pas de capi ici !',
  'Tudo certo por aqui! Continue assim.': 'Tout va bien ! Continue comme ça.',
  'Acabaram as dicas': 'Plus d’indices',
  'Quer ganhar mais uma dica?': 'Tu veux un indice de plus ?',
  'Ver anúncio para ganhar 1 dica': 'Regarder une pub pour 1 indice',
  'Ver anúncio: +1 dica': 'Voir une pub : +1 indice',
  'Ir à loja': 'Aller à la boutique',
  'Agora não': 'Pas maintenant',
  'esconde fácil': 'facile à trouver',
  'bem escondido': 'bien caché',
  'escondidíssimo': 'super caché',
  'Tempo {t}': 'Temps {t}',
  'Desfazer': 'Défaire',
  'Dica, ilimitadas': 'Indice, illimités',
  'Dica, {n} em estoque': 'Indice, il en reste {n}',
  'Dica': 'Indice',
  'Reiniciar': 'Rejouer',
  'Marcar automático ligado': 'Marquage auto activé',
  'Marcar automático desligado': 'Marquage auto désactivé',
  'Automático': 'Auto',
  // Automático do Clube (screens/jogo.dart).
  'Marcar automático, recurso do Clube': 'Marquage auto, réservé au Club',
  'o Automático nesta fase': 'le marquage auto pour ce niveau',
  'Automático liberado nesta fase!': 'Marquage auto débloqué pour ce niveau !',
  'Ver anúncio e liberar o Automático nesta fase':
      'Voir une pub pour débloquer le marquage auto sur ce niveau',
  'Liberar o Automático nesta fase': 'Débloquer le marquage auto sur ce niveau',
  'É do Clube CapiFind. Veja um anúncio para usar nesta fase.': 'C’est réservé au Club CapiFind. Regarde une pub pour l’utiliser sur ce niveau.',
  'É do Clube CapiFind.': 'C’est réservé au Club CapiFind.',
  'Ver anúncio': 'Voir une pub',
  'Liberar nesta fase': 'Débloquer pour ce niveau',
  'Conhecer o Clube': 'Découvrir le Club',
  'Recomeçar a fase?': 'Recommencer le niveau ?',
  'O tabuleiro fica limpo. O tempo, os erros e as lupas continuam como '
          'estão.':
      'La grille est vidée. Le temps, les erreurs et les loupes ne changent '
      'pas.',
  'Cancelar': 'Annuler',
  'Recomeçar': 'Recommencer',
  'Achou todas as capivaras!': 'Tu as trouvé tous les capybaras !',
  'Sem lupas: escolha como continuar.':
      'Plus de loupes : choisis comment continuer.',
  'Uma capivara por linha, coluna e cor, sem encostar.':
      'Un capybara par ligne, colonne et couleur, sans se toucher.',
  'Capivaras {a} de {b}': 'Capybaras {a} sur {b}',
  'Dica: {texto}': 'Indice : {texto}',
  'Aplicar': 'Appliquer',
  'Fechar dica': 'Fermer l’indice',
  'Fechar': 'Fermer',
  'Entendi': 'Compris',
  'Entendi!': 'Compris !',
  'Continuar (+1 lupa)': 'Continuer (+1 loupe)',
  'Ver anúncio e continuar (+1 lupa)': 'Voir une pub et continuer (+1 loupe)',
  'Acabaram as lupas!': 'Plus de loupes !',
  'As capivaras continuam escondidas.': 'Les capybaras sont toujours cachés.',
  'Continuar': 'Continuer',
  'Ver anúncio e continuar': 'Voir une pub et continuer',
  '+1 lupa': '+1 loupe',
  'Recomeçar a fase': 'Recommencer le niveau',
  'lupas {qtd} de {total}': 'loupes {qtd} sur {total}',

  // Dicas do resolvedor (core/solver.dart).
  'Na linha {n} só sobrou uma casa livre: a capivara fica ali.':
      'Il ne reste qu’une case libre dans la ligne {n} : le capybara est là.',
  'A cor {cor} só tem uma casa livre: a capivara está aqui.':
      'La couleur {cor} n’a plus qu’une case libre : le capybara est ici.',
  'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.':
      'Il ne reste qu’une case libre dans la colonne {n} : le capybara est '
      'là.',
  'Se uma capivara ficasse nesta casa, outra parte da grade ficaria sem '
          'lugar possível. Então esta casa fica vazia.':
      'Avec un capybara sur cette case, une autre partie de la grille '
      'n’aurait plus de place. Cette case reste donc vide.',
  'Se uma capivara ficasse nesta casa, a linha {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Avec un capybara sur cette case, la ligne {n} n’aurait plus de place. '
      'Cette case reste donc vide.',
  'Se uma capivara ficasse nesta casa, a coluna {n} ficaria sem lugar '
          'possível. Então esta casa fica vazia.':
      'Avec un capybara sur cette case, la colonne {n} n’aurait plus de '
      'place. Cette case reste donc vide.',
  'As casas livres da cor {cor} estão todas na linha {n}. A capivara da linha {n} é dessa cor, então o resto da linha {n} fica vazio.':
      'Les cases libres de la couleur {cor} sont toutes dans la ligne {n}. '
      'Le capybara de la ligne {n} est de cette couleur, donc le reste de la '
      'ligne {n} est vide.',
  'As casas livres da cor {cor} estão todas na coluna {n}. A capivara da coluna {n} é dessa cor, então o resto da coluna {n} fica vazio.':
      'Les cases libres de la couleur {cor} sont toutes dans la colonne {n}. '
      'Le capybara de la colonne {n} est de cette couleur, donc le reste de '
      'la colonne {n} est vide.',
  'As casas livres da linha {n} são todas da cor {cor}. A capivara da cor {cor} está na linha {n}, então o resto da cor {cor} fica vazio.':
      'Les cases libres de la ligne {n} sont toutes de la couleur {cor}. Le '
      'capybara de la couleur {cor} est dans la ligne {n}, donc le reste de '
      'la couleur {cor} est vide.',
  'As casas livres da coluna {n} são todas da cor {cor}. A capivara da cor {cor} está na coluna {n}, então o resto da cor {cor} fica vazio.':
      'Les cases libres de la colonne {n} sont toutes de la couleur {cor}. '
      'Le capybara de la couleur {cor} est dans la colonne {n}, donc le '
      'reste de la couleur {cor} est vide.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas linhas. As duas capivaras dessas linhas são delas: o resto fica vazio.':
      'Les couleurs {cor} et {cor2} ne tiennent que dans les deux mêmes '
      'lignes. Les deux capybaras de ces lignes sont à elles : le reste est '
      'vide.',
  'As cores {cor} e {cor2} só cabem nas mesmas duas colunas. As duas capivaras dessas colunas são delas: o resto fica vazio.':
      'Les couleurs {cor} et {cor2} ne tiennent que dans les deux mêmes '
      'colonnes. Les deux capybaras de ces colonnes sont à elles : le reste '
      'est vide.',
  'Se uma capivara ficasse nesta casa, a cor {cor} ficaria sem lugar possível. Então esta casa fica vazia.':
      'Avec un capybara sur cette case, la couleur {cor} n’aurait plus de '
      'place. Cette case reste donc vide.',

  // Nomes das cores do tabuleiro (core/puzzle.dart, nomesDasCores).
  'azul': 'bleu',
  'amarela': 'jaune',
  'rosa': 'rose',
  'verde': 'vert',
  'lilás': 'lilas',
  'pêssego': 'pêche',
  'verde-água': 'vert d’eau',
  'azul-escura': 'bleu foncé',
  'bege': 'beige',
  'magenta': 'magenta',

  // ---------- Loja (textos/loja.dart) ----------
  // Catálogo (services/loja.dart).
  'Clube CapiFind · mensal': 'Club CapiFind · mensuel',
  'Clube CapiFind · anual': 'Club CapiFind · annuel',
  'Sem anúncios, dicas ilimitadas, marcar automático e todas as fases do dia anteriores.':
      'Sans pub, indices illimités, marquage auto et tous les anciens '
      'défis du jour.',
  'Sem anúncios': 'Sans pub',
  'Compra única: nunca mais aparece anúncio entre as fases.':
      'Achat unique : plus jamais de pub entre les niveaux.',
  '5 dicas': '5 indices',
  'Um empurrãozinho para as fases difíceis.':
      'Un petit coup de pouce pour les niveaux difficiles.',
  '20 dicas': '20 indices',
  'Estoque farto de dicas.': 'Une bonne réserve d’indices.',
  'Pacote de ajudas': 'Pack d’aides',
  '5 de cada: Achar capi, Folhinhas e Voltar erro.':
      '5 de chaque : Trouver, Feuilles et Effacer.',
  '{preco} por mês': '{preco} par mois',
  '{preco} por ano': '{preco} par an',

  // Loja (screens/loja.dart).
  'Nenhuma compra para restaurar.': 'Aucun achat à restaurer.',
  'Compras restauradas: {n}.': 'Achats restaurés : {n}.',
  'Pronto: {produto}!': 'C’est fait : {produto} !',
  'Clube CapiFind': 'Club CapiFind',
  'Sem anúncios · dicas e ajudas ilimitadas · marcar automático · todas as fases do dia anteriores': 'Sans pub · indices et aides illimités · marquage auto · tous les anciens défis du jour',
  'Você já é do Clube CapiFind': 'Tu fais déjà partie du Club CapiFind',
  'Você já é do clube. Boa procura!':
      'Tu fais déjà partie du club. Bonne chasse !',
  'Assinar {produto}, {preco}': 'S’abonner à {produto}, {preco}',
  'Plano anual': 'Formule annuelle',
  'Plano mensal': 'Formule mensuelle',
  'Renova automaticamente. Cancele quando quiser.':
      'Renouvellement automatique. Résiliable à tout moment.',
  'Dicas e ajudas': 'Indices et aides',
  '{produto}, já comprado': '{produto}, déjà acheté',
  'Comprar {produto}, {preco}': 'Acheter {produto}, {preco}',
  'Comprado': 'Acheté',
  'Compra simulada — confirmar?': 'Achat simulé — confirmer ?',
  'Nenhum valor será cobrado: isto é só um protótipo.':
      'Rien ne sera facturé : ce n’est qu’un prototype.',
  'Cancelar compra': 'Annuler l’achat',
  'Confirmar compra': 'Confirmer l’achat',
  'Confirmar': 'Confirmer',

  // Anúncio simulado (services/anuncios.dart).
  'Anúncio (simulado)': 'Pub (simulée)',
  'Assista até o fim para ganhar {premio}.':
      'Regarde jusqu’au bout pour gagner {premio}.',
  'Aqui entraria um anúncio entre as fases.':
      'Ici, il y aurait une pub entre les niveaux.',
  'Pronto!': 'C’est fait !',
  'Fechar anúncio': 'Fermer la pub',
  // Compras de verdade (screens/loja.dart).
  'Não deu para falar com a loja. Tente de novo mais tarde.':
      'Impossible de joindre la boutique. Réessaie plus tard.',
  'As compras só podem ser feitas no app para Android e iPhone.':
      'Les achats ne sont possibles que dans l’app Android et iPhone.',
  'O valor é cobrado na sua conta Apple ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período, a menos que seja cancelada pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele em Ajustes › seu nome › Assinaturas.':
      'Le montant est débité de ton compte Apple à la confirmation. '
      'L’abonnement se renouvelle automatiquement au même prix et pour la '
      'même durée, sauf s’il est résilié au moins 24 heures avant la fin de '
      'la période en cours. Gère ou résilie-le dans Réglages › ton nom › '
      'Abonnements.',
  'O valor é cobrado na sua conta do Google Play ao confirmar. A assinatura renova automaticamente pelo mesmo preço e período até você cancelar. Gerencie ou cancele no Google Play › Perfil › Pagamentos e assinaturas › Assinaturas.':
      'Le montant est débité de ton compte Google Play à la confirmation. '
      'L’abonnement se renouvelle automatiquement au même prix et pour la '
      'même durée jusqu’à ce que tu le résilies. Gère ou résilie-le dans '
      'Google Play › Profil › Paiements et abonnements › Abonnements.',
  'Pagamento pendente: o item chega assim que a loja aprovar.':
      'Paiement en attente : tu recevras l’article dès que la boutique '
      'l’aura validé.',
  'Não deu para concluir a compra. Tente de novo.':
      'L’achat n’a pas abouti. Réessaie.',
  'Este item não está disponível agora. Tente mais tarde.':
      'Cet article n’est pas disponible pour le moment. Réessaie plus tard.',
  'A loja não respondeu. Confira a conexão e tente de novo.':
      'La boutique n’a pas répondu. Vérifie ta connexion et réessaie.',
  '{produto}, seu plano atual': '{produto}, ton abonnement actuel',
  'Ver preço': 'Voir le prix',
  'Conectando à loja…': 'Connexion à la boutique…',
  'Seu plano atual': 'Ton abonnement actuel',
  'Gerenciar assinatura': 'Gérer l’abonnement',
  'Aguarde…': 'Patiente…',

  // Anúncios de verdade (services/anuncios.dart).
  'Carregando vídeo': 'Chargement de la vidéo',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'Aucune vidéo disponible pour le moment. Réessaie dans un instant.',
  'Ganhar 1 dica': 'Gagner 1 indice',

  // Mais jogos (screens/mais_jogos.dart e core/mais_jogos.dart).
  'Mais jogos': 'Plus de jeux',
  'Siga o Capi': 'Suis Capi',
  'Já conhece nossos outros jogos?': 'Tu connais nos autres jeux ?',
  'Baixar': 'Télécharger',
  'Baixar {jogo}': 'Télécharger {jogo}',
  'Conhecer': 'Découvrir',
  'Conhecer {jogo}': 'Découvrir {jogo}',
  'Abrir o Instagram do Capi': 'Ouvrir l’Instagram de Capi',
  'Abrir o TikTok do Capi': 'Ouvrir le TikTok de Capi',
  'Encaixe blocos, faça combos e desafie os amigos':
      'Emboîte des blocs, enchaîne les combos et défie tes amis',
  'Uma lagoa nova por dia, igual para todo mundo':
      'Un nouvel étang chaque jour, le même pour tout le monde',
  '200 fases de desviar. Até qual você chega?':
      '200 niveaux d’esquive. Jusqu’où iras-tu ?',

  // Álbum de capis (screens/album.dart e core/album.dart).
  'Álbum de capis': 'Album de capys',
  'Álbum completo!': 'Album complet !',
  '{n} de {total} achadas': '{n} sur {total} trouvés',
  'Cada Desafio vencido revela uma capi.': 'Chaque Défi réussi révèle un capy.',
  'Capi ainda escondida, {fase}': 'Capy encore caché, {fase}',
  'Vença o Desafio da fase {n} para achar esta capi.':
      'Réussis le Défi du niveau {n} pour trouver ce capy.',
  'Esconderijo': 'Cachette',
  'Nova no álbum: {capi}': 'Nouveau dans l’album : {capi}',
  'Capi da Roça': 'Capy Fermier',
  'Atrás do espantalho': 'Derrière l’épouvantail',
  'Capi Chef': 'Capy Chef',
  'Dentro do panelão de sopa': 'Dans la grande marmite',
  'Capi de Férias': 'Capy en Vacances',
  'No meio das boias da piscina': 'Parmi les bouées de la piscine',
  'Capi da Obra': 'Capy Bâtisseur',
  'Embaixo do carrinho de mão': 'Sous la brouette',
  'Capi Pirata': 'Capy Pirate',
  'No baú do tesouro': 'Dans le coffre au trésor',
  'Capi de Inverno': 'Capy d’Hiver',
  'Atrás do boneco de neve': 'Derrière le bonhomme de neige',
  'Capi Florida': 'Capy Fleuri',
  'No canteiro de margaridas': 'Parmi les marguerites',
  'Capi Detetive': 'Capy Détective',
  'Bem atrás de você': 'Juste derrière toi',
  'Capi Mágica': 'Capy Magicien',
  'Atrás de uma nuvem de fumaça': 'Derrière un nuage de fumée',
  'Super Capi': 'Super Capy',
  'No alto do prédio mais alto': 'En haut du plus haut immeuble',
  'Capi das Nuvens': 'Capy des Nuages',
  'Na nuvem mais fofa do céu': 'Sur le nuage le plus doux',
  'Capi Real': 'Capy Royal',
  'Atrás do trono': 'Derrière le trône',
};
