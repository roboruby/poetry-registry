# frozen_string_literal: true

# Each trigger sits in a level-3 heading, as the original's header does, and
# an open panel is a group named by its trigger. Returns opens on a click and
# Shipping closes on one.
trigger = ->(index) { %(document.querySelectorAll('[data-slot="collapsible-trigger"]')[#{index}]) }
panel = ->(index) { %(document.querySelectorAll('[data-slot="collapsible-content"]')[#{index}]) }
open = ->(index) { js(%(#{trigger.call(index)}.getAttribute("aria-expanded") === "true" && !#{panel.call(index)}.hidden)) }

expect("each trigger sits in a level-3 heading") do
  count('h3[data-slot="collapsible-header"] > [data-slot="collapsible-trigger"]') == 2
end
click text: "Returns"
wait 0.3
expect("a click on Returns opens it") { open.call(1) }
expect("and its panel is a group named by its trigger") do
  js(%(#{panel.call(1)}.getAttribute("role") === "group" && #{panel.call(1)}.getAttribute("aria-labelledby") === #{trigger.call(1)}.id))
end
click text: "Shipping"
wait 0.3
expect("a click on Shipping closes it") { !open.call(0) }
