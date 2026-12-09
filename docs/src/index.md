# PlutoTeachingTools.jl

## Purpose

PlutoTeachingTools.jl provides helpers for writing teaching notebooks and tutorials in [Pluto](https://plutojl.org):
functions for Pluto notebooks used for teaching and for tutorials 
(e.g., feedback boxes for exercises, layout helpers, footnotes, localized messages, and accessiblility features).
The initial version borrowed functions from modules and homeworks of the MIT course
[Introduction to Computational Thinking](https://computationalthinking.mit.edu/Spring21/).
Since then there have been additions from other packages, issues and contributors.

## Setup

In a Pluto notebook, include
```julia
using PlutoTeachingTools
```

## Where to start

- The [example notebook](https://juliapluto.github.io/PlutoTeachingTools.jl/example.html)
  demonstrates most functions with their defaults and some common options.
- The [API reference](reference.md) documents exported functions and their optional arguments.
- The [accessibility page](https://juliapluto.github.io/PlutoTeachingTools.jl/api/accessibility/) lists the accessibility (WCAG 2.1 AA) fixes applied to the package's output.
- [Courses and sites](courses.md) lists public notebooks that use the package.

## Other useful packages for Pluto notebook tutorials

These packages provide features that complement this one. If you often include other packages,
please consider adding them to this list.

- [PlutoUI](https://github.com/fonsp/PlutoUI.jl): widgets
- [ShortCodes.jl](https://github.com/hellemo/ShortCodes.jl): embed DOIs, YouTube, Tweets, etc.
- [PlutoLinks.jl](https://github.com/JuliaPluto/PlutoLinks.jl): include code from separate files
- [MarkdownLiteral.jl](https://github.com/JuliaPluto/MarkdownLiteral.jl): more powerful markdown
  (interpolation, html, string attributes, ...)
- [LaTeXStrings.jl](https://github.com/JuliaStrings/LaTeXStrings.jl): easily include LaTeX

## Conventions

Most functions that print text accept an optional `lang` argument. It defaults to the
language set with [`set_language!`](@ref), which in turn defaults to the `LANG` environment
variable.

Where a function takes `text`, a `String` is parsed as Markdown, and other content such as
`md"..."` is used as is.

## Acknowledgements

- [Pluto](https://github.com/fonsp/Pluto.jl)
- PlutoThemes.jl (repo moved or no longer available?)
- Some material on this website is based on <em>Computational Thinking, a live online Julia/Pluto textbook</em> at [https://computationalthinking.mit.edu](https://computationalthinking.mit.edu).
