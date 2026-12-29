# Unsupported extra: PlutoTeachingTools does not load this file, and it is not part of the
# package API. It relies on Julia internals, so a new Julia release can break it, possibly by
# giving wrong answers rather than raising an error.
# The "Contrib extras" CI workflow shows which Julia versions it currently works on.
#
# Load it in a Pluto notebook with this cell. The assignment is needed, because Pluto cannot
# see which names an included file defines.
#
#     uses_function = include(joinpath(pkgdir(PlutoTeachingTools), "contrib", "uses_function.jl"))
#
# Then call it from a feedback cell:
#
#     uses_function(my_mean, my_sum)  # did `my_mean` reuse `my_sum`?
#     uses_function(my_sum, sum)      # did `my_sum` fall back on `sum`?
#
# Non-public names used: Base._methods_by_ftype, Base.get_world_counter, Base.moduleroot,
# Base.uncompressed_ast, Core.ReturnNode, Core.SSAValue
#
# Based on an approach by Mikhail Kagalenko:
# https://discourse.julialang.org/t/introspection-for-checking-an-implementation/132495/11

module NotebookReflection

"""
    uses_function(f, target) -> Bool

Check whether a student's function `f` refers to the function `target`, for example to
see that they reused a function they wrote earlier instead of copying its body, or that
they did not call the built-in they were asked to re-implement.

```julia
uses_function(my_mean, my_sum)  # did `my_mean` reuse `my_sum`?
uses_function(my_sum, sum)      # did `my_sum` fall back on `sum`?
```

All methods of `f` are searched, along with the notebook (or REPL) functions they refer
to. Code from packages and `Base` is not searched, so a `target` that a library function
calls internally does not count.

This is a hint for feedback, not a safeguard against cheating. The source is inspected
without running it, so calls made through `eval`, `getfield` or a function received as an
argument are missed, and so is a re-implementation such as `reduce(+, x)` for `sum(x)`.
Any reference counts, including one in a branch that never runs.
"""
function uses_function(f::Function, target)
    methods_to_search = student_methods(typeof(f))
    # `my_sum = sum` defines no method of the student's own to search
    isempty(methods_to_search) && return f === target
    return refers_to(methods_to_search, target, Set{Method}())
end

function refers_to(methods_to_search, target, visited::Set{Method})
    for method in methods_to_search
        method in visited && continue
        push!(visited, method)
        for value in referenced_values(method)
            value === target && return true
            T = searchable_type(value)
            T === nothing && continue
            refers_to(student_methods(T), target, visited) && return true
        end
    end
    return false
end

# Closures, generators and inner functions appear as their type rather than as a function
searchable_type(value::Function) = typeof(value)
function searchable_type(value::Union{DataType,UnionAll})
    is_closure = value <: Function && startswith(String(nameof(value)), '#')
    return is_closure ? value : nothing
end
searchable_type(value) = nothing

# Pluto evaluates cells in submodules of `Main`, while `Base` and packages are their own roots
function student_methods(@nospecialize(T))
    matches = Base._methods_by_ftype(Tuple{T,Vararg{Any}}, -1, Base.get_world_counter())
    return Method[
        match.method for match in matches if
        Base.moduleroot(match.method.module) === Main && isdefined(match.method, :source)
    ]
end

function referenced_values(method::Method)
    code = Base.uncompressed_ast(method).code
    values = Any[]
    foreach(statement -> collect_values!(values, statement, code), code)
    return values
end

function collect_values!(values, node, code)
    value = resolve_global(node, code)
    value === nothing || push!(values, value)
    if node isa Expr
        foreach(arg -> collect_values!(values, arg, code), node.args)
    elseif node isa Core.ReturnNode && isdefined(node, :val)
        collect_values!(values, node.val, code)
    end
    return values
end

resolve_global(node, code) = nothing
function resolve_global(ref::GlobalRef, code)
    return isdefined(ref.mod, ref.name) ? getfield(ref.mod, ref.name) : nothing
end
# Since Julia 1.11 `Base.sum` is lowered to `getproperty` on an earlier statement
function resolve_global(ex::Expr, code)
    (Meta.isexpr(ex, :call, 3) && ex.args[3] isa QuoteNode) || return nothing
    resolve_global(ex.args[1], code) === Base.getproperty || return nothing
    mod = ex.args[2]
    mod isa Core.SSAValue && (mod = code[mod.id])
    mod = resolve_global(mod, code)
    mod isa Module || return nothing
    return resolve_global(GlobalRef(mod, ex.args[3].value), code)
end

end # module

# the value returned by `include`
NotebookReflection.uses_function
