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
                    lang=default_language[])
    figure_with_alt(p; decorative=true, kwargs...)

Display a plot or image with alternative text, so that screen reader users get its content
([WCAG 1.1.1](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content)).
Pluto shows plots as inline SVG without an accessible name.

`p` is anything that can be shown as `image/svg+xml` or `image/png` (such as a Plots.jl figure
using the GR backend), or an image `PlutoUI.Resource`, as returned by `LocalResource`.

Objects that can only be shown as `text/html`, such as an interactive Plots.jl figure using
the `plotly()` backend, stay interactive: `alt` names the `<figure>` around them, and their own
text and controls remain available to assistive technology. `decorative` and `width` do not
apply to them.

# Arguments
- `alt`: short text alternative. Required unless `decorative=true`.
  May also be passed as the keyword `alt`.

# Keywords
- `caption`: visible caption.
- `description`: longer description for complex charts, shown in a collapsed section
  (see [complex images](https://www.w3.org/WAI/tutorials/images/complex/)).
- `decorative`: the image carries no information, so assistive technology should skip it.
- `width`: image width, as in the HTML `width` attribute. The image never exceeds its container.

# Writing alternative text
The package can only check that `alt` exists, not that it is useful.
- Say what the chart shows and what the reader should take from it.
- Mention the axes and units.
- Do not start with "image of" or "plot of".
- Put trends and key numbers in `description` if they take more than a sentence.
- Compute numbers that depend on the data or on a widget, and interpolate them, so that the
  text stays true when the figure changes.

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
    if length(alt) > 150
        @warn "alt text is longer than 150 characters. Consider moving details to the `description` keyword." maxlog = 1
    end
    content = figure_content(p, decorative, width)
    return AccessibleFigure(content, decorative ? "" : String(alt), caption, description, lang)
end

function figure_content(r::Resource, decorative::Bool, width)
    if r.mime !== nothing && !startswith(string(r.mime), "image/")
        throw(ArgumentError("figure_with_alt needs an image resource, got $(r.mime)."))
    end
    attributes = Dict{String,Any}(string(key) => value for (key, value) in r.html_attributes)
    return image_content(String(r.src), attributes, width)
end

function figure_content(p, decorative::Bool, width)
    for mime in (MIME"image/svg+xml"(), MIME"image/png"())
        if showable(mime, p)
            buffer = IOBuffer()
            show(buffer, mime, p)
            src = "data:$(mime);base64,$(base64encode(take!(buffer)))"
            return image_content(src, Dict{String,Any}(), width)
        end
    end
    if !showable(MIME"text/html"(), p)
        throw(
            ArgumentError(
                "figure_with_alt needs an object that can be shown as image/svg+xml, " *
                "image/png or text/html, got $(typeof(p)). " *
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

    details_block = if figure.description === nothing
        nothing
    else
        @htl(
            """<details><summary lang=$(isempty(lang_code) ? nothing : lang_code)>$(figure_description_str(figure.lang))</summary><div id=$(description_id)>$(figure.description)</div></details>"""
        )
    end
    caption_block = if figure.caption === nothing
        nothing
    else
        @htl("""<figcaption id=$(caption_id)>$(figure.caption)</figcaption>""")
    end

    markup = figure_markup(
        figure.content, figure.alt, caption_id, description_id, (details_block, caption_block)
    )
    return show(io, m, markup)
end

Base.show(io::IO, ::MIME"text/plain", figure::AccessibleFigure) = print(io, figure.alt)
