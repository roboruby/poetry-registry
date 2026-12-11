# frozen_string_literal: true

# The inline poll: Submit Vote waits for a pick; the arrow keys, Home and
# End move between the options and wrap; a pick and Submit run the phases
# (Submitting..., the results with the person's vote counted in, the
# thank-you, the results again) and the vote event carries the pick. The
# popover opens above its trigger with focus inside, Escape returns focus
# to the trigger, and a vote there closes it. The dialog takes focus on its
# first option, Cancel closes it, and a vote there closes it with its pill
# at 100. Each delayed state is polled with a deadline.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
read = ->(code) { js("(() => { #{code} })()") }
recorder = 'window.pollEvents = []; for (const name of ["change", "vote"]) { document.addEventListener(' \
           '`community--cult-ui-poll-widget:${name}`, (event) => window.pollEvents.push([name, event.target.id, event.detail.value])) }'
read.call(recorder)

inline = "#poll-widget-inline"
frame = ->(scope) { %(#{scope} [data-slot="cult-ui-poll-widget-content"]) }
option = ->(scope, value) { %(#{scope} [data-slot="cult-ui-poll-widget-option"][data-value="#{value}"]) }
submit = ->(scope) { %(#{scope} [data-cult-ui-poll-widget-submit]) }
disabled = ->(selector) { read.call(%(return document.querySelector(#{selector.to_json})?.disabled)) }
phase = ->(scope) { read.call(%(return document.querySelector(#{frame.call(scope).to_json})?.dataset.phase)) }
shares = lambda do |scope|
  read.call(%(return [...document.querySelectorAll('#{scope} [data-slot="cult-ui-poll-widget-percentage"]')].map((p) => p.checkVisibility() ? p.textContent : null)))
end
words = ->(selector) { read.call(%(const e = document.querySelector(#{selector.to_json}); return e && e.checkVisibility({ visibilityProperty: true }) ? e.innerText.replace(/\\s+/g, " ").trim() : null)) }

expect("Submit Vote waits for a pick") { disabled.call(submit.call(inline)) }
click submit.call(inline)
expect("and a click on it while it waits starts nothing") { phase.call(inline) == "idle" }

focus option.call(inline, "speed")
press "ArrowDown"
expect("ArrowDown moves to Better DX") { js("document.activeElement.dataset.value") == "dx" }
press "ArrowRight"
press "ArrowDown"
expect("and past the last option wraps to Faster builds") { js("document.activeElement.dataset.value") == "speed" }
press "ArrowUp"
expect("ArrowUp wraps back to Clearer docs") { js("document.activeElement.dataset.value") == "docs" }
press "Home"
expect("Home moves to Faster builds") { js("document.activeElement.dataset.value") == "speed" }
press "End"
expect("End moves to Clearer docs") { js("document.activeElement.dataset.value") == "docs" }

click option.call(inline, "dx")
expect("a click chooses Better DX and shows it at once") { attr(option.call(inline, "dx"), "aria-selected") == "true" && attr(option.call(inline, "dx"), "data-state") == "selected" }
click option.call(inline, "dx")
expect("a second click clears it") { attr(option.call(inline, "dx"), "aria-selected") == "false" }
click option.call(inline, "speed")
expect("Faster builds chosen enables Submit Vote") { !disabled.call(submit.call(inline)) }
expect("the shares are hidden before the vote, the total reads 99 votes") do
  shares.call(inline).compact.empty? && words.call(%(#{inline} [data-cult-ui-poll-widget-total-text])) == "99 votes"
end

click submit.call(inline)
expect("Submit swaps its words for Submitting...") do
  soon.call(0.35) { words.call(%(#{submit.call(inline)} [data-face="loading"])) == "Submitting..." && !words.call(%(#{submit.call(inline)} [data-face="words"])) }
end
expect("the results show 42%, 28% and 30% once the vote is in") { soon.call(2) { shares.call(inline) == %w[42% 28% 30%] } }
expect("every option locks and Faster builds keeps its check") do
  read.call(%(return [...document.querySelectorAll('#{inline} [role="option"]')].every((o) => o.disabled && o.dataset.state === "voted"))) &&
    read.call(%(return document.querySelector('#{option.call(inline, "speed")} [data-slot="cult-ui-poll-widget-indicator"] svg').checkVisibility()))
end
expect("the bar behind Faster builds reaches its 42%") do
  soon.call(2) do
    read.call(%(const row = document.querySelector('#{option.call(inline, "speed")}');
      const bar = row.querySelector('[data-slot="cult-ui-poll-widget-progress"]');
      return Math.abs(bar.getBoundingClientRect().width - row.getBoundingClientRect().width * 0.42) < 2))
  end
end
expect("the total reads 100 votes beside You voted") do
  words.call(%(#{inline} [data-slot="cult-ui-poll-widget-results"])) == "100 votes You voted"
end
expect("the submit row is gone") { !read.call(%(return document.querySelector('#{inline} [data-slot="cult-ui-poll-widget-submit"]').checkVisibility())) }
expect("the vote event carries speed on the root") { js("JSON.stringify(window.pollEvents.filter((e) => e[0] === 'vote'))") == %([["vote","poll-widget-inline","speed"]]) }
expect("the thank-you replaces the poll") do
  soon.call(4) { phase.call(inline) == "success" && !read.call(%(return document.querySelector('#{inline} [data-slot="cult-ui-poll-widget-poll"]').checkVisibility())) }
end
expect("and reads Thanks for voting!, the pick and 100 total votes") do
  words.call(%(#{inline} [data-slot="cult-ui-poll-widget-success-text"])) ==
    "Thanks for voting! Your vote has been recorded You voted for: Faster builds 100 total votes"
end
expect("then the results come back") do
  soon.call(3) { phase.call(inline) == "results" && shares.call(inline) == %w[42% 28% 30%] && !words.call(%(#{inline} [data-slot="cult-ui-poll-widget-success"])) }
end

popover = "#poll-widget-popover"
trigger = %(#{popover} [data-slot="popover-trigger"])
panel_id = attr(trigger, "aria-controls")
panel = "##{panel_id}"
js(%(document.querySelector(#{trigger.to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
expect("the popover's trigger reads Open poll with 99 in its pill") { text(trigger) == "Open poll 99" }
click trigger
expect("the trigger opens the popover") { soon.call(2) { read.call(%(return document.getElementById(#{panel_id.to_json})?.checkVisibility())) } }
expect("above its trigger") do
  read.call(%(return document.getElementById(#{panel_id.to_json}).getBoundingClientRect().bottom <= document.querySelector(#{trigger.to_json}).getBoundingClientRect().top))
end
expect("with focus on its first option") { soon.call(1) { js("document.activeElement?.dataset?.value") == "speed" && read.call(%(return document.getElementById(#{panel_id.to_json}).contains(document.activeElement))) } }
press "Escape"
expect("Escape closes it") { soon.call(2) { !read.call(%(return document.getElementById(#{panel_id.to_json})?.checkVisibility())) } }
expect("and returns focus to the trigger") { soon.call(1) { read.call(%(return document.activeElement === document.querySelector(#{trigger.to_json}))) } }
click trigger
soon.call(2) { read.call(%(return document.getElementById(#{panel_id.to_json})?.checkVisibility())) }
click option.call(panel, "docs")
click submit.call(panel)
expect("a vote in the popover shows its results") { soon.call(2) { shares.call(panel) == %w[41% 28% 31%] } }
expect("then the popover closes") { soon.call(6) { !read.call(%(return document.getElementById(#{panel_id.to_json})?.checkVisibility())) } }
expect("with its pill at 100") { soon.call(1) { text(%(#{popover} [data-slot="cult-ui-poll-widget-count"])) == "100" } }

dialog = "#poll-widget-dialog"
opener = %(#{dialog} [data-slot="dialog"] > button)
js(%(document.querySelector(#{opener.to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
open = -> { read.call(%(return document.querySelector('#{dialog} dialog').open)) }
click opener
expect("the trigger opens the dialog") { soon.call(2) { open.call } }
expect("with focus on its first option") { soon.call(1) { js("document.activeElement?.dataset?.value") == "speed" } }
click text: "Cancel"
expect("Cancel closes it") { soon.call(2) { !open.call } }
click opener
soon.call(2) { open.call }
click option.call(dialog, "dx")
click submit.call(dialog)
expect("a vote in the dialog shows its results and drops its footer") do
  soon.call(2) { shares.call(dialog) == %w[41% 29% 30%] && !read.call(%(return document.querySelector('#{dialog} [data-slot="dialog-footer"]').checkVisibility())) }
end
expect("then the dialog closes") { soon.call(6) { !open.call } }
expect("with its pill at 100") { soon.call(1) { text(%(#{dialog} [data-slot="cult-ui-poll-widget-count"])) == "100" } }
