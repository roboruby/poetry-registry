# frozen_string_literal: true

# Notify me by carries an error: Poetry marks each of its boxes invalid, and
# the restyle draws the original's red edge on that state, then a red fill
# once a box is checked. Favorite sports has no error and no invalid box.
red = -> { js(%(getComputedStyle(document.querySelector('#prefs_channels ~ [data-slot="field-error"]')).color)) }
edge = ->(box) { js(%(getComputedStyle(document.querySelector(#{box.to_json})).borderTopColor)) }
face = ->(box) { js(%(getComputedStyle(document.querySelector(#{box.to_json})).backgroundColor)) }

size = ->(box) { js(%(((style) => [style.width, style.borderTopWidth])(getComputedStyle(document.querySelector(#{box.to_json}))))) }
ink = ->(selector) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).color)) }
text_colour = js(%(getComputedStyle(document.querySelector('[data-slot="field-label"]')).color))

expect("the boxes are the CSS Checkbox's: 18px with a 2px edge") { size.call("#prefs_interests_basketball") == [ "18px", "2px" ] }
expect("the invalid group's option labels keep the text colour") { ink.call('label[for="prefs_channels_email"]') == text_colour }
expect("each box of the invalid group says invalid") { count('#prefs_channels [data-slot="checkbox"][aria-invalid="true"]') == 3 }
expect("the valid group's boxes say nothing") { count('#prefs_interests [data-slot="checkbox"][aria-invalid]').zero? }
expect("an invalid box takes the error's red edge") { edge.call("#prefs_channels_email") == red.call }
click "#prefs_channels_email"
expect("a click checks it") { attr("#prefs_channels_email", "aria-checked") == "true" }
expect("and the checked invalid box fills red") { face.call("#prefs_channels_email") == red.call }
