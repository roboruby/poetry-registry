# frozen_string_literal: true

# A transfer list selector is a selector field whose panel is a transfer
# list. The immediate one commits each move at once: the trigger relabels,
# the form posts the new value and the change event fires, while the panel
# stays open; Escape closes it and keeps the move. The staged one keeps the
# moves as a draft: Cancel drops it, Escape drops it, Apply commits it and
# closes. A row that cannot move does nothing, a disabled selector opens
# nothing, and while loading no move lands. A host's value written to the
# attribute shows at once, stays through a close, and dispatches nothing.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

immediate = "astryx-transfer-list-selector-demo-immediate"
staged = "astryx-transfer-list-selector-demo-staged"
pinned = "astryx-transfer-list-selector-demo-pinned"
disabled = "astryx-transfer-list-selector-demo-disabled"

# The trigger's words, whether its panel is open, and the panel itself.
words = ->(id) { text("##{id} [data-slot='astryx-component-complex-selector-text']") }
open = ->(id) { attr("##{id}", "aria-expanded") == "true" }
panel = ->(id) { "##{attr("##{id}", "aria-controls")}" }
shown = ->(id) { js(%((() => { const panel = document.getElementById(#{attr("##{id}", "aria-controls").to_json}); return Boolean(panel && !panel.hidden && panel.getBoundingClientRect().height > 0) })())) }
# The values a side of the selector's list shows, in order.
rows = lambda do |id, side|
  js(%((() => Array.from(document.querySelectorAll(#{"##{id}-list [data-astryx-component-transfer-list-side='#{side}']".to_json}))
    .filter((row) => !row.closest("[hidden]")).map((row) => row.getAttribute("data-astryx-component-transfer-list-row")).join(","))()))
end
button = lambda do |id, side, value|
  "##{id}-list [data-astryx-component-transfer-list-side='#{side}'][data-astryx-component-transfer-list-row='#{value}'] " \
    "[data-astryx-component-transfer-list-action]"
end
posted = ->(key) { js(%(new FormData(document.getElementById("astryx-transfer-list-selector-demo")).getAll(#{key.to_json}).join(","))) }
focus_inside = ->(id) { js(%(document.getElementById(#{attr("##{id}", "aria-controls").to_json}).contains(document.activeElement))) }
changes = -> { js("window.selectorChanges.join(' | ')") }

js(%(void document.addEventListener("submit", (event) => event.preventDefault(), true)))
js(%(void (() => { window.selectorChanges = [];
  document.addEventListener("community--astryx-component-transfer-list-selector:change", (event) =>
    window.selectorChanges.push(event.target.querySelector('[role="combobox"]').id.replace("astryx-transfer-list-selector-demo-", "") +
      ":" + event.detail.value.join(","))); })()))

# The staged selector's search: a query that matches nothing comes first.
click "##{staged}"
expect("the staged selector opens on its list") { soon.call { open.(staged) && shown.(staged) && rows.(staged, "selected") == "name,status" } }
expect("with Cancel and Apply in its footer") do
  count("#{panel.(staged)} [data-slot='astryx-component-transfer-list-selector-footer'] button") == 2
end
focus "##{staged}-list-search"
type "zzz"
expect("a query that matches nothing empties both panels") do
  soon.call { rows.(staged, "selected") == "" && rows.(staged, "available") == "" }
end
click "##{staged}-list [data-slot='astryx-component-text-input-clear']"
expect("clearing it brings every row back") { soon.call { rows.(staged, "selected") == "name,status" } }

# Staged: Add, then Cancel.
click button.(staged, "available", "owner")
expect("Add moves Owner into the draft") { soon.call { rows.(staged, "selected") == "name,status,owner" } }
expect("the trigger keeps the committed count") { words.(staged) == "2 selected" }
expect("the form keeps the committed value") { posted.("report_fields[]") == ",name,status" }
expect("and nothing is committed") { changes.() == "" }
click "#{panel.(staged)} [data-slot='astryx-component-transfer-list-selector-footer'] button[data-astryx-component-complex-selector-close]"
expect("Cancel closes the panel") { soon.call { !open.(staged) } }
expect("and commits nothing") { stays.call { changes.() == "" && words.(staged) == "2 selected" } }
click "##{staged}"
expect("the draft is gone when it reopens") { soon.call { open.(staged) && rows.(staged, "selected") == "name,status" } }

# Staged: Add, then Apply.
click button.(staged, "available", "owner")
click button.(staged, "available", "team")
expect("two moves edit the draft") { soon.call { rows.(staged, "selected") == "name,status,owner,team" } }
click "#{panel.(staged)} [data-slot='astryx-component-transfer-list-selector-footer'] button[data-astryx-component-complex-selector-apply]"
expect("Apply closes the panel") { soon.call { !open.(staged) } }
expect("and the trigger reads 4 selected") { soon.call { words.(staged) == "4 selected" } }
expect("the form posts the applied value in its order") { posted.("report_fields[]") == ",name,status,owner,team" }
expect("the change event carries { value }") { changes.() == "staged:name,status,owner,team" }

# Staged: a draft closed with Escape is dropped; an unchanged Apply commits nothing.
click "##{staged}"
expect("it reopens on the applied value") { soon.call { open.(staged) && rows.(staged, "selected") == "name,status,owner,team" } }
click button.(staged, "selected", "status")
expect("Remove edits the draft") { soon.call { rows.(staged, "selected") == "name,owner,team" } }
press "Escape"
expect("Escape closes the panel") { soon.call { !open.(staged) } }
click "##{staged}"
expect("and the draft is gone when it reopens") { soon.call { open.(staged) && rows.(staged, "selected") == "name,status,owner,team" } }
click "#{panel.(staged)} [data-slot='astryx-component-transfer-list-selector-footer'] button[data-astryx-component-complex-selector-apply]"
expect("an unchanged Apply closes the panel") { soon.call { !open.(staged) } }
expect("and commits nothing") { stays.call { changes.() == "staged:name,status,owner,team" } }

# Immediate: each move commits with the panel left open.
click "##{immediate}"
expect("the immediate selector opens on its list") do
  soon.call { open.(immediate) && shown.(immediate) && rows.(immediate, "selected") == "name,status" }
end
expect("with no footer") { count("#{panel.(immediate)} [data-slot='astryx-component-transfer-list-selector-footer']").zero? }
click button.(immediate, "available", "owner")
expect("Add moves Owner into Selected") { soon.call { rows.(immediate, "selected") == "name,status,owner" } }
expect("the trigger reads 3 visible fields at once") { soon.call { words.(immediate) == "3 visible fields" } }
expect("with the panel still open") { stays.call { open.(immediate) && shown.(immediate) } }
expect("and focus still inside it") { focus_inside.(immediate) }
expect("the form posts the new value") { posted.("visible_fields[]") == ",name,status,owner" }
expect("the change event carries { value }") { changes.().end_with?(" | immediate:name,status,owner") }
press "Escape"
expect("Escape closes the panel") { soon.call { !open.(immediate) } }
expect("and keeps the move") do
  stays.call { words.(immediate) == "3 visible fields" && posted.("visible_fields[]") == ",name,status,owner" }
end
click "##{immediate}"
expect("it reopens on the committed value") { soon.call { open.(immediate) && rows.(immediate, "selected") == "name,status,owner" } }
click "##{immediate}-list [data-astryx-component-transfer-list-bulk='clear']"
expect("Clear commits at once too") do
  soon.call { rows.(immediate, "selected") == "" && words.(immediate) == "0 visible fields" && posted.("visible_fields[]") == "" }
end
expect("with its change event") { changes.().end_with?(" | immediate:") }

# While loading, no move lands.
js(%(void document.getElementById(#{immediate.to_json}).closest('[data-slot="astryx-component-transfer-list-selector"]')
  .setAttribute("data-community--astryx-component-transfer-list-selector-loading-value", "true")))
wait 0.2
click "##{immediate}-list [data-astryx-component-transfer-list-bulk='add-all']"
expect("while loading, Add all moves nothing") { stays.call { rows.(immediate, "selected") == "" && words.(immediate) == "0 visible fields" } }
press "Escape"
expect("Escape closes the panel") { soon.call { !open.(immediate) } }

# A host writes the committed value: it shows at once, with no change event.
js(%(void document.getElementById(#{immediate.to_json}).closest('[data-slot="astryx-component-transfer-list-selector"]')
  .setAttribute("data-community--astryx-component-transfer-list-selector-value-value", '["owner","name"]')))
expect("a host's value relabels the trigger and posts at once") do
  soon.call { words.(immediate) == "2 visible fields" && posted.("visible_fields[]") == ",owner,name" }
end
expect("with no change event") { stays.call { changes.().end_with?(" | immediate:") } }
click "##{immediate}"
expect("the list opens on the host's value") { soon.call { open.(immediate) && rows.(immediate, "selected") == "owner,name" } }
press "Escape"
expect("Escape closes the panel once more") { soon.call { !open.(immediate) } }
click "##{immediate}"
expect("and it reopens on the host's value, now the committed one") do
  soon.call { open.(immediate) && rows.(immediate, "selected") == "owner,name" }
end
press "Escape"
expect("Escape closes it again") { soon.call { !open.(immediate) } }

# A row that cannot move.
click "##{pinned}"
expect("the third selector opens") { soon.call { open.(pinned) && rows.(pinned, "selected") == "name,status" } }
expect("Name's Remove is aria-disabled") { attr(button.(pinned, "selected", "name"), "aria-disabled") == "true" }
click button.(pinned, "selected", "name")
expect("and a click on it moves nothing") { stays.call { rows.(pinned, "selected") == "name,status" && words.(pinned) == "2 selected" } }
click button.(pinned, "selected", "status")
expect("Status can still be removed, and the trigger follows") do
  soon.call { rows.(pinned, "selected") == "name" && words.(pinned) == "1 selected" }
end
press "Escape"
expect("Escape closes it") { soon.call { !open.(pinned) } }

# A disabled selector.
click "##{disabled}"
expect("a disabled selector opens nothing") { stays.call { attr("##{disabled}", "aria-expanded") != "true" } }
expect("and posts nothing") { posted.("export_fields[]") == "" }
