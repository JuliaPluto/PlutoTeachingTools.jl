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
    @test_logs (:warn, r"150 characters") figure_with_alt(FakePlot(); alt="a"^151)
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
