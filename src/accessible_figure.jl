# An image gets its alternative text on `<img>`.
struct ImageContent
    src::String
    attributes::Dict{String,Any}
end

# Interactive output cannot be an image, so it is shown as it is, in a named `<figure>`.
# It is rendered when the figure is, so that it sees the display it is rendered for.
struct HTMLContent{T}
    object::T
end

"""
Figure with a text alternative, returned by [`figure_with_alt`](@ref).

A struct rather than bare HTML so that plain-text exports keep the description.
"""
struct AccessibleFigure{T,C,D,L<:AbstractLanguage}
    content::T
    alt::String
    caption::C
    description::D
    lang::L
end

"""
    figure_with_alt(p, alt; caption=nothing, description=nothing, width=nothing,
                    format=nothing, interactive=false, long_alt=false,
                    lang=default_language[])
    figure_with_alt(p; decorative=true, kwargs...)

Display a plot or image with alternative text, so that screen reader users get its content
([WCAG 1.1.1](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content)).
Pluto shows plots as inline SVG without an accessible name.

`p` is anything that can be shown as `image/svg+xml`, `image/png` or `image/gif` (such as a
Plots.jl figure using the GR backend, or its `gif` animations), or an image
`PlutoUI.Resource`, as returned by `LocalResource` from PlutoUI. SVG is preferred, but PNG is
used instead if the SVG is larger than 2 MiB, as for a scatter plot of many points.

Objects that can only be shown as `text/html`, such as an interactive Plots.jl figure using
the `plotly()` backend, stay interactive: `alt` names the `<figure>` around them, and their own
text and controls remain available to assistive technology. `decorative` and `width` do not
apply to them.

Some objects can be shown both as an image and as interactive HTML, such as VegaLite.jl plots
in Pluto. The image is used unless `interactive=true`, which keeps tooltips and selections.

# Arguments
- `alt`: short text alternative. Required unless `decorative=true`.
  May also be passed as the keyword `alt`.

# Keywords
- `caption`: visible caption.
- `description`: longer description for complex charts, shown in a collapsed section
  (see [complex images](https://www.w3.org/WAI/tutorials/images/complex/)).
  Screen readers are given it as the description of the figure, also while it is collapsed.
- `decorative`: the image carries no information, so assistive technology should skip it.
- `width`: image width, as in the HTML `width` attribute. The image never exceeds its container.
- `format`: `:png` or `:svg` to choose the image type, instead of the automatic choice
  described above. Plots.jl's `fmt=:png` does not have this effect. With `:png` the SVG is
  not rendered, so a high resolution PNG of a figure which also offers SVG is shown at its
  own size, up to the width of its container. Pass `width` to choose another.
- `interactive`: show `p` as `text/html` even if it can also be shown as an image.
- `long_alt`: suppress the warning for `alt` longer than 500 characters, when the length
  is intended.

# Writing alternative text
The package can only check that `alt` exists, not that it is useful.
- Say what the chart shows and what the reader should take from it.
- Mention the axes and units.
- Do not start with "image of" or "plot of".
- Put trends and key numbers in `description` if they take more than a sentence.
- Compute numbers that depend on the data or on a widget, and interpolate them, so that the
  text stays true when the figure changes.
- Alternative text does not help readers who see the figure but not all its colors. Tell
  series apart by markers, line styles or direct labels as well
  ([WCAG 1.4.1](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color)).

# Using the result
- Some figures, such as those from Gadfly.jl, have a transparent background and can be hard
  to read in Pluto's dark theme. Set an opaque background in the plotting package, for
  example `Theme(background_color="white")`.
- To bind the value of an interactive figure, such as with PlutoPlotly.jl, bind first and then
  wrap, in one cell. `@bind x figure_with_alt(p, alt)` leaves `x` as `nothing`.
  ```julia
  begin
      bound = @bind x p
      figure_with_alt(bound, "Clickable scatter plot of mass against radius")
  end
  ```
- Macros such as StatsPlots.jl's `@df` and `@animate` take everything after them as their
  own arguments. Assign their result to a variable and pass the variable.

# Examples
```julia
figure_with_alt(plot(t, flux), "Flux versus time in days, with three transit dips")
```
```julia
figure_with_alt(histogram(x), "Histogram of \$(length(x)) residuals, centred on \$(round(mean(x); digits=2))")
```
"""
function figure_with_alt(
    p,
    text::AbstractString="";
    alt::AbstractString=text,
    caption=nothing,
    description=nothing,
    decorative::Bool=false,
    width=nothing,
    format::Union{Symbol,Nothing}=nothing,
    interactive::Bool=false,
    long_alt::Bool=false,
    lang::AbstractLanguage=default_language[],
)
    if !isempty(text) && alt != text
        throw(ArgumentError("figure_with_alt got two different alternative texts."))
    end
    if !decorative && isempty(strip(alt))
        throw(
            ArgumentError(
                "figure_with_alt needs alternative text: pass it as the second argument, " *
                "or decorative=true if the image carries no information.",
            ),
        )
    end
    if !long_alt && length(alt) > 500
        @warn "alt text is longer than 500 characters. Consider moving details to the `description` keyword." maxlog = 1
    end
    content = if !interactive
        figure_content(p, decorative, width, format)
    elseif format === nothing
        html_content(p, decorative, width)
    else
        throw(ArgumentError("format does not apply with interactive=true."))
    end
    return AccessibleFigure(content, decorative ? "" : String(alt), caption, description, lang)
end

function figure_content(r::Resource, decorative::Bool, width, format)
    if r.mime !== nothing && !startswith(string(r.mime), "image/")
        throw(ArgumentError("figure_with_alt needs an image resource, got $(r.mime)."))
    end
    format === nothing || throw(ArgumentError("format does not apply to image resources."))
    attributes = Dict{String,Any}(string(key) => value for (key, value) in r.html_attributes)
    return image_content(String(r.src), attributes, width)
end

function figure_content(p, decorative::Bool, width, format)
    image = render_image(p, format, width)
    image === nothing && return html_content(p, decorative, width)
    mime, bytes, shown_width = image
    if isempty(bytes)
        throw(
            ArgumentError(
                "figure_with_alt: showing $(typeof(p)) as $(mime) wrote nothing. " *
                "The plotting package failed to render it; see the cell log for its " *
                "messages.",
            ),
        )
    end
    src = "data:$(mime);base64,$(base64encode(bytes))"
    return image_content(src, Dict{String,Any}(), shown_width)
end

# A `Resource` shown as HTML is an `<img>` without `alt`.
function html_content(::Resource, decorative::Bool, width)
    throw(ArgumentError("interactive does not apply to image resources."))
end

function html_content(p, decorative::Bool, width)
    if !showable(MIME"text/html"(), p)
        # The type alone does not tell wrapper types apart (every Python object is a `Py`).
        preview = sprint(show, MIME"text/plain"(), p; context=:limit => true)
        throw(
            ArgumentError(
                "figure_with_alt needs an object that can be shown as image/svg+xml, " *
                "image/png, image/gif or text/html (only text/html if interactive=true), " *
                "got $(typeof(p)): $(first(preview, 80))\n" *
                "Render a plot specification first (for example draw(spec) in " *
                "AlgebraOfGraphics). Pass the whole figure, not a part of it (such as " *
                "axes or the value returned by a plotting call), draw on it first, and " *
                "make one call per figure of a collection. " *
                "You can also save the figure to a file and pass LocalResource(path).",
            ),
        )
    end
    if decorative || width !== nothing
        throw(
            ArgumentError(
                "decorative and width only apply to images, but $(typeof(p)) is shown as HTML.",
            ),
        )
    end
    return HTMLContent(p)
end

# An SVG with one element per data point can be tens of megabytes, which makes notebooks and
# their exports slow, so a large one gives way to PNG when the object offers it.
const MAX_SVG_BYTES = 2^21

# Returns the MIME type, the bytes and the width to show the image at (`nothing` for the
# image's own size), or `nothing` if `p` is not an image.
function render_image(p, ::Nothing, width)
    svg = MIME"image/svg+xml"()
    png = MIME"image/png"()
    if showable(svg, p)
        bytes = render(svg, p)
        if length(bytes) <= MAX_SVG_BYTES || !showable(png, p)
            return svg, bytes, width
        end
        return png, render(png, p), width === nothing ? svg_width(bytes) : width
    end
    if showable(png, p)
        return png, render(png, p), width === nothing ? png_width(p) : width
    end
    # GIF comes after PNG and keeps animations, which as HTML would have an unnamed image.
    gif = MIME"image/gif"()
    showable(gif, p) && return gif, render(gif, p), width
    return nothing
end

function render_image(p, format::Symbol, width)
    mime = if format === :png
        MIME"image/png"()
    elseif format === :svg
        MIME"image/svg+xml"()
    else
        throw(ArgumentError("format must be :png or :svg, got :$(format)."))
    end
    if !showable(mime, p)
        throw(ArgumentError("format=:$(format), but $(typeof(p)) cannot be shown as $(mime)."))
    end
    bytes = render(mime, p)
    if format === :png && width === nothing
        width = png_width(p)
    end
    return mime, bytes, width
end

function render(mime::MIME, p)
    buffer = IOBuffer()
    show(buffer, mime, p)
    return take!(buffer)
end

# Width of an SVG document in CSS pixels, or `nothing` if its root element gives none in a
# supported unit. Only the start is searched, since the document can be very large.
function svg_width(bytes::AbstractVector{UInt8})
    start = String(bytes[begin:min(end, 2000)])
    root_width = r"<svg\s(?:[^>]*?\s)?width=[\"']([0-9]+(?:\.[0-9]+)?)(px|pt|)[\"']"
    found = match(root_width, start)
    found === nothing && return nothing
    pixels_per_unit = found[2] == "pt" ? 4 / 3 : 1
    return round(Int, parse(Float64, something(found[1])) * pixels_per_unit)
end

# A high resolution PNG has more pixels than the figure is meant to appear wide. Makie, for
# example, states the intended width in the `<img>` it writes as `text/html`. Looking for it
# is optional, so it must not cost an SVG rendering (the `text/html` of an object which
# offers SVG may be made from it) or lose a PNG which works.
function png_width(p)
    html = MIME"text/html"()
    (showable(MIME"image/svg+xml"(), p) || !showable(html, p)) && return nothing
    # Searching all of a large data URI can exceed the regex engine's match limit.
    start = try
        first(sprint(show, html, p), 1000)
    catch err
        err isa InterruptException && rethrow()
        @debug "figure_with_alt: no width from text/html" exception = (err, catch_backtrace())
        return nothing
    end
    found = match(r"\A\s*<img\s(?:[^>]*?\s)?width=[\"']?(\d+)(?=[\"'\s/>])", start)
    return found === nothing ? nothing : parse(Int, something(found[1]))
end

function image_content(src::String, attributes::Dict{String,Any}, width)
    get!(attributes, "style", "max-width:100%;height:auto")
    width === nothing || (attributes["width"] = width)
    delete!(attributes, "alt")
    return ImageContent(src, attributes)
end

# The accessible name goes on the image if there is one, and otherwise on the figure.
function figure_markup(image::ImageContent, alt, caption_id, description_id, blocks)
    return @htl(
        """<figure style="margin:0" aria-labelledby=$(caption_id)><img src=$(image.src) alt=$(alt) aria-describedby=$(description_id) $(image.attributes)>$(blocks)</figure>"""
    )
end

function figure_markup(html::HTMLContent, alt, caption_id, description_id, blocks)
    return @htl(
        """<figure style="margin:0" aria-label=$(alt) aria-describedby=$(description_id)>$(html.object)$(blocks)</figure>"""
    )
end

function Base.show(io::IO, m::MIME"text/html", figure::AccessibleFigure)
    id = string(rand(UInt64); base=16)
    caption_id = figure.caption === nothing ? nothing : "ptt-caption-$id"
    description_id = figure.description === nothing ? nothing : "ptt-description-$id"
    lang_code = get_language_code(figure.lang)

    # Browsers compute no description from the contents of a closed `<details>`, so assistive
    # technology is pointed to a hidden copy, which is not read anywhere else.
    description_block = if figure.description === nothing
        nothing
    else
        @htl(
            """<details><summary lang=$(isempty(lang_code) ? nothing : lang_code)>$(figure_description_str(figure.lang))</summary><div>$(figure.description)</div></details><div id=$(description_id) hidden>$(figure.description)</div>"""
        )
    end
    # The caption goes first, next to the figure. `<figcaption>` must be the first or last
    # child of `<figure>`, so it also holds the description, and only the inner element
    # names the figure.
    blocks = if figure.caption === nothing
        description_block
    else
        @htl(
            """<figcaption><div id=$(caption_id)>$(figure.caption)</div>$(description_block)</figcaption>"""
        )
    end

    markup = figure_markup(figure.content, figure.alt, caption_id, description_id, blocks)
    return show(io, m, markup)
end

Base.show(io::IO, ::MIME"text/plain", figure::AccessibleFigure) = print(io, figure.alt)
