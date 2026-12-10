# frozen_string_literal: true

# A click on the Design Sync card opens it to 420 by 480 and shows its
# room and Open Chat; a second click closes it. The toggle is a real
# button in the Tab order, and Enter and Space flip the card. A click on
# a control inside the card, the calendar button, is that button's and
# leaves the card as it is.
design = "#expandable-design-sync"
card = "#{design} [data-slot=\"cult-ui-expandable-card\"]"
toggle = "#{design} [data-slot=\"cult-ui-expandable-toggle\"]"
state = -> { attr(design, "data-state") }
box = ->(what) { js("Math.round(document.querySelector(#{card.to_json}).getBoundingClientRect().#{what})") }
look = ->(selector) { js("(() => { const s = getComputedStyle(document.querySelector(#{selector.to_json})); return [s.opacity, s.filter]; })()") }

expect("the card starts collapsed at 320 by 240") { state.call == "collapsed" && box.call(:width) == 320 && box.call(:height) == 240 }
expect("its room and Open Chat are hidden") { !visible?(text: "Conference Room A") && !visible?(text: "Open Chat") }
expect("and its toggle says so") { attr(toggle, "aria-expanded") == "false" }
expect("the room waits blurred out, to come in with its preset") do
  look.call("#{design} [data-preset=\"blur-md\"] > [data-slot=\"cult-ui-expandable-region-content\"]") == [ "0", "blur(8px)" ]
end

click text: "Design Sync"
expect("a click on the card opens it") { state.call == "expanded" && attr(card, "data-state") == "expanded" }
expect("to 420 by 480") { box.call(:width) == 420 && box.call(:height) == 480 }
expect("showing Conference Room A and Open Chat") { visible?(text: "Conference Room A") && visible?(text: "Open Chat") }
expect("the room clear of its blur") do
  look.call("#{design} [data-preset=\"blur-md\"] > [data-slot=\"cult-ui-expandable-region-content\"]") == [ "1", "none" ]
end
expect("and the toggle reads expanded") { attr(toggle, "aria-expanded") == "true" }

click text: "Weekly design sync to discuss ongoing projects, share updates, and address any design-related challenges."
expect("a second click closes it again") { state.call == "collapsed" && box.call(:width) == 320 && box.call(:height) == 240 }
expect("and hides the room again") { !visible?(text: "Conference Room A") && !visible?(text: "Open Chat") }

focus toggle
expect("the toggle is a button named Design Sync") { active == "button cult-ui-expandable-toggle Design Sync" }
press "Enter"
expect("Enter opens the card") { state.call == "expanded" && attr(toggle, "aria-expanded") == "true" }
press " "
expect("Space closes it") { state.call == "collapsed" && attr(toggle, "aria-expanded") == "false" }
press "Tab"
expect("Tab goes on to the calendar button inside the card") { active.include?("Add to calendar") }
press "Tab"
expect("and past the closed card's hidden controls to the next card's toggle") do
  active == "button cult-ui-expandable-toggle Sony Headphones"
end
press " "
expect("where Space opens that card") { attr("#expandable-product", "data-state") == "expanded" }
press "Enter"
expect("and Enter closes it") { attr("#expandable-product", "data-state") == "collapsed" }

hover '[aria-label="Add to calendar"]'
expect("the calendar button shows its tooltip") { visible?(text: "Add to Calendar") }
click '[aria-label="Add to calendar"]'
expect("a click on the calendar button is the button's: the card stays collapsed") { state.call == "collapsed" }

product = "#expandable-product"
click text: "Sony Headphones"
expect("the product card opens to 500 wide") do
  attr(product, "data-state") == "expanded" &&
    js("Math.round(document.querySelector('#{product} [data-slot=\"cult-ui-expandable-card\"]').getBoundingClientRect().width)") == 500
end
expect("its photo grows to 120 px") { js("Math.round(document.querySelector('#{product} img').getBoundingClientRect().width)") == 120 }
expect("and its reviews read (128 reviews)") { visible?(text: "(128 reviews)") && !visible?(text: "(128)") }
expect("the Design Sync card stays as it was") { state.call == "collapsed" }

weather = "#expandable-weather"
kept = "#{weather} [data-keep-mounted] > [data-slot=\"cult-ui-expandable-region-content\"]"
expect("the weather card's kept details sit closed and hidden, as they are, with no preset") do
  !visible?(text: "Humidity") && js("document.querySelector('#{weather} [data-keep-mounted]').offsetHeight") == 0 &&
    look.call(kept) == [ "1", "none" ]
end
click text: "Feels like 75°F"
expect("a click opens it onto the forecast") { attr(weather, "data-state") == "expanded" && visible?(text: "5-Day Forecast") }
