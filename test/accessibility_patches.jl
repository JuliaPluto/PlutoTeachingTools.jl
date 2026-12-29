using PlutoTeachingTools
using Test

css(; kwargs...) = sprint(show, MIME"text/html"(), accessibility_patches(; kwargs...))

@testset "registry" begin
    names = accessibility_patch_names()
    @test names == [:admonition_contrast, :toc_target_size]
    @test allunique(names)
    for info in PlutoTeachingTools.A11Y_PATCHES
        @test startswith(info.upstream, "https://github.com/")
        @test !isempty(info.description)
    end
end

@testset "default applies every patch" begin
    out = css()
    @test count("<style", out) == 1
    @test occursin("min-height: 24px", out)
    @test occursin("--jl-info-accent-color: rgb(88, 120, 160)", out)   # Pluto #3610, option B (light)
    @test occursin("--jl-warn-color: rgb(88, 82, 25)", out)            # dark theme
    # Pluto defines its colors per color scheme, so both need an override.
    @test occursin("prefers-color-scheme: light", out)
    @test occursin("prefers-color-scheme: dark", out)
    # Scoped to notebook output, not the editor chrome.
    @test !occursin(r":root\s*\{", out)
end

@testset "selecting patches" begin
    only_toc = css(only = [:toc_target_size])
    @test occursin("min-height: 24px", only_toc)
    @test !occursin("--jl-info-accent-color", only_toc)

    no_toc = css(except = [:toc_target_size])
    @test !occursin("min-height: 24px", no_toc)
    @test occursin("--jl-info-accent-color", no_toc)

    @test css(only = Symbol[]) == css(except = accessibility_patch_names())
    @test !occursin("min-height", css(only = Symbol[]))
end

@testset "argument errors" begin
    err = @test_throws ArgumentError accessibility_patches(only = [:nope])
    @test occursin("toc_target_size", sprint(showerror, err.value))
    @test_throws ArgumentError accessibility_patches(except = [:nope])
    @test_throws ArgumentError accessibility_patches(only = [:toc_target_size], except = [:admonition_contrast])
end

@testset "idempotent" begin
    @test css() == css()
end
