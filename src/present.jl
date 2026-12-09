
# Borrowed/adapted from https://andreaskroepelin.de/blog/plutoslides/

"""
    present_button([lang])

Button that toggles Pluto's presentation mode. Deprecated, since Pluto now has its own
present button.

- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function present_button(lang::AbstractLanguage=default_language[])
    txt = present_str(lang)
    htl"<button onclick='present()'>$txt</button>"
end

"""
    Foldable(title, content)

Show `content` behind a clickable `title`, so that readers choose when to see it.
"""
Foldable(title, content) = details(title, content)

"""

    Columns(cols...; widths, gap)

Displays (any number of) columns nicely in Pluto. 

* `widths` should sum to 100
* `gap` in percent

On viewports narrower than 600px (for example a phone, or a desktop window at 400% zoom) the
columns stack into one, so that no column becomes unreadably narrow (WCAG 1.4.10, Reflow).
The `gap` then does not apply: a fixed `1rem` space separates the stacked columns, even for
`gap = 0`. The breakpoint follows the viewport, not the width of the container the columns are in.
The result is a `PlutoUI.ExperimentalLayout` `Div` that wraps a `<style>` block and the row.

### Examples
```julia
# three columns
Columns(
    almost(md"here"),
    almost(md"there"),
    md"bla bla bla"
)

# two columns with customization
Columns(
    almost(md"here"), almost(md"there"), 
    widths = [40, 60], gap = 2
)
```
"""
function Columns(cols...; widths=nothing, gap=2)
    ncols = length(cols)
    ngaps = ncols - 1
    if isnothing(widths)
        widths = fill(100 / ncols, ncols)
    end
    if gap > 0 # adjust widths if gaps are desired
        widths = widths / sum(widths) * (sum(widths) - gap * ngaps)
    end

    columns = [Div([cols[i]]; style=Dict("flex" => "0 1 $(widths[i])%")) for i in 1:ncols]
    the_gap = Div([]; style=Dict("flex" => "0 0 $gap%"), class="ptt-columns-gap")

    # insert gaps between columns
    # i.e. [a, b, c] ==> [a, gap, b, gap, c]
    children = vec([reshape(columns, 1, :); fill(the_gap, 1, ncols)])[1:(end - 1)]

    row = Div(
        children;
        style=Dict("display" => "flex", "flex-direction" => "row"),
        class="ptt-columns",
    )

    # WCAG 1.4.10 (Reflow): fixed-percentage-width columns become unreadably narrow once
    # the viewport shrinks to the 320px minimum reflow width (e.g. 400% zoom), so stack
    # them below a 600px breakpoint. The rule must live in a <style> block because inline
    # styles cannot contain `@media`. The block is the same for every call, so repeated
    # Columns on one page are harmless and the output is deterministic. The percentage
    # gap does not work in a column direction, so it is replaced by `row-gap`.
    # Returned as a Div wrapping the style and the row, so the result is still a Div for
    # code that composes or dispatches on it.
    css = @htl("""
    <style>
    @media (max-width: 600px) {
        .ptt-columns { flex-direction: column !important; row-gap: 1rem; }
        .ptt-columns > * { flex: 0 0 auto !important; }
        .ptt-columns > .ptt-columns-gap { display: none !important; }
    }
    </style>
    """)
    return Div([css, row])
end

"""
    TwoColumn(a, b; [widths, gap])

Two side-by-side columns, stacked on narrow viewports. The keywords are those of `Columns`, which see.
"""
TwoColumn(a, b; kwargs...) = Columns(a, b; kwargs...)

"""
    ThreeColumn(a, b, c; [widths, gap])

Three side-by-side columns, stacked on narrow viewports. The keywords are those of `Columns`, which see.
"""
ThreeColumn(a, b, c; kwargs...) = Columns(a, b, c; kwargs...)

"""
    TwoColumnWideLeft(a, b; [widths, gap])

Two columns with the left one about twice as wide (`widths=[66, 34]`). The keywords are those of `Columns`, which see.
"""
TwoColumnWideLeft(a, b; kwargs...) = Columns(a, b; widths=[66, 34], kwargs...)

"""
    TwoColumnWideRight(a, b; [widths, gap])

Two columns with the right one about twice as wide (`widths=[34, 66]`). The keywords are those of `Columns`, which see.
"""
TwoColumnWideRight(a, b; kwargs...) = Columns(a, b; widths=[34, 66], kwargs...)

"""
    ChooseDisplayMode(; [wide, present, lang])

Checkboxes that let the reader switch between full width and normal width, and toggle
presentation mode.

- `wide`: start in full width. Default `false`.
- `present`: show the presentation checkbox as already ticked. This does not itself start
  presentation mode. Default `false`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function ChooseDisplayMode(;
    wide::Bool=false, present::Bool=false, lang::AbstractLanguage=default_language[]
)  # Adapted from PlutoThemes.jl
    checked = wide ? "checked" : ""
    checked_present_mode = present ? "checked" : ""
    init = wide ? "toggle_width(document.getElementById('width-over-livedocs'))" : ""
    return HTML("""
<!-- https://github.com/fonsp/Pluto.jl/issues/400#issuecomment-695040745 -->
<input
        type="checkbox"
        id="width-over-livedocs"
        name="width-over-livedocs"
    onclick="window.plutoOptIns.toggle_width(this)"
        $(checked)>
<label for="width-over-livedocs">
        $(full_width_mode_str(lang))
</label>
<style>
        body.width-over-docs #helpbox-wrapper {
        display: none !important;
        }
        body.width-over-docs main {
               max-width: none !important;
               margin: 0 !important;
                #max-width: 1100px;
                #max-width: calc(100% - 4rem);
                #align-self: flex-star;
                #margin-left: 50px;
                #margin-right: 2rem;
        }
        /* WCAG 2.4.7 (Focus Visible): make keyboard focus visible on these
           checkboxes, scoped by id so other checkboxes are unaffected. */
        #width-over-livedocs:focus-visible {
            outline: 2px solid #4A90E2;
            outline-offset: 2px;
        }
        #present-mode:focus-visible {
            outline: 2px solid #4A90E2;
            outline-offset: 2px;
        }
</style>
<script>
        const toggle_width = function(t) {
                t.checked
                ? document.body.classList.add("width-over-docs")
                : document.body.classList.remove("width-over-docs") }
        window.plutoOptIns = window.plutoOptIns || {}
        window.plutoOptIns.toggle_width = toggle_width
        $(init)
</script>
&nbsp; &nbsp; &nbsp;
<input
        type="checkbox"
        id="present-mode"
        name="present-mode"
        onclick="present()"
        $(checked_present_mode)>
<label for="present-mode">
        $(present_mode_str(lang))
</label>

""")
end
