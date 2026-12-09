# Ficha da Google Play — CapiTermas

> Textos para copiar na Play Console (**Crescer → Presença na loja →
> Página principal da loja**). Os limites foram contados caractere por
> caractere (o número ao lado de cada campo). Idioma padrão: **pt-BR**;
> acrescente **en-US** e **es-419** em *Gerenciar traduções → Adicionar
> traduções próprias*. Os textos só descrevem o que o jogo já tem.

## Dados gerais

| Campo | Valor |
|---|---|
| Nome do pacote | `com.capitermas.app` |
| Categoria | Jogo › **Quebra-cabeça** |
| Tags sugeridas | Quebra-cabeça de lógica, Casual, Um jogador, Offline, Estilizado |
| E-mail de contato | `contato@chstech.dev.br` |
| Site | `https://www.chstech.dev.br` |
| Política de privacidade | `https://capitermas.vercel.app/privacidade` |
| Ícone (512 × 512) | `docs/loja/icone-512.png` |
| Recurso gráfico (1024 × 500) | `docs/loja/banner-1024x500.png` (um só para os três idiomas; sem texto além da marca) |
| Capturas de tela (celular) | `docs/loja/capturas/play/<idioma>/01…06-*.png` (1080 × 1920, retrato, 6 por idioma) |

### Capturas e recurso gráfico

As capturas são o jogo de verdade (build web com `--dart-define=TESTE=true`,
dirigido pelo Playwright), montadas com o Pillow: fundo da paleta do jogo,
uma frase curta no topo e a tela com cantos arredondados. Ordem: partida
(fase 39, 8×8 com pedras e laranjas), dica, lista de fases, vitória, fase
do dia e início; a loja fica de fora. Em cada idioma (`pt-BR`, `en-US`,
`es-419`) suba as da pasta correspondente. As mesmas telas em 1290 × 2796,
para a App Store (iPhone 6,7"/6,9"), ficam em
`docs/loja/capturas/app-store/<idioma>/`. Para refazer (precisa do
Playwright instalado numa pasta fora do repositório; veja o topo do
script):

```text
python tool/gerar_capturas.py --playwright C:\caminho\da\pasta-do-playwright
python tool/gerar_banner.py
```

As frases de cada tela estão em `FRASES`, no `tool/gerar_capturas.py`; a
data da fase do dia é a do dia em que o script roda.

> O endereço `capitermas.vercel.app` supõe que o projeto da Vercel se chame
> `capitermas`. Se o endereço for outro, troque aqui, em `docs/loja/app-store.md`
> e na `docs/publicacao.md`.

## Português (Brasil) — pt-BR

**Nome do app** (29/30)
```text
CapiTermas: Lógica e Capivara
```

**Descrição curta** (77/80)
```text
Uma capivara por linha, coluna e piscina, sem encostar. Só lógica, sem chute!
```

**Descrição completa** (1408/4000)
```text
Bem-vindo às termas das capivaras! No CapiTermas, cada fase é um tabuleiro dividido em piscinas termais coloridas, e a sua missão é acomodar as capivaras para um banho tranquilo.

COMO SE JOGA
• Uma capivara em cada linha, em cada coluna e em cada piscina.
• Capivaras não se encostam, nem na diagonal: cada uma quer o seu espaço.
• Pedras ocupam a casa: ali nenhuma capivara entra.
• Laranjas trazem um número: quantas capivaras estão nas casas em volta.

SÓ LÓGICA, NADA DE CHUTE
Toda fase tem uma única solução, e dá para chegar a ela só pensando. Nenhuma fase exige adivinhar: se você empacar, existe sempre uma dedução esperando para ser encontrada.

DICAS QUE ENSINAM
Travou? A dica não entrega a resposta de bandeja: ela mostra a próxima casa certa e explica o raciocínio, para você aprender o truque e usar nas próximas fases.

3 GOTAS DE ÁGUA QUENTE
Cada fase começa com 3 gotas. Colocou uma capivara onde não devia? Gasta uma gota. Jogue com calma e tente terminar sem perder nenhuma.

60 FASES E UMA FASE DO DIA
A campanha tem 60 fases que vão apresentando aos poucos tabuleiros maiores, pedras e laranjas. E todo dia tem uma fase nova para manter a cabeça afiada.

PARA RELAXAR
Visual quentinho, vapor subindo das piscinas e capivaras fofas. Jogue no seu ritmo, sem relógio e sem internet. O progresso fica salvo no seu aparelho, sem cadastro.

Pegue a toalha e venha pensar com calma nas termas!
```

## Inglês (EUA) — en-US

**Nome do app** (26/30)
```text
CapiTermas: Capybara Logic
```

**Descrição curta** (78/80)
```text
One capybara per row, column and pool, none touching. Pure logic, no guessing!
```

**Descrição completa** (1413/4000)
```text
Welcome to the capybara hot springs! In CapiTermas, every puzzle is a board split into colorful thermal pools, and your job is to seat the capybaras for a peaceful soak.

HOW TO PLAY
• One capybara in every row, every column and every pool.
• Capybaras never touch, not even diagonally: each one wants its own space.
• Stones fill a square: no capybara can sit there.
• Oranges show a number: how many capybaras are in the squares around them.

PURE LOGIC, NO GUESSING
Every puzzle has exactly one solution, and you can always reach it just by thinking. No puzzle makes you guess: when you are stuck, there is always a deduction waiting to be found.

HINTS THAT TEACH
Stuck? A hint does not just hand you the answer: it shows the next right square and explains the reasoning, so you learn the trick and use it in later puzzles.

3 HOT WATER DROPS
Each puzzle starts with 3 drops. Put a capybara where it does not belong? You lose a drop. Take your time and try to finish without losing any.

60 PUZZLES AND A DAILY PUZZLE
The campaign has 60 puzzles that slowly introduce bigger boards, stones and oranges. And every day brings a new puzzle to keep your mind sharp.

MADE TO RELAX
Warm colors, steam rising from the pools and adorable capybaras. Play at your own pace, with no timer and no internet needed. Your progress is saved on your device, no sign-up.

Grab a towel and come think calmly at the hot springs!
```

## Espanhol (América Latina) — es-419

**Nome do app** (29/30)
```text
CapiTermas: Lógica y Capibara
```

**Descrição curta** (77/80)
```text
Un capibara por fila, columna y piscina, sin tocarse. ¡Solo lógica, sin azar!
```

**Descrição completa** (1501/4000)
```text
¡Bienvenido a las termas de los capibaras! En CapiTermas, cada nivel es un tablero dividido en piscinas termales de colores, y tu misión es acomodar a los capibaras para un baño tranquilo.

CÓMO SE JUEGA
• Un capibara en cada fila, en cada columna y en cada piscina.
• Los capibaras no se tocan, ni en diagonal: cada uno quiere su espacio.
• Las piedras ocupan la casilla: ahí no entra ningún capibara.
• Las naranjas muestran un número: cuántos capibaras hay en las casillas de alrededor.

PURA LÓGICA, SIN ADIVINAR
Cada nivel tiene una única solución, y siempre se llega a ella solo pensando. Ningún nivel te obliga a adivinar: si te atascas, siempre hay una deducción esperando a ser descubierta.

PISTAS QUE ENSEÑAN
¿Atascado? La pista no te da la respuesta servida: muestra la siguiente casilla correcta y explica el razonamiento, para que aprendas el truco y lo uses en los próximos niveles.

3 GOTAS DE AGUA CALIENTE
Cada nivel empieza con 3 gotas. ¿Pusiste un capibara donde no iba? Pierdes una gota. Juega con calma e intenta terminar sin perder ninguna.

60 NIVELES Y UN DESAFÍO DEL DÍA
La campaña tiene 60 niveles que presentan poco a poco tableros más grandes, piedras y naranjas. Y cada día hay un desafío nuevo para mantener la mente despierta.

PARA RELAJARSE
Colores cálidos, vapor que sube de las piscinas y capibaras adorables. Juega a tu ritmo, sin reloj y sin internet. Tu progreso se guarda en tu dispositivo, sin registro.

¡Toma tu toalla y ven a pensar con calma en las termas!
```

## Notas da versão

Ficam em `distribution/whatsnew/whatsnew-<idioma>` (até 500 caracteres) e
são enviadas pelo workflow **Android: Play Store**.
