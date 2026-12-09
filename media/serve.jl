# Serve a throwaway copy of example.jl with Pluto, for media/capture.mjs.
# capture.mjs edits the exercise cell and Pluto saves edits, so never point it at the repo's own example.jl.
#   julia media/serve.jl [port]
import Pkg
Pkg.activate(; temp=true)
Pkg.add("Pluto")
using Pluto
port = parse(Int, get(ARGS, 1, "1235"))
dir = mktempdir()
nb = joinpath(dir, "example.jl")
cp(joinpath(@__DIR__, "..", "example.jl"), nb)
println("Notebook copy for capture.mjs: ", nb)
Pluto.run(; launch_browser=false, port, notebook=nb,
          require_secret_for_open_links=false, require_secret_for_access=false)
