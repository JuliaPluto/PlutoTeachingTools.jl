# Accessibility

PlutoTeachingTools.jl aims to meet WCAG 2.1 Level AA in the markup and styling it generates, and
adds a few WCAG 2.2 fixes (for example target size, 2.5.8). This page is organized by who you are:

- [For readers](#For-readers): students and others who use a screen reader, keyboard, zoom or a high-contrast theme.
- [For notebook authors](#For-notebook-authors): practices that make notebooks built with this package more accessible.
- [For package developers](#For-package-developers): conventions to follow when changing this package.
- [Summary of changes](#Summary-of-changes) and [Compatibility notes](#Compatibility-notes): reference material.

Scope: this covers markup and styling that PlutoTeachingTools.jl itself generates. Pluto.jl's
editor chrome and notebook UI are out of scope (see [Pluto.jl](https://github.com/fonsp/Pluto.jl)).
Whether a notebook as a whole is accessible also depends on what its author writes.

## For readers

What the package does for you, and what to expect:

- **Feedback on answers is announced.** Messages from `correct`, `keep_working`, `still_missing`,
  `still_nothing` and `wrong_type` are marked as polite status messages, so a screen reader reads
  them when they appear. You do not need to search the page for them.
- **Boxes use the notebook's language.** Titles of hints, tips, warnings and similar boxes are marked
  with the language the author selected, so a screen reader can switch to the right voice. If the
  voice sounds wrong, tell the author to check the notebook's language setting.
- **Side notes may not be where you expect.** `aside` content floats beside the text for sighted
  readers, so in linear reading order it can appear elsewhere. It is a landmark labeled "Aside", so
  you can reach it from your screen reader's landmarks list. Authors are asked to keep it
  supplementary, so you should not miss anything needed to follow the notebook.
- **Figures can have text alternatives.** Figures made with `figure_with_alt` carry alt text and,
  where the author wrote one, a longer description that is available even while collapsed. A figure
  without this was not made with that function; ask the author.
- **Keyboard focus is visible** on the display-mode checkboxes (`ChooseDisplayMode`, `WidthOverDocs`).
- **Colors follow your theme.** Quote borders (`blockquote`) and `section_outline` colors adapt to
  light and dark themes.

Pluto's own interface (the editor, sliders, menus) is not controlled by this package. Report
problems in a notebook's content to its author, and problems in this package's output to
[the issue tracker](https://github.com/JuliaPluto/PlutoTeachingTools.jl/issues).

## For notebook authors

Things this package gives you:

- **Figures:** wrap plots and images in `figure_with_alt(p, alt)`, with an optional `caption` and a
  longer `description`. Give every non-decorative figure a text alternative.
- **Language:** set the notebook language with `set_language!` so that built-in text is marked up
  with the right `lang`.
- **Unreleased Pluto and PlutoUI fixes:** put `accessibility_patches()` in a cell by itself to apply
  accessibility fixes that are still waiting for release upstream (see
  [Fixes that are not released yet](#Fixes-that-are-not-released-yet)).
- **Side notes:** use `aside` only for supplementary, non-critical content.
- **Colors:** when you pass a custom `color` to `section_outline`, check it for contrast against both
  light and dark backgrounds after mixing with black or white (see
  [Custom colors in `section_outline`](#Custom-colors-in-section_outline)).

General practices this package cannot enforce for you:

- Use one top-level heading and do not skip heading levels. Table-of-contents navigation depends on it.
- Put a visible text label beside every `@bind` widget, and give sliders `show_value=true` so reading
  the value does not require dragging.
- Write descriptive link text; avoid "here" and "click".
- Do not convey information by color alone; vary markers or line styles as well.
- Check any custom text and background colors for contrast (4.5:1, or 3:1 for large text).

If you post-process the output of these functions (extract plain text, check its type, or walk
`.content`), read the [Compatibility notes](#Compatibility-notes) first.

## For package developers

Conventions followed by the existing code, to keep when adding or changing functions:

- **Dynamic feedback** is wrapped in `role="status" aria-live="polite" aria-atomic="true"`.
- **Localized text** that is not in the page language is wrapped in `lang="xx"` via
  `get_language_code(lang)` in `src/i18n/i18n.jl`. A new language needs an entry there.
- **Colors** derive from the current theme (`color-mix(in srgb, currentColor ...)`) instead of
  hard-coded greys that fail contrast in dark mode.
- **Meaningful text is real text.** Do not generate meaningful content with CSS `content:`, whose
  screen reader support is inconsistent. Decorative glyphs get `aria-hidden="true"`.
- **Custom controls** show a `:focus-visible` outline.
- **A change in what a function returns** is a compatibility change even when rendering is
  identical. Record it under [Compatibility notes](#Compatibility-notes).

Interim fixes for Pluto and PlutoUI live in `A11Y_PATCHES` in `src/accessibility_patches.jl`.
To add a patch, append an entry that uses the values of the upstream change; to retire one, delete
its entry once the fix is released. Fixes that need JavaScript changes in a widget, such as
announcing slider values, cannot be done this way.

Testing: unit tests in `test/` check the generated HTML, but that cannot show that a layout or
contrast fix works. Check such changes in a browser (for example render the notebook headlessly and
measure the layout, or run an axe audit).

This file is rendered by Documenter: `docs/make.jl` copies it to `docs/src/accessibility.md`, so
edit the copy at the repository root, and keep the section headings that other pages link to.

## Fixes that are not released yet

Some fixes belong in Pluto.jl or PlutoUI.jl, and are waiting there for review.
Add `accessibility_patches()` as the output of a cell to apply them to one notebook now:

| Patch | WCAG criterion | Upstream |
|---|---|---|
| `:admonition_contrast` | 1.4.3 Contrast (Minimum) | [Pluto.jl #3610](https://github.com/JuliaPluto/Pluto.jl/pull/3610) (option B) |
| `:toc_target_size` | 2.5.8 Target Size (Minimum) | [PlutoUI.jl #351](https://github.com/JuliaPluto/PlutoUI.jl/pull/351) |

The patches use the values of the upstream changes, so they do nothing once those are released.
Use `only` or `except` with names from `accessibility_patch_names()` to choose a subset.

## Summary of changes

| Function(s) | WCAG criterion | Fix |
|---|---|---|
| `correct`, `keep_working`, `still_missing`, `still_nothing`, `wrong_type` | 4.1.3 Status Messages | Output wrapped in `role="status" aria-live="polite" aria-atomic="true"` so screen readers announce feedback as it appears. |
| `hint`, `tip`, `almost`, `warning_box`, `question_box`, `keyconcept`, `danger`, `func_not_defined`, `var_not_defined`, `protip`, `answer_box`, and the boxes above | 3.1.2 Language of Parts | Localized admonition titles wrapped in `lang="xx"` (via new `get_language_code(lang)` in `src/i18n/i18n.jl`) so assistive technology uses the correct voice for the notebook's selected language. |
| `blockquote` | 1.4.3 Contrast (Minimum) | Border and quote-mark color changed from hardcoded `#ccc` to `color-mix(in srgb, currentColor 40%, transparent)`, which tracks the current theme's text color instead of failing contrast in dark mode. |
| `section_outline` | 1.4.3 Contrast (Minimum) | Documentation only — see [Custom colors in `section_outline`](#Custom-colors-in-section_outline) below. |
| `blockquote` | 1.1.1 Non-text Content | Quote marks moved from CSS `content: open-quote`/`close-quote` (inconsistent screen reader behavior) to real `<span aria-hidden="true">` text. |
| `Columns`, `TwoColumn`, `ThreeColumn`, `TwoColumnWideLeft`, `TwoColumnWideRight` | 1.4.10 Reflow | Columns now stack into a single column below a 600px viewport width instead of staying in a fixed-percentage row that becomes unreadably narrow. |
| `ChooseDisplayMode`, `WidthOverDocs` | 2.4.7 Focus Visible | Checkboxes now show a `:focus-visible` outline for keyboard navigation. |
| `aside` | 1.3.1 Info and Relationships | Added `aria-label="Aside"`, and a docstring note that `aside` content should be supplementary/non-critical (see below). |
| `figure_with_alt(p, alt)` (new) | [1.1.1 Non-text Content](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content) | Shows a plot or image as `<img alt>` inside `<figure>`, with an optional caption and a longer description, which assistive technology is given even while it is collapsed. Large SVGs are replaced by PNG (or choose with `format`). Interactive HTML, such as `plotly()` figures, stays interactive inside a `<figure aria-label>`. |
| `accessibility_patches()` (new) | 1.4.3, 2.5.8 | Applies fixes for Pluto and PlutoUI that are not released yet. See [Fixes that are not released yet](#Fixes-that-are-not-released-yet). |

## Compatibility notes

These matter only if you do something more advanced than displaying the output directly.

None of the above changed any function's **signature** — every function still takes the same
positional/keyword arguments it did before. Existing notebooks that just call these functions and
display the result work unchanged.

### Return type change: `correct`, `keep_working`, `still_missing`, `still_nothing`, `wrong_type`

These five functions used to return a `Markdown.MD` object. They now return an HTML object (built
with `HypertextLiteral.@htl`) so the ARIA live-region wrapper can be applied. This renders
identically in Pluto or any browser, but:

- `Markdown.plain(x)`, `Markdown.html(x)`, or other direct `Markdown.*` calls on the returned
  value will no longer produce clean plain-text/Markdown output — they'll fall back to printing
  the raw HTML string. This matters if you export a notebook's admonition text to plain text (e.g.
  for a non-browser transcript), or use these functions outside Pluto in a REPL/terminal.
- Splicing the result into a larger `Markdown.MD(...)` document (e.g.
  `Markdown.MD(tip("a"), correct())`) still works for display purposes, but the `.content` element
  contributed by these five functions is no longer a `Markdown.Admonition` — code that walks
  `.content` expecting `Admonition` objects will see the new HTML type instead.
- `isa(x, Markdown.MD)` checks on the output of these five specific functions will now be `false`.

The other admonition functions (`hint`, `tip`, `almost`, `warning_box`, `question_box`,
`keyconcept`, `danger`, `func_not_defined`, `var_not_defined`, `protip`, `answer_box`) still return
`Markdown.MD` (so `isa(x, Markdown.MD)` still holds), but their `.content` is now the HTML-wrapped
admonition rather than a bare `Markdown.Admonition`, so the same plain-text/`.content`-inspection
caveat applies to them too.

### `Columns` / `TwoColumn` / `ThreeColumn` / `TwoColumnWideLeft` / `TwoColumnWideRight`

These still return a `PlutoUI.ExperimentalLayout` `Div`, now a wrapper holding a `<style>` block
and the row of columns, so composing them with other `ExperimentalLayout` combinators works as
before. Below 600px they stack into one column, with a fixed `1rem` `row-gap` replacing the percentage gap (so `gap=0` still gets a gap when stacked).
Visual layout at normal widths is unchanged. Code that reads the result's own `attributes` or
`children` sees the wrapper rather than the row.

The breakpoint is the viewport width, not the width of the container. `aside(Columns(...))` works,
and stacks on a narrow viewport. In a wide window, where Pluto places the aside in the page margin,
its columns stay side by side and are narrow (about 150px each for `TwoColumn`).

### Custom colors in `section_outline`

`section_outline`'s `color` keyword is mixed with black (light theme) or white (dark theme) via
CSS `color-mix()` to derive the text color, rather than used directly. This is not new behavior,
but it means a light `color` (e.g. `"yellow"`, `"lime"`) can still produce low-contrast text
against a light background, and a dark `color` can do the same against a dark background. The
package cannot verify contrast for an arbitrary user-supplied CSS color string, so choose one that
stays legible after mixing in both themes; see
[WCAG 1.4.3](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html).

### Browser support for `color-mix()`

`blockquote` and `section_outline` both rely on the CSS `color-mix()` function. It's supported in
current Chrome/Edge, Firefox, and Safari (roughly 2023 or later), which covers Pluto's typical
embedded browser environment. In an older or unsupported browser, the declaration is simply
ignored, so borders/text fall back to their browser-default color rather than causing an error — a
graceful but visually different degradation.

### Admonition title/body contrast — fixed upstream in Pluto.jl, not here

Pluto's own admonition colors were failing AA contrast requirements. A pull request was submitted
to Pluto.jl itself (see https://github.com/fonsp/Pluto.jl, theme files
`frontend/themes/{light,dark}.css`). This fixes the problem for every Pluto user and any package
that emits `Markdown.Admonition` output, not just this one, and doesn't depend on a downstream
override surviving Pluto's CSS cascade or its sanitizer. Once that fix is merged and released,
notebooks using a Pluto version with the fix get correct-contrast admonitions automatically; no
action is needed in this package. Until then, `accessibility_patches()` applies the fix (the
`:admonition_contrast` patch) to one notebook. If you're on an older Pluto release without the fix
and do not use the patch, admonition title/body contrast for some categories may still fail AA.

### `aside` and reading order

`aside` renders an `<aside>` element with absolute CSS positioning so it floats beside the main
content for sighted readers. Because of that positioning, assistive technology walking the page in
linear reading order may not encounter it where a sighted reader would expect (though it remains
reachable via a landmarks list, now labeled `aria-label="Aside"`). Content passed to `aside` should
be supplementary/non-critical — don't put anything there that a reader needs in order to follow the
main flow of the notebook.
