
const default_aside_width = 300
"""
    set_aside_width(width::Integer)

Return a style sheet setting the width, in pixels, of every `aside` in the notebook, so it
must be the output of a cell to have an effect. That cell can be anywhere.
"""
function set_aside_width(width::Integer)
    @htl("""
      <style>
       @media (min-width: calc(700px + 30px + $(width)px)) {
          aside.plutoui-aside-wrapper {
                  position: absolute;
                  right: -11px;
                  width: 0px;
          }
          /* `body` outranks the default width that every `aside` carries */
          body aside.plutoui-aside-wrapper > div {
                  width: $(width)px;
          }
       }
       </style>
    """)
end

"""
    aside(x; [v_offset])

Display `x` to the right of the notebook. Often combined with `tip(md"text")`.

- `v_offset`: pixels to shift down (positive) or up (negative). Default `0`.

The default width is 300 pixels; see `set_aside_width`.

Since the `<aside>` is absolutely positioned outside the normal document
flow (to float it beside the main content for sighted readers), assistive
technology that walks the page in linear reading order may not encounter
it where a sighted reader would expect. An `aria-label` is included so
that a screen reader user who reaches it via a landmarks list still gets
a clear description of the region. Because of this, content passed to
`aside` should be supplementary/non-critical: don't put anything here
that a reader needs in order to follow the main flow of the notebook.
"""
function aside(x; v_offset::Integer=0)
    @htl("""
     <style>
      @media (min-width: calc(700px + 30px + $(default_aside_width)px)) {
         aside.plutoui-aside-wrapper {
                 position: absolute;
                 right: -11px;
                 width: 0px;
         }
         aside.plutoui-aside-wrapper > div {
                 width: $(default_aside_width)px;
         }
      }
      </style>
      <aside class="plutoui-aside-wrapper" aria-label="Aside" style="top: $(v_offset)px">
      	<div>
      	$(x)
      	</div>
      </aside>
      """)
end
