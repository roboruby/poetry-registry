# frozen_string_literal: true

# The first poll picks one option at a time and its button waits for a
# pick; the arrow keys, Home and End move between the options and wrap; the
# vote locks the options and shows the shares the server rendered. The
# third poll takes up to three and disables the rest at three.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))

single = "#choice-poll-single"
option = ->(poll, value) { %(#{poll} [data-slot="cult-ui-choice-poll-option"][data-value="#{value}"]) }
button = ->(poll) { %(#{poll} [data-slot="cult-ui-choice-poll-submit"] button) }
disabled = ->(selector) { js(%(document.querySelector(#{selector.to_json}).disabled)) }
chosen = ->(poll) { js(%([...document.querySelectorAll('#{poll} [aria-selected="true"]')].map((o) => o.dataset.value))) }

expect("Submit Vote waits for a pick") { disabled.call(button.call(single)) }
click option.call(single, "slack")
expect("a click chooses Slack") { attr(option.call(single, "slack"), "aria-selected") == "true" }
expect("and shows it chosen at once") { attr(option.call(single, "slack"), "data-state") == "selected" }
expect("and enables Submit Vote") { !disabled.call(button.call(single)) }
click option.call(single, "slack")
expect("a second click clears it") { attr(option.call(single, "slack"), "aria-selected") == "false" }
expect("and Submit Vote waits again") { disabled.call(button.call(single)) }
click option.call(single, "notion")
click option.call(single, "github")
expect("one pick at a time: GitHub replaces Notion") { chosen.call(single) == [ "github" ] }

focus option.call(single, "github")
press "ArrowDown"
expect("ArrowDown moves to Google Drive") { js("document.activeElement.dataset.value") == "google-drive" }
press "ArrowRight"
expect("and past the last option wraps to Slack") { js("document.activeElement.dataset.value") == "slack" }
press "ArrowUp"
expect("ArrowUp wraps back to Google Drive") { js("document.activeElement.dataset.value") == "google-drive" }
press "Home"
expect("Home moves to Slack") { js("document.activeElement.dataset.value") == "slack" }
press "End"
expect("End moves to Google Drive") { js("document.activeElement.dataset.value") == "google-drive" }
press "Enter"
expect("Enter chooses the focused option") { chosen.call(single) == [ "google-drive" ] }

percentages = %(#{single} [data-slot="cult-ui-choice-poll-percentage"])
footer = %(#{single} [data-slot="cult-ui-choice-poll-footer"])
expect("the shares are hidden before the vote") { !visible?(percentages) && !visible?(footer) }
click button.call(single)
expect("the vote shows each share the server rendered") do
  js(%([...document.querySelectorAll('#{percentages}')].map((p) => p.checkVisibility() && p.textContent))) == %w[35% 28% 23% 14%]
end
expect("and the bar behind GitHub grows to its 23%") do
  js(%((() => { const row = document.querySelector('#{option.call(single, "github")}');
    const bar = row.querySelector('[data-slot="cult-ui-choice-poll-progress"]');
    return Math.abs(bar.getBoundingClientRect().width - row.clientWidth * 0.23) < 1 })()))
end
expect("every option turns voted and locked") do
  js(%([...document.querySelectorAll('#{single} [role="option"]')].every((o) => o.disabled && o.dataset.state === "voted")))
end
expect("the footer counts 677 votes and says You voted") { visible?(footer) && text(footer).split.join(" ") == "677 votes You voted" }
expect("the submit row is gone") { !visible?(%(#{single} [data-slot="cult-ui-choice-poll-submit"])) }
click option.call(single, "slack")
expect("a click on a locked option changes nothing") { chosen.call(single) == [ "google-drive" ] }

multiple = "#choice-poll-multiple"
expect("Submit waits for a pick") { disabled.call(button.call(multiple)) && text(button.call(multiple)).strip == "Submit" }
%w[slack notion github].each { |value| click option.call(multiple, value) }
expect("three picks are all kept") { chosen.call(multiple) == %w[slack notion github] }
expect("and the button counts them") { text(button.call(multiple)).strip == "Submit (3 selected)" }
expect("the other three are disabled at the limit of three") do
  js(%([...document.querySelectorAll('#{multiple} [role="option"]:disabled')].map((o) => o.dataset.value))) == %w[google-drive dropbox supabase]
end
click option.call(multiple, "dropbox")
expect("a click on a disabled option adds nothing") { chosen.call(multiple) == %w[slack notion github] }
click option.call(multiple, "notion")
expect("a second click removes Notion") { chosen.call(multiple) == %w[slack github] }
expect("and frees the others") { js(%(document.querySelectorAll('#{multiple} [role="option"]:disabled').length)) == 0 }
expect("and the count follows") { text(button.call(multiple)).strip == "Submit (2 selected)" }
