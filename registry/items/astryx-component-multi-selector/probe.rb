# frozen_string_literal: true

# The multi selector's behaviour: a search that matches nothing shows the
# empty text, then a query filters and select all chooses what it shows; a
# click opens the list under the trigger on its first row, a click toggles
# a row and keeps it open; Enter, Space and the arrows open, move and
# toggle, and each opening lists the chosen rows first; select all goes
# from mixed to all to none; a letter opens the list on its row; a query
# that names no row creates one; a disabled row does nothing; the clear
# button empties the choice; a disabled selector and a read-only one open
# nothing; the hidden fields post name[] after a blank name[].
id = ->(name) { "astryx-multi-selector-demo-#{name}" }
trigger = ->(name) { "##{id.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-multi-selector"]:has(##{id.call(name)})) }
box = ->(name) { "#{root.call(name)} .astryx-component-multi-selector-box" }
panel = ->(name) { "##{id.call(name)}-panel" }
open = ->(name) { js(%((() => { const panel = document.querySelector(#{panel.call(name).to_json}); return !!panel && panel.matches(":popover-open"); })())) }
row_js = %(Array.from(document.querySelectorAll("#%s-listbox [data-slot='astryx-component-multi-selector-option']")))
shown = lambda do |name|
  js((row_js % id.call(name)) + %(.filter((row) => !row.hidden && !row.closest("[hidden]:not([data-slot$='-panel'])")).map((row) => row.dataset.label)))
end
order = ->(name) { js((row_js % id.call(name)) + %(.filter((row) => row.dataset.value !== undefined && !row.hasAttribute("data-select-all")).map((row) => row.dataset.label))) }
lit = ->(name) { js(%(document.querySelector("##{id.call(name)}-listbox [data-highlighted]")?.dataset.label ?? null)) }
ringed = ->(name) { js(%(document.querySelector("##{id.call(name)}-listbox [data-highlighted]")?.hasAttribute("data-keyboard") ?? false)) }
box_state = ->(row) { js(%(document.querySelector(#{row.to_json})?.querySelector("[data-slot='astryx-component-checkbox-indicator']")?.dataset.state ?? null)) }
said = ->(name) { text("#{root.call(name)} [data-slot='astryx-component-multi-selector-live']") }
posted = ->(name) { js(%(Array.from(document.querySelectorAll('input[name="#{name}[]"]')).map((input) => input.value))) }
display = ->(name) { text("#{trigger.call(name)} [data-slot='astryx-component-multi-selector-value']") }
reach = lambda do |name|
  js(%(void document.getElementById(#{id.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
end
height = ->(name) { js(%(document.querySelector(#{box.call(name).to_json}).getBoundingClientRect().height)).round }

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

# Counted on the document, so the events are seen whatever redraws.
js(%(void (() => { window.astryxMultiSelectorChanges = [];
  document.addEventListener("community--astryx-component-multi-selector:change", (event) => { window.astryxMultiSelectorChanges.push(event.detail); }); })()))
changes = -> { js("window.astryxMultiSelectorChanges") }

# The wiring: a combobox button for a multi-select listbox, named by the label.
columns = trigger.call("columns")
expect("the trigger is a combobox button for a listbox, shut") do
  attr(columns, "role") == "combobox" && attr(columns, "aria-haspopup") == "listbox" && attr(columns, "aria-expanded") == "false" &&
    attr(columns, "aria-controls") == "#{id.call("columns")}-listbox" && js(%(document.querySelector(#{columns.to_json}).tagName)) == "BUTTON"
end
expect("the listbox is multiselectable") { attr("##{id.call("columns")}-listbox", "aria-multiselectable") == "true" }
expect("the label names the trigger, which shows the placeholder, 32px tall") do
  js(%(document.getElementById(#{id.call("columns").to_json}).labels[0]?.textContent.trim())) == "Columns" &&
    display.call("columns") == "Select columns..." && height.call("columns") == 32
end
expect("a chosen count, labels and an empty badge field show on the server") do
  display.call("visible") == "4 selected" && display.call("form-columns") == "Name, Email" && display.call("statuses") == "All statuses"
end
expect("the column picker posts a blank columns[] alone, the visible one its four values") do
  posted.call("columns") == [ "" ] && posted.call("visible") == [ "", "name", "email", "role", "status" ]
end

# Search: a query that matches nothing, then one that matches, and select all.
countries = trigger.call("countries")
search = "##{id.call("countries")}-search"
select_all = "##{id.call("countries")}-select-all"
reach.call("countries")
click(countries)
expect("a click opens the searchable list under the trigger, focus in its search field") do
  soon.call { open.call("countries") && active.start_with?("input astryx-component-multi-selector-search") }
end
expect("the search field is the combobox and nothing is highlighted") do
  attr(search, "role") == "combobox" && attr(search, "aria-expanded") == "true" && lit.call("countries").nil?
end
type("zzz")
empty = "##{id.call("countries")}-listbox [data-slot='astryx-component-multi-selector-empty']"
expect("a query that matches nothing shows No results found, no row and no select all") do
  soon.call { visible?(empty) && shown.call("countries").empty? } && text(empty) == "No results found"
end
expect("and says so") { soon.call { said.call("countries") == "No results found" } }
shot("search-empty")
3.times { press("Backspace") }
type("an")
expect("the query an keeps select all, Canada, Germany, France and Japan") do
  soon.call { shown.call("countries") == [ "Select all", "Canada", "Germany", "France", "Japan" ] }
end
expect("and says 4 results") { soon.call { said.call("countries") == "4 results" } }
press("ArrowDown")
expect("ArrowDown highlights select all, ringed, named by the search field") do
  soon.call { lit.call("countries") == "Select all" && ringed.call("countries") && attr(search, "aria-activedescendant") == "#{id.call("countries")}-select-all" }
end
press("Enter")
expect("Enter on select all chooses the four shown, and keeps the list open") do
  soon.call { display.call("countries") == "4 selected" && open.call("countries") }
end
expect("select all is checked for the shown rows") { attr(select_all, "aria-selected") == "true" && box_state.call(select_all) == "checked" }
expect("the hidden fields post the four in the list's order") do
  posted.call("countries") == [ "", "Canada", "Germany", "France", "Japan" ]
end
expect("the change event carries the array") { soon.call { changes.call.last == { "value" => %w[Canada Germany France Japan] } } }
expect("and says 4 of 10 selected") { soon.call { said.call("countries") == "4 of 10 selected" } }
shot("search")
press("Escape")
expect("Escape shuts it, focus back on the trigger, the query emptied") do
  soon.call { !open.call("countries") && active.start_with?("button astryx-component-multi-selector-trigger") } && value(search) == ""
end
reach.call("countries")
click(countries)
expect("reopened, select all is mixed and named so, the chosen rows first") do
  soon.call { open.call("countries") } && box_state.call(select_all) == "indeterminate" &&
    attr(select_all, "aria-label") == "Select all, partially selected" &&
    order.call("countries").first(5) == [ "Canada", "Germany", "France", "Japan", "United States" ]
end
press("Escape")
expect("Escape shuts it") { soon.call { !open.call("countries") } }

# Opened by a click: under the trigger, the first row highlighted, no ring.
reach.call("columns")
click(columns)
expect("a click opens the list on Name, highlighted without a ring") do
  soon.call { open.call("columns") && lit.call("columns") == "Name" && attr(columns, "aria-expanded") == "true" } && !ringed.call("columns")
end
expect("focus stays on the trigger, which names the highlighted row") do
  active.start_with?("button astryx-component-multi-selector-trigger") && attr(columns, "aria-activedescendant") == "#{id.call("columns")}-option-0"
end
expect("the list lies 4px under the trigger at its start, at least as wide") do
  soon.call do
    js(<<~JS)
      (() => {
        const box = document.querySelector(#{box.call("columns").to_json}).getBoundingClientRect()
        const panel = document.querySelector(#{panel.call("columns").to_json}).getBoundingClientRect()
        return Math.abs(panel.top - box.bottom - 4) < 1.5 && Math.abs(panel.left - box.left) < 1.5 && panel.width >= box.width - 0.5
      })()
    JS
  end
end
shot("open")
click("##{id.call("columns")}-option-1")
expect("a click on Email checks it, keeps the list open, and the trigger says 1 selected at once") do
  soon.call { display.call("columns") == "1 selected" } && open.call("columns") &&
    attr("##{id.call("columns")}-option-1", "aria-selected") == "true" && box_state.call("##{id.call("columns")}-option-1") == "checked"
end
expect("the hidden fields post a blank columns[] and Email") { posted.call("columns") == [ "", "Email" ] }
expect("the change event carries [Email]") { soon.call { changes.call.last == { "value" => [ "Email" ] } } }
press("Escape")
expect("Escape shuts it and focus stays on the trigger") do
  soon.call { !open.call("columns") && attr(columns, "aria-expanded") == "false" && active.start_with?("button astryx-component-multi-selector-trigger") }
end

# Opened by Enter: the chosen row first, the arrows move a ringed highlight,
# Space and Enter toggle and keep the list open.
reach.call("columns")
focus(columns)
press("Enter")
expect("Enter opens the list with Email first, ringed") do
  soon.call { open.call("columns") && lit.call("columns") == "Email" && ringed.call("columns") } &&
    order.call("columns") == %w[Email Name Role Status Created]
end
press("ArrowDown")
expect("ArrowDown moves to Name") { soon.call { lit.call("columns") == "Name" } }
press(" ")
expect("Space checks Name and keeps the list open") { soon.call { display.call("columns") == "2 selected" } && open.call("columns") }
press("ArrowDown")
press("ArrowDown")
expect("two ArrowDowns move to Status") { soon.call { lit.call("columns") == "Status" } }
press("Enter")
expect("Enter checks Status") { soon.call { display.call("columns") == "3 selected" } && open.call("columns") }
expect("the hidden fields post them in the order chosen") { posted.call("columns") == [ "", "Email", "Name", "Status" ] }
press("Escape")
expect("Escape shuts it") { soon.call { !open.call("columns") } }
press("ArrowDown")
expect("ArrowDown reopens it on the first row, the chosen rows first in their given order") do
  soon.call { open.call("columns") && lit.call("columns") == "Name" } && order.call("columns") == %w[Name Email Status Role Created]
end
press("ArrowUp")
expect("ArrowUp stays on the first row") { stays.call { lit.call("columns") == "Name" } }
press("End")
expect("End moves to Created") { soon.call { lit.call("columns") == "Created" } }
press("Home")
expect("Home moves back to Name") { soon.call { lit.call("columns") == "Name" } }
press("Tab")
expect("Tab shuts it") { soon.call { !open.call("columns") } }
reach.call("columns")
focus(columns)
press(" ")
expect("Space opens it on the first row, ringed, and chooses nothing") do
  soon.call { open.call("columns") && lit.call("columns") == "Name" && ringed.call("columns") } && display.call("columns") == "3 selected"
end
press("Escape")
expect("Escape shuts it again") { soon.call { !open.call("columns") } }

# A letter on the shut trigger opens the list on the next row that starts with it.
reach.call("columns")
focus(columns)
press("r")
expect("r opens the list on Role") { soon.call { open.call("columns") && lit.call("columns") == "Role" } }
expect("and chooses nothing") { display.call("columns") == "3 selected" }

# A press outside shuts the list.
click(text: "Refresh")
expect("a press outside shuts it") { soon.call { !open.call("columns") } }

# Select all goes from mixed to all to none.
visible = trigger.call("visible")
visible_all = "##{id.call("visible")}-select-all"
expect("four of seven columns: select all is mixed") do
  box_state.call(visible_all) == "indeterminate" && attr(visible_all, "aria-selected") == "false"
end
reach.call("visible")
click(visible)
expect("the column picker opens") { soon.call { open.call("visible") } }
click(visible_all)
expect("a click on select all chooses all seven") do
  soon.call { display.call("visible") == "7 selected" && box_state.call(visible_all) == "checked" } && attr(visible_all, "aria-label").nil?
end
expect("and says All selected") { soon.call { said.call("visible") == "All selected" } }
click(visible_all)
expect("a second click drops them all: the placeholder shows and select all is empty") do
  soon.call { display.call("visible") == "Columns" && box_state.call(visible_all) == "unchecked" } && posted.call("visible") == [ "" ]
end
expect("and says Selection cleared") { soon.call { said.call("visible") == "Selection cleared" } }
press("Escape")
expect("Escape shuts the column picker") { soon.call { !open.call("visible") } }

# Badges: three, then +N.
statuses = trigger.call("statuses")
reach.call("statuses")
focus(statuses)
press("ArrowDown")
expect("ArrowDown opens the statuses on Active") { soon.call { open.call("statuses") && lit.call("statuses") == "Active" } }
4.times do
  press("Enter")
  press("ArrowDown")
end
expect("four checked show three badges and +1") do
  soon.call do
    js(%(Array.from(document.querySelectorAll("#{trigger.call("statuses")} [data-slot='badge']")).map((badge) => badge.textContent.trim()))) ==
      %w[Active Inactive Pending] && text("#{trigger.call("statuses")} [data-slot='astryx-component-multi-selector-overflow']") == "+1"
  end
end
shot("badges")
press("Escape")
expect("Escape shuts the statuses") { soon.call { !open.call("statuses") } }

# A query that names no row creates it.
tags = trigger.call("tags")
tag_search = "##{id.call("tags")}-search"
create_row = "##{id.call("tags")}-create"
reach.call("tags")
click(tags)
expect("the tags open with focus in their search field") { soon.call { open.call("tags") && active.start_with?("input astryx-component-multi-selector-search") } }
type("design")
expect("a query an existing label equals offers no Create row") do
  soon.call { shown.call("tags") == [ "Design" ] } && !visible?(create_row)
end
js(%(void (() => { const input = document.querySelector(#{tag_search.to_json}); input.select(); })()))
type("Ops")
expect("Ops offers Create \"Ops\" as the only row") do
  soon.call { shown.call("tags") == [ "Create \"Ops\"" ] && text(create_row) == "Create \"Ops\"" }
end
expect("and says it") { soon.call { said.call("tags") == "Create \"Ops\"" } }
shot("create")
press("Enter")
expect("Enter creates Ops: chosen, posted, the query emptied, the list still open") do
  soon.call { posted.call("tags").last == "Ops" } && value(tag_search) == "" && open.call("tags") &&
    order.call("tags").last == "Ops" && js(%(document.querySelector("##{id.call("tags")}-listbox [data-value='Ops']")?.getAttribute("aria-selected"))) == "true"
end
expect("the change event says it was a creation") do
  soon.call { changes.call.last == { "value" => %w[Bug Docs Design Infra Sales Ops], "change" => { "type" => "create", "query" => "Ops" } } }
end
expect("the trigger shows three badges and +3") do
  text("#{tags} [data-slot='astryx-component-multi-selector-overflow']") == "+3"
end
press("Escape")
expect("Escape shuts the tags") { soon.call { !open.call("tags") } }

# The clear button empties the choice.
clear = "#{root.call("tags")} button[data-slot='astryx-component-multi-selector-clear']"
expect("the clear button shows while tags are chosen, named Clear all Tags") { visible?(clear) && attr(clear, "aria-label") == "Clear all Tags" }
click(clear)
expect("it empties the choice and shows the placeholder") do
  soon.call { posted.call("tags") == [ "" ] && display.call("tags") == "Select…" && !visible?(clear) }
end
expect("and opens nothing") { stays.call { !open.call("tags") } }
expect("the change event carries an empty array") { soon.call { changes.call.last == { "value" => [] } } }

# A disabled row cannot be chosen; the boxes sit at the row's end.
notifications = trigger.call("notifications")
beta = "##{id.call("notifications")}-option-4"
reach.call("notifications")
click(notifications)
expect("the notifications open; Beta updates is disabled") { soon.call { open.call("notifications") } && attr(beta, "aria-disabled") == "true" }
expect("each box sits after its label") do
  js(%((() => { const row = document.getElementById("#{id.call("notifications")}-option-0"); return row.lastElementChild.dataset.slot })())) ==
    "astryx-component-multi-selector-indicator"
end
click(beta)
expect("a click on the disabled row chooses nothing and keeps the list open") do
  stays.call { open.call("notifications") && attr(beta, "aria-selected") == "false" && display.call("notifications") == "Email" }
end
focus(notifications)
press("End")
expect("End stops on Weekly digest, never on the disabled row") { soon.call { lit.call("notifications") == "Weekly digest" } }
press("Escape")
expect("Escape shuts the notifications") { soon.call { !open.call("notifications") } }

# A ghost selector is as wide as its words.
expect("the ghost trigger is narrow and borderless") do
  width = js(%(document.querySelector(#{box.call("toolbar-columns").to_json}).getBoundingClientRect().width))
  width < 160 && js(%(getComputedStyle(document.querySelector(#{box.call("toolbar-columns").to_json})).borderTopColor)) == "rgba(0, 0, 0, 0)"
end

# A disabled selector opens nothing and explains itself.
owners = trigger.call("owners")
reach.call("owners")
click(owners)
expect("a click on a disabled selector opens nothing") { stays.call { !open.call("owners") } }
expect("it keeps its tab stop, aria-disabled, and posts nothing") do
  attr(owners, "aria-disabled") == "true" && posted.call("owners").empty?
end
js("document.activeElement?.blur()")
hover(columns)
reach.call("owners")
focus(owners)
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "Only admins can change the owners") } }
expect("and describes the trigger") { attr(owners, "aria-describedby").to_s.split.include?("#{id.call("owners")}-disabled-reason") }
press("Enter")
press(" ")
press("ArrowDown")
expect("Enter, Space and ArrowDown open nothing") { stays.call { !open.call("owners") && display.call("owners") == "Ana Ortiz, Chen Wei" } }

# A read-only selector shows its choice with no chevron and opens nothing.
plan = trigger.call("plan")
reach.call("plan")
click(plan)
expect("a read-only selector opens nothing") { stays.call { attr(plan, "aria-expanded") == "false" && count("##{id.call("plan")}-panel").zero? } }
expect("it is aria-readonly with no chevron, and still posts") do
  attr(plan, "aria-readonly") == "true" && count("#{root.call("plan")} [data-slot='astryx-component-multi-selector-chevron']").zero? &&
    posted.call("plan") == [ "", "Team", "Business" ]
end

# The status a host's script sets (live_status: true): it writes the
# field's status and message values, and the edge, the glyph in the
# chevron's place, the message, aria-invalid and aria-describedby follow.
live = lambda do |name, status, message = ""|
  js(<<~JS)
    (() => {
      const root = document.getElementById(#{id.call(name).to_json}).closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json});
      return true;
    })()
  JS
end
glyphs = ->(name) { js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} [data-slot='astryx-component-multi-selector-status']".to_json})).map((glyph) => glyph.dataset.status))) }
chevron = ->(name) { count("#{root.call(name)} [data-slot='astryx-component-multi-selector-chevron']") }
message = ->(name) { "##{id.call(name)}-status" }
boxes = ->(name) { js(%(document.querySelectorAll(#{message.call(name).to_json}).length)) }
held = lambda do |name, type, words|
  attr(root.call(name), "data-status") == type && glyphs.call(name) == [ type ] && chevron.call(name).zero? &&
    boxes.call(name) == 1 && attr(message.call(name), "data-type") == type && text(message.call(name)) == words &&
    attr(trigger.call(name), "aria-describedby") == "#{id.call(name)}-status"
end

reach.call("reviewers")
expect("the live reviewers start on the server's error, its glyph in the chevron's place") do
  held.call("reviewers", "error", "Choose at least one reviewer") && attr(trigger.call("reviewers"), "aria-invalid") == "true"
end
live.call("reviewers", "", "")
expect("clearing it brings the chevron back and takes every status part away") do
  soon.call { chevron.call("reviewers") == 1 } && glyphs.call("reviewers").empty? && boxes.call("reviewers").zero? &&
    attr(root.call("reviewers"), "data-status").nil? && attr(trigger.call("reviewers"), "aria-invalid").nil? &&
    attr(trigger.call("reviewers"), "aria-describedby").nil?
end
live.call("reviewers", "warning", "Two reviewers are away")
expect("a warning written in takes the chevron's place with its glyph and message") do
  soon.call { held.call("reviewers", "warning", "Two reviewers are away") } && attr(trigger.call("reviewers"), "aria-invalid").nil?
end
live.call("reviewers", "error", "Choose a reviewer to continue")
expect("an error written in swaps them for the error's and marks the trigger invalid") do
  soon.call { held.call("reviewers", "error", "Choose a reviewer to continue") } && attr(trigger.call("reviewers"), "aria-invalid") == "true"
end
expect("the error edge is the destructive colour") do
  js(%((() => { const probe = document.createElement("i"); probe.style.color = "var(--destructive)"; document.body.append(probe);
    const want = getComputedStyle(probe).color; probe.remove();
    return getComputedStyle(document.querySelector(#{box.call("reviewers").to_json})).borderTopColor === want })())).to_s == "true"
end
shot("live-error")
click(trigger.call("reviewers"))
expect("the list still opens") { soon.call { open.call("reviewers") } }
press("Escape")
expect("and shuts") { soon.call { !open.call("reviewers") } }
live.call("reviewers", "", "")
expect("clearing again leaves nothing behind") do
  soon.call { glyphs.call("reviewers").empty? && boxes.call("reviewers").zero? && chevron.call("reviewers") == 1 } &&
    attr(trigger.call("reviewers"), "aria-invalid").nil? && attr(trigger.call("reviewers"), "aria-describedby").nil?
end

# A ghost selector's tooltip glyph: a button, in the status colour at 16px.
reach.call("toolbar-status")
status_tip = "#{root.call("toolbar-status")} [data-slot='astryx-component-multi-selector-status'] button"
live.call("toolbar-status", "error", "Filters are locked")
expect("a tooltip-variant error shows the error glyph as a button, its words hidden in the field") do
  soon.call { glyphs.call("toolbar-status") == [ "error" ] } && attr(status_tip, "aria-label") == "Error details" &&
    text(message.call("toolbar-status")) == "Filters are locked" && attr(trigger.call("toolbar-status"), "aria-invalid") == "true"
end
expect("the glyph is in the status colour at 16px") do
  js(%((() => { const glyph = document.querySelector(#{status_tip.to_json}); const svg = glyph.querySelector("svg");
    return [getComputedStyle(glyph).color === getComputedStyle(document.querySelector(#{(root.call("toolbar-status") + " [data-slot='astryx-component-multi-selector-status']").to_json})).color,
            Math.round(svg.getBoundingClientRect().width)].join("|") })())) == "true|16"
end
js(%(void document.querySelector(#{status_tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus(status_tip)
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "Filters are locked") } }
press("Escape")
live.call("toolbar-status", "", "")
expect("cleared, the ghost selector's chevron comes back") do
  soon.call { glyphs.call("toolbar-status").empty? } && chevron.call("toolbar-status") == 1 && boxes.call("toolbar-status").zero?
end

# value_format: the trigger's text follows every choice made in the browser
# (the server writes the first text, the controller the rest).
reach.call("job-status")
job = trigger.call("job-status")
opt = ->(name, n) { "##{id.call(name)}-option-#{n}" }
expect("value_format: the server draws the first name and a count of the rest") { display.call("job-status") == "Scheduled, +3" }
expect("a format with a noun draws its count") { display.call("spaces") == "2 spaces selected" }
click(job)
expect("the list opens") { soon.call { open.call("job-status") } }
click(opt.call("job-status", 0))
expect("choosing the first row away reads the next first name and a count of the rest") do
  soon.call { display.call("job-status") == "Dispatched, +2" }
end
click(opt.call("job-status", 1))
click(opt.call("job-status", 2))
expect("with one left, value_format_one: reads the name alone") { soon.call { display.call("job-status") == "Cancelled" } }
click(opt.call("job-status", 3))
expect("with none left the placeholder shows, the format is not used") { soon.call { display.call("job-status") == "Status" } }
click(opt.call("job-status", 2))
click(opt.call("job-status", 0))
expect("choosing again reads the first chosen, not the list's first: Done, +1") { soon.call { display.call("job-status") == "Done, +1" } }
expect("the change event still carries the values") { changes.call.last["value"] == %w[Done Scheduled] }
press("Escape")
reach.call("spaces")
click(trigger.call("spaces"))
click(opt.call("spaces", 0))
expect("the count format follows a click: 1 spaces selected") { soon.call { display.call("spaces") == "1 spaces selected" } }
press("Escape")
shot("value-format")
