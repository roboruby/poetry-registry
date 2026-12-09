# frozen_string_literal: true

# The toggle groups sit inside the strips, as the original nests them: their
# items share the strip's one Tab stop and its arrow keys (arrows move, Space
# presses), and each group takes its strip's orientation.
row = %([role="toolbar"][aria-label="Text formatting"])
column = %([role="toolbar"][aria-label="Layers"])
stops = ->(strip) { js(%(Array.from(document.querySelectorAll('#{strip} button')).filter((button) => button.tabIndex >= 0 && !button.disabled).length)) }
within = ->(strip) { js(%(document.querySelector('#{strip}').contains(document.activeElement))) }
checked = ->(value) { attr(%(#{row} [data-value="#{value}"]), "aria-checked") }

expect("each strip holds its toggle group") { count("#{row} [data-slot='toggle-group']") == 1 && count("#{column} [data-slot='toggle-group']") == 1 }
expect("and is one Tab stop, the group's items included") { stops.call(row) == 1 && stops.call(column) == 1 }
expect("each group takes its strip's orientation") do
  attr("#{row} [data-slot='toggle-group']", "data-orientation") == "horizontal" &&
    attr("#{column} [data-slot='toggle-group']", "data-orientation") == "vertical"
end

focus %(#{row} [data-value="left"])
press "ArrowRight"
expect("Right moves to Center and does not press it") { active.end_with?("Center") && checked.call("center") == "false" && checked.call("left") == "true" }
press " "
expect("Space presses it") { checked.call("center") == "true" && checked.call("left") == "false" }
2.times { press "ArrowRight" }
expect("the arrows walk on out of the group to the strip's buttons") { active.end_with?("Cut") }
press "Tab"
expect("Tab leaves the whole strip for the next one") { !within.call(row) && within.call(column) }

focus %(#{column} [data-value="bold"])
press "ArrowRight"
expect("across the vertical strip, Right does not move") { active.end_with?("Bold") }
press "ArrowDown"
expect("Down moves through its group") { active.end_with?("Italic") }
press "ArrowDown"
expect("and on to the strip's button past the separator") { active.end_with?("Underline") }
