# PlutoTeachingTools.jl

Helpers for writing teaching notebooks and tutorials in [Pluto](https://plutojl.org):
feedback boxes for exercises, layout helpers, footnotes, localized messages, and accessible
figures.

```julia
using PlutoTeachingTools
```

## Where to start

- The [example notebook](https://juliapluto.github.io/PlutoTeachingTools.jl/example.html)
  shows most functions in use.
- The [API reference](reference.md) documents every exported function and its optional arguments.
- The [accessibility page](https://juliapluto.github.io/PlutoTeachingTools.jl/api/accessibility/) lists the accessibility (WCAG 2.1 AA) fixes applied to the package's output.
- [Courses and sites](courses.md) lists public notebooks that use the package.

## Conventions

Most functions that print text accept an optional `lang` argument. It defaults to the
language set with [`set_language!`](@ref), which in turn defaults to the `LANG` environment
variable.

Where a function takes `text`, a `String` is parsed as Markdown, and other content such as
`md"..."` is used as is.

## Other useful packages for Pluto notebook tutorials

These packages provide features that complement this one. If you often include other packages,
please consider adding them to this list.

- [PlutoUI](https://github.com/fonsp/PlutoUI.jl): widgets
- [ShortCodes.jl](https://github.com/hellemo/ShortCodes.jl): embed DOIs, YouTube, Tweets, etc.
- [PlutoLinks.jl](https://github.com/JuliaPluto/PlutoLinks.jl): include code from separate files
- [MarkdownLiteral.jl](https://github.com/JuliaPluto/MarkdownLiteral.jl): more powerful markdown
  (interpolation, html, string attributes, ...)
- [LaTeXStrings.jl](https://github.com/JuliaStrings/LaTeXStrings.jl): easily include LaTeX

## Acknowledgements

- [Pluto](https://github.com/fonsp/Pluto.jl)
- PlutoThemes.jl (repo moved or no longer available?)
- Some material on this website is based on
  "Computational Thinking, a live online Julia/Pluto textbook,
  [https://computationalthinking.mit.edu](https://computationalthinking.mit.edu)"
