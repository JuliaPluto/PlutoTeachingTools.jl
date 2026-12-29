"""
    WidthOverDocs([enabled, wide, lang])

Checkbox to switch between full width and the narrower layout that leaves room for Live Docs.

- `enabled`: currently ignored. It is still needed as a placeholder to pass `wide`.
- `wide`: start in full width, as in `WidthOverDocs(true, true)`. Default `false`.
- `lang`: language of the built-in strings. Defaults to the one set by `set_language!`.
"""
function WidthOverDocs(
    enabled::Bool=false, wide::Bool=false, lang::AbstractLanguage=default_language[]
)  # From PlutoThemes.jl
    checked = wide ? "checked" : ""
    init = wide ? "toggle_width(document.getElementById('width-over-livedocs'))" : ""
    return HTML("""
   <!-- https://github.com/fonsp/Pluto.jl/issues/400#issuecomment-695040745 -->
   <input
   	type="checkbox"
   	id="width-over-livedocs"
   	name="width-over-livedocs"
       onclick="window.plutoOptIns.toggle_width(this)"
   	$(checked)>
   <label for="width-over-livedocs">
   	$(full_width_mode_str(lang))
   </label>
   <style>
   	body.width-over-docs #helpbox-wrapper {
       	display: none !important;
   	}
   	body.width-over-docs main {
                  max-width: none !important;
                  margin: 0 !important;
   	       # max-width: calc(100% - 4rem);
                  # margin-right: 2rem;
   	}
   	/* WCAG 2.4.7 (Focus Visible): make keyboard focus visible on this
   	   checkbox, scoped by id so other checkboxes are unaffected. */
   	#width-over-livedocs:focus-visible {
   		outline: 2px solid #4A90E2;
   		outline-offset: 2px;
   	}
   </style>
   <script>
   	const toggle_width = function(t) {
   		t.checked
   		? document.body.classList.add("width-over-docs")
   		: document.body.classList.remove("width-over-docs") }
   	window.plutoOptIns = window.plutoOptIns || {}
   	window.plutoOptIns.toggle_width = toggle_width
   	$(init)
   </script>
   """)
end



"""
Display a full-screen confetti animation! The confetti will disappear automatically, and it will be fired every time the cell is re-run.

# Example

You can trigger this to celebrate a correct answer:

```julia
# make x a very large number
x = 5
```

The next cell would be hidden:
```julia
if x > 1000000
	confetti()
end
```

Note that `confetti()` "returns the confetti launcher", which should be the output value of a cell. So this will work:

```julia
let
	x = 1
	y = x + 2
	if y == 3
		confetti()
	end
end
```

But this will not:

```julia
let
	x = 1
	y = x + 2
	if y == 3
		confetti()
	end
	y
end
```
"""
function confetti()
    return HTML("""
   <script>
   const {default: confetti} = await import( 'https://cdn.skypack.dev/canvas-confetti');
   confetti();
   // next line is unique on each render, to ensure that rendering is triggered each time.
   let hello = $(rand());
   </script>
   """)
end

"""
    expected_failure(f, exception_type=Any; lang)

Show the error thrown by `f` as intentional, so that students don't mistake a
deliberate failure in a lesson for a broken notebook. If `f` returns normally, a
warning says so.

Pass `exception_type` to keep an unrelated mistake, such as a misspelled name, from
passing as the intended error: anything that is not an `exception_type` is rethrown.
`InterruptException` is always rethrown, so that cells can still be stopped.

```julia
expected_failure(DomainError) do
    sqrt(-1.0)
end
```
"""
function expected_failure(
    f, exception_type::Type=Any; lang::AbstractLanguage=default_language[]
)
    try
        f()
    catch e
        (e isa InterruptException || !(e isa exception_type)) && rethrow()
        return show_expected_error(e, lang)
    end
    warning = Admonition(
        "warning",
        expected_failure_str(lang),
        [text_to_content(expected_failure_text_str(lang))],
    )
    return aria_live_status(MD(warning), lang)
end

struct ErrorMessage{E}
    exception::E
end

# Decided at display time, because only then is it known whether Pluto is showing this.
# Pluto's own text display renders the colors of the message.
function Base.show(io::IO, m::MIME"text/html", message::ErrorMessage)
    inside_pluto = get(io, :is_pluto, false)
    text = sprint(showerror, message.exception; context=:color => inside_pluto)
    return show(io, m, inside_pluto ? embed_display(Text(text)) : @htl("<pre>$(text)</pre>"))
end

# The Pluto display only works while Pluto is rendering the enclosing object, so this cannot
# go through `aria_live_status`, which renders its content to a string first.
function show_expected_error(e, lang::AbstractLanguage)
    lang_code = get_language_code(lang)
    # Julia's error messages are English whatever the notebook language is.
    return @htl("""
    <div lang=$(isempty(lang_code) ? nothing : lang_code) role="status" aria-live="polite" aria-atomic="true">
    <jlerror>
    <div class="error-header">
    <secret-h1>$(expected_error_message_str(lang))</secret-h1>
    </div>
    <header style="overflow: auto;">
    <div lang="en">$(ErrorMessage(e))</div>
    </header>
    </jlerror>
    </div>
    """)
end
