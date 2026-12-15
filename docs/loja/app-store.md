# Ficha da App Store — CapiFind!

> Textos para o App Store Connect (**App → Informações do app** e a página
> da versão). Esta é a fonte do workflow **iOS: ficha da App Store**
> (seção "Envio da ficha pelo GitHub Actions", no fim): mantenha os
> títulos das seções, os rótulos em negrito e os blocos `text`. Limites contados caractere por caractere; as palavras-chave
> também ficam abaixo de 100 *bytes* (acentos contam 2), por segurança.
> Idioma principal: **Português (Brasil)**. Acrescente **Inglês (EUA)**,
> **Espanhol (México)**, **Espanhol (Espanha)**, **Francês (França)**,
> **Alemão** e **Italiano**: o mesmo texto em espanhol serve para os dois
> espanhóis (é um espanhol neutro). O nome na loja é só
> "CapiFind!"; o subtítulo diz o que o jogo é (puzzle de lógica, não
> "objetos escondidos").

## Dados gerais

| Campo | Valor |
|---|---|
| Bundle ID | `com.capifind.app` |
| SKU sugerido | `capifind-ios` (se o app antigo já foi criado no App Store Connect, o SKU dele, `capitermas-ios`, não serve para o novo) |
| Categoria principal | **Jogos**, subcategoria **Quebra-cabeça** (Puzzle); secundária: **Casual** |
| Direitos de conteúdo | Não contém conteúdo de terceiros |
| Classificação etária | 4+ (respostas em `docs/loja/formularios.md`) |
| URL de suporte | `https://www.chstech.dev.br` (a Apple pede um site, não um e-mail) |
| URL de marketing (opcional) | `https://capitermas.vercel.app` |
| URL da política de privacidade | `https://capitermas.vercel.app/privacidade` |
| Termos de uso (EULA) | Padrão da Apple, ou `https://capitermas.vercel.app/termos` (obrigatório citar na descrição quando houver assinatura) |
| Direitos autorais | `2026 CHS CONSULTORIA LTDA` |
| Ícone | vai dentro do app (`ios/Runner/Assets.xcassets/AppIcon.appiconset`); cópia em `docs/loja/icone-1024.png` |
| Capturas de tela | `docs/loja/capturas/app-store/<idioma>/` (1290 × 2796, retrato, 6 por idioma, nos seis idiomas; o espanhol do México e o da Espanha usam as de `es-419`; telas e frases em `docs/loja/play.md`); confira na hora do envio se o App Store Connect aceita esse tamanho no grupo de 6,9" |
| iPad | o app é só para iPhone (não pede capturas de iPad) |

## Português (Brasil)

**Nome** (9/30)
```text
CapiFind!
```

**Subtítulo** (29/30)
```text
Puzzle de lógica no tabuleiro
```

**Texto promocional** (118/170)
```text
Encontre o capi! 60 fases de lógica no tabuleiro, uma fase nova todo dia e dicas que explicam o porquê de cada jogada.
```

**Palavras-chave** (89/100 caracteres, 95 bytes; separadas por vírgula, sem espaço)
```text
quebra-cabeça,lógica,capivara,puzzle,tabuleiro,raciocínio,desafio,cérebro,dedução,offline
```

**Descrição** (1931/4000)
```text
As capivaras se esconderam no tabuleiro! No CapiFind!, cada fase é um puzzle de lógica: um tabuleiro de blocos coloridos com capivaras escondidas, e a sua missão é descobrir onde cada uma está só pensando.

COMO SE JOGA
• Tem uma capivara em cada linha, em cada coluna e em cada cor: cada cor esconde uma capivara só.
• Capivaras não se encostam, nem na diagonal.
• Pedras ocupam a casa: ali não tem capivara.
• Laranjas trazem um número: quantas capivaras estão nas casas em volta.
• 1 toque deixa uma folhinha (aqui não tem capi); 2 toques rápidos acham o capi!

SÓ LÓGICA, NADA DE CHUTE
Toda fase tem uma única solução, e dá para chegar a ela só com dedução. Se você empacar, existe sempre um próximo passo lógico esperando para ser encontrado.

DICAS QUE ENSINAM
Travou? A dica não entrega a resposta de bandeja: ela destaca as casas que importam e explica o raciocínio, para você aprender o truque e usar nas próximas fases.

3 LUPAS POR FASE
Procurou a capivara onde ela não está? Aparece "Não tem capi aqui!" e você perde uma lupa. Pense com calma e tente terminar sem perder nenhuma.

60 FASES E UMA FASE DO DIA
A campanha tem 60 fases que vão apresentando aos poucos tabuleiros maiores, pedras e laranjas. E todo dia tem uma fase nova para manter a cabeça afiada.

NO SEU RITMO
Visual limpo e partidas curtas, para exercitar o raciocínio em qualquer pausa do dia. Jogue sem pressa e sem internet. O progresso fica salvo no seu aparelho, sem cadastro.

Encontre o capi!

Clube CapiFind (assinatura mensal ou anual, renovação automática): sem anúncios, dicas ilimitadas, marcar automático e todas as fases do dia anteriores. O valor é cobrado na sua conta Apple e a assinatura renova automaticamente, a menos que seja cancelada pelo menos 24 horas antes do fim do período atual, em Ajustes › seu nome › Assinaturas.
Termos de uso: https://capitermas.vercel.app/termos/
Privacidade: https://capitermas.vercel.app/privacidade/
```

**Novidades desta versão** (110/4000)
```text
Primeira versão do CapiFind! 60 fases de lógica no tabuleiro, a fase do dia e dicas que explicam o raciocínio.
```

## Inglês (EUA)

**Nome** (9/30)
```text
CapiFind!
```

**Subtítulo** (25/30)
```text
Logic puzzle on the board
```

**Texto promocional** (120/170)
```text
Find the capy! 60 logic puzzles on the board, a new daily puzzle and hints that explain the reasoning behind every move.
```

**Palavras-chave** (82/100 caracteres, 82 bytes; separadas por vírgula, sem espaço)
```text
puzzle,logic,capybara,board,brain,deduction,grid,daily,offline,cozy,mind,challenge
```

**Descrição** (1925/4000)
```text
The capybaras are hiding on the board! In CapiFind!, every level is a logic puzzle: a board of colorful blocks with hidden capybaras, and your job is to work out where each one is just by thinking.

HOW TO PLAY
• There is one capybara in every row, every column and every color: each color hides just one capybara.
• Capybaras never touch, not even diagonally.
• Rocks fill a square: no capybara there.
• Oranges show a number: how many capybaras are in the squares around them.
• One tap leaves a leaf (no capy here); a quick double tap finds the capy!

PURE LOGIC, NO GUESSING
Every puzzle has exactly one solution, and you can always reach it by deduction alone. When you are stuck, there is always a next logical step waiting to be found.

HINTS THAT TEACH
Stuck? A hint does not just hand you the answer: it highlights the squares that matter and explains the reasoning, so you learn the trick and use it in later levels.

3 MAGNIFIERS PER LEVEL
Looked for a capybara where there is none? "No capy here!" pops up and you lose a magnifier. Think it through and try to finish without losing any.

60 LEVELS AND A DAILY PUZZLE
The campaign has 60 levels that slowly introduce bigger boards, rocks and oranges. And every day brings a new puzzle to keep your mind sharp.

AT YOUR OWN PACE
Clean visuals and short sessions to exercise your reasoning in any break of the day. Play with no rush and no internet needed. Your progress is saved on your device, no sign-up.

Find the capy!

CapiFind Club (monthly or yearly subscription, auto-renewing): no ads, unlimited hints, auto-mark and every past Daily Puzzle. Payment is charged to your Apple Account, and the subscription renews automatically unless it is cancelled at least 24 hours before the end of the current period, in Settings › your name › Subscriptions.
Terms of Use: https://capitermas.vercel.app/termos/
Privacy Policy: https://capitermas.vercel.app/privacidade/
```

**Novidades desta versão** (107/4000)
```text
The first version of CapiFind! 60 board logic puzzles, a daily puzzle and hints that explain the reasoning.
```

## Espanhol (México) e Espanhol (Espanha)

**Nome** (9/30)
```text
CapiFind!
```

**Subtítulo** (30/30)
```text
Puzzle de lógica en el tablero
```

**Texto promocional** (127/170)
```text
¡Encuentra al capi! 60 niveles de lógica en el tablero, un nivel nuevo cada día y pistas que explican el porqué de cada jugada.
```

**Palavras-chave** (82/100 caracteres, 85 bytes; separadas por vírgula, sem espaço)
```text
rompecabezas,lógica,capibara,puzzle,tablero,mente,deducción,desafío,diario,offline
```

**Descrição** (2031/4000)
```text
¡Las capibaras se escondieron en el tablero! En CapiFind!, cada nivel es un puzzle de lógica: un tablero de bloques de colores con capibaras escondidas, y tu misión es descubrir dónde está cada una solo pensando.

CÓMO SE JUEGA
• Hay una capibara en cada fila, en cada columna y en cada color: cada color esconde una sola capibara.
• Las capibaras no se tocan, ni siquiera en diagonal.
• Las piedras ocupan la casilla: ahí no hay capibara.
• Las naranjas muestran un número: cuántas capibaras hay en las casillas de alrededor.
• Un toque deja una hojita (aquí no hay capi); un doble toque rápido encuentra al capi.

PURA LÓGICA, SIN ADIVINAR
Cada nivel tiene una única solución, y siempre se llega a ella solo con deducción. Si te atascas, siempre hay un próximo paso lógico esperando a ser descubierto.

PISTAS QUE ENSEÑAN
¿Atascado? La pista no te da la respuesta servida: resalta las casillas que importan y explica el razonamiento, para que aprendas el truco y lo uses en los próximos niveles.

3 LUPAS POR NIVEL
¿Buscaste una capibara donde no la hay? Aparece "¡Aquí no hay capi!" y pierdes una lupa. Piensa con calma e intenta terminar sin perder ninguna.

60 NIVELES Y UN NIVEL DEL DÍA
La campaña tiene 60 niveles que presentan poco a poco tableros más grandes, piedras y naranjas. Y cada día hay un nivel nuevo para mantener la mente despierta.

A TU RITMO
Diseño limpio y partidas cortas para ejercitar el razonamiento en cualquier pausa del día. Juega sin prisa y sin internet. Tu progreso se guarda en tu dispositivo, sin registro.

¡Encuentra al capi!

Club CapiFind (suscripción mensual o anual, renovación automática): sin anuncios, pistas ilimitadas, marcado automático y todos los niveles del día anteriores. El pago se carga a tu cuenta de Apple y la suscripción se renueva automáticamente, salvo que la canceles al menos 24 horas antes del fin del período actual, en Ajustes › tu nombre › Suscripciones.
Términos de uso: https://capitermas.vercel.app/termos/
Privacidad: https://capitermas.vercel.app/privacidade/
```

**Novidades desta versão** (124/4000)
```text
¡La primera versión de CapiFind! 60 niveles de lógica en el tablero, el nivel del día y pistas que explican el razonamiento.
```

> Francês, alemão e italiano foram traduzidos sem revisão de um falante
> nativo: vale uma leitura antes de publicar. As páginas de privacidade e
> termos continuam em português, inglês e espanhol.

## Francês (França)

**Nome** (9/30)
```text
CapiFind!
```

**Subtítulo** (27/30)
```text
Puzzle de logique en grille
```

**Texto promocional** (125/170)
```text
Trouve le capi ! 60 puzzles de logique sur une grille, un nouveau défi chaque jour et des indices qui expliquent chaque coup.
```

**Palavras-chave** (92/100 caracteres, 96 bytes; separadas por vírgula, sem espaço)
```text
casse-tête,logique,capybara,puzzle,grille,cerveau,déduction,défi,quotidien,offline,réflexion
```

**Descrição** (2181/4000)
```text
Les capybaras se sont cachés sur la grille ! Dans CapiFind!, chaque niveau est un puzzle de logique : une grille de blocs colorés avec des capybaras cachés, et ta mission est de trouver où est chacun, rien qu’en réfléchissant.

COMMENT JOUER
• Il y a un capybara dans chaque ligne, chaque colonne et chaque couleur : chaque couleur cache un seul capybara.
• Les capybaras ne se touchent jamais, même en diagonale.
• Les pierres occupent leur case : pas de capybara là.
• Les oranges affichent un nombre : combien de capybaras se trouvent dans les cases autour.
• Un appui pose une feuille (pas de capi ici) ; un double appui rapide trouve le capi !

QUE DE LA LOGIQUE, JAMAIS DE HASARD
Chaque niveau a une seule solution, et on y arrive toujours par déduction. Si tu bloques, il y a toujours une prochaine étape logique qui attend d’être trouvée.

DES INDICES QUI EXPLIQUENT
Bloqué ? L’indice ne te donne pas la réponse toute faite : il met en avant les cases qui comptent et explique le raisonnement, pour que tu apprennes l’astuce et la réutilises dans les niveaux suivants.

3 LOUPES PAR NIVEAU
Tu as cherché un capybara là où il n’y en a pas ? « Pas de capi ici ! » s’affiche et tu perds une loupe. Prends ton temps et essaie de finir sans en perdre une seule.

60 NIVEAUX ET UN DÉFI DU JOUR
La campagne compte 60 niveaux qui font découvrir peu à peu des grilles plus grandes, des pierres et des oranges. Et chaque jour, un nouveau défi pour garder l’esprit vif.

À TON RYTHME
Un design épuré et des parties courtes pour exercer ton raisonnement à chaque pause de la journée. Joue sans te presser et sans connexion. Ta progression est enregistrée sur ton appareil, sans inscription.

Trouve le capi !

Club CapiFind (abonnement mensuel ou annuel, renouvellement automatique) : sans pub, indices illimités, marquage auto et tous les anciens défis du jour. Le montant est débité de ton compte Apple et l’abonnement se renouvelle automatiquement, sauf s’il est résilié au moins 24 heures avant la fin de la période, dans Réglages › ton nom › Abonnements.
Conditions d’utilisation : https://capitermas.vercel.app/termos/
Confidentialité : https://capitermas.vercel.app/privacidade/
```

**Novidades desta versão** (133/4000)
```text
La première version de CapiFind! 60 puzzles de logique sur une grille, un défi du jour et des indices qui expliquent le raisonnement.
```

## Alemão

**Nome** (9/30)
```text
CapiFind!
```

**Subtítulo** (29/30)
```text
Logikrätsel auf dem Spielfeld
```

**Texto promocional** (111/170)
```text
Finde das Capi! 60 Logikrätsel auf dem Spielfeld, jeden Tag ein neues Rätsel und Tipps, die jeden Zug erklären.
```

**Palavras-chave** (86/100 caracteres, 88 bytes; separadas por vírgula, sem espaço)
```text
Rätsel,Logik,Capybara,Puzzle,Denkspiel,Knobeln,Gehirnjogging,Deduktion,täglich,offline
```

**Descrição** (2132/4000)
```text
Die Capybaras haben sich auf dem Spielfeld versteckt! In CapiFind! ist jedes Level ein Logikrätsel: ein Feld aus bunten Blöcken mit versteckten Capybaras, und deine Aufgabe ist es, nur durch Nachdenken herauszufinden, wo jedes einzelne sitzt.

SO WIRD GESPIELT
• In jeder Zeile, jeder Spalte und jeder Farbe ist ein Capybara: Jede Farbe versteckt genau eins.
• Capybaras berühren sich nie, auch nicht diagonal.
• Steine belegen ihr Feld: Dort ist kein Capybara.
• Orangen zeigen eine Zahl: wie viele Capybaras in den Feldern drumherum sind.
• Einmal tippen legt ein Blatt (hier ist kein Capi); schnelles Doppeltippen findet das Capi!

NUR LOGIK, KEIN RATEN
Jedes Rätsel hat genau eine Lösung, und du kommst immer allein durch Logik ans Ziel. Wenn du feststeckst, wartet immer ein nächster logischer Schritt darauf, entdeckt zu werden.

TIPPS, DIE WAS BEIBRINGEN
Festgefahren? Ein Tipp verrät nicht einfach die Lösung: Er hebt die wichtigen Felder hervor und erklärt den Gedankengang, damit du den Trick lernst und in späteren Leveln anwendest.

3 LUPEN PRO LEVEL
Ein Capybara gesucht, wo keins ist? „Hier ist kein Capi!“ erscheint und du verlierst eine Lupe. Denk in Ruhe nach und versuch, ohne Verlust ans Ziel zu kommen.

60 LEVEL UND EIN TAGESRÄTSEL
Die Kampagne hat 60 Level, die nach und nach größere Spielfelder, Steine und Orangen einführen. Und jeden Tag gibt es ein neues Rätsel, das deinen Kopf fit hält.

IN DEINEM TEMPO
Klares Design und kurze Runden, um in jeder Pause des Tages dein logisches Denken zu trainieren. Spiel ohne Eile und ohne Internet. Dein Fortschritt wird auf deinem Gerät gespeichert, ohne Anmeldung.

Finde das Capi!

CapiFind-Club (Monats- oder Jahresabo, verlängert sich automatisch): keine Werbung, unbegrenzte Tipps, Auto-Markieren und alle früheren Tagesrätsel. Die Zahlung wird über deinen Apple Account abgerechnet, und das Abo verlängert sich automatisch, wenn es nicht mindestens 24 Stunden vor Ende des Zeitraums gekündigt wird, unter Einstellungen › dein Name › Abonnements.
Nutzungsbedingungen: https://capitermas.vercel.app/termos/
Datenschutz: https://capitermas.vercel.app/privacidade/
```

**Novidades desta versão** (123/4000)
```text
Die erste Version von CapiFind! 60 Logikrätsel auf dem Spielfeld, ein Tagesrätsel und Tipps, die den Gedankengang erklären.
```

## Italiano

**Nome** (9/30)
```text
CapiFind!
```

**Subtítulo** (27/30)
```text
Puzzle di logica su griglia
```

**Texto promocional** (124/170)
```text
Trova il capi! 60 puzzle di logica sulla griglia, una sfida nuova ogni giorno e indizi che spiegano il perché di ogni mossa.
```

**Palavras-chave** (91/100 caracteres, 91 bytes; separadas por vírgula, sem espaço)
```text
rompicapo,logica,capibara,puzzle,griglia,mente,deduzione,sfida,giornaliero,offline,cervello
```

**Descrição** (2047/4000)
```text
I capibara si sono nascosti sulla griglia! In CapiFind! ogni livello è un puzzle di logica: una griglia di blocchi colorati con capibara nascosti, e la tua missione è scoprire dov’è ognuno solo ragionando.

COME SI GIOCA
• C’è un capibara in ogni riga, in ogni colonna e in ogni colore: ogni colore nasconde un solo capibara.
• I capibara non si toccano mai, nemmeno in diagonale.
• I sassi occupano la casella: lì non c’è nessun capibara.
• Le arance mostrano un numero: quanti capibara ci sono nelle caselle intorno.
• Un tocco mette una fogliolina (qui niente capi); un doppio tocco veloce trova il capi!

SOLO LOGICA, NIENTE AZZARDO
Ogni livello ha una sola soluzione, e ci arrivi sempre solo con la deduzione. Se ti blocchi, c’è sempre un prossimo passo logico che aspetta di essere scoperto.

INDIZI CHE INSEGNANO
Bloccato? L’indizio non ti dà la risposta già pronta: evidenzia le caselle importanti e spiega il ragionamento, così impari il trucco e lo usi nei livelli successivi.

3 LENTI PER LIVELLO
Hai cercato un capibara dove non c’è? Appare "Qui niente capi!" e perdi una lente. Ragiona con calma e prova a finire senza perderne nessuna.

60 LIVELLI E UNA SFIDA DEL GIORNO
La campagna ha 60 livelli che introducono poco a poco griglie più grandi, sassi e arance. E ogni giorno c’è una sfida nuova per tenere la mente allenata.

AL TUO RITMO
Grafica pulita e partite brevi per allenare il ragionamento in ogni pausa della giornata. Gioca senza fretta e senza internet. I tuoi progressi restano salvati sul dispositivo, senza registrazione.

Trova il capi!

Club CapiFind (abbonamento mensile o annuale, rinnovo automatico): niente pubblicità, indizi illimitati, segna in automatico e tutte le sfide del giorno passate. L’importo viene addebitato sul tuo Account Apple e l’abbonamento si rinnova automaticamente, a meno che non venga annullato almeno 24 ore prima della fine del periodo, in Impostazioni › il tuo nome › Abbonamenti.
Termini d’uso: https://capitermas.vercel.app/termos/
Privacy: https://capitermas.vercel.app/privacidade/
```

**Novidades desta versão** (124/4000)
```text
La prima versione di CapiFind! 60 puzzle di logica sulla griglia, la sfida del giorno e indizi che spiegano il ragionamento.
```

## Compras e o Clube CapiFind (desde a 0.2.0)

A Apple exige, na descrição ou nos metadados de um app com assinatura
(diretriz 3.1.2), o nome e a duração de cada plano, a renovação
automática e os links dos termos de uso e da política de privacidade.
Por isso a descrição de cada idioma acima termina com o bloco do Clube
CapiFind (benefícios: sem anúncios, dicas ilimitadas, marcar automático e
todas as fases do dia anteriores). O preço de cada plano aparece no app,
na moeda do jogador, vindo da própria loja. Mudou um benefício? Mude nos
seis blocos, no `docs/compras.md` e na tela da loja.

## Envio da ficha pelo GitHub Actions

Workflow **iOS: ficha da App Store** (Actions → Run workflow), que roda
`tool/gerar_ficha_app_store.py` e, no modo `enviar`, o `fastlane deliver`:

- **`verificar`** (padrão): monta a ficha a partir deste arquivo e confere
  os limites (nome e subtítulo até 30, texto promocional até 170,
  palavras-chave até 100 caracteres, descrição até 4.000, notas da revisão
  até 4.000), os seis idiomas e as 6 capturas 1290 × 2796 de cada um. Não
  fala com a Apple; a ficha montada fica nos artefatos da execução. O CI
  roda a mesma validação em todo PR. No computador:
  `python tool/gerar_ficha_app_store.py --verificar` (ou sem a opção, para
  gerar em `build/ficha-app-store/`).
- **`enviar`**: envia para a versão do `pubspec.yaml` (a parte antes do
  `+`; o deliver renomeia a versão em preparação para esse número), em
  pt-BR, en-US, es-MX, es-ES, fr-FR, de-DE e it: nome, subtítulo, texto
  promocional, palavras-chave, descrição, URLs de privacidade, suporte e
  marketing, direitos autorais, categorias (Jogos › Quebra-cabeça e
  Casual), as notas da revisão (`docs/loja/formularios.md`) e as capturas
  (substitui as que já estiverem lá). Não envia binário, "novidades" (é a
  primeira versão), preço, classificação etária nem build, e **não envia
  para revisão**.

Continua à mão no App Store Connect, antes de enviar para revisão:
privacidade do app (respostas em `docs/loja/formularios.md`),
classificação etária, preço e disponibilidade, contato da revisão (nome,
telefone e e-mail), escolher a build da versão, as compras e o grupo de
assinaturas com a captura de revisão de cada uma (abaixo) e, por fim,
**Enviar para revisão** (só com a confirmação do Carlos no chat).

## Captura da Loja para a revisão das compras

Cada compra (e cada assinatura) no App Store Connect pede uma "Captura de
tela para a revisão" mostrando o item no app. Use
`docs/loja/capturas/revisao/loja-en-US.png`: a tela da Loja em inglês,
crua (sem moldura nem frase), em tamanho de iPhone 6,9" (1290 × 2796),
com o Clube (mensal e anual), "No ads" e os pacotes de 5 e 20 dicas. Ela
sai do build de teste, com a loja simulada: os preços são os de exemplo
(em reais), não os da App Store. Para refazer:
`python tool/gerar_capturas.py --revisao --playwright <pasta do Playwright>`
(não mexe nas capturas da loja).
