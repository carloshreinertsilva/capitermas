// Tira as capturas de tela do jogo de verdade (build web) com o Playwright.
//
// Não rode direto: use `python tool/gerar_capturas.py`, que compila o jogo,
// sobe o servidor local, chama este script e depois monta as imagens finais.
//
// Uso: node tool/capturas_navegador.js <endereço> <pasta de saída>
//        <fases.json> <passos.json>
// O Playwright NÃO é dependência do projeto: fica numa pasta à parte, e o
// gerar_capturas.py passa o caminho em NODE_PATH.

const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const [endereco, saida, arquivoDeFases, arquivoDePassos] = process.argv.slice(2);
const fases = JSON.parse(fs.readFileSync(arquivoDeFases, 'utf8'));
// Passos lógicos da fase (saída de tool/passos_da_fase.dart).
const passos = JSON.parse(fs.readFileSync(arquivoDePassos, 'utf8'));

// Tamanhos de tela (em pontos) e fator 3: Play = 1080×1920, App Store
// 6,7"/6,9" = 1290×2796.
const APARELHOS = {
  play: { width: 360, height: 640 },
  'app-store': { width: 430, height: 932 },
};
const IDIOMAS = { 'pt-BR': 'pt', 'en-US': 'en', 'es-419': 'es' };

// Fase da campanha usada na partida, na dica e na vitória: 8×8 com pedras e
// laranjas. As anteriores aparecem como concluídas.
const FASE = 39;

const espera = (ms) => new Promise((r) => setTimeout(r, ms));

function dataISO(d) {
  const z = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())}`;
}

/** Progresso salvo (shared_preferences na web = localStorage "flutter.*"). */
function progresso(idioma) {
  const concluidas = {};
  for (let i = 1; i < FASE; i++) {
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

async function novaPagina(navegador, aparelho, idioma) {
  const ctx = await navegador.newContext({
    viewport: APARELHOS[aparelho],
    deviceScaleFactor: 3,
    isMobile: true,
    hasTouch: false,
  });
  const dados = progresso(idioma);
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
  await botao(page, /^(Jogar|Play|Jugar)/).waitFor({ timeout: 30000 });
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

/** Dois toques rápidos: põe a capivara. */
async function porCapivara(page, l, c) {
  const { x, y } = await centro(casa(page, l, c));
  await page.mouse.click(x, y);
  await espera(60);
  await page.mouse.click(x, y);
  await espera(450);
}

/** Um toque: põe a onda (marca de vazia). */
async function porOnda(page, l, c) {
  const { x, y } = await centro(casa(page, l, c));
  await page.mouse.click(x, y);
  await espera(420);
}

async function abrirFase(page) {
  await botao(page, /^(Jogar|Play|Jugar)/).click();
  await casa(page, 0, 0).waitFor({ timeout: 15000 });
  await espera(700);
}

/**
 * Tabuleiro "no meio da partida": as capivaras e ondas dos [k] primeiros
 * passos lógicos (a ordem da dica do jogo) mais as ondas em volta de cada
 * capivara, como um jogador costuma marcar. Assim a próxima dica pedida é
 * exatamente o passo k.
 */
function jogadaParcial(p, passos, k) {
  const n = p.n;
  const bloqueada = (x) =>
    (p.p || []).includes(x) || (p.l || []).some((l) => l[0] === x);
  const capis = new Set();
  const ondas = new Set();
  for (const passo of passos.slice(0, k)) {
    for (const x of passo.colocar) capis.add(x);
    for (const x of passo.eliminar) ondas.add(x);
  }
  for (const x of capis) {
    const l = Math.floor(x / n);
    const c = x % n;
    for (let dl = -1; dl <= 1; dl++) {
      for (let dc = -1; dc <= 1; dc++) {
        const ll = l + dl;
        const cc = c + dc;
        if ((dl || dc) && ll >= 0 && cc >= 0 && ll < n && cc < n) {
          ondas.add(ll * n + cc);
        }
      }
    }
  }
  const lc = (x) => [Math.floor(x / n), x % n];
  return {
    capis: [...capis].map(lc),
    ondas: [...ondas]
      .filter((x) => !capis.has(x) && !bloqueada(x))
      .sort((a, b) => a - b)
      .map(lc),
  };
}

/** Passo que a dica vai mostrar: o primeiro com laranja (o mais próprio do
 * CapiTermas) ou, se não houver, o primeiro de cruzamento. */
function passoDaDica(passos) {
  const i = passos.findIndex((x) => /laranja/.test(x.texto));
  if (i >= 0) return i;
  const j = passos.findIndex((x) => x.nivel >= 2);
  return j >= 0 ? j : Math.min(3, passos.length - 1);
}

async function cenaPartida(page, p, passos, k) {
  await abrirFase(page);
  const { capis, ondas } = jogadaParcial(p, passos, k);
  for (const [l, c] of capis) await porCapivara(page, l, c);
  for (const [l, c] of ondas) await porOnda(page, l, c);
}

async function capturar(page, arquivo) {
  // Mouse fora do tabuleiro e animações terminadas.
  await page.mouse.move(1, 1);
  await espera(900);
  await page.screenshot({ path: arquivo });
  console.log('  ' + path.relative(process.cwd(), arquivo));
}

const CENAS = {
  // 1. Partida em andamento.
  async partida(page, p, passos) {
    await cenaPartida(page, p, passos, passoDaDica(passos) + 2);
    await page.evaluate(() => (window.__adiantar = 157000));
    await espera(1200);
  },
  // 2. Dica explicando o raciocínio.
  async dica(page, p, passos) {
    await cenaPartida(page, p, passos, passoDaDica(passos));
    await page.evaluate(() => (window.__adiantar = 203000));
    await botao(page, /^(Dica|Hint|Pista)/).click();
    await espera(900);
  },
  // 3. Lista de fases com estrelas.
  async fases(page) {
    await botao(page, /^(Fases|Levels|Niveles)$/).click();
    await espera(1500);
    // Rola até a fase atual ficar no meio da tela, com as concluídas
    // (e suas estrelas) acima e as ainda fechadas abaixo.
    const alto = page.viewportSize().height;
    const meio = page.viewportSize().width / 2;
    const posicao = () =>
      page.$$eval(
        'flt-semantics',
        (els, fase) => {
          const re = new RegExp(`^(Fase|Level|Nivel) ${fase},`);
          const e = els.find((x) => re.test(x.textContent));
          return e ? e.getBoundingClientRect().top : null;
        },
        FASE,
      );
    for (let i = 0; i < 400; i++) {
      const y = await posicao();
      if (y !== null && y < alto * 0.5) break;
      await page.mouse.move(meio, alto / 2);
      await page.mouse.wheel(0, 40);
      await espera(60);
    }
    await espera(600);
  },
  // 4. Vitória.
  async vitoria(page, p) {
    await abrirFase(page);
    await page.evaluate(() => (window.__adiantar = 0));
    for (let l = 0; l < p.n; l++) {
      if (l === p.n - 1) {
        await page.evaluate(() => (window.__adiantar = 192000));
      }
      await porCapivara(page, l, p.s[l]);
    }
    await page
      .getByRole('button', { name: /^(Próxima fase|Next level|Siguiente nivel)/ })
      .first()
      .waitFor({ timeout: 15000 })
      .catch(() => {});
    await espera(2500);
  },
  // 5. Fase do dia.
  async diaria(page) {
    await botao(page, /^(Fase do dia|Daily Puzzle|Nivel del día)/).click();
    await espera(1800);
  },
  // 6. Início.
  async inicio() {
    await espera(800);
  },
};

const ORDEM = [
  ['01-partida', 'partida'],
  ['02-dica', 'dica'],
  ['03-fases', 'fases'],
  ['04-vitoria', 'vitoria'],
  ['05-fase-do-dia', 'diaria'],
  ['06-inicio', 'inicio'],
];

(async () => {
  const p = fases.fases[FASE - 1];
  const navegador = await chromium.launch();
  // Para refazer só uma parte: CENA=dica APARELHO=play IDIOMA=pt-BR.
  const soCena = process.env.CENA;
  const soAparelho = process.env.APARELHO;
  const soIdioma = process.env.IDIOMA;
  try {
    for (const aparelho of Object.keys(APARELHOS)) {
      if (soAparelho && soAparelho !== aparelho) continue;
      for (const [pasta, idioma] of Object.entries(IDIOMAS)) {
        if (soIdioma && soIdioma !== pasta) continue;
        const dir = path.join(saida, aparelho, pasta);
        fs.mkdirSync(dir, { recursive: true });
        console.log(`${aparelho} ${pasta}`);
        for (const [nome, cena] of ORDEM) {
          if (soCena && soCena !== cena) continue;
          const { ctx, page } = await novaPagina(navegador, aparelho, idioma);
          try {
            await CENAS[cena](page, p, passos);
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
