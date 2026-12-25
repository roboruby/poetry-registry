# frozen_string_literal: true

# Photo categories are link tags: the whole pill follows its link, with a
# pointer and no underline, and Enter on a focused tag follows it too.
# Amenities selects: a click, Space or Enter toggles a tag, and a selected
# tag wears the tinted face. Poetry marks it with a bare data-selected, and
# the restyle answers to that. Categories selects and removes, and shows
# "No categories" once its last tag is removed.
js(<<~JS)
  (() => {
    window.__followed = [];
    // A followed link is recorded, then kept from leaving the page.
    document.addEventListener("click", (event) => {
      const link = event.target.closest && event.target.closest("a[href]");
      if (!link) return;
      window.__followed.push(link.getAttribute("href"));
      event.preventDefault();
    }, true);
    return true;
  })()
JS
tag = ->(value) { %([data-slot="tag-group-tag"][data-value="#{value}"]) }
link = ->(value) { %(#{tag.(value)} [data-slot="tag-group-link"]) }
remove = ->(value) { %(#{tag.(value)} [data-slot="tag-group-remove"]) }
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
edge = lambda do |value|
  js(<<~JS)
    (() => {
      const box = document.querySelector(#{tag.(value).to_json}).getBoundingClientRect();
      const hit = document.elementFromPoint(box.left + 4, box.top + box.height / 2);
      return hit && hit.matches('[data-slot="tag-group-link"]') && hit.closest('[data-slot="tag-group-tag"]').dataset.value;
    })()
  JS
end
# Selected the way Poetry says it: aria-selected for assistive technology, and data-selected with no value.
selected = ->(value) { attr(tag.(value), "aria-selected") == "true" && attr(tag.(value), "data-selected") == "" }
cleared = ->(value) { attr(tag.(value), "aria-selected") == "false" && attr(tag.(value), "data-selected").nil? }
# The tinted face: the theme's primary under its foreground, edged in the primary too.
tinted = lambda do |value|
  style.(tag.(value), "backgroundColor") == paint.("--primary") && style.(tag.(value), "color") == paint.("--primary-foreground") &&
    style.(tag.(value), "boxShadow").include?(paint.("--primary"))
end
checked = ->(value) { js(%(document.querySelector(#{box.(value).to_json}).checked)) }

expect("a link tag's text is a link to its address") { attr(link.("macro"), "href") == "#macro" }
hover link.("macro")
expect("with a pointer and no underline under the pointer") do
  style.(link.("macro"), "textDecorationLine") == "none" && style.(tag.("macro"), "cursor") == "pointer"
end
expect("the pill's edge, off the text, is the link too") { edge.("portrait") == "portrait" }
click tag.("night")
expect("pressing the pill follows its link") { js("window.__followed") == [ "#night" ] }
focus tag.("landscape")
press "Enter"
expect("Enter on a focused tag follows it") { js("window.__followed") == [ "#night", "#landscape" ] }
expect("a tag that is no link keeps the default cursor") { style.(tag.("ruby"), "cursor") == "default" }

expect("Amenities starts with Laundry and Swimming pool selected, as selected: lists them") do
  %w[laundry pool].all? { selected.(_1) } && %w[fitness breakfast].all? { cleared.(_1) }
end
expect("a selected tag wears the tinted face, and an unselected one does not") { tinted.("laundry") && !tinted.("fitness") }
expect("the checkbox that posts a tag adds nothing to the pill: its text sits 12px from both ends") do
  js(<<~JS)
    (() => {
      const pill = document.querySelector(#{tag.("laundry").to_json});
      const input = pill.querySelector('[data-slot="tag-group-selection-input"]');
      const words = document.createRange();
      words.selectNodeContents(Array.from(input.parentElement.childNodes).find((node) => node.nodeType === Node.TEXT_NODE));
      const [outer, inner] = [pill.getBoundingClientRect(), words.getBoundingClientRect()];
      return Math.round(inner.left - outer.left) === 12 && Math.round(outer.right - inner.right) === 12;
    })()
  JS
end
hover tag.("fitness")
expect("a tag a person can select keeps the original's default cursor") { style.(tag.("fitness"), "cursor") == "default" }
click tag.("fitness")
expect("a click selects Fitness center, and it takes the tinted face") { selected.("fitness") && tinted.("fitness") }
expect("its checkbox posts it as amenities[]") { checked.("fitness") && attr(box.("fitness"), "name") == "amenities[]" }
press " "
expect("Space on the focused tag clears it, and the light face is back") { cleared.("fitness") && !tinted.("fitness") && !checked.("fitness") }
press "ArrowRight"
expect("the arrow passes the disabled tag to Swimming pool and selects nothing") { active.include?("Swimming pool") && cleared.("fitness") }
press "Enter"
expect("Enter clears Swimming pool") { cleared.("pool") && !tinted.("pool") }
press "Enter"
expect("and Enter again selects it") { selected.("pool") && tinted.("pool") }
js(%(document.documentElement.classList.add("dark"), true))
expect("in the dark scheme the selected tag wears the dark primary") { tinted.("laundry") && !tinted.("fitness") }
js(%(document.documentElement.classList.remove("dark"), true))
click tag.("parking")
expect("a press on the disabled tag selects nothing, and it stays pale") do
  cleared.("parking") && !tinted.("parking") && %w[laundry pool].all? { selected.(_1) } && cleared.("fitness")
end

expect("in Categories a selected tag's remove button takes the tag's text colour, an unselected tag's the muted one") do
  tinted.("travel") && style.(remove.("travel"), "color") == paint.("--primary-foreground") &&
    style.(remove.("news"), "color") == paint.("--muted-foreground")
end
hover remove.("travel")
expect("hovered, it lightens by a fifth of that colour") do
  style.(remove.("travel"), "backgroundColor") == paint.("color-mix(in oklab, var(--primary-foreground) 20%, transparent)")
end
click remove.("gaming")
expect("pressing a remove button removes its tag and selects none") do
  js(%(document.querySelector(#{tag.("gaming").to_json}) === null)) && selected.("travel") && cleared.("news")
end

empty = '[data-slot="tag-group-empty"]'
expect("Categories shows no empty state while it holds tags") { count(empty).zero? }
%w[news travel shopping].each { click remove.(_1) }
expect("removing its last tag shows No categories") { count(empty) == 1 && text(empty) == "No categories" }
expect("in the group's 14px type and text colour") do
  style.(empty, "fontSize") == "14px" && style.(empty, "color") == paint.("--foreground")
end
