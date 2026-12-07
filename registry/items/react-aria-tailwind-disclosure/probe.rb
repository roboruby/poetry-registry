# frozen_string_literal: true

# Each trigger sits in a level-3 heading, as the original's header does, and
# an open panel is a group named by its trigger. Gift cards is disabled: a
# click on it opens nothing.
trigger = ->(index) { %(document.querySelectorAll('[data-slot="collapsible-trigger"]')[#{index}]) }
panel = ->(index) { %(document.querySelectorAll('[data-slot="collapsible-content"]')[#{index}]) }
open = ->(index) { js(%(#{trigger.call(index)}.getAttribute("aria-expanded") === "true" && !#{panel.call(index)}.hidden)) }

expect("each trigger sits in a level-3 heading") do
  count('h3[data-slot="collapsible-header"] > [data-slot="collapsible-trigger"]') == 3
end
click text: "Returns"
wait 0.3
expect("a click on Returns opens it") { open.call(1) }
expect("and its panel is a group named by its trigger") do
  js(%(#{panel.call(1)}.getAttribute("role") === "group" && #{panel.call(1)}.getAttribute("aria-labelledby") === #{trigger.call(1)}.id))
end
expect("Gift cards' trigger is disabled") { js(%(#{trigger.call(2)}.disabled)) }
click text: "Gift cards"
wait 0.3
expect("and a click on it opens nothing") { !open.call(2) }
