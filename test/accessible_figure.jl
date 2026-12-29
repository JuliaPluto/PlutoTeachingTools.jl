using PlutoTeachingTools: PlutoTeachingTools
import PlutoUI

struct FakePlot end
Base.show(io::IO, ::MIME"image/svg+xml", ::FakePlot) = print(io, "<svg></svg>")

struct FakePNG end
Base.show(io::IO, ::MIME"image/png", ::FakePNG) = write(io, UInt8[0x89, 0x50])

html(x) = repr(MIME"text/html"(), x)

struct FakeInteractive end
function Base.show(io::IO, ::MIME"text/html", ::FakeInteractive)
    return print(io, "<div class=interactive data-context=\"", get(io, :probe, "none"), "\"></div>")
end

@testset "interactive HTML" begin
    figure = figure_with_alt(FakeInteractive(), "A surface"; caption="Cap", description="Long")
    out = sprint(show, MIME"text/html"(), figure; context=:probe => "passed")
    @test occursin(r"<figure[^>]*aria-label=.A surface", out)
    # The content is shown on the display's own `io`, not converted to an image.
    @test occursin("class=interactive data-context=\"passed\"", out)
    @test !occursin("<img", out)
    @test occursin("<figcaption", out)
    @test occursin("<details", out)
    @test_throws ArgumentError figure_with_alt(FakeInteractive(); decorative=true)
    @test_throws ArgumentError figure_with_alt(FakeInteractive(), "a"; width=100)
    @test repr(MIME"text/plain"(), figure) == "A surface"
end

@testset "image from a plot" begin
    out = html(figure_with_alt(FakePlot(); alt="A \"quoted\" <b> description"))
    @test occursin("<figure", out)
    @test occursin("<img", out)
    @test occursin("data:image/svg+xml;base64,", out)
    @test occursin("&quot;quoted&quot; &lt;b", out)
    @test occursin("max-width:100%", out)
    @test !occursin("<figcaption", out)
    @test !occursin("<details", out)
    @test occursin("data:image/png;base64,", html(figure_with_alt(FakePNG(); alt="dots")))
end

@testset "positional and keyword alt" begin
    positional = figure_with_alt(FakePlot(), "dots")
    @test positional.alt == "dots"
    @test figure_with_alt(FakePlot(); alt="dots").alt == "dots"
    @test figure_with_alt(FakePlot(), "dots"; alt="dots").alt == "dots"
    @test_throws ArgumentError figure_with_alt(FakePlot(), "dots"; alt="lines")
    @test occursin("Cap", html(figure_with_alt(FakePlot(), "dots"; caption="Cap")))
end

@testset "alt text rules" begin
    @test_throws ArgumentError figure_with_alt(FakePlot())
    @test_throws ArgumentError figure_with_alt(FakePlot(); alt="  ")
    @test occursin(r"alt=(''|\"\")", html(figure_with_alt(FakePlot(); decorative=true)))
    @test_logs (:warn, r"500 characters") figure_with_alt(FakePlot(); alt="a"^501)
    @test_logs figure_with_alt(FakePlot(); alt="a"^500)
    @test_logs figure_with_alt(FakePlot(); alt="a"^501, long_alt=true)
    @test_throws ArgumentError figure_with_alt(1.0; alt="a number")
end

@testset "caption and description" begin
    out = html(figure_with_alt(FakePlot(); alt="a", caption="Cap", description="Long"))
    @test occursin("<figcaption", out)
    @test occursin("aria-labelledby", out)
    @test occursin("aria-describedby", out)
    @test occursin("<details", out)
    @test occursin("Figure description", out)
end

# The caption belongs next to the figure, and `<figcaption>` must be its first or last child,
# so the description goes inside it. Only the caption's own element names the figure.
@testset "caption before description" begin
    for p in (FakePlot(), FakeInteractive())
        out = html(figure_with_alt(p, "a"; caption="Short", description="Long story"))
        @test occursin(
            r"<figcaption><div id=.ptt-caption-\w+.[^>]*>Short</div><details>.*</div></figcaption></figure>"s,
            out,
        )
    end
    out = html(figure_with_alt(FakePlot(), "a"; caption="Short", description="Long story"))
    id = match(r"<figure[^>]*aria-labelledby=.(ptt-caption-\w+)", out)[1]
    @test occursin(Regex("<div id=.$id.[^>]*>Short</div>"), out)
    out = html(figure_with_alt(FakePlot(), "a"; description="Long story"))
    @test !occursin("<figcaption", out)
end

@testset "resources and plain text" begin
    resource = PlutoUI.Resource("https://example.org/duck.png", :width => 100)
    out = html(figure_with_alt(resource; alt="A duck"))
    @test occursin("duck.png", out)
    @test occursin("A duck", out)
    @test occursin("width", out)
    sound = PlutoUI.Resource("https://example.org/duck.mp3")
    @test_throws ArgumentError figure_with_alt(sound; alt="quack")
    @test occursin("A duck", repr(MIME"text/plain"(), figure_with_alt(resource; alt="A duck")))
end

struct FakeAnimation end
Base.show(io::IO, ::MIME"image/gif", ::FakeAnimation) = print(io, "GIF89a")
Base.show(io::IO, ::MIME"text/html", ::FakeAnimation) = print(io, "<img>")

# A plot whose SVG has a given size.
struct FakeBigPlot
    svg_bytes::Int
end
Base.show(io::IO, ::MIME"image/svg+xml", p::FakeBigPlot) = print(io, " "^p.svg_bytes)
Base.show(io::IO, ::MIME"image/png", ::FakeBigPlot) = write(io, UInt8[0x89, 0x50])

struct FakeBigSVG end
Base.show(io::IO, ::MIME"image/svg+xml", ::FakeBigSVG) = print(io, " "^(2^21 + 1))

@testset "animation" begin
    out = html(figure_with_alt(FakeAnimation(), "A moving wave"; width=100))
    @test occursin("data:image/gif;base64,", out)
    @test occursin(r"<img[^>]*alt=.A moving wave", out)
end

@testset "large SVG" begin
    small = html(figure_with_alt(FakeBigPlot(2^21), "few points"))
    @test occursin("data:image/svg+xml;base64,", small)
    large = html(figure_with_alt(FakeBigPlot(2^21 + 1), "many points"))
    @test occursin("data:image/png;base64,", large)
    # Without a PNG there is nothing to fall back to.
    only_svg = html(figure_with_alt(FakeBigSVG(), "many points"))
    @test occursin("data:image/svg+xml;base64,", only_svg)
end

# A plot with a large SVG with a given root element, and a PNG.
struct FakeSizedPlot
    root::String
end
function Base.show(io::IO, ::MIME"image/svg+xml", p::FakeSizedPlot)
    return print(io, "<?xml version=\"1.0\"?>\n", p.root, " "^(2^21))
end
Base.show(io::IO, ::MIME"image/png", ::FakeSizedPlot) = write(io, UInt8[0x89, 0x50])

@testset "PNG in place of a large SVG takes its width" begin
    attributes(root; kwargs...) =
        figure_with_alt(FakeSizedPlot(root), "dots"; kwargs...).content.attributes
    @test attributes("<svg width=\"432pt\" height=\"288pt\">")["width"] == 576
    @test attributes("<svg xmlns='a' width='600' height='400'>")["width"] == 600
    @test attributes("<svg width=\"12.4px\">")["width"] == 12
    @test attributes("<svg width=\"432pt\">"; width=100)["width"] == 100
    for root in ("<svg width=\"100%\">", "<svg width=\"6in\">", "<svg stroke-width=\"2\">")
        @test !haskey(attributes(root), "width")
    end
end

struct FakeRetinaPNG
    markup::String
end
Base.show(io::IO, ::MIME"image/png", ::FakeRetinaPNG) = write(io, UInt8[0x89, 0x50])
Base.show(io::IO, ::MIME"text/html", p::FakeRetinaPNG) = print(io, p.markup)

@testset "intended width of a high resolution PNG" begin
    sized(markup; kwargs...) = figure_with_alt(FakeRetinaPNG(markup), "dots"; kwargs...)
    makie = sized("<img width=300 height=220 style='height: auto;' src=\"data:,\">")
    @test makie.content.attributes["width"] == 300
    @test sized("<img src='a.png' width=\"40\"/>").content.attributes["width"] == 40
    @test sized("<img width=300 src='a.png'>"; width=100).content.attributes["width"] == 100
    for markup in ("<img width=\"50%\">", "<img data-width=9>", "<div><img width=9></div>")
        @test !haskey(sized(markup).content.attributes, "width")
    end
    huge = "src='" * "a"^(3 * 10^7) * "'"
    @test !haskey(sized("<img $huge>").content.attributes, "width")
    @test sized("<img width=7 $huge>").content.attributes["width"] == 7
end

struct FakeBoth end
Base.show(io::IO, ::MIME"image/svg+xml", ::FakeBoth) = print(io, "<svg></svg>")
Base.show(io::IO, ::MIME"text/html", ::FakeBoth) = print(io, "<div class=both></div>")

@testset "interactive keyword" begin
    @test occursin("<img", html(figure_with_alt(FakeBoth(), "a")))
    out = html(figure_with_alt(FakeBoth(), "a"; interactive=true))
    @test occursin("<div class=both>", out)
    @test occursin(r"<figure[^>]*aria-label=.a", out)
    @test !occursin("<img", out)
    @test_throws ArgumentError figure_with_alt(FakeBoth(), "a"; interactive=true, width=100)
    @test_throws ArgumentError figure_with_alt(FakeBoth(); interactive=true, decorative=true)
    @test_throws ArgumentError figure_with_alt(FakePlot(), "a"; interactive=true)
    resource = PlutoUI.Resource("https://example.org/duck.png")
    @test_throws ArgumentError figure_with_alt(resource, "a"; interactive=true)
end

struct FakePart end
Base.show(io::IO, ::MIME"text/plain", ::FakePart) = print(io, "<Axes>", "x"^500)

@testset "unshowable object is identified" begin
    message = try
        figure_with_alt(FakePart(), "axes")
    catch err
        sprint(showerror, err)
    end
    @test occursin("FakePart: <Axes>", message)
    @test occursin("Pass the whole figure", message)
    @test !occursin("x"^100, message)
end

# PNG four times as wide, in pixels, as the figure is meant to appear.
struct FakeBothImages end
Base.show(io::IO, ::MIME"image/svg+xml", ::FakeBothImages) = print(io, "<svg width=\"300\"></svg>")
Base.show(io::IO, ::MIME"image/png", ::FakeBothImages) = write(io, UInt8[0x89, 0x50])

@testset "format keyword" begin
    figure(p; kwargs...) = figure_with_alt(p, "dots"; kwargs...)
    @test occursin("data:image/svg+xml;base64,", html(figure(FakeBothImages())))
    png = figure(FakeBothImages(); format=:png)
    @test startswith(png.content.src, "data:image/png;base64,")
    # The SVG is not rendered to find a width, so the PNG has its own size.
    @test !haskey(png.content.attributes, "width")
    @test figure(FakeBothImages(); format=:png, width=50).content.attributes["width"] == 50
    retina = FakeRetinaPNG("<img width=300 src='a.png'>")
    @test figure(retina; format=:png).content.attributes["width"] == 300
    # A large SVG is kept when it is asked for.
    svg = figure(FakeBigPlot(2^21 + 1); format=:svg)
    @test startswith(svg.content.src, "data:image/svg+xml;base64,")
    @test_throws "cannot be shown as image/png" figure(FakePlot(); format=:png)
    @test_throws "cannot be shown as image/svg+xml" figure(FakePNG(); format=:svg)
    @test_throws "cannot be shown as image/png" figure(FakeInteractive(); format=:png)
    @test_throws ":png or :svg" figure(FakeBothImages(); format=:jpg)
    @test_throws "format" figure(FakeBoth(); format=:svg, interactive=true)
    resource = PlutoUI.Resource("https://example.org/duck.png")
    @test_throws "format" figure(resource; format=:png)
end

# Browsers do not compute a description from the contents of a closed `<details>`, but they
# do from an element which is itself `hidden`.
@testset "description while collapsed" begin
    for p in (FakePlot(), FakeInteractive())
        out = html(figure_with_alt(p, "a"; description="Long story"))
        id = match(r"aria-describedby=.(ptt-description-\w+)", out)[1]
        @test occursin(Regex("<div id=.$id. hidden[^>]*>Long story</div>"), out)
        @test occursin(r"<details>.*<div>Long story</div></details>"s, out)
        @test count("id=", out) == count(r"id=.ptt-description", out) == 1
    end
    @test !occursin("hidden", html(figure_with_alt(FakePlot(), "a")))
end

# A failing renderer can write nothing without throwing, as Gaston.jl does when gnuplot fails.
struct FakeSilentFailure end
Base.show(::IO, ::MIME"image/svg+xml", ::FakeSilentFailure) = nothing
Base.show(::IO, ::MIME"image/png", ::FakeSilentFailure) = nothing

@testset "empty output" begin
    figure(; kwargs...) = figure_with_alt(FakeSilentFailure(), "a"; kwargs...)
    @test_throws "as image/svg+xml wrote nothing" figure()
    @test_throws "as image/png wrote nothing" figure(; format=:png)
end

# PNG works, SVG fails, and `text/html` is made from the SVG, as for some Plots.jl backends.
struct FakeBrokenSVG
    svg_calls::Base.RefValue{Int}
end
function Base.show(::IO, ::MIME"image/svg+xml", p::FakeBrokenSVG)
    p.svg_calls[] += 1
    return error("SVG renderer failed")
end
Base.show(io::IO, ::MIME"image/png", ::FakeBrokenSVG) = write(io, UInt8[0x89, 0x50])
Base.show(io::IO, ::MIME"text/html", p::FakeBrokenSVG) = show(io, MIME"image/svg+xml"(), p)

struct FakeBrokenHTML end
Base.show(io::IO, ::MIME"image/png", ::FakeBrokenHTML) = write(io, UInt8[0x89, 0x50])
Base.show(::IO, ::MIME"text/html", ::FakeBrokenHTML) = error("HTML renderer failed")

@testset "width discovery is optional" begin
    p = FakeBrokenSVG(Ref(0))
    figure = figure_with_alt(p, "dots"; format=:png)
    @test startswith(figure.content.src, "data:image/png;base64,")
    @test !haskey(figure.content.attributes, "width")
    @test p.svg_calls[] == 0
    @test figure_with_alt(p, "dots"; format=:png, width=50).content.attributes["width"] == 50
    @test p.svg_calls[] == 0
    for kwargs in ((;), (; format=:png))
        figure = figure_with_alt(FakeBrokenHTML(), "dots"; kwargs...)
        @test startswith(figure.content.src, "data:image/png;base64,")
        @test !haskey(figure.content.attributes, "width")
    end
end
