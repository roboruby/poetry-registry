# frozen_string_literal: true

# A cut heading shows its whole text on hover and a heading that fits shows
# nothing. The element and aria-level follow level and accessibility_level,
# and an explicit weight beats the level's.
text_in = ->(box) { %(document.querySelector(#{"#{box} .astryx-component-text[data-max-lines]".inspect})) }
bubble = lambda do |box|
  %(((t) => { const b = t && document.getElementById(t.id.replace(/-trigger$/, "-content")); return b && b.hasAttribute("data-open") ? b.textContent.trim() : null })(#{text_in.call(box)}))
end
shown = ->(box) { js(bubble.call(box)) }
one = "#astryx-component-heading-one"
fits = "#astryx-component-heading-fits"

expect("one line clamps with an ellipsis") do
  js(%(((t) => { const s = getComputedStyle(t); return [s.whiteSpace, s.textOverflow].join("|") })(#{text_in.call(one)}))) == "nowrap|ellipsis"
end
expect("a heading is an element for its level") do
  js(%(Array.from(document.querySelectorAll("[data-level]")).slice(0, 6).map((e) => e.tagName).join())) == "H1,H2,H3,H4,H5,H6"
end
expect("a level 2 heading with an outline level 3 reads aria-level 3") do
  js(%(((e) => e.tagName + e.getAttribute("aria-level"))(document.getElementById("astryx-component-heading-sidebar")))) == "H23"
end
expect("a heading whose outline level is its level has no aria-level") do
  js(%(document.querySelector('[data-level="1"]').hasAttribute("aria-level"))) == false
end
expect("the levels step down in size") do
  js(%(Array.from(document.querySelectorAll("[data-level]")).slice(0, 6).map((e) => parseFloat(getComputedStyle(e).fontSize)).join())) == "24,20,17,14,12,10"
end
expect("a display type is larger and normal weight on an h1") do
  js(%(((e) => [e.tagName, getComputedStyle(e).fontSize, getComputedStyle(e).fontWeight].join("|"))(document.querySelector('#astryx-component-heading-types h1')))) == "H1|42px|400"
end
expect("an explicit weight beats the level's") do
  js(%(Array.from(document.querySelectorAll("#astryx-component-heading-options h3")).map((e) => getComputedStyle(e).fontWeight).join())) == "600,400,600"
end

hover text_in.call(one).then { "#{one} .astryx-component-text[data-max-lines]" }
wait 0.8
expect("hovering a cut heading shows its whole text") do
  shown.call(one) == "Very Long Heading That Will Be Truncated To One Line With Ellipsis"
end
hover "#{fits} .astryx-component-text[data-max-lines]"
wait 0.8
expect("a heading that fits shows nothing") { shown.call(fits).nil? && shown.call(one).nil? }
