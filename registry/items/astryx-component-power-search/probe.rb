# frozen_string_literal: true

# The power search's behaviour: a query that matches nothing opens the list
# on its empty text; focus lists the fields and typing filters them; choosing
# a field opens the editor with focus in the value, Apply disabled until a
# value, and Apply adds a token with the right text, the posted JSON and the
# change event; a click on a token edits it (a new enum value saves at
# once, a new operator keeps the value); Delete, the X, Escape (focus back
# to the input), Backspace and Clear all (keeping a read-only filter); the
# content search row; the number, date, time and list editors each have a
# named control; a disabled field opens nothing.
field = ->(name) { "astryx-power-search-demo-#{name}" }
input = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-power-search"]:has(##{field.call(name)})) }
menu = ->(name) { "##{field.call(name)}-menu" }
token = ->(name) { "#{root.call(name)} .astryx-component-power-search-box > [data-slot='astryx-component-token']" }
tokens = lambda do |name|
  js("Array.from(document.querySelectorAll(#{token.call(name).to_json})).map((each) => " \
     "each.querySelector(\"[data-slot='astryx-component-token-label']\").textContent)")
end
seen = lambda do |name|
  js("Array.from(document.querySelectorAll(#{token.call(name).to_json})).map((each) => " \
     "each.querySelector(\"[data-slot='astryx-component-power-search-token-text']\").innerText.replace(/\\s+/g, ' ').trim())")
end
posted = lambda do |name|
  raw = js(%(document.querySelector(#{"#{root.call(name)} input[type='hidden'][data-slot='astryx-component-power-search-value']".to_json})?.value))
  raw && JSON.parse(raw)
end
shown = lambda do |name|
  js(%(Array.from(document.querySelectorAll("#{menu.call(name)} [data-slot='astryx-component-power-search-option']")) ) +
     %(.map((row) => row.querySelector("[data-slot='astryx-component-power-search-item-label']").textContent)))
end
highlighted = lambda do |name|
  js(%(document.querySelector("#{menu.call(name)} [data-highlighted] [data-slot='astryx-component-power-search-item-label']")?.textContent))
end
open = ->(name) { js(%(!!document.querySelector(#{menu.call(name).to_json})?.matches(":popover-open"))) }
panel_id = lambda do |name|
  js(%(document.querySelector(#{"#{root.call(name)} [data-slot='popover-trigger']".to_json})?.getAttribute("aria-controls")))
end
panel = ->(name) { "##{panel_id.call(name)}" }
editing = lambda do |name|
  js("(() => { const panel = document.querySelector(#{panel.call(name).to_json}); " \
     "return !!panel && !panel.hidden && panel.hasAttribute('data-open') && panel.getBoundingClientRect().height > 0 })()")
end
cell = ->(name, kind) { "#{panel.call(name)} [data-slot='astryx-component-power-search-cell'][data-cell='#{kind}']" }
command = ->(name, kind) { "#{panel.call(name)} [data-astryx-component-power-search-command='#{kind}']" }
apply_off = ->(name) { js(%(document.querySelector(#{command.call(name, "apply").to_json}).disabled)) }
said = -> { js(%(document.querySelector('[data-poetry-announce-region="polite"]')?.textContent ?? "")) }
changes = -> { js("window.powerSearchChanges") }
in_input = ->(name) { js(%(document.activeElement?.id === #{field.call(name).to_json})) }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
end
# The accessible name an element's aria-labelledby, aria-label or label gives it.
named = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json})
      if (!element) return null
      const ids = element.getAttribute("aria-labelledby")
      if (ids) return ids.split(/\\s+/).map((id) => document.getElementById(id)?.textContent.trim()).join(" ")
      return element.getAttribute("aria-label") || element.labels?.[0]?.textContent.trim() || null
    })()
  JS
end

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call
    sleep 0.1
  end
  check.call
end

js(<<~JS)
  (() => {
    window.powerSearchChanges = []
    document.addEventListener("community--astryx-component-power-search:change", (event) => {
      window.powerSearchChanges.push({ changeType: event.detail.changeType, index: event.detail.index, count: event.detail.filters.length })
    })
  })()
JS

# The wiring: a combobox over a listbox, the tokens named by their text.
search = input.call("showcase")
expect("the input is a combobox for a list, shut") do
  attr(search, "role") == "combobox" && attr(search, "aria-autocomplete") == "list" && attr(search, "aria-expanded") == "false" &&
    attr(search, "aria-controls") == "#{field.call("showcase")}-listbox"
end
expect("the showcase shows Status: is Open and Title: contains dashboard, named so") do
  tokens.call("showcase") == [ "Status: is Open", "Title: contains dashboard" ] &&
    seen.call("showcase") == [ "Status: is Open", "Title: contains dashboard" ]
end
expect("the value is bold and the label is not") do
  weight = ->(part) { js("getComputedStyle(document.querySelector(#{"#{token.call("showcase")} [data-slot='#{part}']".to_json})).fontWeight") }
  weight.call("astryx-component-power-search-token-value") == "700" && weight.call("astryx-component-power-search-token-label") != "700"
end
expect("a token is a button that opens a dialog, its X named Remove Status: is Open") do
  attr("#{token.call("showcase")} [data-slot='astryx-component-token-control']", "aria-haspopup") == "dialog" &&
    attr("#{token.call("showcase")} [data-slot='astryx-component-token-remove']", "aria-label") == "Remove Status: is Open"
end
expect("the field posts its filters as JSON") do
  posted.call("showcase") == [ { "field" => "status", "operator" => "is", "value" => { "type" => "enum", "value" => "open" } },
                              { "field" => "title", "operator" => "contains", "value" => { "type" => "string", "value" => "dashboard" } } ]
end
expect("the field is 32px tall with 24px tokens") do
  js(%(document.querySelector(#{"#{root.call("showcase")} .astryx-component-power-search-box".to_json}).getBoundingClientRect().height)).round == 32 &&
    js(%(document.querySelector(#{token.call("showcase").to_json}).getBoundingClientRect().height)).round == 24
end

# A query that matches nothing: the list opens on its empty text, said politely.
reach.call("showcase")
focus(search)
expect("focus lists every field") { soon.call { open.call("showcase") && shown.call("showcase") == %w[Status Title] } }
type("zzz")
expect("a query that matches nothing shows No results found") do
  soon.call { open.call("showcase") && visible?("#{menu.call("showcase")} [data-slot='astryx-component-power-search-empty']") && shown.call("showcase").empty? }
end
expect("and says it") { soon.call { said.call == "No results found" } }
3.times { press("Backspace") }

# Typing filters the fields; Enter on Title opens the editor.
type("tit")
expect("the query tit shows Title and Title contains, the first highlighted") do
  soon.call { shown.call("showcase") == [ "Title", "Title contains" ] && highlighted.call("showcase") == "Title" }
end
expect("the count is said") { soon.call { said.call == "2 results" } }
expect("the list sits 4px under the field, at its start") do
  js(<<~JS)
    (() => {
      const field = document.querySelector(#{"#{root.call("showcase")} .astryx-component-power-search-box".to_json}).getBoundingClientRect()
      const list = document.querySelector(#{menu.call("showcase").to_json}).getBoundingClientRect()
      return Math.abs(list.top - field.bottom - 4) < 1.5 && Math.abs(list.left - field.left) < 1.5 && list.width >= field.width - 0.5
    })()
  JS
end
shot("menu")
press("Enter")
expect("Enter on Title opens the editor and shuts the list") { soon.call { editing.call("showcase") && !open.call("showcase") } }
expect("the editor holds Field Title, Operator contains and an empty text input") do
  text("#{cell.call("showcase", "field")} [data-slot='astryx-component-selector-value-text']") == "Title" &&
    text("#{cell.call("showcase", "operator")} [data-slot='astryx-component-selector-value-text']") == "contains" &&
    attr("#{cell.call("showcase", "value")} input", "placeholder") == "Enter value…"
end
expect("the value's input takes focus") { soon.call { js(%(document.activeElement === document.querySelector(#{"#{cell.call("showcase", "value")} input".to_json}))) } }
expect("Apply is disabled with no value; Delete is not shown") do
  apply_off.call("showcase") && !visible?(command.call("showcase", "delete"))
end
expect("the editor is as wide as the field, 4px under it") do
  js(<<~JS)
    (() => {
      const field = document.querySelector(#{"#{root.call("showcase")} .astryx-component-power-search-box".to_json}).getBoundingClientRect()
      const panel = document.querySelector(#{panel.call("showcase").to_json}).getBoundingClientRect()
      return Math.abs(panel.width - field.width) < 1.5 && Math.abs(panel.top - field.bottom - 4) < 1.5
    })()
  JS
end
type("abc")
expect("a value enables Apply") { soon.call { !apply_off.call("showcase") } }
shot("editor")
press("Enter")
expect("Enter applies: a third token reads Title: contains abc") do
  soon.call { !editing.call("showcase") && tokens.call("showcase").last == "Title: contains abc" && tokens.call("showcase").size == 3 }
end
expect("the input has focus and the list stays shut") { soon.call { in_input.call("showcase") } && stays.call { !open.call("showcase") } }
expect("the posted JSON and the change event follow") do
  posted.call("showcase").last == { "field" => "title", "operator" => "contains", "value" => { "type" => "string", "value" => "abc" } } &&
    changes.call.last == { "changeType" => "add", "index" => 2, "count" => 3 }
end
expect("the addition is said") { soon.call { said.call == "Added Title: contains abc" } }

# A click on a token edits it; choosing another enum value saves at once.
click(token.call("showcase"))
expect("a click on Status: is Open opens the editor named by it, with Delete") do
  soon.call do
    editing.call("showcase") && attr(panel.call("showcase"), "aria-label") == "Status: is Open" && visible?(command.call("showcase", "delete")) &&
      attr("#{token.call("showcase")} [data-slot='astryx-component-token-control']", "aria-expanded") == "true"
  end
end
expect("the value's selector shows Open") do
  text("#{cell.call("showcase", "value")} [data-slot='astryx-component-selector-value-text']") == "Open"
end
click("#{cell.call("showcase", "value")} [data-slot='astryx-component-selector-trigger']")
click("#{cell.call("showcase", "value")} [data-slot='astryx-component-selector-option'][data-value='closed']")
expect("choosing Closed saves: the token reads Status: is Closed") do
  soon.call { !editing.call("showcase") && tokens.call("showcase").first == "Status: is Closed" }
end
expect("an edit event at index 0") { changes.call.last == { "changeType" => "edit", "index" => 0, "count" => 3 } }

# Escape cancels the editor and gives the input focus.
click(token.call("showcase"), nth: 1)
expect("a click on the second token opens its editor") { soon.call { editing.call("showcase") } }
expect("its text input holds dashboard") { soon.call { value("#{cell.call("showcase", "value")} input") == "dashboard" } }
press("Escape")
expect("Escape shuts the editor, changes nothing and gives the input focus") do
  soon.call { !editing.call("showcase") && in_input.call("showcase") } && tokens.call("showcase")[1] == "Title: contains dashboard"
end

# The X and Backspace.
click("#{token.call("showcase")} [data-slot='astryx-component-token-remove']", nth: 1)
expect("the X removes Title: contains dashboard and gives the input focus") do
  soon.call { tokens.call("showcase") == [ "Status: is Closed", "Title: contains abc" ] && in_input.call("showcase") }
end
expect("a remove event at index 1, said") do
  changes.call.last == { "changeType" => "remove", "index" => 1, "count" => 2 } && soon.call { said.call == "Removed Title: contains dashboard" }
end
press("Escape")
press("Backspace")
expect("Backspace in the empty input removes the last token") { soon.call { tokens.call("showcase") == [ "Status: is Closed" ] } }

# A new operator keeps the value; Delete removes.
preset = input.call("preset")
reach.call("preset")
click(token.call("preset"))
expect("the preset's Status: is Open opens") { soon.call { editing.call("preset") } }
click("#{cell.call("preset", "operator")} [data-slot='astryx-component-selector-trigger']")
click("#{cell.call("preset", "operator")} [data-slot='astryx-component-selector-option'][data-value='is_not']")
expect("is not keeps Open, and Apply is enabled") do
  soon.call do
    text("#{cell.call("preset", "value")} [data-slot='astryx-component-selector-value-text']") == "Open" && !apply_off.call("preset")
  end
end
click(command.call("preset", "apply"))
expect("Apply reads Status: is not Open") { soon.call { !editing.call("preset") && tokens.call("preset").first == "Status: is not Open" } }
click(token.call("preset"), nth: 1)
expect("Priority: is P1 - High opens") { soon.call { editing.call("preset") } }
click(command.call("preset", "delete"))
expect("Delete removes it, focus back in the input") do
  soon.call { tokens.call("preset") == [ "Status: is not Open" ] && !editing.call("preset") && js(%(document.activeElement?.id)) == preset.delete_prefix("#") }
end

# Clear all keeps the read-only filter.
reach.call("locked")
expect("the read-only token has no X") do
  js(%(document.querySelector(#{token.call("locked").to_json}).querySelector("[data-slot='astryx-component-token-remove']") === null))
end
click("#{root.call("locked")} button[data-slot='astryx-component-power-search-clear']")
expect("Clear all keeps Status: is not Closed") { soon.call { tokens.call("locked") == [ "Status: is not Closed" ] } }
expect("and says Editable filters removed") { soon.call { said.call == "Editable filters removed" } }
expect("the read-only filter posts isReadOnly") { posted.call("locked").first["isReadOnly"] == true }

# Every value type: a content search row, then each editor's named control.
full = input.call("full")
reach.call("full")
focus(full)
type("crash")
expect("a typed text offers a search of titles first") { soon.call { shown.call("full").first == %("crash") } }
press("Enter")
expect("Enter adds Title: contains crash") { soon.call { tokens.call("full").last == "Title: contains crash" } }
expect("the date range reads Jan 5 – 12, 2026 and the empty filter its field alone") do
  seen.call("full").include?("Created: is between Jan 5 – 12, 2026") && seen.call("full").include?("Unread only")
end
{
  "line count" => [ "Line count", "input:not([type='hidden'])", "Value" ],
  "cost" => [ "Cost", "input:not([type='hidden'])", "Value" ],
  "created" => [ "Created", "input:not([type='hidden'])", "Date" ],
  "start time" => [ "Start time", "input:not([type='hidden'])", "Time" ],
  "id" => [ "ID", "input[role='combobox']", "Values" ],
  "assignee" => [ "Assignee", "input[role='combobox']", "Entities" ]
}.each do |query, (label, control, name)|
  focus(full)
  js(%(void (document.getElementById(#{field.call("full").to_json}).value = "")))
  type(query)
  expect("#{query} finds #{label}") { soon.call { shown.call("full").first == label } }
  press("Enter")
  expect("#{label} opens its editor") { soon.call { editing.call("full") } }
  expect("its value control is named #{name}") { soon.call { named.call("#{cell.call("full", "value")} #{control}") == name } }
  press("Escape")
  press("Escape") unless soon.call { !editing.call("full") }
  expect("Escape shuts #{label}'s editor") { soon.call { !editing.call("full") } }
end

# A number applies on Enter.
focus(full)
js(%(void (document.getElementById(#{field.call("full").to_json}).value = "")))
type("line count")
soon.call { shown.call("full").first == "Line count" }
press("Enter")
soon.call { editing.call("full") }
type("250")
press("Enter")
expect("250 then Enter adds Line count: is greater than 250") do
  soon.call { !editing.call("full") && tokens.call("full").last == "Line count: is greater than 250" }
end

# A disabled field opens nothing.
reach.call("disabled")
click("#{root.call("disabled")} .astryx-component-power-search-box")
expect("a click on the disabled field opens nothing") do
  stays.call { js(%(!document.querySelector("[data-slot='popover-content'][data-open]"))) } &&
    js(%(document.querySelector(#{"#{root.call("disabled")} [data-slot='astryx-component-power-search-menu']".to_json}) === null))
end
expect("the disabled input says so and is described by its reason") do
  attr(input.call("disabled"), "aria-disabled") == "true" &&
    attr(input.call("disabled"), "aria-describedby").to_s.include?("#{field.call("disabled")}-disabled-reason")
end

# Value matches: a value typed alone offers the complete filters of the
# operators that opt in.
matches = input.call("matches")
matches_root = root.call("matches")
count_part = "#{matches_root} [data-slot='astryx-component-power-search-count']"
value_of = -> { attr(matches_root, "data-community--astryx-component-power-search-value-value") }
write = lambda do |name, text|
  js("void document.querySelector(#{matches_root.to_json}).setAttribute(" \
     "#{"data-community--astryx-component-power-search-#{name}-value".to_json}, #{text.to_json})")
end
clear_query = -> { js(%(void (document.getElementById(#{field.call("matches").to_json}).value = ""))) }
reach.call("matches")
expect("the count at load reads 30 results") { text(count_part) == "30 results" && visible?(count_part) }
expect("the value attribute is written on connect, empty") { value_of.call == "[]" }
focus(matches)
type("progress")
expect(%(progress alone offers Status is In Progress, Status is any of In Progress and Title contains "progress")) do
  soon.call { shown.call("matches") == [ "Status is In Progress", "Status is any of In Progress", %(Title contains "progress") ] }
end
expect("the first is highlighted, and the three are said") do
  soon.call { highlighted.call("matches") == "Status is In Progress" } && soon.call { said.call == "3 results" }
end
shot("value-only")
press("Enter")
expect("Enter adds Status: is In Progress at once, an add posted with its value") do
  soon.call { tokens.call("matches") == [ "Status: is In Progress" ] } &&
    changes.call.last == { "changeType" => "add", "index" => 0, "count" => 1 } &&
    posted.call("matches") == [ { "field" => "status", "operator" => "is", "value" => { "type" => "enum", "value" => "in_progress" } } ]
end
expect("and the value attribute follows the person's add") do
  soon.call { JSON.parse(value_of.call.to_s) == posted.call("matches") }
end
type("b")
expect("one letter finds no value match") do
  soon.call { visible?("#{menu.call("matches")} [data-slot='astryx-component-power-search-empty']") && shown.call("matches").empty? }
end
type("u")
expect(%(bu offers Title contains "bu", then Tags has any of Bug)) do
  soon.call { shown.call("matches") == [ %(Title contains "bu"), "Tags has any of Bug" ] }
end
clear_query.call
type("alice")
expect("an entity comes after the other fields: Assignee is any of Alice Johnson") do
  soon.call { shown.call("matches") == [ %(Title contains "alice"), "Assignee is any of Alice Johnson" ] }
end
clear_query.call
type("high")
expect("an operator that does not opt in offers nothing: Priority stays out") do
  soon.call { shown.call("matches") == [ %(Title contains "high") ] }
end
clear_query.call
type("status open")
expect("a query that starts with a field's label is no value-only query") do
  soon.call { shown.call("matches") == [ "Status is Open", "Status is any of Open" ] }
end
clear_query.call
type("in")
expect("in gives Status three rows, then More Status matching 'in'") do
  soon.call do
    rows = shown.call("matches")
    at = rows.index("Status is In Progress")
    at && rows[at, 4] == [ "Status is In Progress", "Status is In Review", "Status is any of In Progress", "More Status matching 'in'" ]
  end
end
expect("the entity row comes last: Assignee is any of Diana Prince") { shown.call("matches").last == "Assignee is any of Diana Prince" }
click(text: "More Status matching 'in'")
expect("More opens Status's editor on is any of, its list searching in") do
  soon.call do
    editing.call("matches") &&
      text("#{cell.call("matches", "operator")} [data-slot='astryx-component-selector-value-text']") == "is any of" &&
      value("#{cell.call("matches", "value")} input[role='combobox']") == "in" &&
      attr("#{cell.call("matches", "value")} input[role='combobox']", "aria-expanded") == "true"
  end
end
press("Escape")
press("Escape") unless soon.call { !editing.call("matches") }
expect("Escape shuts the More editor") { soon.call { !editing.call("matches") } }

# The count, written by the page: its words, said; text as given; "" hides it.
press("Escape")
write.call("result-count", "4")
expect("a count of 4 written by the page reads 4 results, and is said") do
  soon.call { text(count_part) == "4 results" } && soon.call { said.call == "4 results" }
end
write.call("result-count", "1")
expect("1 reads 1 result") { soon.call { text(count_part) == "1 result" } && soon.call { said.call == "1 result" } }
write.call("result-count", "1234")
expect("1234 reads 1,234 results") { soon.call { text(count_part) == "1,234 results" } }
write.call("result-count", "About 40")
expect("other text shows as given") { soon.call { text(count_part) == "About 40" } && soon.call { said.call == "About 40" } }
write.call("result-count", "")
expect("an empty count hides it") { soon.call { !visible?(count_part) } }
click(text: "Report 4 results")
expect("the --result-count command shows 4 results, said") do
  soon.call { visible?(count_part) && text(count_part) == "4 results" } && soon.call { said.call == "4 results" }
end

# The filters, written by the page: tokens, the hidden field and the
# attribute follow, with no change event.
quiet = changes.call.size
click(text: "Show open bugs")
expect("the --value command shows Status: is Open, Tags: has any of Bug and Points: is greater than 3") do
  soon.call { tokens.call("matches") == [ "Status: is Open", "Tags: has any of Bug", "Points: is greater than 3" ] }
end
expect("the hidden field and the attribute hold them, and nothing is dispatched") do
  posted.call("matches") == [ { "field" => "status", "operator" => "is", "value" => { "type" => "enum", "value" => "open" } },
                             { "field" => "tags", "operator" => "any_of", "value" => { "type" => "enum_list", "value" => [ "bug" ] } },
                             { "field" => "points", "operator" => "gt", "value" => { "type" => "integer", "value" => 3 } } ] &&
    JSON.parse(value_of.call.to_s) == posted.call("matches") && changes.call.size == quiet
end
click(token.call("matches"), nth: 2)
expect("a click on the page's Points token opens its editor holding 3") do
  soon.call { editing.call("matches") && value("#{cell.call("matches", "value")} input:not([type='hidden'])") == "3" && !apply_off.call("matches") }
end
press("Escape")
expect("Escape shuts it, changing nothing") { soon.call { !editing.call("matches") } && changes.call.size == quiet }
js(%(void (document.querySelectorAll(#{token.call("matches").to_json})[1].dataset.probeKept = "yes")))
write.call("value", [ { field: "tags", operator: "any_of", value: { type: "enum_list", value: [ "bug" ] } },
                     { field: "status", operator: "is", value: { type: "enum", value: "closed" }, isReadOnly: true },
                     { field: "nope", operator: "is", value: { type: "string", value: "x" } },
                     { field: "title", operator: "contains", value: { type: "string", value: "login" } } ].to_json)
expect("a written list replaces the tokens; the unknown field is dropped") do
  soon.call { tokens.call("matches") == [ "Tags: has any of Bug", "Status: is Closed", "Title: contains login" ] }
end
expect("Bug kept its own token, now first") { attr(token.call("matches"), "data-probe-kept") == "yes" }
expect("the read-only filter has no X, the others do") do
  js("Array.from(document.querySelectorAll(#{token.call("matches").to_json})).map((each) => " \
     "!!each.querySelector(\"[data-slot='astryx-component-token-remove']\"))") == [ true, false, true ]
end
expect("still nothing dispatched") { changes.call.size == quiet }
write.call("value", "{")
expect("a value that is not a list changes nothing") do
  stays.call { tokens.call("matches") == [ "Tags: has any of Bug", "Status: is Closed", "Title: contains login" ] }
end
click("#{token.call("matches")} [data-slot='astryx-component-token-remove']", nth: 1)
expect("the person's X on Title is a remove event, and the attribute follows") do
  soon.call { tokens.call("matches") == [ "Tags: has any of Bug", "Status: is Closed" ] } &&
    changes.call.last == { "changeType" => "remove", "index" => 2, "count" => 2 } &&
    soon.call { JSON.parse(value_of.call.to_s).size == 2 }
end
js(<<~JS)
  (() => {
    const control = document.querySelector(#{matches_root.to_json})
    const parent = control.parentElement
    const next = control.nextSibling
    control.remove()
    control.setAttribute("data-community--astryx-component-power-search-value-value",
      JSON.stringify([{ field: "priority", operator: "is", value: { type: "enum", value: "p0" } }]))
    parent.insertBefore(control, next)
  })()
JS
expect("a value written while the control is out of the page shows when it is back") do
  soon.call { tokens.call("matches") == [ "Priority: is P0 - Critical" ] } && changes.call.size == quiet + 1
end
click(text: "Clear filters")
expect("Clear filters empties the field; the placeholder is back") do
  soon.call { tokens.call("matches").empty? && attr(matches, "placeholder") == "Search..." && posted.call("matches") == [] }
end

# On a phone (390px) the Result count's token wraps under its start icon
# and keeps its value: shown, one line high, with a width.
@page.command("Emulation.setDeviceMetricsOverride", width: 390, height: 844, deviceScaleFactor: 1, mobile: true)
sleep 0.3
reach.call("count")
value_box = lambda do
  js(<<~JS)
    (() => {
      const value = document.querySelector(#{"#{token.call("count")} [data-slot='astryx-component-power-search-token-value']".to_json})
      if (!value) return null
      const box = value.getBoundingClientRect()
      const style = getComputedStyle(value)
      return { width: box.width, height: box.height, line: parseFloat(style.lineHeight), shown: style.visibility !== "hidden" && style.display !== "none" }
    })()
  JS
end
expect("at 390px the Result count token's value shows on one line with a width") do
  soon.call do
    held = value_box.call
    held && held["shown"] && held["width"] >= 1 && held["height"] <= held["line"] + 0.5 && held["height"] > 0
  end
end
expect("at 390px every token of the full search keeps its whole Field: operator") do
  js(<<~JS)
    [...document.querySelectorAll(#{"#{token.call("full")} [data-slot='astryx-component-power-search-token-label']".to_json})]
      .every((label) => label.scrollWidth <= label.clientWidth + 0.5)
  JS
end
@page.command("Emulation.clearDeviceMetricsOverride")
