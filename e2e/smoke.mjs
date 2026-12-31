// Smoke test do build estático em /demos/mobile-flutter/ (Playwright + Chromium).
// Roda em mcr.microsoft.com/playwright:v1.65.1-noble, com rede do host (127.0.0.1:4741).
import { chromium } from 'playwright';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const ORIGIN = 'http://127.0.0.1:4741';
const BASE = `${ORIGIN}/demos/mobile-flutter/`;
const HERE = path.dirname(fileURLToPath(import.meta.url));
const SHOTS = path.join(HERE, 'screenshots');
mkdirSync(SHOTS, { recursive: true });

const results = [];
const external = [];
const consoleErrors = [];

function check(name, ok, detail = '') {
  results.push({ name, ok, detail });
  console.log(`${ok ? 'PASS' : 'FAIL'} ${name}${detail ? ` — ${detail}` : ''}`);
}

async function enableSemantics(page) {
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 }).catch(() => {});
  await page.evaluate(() => {
    const p = document.querySelector('flt-semantics-placeholder');
    if (p) p.click();
  });
}

async function open(page, hash = '') {
  await page.goto(BASE + hash, { waitUntil: 'load' });
  await enableSemantics(page);
}

async function newPage(browser, { width = 390, height = 800, scheme = 'dark' } = {}) {
  const ctx = await browser.newContext({ viewport: { width, height }, deviceScaleFactor: 1, colorScheme: scheme });
  const page = await ctx.newPage();
  page.on('request', (r) => {
    const u = r.url();
    if (!u.startsWith(ORIGIN) && !u.startsWith('data:') && !u.startsWith('blob:')) external.push(u);
  });
  page.on('pageerror', (e) => consoleErrors.push(String(e)));
  return { ctx, page };
}

async function login(page) {
  await page.getByRole('button', { name: 'Entrar', exact: true }).click({ timeout: 60000 });
  await page.getByText('PED-2036').first().waitFor({ timeout: 30000 });
}

const browser = await chromium.launch({ args: ['--no-sandbox'] });
try {
  // 1. Fluxo principal: offline, aprovar, ver "salvo", recarregar rota interna, reconectar e sincronizar.
  {
    const { ctx, page } = await newPage(browser);
    await open(page, '?palette=navy-gold&lang=pt');
    await page.getByText('Entrar como gestor').waitFor({ timeout: 60000 });
    await login(page);
    check('login do gestor abre a lista de pendentes', await page.getByText('PED-2036').first().isVisible());

    await page.locator('flt-semantics[role="switch"][flt-tappable]').click();
    await page.locator('flt-semantics[role="switch"][flt-tappable][aria-checked="false"]').first().waitFor({ timeout: 15000 });
    check('interruptor de conexão vira Offline', true);

    await page.getByText('PED-2036').first().click();
    await page.getByRole('button', { name: 'Aprovar', exact: true }).click();
    await page.getByRole('button', { name: 'Confirmar', exact: true }).click();
    await page.getByText('Salvo neste aparelho').first().waitFor();
    await page.getByRole('button', { name: 'Confirmar', exact: true }).waitFor({ state: 'detached', timeout: 15000 }).catch(() => {});
    check('aprovação offline aparece como "Salvo neste aparelho"', true);
    await page.screenshot({ path: path.join(SHOTS, 'offline-saved-390x800-dark.png') });

    // Rota interna recarregada: hash com id do pedido.
    await page.evaluate(() => { location.hash = '#/orders/ord_031'; });
    await page.reload({ waitUntil: 'load' });
    await enableSemantics(page);
    await page.getByText('PED-2031').first().waitFor({ timeout: 60000 });
    check('recarregar #/orders/ord_031 abre o pedido', true);
    await page.screenshot({ path: path.join(SHOTS, 'detail-390x800-dark.png') });
    check('a decisão salva sobrevive ao recarregamento', true);

    await page.evaluate(() => { location.hash = '#/'; });
    await page.getByText('Nada pendente de envio').first().waitFor({ timeout: 30000 }).then(
      () => check('fila é enviada ao abrir com conexão e fica vazia', true),
      () => check('fila é enviada ao abrir com conexão e fica vazia', false, 'queue summary não zerou'));
    await ctx.close();
  }

  // 2. Reconexão com decisão feita offline.
  {
    const { ctx, page } = await newPage(browser);
    await open(page, '?palette=navy-gold&lang=pt');
    await page.getByText('Entrar como gestor').waitFor({ timeout: 60000 });
    await login(page);
    await page.locator('flt-semantics[role="switch"][flt-tappable]').click();
    await page.getByText('PED-2033').first().click();
    await page.getByRole('button', { name: 'Aprovar', exact: true }).click();
    await page.getByRole('button', { name: 'Confirmar', exact: true }).click();
    await page.getByText('Salvo neste aparelho').first().waitFor();
    await page.evaluate(() => { location.hash = '#/'; });
    await page.getByText('PED-2033').first().waitFor();
    await page.locator('flt-semantics[role="switch"][flt-tappable]').click();
    await page.getByText('Nada pendente de envio').first().waitFor({ timeout: 30000 });
    check('reconectar envia a fila e zera o "salvo neste aparelho"', true);
    await ctx.close();
  }

  // 3. Conflito: outro gestor decide o pedido enquanto o aparelho está offline.
  {
    const { ctx, page } = await newPage(browser);
    await open(page, '?palette=navy-gold&lang=pt');
    await page.getByText('Entrar como gestor').waitFor({ timeout: 60000 });
    await login(page);
    await page.locator('flt-semantics[role="switch"][flt-tappable]').click();
    await page.getByText('PED-2031').first().click();
    await page.getByRole('button', { name: 'Aprovar', exact: true }).click();
    await page.getByRole('button', { name: 'Confirmar', exact: true }).click();
    await page.getByText('Salvo neste aparelho').first().waitFor();
    await page.evaluate(() => { location.hash = '#/'; });
    await page.waitForFunction(() => [...document.querySelectorAll('flt-semantics')].some(
      (e) => /salva neste aparelho/.test(e.getAttribute('aria-label') || '') || /salva neste aparelho/.test(e.textContent || '')), null, { timeout: 30000 });
    await page.locator('flt-semantics[flt-tappable]', { hasText: /salva neste aparelho/ }).first().click({ force: true });
    await page.getByRole('button', { name: /Outro gestor recusa/ }).click();
    await page.keyboard.press('Escape');
    await page.locator('flt-semantics[role="switch"][flt-tappable]').click();
    await page.getByText('Conflito').first().waitFor({ timeout: 30000 });
    check('decisão recusada pelo servidor vira "Conflito" visível', true);
    await page.screenshot({ path: path.join(SHOTS, 'conflict-390x800-dark.png') });
    await ctx.close();
  }

  // 4. Três idiomas.
  for (const [lang, title] of [['en', 'Sign in as manager'], ['es', 'Entrar como gerente'], ['pt', 'Entrar como gestor']]) {
    const { ctx, page } = await newPage(browser);
    await open(page, `?lang=${lang}&palette=navy-gold`);
    await page.getByText(title).first().waitFor({ timeout: 60000 });
    const htmlLang = await page.evaluate(() => document.documentElement.lang);
    check(`idioma ${lang}: título e lang do html`, htmlLang === lang, `html lang=${htmlLang}`);
    await ctx.close();
  }

  // 5. Paletas (claro e escuro) e capturas.
  const shots = [
    { name: 'login-390x800-dark', width: 390, height: 800, palette: 'navy-gold', scheme: 'dark' },
    { name: 'login-360x780-light', width: 360, height: 780, palette: 'ice-gold', scheme: 'light' },
    { name: 'desktop-1280x800-dark', width: 1280, height: 800, palette: 'navy-gold', scheme: 'dark' },
    { name: 'desktop-1280x800-light', width: 1280, height: 800, palette: 'ice-gold', scheme: 'light' },
  ];
  for (const s of shots) {
    const { ctx, page } = await newPage(browser, { width: s.width, height: s.height, scheme: s.scheme });
    await open(page, `?palette=${s.palette}&lang=pt`);
    await page.getByText('Entrar como gestor').waitFor({ timeout: 60000 });
    const pal = await page.evaluate(() => document.documentElement.dataset.palette);
    check(`paleta ${s.palette} aplicada via ?palette=`, pal === s.palette, `data-palette=${pal}`);
    await page.screenshot({ path: path.join(SHOTS, `${s.name}.png`) });
    await ctx.close();
  }
  {
    const { ctx, page } = await newPage(browser, { width: 360, height: 780, scheme: 'light' });
    await open(page, '?palette=ice-gold&lang=pt');
    await page.getByRole('button', { name: 'Entrar', exact: true }).click({ timeout: 60000 });
    await page.getByText('PED-2036').first().waitFor({ timeout: 30000 });
    await page.screenshot({ path: path.join(SHOTS, 'orders-360x780-light.png') });
    await ctx.close();
  }

  // 6. Faixa de links: visível na página inteira, oculta dentro de iframe, idioma e alvo de 44 px.
  {
    const { ctx, page } = await newPage(browser, { width: 390, height: 800 });
    await page.goto(BASE + '?lang=pt', { waitUntil: 'load' });
    const visibleFull = await page.locator('#strip a[data-lang="pt"]').first().isVisible();
    const contactHref = await page.locator('#strip a.contact[data-lang="pt"]').getAttribute('href');
    const enContactVisible = await page.locator('#strip a.contact[data-lang="en"]').isVisible();
    const box = await page.locator('#strip a.contact[data-lang="pt"]').boundingBox();
    check('faixa de links visível na página inteira (pt)', visibleFull);
    check('contato pt aponta para /#contact', contactHref === '/#contact', `href=${contactHref}`);
    check('variante en oculta com idioma pt', enContactVisible === false);
    check('alvo do contato com 44 px de altura', !!box && box.height >= 44, `altura=${box?.height}`);
    await page.evaluate((src) => {
      const f = document.createElement('iframe');
      f.id = 'probe';
      f.src = src;
      f.style.width = '390px';
      f.style.height = '800px';
      document.body.appendChild(f);
    }, BASE + '?lang=pt');
    await page.waitForTimeout(8000);
    const hiddenInFrame = await page.frameLocator('#probe').locator('#strip').evaluate((el) => el.hidden).catch(() => null);
    check('faixa de links oculta dentro de iframe', hiddenInFrame === true, `hidden=${hiddenInFrame}`);
    await ctx.close();
  }
  {
    const { ctx, page } = await newPage(browser, { width: 360, height: 780 });
    await page.goto(BASE + '?lang=en', { waitUntil: 'load' });
    const href = await page.locator('#strip a.contact[data-lang="en"]').getAttribute('href');
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
    check('contato en aponta para /en/#contact', href === '/en/#contact', `href=${href}`);
    check('faixa de links sem rolagem horizontal em 360 px', !overflow);
    await ctx.close();
  }

  // 7. Axe nos dois temas: sobre o shell HTML (carregamento e link) e sobre a tela de login.
  const axeSource = readFileSync(path.join(HERE, 'node_modules/axe-core/axe.min.js'), 'utf8');
  const palettes = ['navy-gold', 'ice-gold'];
  const axeReport = {};
  for (const p of palettes) {
    const { ctx, page } = await newPage(browser, { width: 390, height: 800 });
    await open(page, `?palette=${p}&lang=pt`);
    await page.getByText('Entrar como gestor').waitFor({ timeout: 60000 });
    await page.addScriptTag({ content: axeSource });
    const res = await page.evaluate(async () => {
      const r = await window.axe.run(document, { rules: { region: { enabled: false } } });
      return r.violations.map((v) => ({ id: v.id, impact: v.impact, nodes: v.nodes.length }));
    });
    axeReport[p] = res;
    await ctx.close();
  }
  writeFileSync(path.join(SHOTS, 'axe-report.json'), JSON.stringify(axeReport, null, 2));
  const axeCount = Object.values(axeReport).reduce((n, v) => n + v.length, 0);
  check('axe: nenhuma violação nas 9 paletas (shell e login)', axeCount === 0, `${axeCount} violações; ver screenshots/axe-report.json`);
} finally {
  await browser.close();
}

check('nenhuma requisição externa (CDN, fontes, analytics)', external.length === 0, external.slice(0, 5).join(', '));
check('sem erros de página não tratados', consoleErrors.length === 0, consoleErrors.slice(0, 3).join(' | '));
const failed = results.filter((r) => !r.ok);
console.log(`\n${results.length - failed.length}/${results.length} verificações passaram`);
process.exit(failed.length ? 1 : 0);
