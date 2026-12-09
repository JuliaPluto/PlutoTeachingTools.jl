@testset "WidthOverDocs" begin
    html_str = repr(MIME"text/html"(), WidthOverDocs())
    # WCAG 2.4.7 (Focus Visible): keyboard focus on the checkbox must be
    # visibly indicated via a :focus-visible outline rule.
    @test occursin("#width-over-livedocs:focus-visible", html_str)
    @test occursin("outline", html_str)
end

@testset "expected_failure" begin
    html(x) = repr(MIME"text/html"(), x)
    german = PlutoTeachingTools.PTTGerman.GermanGermany()
    boom() = error("boom")

    @testset "shows the error outside Pluto" begin
        out = html(expected_failure(boom))
        @test occursin("Expected error message", out)
        @test occursin("boom", out)
        @test !occursin('\e', out)
    end

    @testset "leaves the message to Pluto's display inside Pluto" begin
        out = repr(MIME"text/html"(), expected_failure(boom); context=:is_pluto => true)
        @test occursin("boom", out)
        @test !occursin("<pre>", out)
    end

    @testset "warns when nothing is thrown" begin
        out = html(expected_failure(() -> 1))
        @test occursin("admonition warning", out)
        @test occursin("evaluated successfully", out)
    end

    @testset "does not swallow interrupts" begin
        @test_throws InterruptException expected_failure(() -> throw(InterruptException()))
    end

    @testset "expected exception type" begin
        @test occursin("DomainError", html(expected_failure(() -> sqrt(-1.0), DomainError)))
        @test_throws ErrorException expected_failure(boom, DomainError)
        out = html(expected_failure(DomainError) do
            sqrt(-1.0)
        end)
        @test occursin("DomainError", out)
    end

    @testset "accessibility" begin
        for f in (boom, () -> 1)
            out = html(expected_failure(f; lang=german))
            @test occursin(r"lang=.de.", out)
            @test occursin(r"role=.status.", out)
            @test occursin(r"aria-live=.polite.", out)
        end
        # Julia's error messages are English whatever the notebook language is.
        @test occursin(r"<div lang=.en.", html(expected_failure(boom; lang=german)))
    end
end
