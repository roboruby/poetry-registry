# frozen_string_literal: true

# The first card holds three responses and opens on the second. Next and
# previous stop at the ends, where each is disabled, and a click on a
# disabled one changes nothing. The card with one response has no row.
slot = "assistant-ui-elements-message-branches"
counter = "[data-slot=\"#{slot}-counter\"]"
previous = "[data-slot=\"#{slot}-previous\"]"
following = "[data-slot=\"#{slot}-next\"]"
disabled = ->(button) { js(%(document.querySelector('#{button}').disabled)) }

expect("one row of buttons: the card with a single response draws none") { count("[data-slot=\"#{slot}-nav\"]") == 1 }
expect("it opens on the second of three, both buttons live") { text(counter) == "2 / 3" && !disabled.call(previous) && !disabled.call(following) }
click following
expect("next shows the third and is disabled there") { text(counter) == "3 / 3" && disabled.call(following) && !disabled.call(previous) }
click following
expect("a click on the disabled next does not wrap round to the first") { text(counter) == "3 / 3" }
2.times { click previous }
expect("previous twice shows the first and is disabled there") { text(counter) == "1 / 3" && disabled.call(previous) && !disabled.call(following) }
click previous
expect("a click on the disabled previous does not wrap round to the last") { text(counter) == "1 / 3" }
click following
expect("next is live again and shows the second") { text(counter) == "2 / 3" && !disabled.call(previous) }
