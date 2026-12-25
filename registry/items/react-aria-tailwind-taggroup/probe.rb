# frozen_string_literal: true

# Categories selects: a click, Space or Enter toggles a tag, and a selected
# tag wears the filled face. Poetry marks it with a bare data-selected, and
# the restyle answers to that, in a colour group as well: the fill takes
# the place of the colour.
tag = ->(value) { %([data-slot="tag-group-tag"][data-value="#{value}"]) }
box = ->(value) { %(#{tag.(value)} [data-slot="tag-group-selection-input"]) }
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
# What a token, or any colour written with tokens, paints in the scheme the page is in.
paint = lambda do |colour|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("span");
      swatch.style.color = #{(colour.start_with?("--") ? "var(#{colour})" : colour).to_json};
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).color;
      swatch.remove();
      return colour;
    })()
  JS
end
fill = "color-mix(in oklab, var(--ring) 55%, var(--foreground))"
tint = ->(token) { "color-mix(in oklab, var(#{token}) 15%, var(--background))" }
# Selected the way Poetry says it: aria-selected for assistive technology, and data-selected with no value.
selected = ->(value) { attr(tag.(value), "aria-selected") == "true" && attr(tag.(value), "data-selected") == "" }
cleared = ->(value) { attr(tag.(value), "aria-selected") == "false" && attr(tag.(value), "data-selected").nil? }
# The filled face: the ring and foreground mix under the background colour as text, inside a clear border.
filled = lambda do |value|
  style.(tag.(value), "backgroundColor") == paint.(fill) && style.(tag.(value), "color") == paint.("--background") &&
    style.(tag.(value), "borderTopColor") == "rgba(0, 0, 0, 0)"
end
checked = ->(value) { js(%(document.querySelector(#{box.(value).to_json}).checked)) }

expect("Categories starts with News selected, as selected: lists it") { selected.("news") && %w[travel gaming].all? { cleared.(_1) } }
expect("the selected tag wears the filled face, which is not the primary Poetry gives its own") do
  filled.("news") && !filled.("travel") && paint.(fill) != paint.("--primary")
end
expect("the checkbox that posts a tag adds nothing to the pill: its text sits 13px from both ends") do
  js(<<~JS)
    (() => {
      const pill = document.querySelector(#{tag.("news").to_json});
      const input = pill.querySelector('[data-slot="tag-group-selection-input"]');
      const words = document.createRange();
      words.selectNodeContents(Array.from(input.parentElement.childNodes).find((node) => node.nodeType === Node.TEXT_NODE));
      const [outer, inner] = [pill.getBoundingClientRect(), words.getBoundingClientRect()];
      return Math.round(inner.left - outer.left) === 13 && Math.round(outer.right - inner.right) === 13;
    })()
  JS
end
hover tag.("travel")
expect("a tag a person can select keeps the original's default cursor, and darkens its border under the pointer") do
  style.(tag.("travel"), "cursor") == "default" &&
    style.(tag.("travel"), "borderTopColor") == paint.("color-mix(in oklab, var(--foreground) 30%, var(--border))")
end
click tag.("travel")
expect("a click selects Travel, and it takes the filled face, its border clear under the pointer") { selected.("travel") && filled.("travel") }
expect("its checkbox posts it as categories[]") { checked.("travel") && attr(box.("travel"), "name") == "categories[]" }
press " "
expect("Space on the focused tag clears it, and the plain face is back") { cleared.("travel") && !filled.("travel") && !checked.("travel") }
press "ArrowRight"
press "ArrowRight"
expect("the arrows pass the disabled tag, back round to News, and select nothing") do
  active.include?("News") && selected.("news") && %w[travel gaming].all? { cleared.(_1) }
end
press "Enter"
expect("Enter clears News") { cleared.("news") && !filled.("news") }
press "Enter"
expect("and Enter again selects it") { selected.("news") && filled.("news") }
click tag.("shopping")
expect("a press on the disabled tag selects nothing") { cleared.("shopping") && !filled.("shopping") && selected.("news") }

expect("a green tag wears the success tint") { style.(tag.("green-beta"), "backgroundColor") == paint.(tint.("--success")) }
click tag.("green-beta")
expect("selected, it fills in place of its colour, and its neighbours keep theirs") do
  selected.("green-beta") && filled.("green-beta") && style.(tag.("green-alpha"), "backgroundColor") == paint.(tint.("--success"))
end
click tag.("green-gamma")
expect("the group takes one selection: Gamma fills and Beta is green again") do
  selected.("green-gamma") && filled.("green-gamma") && cleared.("green-beta") &&
    style.(tag.("green-beta"), "backgroundColor") == paint.(tint.("--success"))
end
click tag.("blue-alpha")
js(%(document.documentElement.classList.add("dark"), true))
expect("in the dark scheme a selected tag fills too, plain or in a colour group") do
  filled.("news") && filled.("blue-alpha") && !filled.("blue-beta") && !filled.("travel")
end
js(%(document.documentElement.classList.remove("dark"), true))

# The field around the Topics group shows its description and its error
# under the tags and points the grid at both; the description is the
# original's 12px line and the error its 14px line in the destructive
# colour, each 8px under what precedes it.
grid = '[aria-labelledby$="-label"][aria-describedby]'
error = "#ria-tw-tg-topics-error"
hint = "#ria-tw-tg-topics-hint"

expect("one grid is described, the Topics group's") { count(grid) == 1 && js(%(document.querySelector('#{grid}').closest('[data-slot="field"]').querySelector('[data-slot="tag-group-label"]').textContent.trim())) == "Topics" }
expect("its description names the error, then the hint") { attr(grid, "aria-describedby") == "ria-tw-tg-topics-error ria-tw-tg-topics-hint" }
expect("the error reads under the tags") { text(error) == "Remove a topic to save." && js(%(document.querySelector('#{error}').getBoundingClientRect().top > document.querySelector('#{grid}').getBoundingClientRect().bottom)) }
expect("the error is 14px") { js(%(getComputedStyle(document.querySelector('#{error}')).fontSize)) == "14px" }
expect("the description is 12px") { js(%(getComputedStyle(document.querySelector('#{hint}')).fontSize)) == "12px" }
expect("the description is the muted colour") do
  js(%((() => { const d = document.createElement("div"); d.style.color = "var(--muted-foreground)"; document.body.append(d); const muted = getComputedStyle(d).color; d.remove(); return getComputedStyle(document.querySelector('#{hint}')).color === muted })()))
end
expect("8px separate the tags, the description and the error") do
  js(%((() => { const box = (s) => document.querySelector(s).getBoundingClientRect(); const group = document.querySelector('#{grid}').closest('[data-slot="tag-group"]').getBoundingClientRect(); return Math.round(box('#{hint}').top - group.bottom) === 8 && Math.round(box('#{error}').top - box('#{hint}').bottom) === 8 })()))
end
expect("the tags keep their own colours inside the invalid field") do
  js(%((() => { const label = document.querySelector('#{grid}').closest('[data-slot="tag-group"]').querySelector('[data-slot="tag-group-label"]'); return getComputedStyle(label).color !== getComputedStyle(document.querySelector('#{error}')).color })()))
end
