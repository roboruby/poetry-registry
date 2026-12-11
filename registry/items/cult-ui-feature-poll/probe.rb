# frozen_string_literal: true

# The second poll shows its shares before a vote; a click chooses an option
# and a second click clears it; arrow keys, Home and End move between the
# options; Submit Vote locks them and says "You voted". The third poll takes
# up to two, disables the rest at two and counts them on its button.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))

basic = "#feature-poll-basic"
results = "#feature-poll-results"
multiple = "#feature-poll-multiple"
option = ->(poll, value) { %(#{poll} [data-slot="cult-ui-feature-poll-option"][data-value="#{value}"]) }
button = ->(poll) { %(#{poll} [data-slot="cult-ui-feature-poll-submit"] button) }
disabled = ->(selector) { js(%(document.querySelector(#{selector.to_json}).disabled)) }
chosen = ->(poll) { js(%([...document.querySelectorAll('#{poll} [aria-selected="true"]')].map((o) => o.dataset.value))) }
active = -> { js("document.activeElement.dataset.value") }
until_true = lambda do |&check|
  deadline = Time.now + 3
  ok = check.call
  until ok || Time.now > deadline
    wait 0.1
    ok = check.call
  end
  ok
end

expect("the basic poll has no percentages, footer or button") do
  count(%(#{basic} [data-slot="cult-ui-feature-poll-percentage"])).zero? && count(%(#{basic} [data-slot="cult-ui-feature-poll-footer"])).zero? &&
    count(button.call(basic)).zero?
end
expect("a description sits under each option") { count(%(#{basic} [data-slot="cult-ui-feature-poll-option-description"])) == 4 }

percentages = %(#{results} [data-slot="cult-ui-feature-poll-percentage"])
tracks = %(#{results} [data-slot="cult-ui-feature-poll-track"])
footer = %(#{results} [data-slot="cult-ui-feature-poll-footer"])
confirmation = %(#{results} [data-slot="cult-ui-feature-poll-confirmation"])
shown = ->(selector) { js(%([...document.querySelectorAll('#{selector}')].map((p) => p.checkVisibility() && p.textContent.trim()))) }
expect("the shares show before any vote") { shown.call(percentages) == %w[36% 24% 25% 15%] }
expect("and so do the tracks and the footer") do
  js(%([...document.querySelectorAll('#{tracks}')].every((t) => t.checkVisibility()))) && text(footer).split.join(" ") == "118 votes"
end
expect("but not You voted") { !visible?(confirmation) }
expect("the bar behind Faster builds is already 36% wide") do
  js(%((() => { const row = document.querySelector('#{option.call(results, "speed")}');
    const bar = row.querySelector('[data-slot="cult-ui-feature-poll-progress"]');
    return Math.abs(bar.getBoundingClientRect().width - row.clientWidth * 0.36) < 1 })()))
end
expect("Submit Vote waits for a pick") { disabled.call(button.call(results)) }
click option.call(results, "speed")
expect("a click chooses Faster builds") { attr(option.call(results, "speed"), "aria-selected") == "true" }
expect("and enables Submit Vote") { !disabled.call(button.call(results)) }
click option.call(results, "speed")
expect("a second click clears it") { chosen.call(results) == [] && disabled.call(button.call(results)) }
click option.call(results, "dx")
click option.call(results, "docs")
expect("one pick at a time: Clearer docs replaces Better DX") { chosen.call(results) == [ "docs" ] }

focus option.call(results, "docs")
press "ArrowDown"
expect("ArrowDown moves to Accessibility") { active.call == "a11y" }
press "ArrowDown"
expect("and past the last option wraps to Faster builds") { active.call == "speed" }
press "ArrowUp"
expect("ArrowUp wraps back to Accessibility") { active.call == "a11y" }
press "Home"
expect("Home moves to Faster builds") { active.call == "speed" }
press "End"
expect("End moves to Accessibility") { active.call == "a11y" }
press "Enter"
expect("Enter chooses the focused option") { chosen.call(results) == [ "a11y" ] }

click button.call(results)
expect("the vote locks every option in its voted look") do
  until_true.call { js(%([...document.querySelectorAll('#{results} [role="option"]')].every((o) => o.disabled && o.dataset.state === "voted"))) }
end
expect("the footer says You voted") { until_true.call { visible?(confirmation) && text(footer).split.join(" ") == "118 votes You voted" } }
expect("the submit row is gone") { !visible?(%(#{results} [data-slot="cult-ui-feature-poll-submit"])) }
click option.call(results, "speed")
expect("a click on a locked option changes nothing") { chosen.call(results) == [ "a11y" ] }

expect("the third poll shows its shares and no tracks") do
  shown.call(%(#{multiple} [data-slot="cult-ui-feature-poll-percentage"])) == %w[36% 24% 25% 15%] &&
    count(%(#{multiple} [data-slot="cult-ui-feature-poll-track"])).zero?
end
expect("Submit waits for a pick") { disabled.call(button.call(multiple)) && text(button.call(multiple)).strip == "Submit" }
%w[speed dx].each { |value| click option.call(multiple, value) }
expect("two picks are kept") { chosen.call(multiple) == %w[speed dx] }
expect("and the button counts them") { text(button.call(multiple)).strip == "Submit (2 selected)" }
expect("the other two are disabled at the limit") do
  js(%([...document.querySelectorAll('#{multiple} [role="option"]:disabled')].map((o) => o.dataset.value))) == %w[docs a11y]
end
click option.call(multiple, "docs")
expect("a click on a disabled option adds nothing") { chosen.call(multiple) == %w[speed dx] }
click option.call(multiple, "dx")
expect("a second click removes Better DX") { chosen.call(multiple) == %w[speed] }
expect("and frees the others") { js(%(document.querySelectorAll('#{multiple} [role="option"]:disabled').length)) == 0 }
expect("and the count follows") { text(button.call(multiple)).strip == "Submit (1 selected)" }
