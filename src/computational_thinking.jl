import Markdown

text_to_content(x) = x
text_to_content(x::String) = @static(isdefined(Markdown, :parse) ? getfield(Markdown, :parse)(x) : x)


"""
Wraps rendered content in a `lang="xx"` div, so that assistive technology uses the
correct voice/pronunciation for localized admonition titles instead of the
surrounding document's language (WCAG 3.1.2 Language of Parts).

The `Admonition` method renders via `Markdown.html` directly rather than going
through `MD(admonition)` first, so the wrapper doesn't introduce a redundant nested
`div.markdown` around the admonition.
"""
function wrap_lang(content, lang::AbstractLanguage)
    lang_code = get_language_code(lang)
    inner_html = repr(MIME"text/html"(), content)
    return MD(@htl("""<div lang=$(isempty(lang_code) ? nothing : lang_code)>$(HTML(inner_html))</div>"""))
end
function wrap_lang(admonition::Admonition, lang::AbstractLanguage)
    lang_code = get_language_code(lang)
    inner_html = sprint(Markdown.html, admonition)
    return MD(@htl("""<div lang=$(isempty(lang_code) ? nothing : lang_code)>$(HTML(inner_html))</div>"""))
end

"""
    hint(text, [lang])

Box titled as a hint.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function hint(text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("hint", hint_str(lang), [text_to_content(text)]), lang)
end

"""
    tip(text, [lang])

Box titled as a tip.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function tip(text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("tip", tip_str(lang), [text_to_content(text)]), lang)
end

"""
    protip(text; [lang, invite, boxlabel])
    protip(text, invite, [lang]; [boxlabel])

Collapsed "pro tip" that the reader opens, for optional material that would distract if
always visible.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `invite`: the clickable line shown while collapsed. Change it to say what is inside.
- `boxlabel`: title of the box shown once opened.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function protip(
    text;
    lang::AbstractLanguage=default_language[],
    invite=protip_invite_str(lang),
    boxlabel=protip_boxlabel_str(lang),
)
    return wrap_lang(Foldable(invite, MD(Admonition("tip", boxlabel, [text_to_content(text)]))), lang)
end
function protip(
    text,
    invite,
    lang::AbstractLanguage=default_language[];
    boxlabel=protip_boxlabel_str(lang),
)
    return protip(text; lang, invite, boxlabel)
end

"""
    answer_box(text; [lang, invite, boxlabel])
    answer_box(text, invite, [lang]; [boxlabel])

Collapsed answer, so that readers can try the question before opening it.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `invite`: the clickable line shown while collapsed.
- `boxlabel`: title of the box shown once opened.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function answer_box(
    text;
    lang::AbstractLanguage=default_language[],
    invite=answer_invite_str(lang),
    boxlabel=answer_boxlabel_str(lang),
)
    return wrap_lang(Foldable(invite, MD(Admonition("answer", boxlabel, [text_to_content(text)]))), lang)
end
function answer_box(
    text,
    invite,
    lang::AbstractLanguage=default_language[];
    boxlabel=answer_boxlabel_str(lang),
)
    return answer_box(text; lang, invite, boxlabel)
end

"""
    almost(text, [lang])

Warning-style feedback for an answer that is nearly right.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function almost(text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("warning", almost_str(lang), [text_to_content(text)]), lang)
end

"""
    warning_box(text, [lang])

Box titled as a warning.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function warning_box(text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("warning", warning_box_str(lang), [text_to_content(text)]), lang)
end

"""
    question_box(text, [lang])

Box that sets a question or task apart from the surrounding text.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function question_box(text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("question", question_box_str(lang), [text_to_content(text)]), lang)
end

"""
    keyconcept(concept, text, [lang])

Box that highlights an idea readers should remember.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `concept`: name of the idea, shown in bold above `text`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function keyconcept(concept, text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("key-concept", keyconcept_str(lang), [md"**$concept**", text_to_content(text)]), lang)
end

"""
    danger(text, [lang])

Box for pitfalls that are more serious than a `warning_box`.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function danger(text, lang::AbstractLanguage=default_language[])
    return wrap_lang(Admonition("danger", danger_str(lang), [text_to_content(text)]), lang)
end

"""
Wraps rendered admonition HTML in an ARIA live region, so that assistive
technology announces feedback boxes as they appear/change (WCAG 4.1.3
Status Messages) instead of requiring the user to notice them visually.

Also carries the `lang` attribute for the localized title inside (WCAG 3.1.2
Language of Parts) on the same element, rather than nesting a second wrapper div.
"""
function aria_live_status(content, lang::AbstractLanguage)
    inner_html = repr(MIME"text/html"(), content)
    lang_code = get_language_code(lang)
    return @htl("""<div lang=$(isempty(lang_code) ? nothing : lang_code) role="status" aria-live="polite" aria-atomic="true">$(HTML(inner_html))</div>""")
end

"""
    still_missing(; [lang, text])
    still_missing(text, [lang])

Feedback for an answer that is still `missing`.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
  Defaults to a reminder to replace `missing`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function still_missing(;
    lang::AbstractLanguage=default_language[], text=still_missing_text_str(lang)
)
    return aria_live_status(MD(Admonition("warning", still_missing_str(lang), [text_to_content(text)])), lang)
end
still_missing(text, lang::AbstractLanguage=default_language[]) = still_missing(; lang, text)

"""
    still_nothing(; [lang, text])
    still_nothing(text, [lang])

Feedback for an answer that is still `nothing`.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
  Defaults to a reminder to replace `nothing`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function still_nothing(;
    lang::AbstractLanguage=default_language[], text=still_nothing_text_str(lang)
)
    return aria_live_status(MD(Admonition("warning", still_nothing_str(lang), [text_to_content(text)])), lang)
end
still_nothing(text, lang::AbstractLanguage=default_language[]) = still_nothing(; lang, text)

"""
    wrong_type([lang])
    wrong_type(var::Symbol, type::Type, [lang]; [text])

Feedback for an answer of the wrong type. The first form gives a generic message; the second
tells the reader which variable to fix and what type it should be.

- `var`, `type`: name of the variable and the type expected, used in the default message.
- `text`: replaces the default message. A `String` is parsed as Markdown.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function wrong_type(lang::AbstractLanguage=default_language[])
    return aria_live_status(MD(Admonition("danger", wrong_type_str(lang), [wrong_type_text_str(lang)])), lang)
end

function wrong_type(
    var::Symbol,
    type::Type,
    lang::AbstractLanguage=default_language[];
    text=wrong_type_text_str(lang, var, type),
)
    return aria_live_status(MD(Admonition("danger", wrong_type_str(lang), [text_to_content(text)])), lang)
end

"""
    func_not_defined(func_name, [lang])

Feedback telling the reader that a function they were asked to write does not exist yet.

- `func_name`: name of the function, usually a `Symbol`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function func_not_defined(func_name, lang::AbstractLanguage=default_language[])
    return wrap_lang(
        Admonition(
            "danger",
            func_not_defined_str(lang),
            [func_not_defined_text_str(func_name, lang)],
        ),
        lang,
    )
end

"""
    var_not_defined(variable_name, [lang])

Feedback telling the reader that a variable they were asked to write does not exist yet.

- `variable_name`: name of the variable, usually a `Symbol`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function var_not_defined(variable_name, lang::AbstractLanguage=default_language[])
    return wrap_lang(
        Admonition(
            "danger",
            var_not_defined_str(lang),
            [var_not_defined_text_str(variable_name, lang)],
        ),
        lang,
    )
end

"""
    not_defined(variable_name, [lang])

Deprecated: use `var_not_defined`, which takes the same `variable_name` and `lang`.
"""
function not_defined(variable_name, lang::AbstractLanguage=default_language[])
    return var_not_defined(variable_name, lang)
end

"""
    keep_working(; [lang, text])
    keep_working(text, [lang])

Feedback for an answer that is not yet right.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
  Defaults to a note that the answer is not quite right.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function keep_working(;
    lang::AbstractLanguage=default_language[], text=keep_working_text_str(lang)
)
    return aria_live_status(MD(Admonition("danger", keep_working_str(lang), [text_to_content(text)])), lang)
end
keep_working(text, lang::AbstractLanguage=default_language[]) = keep_working(; lang, text);

function keep_working_if_var_contains_substr(
    var::Symbol, str::String, substr::String, lang::AbstractLanguage=default_language[]
)
    # I had to remove !@isdefined(var) due to how Pluto puts variables into different modules
    # not exported, so provide function with same name in notebook
    if ismissing(var)
        still_missing(; lang)
    elseif isnothing(var)
        still_nothing(; lang)
    else
        if occursin(substr, str)
            keep_working(keep_working_update_str(var, lang))
        end
    end
end
function keep_working_if_var_contains_substr(
    var::Symbol, str::MD, substr::String, lang::AbstractLanguage=default_language[]
)
    return keep_working_if_var_contains_substr(var, @static(isdefined(Markdown, :plain) ? getfield(Markdown, :plain)(str) : str), substr, lang)
end

"""
    type_isa(var, t)

Whether `var` is an instance of `t`, or of any entry when `t` is a vector of types.
Subtypes count, so use this when any suitable type is an acceptable answer.
"""
type_isa(var, t::Union{Type,Vector{Type},Vector{DataType}}) = (any(typeof(var) .<: t))
"""
    type_eq(var, t)

Whether `typeof(var)` is exactly `t`, or exactly one entry when `t` is a vector of types.
Abstract types never match; use `type_isa` for those.
"""
type_eq(var, t::Union{Type,Vector{Type},Vector{DataType}}) = (any(typeof(var) .== t))

"""
Source code defining `check_type_isa(sym, var, t, [lang])` and
`check_type_eq(sym, var, t, [lang])`. It is a string to be evaluated in the notebook, so
that the checks are defined there:

```julia
eval(Meta.parse(PlutoTeachingTools.code_for_check_type_funcs))
```

Both return `(; passed, msg)`, which `display_msg_if_fail` can show.
"""
const code_for_check_type_funcs = """
begin
function check_type_isa(sym::Symbol, var, t::Union{Type,Vector{Type},Vector{DataType}}, lang::AbstractLanguage = PlutoTeachingTools.default_language[])
    if ismissing(var)
        passed = false
        text = PlutoTeachingTools.check_type_isa_missing_text_str(sym, lang)
        msg = still_missing(text, lang)
    elseif !type_isa(var,t) # (any(typeof(var) .<: t))
        passed = false
        text = PlutoTeachingTools.check_type_isa_wrong_type_text_str(sym, lang)
        if typeof(t) <: Type
           text = text * "\$t."
        else
           text = text * PlutoTeachingTools.check_type_isa_wrong_type_one_of_text_str(lang) * " "
           for tt in t
              if tt == last(t)
                 text = text * " " * PlutoTeachingTools.check_type_isa_wrong_type_or_text_str(lang) * " \$t."
              else
                 text = text * " \$t,"
              end
           end
        end
        msg = PlutoTeachingTools.wrap_lang(Markdown.Admonition("danger", PlutoTeachingTools.check_type_isa_type_error_str(sym, lang), [Markdown.parse(text)]), lang)
    else
        passed = true
        msg = PlutoTeachingTools.check_type_isa_not_missing_text_str(sym, lang)
    end
    return (;passed, msg)
end
function check_type_eq(sym::Symbol, var, t::Union{Type,Vector{Type},Vector{DataType}}, lang::AbstractLanguage = PlutoTeachingTools.default_language[])
    if ismissing(var)
        passed = false
        text = PlutoTeachingTools.check_type_eq_missing_text_str(sym, lang)
        msg = PlutoTeachingTools.still_missing(text, lang)
    elseif !type_eq(var, t) # (any(typeof(var) == t))
        passed = false
        if typeof(t) <: Type
           text = PlutoTeachingTools.check_type_eq_wrong_type_single_text_str(sym, type, lang)
        else
           text = PlutoTeachingTools.check_type_eq_wrong_type_multi_text_str(sym, lang)
           for tt in t
              if tt == last(t)
                 text = text * " " * PlutoTeachingTools.check_type_isa_wrong_type_or_text_str(lang) * " \$t."
              else
                 text = text * " \$t,"
              end
           end
        end
        #text = md"The type of \$sym should be \$t."
        msg = PlutoTeachingTools.wrap_lang(Markdown.Admonition("danger", PlutoTeachingTools.check_type_eq_type_error_str(lang), [Markdown.parse(text)]), lang)
    else
        passed = true
        msg = PlutoTeachingTools.check_type_eq_correct_str(sym, lang)
    end
    return (;passed, msg)
end
end
"""

"""
    correct(; [lang, text])
    correct(text, [lang])

Feedback for a right answer.

- `text`: a `String` is parsed as Markdown; other content, such as `md"..."`, is shown as is.
  Defaults to a randomly chosen congratulation.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function correct(; lang::AbstractLanguage=default_language[], text=rand(yays(lang)))
    return aria_live_status(MD(Admonition("correct", correct_str(lang), [text_to_content(text)])), lang)
end
correct(text, lang::AbstractLanguage=default_language[]) = correct(; lang, text)

#TODO_str = html"<span style='display: inline; font-size: 2em; color: purple; font-weight: 900;'>TODO</span>"
#TODO() = TODO_str

"""
    TODO(; [lang, text, heading])
    TODO(text, [lang]; [heading])

Banner marking unfinished work. Its heading is an H1, so it also shows up in PlutoUI's table
of contents.

- `text`: note shown under the heading. Empty by default and not parsed as Markdown.
- `heading`: defaults to the localized word for "TODO".
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function TODO end

function TODO(text, lang::AbstractLanguage=default_language[]; heading=todo_str(lang))
    return TODO(; lang, text, heading)
end

function TODO(; lang::AbstractLanguage=default_language[], text="", heading=todo_str(lang))
    @htl("""
    <div class="ptt-todo-tape">
    </div> 
    <div class="ptt-todo-content">
    <h1>&#9888; $heading &#9888;</h1>
    <p>$text</p>
    </div> 
    <div class="ptt-todo-tape">
    </div> 


    <style> 
    div.ptt-todo-tape {
        padding: 1rem;
        background: repeating-linear-gradient(
        45deg,
        #FFE41E,
        #FFE41E 12px,
        #141617 12px,
        #141617 24px
        );
    }

    div.ptt-todo-content {
        padding:1.2rem;
        background-color: var(--white);
    }
    </style>
    """)
end

"""
Non-breaking space for adding space inside Markdown, where repeated spaces collapse:

```julia
md"Before \$nbsp \$nbsp after"
```
"""
const nbsp = html"&nbsp;"

"""
    display_msg_if_fail(x; [msg_pass])

Show `x.msg` only when `x.passed` is `false`, so that a check stays out of the way once it
succeeds. `x` is typically the result of a function from `code_for_check_type_funcs`.

- `msg_pass`: what to show when the check passes. Nothing by default.
"""
function display_msg_if_fail(x; msg_pass=nothing)
    if !x.passed
        x.msg
    else
        msg_pass
    end
end

"""
    blockquote(text, [author])

Styled block quote for quotations or nuggets of wisdom.

- `text`: the quotation. A `String` is shown literally, not parsed as Markdown.
- `author`: attribution shown below the quotation. Empty by default.
"""
function blockquote(text, author="")
    @htl("""
    <div class="nice-blockquote nice-blockquote__bordered nice-blockquote--quoted">
    <p class="nice-blockquote__text">
    <span class="nice-blockquote__quote-mark nice-blockquote__quote-mark--open" aria-hidden="true">&ldquo;</span>
    $text
    <span class="nice-blockquote__quote-mark nice-blockquote__quote-mark--close" aria-hidden="true">&rdquo;</span>
    </p>
    <div class="nice-blockquote__text nice-blockquote__text--author">
    $author
    </div>
    </div>
    <style>
    .nice-blockquote{
    padding: 25px;
    border: 0.5px solid color-mix(in srgb, currentColor 40%, transparent);
    box-sizing:border-box;
    overflow-y:hidden;
    }
    .nice-blockquote__bordered{
    border-left-width: 14px;
    }
    .nice-blockquote__quote-mark{
        font-size: 70px;
        font-family: Arial;
        font-weight: bold;
        color: color-mix(in srgb, currentColor 40%, transparent);
        display: block;
        /* margin-top: -20px; */
        /* margin-bottom: -40px; */
        font-family: Arial;
        float: left;
        /* padding: 0.1ch 1ch; */
    }

    .nice-blockquote__quote-mark--open{
        padding-inline-end: .2ch;
        line-height: 0.5;
    }
    .nice-blockquote__quote-mark--close{
        float: right;
        padding-inline-start: .2ch;
            line-height: .7;
    }

    .nice-blockquote__text{
    font-family: Arial;
    font-style: italic;
    margin:0;
    line height: 1.5;
    text-align:left;
    }
    .nice-blockquote__text:not(:last_child){
    margin-bottom:10px;
    }
    .nice-blockquote__text--author{
        font-weight:bold;
        font-style: normal;
        text-align:right;
        margin-block-start: 3em;
    }
    
    </style>
    """)
end


"""
A clear visual indicator of a section, with a colored outline. You use this function at the start of a section.

The outline extends below the cell, which makes it useful to visually group multiple cells together.

    section_outline(section_text, title; [color, big, header_level])

- `section_text`: label such as `"Example:"`, shown in the accent color.
- `title`: the rest of the heading.
- `color`: any valid CSS color. Default `"green"`.
- `big`: draw a taller outline, to group more content. Default `false`.
- `header_level`: `2` (the default) gives a `##` heading, `3` a `###` heading, and so on.

`color` is mixed with black (light theme) or white (dark theme) via CSS `color-mix()` to derive the text color, rather than used directly, so that the text reads darker/lighter than the outline itself. Because of this, a light `color` (e.g. `"yellow"`, `"lime"`) can still mix into low-contrast text against a light background, and a dark `color` can do the same against a dark background. Choose a `color` that stays legible after this mixing in both themes (see [WCAG 1.4.3](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html)); the package cannot verify contrast for an arbitrary user-supplied color.


# Example

```julia
section_outline("Example:", "Finding the roots of a polynomial"; color="red")
```

```julia
md"\""
Let's find the roots of the polynomial ``x^2 - 4x + 4 = 0``.
""\"
```

```julia
f(x) = x^2 - 4x + 4
```

```julia
f(2.0)
```

> This looks like:
> 
> ![Screenshot of the section outline from the code above](https://i.imgur.com/2cYDNiv.png)

"""
function section_outline(
	section_text,
	title; 
	color="green",
	big::Bool=false,
	header_level::Int=2,
)
	header_contents = repr(MIME"text/html"(), @htl "$section_text $title")
	id = replace(header_contents, " " => "-") # see https://github.com/fonsp/Pluto.jl/pull/3243
	
	h = @htl("""
<$("h$header_level") id=$id class="ptt-section $(big ? "big" : "")" style="--ptt-accent: $(color);"><span>$(section_text)</span> $(title)</$("h$header_level")>
	
<style>
.ptt-section::before {
	content: "";
	display: block;
	position: absolute;
	left: -25px;
	right: -6px;
	top: -4px;
	height: 200px;
	border: 4px solid salmon;
	border-bottom: none;
	border-image-source: linear-gradient(to bottom, var(--ptt-accent), transparent);
	border-image-slice: 1;
	opacity: .7;
	pointer-events: none;
}

.big.ptt-section::before {
	height: 500px;
}
	

.ptt-section > span {
	color: color-mix(in hwb, var(--ptt-accent) 60%, black);
	@media (prefers-color-scheme: dark) {
		color: color-mix(in hwb, var(--ptt-accent) 30%, white);
	}
	font-style: italic;
}

	
</style>
""")

    # wrap it in a Markdown.MD object so that it can use the header ID copy feature: https://github.com/fonsp/Pluto.jl/pull/3264
	Markdown.MD(h)
end

