# frozen_string_literal: true

# A transfer list is two panels, Selected then Available. A row's plus adds
# its option to the end of Selected and says so; its X removes it back to
# its place in the catalog. Focus goes to the button now at the moved
# row's place, or the search field when none is left. A row that cannot
# move does nothing and says why in a tooltip. The search filters both
# panels, says the count, and shows "No results" where nothing matches.
# Add all and Clear skip the rows that cannot move. The form posts the
# value in its order. A disabled list moves nothing. Inside a complex
# selector, a saved view sets the draft, Apply commits it, and a panel
# closed with Escape puts the draft back; a host's choose that carries the
# list's value with close: false commits it, and a close then keeps it.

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

columns = "astryx-transfer-list-demo-columns"
fields = "astryx-transfer-list-demo-view-fields"
channels = "astryx-transfer-list-demo-channels"
# The values a side shows, in order.
rows = lambda do |id, side|
  js(%((() => Array.from(document.querySelectorAll(#{"##{id} [data-astryx-component-transfer-list-side='#{side}']".to_json}))
    .filter((row) => !row.closest("[hidden]")).map((row) => row.getAttribute("data-astryx-component-transfer-list-row")).join(","))()))
end
button = lambda do |id, side, value|
  "##{id} [data-astryx-component-transfer-list-side='#{side}'][data-astryx-component-transfer-list-row='#{value}'] " \
    "[data-astryx-component-transfer-list-action]"
end
said = ->(id) { js(%(document.querySelector(#{"##{id} [data-slot='astryx-component-transfer-list-live']".to_json}).textContent)) }
empty = ->(id, side) { text("##{id} [data-slot='astryx-component-transfer-list-empty'][data-side='#{side}']") }
headings = lambda do |id|
  js(%((() => Array.from(document.querySelectorAll(#{"##{id} [data-slot='astryx-component-transfer-list-group']".to_json}))
    .filter((heading) => !heading.closest("[hidden]")).map((heading) => heading.textContent.trim()).join(","))()))
end
bulk = ->(id, kind) { "##{id} [data-astryx-component-transfer-list-bulk='#{kind}']" }
posted = ->(key) { js(%(new FormData(document.getElementById("astryx-transfer-list-demo-form")).getAll(#{key.to_json}).join(","))) }
focused = -> { js(%((() => { const element = document.activeElement; return element ? (element.getAttribute("aria-label") || element.id) : null })())) }
open_tip = -> { js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); return tip ? tip.textContent.trim() : null })())) }
search = "##{columns}-search"
clear_search = "##{columns} [data-slot='astryx-component-text-input-clear']"

js(%(void document.addEventListener("submit", (event) => event.preventDefault(), true)))
js(%(void (() => { window.transferChanges = []; window.selectorChanges = [];
  document.addEventListener("community--astryx-component-transfer-list:change", (event) =>
    window.transferChanges.push(event.target.id + ":" + event.detail.value.join(",")));
  document.addEventListener("community--astryx-component-complex-selector:change", (event) =>
    window.selectorChanges.push(event.detail.value)); })()))
changes = -> { js("window.transferChanges.join(' | ')") }

# A query that matches nothing comes first.
focus search
type "zzz"
expect("a query that matches nothing empties both panels and shows No results in each") do
  soon.call { rows.(columns, "selected") == "" && rows.(columns, "available") == "" } &&
    empty.(columns, "selected") == "No results" && empty.(columns, "available") == "No results"
end
expect("and says No results") { soon.call { said.(columns) == "No results" } }
click clear_search
expect("clearing the search brings every row back") { soon.call { rows.(columns, "selected") == "name,status,owner" } }

expect("the form posts the value in its order, after a blank") { posted.("columns[]") == ",name,status,owner" }
expect("Available sits in groups, the ungrouped ones first under Other") { headings.(columns) == "Other,Details,People,Dates" }

# Add and Remove.
click button.(columns, "available", "team")
expect("Add moves Team to the end of Selected") { soon.call { rows.(columns, "selected") == "name,status,owner,team" } }
expect("and says it") { soon.call { said.(columns) == "Team added. 4 items selected." } }
expect("and dispatches change with the value") { changes.() == "#{columns}:name,status,owner,team" }
expect("focus goes to the Add now in Team's place") { soon.call { focused.() == "Add Reviewer" } }
click button.(columns, "selected", "status")
expect("Remove moves Status back to its place in the catalog") do
  soon.call { rows.(columns, "available") == "notes,tags,archived,status,priority,reviewer,created,updated,due" } &&
    rows.(columns, "selected") == "name,owner,team"
end
expect("and says it") { soon.call { said.(columns) == "Status removed. 3 items selected." } }
expect("focus goes to the Remove now in Status's place") { soon.call { focused.() == "Remove Owner" } }

# A row that cannot move.
expect("Name's Remove is aria-disabled and keeps its tab stop") do
  attr(button.(columns, "selected", "name"), "aria-disabled") == "true" && attr(button.(columns, "selected", "name"), "tabindex") != "-1"
end
click button.(columns, "selected", "name")
expect("and a click on it moves nothing") { stays.call { rows.(columns, "selected") == "name,owner,team" } }
focus search
js(%(void document.querySelector(#{button.(columns, "selected", "name").to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus button.(columns, "selected", "name")
expect("its tooltip says why on keyboard focus") { soon.call { open_tip.() == "Name is always shown" } }
focus search
expect("and closes when focus leaves") { soon.call { open_tip.().nil? } }

# The search.
type "date"
expect("a search filters both panels: Selected has no match, Available its Dates") do
  soon.call { rows.(columns, "available") == "created,updated,due" } && rows.(columns, "selected") == "" &&
    empty.(columns, "selected") == "No results"
end
expect("only the Dates heading shows") { headings.(columns) == "Dates" }
expect("and says how many match") { soon.call { said.(columns) == "3 items found." } }
click clear_search
expect("an empty search shows every row again") { soon.call { rows.(columns, "selected") == "name,owner,team" } }

# Add all and Clear.
click bulk.(columns, "add-all")
expect("Add all adds every option that can move, in catalog order, and leaves Archived") do
  soon.call { rows.(columns, "selected") == "name,owner,team,status,priority,reviewer,created,updated,due,notes,tags" } &&
    rows.(columns, "available") == "archived"
end
expect("and says it") { soon.call { said.(columns) == "8 items added." } }
expect("Archived alone shows no heading, and Add all has nothing left") do
  headings.(columns) == "" && attr(bulk.(columns, "add-all"), "aria-disabled") == "true"
end
click bulk.(columns, "clear")
expect("Clear removes every option that can move and keeps Name") { soon.call { rows.(columns, "selected") == "name" } }
expect("and says it") { soon.call { said.(columns) == "10 items removed." } }
expect("Clear has nothing left") { attr(bulk.(columns, "clear"), "aria-disabled") == "true" }

# The posted order follows the moves, not the catalog.
click button.(columns, "available", "reviewer")
click button.(columns, "available", "priority")
expect("the form posts Reviewer before Priority, as they were added") { soon.call { posted.("columns[]") == ",name,reviewer,priority" } }

# Focus with no button left in the panel.
click button.(columns, "selected", "priority")
click button.(columns, "selected", "reviewer")
expect("the selected panel is down to Name") { soon.call { rows.(columns, "selected") == "name" } }
click button.(columns, "available", "notes")
expect("Notes is added") { soon.call { rows.(columns, "selected") == "name,notes" } }
focus button.(columns, "selected", "notes")
press "Enter"
expect("Enter on the last Remove that can act moves it, and focus goes to the search field") do
  soon.call { rows.(columns, "selected") == "name" && focused.() == "#{columns}-search" }
end

# A disabled list.
click button.(channels, "selected", "email")
click button.(channels, "available", "sms")
expect("a disabled list moves nothing") do
  stays.call { rows.(channels, "selected") == "email,push" && rows.(channels, "available") == "sms,slack" }
end
expect("and dispatches nothing") { !changes.().include?(channels) }
expect("and posts nothing") { js(%(document.querySelectorAll('input[name="channels[]"]').length)).zero? }
focus search
js(%(void document.querySelector(#{button.(channels, "available", "sms").to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus button.(channels, "available", "sms")
expect("its buttons say they cannot move") { soon.call { open_tip.() == "SMS cannot be moved" } }
focus search

# Inside a complex selector.
trigger = "#astryx-transfer-list-demo-view"
click trigger
expect("the selector's panel opens on the list") { soon.call { visible?("##{fields}") && rows.(fields, "selected") == "name,status,owner" } }
click text: "Ownership"
expect("a saved view's command sets the draft") { soon.call { rows.(fields, "selected") == "name,owner,team" } }
expect("with no change event") { !changes.().include?(fields) }
click button.(fields, "available", "priority")
expect("a move edits the draft") { soon.call { rows.(fields, "selected") == "name,owner,team,priority" } }
click text: "Apply"
expect("Apply commits the draft to the selector and closes it") do
  soon.call { js("window.selectorChanges.join(' | ')") == "name,owner,team,priority" && attr(trigger, "aria-expanded") == "false" }
end
expect("the trigger keeps its label") { text("#{trigger} [data-slot='astryx-component-complex-selector-text']") == "View options" }
click trigger
expect("it reopens on the committed value") { soon.call { visible?("##{fields}") && rows.(fields, "selected") == "name,owner,team,priority" } }
click button.(fields, "selected", "team")
expect("a move edits the draft again") { soon.call { rows.(fields, "selected") == "name,owner,priority" } }
press "Escape"
expect("Escape closes the panel") { soon.call { attr(trigger, "aria-expanded") == "false" } }
expect("and commits nothing") { stays.call { js("window.selectorChanges.length") == 1 } }
click trigger
expect("the draft is back on the committed value when it reopens") do
  soon.call { visible?("##{fields}") && rows.(fields, "selected") == "name,owner,team,priority" }
end

# A host's choose that carries the list's value and close: false commits
# the move with the panel left open; a close then keeps it.
click button.(fields, "available", "due")
expect("a move edits the draft once more") { soon.call { rows.(fields, "selected") == "name,owner,team,priority,due" } }
js(%(void document.getElementById(#{fields.to_json}).dispatchEvent(new CustomEvent("community--astryx-component-complex-selector:choose",
  { bubbles: true, detail: { value: "name,owner,team,priority,due", label: "5 fields", close: false } }))))
expect("a choose with the list's value and close: false commits it to the selector") do
  soon.call do
    js("window.selectorChanges.at(-1)") == "name,owner,team,priority,due" &&
      text("#{trigger} [data-slot='astryx-component-complex-selector-text']") == "5 fields"
  end
end
expect("with the panel left open") { stays.call { attr(trigger, "aria-expanded") == "true" && visible?("##{fields}") } }
press "Escape"
expect("Escape closes the panel once more") { soon.call { attr(trigger, "aria-expanded") == "false" } }
click trigger
expect("the list reopens on the value that choose committed") do
  soon.call { visible?("##{fields}") && rows.(fields, "selected") == "name,owner,team,priority,due" }
end
press "Escape"
