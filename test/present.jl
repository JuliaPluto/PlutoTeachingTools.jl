@testset "Columns" begin
    cols = Columns(md"a", md"b", md"c")
    html_str = repr(MIME"text/html"(), cols)
    # the stacking rule targets the class on the row, so the row must carry it
    @test count("class='ptt-columns' style='display: flex; flex-direction: row;'", html_str) == 1
    @test occursin("@media (max-width: 600px)", html_str)
    @test occursin(".ptt-columns { flex-direction: column !important; row-gap: 1rem; }", html_str)
    # the stacked layout hides the percentage gaps (two for three columns)
    @test occursin(".ptt-columns > .ptt-columns-gap { display: none !important; }", html_str)
    @test count("class='ptt-columns-gap'", html_str) == 2

    # deterministic output: identical calls give identical HTML
    @test html_str == repr(MIME"text/html"(), Columns(md"a", md"b", md"c"))

    # can still be composed with other ExperimentalLayout elements
    @test occursin("class='ptt-columns'", repr(MIME"text/html"(), PlutoTeachingTools.Div([cols])))

    # one column has no gap; a zero gap still emits a (zero-width) gap div
    @test count("class='ptt-columns-gap'", repr(MIME"text/html"(), Columns(md"a"))) == 0
    @test occursin("flex: 0 0 0%", repr(MIME"text/html"(), Columns(md"a", md"b"; gap=0)))
end

@testset "TwoColumn" begin
    html_str = repr(MIME"text/html"(), TwoColumn(md"a", md"b"))
    @test count("class='ptt-columns' ", html_str) == 1
    @test count("class='ptt-columns-gap'", html_str) == 1
end

@testset "ThreeColumn" begin
    html_str = repr(MIME"text/html"(), ThreeColumn(md"a", md"b", md"c"))
    @test count("class='ptt-columns' ", html_str) == 1
    @test count("class='ptt-columns-gap'", html_str) == 2
end

@testset "TwoColumnWideLeft/Right" begin
    flexes(x) = [parse(Float64, m[1]) for m in eachmatch(r"flex: 0 1 ([0-9.]+)%", repr(MIME"text/html"(), x))]
    left = flexes(TwoColumnWideLeft(md"a", md"b"))
    right = flexes(TwoColumnWideRight(md"a", md"b"))
    @test length(left) == 2 && left[1] > left[2]
    @test length(right) == 2 && right[1] < right[2]
    @test right == reverse(left)
    @test occursin("class='ptt-columns'", repr(MIME"text/html"(), TwoColumnWideLeft(md"a", md"b")))
end

@testset "ChooseDisplayMode" begin
    html_str = repr(MIME"text/html"(), ChooseDisplayMode())
    # WCAG 2.4.7 (Focus Visible): keyboard focus on the checkboxes must be
    # visibly indicated via an :focus-visible outline rule.
    @test occursin("#width-over-livedocs:focus-visible", html_str)
    @test occursin("#present-mode:focus-visible", html_str)
    @test occursin("outline", html_str)
    # WCAG 1.3.1 / 4.1.2: each label must point at an existing checkbox, or the checkbox
    # has no accessible name and clicking the text does nothing.
    ids = [m[1] for m in eachmatch(r"\sid=\"([^\"]+)\"", html_str)]
    targets = [m[1] for m in eachmatch(r"<label for=\"([^\"]+)\"", html_str)]
    @test targets == ["width-over-livedocs", "present-mode"]
    @test issubset(targets, ids)
end
