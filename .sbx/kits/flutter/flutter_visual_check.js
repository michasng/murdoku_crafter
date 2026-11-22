const http = require('node:http');
const fs = require('node:fs/promises');
const path = require('node:path');
const { parseArgs } = require('node:util');
const { chromium } = require('/opt/flutter-visual/node_modules/playwright-core');

const CONTENT_TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.mjs': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.css': 'text/css',
  '.png': 'image/png',
};
const DEFAULT_CONTENT_TYPE = 'application/octet-stream';
const CHROMIUM_PATH = '/usr/local/bin/chromium';
const CHROMIUM_ARGS = ['--no-sandbox', '--use-gl=swiftshader', '--enable-unsafe-swiftshader'];
const TIMEOUT_MILLISECONDS = 60000;

const { values: options } = parseArgs({
  options: {
    'build-dir': { type: 'string', default: 'build/web' },
    click: { type: 'string', multiple: true, default: [] },
    screenshot: { type: 'string', default: '/tmp/screenshot.png' },
    width: { type: 'string', default: '800' },
    height: { type: 'string', default: '600' },
  },
});

const rootDirectory = path.resolve(options['build-dir']);

async function serveFile(request, response) {
  const requestPath = new URL(request.url, 'http://localhost').pathname;
  const filePath = path.join(rootDirectory, requestPath === '/' ? 'index.html' : requestPath);
  if (!filePath.startsWith(rootDirectory)) {
    response.writeHead(403).end();
    return;
  }
  try {
    const content = await fs.readFile(filePath);
    const contentType = CONTENT_TYPES[path.extname(filePath)] ?? DEFAULT_CONTENT_TYPE;
    response.writeHead(200, { 'content-type': contentType }).end(content);
  } catch {
    response.writeHead(404).end();
  }
}

async function printSemantics(page) {
  const lines = await page.locator('flt-semantics').allInnerTexts();
  console.log(lines.join('\n'));
}

async function main() {
  const server = http.createServer(serveFile);
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const browser = await chromium.launch({ executablePath: CHROMIUM_PATH, args: CHROMIUM_ARGS });
  try {
    const page = await browser.newPage({
      viewport: { width: Number(options.width), height: Number(options.height) },
    });
    await page.goto(`http://127.0.0.1:${server.address().port}/`);
    const placeholder = page.locator('flt-semantics-placeholder');
    await placeholder.waitFor({ state: 'attached', timeout: TIMEOUT_MILLISECONDS });
    await placeholder.evaluate((element) => element.click());
    await page.locator('flt-semantics').first().waitFor({ timeout: TIMEOUT_MILLISECONDS });

    console.log('--- before ---');
    await printSemantics(page);
    for (const label of options.click) {
      await page.getByRole('button', { name: label }).first().click();
    }
    if (options.click.length > 0) {
      console.log('--- after ---');
      await printSemantics(page);
    }
    await page.screenshot({ path: options.screenshot });
    console.log(`screenshot: ${options.screenshot}`);
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
