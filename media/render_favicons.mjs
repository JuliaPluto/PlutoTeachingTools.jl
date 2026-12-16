// Renders the PNG and ICO fallbacks from images/favicon.svg.
// Usage: node render_favicons.mjs   (run from media/; writes ../images and ../docs/src/assets)
import { chromium } from 'playwright';
import fs from 'fs';
import path from 'path';

const root = path.resolve(import.meta.dirname, '..');
const svg = fs.readFileSync(path.join(root, 'images', 'favicon.svg'), 'utf8');
const browser = await chromium.launch();

async function png(size, { background = null, padding = 0 } = {}) {
  const page = await browser.newPage({ viewport: { width: size, height: size } });
  const inner = size - 2 * padding;
  await page.setContent(`<body style="margin:0;background:${background ?? 'transparent'};display:flex;align-items:center;justify-content:center;height:${size}px">`
    + `<div style="width:${inner}px;height:${inner}px">${svg.replace('<svg ', '<svg width="100%" height="100%" ')}</div>`);
  const buf = await page.screenshot({ omitBackground: background === null });
  await page.close();
  return buf;
}

// ICO files can embed PNG images directly.
function ico(images) {
  const header = Buffer.alloc(6);
  header.writeUInt16LE(1, 2);
  header.writeUInt16LE(images.length, 4);
  let offset = 6 + 16 * images.length;
  const entries = images.map(({ size, data }) => {
    const e = Buffer.alloc(16);
    e.writeUInt8(size, 0); e.writeUInt8(size, 1);
    e.writeUInt16LE(1, 4); e.writeUInt16LE(32, 6);
    e.writeUInt32LE(data.length, 8); e.writeUInt32LE(offset, 12);
    offset += data.length;
    return e;
  });
  return Buffer.concat([header, ...entries, ...images.map(i => i.data)]);
}

const sizes = [16, 32, 48];
const icoImages = [];
for (const size of sizes) icoImages.push({ size, data: await png(size) });
fs.writeFileSync(path.join(root, 'images', 'favicon-32.png'), icoImages[1].data);
fs.writeFileSync(path.join(root, 'images', 'apple-touch-icon.png'), await png(180, { background: '#fff', padding: 14 }));
const icoBuf = ico(icoImages);
fs.writeFileSync(path.join(root, 'images', 'favicon.ico'), icoBuf);
fs.mkdirSync(path.join(root, 'docs', 'src', 'assets'), { recursive: true });
fs.writeFileSync(path.join(root, 'docs', 'src', 'assets', 'favicon.ico'), icoBuf);
await browser.close();
