"""
Figure with a text alternative, returned by [`figure_with_alt`](@ref).

A struct rather than bare HTML so that plain-text exports keep the description.
"""
struct AccessibleFigure{C,D,L<:AbstractLanguage}
    src::String
    alt::String
    attributes::Dict{String,Any}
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

# Example
```julia
figure_with_alt(plot(t, flux), "Flux versus time in days, with three transit dips")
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
    src, attributes = image_source(p)
    get!(attributes, "style", "max-width:100%;height:auto")
    width === nothing || (attributes["width"] = width)
    delete!(attributes, "alt")
    return AccessibleFigure(
        src, decorative ? "" : String(alt), attributes, caption, description, lang
    )
end

function image_source(r::Resource)
    if r.mime !== nothing && !startswith(string(r.mime), "image/")
        throw(ArgumentError("figure_with_alt needs an image resource, got $(r.mime)."))
    end
    return String(r.src),
    Dict{String,Any}(string(key) => value for (key, value) in r.html_attributes)
end

function image_source(p)
    for mime in (MIME"image/svg+xml"(), MIME"image/png"())
        if showable(mime, p)
            buffer = IOBuffer()
            show(buffer, mime, p)
            return "data:$(mime);base64,$(base64encode(take!(buffer)))", Dict{String,Any}()
        end
    end
    throw(
        ArgumentError(
            "figure_with_alt needs an object that can be shown as image/svg+xml or " *
            "image/png, got $(typeof(p)). With Plots.jl use the GR backend, " *
            "or save the figure to a file and pass LocalResource(path).",
        ),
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

    return show(
        io,
        m,
        @htl(
            """<figure style="margin:0" aria-labelledby=$(caption_id)><img src=$(figure.src) alt=$(figure.alt) aria-describedby=$(description_id) $(figure.attributes)>$(details_block)$(caption_block)</figure>"""
        ),
    )
end

Base.show(io::IO, ::MIME"text/plain", figure::AccessibleFigure) = print(io, figure.alt)
