# frozen_string_literal: true

# Notify me by carries an error: Poetry marks each of its boxes invalid, and
# the restyle draws the red edge on that state, then a red fill once a box
# is checked. Disabled and invalid keeps the disabled look, as the
# original's disabled state wins over its invalid one.
red = -> { js(%(getComputedStyle(document.querySelector('#prefs_channels ~ [data-slot="field-error"]')).color)) }
edge = ->(box) { js(%(getComputedStyle(document.querySelector(#{box.to_json})).borderTopColor)) }
face = ->(box) { js(%(getComputedStyle(document.querySelector(#{box.to_json})).backgroundColor)) }

expect("each box of the invalid group says invalid") { count('#prefs_channels [data-slot="checkbox"][aria-invalid="true"]') == 3 }
expect("the valid group's boxes say nothing") { count('#prefs_sports [data-slot="checkbox"][aria-invalid]').zero? }
expect("an invalid box takes the error's red edge") { edge.call("#prefs_channels_email") == red.call }
expect("a disabled invalid box keeps the disabled edge") do
  attr("#prefs_locked_email", "aria-invalid") == "true" && edge.call("#prefs_locked_email") != red.call
end
click "#prefs_channels_email"
expect("a click checks it") { attr("#prefs_channels_email", "aria-checked") == "true" }
expect("and the checked invalid box fills red") { face.call("#prefs_channels_email") == red.call }
