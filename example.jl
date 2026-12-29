### A Pluto.jl notebook ###
# v1.1.0

#> [frontmatter]
#> tags = ["basic", "julia", "pluto", "plutoteachingtools", "examples"]
#> title = "PlutoTeachingTools.jl Examples"
#> license_url = "https://creativecommons.org/licenses/by-sa/4.0/"
#> date = "2024-09-24"
#> description = "Demonstrates functions and patterns for making tutorials in Pluto with PlutoTeachingTools"
#> image = "https://avatars.githubusercontent.com/u/74617459?s=200&v=4"
#> license = "CC BY-SA 4.0"
#> 
#>     [[frontmatter.author]]
#>     name = "Eric Ford"
#>     url = "https://github.com/eford"

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ dee4aa68-e5eb-4a8a-869f-867e61de5ec5
using PlutoUI    # Provides widgets like Select

# ╔═╡ 3f8dc975-b091-4dbe-bd48-c33236e61ece
using LaTeXStrings

# ╔═╡ 537f8ef3-a66f-4da3-a4f7-8c5b1eb58225
using ShortCodes, MarkdownLiteral

# ╔═╡ 2236d8e7-6e13-4b79-b90e-34f3d3bf2d77
using PlutoLinks

# ╔═╡ cd581a51-fb2b-4579-9a7d-0d723ad5d467
md"# [PlutoTeachingTools.jl](https://github.com/JuliaPluto/PlutoTeachingTools.jl) Examples"

# ╔═╡ 9b272420-8ab0-4b8e-9c4f-bf81a56227db
md"""
This notebook demonstrates how to use the functions from the [PlutoTeachingTools.jl](https://github.com/JuliaPluto/PlutoTeachingTools.jl) package, as well as some common patterns for creating lab tutorials.
The [API reference](https://juliapluto.github.io/PlutoTeachingTools.jl/api/reference/) documents every function and its optional arguments, including several not demonstrated here.
"""

# ╔═╡ f0704e56-7e97-4c92-bbdd-76d7a873e6d8
TableOfContents()   # from PlutoUI

# ╔═╡ 84ccb960-41f8-430d-bd73-a7c0248cfb95
md"""
Language for common prompts: $(@bindname lang Select([
    "en" => "English",
    "fr" => "French/Français",
    "de" => "German/Deutsch",
    "es" => "Spanish/Español",
    "ru" => "Russian/Русский",
    "zh" => "Chinese/中文",
]))
"""  # Copied from src/i8n/i8n.jl since needed before loading PlutoTeachingTools

# ╔═╡ 657c3eea-1ef6-11ed-3e82-5daad2bc19a1
begin
    using PlutoTeachingTools
    # Optionally override default language choice (lang defined in widget above)
	set_language!(PlutoTeachingTools.get_language(lang))
end;

# ╔═╡ d173896e-021a-4b2c-b913-62c5a2320341
md"""
## Common Note Boxes
"""

# ╔═╡ 9ceaa0a3-0e68-4373-add9-49b6fa908b39
hint(md"It may be useful to make use of the identity $\sin \theta^2 + \cos \theta^2 =1$.")

# ╔═╡ 4f968b5c-cb11-4d22-ad5b-5ec9c7c94c87
danger(md"Don't forget to commit your saved notebook to your repository.")

# ╔═╡ 8c3f1fe2-c934-4743-b30b-07dc97aeac46
almost(md"You're right that the answer is a positive number, but the value isn't quite right.")

# ╔═╡ 12619e7d-5360-4d71-9a2d-5cf0385f0bcf
question_box(md"Why does the stone have a greater force?")

# ╔═╡ 947ce2c8-42e3-4704-89b2-c1968077212b
warning_box(md"Be extra careful here.")

# ╔═╡ 04ccfd06-ce54-4dc0-86c0-e7afa2fdbc6c
blockquote("A insightful quote that spans two lines.")

# ╔═╡ e9c10995-ff3d-4a47-82d1-051b0b7cc65d
blockquote(
    "Logic will get you from A to B.  Imagination will take you everywhere.",
    md"-- A. Einstein",
)

# ╔═╡ 4758e75c-1729-4dab-964c-7a2ee9798534
TODO("Remember to add good documentation.")

# ╔═╡ 39766d40-81a8-498b-83d9-c6f27c131db7
TODO("Remember to add good documentation."; heading="TODO #2")

# ╔═╡ 462025ab-b520-499d-9925-4b5770b80355
md"""
# Automatic answer checking
You can use these little helper functions to write **automatic exercise grading** to Pluto notebooks. These checks run while students work on their homework, giving instant feedback while they are working on a solution.

To see this in action, take a look at the section **"Guided assignments"** in [the Pluto documentation (Education section)](https://plutojl.org/en/docs/education/#Guided-assignments).

!!! info "Not for autograding"
	These boxes don't help with automatically checking `.jl` notebook file submissions and grading automatically. Ask the Julia discourse or Pluto zulip to learn more about this.
"""

# ╔═╡ 3eb5bc16-40f7-433e-a5fc-7613068a1e03
md"""
## How to use these boxes
You can write your exercise in 4 parts:
1. The problem statement
2. A function definition, with `missing` as the placeholder content. Students will write their solution here
3. One or two testing invocations of the function. This lets students test their function while writing.
4. A hidden cell with automatic answer checking (using the blocks below).

Because of Pluto's reactivity, 3 and 4 will automatically re-run when the student updates 2! Let's see this in action.
"""

# ╔═╡ 203cd7f2-5787-42c0-8fb5-1a5b5844edf4


# ╔═╡ 7a0154a8-ded9-4171-92e8-c42cad570721


# ╔═╡ 6c3e8592-d76e-4c15-87d5-6e4aa6e7e8bc
md"""
**👉 Exercise:** Write a function that finds the smallest number in a vector.
"""

# ╔═╡ ff6acd6d-d884-4d07-878a-ee20072a0826
function smallest_number(xs::Vector{<:Real})
	# Write your answer here!
	return missing
end

# ╔═╡ cc068178-9bc1-4ce4-9bd3-c03900d7ff8f
smallest_number([5,4,2000,30])

# ╔═╡ 4c67f56a-f9ff-4eba-9083-0c70d10ce09b
smallest_number([5])

# ╔═╡ 480dd2a0-8b37-42fa-855e-cd00fe50e1bb
let
	test_result = smallest_number([99, 100, 101, 2000, 12])
	if ismissing(test_result)
		still_missing()
	elseif test_result == 2000
		almost(md"Whoops, you got the biggest number, not the smallest")
	elseif test_result == 12
		correct()
	else
		keep_working()
	end
end

# ╔═╡ c2180e12-c37a-461c-812a-80129d73426a
md"""
*Note: Normally, the code is hidden for the cell above!*
"""

# ╔═╡ 399f5b73-a554-4a98-acad-d4dd516865ad
md"""
## Some useful boxes
"""

# ╔═╡ a02f3663-af9b-470f-922c-2ca6c188cd37
md"""
!!! warning "Return type note"
	`correct`, `keep_working`, `still_missing`, `still_nothing`, and `wrong_type` now return an HTML object (for the new screen-reader announcement) instead of a `Markdown.MD` object. Displaying them in Pluto works exactly as before; only code that inspects the returned type or splices these into a larger `Markdown.MD(...)` document is affected. See the [accessibility page](https://juliapluto.github.io/PlutoTeachingTools.jl/api/accessibility/).
"""

# ╔═╡ b48468f0-eeaa-4e1a-ad0b-3cfe42b6ab15
correct()

# ╔═╡ cbea3a7b-522d-4f6e-908a-6baec22a9ce3
keep_working()

# ╔═╡ cf73022f-abfd-407c-bcb4-989b54b5dd03
still_missing()

# ╔═╡ 319dacff-fdfb-4d0b-918f-d389e4ac81fd
still_nothing()

# ╔═╡ 343eff72-62b0-4cd1-abd9-991245d4054a
tip(md"Think back to exercise 1.")

# ╔═╡ 8e053634-bca8-46eb-9202-8ab276dcad12
md"""
## Checking variables are defined
"""

# ╔═╡ c7c3f53e-435a-4ded-a420-04476adfae1c
var_not_defined(:x)

# ╔═╡ d5b25395-1929-46a7-bfed-1327c650a7a5
func_not_defined(:calc_x)

# ╔═╡ 9ca655cd-2919-4be5-b4de-edcb10d20e3e
not_defined(:x) # deprecated

# ╔═╡ 79f4a49c-4ea3-4888-afaf-7860b883ef38
md"""
## Checking variable types
"""

# ╔═╡ 438c621a-1991-476f-9889-55c053941e1b
a = 1

# ╔═╡ 1381ca68-cc1d-4fe7-9587-ee13a5db92ab
type_eq(a, Float64)

# ╔═╡ b52ff55b-3a8a-44e6-9bf6-2b6f9dda5e33
type_isa(a, Real)

# ╔═╡ 0cb5c037-8c2f-4fca-a999-63f9a4f9b891
wrong_type(:a, Float64)

# ╔═╡ 4a380230-f977-4ff7-9114-9d4075bba240
eval(Meta.parse(PlutoTeachingTools.code_for_check_type_funcs))

# ╔═╡ 42cb6d16-98e0-4ea8-8b54-370df71fe54e
display_msg_if_fail(check_type_isa(:a, a, Float64))

# ╔═╡ 1f3e04b4-28f9-4bb8-a233-fd061ac2ee75
display_msg_if_fail(check_type_isa(:a, a, Int64))  # should display nothing

# ╔═╡ db745245-805a-478b-b3f5-c7974fab0e9c
md"""
## Checking responces
"""

# ╔═╡ d1c7c926-7000-4ee3-8d9c-cb03d2dd8ae9
response_1 = missing # replace with your answer

# ╔═╡ 8f980fa3-559e-491d-8a84-34a4678fa53d
if ismissing(response_1)
    still_missing()
end

# ╔═╡ 5f95518f-62cd-4869-b6cf-85a7860f38ec
response_2 = "Insert your response here."

# ╔═╡ 3e12dbd9-f02a-479d-9eff-234ac88e059b
PlutoTeachingTools.keep_working_if_var_contains_substr(
    :response_2, response_2, "Insert your"
)

# ╔═╡ c8811462-874c-47da-bb34-797234046fdf
PlutoTeachingTools.keep_working_if_var_contains_substr(
    :response_2, response_2, "should display nothing"
)

# ╔═╡ 40155961-e8bb-41d1-bf54-178cf2a0c524
responce_1 = missing

# ╔═╡ 957ec770-ab5b-4b0b-a38d-46834d96fa68
if !ismissing(responce_1) && responce_1 == 42
    PlutoTeachingTools.confetti()
end

# ╔═╡ 957ec770-ab5b-4b0b-a38d-46834d96fb68
# Naming the exception type keeps other mistakes visible as ordinary errors
expected_failure(DomainError) do
	sqrt(-1.0)
end

# ╔═╡ 7596325b-7a1b-4fad-bac3-ae6743e3f8dd
md"""# Robust Local Resources"""

# ╔═╡ e02ed182-69f7-4c64-9172-f8c9f77c76ed
md"""
It can be desirable to cache images locally, so they don't need to be redownloaded every time.  However, it's also desirable for Pluto notebooks to be self-contained.  `RobustLocalResources` provides the best of both worlds.  It will check if a file exists locally, if not download it, and then display it as a `LocalResource`.  `LocalResource` has advantages over regular markdown, since you can specify html attributes such as alt text.
"""

# ╔═╡ 2bfcfe6d-221e-4619-b794-92e44494460b
begin
    url = "https://raw.githubusercontent.com/gist/fonsp/9a36c183e2cad7c8fc30290ec95eb104/raw/ca3a38a61f95cd58d79d00b663a3c114d21e284e/cute.svg"
    path = "data/cute.svg"
end;

# ╔═╡ 43a47026-4b09-4c20-9ccb-a766a17f8ff4
RobustLocalResource(url, path, :alt => "Pluto logo"; cache=false) # specify to not save a local copy

# ╔═╡ 4774a4d7-d5f1-40e4-8c2f-f0f96e9242ce
pluto_logo = RobustLocalResource(url, path, :alt => "Pluto logo", :width => 200) # cached by default

# ╔═╡ d61ec51d-60c4-4f48-8179-2c8045416953
md"""
# Fancy Formating
"""

# ╔═╡ 809de91f-90bf-4a59-b980-81ee80112414
section_outline("Problem:", "Students can overlook problems.")

# ╔═╡ 2945d6f5-6208-4601-8e6d-02ac70401553
md"""
You can use the `section_outline` to make a section stand out! In our course, we use this for: "Problem statement" (in red) and "Solution" (in green).
"""

# ╔═╡ 352561b5-72af-43e6-b495-0153b7b908fb
section_outline("Solution:", "Use a fancy section outline", header_level=3, color=:red)

# ╔═╡ bd305196-9a79-476e-b44c-6742ac9ec1cf
md"""
!!! warning "Choose colors with contrast in mind"
	`color` is mixed with black/white to derive the text color, so a very light or very dark `color` can produce low-contrast text in one theme. See the `section_outline` docstring and the [accessibility page](https://juliapluto.github.io/PlutoTeachingTools.jl/api/accessibility/).
"""

# ╔═╡ cccaff2f-3fa0-45f2-9fa6-cf8a21ade844
md"""
## Foldable content
(`Foldable` now simply forwards to `PlutoUI.details`.)
"""

# ╔═╡ c46d1e7c-df6e-460e-a103-a486d27932c9
Foldable("Want more?", md"Extra info")

# ╔═╡ fb77557c-cbf1-4d91-bf4b-76abd54a4024
answer_box(
    md"""
    The stone has a greater force becasue force is given by Newtons 2nd law: 

    ```math
    F=m \times a
    ```

    It has a greater mass, therefore $m$ is larger. This then results in a larger force $F$
    """
)

# ╔═╡ 8eb551ef-a9c0-43e3-aea7-d83679436e93
answer_box(md"""Three"""; invite="1+2 = ?")

# ╔═╡ fb4ff876-a668-40ab-8d30-bfaa858849e4
protip(md"The `CSV.read` function has lots of useful optional arguments.")

# ╔═╡ 69a9e9f3-a72e-4935-a200-2842010f1e54
protip(
    md"Several of these functions have optional arguments.";
    invite="Invitation to learn more",
)

# ╔═╡ 08794ef8-4e10-4913-808e-06ac194625b6
md"""
## Aside
`aside` shows text on the right side of the Pluto notebook. 
The vertical offset can be set by the optional parameter `v_offset`.
"""

# ╔═╡ 77bb3822-2a1d-4e23-b852-6b6202069efa
aside(tip(md"Extra information to consider."))

# ╔═╡ cc66ef97-36f2-478c-961b-dd8ab2bda4ac
aside(tip(md"Even more information to consider."); v_offset=100)

# ╔═╡ 0b2a4490-7e29-42c0-af9a-e99b5540d154
set_aside_width(400)

# ╔═╡ 88b9d474-3449-4931-ac39-4dc377c04abd
md"""
## Markdown / LaTeX / HTML hacks
"""

# ╔═╡ a9d9d87e-4cfe-4a34-bdb9-6bf3fc979bab
md"To simplify typing and displaying equations, we recommend using the [LaTeXStrings.jl](https://github.com/JuliaStrings/LaTeXStrings.jl) package:"

# ╔═╡ 0aefcfcd-ac8f-471b-8f90-7bb5235589ad
L"x^2+y^2 = z^2"

# ╔═╡ 8fcfe710-ac2b-4282-85c6-d3b8800fa53a
eqn_str = "x^2+y^2 = z^2";

# ╔═╡ 7390e4a7-0561-4611-b3c1-9b83601c5805
md"You can grab equations in variables like $(wrap_tex(eqn_str)) inside markdown."

# ╔═╡ f49ccb75-7cb8-49ce-95b9-ed59033a589d
A = rand(2, 2);

# ╔═╡ af5673b5-a7f9-4033-ac9b-845254f62c98
md"`latexify_md` allows you to include numerical values inside markdown.

For example, 
$A=$ $(latexify_md(A))."

# ╔═╡ a05aa377-a201-4670-aae9-8de4059b67cb
md"### Heading $nbsp $nbsp with extra space"

# ╔═╡ 25066f0b-7100-431c-8695-70005738bbfd
md"#### Multi-line $br heading"  # actually from PlutoUI

# ╔═╡ d7593309-3462-4dba-8275-c2eb76b4c3fe
md"""
## Multiple Columns
"""

# ╔═╡ fc5789dd-4b86-4007-9771-a6246235fd73
Columns(md"Left col", md"Right col")

# ╔═╡ 2881e5de-f6b7-47c0-a794-3e0fa57b712b
Columns(md"Left col", md"Middle col", md"Right col")

# ╔═╡ c22f7f6a-171d-4379-86c9-1781875cf0a4
md"""
You can customize the widths of the columns.
"""

# ╔═╡ 0e1e62a6-3b78-4415-89fe-fa17279fddbf
Columns(md"Left col", md"Right col"; widths=[33, 66])

# ╔═╡ f43beea9-7a7e-4ee6-8ae6-350640c426aa
TwoColumnWideRight(md"Left col", md"Right col")

# ╔═╡ 44d651d3-ce42-4061-b193-da7c31efed8e
TwoColumnWideLeft(
    warning_box(md"Discussion of figure on right."), pluto_logo )

# ╔═╡ 7859ad2b-7e87-442c-8684-f731f2512a42
md"""
## Presentation mode
"""

# ╔═╡ b1f41633-82fd-4e67-9d57-f66623036417
md"""
Add a checkbox to choose to use the full browser window width (e.g., for large plots).
"""

# ╔═╡ 1f417420-cc7f-4e88-9b2b-05185ff81c31
WidthOverDocs()  

# ╔═╡ 17fa85c6-0e36-47d4-925e-fae0b4b61d4c
protip(md"""
Recent versions of Pluto allow you to access presentation mode by clicking the Export and Start Presentation buttons at the very top of the Pluto notebook.  `ChooseDisplayMode()` shown below is kept for backward compatability, but deprecated since checkbox triggers a toggle, so using both the Start Presentation Button and the checkbox below can cause the displayed check to be out of sync with the current display mode.
""", invite="Bulit-in Presentation Mode")

# ╔═╡ 97967267-6dbe-4d13-b9cf-1be9038b23ab
md"""
## Footnotes
"""

# ╔═╡ c83e0b4a-7376-4061-8796-ba396c9fbc7a
md"""
### Create inline footnotes

Here is the footnotemark for footnote1[^footnote1].  Here is another one[^info]. 
"""

# ╔═╡ 26219cb8-b1a2-4a35-b50d-10d496954f34
md"""
We can refer/label them whatever we want[^xyz]. 
Here is the first one again[^footnote1].
Notice how the reference number is reused. 

If there is no footnote title/info found then an error is shown[^ahh] Oh No!
"""

# ╔═╡ 93467d07-7235-41a2-a6a7-e89c87e28006
md"""
### Create the footnote text
These would usually appear at the bottom of the notebook.  But their cells can be placed where ever works best.  
The number is assigned based on the order of the footnote text in the notebook (and not the order of the footnotemark).
"""

# ╔═╡ e33a5805-dfc6-4331-83cd-42f113955e5a
md"""
[^footnote1]: This is the text to go with footnote 1.
"""

# ╔═╡ 0be97858-c4f4-4c47-adde-caed151971bb
md"""
[^info]: Here is some extra information.  
         Foonotes are fun.  

[^xyz]: Author et al. (2022) *Journal of Footnotes*, 123, 45.
        
"""

# ╔═╡ d98ea117-9aab-4fad-af19-0a8e69b0c251
md"""
Call the functions below to specify your preferred footnote format.
These might be best at the bottom of your notebook.  
Note that you should not suppress their output (e.g., with a semicolon or putting them in a cell with other code). 
If you do, the CSS that they provide may not take effect.
"""

# ╔═╡ cb31500f-0cc4-49f0-a338-a75a34c95560
FootnotesInlineStyleSuperscript()
#FootnotesInlineStyleBaseline()
#FootnotesInlineStyleSubscript()

# ╔═╡ f66b3b03-78ee-4eef-a0d6-43f4249d3332
FootnotesNumbered()
#FootnotesInlineNumbered()
#FootnotesBottomNumbered()

# ╔═╡ 4d70269c-fd59-43f3-b63d-1b45d2386ceb
md"""
### Citations with [`ShortCodes.jl`](https://github.com/hellemo/ShortCodes.jl)

One common use-case is to quickly cite something in a footnote. Why write out or copy the citation manually when you can do it automatically? Doing so requires [`ShortCodes.jl`](https://github.com/hellemo/ShortCodes.jl) and [`MarkdownLiteral.jl`](https://github.com/JuliaPluto/MarkdownLiteral.jl)

> When discussing whether a machine can think, it is important to first decide what a "machine" is, and what "thinking" means.[^turing]

"""

# ╔═╡ 9c53984f-0632-4bdf-a041-6e0df4beb43a
MarkdownLiteral.@markdown("""
                          [^turing]: $(DOI("10.1007/978-1-4020-6710-5_3"))
                          """)

# ╔═╡ f4201010-71d1-4889-99e7-abb774612a4d
begin
    mls_link = "#" * (string(PlutoRunner.currently_running_cell_id[]))
    md"# Multi-language support"
end

# ╔═╡ d6b3f009-22e4-4b21-8986-a29e3f261c3b
Markdown.parse("""See also [multi-language support]($mls_link) section below""")

# ╔═╡ ef32d891-0a7a-4803-95ae-a930787c243a
preferred_text((en=md"Hello", de=md"Hallo", es=md"Hola", fr=md"Bonjour", ru=md"привет", zh="你好!"))

# ╔═╡ d3762092-e31d-4b96-840a-3939b89f60b7
tip(
    preferred_text((
        en=md"Remember to add good documentation.",
        de=md"Denken Sie daran, eine gute Dokumentation hinzuzufügen.",
        es=md"Recuerde agregar buena documentación",
        fr=md"Ne pas oublier d'ajouter une bonne documentation.",
    )),
)

# ╔═╡ 93e4e977-efb1-48c7-ac4c-c578140135ee
Markdown.parse(
    """See also [package cell](#PlutoTeachingTools) for overriding default language selected from `ENV[LANG]`.""",
)

# ╔═╡ 743491af-3d4b-4dee-9ad7-2372ba4e97bd
md"""
# Ingredients
The `@ingredients` macro from `PlutoLinks.jl` allows a Pluto to including code from external files.  
However, adding `PlutoLinks.jl` as dependency makes the notebook load slower (because it depends on Revise).
Note that the example below requires that `demo_module.jl` is present on the local file system.  It is avaliable if you clone the PlutoTeachingTools.jl repository, but not if you download only the notebook.
"""

# ╔═╡ 5fab1bb9-aca6-4e95-9156-076db27f1832
demonstrate_ingredients = isfile("demo_module.jl")

# ╔═╡ 23afc83f-e971-4356-a30e-1b7a247ff38d
if demonstrate_ingredients
    MyModule = @ingredients "demo_module.jl" # provided by PlutoLinks.jl
    import .MyModule: Demo
    import .Demo: hello
end

# ╔═╡ d4b1b5f2-b4ae-4988-aded-79398949f1c8
demonstrate_ingredients && MyModule.Demo.hundred

# ╔═╡ 95528ca8-bb97-4af2-bbba-dbf1ac188622
demonstrate_ingredients && Demo.hundred

# ╔═╡ 5985de1c-a429-4449-87c2-3eb6d5bfb247
demonstrate_ingredients && hello()

# ╔═╡ 3a1fcd79-f7bf-4285-91dd-57b6a5af3713
md"""
# Accessibility
"""

# ╔═╡ ec6b46eb-8051-4ff8-a374-8baa51717f88
md"""
PlutoTeachingTools.jl has been updated to meet WCAG 2.1 AA accessibility requirements, including:
- dynamic feedback boxes are announced to screen readers, 
- admonition titles carry a `lang` attribute for the selected language, 
- `blockquote`/`section_outline` colors adapt to light/dark themes, and
- checkboxes show a visible keyboard-focus outline. 

See the [accessibility page](https://juliapluto.github.io/PlutoTeachingTools.jl/api/accessibility/) for full details, including one return-type change.  If you notice accessibility issues, please submit an issue and/or pull request, so we can make PlutoTeachingTools.jl even better.
"""

# ╔═╡ 7d2c1f0a-3b8e-4c57-9a61-2f4d8e0b5c13
md"""
## Figures with alternative text

`figure_with_alt(p, alt; caption, description)` shows a plot or image with a text alternative for screen reader users.
"""

# ╔═╡ a94e6b52-0c1d-4f73-8e2a-5b7d9c3f1e08
figure_with_alt(
	PlutoUI.Resource("https://julialang.org/assets/infra/logo.svg"),
	"Julia logo: the word julia with three colored dots above it";
	caption="An image resource with alternative text",
	width=200,
)

# ╔═╡ 68aad892-0342-11f2-ade9-0310ed5c08f1
md"""
## Labeled widgets

PlutoUI widgets have no label of their own, so screen readers cannot name them. `labeled(label, widget)` wraps a widget in an HTML `<label>`, which also makes the text clickable. Put `@bind` inside the call.
"""

# ╔═╡ 68cab4fc-0342-11f2-a00c-0756e4d8c214
if isdefined(PlutoTeachingTools, :labeled)
	PlutoTeachingTools.labeled(md"I have made my *prediction*.", @bind made_prediction CheckBox())
else
	md"`labeled` needs a newer release of PlutoTeachingTools."
end

# ╔═╡ c01cb0be-f3bd-11f1-8a71-9ddf8ecbfa99
md"""
## Fixes not yet released in Pluto and PlutoUI

Sometimes simple accessibility fixes belong in Pluto.jl and PlutoUI.jl, but are still waiting for review for their maintainers.  `accessibility_patches()` applies those that can be injected into a notebook now.
Put this call in a cell by itself.  It aims to use the values of the upstream changes, so there won't be changes once those are released (unless there are edits to the PR since updating `accessibility_patches()` ).
"""

# ╔═╡ c3cef12a-f3bd-11f1-9c27-c553edfffc6e
accessibility_patches()

# ╔═╡ 00000000-0000-0000-0000-000000000001
PLUTO_PROJECT_TOML_CONTENTS = """
[deps]
LaTeXStrings = "b964fa9f-0449-5b57-a5c2-d3ea65f4040f"
MarkdownLiteral = "736d6165-7244-6769-4267-6b50796e6954"
PlutoLinks = "0ff47ea0-7a50-410d-8455-4348d5de0420"
PlutoTeachingTools = "661c6b06-c737-4d37-b85c-46df65de6f69"
PlutoUI = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
ShortCodes = "f62ebe17-55c5-4640-972f-b59c0dd11ccf"

[compat]
LaTeXStrings = "~1.4.1"
MarkdownLiteral = "~0.1.5"
PlutoLinks = "~0.1.8"
PlutoTeachingTools = "~0.5.3"
PlutoUI = "~0.7.84"
ShortCodes = "~0.4.3"
"""

# ╔═╡ 00000000-0000-0000-0000-000000000002
PLUTO_MANIFEST_TOML_CONTENTS = """
# This file is machine-generated - editing it directly is not advised

julia_version = "1.13.4"
manifest_format = "2.1"
project_hash = "b14a152e43125beb22813ac32b7a85290a2ea2cc"

[[deps.AbstractPlutoDingetjes]]
git-tree-sha1 = "e71ee7b4aa06b045259a7d6101e1cb45ad140bce"
registries = "General"
uuid = "6e696c72-6542-2067-7265-42206c756150"
version = "1.4.1"

[[deps.ArgTools]]
uuid = "0dad84c5-d112-42e6-8d28-ef12dabb789f"
version = "1.1.2"

[[deps.Artifacts]]
uuid = "56f22d72-fd6d-98f1-02f0-08ddc0907c33"
version = "1.11.0"

[[deps.Base64]]
uuid = "2a0f44e3-6c83-55bd-87e4-b1978d98bd5f"
version = "1.11.0"

[[deps.CRC32c]]
uuid = "8bf52ea8-c179-5cab-976a-9e18b702a9bc"
version = "1.11.0"

[[deps.CodeTracking]]
deps = ["InteractiveUtils", "REPL", "UUIDs"]
git-tree-sha1 = "cfb7a2e89e245a9d5016b70323db412b3a7438d5"
registries = "General"
uuid = "da1fd8a2-8d9e-5ec2-8556-3022fb5608a2"
version = "3.0.2"

[[deps.CodecZlib]]
deps = ["TranscodingStreams", "Zlib_jll"]
git-tree-sha1 = "970758a3d591a2a5c2a907c53f2e2f8c1b1d3537"
registries = "General"
uuid = "944b1d66-785c-5afd-91f1-9de20f533193"
version = "0.7.9"

[[deps.ColorTypes]]
deps = ["FixedPointNumbers", "Random"]
git-tree-sha1 = "af523e59de94de05b9b367a2ca4d63233aacd222"
registries = "General"
uuid = "3da002f7-5984-5a60-b8a6-cbb66c0b333f"
version = "0.12.5"
weakdeps = ["StyledStrings"]

    [deps.ColorTypes.extensions]
    StyledStringsExt = "StyledStrings"

[[deps.CommonMark]]
deps = ["PrecompileTools"]
git-tree-sha1 = "7c8fe02c7eb6fe22e89d3990123a2a931ca8fcfb"
registries = "General"
uuid = "a80b9123-70ca-4bc0-993e-6e3bcb318db6"
version = "1.0.4"

    [deps.CommonMark.extensions]
    CommonMarkMarkdownASTExt = "MarkdownAST"
    CommonMarkMarkdownExt = "Markdown"

    [deps.CommonMark.weakdeps]
    Markdown = "d6f4376e-aef5-505a-96c1-9c027394607a"
    MarkdownAST = "d0879d2d-cac2-40c8-9cee-1863dc0c7391"

[[deps.Compiler]]
git-tree-sha1 = "382d79bfe72a406294faca39ef0c3cef6e6ce1f1"
registries = "General"
uuid = "807dbc54-b67e-4c79-8afb-eafe4df6f2e1"
version = "0.1.1"

[[deps.CompilerSupportLibraries_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "e66e0078-7015-5450-92f7-15fbd957f2ae"
version = "1.5.5+2"

[[deps.Dates]]
deps = ["Printf"]
uuid = "ade2ca70-3891-5945-98fb-dc099432e06a"
version = "1.11.0"

[[deps.Downloads]]
deps = ["ArgTools", "FileWatching", "LibCURL", "NetworkOptions"]
uuid = "f43a241f-c20a-4ad4-852c-f6b1247861c6"
version = "1.7.0"

[[deps.FileWatching]]
uuid = "7b1f6079-737a-58dc-b8bc-7a2ca5c1b5ee"
version = "1.11.0"

[[deps.FixedPointNumbers]]
deps = ["Random", "Statistics"]
git-tree-sha1 = "59af96b98217c6ef4ae0dfe065ac7c20831d1a84"
registries = "General"
uuid = "53c48c17-4a7d-5ca2-90c5-79b7896eea93"
version = "0.8.6"

[[deps.Format]]
git-tree-sha1 = "9c68794ef81b08086aeb32eeaf33531668d5f5fc"
registries = "General"
uuid = "1fa38f19-a742-5d3f-a2b9-30dd87b9d5f8"
version = "1.3.7"

[[deps.Ghostscript_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "73190d819f1186be47cf524e91799468d2c24fa1"
registries = "General"
uuid = "61579ee1-b43e-5ca0-a5da-69d92c66a64b"
version = "10.8.0+0"

[[deps.Hyperscript]]
deps = ["Test"]
git-tree-sha1 = "179267cfa5e712760cd43dcae385d7ea90cc25a4"
registries = "General"
uuid = "47d2ed2b-36de-50cf-bf87-49c2cf4b8b91"
version = "0.0.5"

[[deps.HypertextLiteral]]
deps = ["Tricks"]
git-tree-sha1 = "d1a86724f81bcd184a38fd284ce183ec067d71a0"
registries = "General"
uuid = "ac1192a8-f4b3-4bfe-ba22-af5b92cd3ab2"
version = "1.0.0"

[[deps.IOCapture]]
deps = ["Logging", "Random"]
git-tree-sha1 = "0ee181ec08df7d7c911901ea38baf16f755114dc"
registries = "General"
uuid = "b5f81e59-6552-4d32-b1f0-c071b021bf89"
version = "1.0.0"

[[deps.InteractiveUtils]]
deps = ["Markdown"]
uuid = "b77e0a4c-d291-57a0-90e8-8db25a27a240"
version = "1.11.0"

[[deps.JLLWrappers]]
deps = ["Artifacts", "Preferences"]
git-tree-sha1 = "7204148362dafe5fe6a273f855b8ccbe4df8173e"
registries = "General"
uuid = "692b3bcd-3c85-4b1f-b108-f13ce0eb3210"
version = "1.8.0"

[[deps.JSON]]
deps = ["Dates", "Logging", "Parsers", "PrecompileTools", "StructUtils", "UUIDs", "Unicode"]
git-tree-sha1 = "06d90f699285d055e34f0b014636a75a17ff2252"
registries = "General"
uuid = "682c06a0-de6a-54ab-a142-c8b1cf79cde6"
version = "1.13.4"

    [deps.JSON.extensions]
    JSONArrowExt = ["ArrowTypes"]
    JSONSerializationExt = ["Serialization"]

    [deps.JSON.weakdeps]
    ArrowTypes = "31f734f8-188a-4ce0-8406-c8a06bd891cd"
    Serialization = "9e88b42a-f829-5b0c-bbe9-9e923198166b"

[[deps.JuliaInterpreter]]
deps = ["CodeTracking", "InteractiveUtils", "PrecompileTools", "Random"]
git-tree-sha1 = "bd036e78799a88c34f47f4568cee8ac592ae15ea"
registries = "General"
uuid = "aa1ae85d-cabe-5617-a682-6adf51b2e16a"
version = "0.12.4"

[[deps.JuliaSyntaxHighlighting]]
deps = ["StyledStrings"]
uuid = "ac6e5ff7-fb65-4e79-a425-ec3bc9c03011"
version = "1.12.0"

[[deps.LaTeXStrings]]
git-tree-sha1 = "f88f3ccef05a6a72a0cf0ed417c8fd68530f4ab2"
registries = "General"
uuid = "b964fa9f-0449-5b57-a5c2-d3ea65f4040f"
version = "1.4.1"

[[deps.Latexify]]
deps = ["Format", "Ghostscript_jll", "InteractiveUtils", "LaTeXStrings", "MacroTools", "Markdown", "OrderedCollections", "Requires"]
git-tree-sha1 = "c4a2d15187970812e9fa58e7128a6a1f2d86b26c"
registries = "General"
uuid = "23fbe1c1-3f47-55db-b15f-69d7ec21a316"
version = "0.16.18"

    [deps.Latexify.extensions]
    DataFramesExt = "DataFrames"
    SparseArraysExt = "SparseArrays"
    SymEngineExt = "SymEngine"
    TectonicExt = "tectonic_jll"

    [deps.Latexify.weakdeps]
    DataFrames = "a93c6f00-e57d-5684-b7b6-d8193f3e46c0"
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"
    SymEngine = "123dc426-2d89-5057-bbad-38513e3affd8"
    tectonic_jll = "d7dd28d6-a5e6-559c-9131-7eb760cdacc5"

[[deps.LibCURL]]
deps = ["LibCURL_jll", "MozillaCACerts_jll"]
uuid = "b27032c2-a3e7-50c8-80cd-2d36dbcbfd21"
version = "1.0.0"

[[deps.LibCURL_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "LibSSH2_jll", "Libdl", "OpenSSL_jll", "Zlib_jll", "Zstd_jll", "nghttp2_jll"]
uuid = "deac9b47-8bc7-5906-a0fe-35ac56dc84c0"
version = "8.22.0+0"

[[deps.LibGit2]]
deps = ["LibGit2_jll", "NetworkOptions", "Printf", "SHA"]
uuid = "76f85450-5226-5b5a-8eaa-529ad045b433"
version = "1.11.0"

[[deps.LibGit2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "LibSSH2_jll", "Libdl", "OpenSSL_jll", "PCRE2_jll", "Zlib_jll"]
uuid = "e37daf67-58a4-590a-8e99-b0245dd2ffc5"
version = "1.9.7+0"

[[deps.LibSSH2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl", "OpenSSL_jll", "Zlib_jll"]
uuid = "29816b5a-b9ab-546f-933c-edad1886dfa8"
version = "1.11.104+0"

[[deps.Libdl]]
uuid = "8f399da3-3557-5675-b5ff-fb832c97cbdb"
version = "1.11.0"

[[deps.LinearAlgebra]]
deps = ["Libdl", "OpenBLAS_jll", "libblastrampoline_jll"]
uuid = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
version = "1.13.0"

[[deps.Logging]]
uuid = "56ddb016-857b-54e1-b83d-db4d58db5568"
version = "1.11.0"

[[deps.LoweredCodeUtils]]
deps = ["CodeTracking", "Compiler", "JuliaInterpreter", "PrecompileTools"]
git-tree-sha1 = "cb50f244efb843c6a05f5ad11b450177cc1538e1"
registries = "General"
uuid = "6f1432cf-f94c-5a45-995e-cdbf5db27b0b"
version = "3.10.3"

[[deps.MIMEs]]
git-tree-sha1 = "c64d943587f7187e751162b3b84445bbbd79f691"
registries = "General"
uuid = "6c6e2e6c-3030-632d-7369-2d6c69616d65"
version = "1.1.0"

[[deps.MacroTools]]
git-tree-sha1 = "8411b920f59d8c0e5bab56748e0619275dc13bbb"
registries = "General"
uuid = "1914dd2f-81c6-5fcd-8719-6d5c9610ff09"
version = "0.5.17"

[[deps.Markdown]]
deps = ["Base64", "JuliaSyntaxHighlighting", "StyledStrings"]
uuid = "d6f4376e-aef5-505a-96c1-9c027394607a"
version = "1.11.0"

[[deps.MarkdownLiteral]]
deps = ["CommonMark", "HypertextLiteral"]
git-tree-sha1 = "e88f9af659a0cc9326fa464427f71ae6c9a83381"
registries = "General"
uuid = "736d6165-7244-6769-4267-6b50796e6954"
version = "0.1.5"

[[deps.Memoize]]
deps = ["MacroTools"]
git-tree-sha1 = "2b1dfcba103de714d31c033b5dacc2e4a12c7caa"
registries = "General"
uuid = "c03570c3-d221-55d1-a50c-7939bbd78826"
version = "0.4.4"

[[deps.MozillaCACerts_jll]]
uuid = "14a3606d-f60d-562e-9121-12d972cd8159"
version = "2026.11.5"

[[deps.NetworkOptions]]
uuid = "ca575930-c2e3-43a9-ace4-1e988b2c1908"
version = "1.3.0"

[[deps.OpenBLAS_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "4536629a-c528-5b80-bd46-f80d51c5b363"
version = "0.3.30+1"

[[deps.OpenSSL_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "458c3c95-2e84-50aa-8efc-19380b2a3a95"
version = "3.5.8+0"

[[deps.OrderedCollections]]
git-tree-sha1 = "b079a6affebde167dad8ffe0d670b53917fbcb68"
registries = "General"
uuid = "bac558e1-5e72-5ebc-8fee-abe8a469f55d"
version = "2.0.3"

[[deps.PCRE2_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "efcefdf7-47ab-520b-bdef-62a2eaa19f15"
version = "10.47.0+0"

[[deps.Parsers]]
deps = ["Dates", "PrecompileTools"]
git-tree-sha1 = "e5ae52d1f4f19a9591d615cb0f1ef8d415b40933"
registries = "General"
uuid = "69de0a69-1ddd-5017-9359-2bf0b02dc9f0"
version = "3.0.6"

[[deps.PlutoHooks]]
deps = ["InteractiveUtils", "Markdown", "UUIDs"]
git-tree-sha1 = "844a829c8dc9fd0fe62eced22bc2d0dfd66a3f51"
registries = "General"
uuid = "0ff47ea0-7a50-410d-8455-4348d5de0774"
version = "0.1.0"

[[deps.PlutoLinks]]
deps = ["FileWatching", "InteractiveUtils", "Markdown", "PlutoHooks", "Revise", "UUIDs"]
git-tree-sha1 = "aea4eede5ab3ee188906d0cf3bbfa36eb543dccc"
registries = "General"
uuid = "0ff47ea0-7a50-410d-8455-4348d5de0420"
version = "0.1.8"

[[deps.PlutoTeachingTools]]
deps = ["Base64", "Downloads", "HypertextLiteral", "Latexify", "Markdown", "PlutoUI"]
git-tree-sha1 = "bd3271c146f612417ec21bcb35fa17a59daa76d7"
registries = "General"
uuid = "661c6b06-c737-4d37-b85c-46df65de6f69"
version = "0.5.3"

[[deps.PlutoUI]]
deps = ["AbstractPlutoDingetjes", "Base64", "ColorTypes", "Dates", "Downloads", "FixedPointNumbers", "Hyperscript", "HypertextLiteral", "IOCapture", "InteractiveUtils", "Logging", "MIMEs", "Markdown", "Random", "Reexport", "URIs", "UUIDs"]
git-tree-sha1 = "9869376035f47756b8b8e711fd0d06a06d51da6f"
registries = "General"
uuid = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
version = "0.7.84"

[[deps.PrecompileTools]]
deps = ["Preferences"]
git-tree-sha1 = "1e697ad6f68af89cd3651bbe9b4a7b5d800adf5a"
registries = "General"
uuid = "aea7be01-6a6a-4083-8856-8a6e6704d82a"
version = "1.4.0"

[[deps.Preferences]]
deps = ["TOML"]
git-tree-sha1 = "aef1987d90dcc2e2cbd919ad10b2d25bcce4f418"
registries = "General"
uuid = "21216c6a-2e73-6563-6e65-726566657250"
version = "1.6.1"

[[deps.Printf]]
deps = ["Unicode"]
uuid = "de0858da-6303-5e67-8744-51eddeeeb8d7"
version = "1.11.0"

[[deps.REPL]]
deps = ["Base64", "Dates", "FileWatching", "InteractiveUtils", "JuliaSyntaxHighlighting", "Markdown", "Sockets", "StyledStrings", "Unicode"]
uuid = "3fa0cd96-eef1-5676-8a61-b3b8758bbffb"
version = "1.11.0"

[[deps.Random]]
deps = ["SHA"]
uuid = "9a3f8284-a2c9-5f02-9a11-845980a1fd5c"
version = "1.11.0"

[[deps.Reexport]]
git-tree-sha1 = "45e428421666073eab6f2da5c9d310d99bb12f9b"
registries = "General"
uuid = "189a3867-3050-52da-a836-e630ba90ab69"
version = "1.2.2"

[[deps.Requires]]
deps = ["UUIDs"]
git-tree-sha1 = "62389eeff14780bfe55195b7204c0d8738436d64"
registries = "General"
uuid = "ae029012-a4dd-5104-9daa-d747884805df"
version = "1.3.1"

[[deps.Revise]]
deps = ["CRC32c", "CodeTracking", "FileWatching", "JuliaInterpreter", "LibGit2", "LoweredCodeUtils", "OrderedCollections", "Preferences", "REPL", "Serialization", "UUIDs"]
git-tree-sha1 = "da47b1bd8be0a3f80073d9b8bf0c614a3c474d58"
registries = "General"
uuid = "295af30f-e4ad-537b-8983-00126c2a3abe"
version = "3.18.0"

    [deps.Revise.extensions]
    DistributedExt = "Distributed"

    [deps.Revise.weakdeps]
    Distributed = "8ba89e20-285c-5b6f-9357-94700520ee1b"

[[deps.SHA]]
uuid = "ea8e919c-243c-51af-8825-aaa63cd721ce"
version = "1.0.0"

[[deps.Serialization]]
uuid = "9e88b42a-f829-5b0c-bbe9-9e923198166b"
version = "1.11.0"

[[deps.ShortCodes]]
deps = ["Base64", "CodecZlib", "Downloads", "JSON", "LinearAlgebra", "Memoize", "URIs", "UUIDs"]
git-tree-sha1 = "dfd33ccf2c15de2d1a5c53b7ca45eb3a39241f8d"
registries = "General"
uuid = "f62ebe17-55c5-4640-972f-b59c0dd11ccf"
version = "0.4.3"

    [deps.ShortCodes.extensions]
    QRCodersExt = "QRCoders"

    [deps.ShortCodes.weakdeps]
    QRCoders = "f42e9828-16f3-11ed-2883-9126170b272d"

[[deps.Sockets]]
uuid = "6462fe0b-24de-5631-8697-dd941f90decc"
version = "1.11.0"

[[deps.Statistics]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "e2b53ce13a53367e96601081e33d34746b571bad"
registries = "General"
uuid = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
version = "1.11.5"

    [deps.Statistics.extensions]
    SparseArraysExt = ["SparseArrays"]

    [deps.Statistics.weakdeps]
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"

[[deps.StructUtils]]
deps = ["Dates", "UUIDs"]
git-tree-sha1 = "d9cfc07e1d1a8985aa9d03870d642b5d7ab2cf33"
registries = "General"
uuid = "ec057cc2-7a8d-4b58-b3b3-92acb9f63b42"
version = "2.12.1"

    [deps.StructUtils.extensions]
    StructUtilsDBInterfaceExt = ["DBInterface", "Tables"]
    StructUtilsDataFramesExt = ["DataFrames"]
    StructUtilsLazilyInitializedFieldsExt = ["LazilyInitializedFields"]
    StructUtilsMeasurementsExt = ["Measurements"]
    StructUtilsStaticArraysCoreExt = ["StaticArraysCore"]
    StructUtilsTablesExt = ["Tables"]

    [deps.StructUtils.weakdeps]
    DBInterface = "a10d1c49-ce27-4219-8d33-6db1a4562965"
    DataFrames = "a93c6f00-e57d-5684-b7b6-d8193f3e46c0"
    LazilyInitializedFields = "0e77f7df-68c5-4e49-93ce-4cd80f5598bf"
    Measurements = "eff96d63-e80a-5855-80a2-b1b0885c5ab7"
    StaticArraysCore = "1e83bf80-4336-4d27-bf5d-d5a4f845583c"
    Tables = "bd369af6-aec1-5ad0-b16a-f7cc5008161c"

[[deps.StyledStrings]]
uuid = "f489334b-da3d-4c2e-b8f0-e476e12c162b"
version = "1.11.0"

[[deps.TOML]]
deps = ["Dates"]
uuid = "fa267f1f-6049-4f14-aa54-33bafae1ed76"
version = "1.0.3"

[[deps.Test]]
deps = ["InteractiveUtils", "Logging", "Random", "Serialization"]
uuid = "8dfed614-e22c-5e08-85e1-65c5234f0b40"
version = "1.11.0"

[[deps.TranscodingStreams]]
git-tree-sha1 = "0c45878dcfdcfa8480052b6ab162cdd138781742"
registries = "General"
uuid = "3bb67fe8-82b1-5028-8e26-92a6c54297fa"
version = "0.11.3"

[[deps.Tricks]]
git-tree-sha1 = "311349fd1c93a31f783f977a71e8b062a57d4101"
registries = "General"
uuid = "410a4b4d-49e4-4fbc-ab6d-cb71b17b3775"
version = "0.1.13"

[[deps.URIs]]
deps = ["Serialization"]
git-tree-sha1 = "eb3b85ca904a1d1647b15acc091b113b8874b648"
registries = "General"
uuid = "5c2747f8-b7ea-4ff2-ba2e-563bfd36b1d4"
version = "1.7.3"

[[deps.UUIDs]]
deps = ["Random", "SHA"]
uuid = "cf7118a7-6976-5b1a-9a39-7adc72f591a4"
version = "1.11.0"

[[deps.Unicode]]
uuid = "4ec0a83e-493e-50e2-b9ac-8f72acf5a8f5"
version = "1.11.0"

[[deps.Zlib_jll]]
deps = ["Libdl"]
uuid = "83775a58-1f1d-513f-b197-d71354ab007a"
version = "1.3.2+0"

[[deps.Zstd_jll]]
deps = ["CompilerSupportLibraries_jll", "Libdl"]
uuid = "3161d3a3-bdf6-5164-811a-617609db77b4"
version = "1.5.7+1"

[[deps.libblastrampoline_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850b90-86db-534c-a0d3-1478176c7d93"
version = "5.15.0+0"

[[deps.nghttp2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "8e850ede-7688-5339-a07c-302acd2aaf8d"
version = "1.70.0+0"

[registries.General]
url = "https://github.com/JuliaRegistries/General.git"
uuid = "23338594-aafe-5451-b93e-139f81909106"
"""

# ╔═╡ Cell order:
# ╟─cd581a51-fb2b-4579-9a7d-0d723ad5d467
# ╟─9b272420-8ab0-4b8e-9c4f-bf81a56227db
# ╠═dee4aa68-e5eb-4a8a-869f-867e61de5ec5
# ╠═f0704e56-7e97-4c92-bbdd-76d7a873e6d8
# ╟─84ccb960-41f8-430d-bd73-a7c0248cfb95
# ╟─d6b3f009-22e4-4b21-8986-a29e3f261c3b
# ╠═657c3eea-1ef6-11ed-3e82-5daad2bc19a1
# ╟─d173896e-021a-4b2c-b913-62c5a2320341
# ╠═9ceaa0a3-0e68-4373-add9-49b6fa908b39
# ╠═4f968b5c-cb11-4d22-ad5b-5ec9c7c94c87
# ╠═8c3f1fe2-c934-4743-b30b-07dc97aeac46
# ╠═12619e7d-5360-4d71-9a2d-5cf0385f0bcf
# ╠═947ce2c8-42e3-4704-89b2-c1968077212b
# ╠═04ccfd06-ce54-4dc0-86c0-e7afa2fdbc6c
# ╠═e9c10995-ff3d-4a47-82d1-051b0b7cc65d
# ╠═4758e75c-1729-4dab-964c-7a2ee9798534
# ╠═39766d40-81a8-498b-83d9-c6f27c131db7
# ╟─462025ab-b520-499d-9925-4b5770b80355
# ╟─3eb5bc16-40f7-433e-a5fc-7613068a1e03
# ╟─203cd7f2-5787-42c0-8fb5-1a5b5844edf4
# ╟─7a0154a8-ded9-4171-92e8-c42cad570721
# ╟─6c3e8592-d76e-4c15-87d5-6e4aa6e7e8bc
# ╠═ff6acd6d-d884-4d07-878a-ee20072a0826
# ╠═cc068178-9bc1-4ce4-9bd3-c03900d7ff8f
# ╠═4c67f56a-f9ff-4eba-9083-0c70d10ce09b
# ╠═480dd2a0-8b37-42fa-855e-cd00fe50e1bb
# ╟─c2180e12-c37a-461c-812a-80129d73426a
# ╟─399f5b73-a554-4a98-acad-d4dd516865ad
# ╟─a02f3663-af9b-470f-922c-2ca6c188cd37
# ╠═b48468f0-eeaa-4e1a-ad0b-3cfe42b6ab15
# ╠═cbea3a7b-522d-4f6e-908a-6baec22a9ce3
# ╠═cf73022f-abfd-407c-bcb4-989b54b5dd03
# ╠═319dacff-fdfb-4d0b-918f-d389e4ac81fd
# ╠═343eff72-62b0-4cd1-abd9-991245d4054a
# ╟─8e053634-bca8-46eb-9202-8ab276dcad12
# ╠═c7c3f53e-435a-4ded-a420-04476adfae1c
# ╠═d5b25395-1929-46a7-bfed-1327c650a7a5
# ╠═9ca655cd-2919-4be5-b4de-edcb10d20e3e
# ╟─79f4a49c-4ea3-4888-afaf-7860b883ef38
# ╠═438c621a-1991-476f-9889-55c053941e1b
# ╠═1381ca68-cc1d-4fe7-9587-ee13a5db92ab
# ╠═b52ff55b-3a8a-44e6-9bf6-2b6f9dda5e33
# ╠═0cb5c037-8c2f-4fca-a999-63f9a4f9b891
# ╠═4a380230-f977-4ff7-9114-9d4075bba240
# ╠═42cb6d16-98e0-4ea8-8b54-370df71fe54e
# ╠═1f3e04b4-28f9-4bb8-a233-fd061ac2ee75
# ╟─db745245-805a-478b-b3f5-c7974fab0e9c
# ╠═d1c7c926-7000-4ee3-8d9c-cb03d2dd8ae9
# ╠═8f980fa3-559e-491d-8a84-34a4678fa53d
# ╠═5f95518f-62cd-4869-b6cf-85a7860f38ec
# ╠═3e12dbd9-f02a-479d-9eff-234ac88e059b
# ╠═c8811462-874c-47da-bb34-797234046fdf
# ╠═40155961-e8bb-41d1-bf54-178cf2a0c524
# ╠═957ec770-ab5b-4b0b-a38d-46834d96fa68
# ╠═957ec770-ab5b-4b0b-a38d-46834d96fb68
# ╟─7596325b-7a1b-4fad-bac3-ae6743e3f8dd
# ╟─e02ed182-69f7-4c64-9172-f8c9f77c76ed
# ╠═2bfcfe6d-221e-4619-b794-92e44494460b
# ╠═43a47026-4b09-4c20-9ccb-a766a17f8ff4
# ╠═4774a4d7-d5f1-40e4-8c2f-f0f96e9242ce
# ╟─d61ec51d-60c4-4f48-8179-2c8045416953
# ╠═809de91f-90bf-4a59-b980-81ee80112414
# ╟─2945d6f5-6208-4601-8e6d-02ac70401553
# ╠═352561b5-72af-43e6-b495-0153b7b908fb
# ╟─bd305196-9a79-476e-b44c-6742ac9ec1cf
# ╟─cccaff2f-3fa0-45f2-9fa6-cf8a21ade844
# ╠═c46d1e7c-df6e-460e-a103-a486d27932c9
# ╠═fb77557c-cbf1-4d91-bf4b-76abd54a4024
# ╠═8eb551ef-a9c0-43e3-aea7-d83679436e93
# ╠═fb4ff876-a668-40ab-8d30-bfaa858849e4
# ╠═69a9e9f3-a72e-4935-a200-2842010f1e54
# ╟─08794ef8-4e10-4913-808e-06ac194625b6
# ╠═77bb3822-2a1d-4e23-b852-6b6202069efa
# ╠═cc66ef97-36f2-478c-961b-dd8ab2bda4ac
# ╠═0b2a4490-7e29-42c0-af9a-e99b5540d154
# ╟─88b9d474-3449-4931-ac39-4dc377c04abd
# ╟─a9d9d87e-4cfe-4a34-bdb9-6bf3fc979bab
# ╠═3f8dc975-b091-4dbe-bd48-c33236e61ece
# ╠═0aefcfcd-ac8f-471b-8f90-7bb5235589ad
# ╠═7390e4a7-0561-4611-b3c1-9b83601c5805
# ╠═8fcfe710-ac2b-4282-85c6-d3b8800fa53a
# ╠═af5673b5-a7f9-4033-ac9b-845254f62c98
# ╠═f49ccb75-7cb8-49ce-95b9-ed59033a589d
# ╟─a05aa377-a201-4670-aae9-8de4059b67cb
# ╠═25066f0b-7100-431c-8695-70005738bbfd
# ╟─d7593309-3462-4dba-8275-c2eb76b4c3fe
# ╠═fc5789dd-4b86-4007-9771-a6246235fd73
# ╠═2881e5de-f6b7-47c0-a794-3e0fa57b712b
# ╟─c22f7f6a-171d-4379-86c9-1781875cf0a4
# ╠═0e1e62a6-3b78-4415-89fe-fa17279fddbf
# ╠═f43beea9-7a7e-4ee6-8ae6-350640c426aa
# ╠═44d651d3-ce42-4061-b193-da7c31efed8e
# ╟─7859ad2b-7e87-442c-8684-f731f2512a42
# ╟─b1f41633-82fd-4e67-9d57-f66623036417
# ╠═1f417420-cc7f-4e88-9b2b-05185ff81c31
# ╟─17fa85c6-0e36-47d4-925e-fae0b4b61d4c
# ╟─97967267-6dbe-4d13-b9cf-1be9038b23ab
# ╠═c83e0b4a-7376-4061-8796-ba396c9fbc7a
# ╠═26219cb8-b1a2-4a35-b50d-10d496954f34
# ╠═93467d07-7235-41a2-a6a7-e89c87e28006
# ╠═e33a5805-dfc6-4331-83cd-42f113955e5a
# ╠═0be97858-c4f4-4c47-adde-caed151971bb
# ╟─d98ea117-9aab-4fad-af19-0a8e69b0c251
# ╠═cb31500f-0cc4-49f0-a338-a75a34c95560
# ╠═f66b3b03-78ee-4eef-a0d6-43f4249d3332
# ╠═4d70269c-fd59-43f3-b63d-1b45d2386ceb
# ╠═537f8ef3-a66f-4da3-a4f7-8c5b1eb58225
# ╠═9c53984f-0632-4bdf-a041-6e0df4beb43a
# ╟─f4201010-71d1-4889-99e7-abb774612a4d
# ╠═ef32d891-0a7a-4803-95ae-a930787c243a
# ╠═d3762092-e31d-4b96-840a-3939b89f60b7
# ╟─93e4e977-efb1-48c7-ac4c-c578140135ee
# ╟─743491af-3d4b-4dee-9ad7-2372ba4e97bd
# ╠═2236d8e7-6e13-4b79-b90e-34f3d3bf2d77
# ╠═5fab1bb9-aca6-4e95-9156-076db27f1832
# ╠═23afc83f-e971-4356-a30e-1b7a247ff38d
# ╠═d4b1b5f2-b4ae-4988-aded-79398949f1c8
# ╠═95528ca8-bb97-4af2-bbba-dbf1ac188622
# ╠═5985de1c-a429-4449-87c2-3eb6d5bfb247
# ╟─3a1fcd79-f7bf-4285-91dd-57b6a5af3713
# ╟─ec6b46eb-8051-4ff8-a374-8baa51717f88
# ╟─7d2c1f0a-3b8e-4c57-9a61-2f4d8e0b5c13
# ╠═a94e6b52-0c1d-4f73-8e2a-5b7d9c3f1e08
# ╟─68aad892-0342-11f2-ade9-0310ed5c08f1
# ╠═68cab4fc-0342-11f2-a00c-0756e4d8c214
# ╟─c01cb0be-f3bd-11f1-8a71-9ddf8ecbfa99
# ╠═c3cef12a-f3bd-11f1-9c27-c553edfffc6e
# ╟─00000000-0000-0000-0000-000000000001
# ╟─00000000-0000-0000-0000-000000000002
