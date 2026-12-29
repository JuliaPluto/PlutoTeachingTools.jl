# Keeps text in the accessibility tree while hiding it from view.
const _visually_hidden = "position:absolute; width:1px; height:1px; overflow:hidden; clip-path:inset(50%); white-space:nowrap"

# `md"..."` wraps even a short phrase in a `<div>` and a `<p>`, which are not allowed inside
# `<label>` and put the widget on its own line.
struct InlineMarkdown
    md::MD
end

function Base.show(io::IO, mime::MIME"text/html", text::InlineMarkdown)
    html = sprint(show, mime, text.md; context=io)
    paragraph = match(r"^\s*<div class=\"markdown\">\s*<p>(.*)</p>\s*</div>\s*$"s, html)
    # Anything but a single paragraph is shown unchanged.
    if paragraph === nothing || occursin("<p>", something(paragraph[1]))
        print(io, html)
    else
        print(io, something(paragraph[1]))
    end
end

inline_label(text) = text
inline_label(text::MD) = InlineMarkdown(text)

"""
    labeled(label, widget; after="", hide_label=false)

Wrap `widget` in an HTML `<label>`, which gives it an accessible name and makes the text
clickable ([WCAG 4.1.2](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value)).
PlutoUI widgets have no label of their own.

Put `@bind` inside the call, so that the bound value and default are unaffected:

```julia
labeled("I have made my prediction.", @bind ready CheckBox())
```

# Arguments
- `label`: text before the widget. Strings are shown as written, so use `md"..."` or
  `@htl` for formatting.
- `widget`: a single control, such as a `@bind` of a PlutoUI widget.

# Keywords
- `after`: text following the widget, also part of its name.
- `hide_label`: give the text to screen readers without showing it, for a widget whose
  context is already visible, such as one in a table.

# Examples
```julia
labeled(md"Undersample non-high-*z* quasars?", @bind balanced CheckBox())
```
```julia
labeled("Check", @bind ready CheckBox(); after="to reveal the results.")
```
"""
function labeled(label, widget; after="", hide_label::Bool=false)
    style = hide_label ? _visually_hidden : nothing
    # `color:inherit` replaces Pluto's gray label color, which has low contrast.
    return @htl(
        """<label style="position:relative; color:inherit"><span style=$(style)>$(inline_label(label)) </span>$(widget)<span style=$(style)> $(inline_label(after))</span></label>"""
    )
end
