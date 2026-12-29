import fs from 'fs';
import { chromium } from 'playwright';
// Usage: node compose.mjs <dir with capture.mjs output>; writes hero.png and code-and-output.png there.
import path from 'path';
const D = path.resolve(process.argv[2]);
const img = n => `<img src="${D}/${n}.png" style="display:block;max-width:100%${/hint|got/.test(n) && n.startsWith('out_') ? ';clip-path:inset(0 0 12px 0);margin-bottom:-12px' : ''}">`;
const page = async (b, name, html, w) => {
  fs.writeFileSync(`${D}/_${name}.html`, `<!doctype html><meta charset=utf-8><body style="margin:0;background:#fff;font:14px sans-serif"><div id=r style="width:${w}px;padding:20px;box-sizing:border-box">${html}</div>`);
  const p = await b.newPage({ viewport: { width: w, height: 800 }, deviceScaleFactor: 2 });
  await p.goto(`file://${D}/_${name}.html`); await p.waitForLoadState('load');
  await p.locator('#r').screenshot({ path: `${D}/${name}.png` }); await p.close();
};
const b = await chromium.launch();
// hero: a question, its hint, and the two kinds of feedback
await page(b, 'hero', ['question','hint','keep','got'].map(k => `<div style="margin-bottom:14px">${img('out_'+k)}</div>`).join(''), 760);
// before/after: code on the left, what students see on the right
const row = (k, label) => `<div style="margin-bottom:22px"><div style="font-weight:600;margin-bottom:6px;color:#333">${label}</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;align-items:center"><div style="border:1px solid #ddd;border-radius:6px;overflow:hidden">${img('in_'+k)}</div><div>${img('out_'+k)}</div></div></div>`;
await page(b, 'code-and-output', row('hint','Hint') + row('question','Question box') + row('keep','Feedback on a wrong answer'), 1000);
await b.close();
