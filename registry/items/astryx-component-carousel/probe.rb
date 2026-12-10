# frozen_string_literal: true

# The rows the demo shows: the region and its name, the pills and fades
# that follow the scroll, a press of about a view (onto a stop under
# snap), the focus a hiding pill hands on, the wrap-around, the arrow keys
# and Shift with the wheel. Motion is reduced, so every scroll is instant.
row = ->(id) { "#astryx-component-carousel-demo-#{id}" }
region = ->(id) { "#{row.(id)} > [data-slot=\"carousel\"]" }
viewport = ->(id) { "#{region.(id)} > [data-slot=\"carousel-content\"]" }
pill = ->(id, side) { "#{row.(id)} [data-slot=\"astryx-component-carousel-#{side}\"]" }
scrolled = ->(id) { js("document.querySelector(#{viewport.(id).to_json}).scrollLeft").to_f }
measure = ->(id, what) { js("document.querySelector(#{viewport.(id).to_json}).#{what}").to_f }
inert = ->(id, side) { js("document.querySelector(#{pill.(id, side).to_json}).inert") }
shown = ->(id, side) { !inert.(id, side) && visible?(pill.(id, side)) }
mask = ->(id) { js("getComputedStyle(document.querySelector(#{viewport.(id).to_json})).maskImage") }
scroll_to = ->(id, left) { js("void document.querySelector(#{viewport.(id).to_json}).scrollTo({ left: #{left}, behavior: 'instant' })") }

expect("a row is a region named by its label, described as a carousel") do
  attr(region.("features"), "role") == "region" && attr(region.("features"), "aria-label") == "Feature cards" &&
    attr(region.("features"), "aria-roledescription") == "carousel"
end
expect("each item is a slide group") do
  attr("#{viewport.("features")} [data-slot=\"carousel-item\"]", "role") == "group" &&
    attr("#{viewport.("features")} [data-slot=\"carousel-item\"]", "aria-roledescription") == "slide"
end
expect("the pills are named Scroll left and Scroll right") do
  attr("#{pill.("features", "previous")} button", "aria-label") == "Scroll left" &&
    attr("#{pill.("features", "next")} button", "aria-label") == "Scroll right"
end
expect("the showcase, given buttons: false, has no pills") { js("document.querySelector(#{row.("steps").to_json}).querySelectorAll('[data-slot=\"astryx-component-carousel-controls\"]').length") == 0 }
expect("its items stand 8px apart (gap: 2)") do
  js(%((() => { const items = document.querySelectorAll(#{"#{viewport.("steps")} [data-slot=\"carousel-item\"]".to_json}); return Math.round(items[1].getBoundingClientRect().left - items[0].getBoundingClientRect().right); })())) == 8
end

# At the start: nothing before the view, more after it.
expect("at the start the previous pill is hidden and inert, the next one shows") do
  inert.("features", "previous") && !visible?(pill.("features", "previous")) && shown.("features", "next")
end
expect("only the end fades, over 4px") { attr(row.("features"), "data-fade") == "end" && mask.("features").include?("to left") }
expect("the viewport is a tab stop while the row overflows") { attr(viewport.("features"), "tabindex") == "0" }
click "#{pill.("features", "previous")} button"
expect("a click where the hidden previous pill sits scrolls nothing") { scrolled.("features") < 1 }

# A morph puts the server's state back (both pills hidden, no fade); the
# controller measures again.
js(<<~JS)
  (() => {
    const root = document.querySelector(#{row.("features").to_json})
    root.removeAttribute("data-fade")
    root.querySelector('[data-slot="astryx-component-carousel-next"]').inert = true
    root.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))
  })()
JS
wait 0.2
expect("after a morph the end fades and the next pill shows again") { attr(row.("features"), "data-fade") == "end" && shown.("features", "next") }

# A press scrolls the view less half the first item, onto the nearest stop.
view = measure.("features", "clientWidth")
travel = measure.("features", "scrollWidth") - view
first = js("document.querySelector(#{"#{viewport.("features")} [data-slot=\"carousel-item\"]".to_json}).offsetWidth").to_f
stops = (0..4).map { |n| [ n * (first + 8), travel ].min }.uniq
landing = stops.min_by { (_1 - (view - (first / 2))).abs }
click "#{pill.("features", "next")} button"
wait 0.3
note("Scroll right moved the 200px cards to", scrolled.("features"))
expect("Scroll right lands on the stop nearest the view less half a card (#{landing.round}px)") { (scrolled.("features") - landing).abs < 1 }
expect("both pills show and both edges fade once the row is past its start") do
  shown.("features", "previous") && shown.("features", "next") && attr(row.("features"), "data-fade") == "both"
end
focus "#{pill.("features", "next")} button"
5.times do
  break if inert.("features", "next")

  press "Enter"
  wait 0.3
end
expect("Enter on the next pill reaches the end, where the pill hides") do
  (scrolled.("features") - travel).abs < 1 && inert.("features", "next") && attr(row.("features"), "data-fade") == "start"
end
expect("the pill that hid under the keyboard handed its focus to the viewport") do
  js("document.activeElement === document.querySelector(#{viewport.("features").to_json})")
end
click "#{pill.("features", "previous")} button"
wait 0.3
expect("Scroll left goes back a view, onto a stop") { scrolled.("features") < travel - 1 && stops.any? { (_1 - scrolled.("features")).abs < 1 } }

# The arrow keys in the viewport move the row.
scroll_to.("features", 0)
wait 0.3
focus viewport.("features")
press "ArrowRight"
wait 0.8
expect("ArrowRight in the viewport moves the row on") { scrolled.("features") > 1 }
press "ArrowLeft"
wait 0.8
expect("and ArrowLeft brings it back") { scrolled.("features") < 1 }

# Without snap a press scrolls the view less half the first item.
gallery_view = measure.("gallery", "clientWidth")
gallery_travel = measure.("gallery", "scrollWidth") - gallery_view
tile = js("document.querySelector(#{"#{viewport.("gallery")} [data-slot=\"carousel-item\"]".to_json}).offsetWidth").to_f
expect("a looping row shows both pills and fades both edges at its start") do
  scrolled.("gallery") < 1 && shown.("gallery", "previous") && shown.("gallery", "next") && attr(row.("gallery"), "data-fade") == "both"
end
js("document.querySelector(#{viewport.("gallery").to_json}).dispatchEvent(new WheelEvent('wheel', { deltaY: 100, shiftKey: true, cancelable: true, bubbles: true }))")
wait 0.3
expect("Shift with a wheel notch scrolls the row by the notch") { (scrolled.("gallery") - 100).abs < 1 }
scroll_to.("gallery", 0)
wait 0.3
click "#{pill.("gallery", "next")} button"
wait 0.3
expect("a press without snap scrolls the view less half a tile (#{(gallery_view - (tile / 2)).round}px)") do
  (scrolled.("gallery") - [ gallery_view - (tile / 2), gallery_travel ].min).abs < 1
end
scroll_to.("gallery", 0)
wait 0.3
click "#{pill.("gallery", "previous")} button"
wait 0.3
expect("Scroll left at the start of a looping row goes to its end") { (scrolled.("gallery") - gallery_travel).abs < 1 }
click "#{pill.("gallery", "next")} button"
wait 0.3
expect("and Scroll right at its end goes back to the start") { scrolled.("gallery") < 1 }
expect("the gallery's gutter (padding: 2) shows at its start") do
  js(%((() => { const view = document.querySelector(#{viewport.("gallery").to_json}); const item = view.querySelector('[data-slot="carousel-item"]'); return Math.round(item.getBoundingClientRect().left - view.getBoundingClientRect().left); })())) == 8
end
