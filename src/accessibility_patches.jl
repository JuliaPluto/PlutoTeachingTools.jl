# Stop-gap accessibility fixes for Pluto and PlutoUI, as CSS a notebook can inject.
#
# Each entry stays here until its upstream fix is released.  The CSS values are the upstream
# values, so a patch that is still injected after the release changes nothing.  Retire a patch
# by deleting its entry.

# Pluto sets its admonition colors on `:root`, once per color scheme.  We set them on the
# admonitions in notebook output instead, so the editor's own interface keeps its colors.
const _admonition_light = """
  --jl-message-accent-color: rgb(90, 128, 69);
  --jl-info-accent-color: rgb(88, 120, 160);
  --jl-warn-accent-color: rgb(127, 119, 61);
  --jl-danger-accent-color: rgb(164, 100, 93);"""
const _admonition_dark = """
  --jl-warn-color: rgb(88, 82, 25);"""

const A11Y_PATCHES = (
    (
        name = :admonition_contrast,
        upstream = "https://github.com/JuliaPluto/Pluto.jl/pull/3610",
        description = "Darker admonition title bars in light mode and a darker warning body in dark mode, so their text reaches WCAG AA contrast (4.5:1).",
        css = """
@media (prefers-color-scheme: light) {
  body pluto-output div.admonition {$(_admonition_light)
  }
}
@media (prefers-color-scheme: dark) {
  body pluto-output div.admonition {$(_admonition_dark)
  }
}
""",
    ),
    (
        name = :toc_target_size,
        upstream = "https://github.com/JuliaPluto/PlutoUI.jl/pull/351",
        description = "Table-of-contents links at least 24px tall (WCAG 2.5.8, target size).",
        # `body` outranks the rules PlutoUI injects next to the table of contents.
        css = """
body .plutoui-toc section .toc-row {
  padding-block: 0;
  padding-inline: .1em;
  overflow: visible;
  text-overflow: clip;
}
body .plutoui-toc section .toc-row > a,
body .plutoui-toc.indent section .toc-row > a.H1 {
  display: block;
  box-sizing: border-box;
  min-height: 24px;
  line-height: 1.5;
  align-content: center;
  overflow: hidden;
  text-overflow: ellipsis;
  border-radius: .2em;
}
body .plutoui-toc section .toc-row > a:focus-visible {
  outline-offset: -2px;
}
""",
    ),
)

"""
    accessibility_patch_names()

Names of the patches that [`accessibility_patches`](@ref) can apply.
"""
accessibility_patch_names() = [p.name for p in A11Y_PATCHES]

function _checked_names(names, what)
    valid = accessibility_patch_names()
    unknown = setdiff(names, valid)
    isempty(unknown) || throw(ArgumentError(
        "unknown patch name(s) in `$what`: $(join(repr.(unknown), ", ")). Available: $(join(repr.(valid), ", "))"))
    return names
end

"""
    accessibility_patches(; [only], [except])

Return a style sheet with accessibility fixes that Pluto and PlutoUI have proposed but not
yet released, so notebooks can have them now. Put the call in a cell by itself. It works
anywhere in the notebook, including in exported HTML.

Each fix uses the values of its upstream pull request, so keeping the call after the fix is
released does no harm. New fixes are added to this function over time; use `only` or
`except` (vectors of names from [`accessibility_patch_names`](@ref)) to choose a subset.

```julia
accessibility_patches()                          # everything
accessibility_patches(except = [:toc_target_size])
```

Current patches:
$(join(("- `:$(p.name)`: $(p.description) Upstream: <$(p.upstream)>" for p in A11Y_PATCHES), "\n"))
"""
function accessibility_patches(; only = nothing, except = ())
    only !== nothing && !isempty(except) &&
        throw(ArgumentError("give `only` or `except`, not both"))
    selected = if only !== nothing
        _checked_names(only, "only")
    else
        setdiff(accessibility_patch_names(), _checked_names(except, "except"))
    end
    css = join((p.css for p in A11Y_PATCHES if p.name in selected))
    return HTML("<style data-ptt-accessibility-patches>\n$(css)</style>")
end
