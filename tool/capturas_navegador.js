// Tira as capturas de tela do jogo de verdade (build web) com o Playwright.
//
// Não rode direto: use `python tool/gerar_capturas.py`, que compila o jogo,
// sobe o servidor local, chama este script e depois monta as imagens finais.
//
// Uso: node tool/capturas_navegador.js <endereço> <pasta de saída>
//        <fases.json> <pasta dos passos> <idiomas>
// <idiomas> é a lista de pastas separada por vírgula (pt-BR,en-US,...).
// O Playwright NÃO é dependência do projeto: fica numa pasta à parte, e o
// gerar_capturas.py passa o caminho em NODE_PATH.

const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const [endereco, saida, arquivoDeFases, pastaDosPassos, listaDeIdiomas] =
  process.argv.slice(2);
const fases = JSON.parse(fs.readFileSync(arquivoDeFases, 'utf8'));

// Tamanhos de tela (em pontos) e fator 3: Play = 1080×1920, App Store
// 6,7"/6,9" = 1290×2796.
const APARELHOS = {
  play: { width: 360, height: 640 },
  'app-store': { width: 430, height: 932 },
};

// Pasta das capturas (como as lojas chamam o idioma) → código do jogo
// (lib/l10n/idioma.dart).
const CODIGOS = {
  'pt-BR': 'pt',
  'en-US': 'en',
  'es-419': 'es',
  'fr-FR': 'fr',
  'de-DE': 'de',
  'it-IT': 'it',
};
const IDIOMAS = (listaDeIdiomas || Object.keys(CODIGOS).join(','))
  .split(',')
  .map((x) => x.trim())
  .filter(Boolean);
for (const i of IDIOMAS) {
  if (!CODIGOS[i]) throw new Error(`Idioma desconhecido: ${i}`);
}

// Rótulos dos botões nos seis idiomas (lib/l10n/), para achá-los pela
// árvore de acessibilidade.
const JOGAR = /^(Jogar|Play|Jugar|Jouer|Spielen|Gioca)/;
const FASES = /^(Fases|Levels|Niveles|Niveaux|Level|Livelli)$/;
const DIARIA =
  /^(Fase do dia|Daily Puzzle|Nivel del día|Défi du jour|Tagesrätsel|Sfida del giorno)/;
const PROXIMA =
  /^(Próxima fase|Next level|Siguiente nivel|Niveau suivant|Nächstes Level|Livello successivo)/;

// Fase da campanha usada na vitória e no progresso das outras telas: 8×8
// com pedras e laranjas. As anteriores aparecem como concluídas.
const FASE = 39;
// Fase da partida em andamento: 7×7 com pedras. Sem laranjas porque, no
// celular de 360 pontos, o lembrete da regra das laranjas não cabe em
// francês e alemão e termina em reticências.
const FASE_PARTIDA = 26;
// Fase da legenda dos toques (ela só aparece nas fases 1 a 3).
const FASE_TOQUES = 3;

const espera = (ms) => new Promise((r) => setTimeout(r, ms));

function dataISO(d) {
  const z = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())}`;
}

/** Progresso salvo (shared_preferences na web = localStorage "flutter.*"):
 * fases 1 a [ate]-1 concluídas. */
function progresso(idioma, ate) {
  const concluidas = {};
  for (let i = 1; i < ate; i++) {
    // Estrelas variadas, para a lista parecer de alguém jogando de verdade.
    const e = i % 7 === 3 ? 2 : i % 11 === 6 ? 1 : 3;
    concluidas[i] = { t: 50000 + ((i * 7919) % 120000), e };
  }
  // Fase do dia feita nos 4 dias anteriores (sequência de dias).
  const diarias = {};
  const hoje = new Date();
  for (let k = 1; k <= 4; k++) {
    const d = new Date(hoje);
    d.setDate(hoje.getDate() - k);
    diarias[dataISO(d)] = { t: 90000 + k * 13000, e: k === 2 ? 2 : 3 };
  }
  const js = (v) => JSON.stringify(v);
  return {
    'flutter.fases': js(js(concluidas)),
    'flutter.diarias': js(js(diarias)),
    'flutter.laranjas': '960',
    'flutter.dicas': '3',
    'flutter.tutoriais': js(['regras', 'pedra', 'laranja']),
    'flutter.idioma': js(idioma),
    'flutter.marcar_automatico': 'false',
    'flutter.som': 'false',
  };
}

// Navegador de iPhone: o Flutter na web decide a plataforma
// (defaultTargetPlatform) pelo navigator.platform e pelo userAgent; assim a
// loja mostra os textos da Apple, não os do Google Play.
const SAFARI_IPHONE =
  'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 ' +
  '(KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1';

async function novaPagina(navegador, aparelho, idioma, ate, iphone = false) {
  const ctx = await navegador.newContext({
    viewport: APARELHOS[aparelho],
    deviceScaleFactor: 3,
    isMobile: true,
    hasTouch: false,
    ...(iphone ? { userAgent: SAFARI_IPHONE } : {}),
  });
  if (iphone) {
    await ctx.addInitScript(() => {
      Object.defineProperty(Navigator.prototype, 'platform', {
        get: () => 'iPhone',
      });
    });
  }
  const dados = progresso(idioma, ate);
  await ctx.addInitScript((dados) => {
    // Progresso pré-carregado só na primeira abertura.
    if (!localStorage.getItem('flutter.idioma')) {
      for (const [k, v] of Object.entries(dados)) localStorage.setItem(k, v);
    }
    // Relógio adiantável: o cronômetro da partida mostra um tempo
    // plausível sem esperar minutos de verdade.
    window.__adiantar = 0;
    const agoraReal = Date.now.bind(Date);
    Date.now = () => agoraReal() + window.__adiantar;
  }, dados);
  const page = await ctx.newPage();
  await page.goto(endereco);
  await botao(page, JOGAR).waitFor({ timeout: 30000 });
  await espera(800);
  return { ctx, page };
}

const botao = (page, nome) => page.getByRole('button', { name: nome }).first();

/** Casa (linha, coluna) a partir de 0. */
function casa(page, l, c) {
  return page
    .locator('flt-semantics')
    .filter({ hasText: new RegExp(`^casa L${l + 1} C${c + 1} `) })
    .last();
}

async function centro(loc) {
  const b = await loc.boundingBox();
  return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
}

/** Dois toques rápidos: acha a capivara (só em casa certa: casa errada
 * custa uma lupa). */
async function porCapivara(page, l, c) {
  const { x, y } = await centro(casa(page, l, c));
  await page.mouse.click(x, y);
  await espera(60);
  await page.mouse.click(x, y);
  await espera(450);
}

/** Um toque: deixa a folhinha ("aqui não tem capi"). */
async function porFolhinha(page, l, c) {
  const { x, y } = await centro(casa(page, l, c));
  await page.mouse.click(x, y);
  await espera(420);
}

async function abrirFase(page) {
  await botao(page, JOGAR).click();
  await casa(page, 0, 0).waitFor({ timeout: 15000 });
  await espera(700);
}

/**
 * Tabuleiro "no meio da partida": as capivaras e folhinhas dos [k]
 * primeiros passos lógicos (a ordem da dica do jogo) mais as folhinhas em
 * volta de cada capivara, como um jogador costuma marcar.
 */
function jogadaParcial(p, passos, k) {
  const n = p.n;
  const bloqueada = (x) =>
    (p.p || []).includes(x) || (p.l || []).some((l) => l[0] === x);
  const capis = new Set();
  const folhas = new Set();
  for (const passo of passos.slice(0, k)) {
    for (const x of passo.colocar) capis.add(x);
    for (const x of passo.eliminar) folhas.add(x);
  }
  for (const x of capis) {
    const l = Math.floor(x / n);
    const c = x % n;
    for (let dl = -1; dl <= 1; dl++) {
      for (let dc = -1; dc <= 1; dc++) {
        const ll = l + dl;
        const cc = c + dc;
        if ((dl || dc) && ll >= 0 && cc >= 0 && ll < n && cc < n) {
          folhas.add(ll * n + cc);
        }
      }
    }
  }
  const lc = (x) => [Math.floor(x / n), x % n];
  return {
    capis: [...capis].map(lc),
    folhas: [...folhas]
      .filter((x) => !capis.has(x) && !bloqueada(x))
      .sort((a, b) => a - b)
      .map(lc),
  };
}

/** Quantos passos lógicos até a partida ter [capis] capivaras achadas. */
function passosAte(passos, capis) {
  let total = 0;
  for (let i = 0; i < passos.length; i++) {
    total += passos[i].colocar.length;
    if (total >= capis) return i + 1;
  }
  return passos.length;
}

async function cenaPartida(page, p, passos, k) {
  await abrirFase(page);
  const { capis, folhas } = jogadaParcial(p, passos, k);
  for (const [l, c] of capis) await porCapivara(page, l, c);
  for (const [l, c] of folhas) await porFolhinha(page, l, c);
}

async function capturar(page, arquivo) {
  // Mouse fora do tabuleiro e animações terminadas.
  await page.mouse.move(1, 1);
  await espera(900);
  await page.screenshot({ path: arquivo });
  console.log('  ' + path.relative(process.cwd(), arquivo));
}

const passosDe = (fase) =>
  JSON.parse(
    fs.readFileSync(path.join(pastaDosPassos, `passos-${fase}.json`), 'utf8'),
  );

// Cada cena: [arquivo, até que fase o progresso vai, o que fazer].
const CENAS = [
  // 1. Partida em andamento: capivaras achadas e folhinhas.
  [
    '01-partida',
    FASE_PARTIDA,
    async (page) => {
      const p = fases.fases[FASE_PARTIDA - 1];
      const passos = passosDe(FASE_PARTIDA);
      await cenaPartida(page, p, passos, passosAte(passos, 4));
      await page.evaluate(() => (window.__adiantar = 157000));
      await espera(1200);
    },
  ],
  // 2. Legenda "1 toque / 2 toques" (fase 3, com duas capivaras achadas).
  [
    '02-toques',
    FASE_TOQUES,
    async (page) => {
      const p = fases.fases[FASE_TOQUES - 1];
      const passos = passosDe(FASE_TOQUES);
      await cenaPartida(page, p, passos, passosAte(passos, 2));
      await page.evaluate(() => (window.__adiantar = 48000));
      await espera(1200);
    },
  ],
  // 3. Vitória ("Achou todos!").
  [
    '03-vitoria',
    FASE,
    async (page) => {
      const p = fases.fases[FASE - 1];
      await abrirFase(page);
      await page.evaluate(() => (window.__adiantar = 0));
      for (let l = 0; l < p.n; l++) {
        if (l === p.n - 1) {
          await page.evaluate(() => (window.__adiantar = 192000));
        }
        await porCapivara(page, l, p.s[l]);
      }
      await botao(page, PROXIMA)
        .waitFor({ timeout: 15000 })
        .catch(() => {});
      await espera(2500);
    },
  ],
  // 4. Lista de fases, do começo: os grupos Quintal, Jardim...
  [
    '04-fases',
    FASE,
    async (page) => {
      await botao(page, FASES).click();
      await espera(1800);
    },
  ],
  // 5. Fase do dia.
  [
    '05-fase-do-dia',
    FASE,
    async (page) => {
      await botao(page, DIARIA).click();
      await espera(1800);
    },
  ],
  // 6. Início.
  [
    '06-inicio',
    FASE,
    async () => {
      await espera(800);
    },
  ],
];

// Botão da loja no início (rótulo de tr('Loja') nos seis idiomas).
const LOJA = /^(Loja|Shop|Tienda|Boutique|Negozio)$/;

/**
 * Captura crua da tela da Loja (sem moldura nem frase), para a revisão das
 * compras na App Store: iPhone de 6,9" (1290×2796), no idioma [pasta].
 * Num build com TESTE=true a loja é a simulada, com os preços de exemplo.
 */
async function capturarLoja(navegador, pasta, arquivo) {
  const { ctx, page } = await novaPagina(
    navegador,
    'app-store',
    CODIGOS[pasta],
    FASE,
    true,
  );
  try {
    await botao(page, LOJA).click();
    await espera(2500);
    fs.mkdirSync(path.dirname(arquivo), { recursive: true });
    await capturar(page, arquivo);
  } finally {
    await ctx.close();
  }
}

(async () => {
  const navegador = await chromium.launch();
  // Só a tela da Loja para a revisão: REVISAO=<arquivo .png> (o idioma é
  // o primeiro da lista).
  const revisao = process.env.REVISAO;
  // Para refazer só uma parte: CENA=02-toques APARELHO=play.
  const soCena = process.env.CENA;
  const soAparelho = process.env.APARELHO;
  try {
    if (revisao) {
      await capturarLoja(navegador, IDIOMAS[0], revisao);
      return;
    }
    for (const aparelho of Object.keys(APARELHOS)) {
      if (soAparelho && soAparelho !== aparelho) continue;
      for (const pasta of IDIOMAS) {
        const dir = path.join(saida, aparelho, pasta);
        fs.mkdirSync(dir, { recursive: true });
        console.log(`${aparelho} ${pasta}`);
        for (const [nome, ate, cena] of CENAS) {
          if (soCena && soCena !== nome) continue;
          const { ctx, page } = await novaPagina(
            navegador,
            aparelho,
            CODIGOS[pasta],
            ate,
          );
          try {
            await cena(page);
            await capturar(page, path.join(dir, `${nome}.png`));
          } finally {
            await ctx.close();
          }
        }
      }
    }
  } finally {
    await navegador.close();
  }
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
