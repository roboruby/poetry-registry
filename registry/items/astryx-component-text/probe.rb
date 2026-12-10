# frozen_string_literal: true

# A clamped text shows its whole text in the tooltip on hover only while its
# box cuts it short; a line that fits shows nothing. Keyboard focus on a link
# inside a cut line shows it too, and Escape closes it. Each clamped text is
# the trigger of its own tooltip, so the bubble is found by the trigger's id.
text_in = ->(box) { %(document.querySelector(#{"#{box} .astryx-component-text[data-max-lines]".inspect})) }
bubble = lambda do |box|
  %(((t) => { const b = t && document.getElementById(t.id.replace(/-trigger$/, "-content")); return b && b.hasAttribute("data-open") ? b.textContent.trim() : null })(#{text_in.call(box)}))
end
shown = ->(box) { js(bubble.call(box)) }
long = "The design system provides a consistent set of typography tokens, spacing scales, and color palettes that ensure every surface in the product feels cohesive regardless of which team built it."

one = "#astryx-component-text-lines-1"
two = "#astryx-component-text-lines-2"
fits = "#astryx-component-text-fits"
link = "#astryx-component-text-link"

expect("one line clamps with an ellipsis") do
  js(%(((t) => { const s = getComputedStyle(t); return [s.whiteSpace, s.textOverflow, s.overflow].join("|") })(#{text_in.call(one)}))) == "nowrap|ellipsis|hidden"
end
expect("two lines clamp the box to two lines") do
  js(%(((t) => { const s = getComputedStyle(t); return [s.webkitLineClamp, t.offsetHeight].join("|") })(#{text_in.call(two)}))) == "2|40"
end
expect("a clamped text is not a tab stop, as the original's is not") { attr("#{two} .astryx-component-text[data-max-lines]", "tabindex").nil? }

hover "#{two} .astryx-component-text[data-max-lines]"
wait 0.8
expect("hovering a cut text shows its whole text") { shown.call(two) == long }
expect("the tooltip adds no description to the text it repeats") { attr("#{two} .astryx-component-text[data-max-lines]", "aria-describedby").nil? }
expect("the bubble wears the original's tooltip") do
  js(%(((t) => { const b = document.getElementById(t.id.replace(/-trigger$/, "-content")); return b.classList.contains("astryx-component-tooltip") && getComputedStyle(b).maxWidth })(#{text_in.call(two)}))) == "300px"
end

hover "#{fits} .astryx-component-text[data-max-lines]"
wait 0.8
expect("a line that fits shows nothing") { shown.call(fits).nil? }
expect("and the cut text's bubble closed as the pointer left") { shown.call(two).nil? }

hover "#{one} .astryx-component-text[data-max-lines]"
wait 0.8
expect("a cut single line shows its whole text") { shown.call(one) == long }
press "Escape"
wait 0.5
expect("Escape closes it") { shown.call(one).nil? }

hover "#astryx-component-text-truncation h3"
wait 0.5
focus "#{link} a"
wait 0.5
expect("keyboard focus on a link inside a cut line shows the whole line") do
  shown.call(link) == "Ana Ruiz updated the typography tokens, spacing scales and color palettes"
end
js(%(void document.activeElement.blur()))
wait 0.5
expect("and focus leaving closes it") { shown.call(link).nil? }
