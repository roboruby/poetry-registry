# frozen_string_literal: true

# Read More waits unseen and takes no pointer until the card is hovered or
# has focus inside: the pointer over the card shows it and zooms the image,
# the pointer away hides it again, and Tab reaches the button and shows it.
card = "#cutout-card-demo"
action = %(#{card} [data-slot="cult-ui-cutout-card-action"])
image = %(#{card} [data-slot="cult-ui-cutout-card-image"])
look = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).#{property})) }
away = lambda do
  @page.mouse.move(x: 4, y: 4)
  wait 0.4
end

away.call
expect("at rest Read More is unseen") { look.(action, "opacity") == "0" }
expect("and takes no pointer") { look.(action, "pointerEvents") == "none" }
expect("and waits 8px low") { look.(action, "translate") == "0px 8px" }
expect("the card shows the image, the strip and the pin") do
  visible?(image) && text(%(#{card} [data-slot="cult-ui-cutout-card-inset-label"])) == "FEATURED" &&
    text(%(#{card} [data-slot="cult-ui-cutout-card-pin"])) == "New"
end

hover card
wait 0.8
expect("the pointer over the card shows Read More") { look.(action, "opacity") == "1" && visible?(text: "Read More") }
expect("in place, taking the pointer") { look.(action, "translate") == "none" && look.(action, "pointerEvents") == "auto" }
expect("and zooms the image") { look.(image, "scale") == "1.05" }

away.call
expect("the pointer away hides it again") { look.(action, "opacity") == "0" && look.(action, "pointerEvents") == "none" }

# Nothing on the page comes before the card in the tab order, so the first
# Tab from the page lands on the first control inside it.
js("document.activeElement?.blur()")
expect("with nothing focused it stays unseen") { look.(action, "opacity") == "0" }
press "Tab"
wait 0.3
expect("Tab reaches Read More") { active.start_with?("button") && active.end_with?("Read More") }
expect("and focus inside the card shows it") { look.(action, "opacity") == "1" && look.(action, "pointerEvents") == "auto" }
js("document.activeElement?.blur()")
wait 0.3
expect("focus leaving the card hides it again") { look.(action, "opacity") == "0" }
