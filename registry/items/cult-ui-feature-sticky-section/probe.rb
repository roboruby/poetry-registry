# frozen_string_literal: true

# The first trigger is active on load; a click on Summary marks it and brings
# its panel to the top of the window; scrolling to the second panel marks
# Details; Tab reaches a trigger and Enter acts on it.
active = -> { js(%([...document.querySelectorAll('[data-slot="cult-ui-feature-sticky-section-trigger"][aria-current="true"]')].map((t) => t.textContent.trim()))) }
panel_top = ->(index) { js(%(document.querySelector('[data-slot="cult-ui-feature-sticky-section-panel"][data-index="#{index}"]').getBoundingClientRect().top)) }
scroll_to_panel = ->(index) { js(%(document.querySelector('[data-slot="cult-ui-feature-sticky-section-panel"][data-index="#{index}"]').scrollIntoView({ block: "start", behavior: "instant" }))) }
wait_for = lambda do |&check|
  deadline = Time.now + 5
  sleep 0.1 until check.call || Time.now > deadline
  check.call
end

expect("the first trigger is active on load") { active.call == [ "Overview" ] }
js(%(window.scrollTo(0, 0)))

click text: "Summary"
expect("a click on Summary marks it at once") { active.call == [ "Summary" ] }
expect("and brings its panel to the top of the window, or the page to its end") { wait_for.call { panel_top.call(2).abs < 4 || js("innerHeight + scrollY >= document.documentElement.scrollHeight - 2") } }
sleep 1.0
expect("the mark stays on Summary once the hold ends") { active.call == [ "Summary" ] }

scroll_to_panel.call(1)
expect("scrolling to the second panel marks Details") { wait_for.call { active.call == [ "Details" ] } }

js(%(window.scrollTo(0, 0)))
expect("scrolling back marks Overview") { wait_for.call { active.call == [ "Overview" ] } }

js(%(document.querySelector('[data-slot="cult-ui-feature-sticky-section-trigger"]').scrollIntoView({ block: "center" })))
focus '[data-slot="cult-ui-feature-sticky-section-trigger"]'
press "Tab"
expect("Tab reaches the next trigger") { js("document.activeElement.textContent.trim()") == "Details" }
press "Enter"
expect("Enter on it marks Details") { active.call == [ "Details" ] }
expect("and brings its panel to the top") { wait_for.call { panel_top.call(1).abs < 4 } }
