import fs from 'fs';
import { chromium } from 'playwright';
// Usage: node capture.mjs <outdir> <notebook.jl> [port]   (see README.md)
const OUT = process.argv[2];
const NB = process.argv[3];
const PORT = process.argv[4] || '1235';
fs.mkdirSync(OUT, { recursive: true });
const b = await chromium.launch();
const ctx = await b.newContext({ viewport: { width: 900, height: 1000 }, deviceScaleFactor: 2, colorScheme: 'light' });
const p = await ctx.newPage();
await p.goto(`http://localhost:${PORT}/open?path=` + encodeURIComponent(NB));
await p.waitForSelector('pluto-cell', { timeout: 120000 });
await p.waitForTimeout(45000);
// hide editor chrome that is not part of the picture
await p.addStyleTag({ content: `
  pluto-cell > button, pluto-cell > pluto-shoulder, pluto-cell > pluto-trafficlight, pluto-cell > .add_cell, pluto-runarea, .cm-gutters, pluto-input > button, pluto-input .input_context_menu, #helpbox-wrapper, #helpbox, .helpbox-wrapper {display:none !important}
  pluto-cell, pluto-output {border-top:none !important; border-bottom:none !important; box-shadow:none !important}
  pluto-cell { margin: 0 !important; }
  nav#at_the_top, #at_the_top, .pluto-cell-hover, pluto-cell > pluto-logs-container {display:none !important}
` });
const sel = (id, part) => p.locator(`pluto-cell[id="${id}"] ${part}`);
const shot = async (id, part, name) => { const l = sel(id, part); await l.scrollIntoViewIfNeeded(); if (part === "pluto-output") { await l.hover(); await p.waitForTimeout(700); } await l.screenshot({ path: `${OUT}/${name}.png` }); };

const C = { hint:'9ceaa0a3-0e68-4373-add9-49b6fa908b39', beware:'4f968b5c-cb11-4d22-ad5b-5ec9c7c94c87', almost:'8c3f1fe2-c934-4743-b30b-07dc97aeac46',
  question:'12619e7d-5360-4d71-9a2d-5cf0385f0bcf', got:'b48468f0-eeaa-4e1a-ad0b-3cfe42b6ab15', keep:'cbea3a7b-522d-4f6e-908a-6baec22a9ce3', warn:'947ce2c8-42e3-4704-89b2-c1968077212b' };
for (const [k, id] of Object.entries(C)) { await shot(id, 'pluto-output', `out_${k}`); await shot(id, 'pluto-input', `in_${k}`); }

// walkthrough frames
const ex = { intro:'6c3e8592-d76e-4c15-87d5-6e4aa6e7e8bc', fn:'ff6acd6d-d884-4d07-878a-ee20072a0826', t1:'cc068178-9bc1-4ce4-9bd3-c03900d7ff8f', t2:'4c67f56a-f9ff-4eba-9083-0c70d10ce09b', chk:'480dd2a0-8b37-42fa-855e-cd00fe50e1bb' };
// Pluto draws a cell's output above its code; put the code first so each result sits under the call that made it.
await p.addStyleTag({ content: [ex.chk].map(id => `pluto-cell[id="${id}"] > pluto-input{display:none !important}`).join('\n')
  + '\n' + [ex.fn, ex.t1, ex.t2].map(id => `pluto-cell[id="${id}"]{display:flex !important; flex-direction:column-reverse}`).join('\n') });
const frame = async (name) => {
  await p.mouse.move(0, 0);
  const first = p.locator(`pluto-cell[id="${ex.intro}"]`); await first.scrollIntoViewIfNeeded();
  const box = async id => p.evaluate(i => { const r = document.getElementById(i).getBoundingClientRect(); return { top: r.top + scrollY, bottom: r.bottom + scrollY, left: r.left, right: r.right }; }, id);
  const a = await box(ex.intro), z = await box(ex.chk);
  await p.screenshot({ path: `${OUT}/${name}.png`, fullPage: true, clip: { x: a.left, y: a.top, width: a.right - a.left, height: z.bottom - a.top } });
};
const edit = async (code) => {
  const cm = p.locator(`pluto-cell[id="${ex.fn}"] .cm-content`);
  await cm.click(); await p.keyboard.press('Control+Home'); await p.keyboard.press('ArrowDown'); await p.keyboard.press('ArrowDown');
  await p.keyboard.press('Home'); await p.keyboard.press('Shift+End'); await p.keyboard.type(code);
  await p.keyboard.press('Shift+Enter'); await p.waitForTimeout(4000);
  console.log('after edit:', (await p.locator(`pluto-cell[id="${ex.fn}"] .cm-content`).innerText()).replace(/\n/g,' | '));
  await p.locator(`pluto-cell[id="${ex.intro}"]`).click({ position: { x: 5, y: 5 } }); // blur editor
};
await frame('step1');
await edit('return first(xs)');  await frame('step2');
await edit('return maximum(xs)'); await frame('step3');
await edit('return minimum(xs)'); await frame('step4');
await b.close();
