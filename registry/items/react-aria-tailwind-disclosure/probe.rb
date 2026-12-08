# frozen_string_literal: true

# Each trigger sits in a level-3 heading, as the original's header does, and
# an open panel is a group named by its trigger. Gift cards is disabled: a
# click on it opens nothing. The DisclosureGroup below them is an accordion
# in the same look: opening one section closes the open one, and a second
# click closes it too.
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

section = ->(value) { %(document.querySelector('[data-slot="accordion-item"][data-value="#{value}"]')) }
expanded = ->(value) { js(%(#{section.call(value)}.querySelector('[data-slot="accordion-trigger"]').getAttribute("aria-expanded") === "true")) }
chevron = ->(value) { js(%(getComputedStyle(#{section.call(value)}.querySelector('[data-slot="accordion-trigger"] > svg')).rotate)) }

expect("the group's triggers sit in level-3 headings") do
  count('h3[data-slot="accordion-header"] > [data-slot="accordion-trigger"]') == 3
end
expect("Personal information starts open, its chevron pointing down") { expanded.call("personal") && chevron.call("personal") == "0deg" }
expect("a closed section's chevron points right, before its title") do
  chevron.call("billing") == "-90deg" &&
    js(%(#{section.call("billing")}.querySelector("svg").getBoundingClientRect().left < #{section.call("billing")}.querySelector('[data-slot="accordion-trigger"]').getBoundingClientRect().left + 24))
end
click text: "Billing address"
wait 0.4
expect("opening Billing address closes Personal information") { expanded.call("billing") && !expanded.call("personal") }
click text: "Billing address"
wait 0.4
expect("a second click closes it, leaving every section closed") { !expanded.call("billing") && !expanded.call("personal") }
expect("Company details is disabled") { js(%(#{section.call("company")}.querySelector('[data-slot="accordion-trigger"]').disabled)) }
click text: "Company details"
wait 0.3
expect("and a click on it opens nothing") { !expanded.call("company") }
focus %([data-slot="accordion-item"][data-value="personal"] [data-slot="accordion-trigger"])
press "Enter"
wait 0.4
expect("Enter on a focused trigger opens its section") { expanded.call("personal") }
