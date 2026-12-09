# Regenerating the images

`../images/*.png` (used by `../index.html`) are screenshots of the real rendered cells of `example.jl`,
so they can be refreshed whenever the box styling changes.

```bash
cd media
npm install && npx playwright install chromium

# terminal 1: Pluto on a throwaway copy of example.jl (prints the copy's path)
julia serve.jl 1235

# terminal 2: capture cells, then compose hero.png and code-and-output.png
node capture.mjs out /path/printed/by/serve.jl 1235
node compose.mjs out

cp out/hero.png out/code-and-output.png ../images/
for i in 1 2 3 4; do cp out/step$i.png ../images/walkthrough-$i.png; done
```

Notes:
- `capture.mjs` types into the `smallest_number` cell and Pluto saves that edit, hence the copy. Start `serve.jl` fresh for each capture, or step 1 will show the previous run's answer.
- `correct()` shows a random message, so the "Got it!" boxes differ between runs. The captions in `index.html` must not quote it.
- After regenerating, update the `width`/`height` attributes in `index.html` (image pixel size divided by 2) and re-check the alt text.
- The capture script depends on cell IDs in `example.jl`; if cells are deleted or recreated, update the IDs at the top of `capture.mjs`.
- `render_favicons.mjs` makes the PNG and ICO fallbacks (`images/favicon-32.png`, `images/favicon.ico`, `images/apple-touch-icon.png`, and `docs/src/assets/favicon.ico` for the Documenter pages) from `images/favicon.svg`. Run `node render_favicons.mjs` after editing the SVG.
