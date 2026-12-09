# Build the API documentation:
#   julia --project=docs -e 'using Pkg; Pkg.instantiate()'
#   julia --project=docs docs/make.jl
# The site is written to docs/build. It is published under /api/ by the
# "Export Pluto notebooks" workflow, which rewrites gh-pages on every push to main,
# so this script deliberately does not call deploydocs.
using Documenter
using PlutoTeachingTools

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
    ),
    pages=["Home" => "index.md", "API reference" => "reference.md"],
    checkdocs=:exports, # fail if an exported name is missing from the manual
)
