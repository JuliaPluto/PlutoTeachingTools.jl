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
- The [accessibility page](accessibility.md) lists the accessibility (WCAG 2.1 AA) fixes applied to the package's output.
- [Courses and sites](courses.md) lists public notebooks that use the package.

## Conventions

Most functions that print text accept an optional `lang` argument. It defaults to the
language set with [`set_language!`](@ref), which in turn defaults to the `LANG` environment
variable.

Where a function takes `text`, a `String` is parsed as Markdown, and other content such as
`md"..."` is used as is.
