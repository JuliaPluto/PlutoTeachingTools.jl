# API reference

```@meta
CurrentModule = PlutoTeachingTools
```

## Purpose

PlutoTeachingTools.jl provides functions for Pluto notebooks used for teaching and for tutorials.
The initial version borrowed functions from modules and homeworks of the MIT course
[Introduction to Computational Thinking](https://computationalthinking.mit.edu/Spring21/).
Since then there have been additions from other packages, issues and contributors.
Pull requests that add functions of value to other educators are welcome, but please be patient
when we are slow to review them.

The [example notebook](https://juliapluto.github.io/PlutoTeachingTools.jl/example.html) shows
most functions in use. Several functions have optional arguments that it does not demonstrate;
they are documented below.

## The contrib folder

The [contrib](https://github.com/JuliaPluto/PlutoTeachingTools.jl/tree/main/contrib) folder holds
unsupported extras that the package does not load, such as
[uses_function.jl](https://github.com/JuliaPluto/PlutoTeachingTools.jl/blob/main/contrib/uses_function.jl)
for checking whether a student's function uses another one. The comments at the top of each file
show how to use it.

## Other useful packages for Pluto notebook tutorials

These packages provide features that complement this one. If you often include other packages,
please consider adding them to this list.

- [PlutoUI](https://github.com/fonsp/PlutoUI.jl): widgets
- [ShortCodes.jl](https://github.com/hellemo/ShortCodes.jl): embed DOIs, YouTube, Tweets, etc.
- [PlutoLinks.jl](https://github.com/JuliaPluto/PlutoLinks.jl): include code from separate files
- [MarkdownLiteral.jl](https://github.com/JuliaPluto/MarkdownLiteral.jl): more powerful markdown
  (interpolation, html, string attributes, ...)
- [LaTeXStrings.jl](https://github.com/JuliaStrings/LaTeXStrings.jl): easily include LaTeX

## Acknowledgements

- [Pluto](https://github.com/fonsp/Pluto.jl)
- PlutoThemes.jl (repo moved or no longer available?)
- Some material on this website is based on
  "Computational Thinking, a live online Julia/Pluto textbook,
  [https://computationalthinking.mit.edu](https://computationalthinking.mit.edu)"

## Boxes for text

```@docs
hint
tip
protip
almost
warning_box
question_box
answer_box
danger
keyconcept
blockquote
TODO
section_outline
```

## Feedback on student answers

```@docs
correct
still_missing
still_nothing
keep_working
wrong_type
var_not_defined
func_not_defined
not_defined
expected_failure
confetti
```

## Checking types

```@docs
type_isa
type_eq
code_for_check_type_funcs
display_msg_if_fail
```

## Layout

```@docs
Columns
TwoColumn
ThreeColumn
TwoColumnWideLeft
TwoColumnWideRight
aside
set_aside_width
Foldable
nbsp
WidthOverDocs
ChooseDisplayMode
present_button
```

## Accessibility patches

```@docs
accessibility_patches
accessibility_patch_names
```

## Figures and files

```@docs
figure_with_alt
RobustLocalResource
```

## Math

```@docs
latexify_md
wrap_tex
@widemath_str
```

## Footnotes

```@docs
FootnotesNumbered
FootnotesInlineNumbered
FootnotesBottomNumbered
FootnotesInlineStyleSuperscript
FootnotesInlineStyleSubscript
FootnotesInlineStyleBaseline
```

## Languages

```@docs
AbstractLanguage
set_language!
preferred_text
```
