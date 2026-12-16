# Build the API documentation:
#   julia --project=docs -e 'using Pkg; Pkg.instantiate()'
#   julia --project=docs docs/make.jl
# The site is written to docs/build. It is published under /api/ by the
# "Export Pluto notebooks" workflow, which rewrites gh-pages on every push to main,
# so this script deliberately does not call deploydocs.
using Documenter
using PlutoTeachingTools

# accessibility.md stays at the repository root, where GitHub shows it; Documenter needs a copy under docs/src.
cp(joinpath(@__DIR__, "..", "accessibility.md"), joinpath(@__DIR__, "src", "accessibility.md"); force=true)

const SITE_URL = "https://juliapluto.github.io/PlutoTeachingTools.jl/api/"

makedocs(;
    sitename="PlutoTeachingTools.jl",
    modules=[PlutoTeachingTools],
    repo=Documenter.Remotes.GitHub("JuliaPluto", "PlutoTeachingTools.jl"),
    authors="Eric Ford and contributors",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", nothing) == "true",
        canonical=SITE_URL,
        edit_link="main",
        assets=["assets/favicon.ico"],  # the site icon; regenerate with media/render_favicons.mjs
    ),
    pages=[
        "Home" => "index.md",
        "API reference" => "reference.md",
        "Accessibility" => "accessibility.md",
        "Courses and sites" => "courses.md",
    ],
    checkdocs=:exports, # fail if an exported name is missing from the manual
)
