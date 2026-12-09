# Run with `julia contrib/test_uses_function.jl`. Kept out of `test/` on purpose, so that a
# Julia change breaking this extra does not fail the package's tests.
using Test

const uses_function = include("uses_function.jl")

# Student code lives in a submodule of `Main`, as it does in a Pluto workspace.
module StudentWork

my_sum(x) = reduce(+, x)
mean_reusing(x) = my_sum(x) / length(x)
mean_copied(x) = reduce(+, x) / length(x)

not_base_sum(x) = sum(x)
sneaky_sum(x) = not_base_sum(x)

qualified(x) = Base.sum(x)
as_argument(x) = map(sum, x)
broadcasted(x) = sum.(x)
anonymous(x) = map(a -> sum(a), x)
capturing(x, n) = map(a -> sum(a) + n, x)
generator(x) = prod(sum(a) for a in x)
local_function(x) = (g(a) = sum(a); g(x))
with_keyword(x; scale=1) = scale * sum(x)
typed_only(x::Vector{Float64}) = sum(x)

divides(x) = x[1] / 2
shadowed(sum) = sum + 1
field_access(x) = x.sum

factorial_recursive(n) = n < 2 ? 1 : n * factorial_recursive(n - 1)
factorial_loop(n) = foldl(*, 1:n; init=1)
ping(n) = n == 0 ? 0 : pong(n - 1)
pong(n) = ping(n)

const aliased_sum = sum
const lambda_sum = x -> sum(x)

variance(x) = my_sum((xi - mean_reusing(x))^2 for xi in x) / (length(x) - 1)

module Other
sum(x) = 0
end
same_name(x) = Other.sum(x)

end

using .StudentWork

@testset verbose = true "uses_function" begin
    @testset "reusing a function" begin
        @test uses_function(StudentWork.mean_reusing, StudentWork.my_sum)
        @test !uses_function(StudentWork.mean_copied, StudentWork.my_sum)
        @test !uses_function(StudentWork.my_sum, sum)
        # the generator captures `x`
        @test uses_function(StudentWork.variance, StudentWork.mean_reusing)
    end

    @testset "found through $(nameof(f))" for f in (
        StudentWork.sneaky_sum,
        StudentWork.qualified,
        StudentWork.as_argument,
        StudentWork.broadcasted,
        StudentWork.anonymous,
        StudentWork.capturing,
        StudentWork.generator,
        StudentWork.local_function,
        StudentWork.with_keyword,
        StudentWork.typed_only,
    )
        @test uses_function(f, sum)
    end

    @testset "no false positives" begin
        # library internals are not searched, even though some of them call `sum`
        @test !uses_function(StudentWork.divides, sum)
        @test !uses_function(StudentWork.shadowed, sum)
        @test !uses_function(StudentWork.field_access, sum)
        @test !uses_function(StudentWork.same_name, sum)
    end

    @testset "recursion" begin
        f = StudentWork.factorial_recursive
        @test uses_function(f, f)
        g = StudentWork.factorial_loop
        @test !uses_function(g, g)
        @test !uses_function(StudentWork.ping, sum)
    end

    @testset "answers that are not new methods" begin
        @test uses_function(StudentWork.aliased_sum, sum)
        @test !uses_function(prod, sum)
        @test uses_function(StudentWork.lambda_sum, sum)
    end
end
