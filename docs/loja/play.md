# Ficha da Google Play — CapiFind!

> Textos para copiar na Play Console (**Crescer → Presença na loja →
> Página principal da loja**). Os limites foram contados caractere por
> caractere (o número ao lado de cada campo). Idioma padrão: **pt-BR**;
> acrescente **en-US**, **es-419**, **fr-FR**, **de-DE** e **it-IT** em
> *Gerenciar traduções → Adicionar traduções próprias*. Os textos só
> descrevem o que o jogo já tem. O tema é dedução lógica (capivaras escondidas num tabuleiro), não "objetos
> escondidos".

## Dados gerais

| Campo | Valor |
|---|---|
| Nome do pacote | `com.capifind.app` |
| Categoria | Jogo › **Quebra-cabeça** |
| Tags sugeridas | Quebra-cabeça de lógica, Casual, Um jogador, Offline, Estilizado |
| E-mail de contato | `contato@chstech.dev.br` |
| Site | `https://www.chstech.dev.br` |
| Política de privacidade | `https://capitermas.vercel.app/privacidade` |
| Ícone (512 × 512) | `docs/loja/icone-512.png` |
| Recurso gráfico (1024 × 500) | `docs/loja/banner-1024x500.png` (um só para todos os idiomas; sem texto além da marca) |
| Capturas de tela (celular) | `docs/loja/capturas/play/<idioma>/01…06-*.png` (1080 × 1920, retrato, 6 por idioma, nos seis idiomas) |

### Capturas e recurso gráfico

As capturas são o jogo de verdade (build web com `--dart-define=TESTE=true`,
dirigido pelo Playwright), montadas com o Pillow: fundo da paleta do jogo,
uma frase curta no topo e a tela com cantos arredondados. Ordem:

| Arquivo | Tela | Frase (pt-BR) |
|---|---|---|
| `01-partida` | fase 26 (7×7, com pedras) no meio, com capivaras achadas e folhinhas | Uma capivara por linha, coluna e cor |
| `02-toques` | fase 3 com a legenda "1 toque / 2 toques" | Toque, deduza, ache o capi! |
| `03-vitoria` | "Achou todos!" na fase 39, três estrelas | Sem erros, três estrelas |
| `04-fases` | lista de fases (Quintal, Jardim...) | 60 fases, do Quintal ao Labirinto |
| `05-fase-do-dia` | fase do dia e últimos 7 dias | Uma fase nova todo dia |
| `06-inicio` | tela inicial | Puzzle de lógica no tabuleiro |

A loja fica de fora. Há capturas nos seis idiomas: em cada ficha suba as
da pasta correspondente (`pt-BR`, `en-US`, `es-419`, `fr-FR`, `de-DE`,
`it-IT`). As mesmas telas em 1290 × 2796, para a App Store (iPhone
6,7"/6,9"), ficam em `docs/loja/capturas/app-store/<idioma>/`. Para
refazer (precisa do Playwright instalado numa pasta fora do repositório;
veja o topo do script):

```text
python tool/gerar_capturas.py --playwright C:\caminho\da\pasta-do-playwright
python tool/gerar_banner.py
```

`--idiomas pt-BR,de-DE` refaz só esses idiomas; `--so-compor` só remonta
as imagens a partir das telas cruas de `build/capturas/`.

As frases de cada tela estão em `FRASES`, no `tool/gerar_capturas.py`; a
data da fase do dia é a do dia em que o script roda.

> O endereço `capitermas.vercel.app` supõe que o projeto da Vercel se chame
> `capitermas`. Se o endereço for outro, troque aqui, em `docs/loja/app-store.md`
> e na `docs/publicacao.md`.

## Português (Brasil) — pt-BR

**Nome do app** (29/30)
```text
CapiFind! Puzzle de Tabuleiro
```

**Descrição curta** (76/80)
```text
Encontre o capi! Uma capivara por linha, coluna e cor. Só lógica, sem chute!
```

**Descrição completa** (1477/4000)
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
```

## Inglês (EUA) — en-US

**Nome do app** (28/30)
```text
CapiFind! Board Logic Puzzle
```

**Descrição curta** (79/80)
```text
Find the capy! One capybara per row, column and color. Pure logic, no guessing!
```

**Descrição completa** (1482/4000)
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
```

## Espanhol (América Latina) — es-419

**Nome do app** (27/30)
```text
CapiFind! Puzzle de Tablero
```

**Descrição curta** (73/80)
```text
¡Encuentra al capi! Una capibara por fila, columna y color. ¡Solo lógica!
```

**Descrição completa** (1563/4000)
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
```

> Francês, alemão e italiano foram traduzidos sem revisão de um falante
> nativo: vale uma leitura antes de publicar. As páginas de privacidade e
> termos continuam em português, inglês e espanhol.

## Francês (França) — fr-FR

**Nome do app** (27/30)
```text
CapiFind! Puzzle de logique
```

**Descrição curta** (79/80)
```text
Trouve le capi ! Un capybara par ligne, colonne et couleur. Que de la logique !
```

**Descrição completa** (1704/4000)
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
```

## Alemão (Alemanha) — de-DE

**Nome do app** (21/30)
```text
CapiFind! Logikrätsel
```

**Descrição curta** (80/80)
```text
Finde das Capi! Ein Capybara pro Zeile, Spalte und Farbe. Nur Logik, kein Raten!
```

**Descrição completa** (1648/4000)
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
```

## Italiano (Itália) — it-IT

**Nome do app** (26/30)
```text
CapiFind! Puzzle di logica
```

**Descrição curta** (72/80)
```text
Trova il capi! Un capibara per riga, colonna e colore. Solo logica pura!
```

**Descrição completa** (1566/4000)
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
```

## Notas da versão

Ficam em `distribution/whatsnew/whatsnew-<idioma>` (até 500 caracteres) e
são enviadas pelo workflow **Android: Play Store**.
