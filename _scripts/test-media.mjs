import { chromium, firefox } from 'playwright';
import { createServer } from 'node:http';
import { readFile, mkdir } from 'node:fs/promises';
import { extname, join, normalize, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(fileURLToPath(new URL('../src/', import.meta.url)));
const captures = join(root, '..', 'docs', 'capturas');
const types = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.jpg': 'image/jpeg',
  '.png': 'image/png',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.webm': 'video/webm',
  '.mp4': 'video/mp4',
  '.ogg': 'audio/ogg',
  '.mp3': 'audio/mpeg',
};

const server = createServer(async (req, res) => {
  try {
    const url = decodeURIComponent(req.url.split('?')[0]);
    const file = normalize(join(root, url === '/' ? 'html/index.html' : url));
    if (!file.startsWith(root)) throw new Error('Ruta fuera de src');
    const body = await readFile(file);
    res.writeHead(200, { 'Content-Type': types[extname(file)] ?? 'application/octet-stream' });
    res.end(body);
  } catch {
    res.writeHead(404);
    res.end('Not found');
  }
});

await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
const base = `http://127.0.0.1:${server.address().port}`;
await mkdir(captures, { recursive: true });

const devices = [
  { name: 'desktop', viewport: { width: 1440, height: 900 } },
  { name: 'mobile', viewport: { width: 390, height: 844 } },
];
const results = [];

for (const browserType of [chromium, firefox]) {
  const browserName = browserType.name();
  const browser = await browserType.launch();

  for (const device of devices) {
    const context = await browser.newContext({ viewport: device.viewport });
    const page = await context.newPage();
    const errors = [];
    page.on('pageerror', (error) => errors.push(error.message));
    page.on('console', (message) => {
      if (message.type() === 'error') errors.push(message.text());
    });
    page.on('response', (response) => {
      if (response.status() >= 400) errors.push(`${response.status()} ${response.url()}`);
    });

    await page.goto(`${base}/html/index.html`, { waitUntil: 'networkidle' });
    await page.locator('video').scrollIntoViewIfNeeded();
    await page.waitForFunction(() => {
      const video = document.querySelector('video');
      return video && video.readyState >= 1;
    });

    const videoState = await page.locator('video').evaluate((video) => ({
      controls: video.controls,
      currentSrc: video.currentSrc.split('/').pop(),
      readyState: video.readyState,
      error: video.error?.message ?? null,
      webm: video.canPlayType('video/webm; codecs="vp9"'),
    }));

    await page.screenshot({
      path: join(captures, `${browserName}-${device.name}-index.png`),
      fullPage: device.name === 'desktop',
    });

    await page.goto(`${base}/html/login.html`, { waitUntil: 'networkidle' });
    await page.locator('audio').scrollIntoViewIfNeeded();
    await page.waitForFunction(() => {
      const audio = document.querySelector('audio');
      return audio && audio.readyState >= 1;
    });

    const audioState = await page.locator('audio').evaluate((audio) => ({
      controls: audio.controls,
      currentSrc: audio.currentSrc.split('/').pop(),
      readyState: audio.readyState,
      error: audio.error?.message ?? null,
      ogg: audio.canPlayType('audio/ogg; codecs="vorbis"'),
    }));

    if (device.name === 'desktop') {
      await page.screenshot({
        path: join(captures, `${browserName}-${device.name}-login.png`),
        fullPage: true,
      });
    }

    const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
    const images = await page.evaluate(() =>
      [...document.querySelectorAll('img')].filter((img) => !img.complete || img.naturalWidth === 0).length
    );

    results.push({ browser: browserName, device: device.name, videoState, audioState, brokenImages: images, horizontalOverflow: overflow, errors });
    await context.close();
  }

  await browser.close();
}

await new Promise((resolve) => server.close(resolve));
console.log(JSON.stringify(results, null, 2));

const failed = results.some((r) => r.errors.length || r.brokenImages || r.horizontalOverflow ||
  !r.videoState.controls || !r.videoState.readyState || r.videoState.error ||
  !r.audioState.controls || !r.audioState.readyState || r.audioState.error);
if (failed) process.exitCode = 1;
