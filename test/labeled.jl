using PlutoTeachingTools
using PlutoUI: CheckBox
using HypertextLiteral: @htl
using Markdown
using Test

label_html(x; context...) = sprint(show, MIME"text/html"(), x; context=IOContext(devnull, context...))

# Stands in for a widget whose output depends on the display it is shown on.
struct ContextProbe end
function Base.show(io::IO, ::MIME"text/html", ::ContextProbe)
    print(io, "<input data-probe=\"", get(io, :probe, "lost"), "\">")
end

@testset "label wraps the widget" begin
    out = label_html(labeled("Ready?", CheckBox()))
    @test startswith(out, "<label")
    @test endswith(out, "</label>")
    @test occursin(r"Ready\? </span><input type=\"checkbox\"", out)
    @test !occursin("clip-path", out)
end

@testset "widget sees the display context" begin
    @test occursin("data-probe=\"kept\"", label_html(labeled("x", ContextProbe()); probe="kept"))
end

@testset "strings are escaped" begin
    out = label_html(labeled("a <b>", CheckBox(); after="<i>"))
    @test occursin("a &lt;b>", out)
    @test occursin("&lt;i>", out)
end

@testset "Markdown is inline" begin
    out = label_html(labeled(md"non-high-*z* quasars", CheckBox(); after=md"**now**"))
    @test occursin("non-high-<em>z</em> quasars", out)
    @test occursin("<strong>now</strong>", out)
    @test !occursin("<p>", out)
    @test !occursin("<div", out)
end

@testset "Markdown with several blocks is kept" begin
    out = label_html(labeled(md"""
        one

        two""", CheckBox()))
    @test count("<p>", out) == 2
    @test occursin("<div class=\"markdown\">", out)
end

@testset "HTML labels" begin
    @test occursin("<i>z</i>", label_html(labeled(@htl("<i>z</i>"), CheckBox())))
end

@testset "hidden label" begin
    out = label_html(labeled("Row 1", CheckBox(); hide_label=true))
    @test count("clip-path:inset(50%)", out) == 2
    @test occursin("Row 1", out)
end
