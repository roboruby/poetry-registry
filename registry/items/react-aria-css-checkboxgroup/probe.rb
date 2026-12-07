# frozen_string_literal: true

# Notify me by carries an error: Poetry marks each of its boxes invalid, and
# the restyle draws the original's red edge on that state, then a red fill
# once a box is checked. Favorite sports has no error and no invalid box.
red = -> { js(%(getComputedStyle(document.querySelector('#prefs_channels ~ [data-slot="field-error"]')).color)) }
edge = ->(box) { js(%(getComputedStyle(document.querySelector(#{box.to_json})).borderTopColor)) }
face = ->(box) { js(%(getComputedStyle(document.querySelector(#{box.to_json})).backgroundColor)) }

expect("each box of the invalid group says invalid") { count('#prefs_channels [data-slot="checkbox"][aria-invalid="true"]') == 3 }
expect("the valid group's boxes say nothing") { count('#prefs_interests [data-slot="checkbox"][aria-invalid]').zero? }
expect("an invalid box takes the error's red edge") { edge.call("#prefs_channels_email") == red.call }
click "#prefs_channels_email"
expect("a click checks it") { attr("#prefs_channels_email", "aria-checked") == "true" }
expect("and the checked invalid box fills red") { face.call("#prefs_channels_email") == red.call }
