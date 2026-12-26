# frozen_string_literal: true

# The selector's behaviour: a search that matches nothing shows the empty
# text, then a query filters and Enter chooses; a click, Enter, Space and
# ArrowDown open the list over the trigger on the chosen (or first) row;
# the arrows move the highlight and Enter chooses, the trigger showing the
# label and the hidden field carrying the value; Escape shuts the list with
# focus back on the trigger; a letter on the shut trigger chooses; a
# disabled row cannot be chosen; the clear button empties the value; a
# disabled selector and a read-only one open nothing. Then the rows and
# the trigger as SelectorOption draws them: a stacked trigger one line
# taller whose label and description follow each choice, an inline
# trigger and inline rows on one line (cleared, the description hides),
# a count at a row's end before the chosen row's check. Last, host markup:
# status dots and avatars as icons, copied into the trigger by keyboard
# and by click; badges as the rows and the value; filter chips whose
# trigger reads the whole clause, following a choice, a value written
# from outside and a clear.
id = ->(name) { "astryx-selector-demo-#{name}" }
trigger = ->(name) { "##{id.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-selector"]:has(##{id.call(name)})) }
box = ->(name) { "#{root.call(name)} .astryx-component-selector-box" }
panel = ->(name) { "##{id.call(name)}-panel" }
hidden = ->(name) { "#{root.call(name)} input[type='hidden'][name='#{name}']" }
open = ->(name) { js(%((() => { const panel = document.querySelector(#{panel.call(name).to_json}); return !!panel && panel.matches(":popover-open"); })())) }
shown = lambda do |name|
  js(%(Array.from(document.querySelectorAll("##{id.call(name)}-listbox [role='option'][data-value]")) ) +
     %(.filter((row) => !row.hidden && !row.closest("[hidden]")).map((row) => row.dataset.label)))
end
lit = ->(name) { js(%(document.querySelector("##{id.call(name)}-listbox [data-highlighted]")?.dataset.label ?? null)) }
said = ->(name) { text("#{root.call(name)} [data-slot='astryx-component-selector-live']") }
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
js(%(void (() => { window.astryxSelectorChanges = [];
  document.addEventListener("community--astryx-component-selector:change", (event) => { window.astryxSelectorChanges.push(event.detail); }); })()))
changes = -> { js("window.astryxSelectorChanges") }

# The wiring: a combobox button for a listbox, named by the label.
fruit = trigger.call("fruit")
expect("the trigger is a combobox button for a listbox, shut") do
  attr(fruit, "role") == "combobox" && attr(fruit, "aria-haspopup") == "listbox" && attr(fruit, "aria-expanded") == "false" &&
    attr(fruit, "aria-controls") == "#{id.call("fruit")}-listbox" && js(%(document.querySelector(#{fruit.to_json}).tagName)) == "BUTTON"
end
expect("the label names the trigger, which shows the placeholder") do
  js(%(document.getElementById(#{id.call("fruit").to_json}).labels[0]?.textContent.trim())) == "Fruit" && text(fruit) == "Select a fruit..."
end
expect("the trigger is 32px tall at md, 28px small and 36px large") do
  height.call("fruit") == 32 && height.call("small") == 28 && height.call("large") == 36
end

# Search: a query that matches nothing, then one that matches.
reach.call("country")
click(trigger.call("country"))
search = "##{id.call("country")}-search"
expect("a click opens the searchable list under the trigger, focus in its search field") do
  soon.call { open.call("country") && active.start_with?("input astryx-component-selector-search") }
end
expect("the search field is the combobox and nothing is highlighted") do
  attr(search, "role") == "combobox" && attr(search, "aria-expanded") == "true" && lit.call("country").nil?
end
type("zzz")
expect("a query that matches nothing shows No results found and no row") do
  soon.call { visible?("##{id.call("country")}-listbox [data-slot='astryx-component-selector-empty']") && shown.call("country").empty? } &&
    text("##{id.call("country")}-listbox [data-slot='astryx-component-selector-empty']") == "No results found"
end
expect("and says so") { soon.call { said.call("country") == "No results found" } }
shot("search-empty")
3.times { press("Backspace") }
type("an")
expect("the query an keeps Canada, France, Germany and Japan") { soon.call { shown.call("country") == %w[Canada France Germany Japan] } }
expect("and says 4 results") { soon.call { said.call("country") == "4 results" } }
press("ArrowDown")
expect("ArrowDown highlights Canada, named by the search field") do
  soon.call { lit.call("country") == "Canada" && attr(search, "aria-activedescendant") == "#{id.call("country")}-option-2" }
end
press("ArrowDown")
expect("ArrowDown moves to France") { soon.call { lit.call("country") == "France" } }
shot("search")
press("Enter")
expect("Enter chooses France: the list shuts and focus is back on the trigger") do
  soon.call { !open.call("country") && active.start_with?("button astryx-component-selector-trigger") }
end
expect("the trigger shows France and the hidden field carries france") do
  text(trigger.call("country")) == "France" && value(hidden.call("country")) == "france"
end
expect("the query is emptied for next time, every row back") do
  value(search) == "" && js(%(document.querySelectorAll("##{id.call("country")}-listbox [role='option'][data-value][hidden]").length)).zero?
end

# Opened by a click: over the trigger, the first row on its line.
reach.call("fruit")
click(fruit)
expect("a click opens the list, Apple highlighted without a ring") do
  soon.call { open.call("fruit") && lit.call("fruit") == "Apple" && attr(fruit, "aria-expanded") == "true" } &&
    attr("##{id.call("fruit")}-option-0", "data-keyboard").nil?
end
expect("focus stays on the trigger, which names the highlighted row") do
  active.start_with?("button astryx-component-selector-trigger") && attr(fruit, "aria-activedescendant") == "#{id.call("fruit")}-option-0"
end
expect("the list lies over the trigger, Apple on the trigger's line, at least as wide") do
  soon.call do
    js(<<~JS)
      (() => {
        const box = document.querySelector(#{box.call("fruit").to_json}).getBoundingClientRect()
        const row = document.getElementById("#{id.call("fruit")}-option-0").getBoundingClientRect()
        const panel = document.querySelector(#{panel.call("fruit").to_json}).getBoundingClientRect()
        const middle = (rect) => rect.top + rect.height / 2
        return Math.abs(middle(row) - middle(box) + 1) < 1.5 && Math.abs(panel.left - box.left) < 1.5 && panel.width >= box.width - 0.5
      })()
    JS
  end
end
shot("open")
press("Escape")
expect("Escape shuts it and focus stays on the trigger") do
  soon.call { !open.call("fruit") && attr(fruit, "aria-expanded") == "false" && active.start_with?("button astryx-component-selector-trigger") }
end

# Opened by Enter: the arrows move a ringed highlight and Enter chooses.
reach.call("fruit")
focus(fruit)
press("Enter")
expect("Enter opens the list on Apple, ringed") do
  soon.call { open.call("fruit") && lit.call("fruit") == "Apple" && attr("##{id.call("fruit")}-option-0", "data-keyboard") == "" }
end
press("ArrowDown")
press("ArrowDown")
expect("two ArrowDowns move to Orange") { soon.call { lit.call("fruit") == "Orange" } }
press("Enter")
expect("Enter chooses Orange and shuts the list") { soon.call { !open.call("fruit") && text(fruit) == "Orange" } }
expect("the hidden field carries Orange and the row is chosen") do
  value(hidden.call("fruit")) == "Orange" && attr("##{id.call("fruit")}-option-2", "aria-selected") == "true" &&
    attr("##{id.call("fruit")}-option-0", "aria-selected") == "false"
end
expect("the change event carries the value and the label") { soon.call { changes.call.last == { "value" => "Orange", "label" => "Orange" } } }

# Opened by Space and ArrowDown: on the chosen row.
reach.call("fruit")
focus(fruit)
press(" ")
expect("Space opens the list on Orange, the chosen row") { soon.call { open.call("fruit") && lit.call("fruit") == "Orange" } }
expect("Orange sits on the trigger's line") do
  soon.call do
    js(<<~JS)
      (() => {
        const box = document.querySelector(#{box.call("fruit").to_json}).getBoundingClientRect()
        const row = document.getElementById("#{id.call("fruit")}-option-2").getBoundingClientRect()
        return Math.abs(row.top + row.height / 2 - (box.top + box.height / 2) + 1) < 1.5
      })()
    JS
  end
end
press("Escape")
expect("Escape shuts it") { soon.call { !open.call("fruit") } }
press("ArrowDown")
expect("ArrowDown opens the list on Orange") { soon.call { open.call("fruit") && lit.call("fruit") == "Orange" } }
press("ArrowUp")
expect("ArrowUp moves to Banana") { soon.call { lit.call("fruit") == "Banana" } }
press("End")
expect("End moves to Pineapple") { soon.call { lit.call("fruit") == "Pineapple" } }
press("Escape")
expect("Escape shuts it without choosing") { soon.call { !open.call("fruit") && text(fruit) == "Orange" } }

# A letter on the shut trigger chooses the next row that starts with it.
press("p")
expect("p on the shut trigger chooses Pineapple and says so") do
  soon.call { text(fruit) == "Pineapple" && value(hidden.call("fruit")) == "Pineapple" && said.call("fruit") == "Pineapple" } &&
    !open.call("fruit")
end

# A press outside shuts the list.
click(fruit)
expect("a click opens it again") { soon.call { open.call("fruit") } }
click(text: "Today")
expect("a press outside shuts it") { soon.call { !open.call("fruit") } }

# Sections: headings over their rows, each a named group.
reach.call("office")
click(trigger.call("office"))
expect("the offices open in three named groups under their headings") do
  soon.call do
    open.call("office") && js(%(Array.from(document.querySelectorAll("##{id.call("office")}-listbox [role='group']")).map((group) => group.getAttribute("aria-label")))) == [ "North America", "Europe", "Asia Pacific" ]
  end && visible?("##{id.call("office")}-listbox [data-slot='astryx-component-selector-heading']")
end
shot("sections")
click("##{id.call("office")}-option-3")
expect("a click on London chooses it") { soon.call { !open.call("office") && text(trigger.call("office")) == "London" && value(hidden.call("office")) == "ldn" } }

# A disabled row cannot be chosen, by click or by key.
reach.call("priority")
click(trigger.call("priority"))
triage = "##{id.call("priority")}-option-5"
expect("the priorities open on Medium; Needs triage is disabled") do
  soon.call { open.call("priority") && lit.call("priority") == "Medium" } && attr(triage, "aria-disabled") == "true"
end
click(triage)
expect("a click on the disabled row chooses nothing and keeps the list open") do
  stays.call { open.call("priority") && text(trigger.call("priority")) == "Medium" && attr(triage, "aria-selected") == "false" }
end
press("End")
expect("End stops on No priority, past the divider, never on the disabled row") { soon.call { lit.call("priority") == "No priority" } }
press("ArrowDown")
expect("ArrowDown cannot reach it") { stays.call { lit.call("priority") == "No priority" } }
press("Escape")
expect("Escape shuts the priorities") { soon.call { !open.call("priority") } }

# The clear button empties the value.
clear = "#{root.call("department")} button[data-slot='astryx-component-selector-clear']"
expect("the clear button shows while Engineering is chosen, named Clear Department") do
  visible?(clear) && attr(clear, "aria-label") == "Clear Department" && text(trigger.call("department")) == "Engineering"
end
click(clear)
expect("it empties the value and shows the placeholder") do
  soon.call { value(hidden.call("department")) == "" && text(trigger.call("department")) == "Choose a department..." && !visible?(clear) }
end
expect("and opens nothing") { stays.call { !open.call("department") } }
expect("the change event carries null") { soon.call { changes.call.last == { "value" => nil, "label" => nil } } }

# A ghost selector is as wide as its words.
expect("the ghost trigger is as wide as Week and its chevron, borderless") do
  width = js(%(document.querySelector(#{box.call("view").to_json}).getBoundingClientRect().width))
  width < 120 && js(%(getComputedStyle(document.querySelector(#{box.call("view").to_json})).borderTopColor)) == "rgba(0, 0, 0, 0)"
end
reach.call("view")
click(trigger.call("view"))
expect("a click opens the views on Week") { soon.call { open.call("view") && lit.call("view") == "Week" } }
click("##{id.call("view")}-option-2")
expect("a click on Month chooses it") { soon.call { !open.call("view") && text(trigger.call("view")) == "Month" } }

# A disabled selector opens nothing and explains itself.
owner = trigger.call("owner")
reach.call("owner")
click(owner)
expect("a click on a disabled selector opens nothing") { stays.call { !open.call("owner") } }
expect("it keeps its tab stop, aria-disabled, and posts nothing") do
  attr(owner, "aria-disabled") == "true" && js(%(document.querySelectorAll('#{root.call("owner")} input[type="hidden"]').length)).zero?
end
js("document.activeElement?.blur()")
hover(fruit)
reach.call("owner")
focus(owner)
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "Only admins can change the owner") } }
expect("and describes the trigger") { attr(owner, "aria-describedby").to_s.split.include?("#{id.call("owner")}-disabled-reason") }
press("Enter")
press(" ")
press("ArrowDown")
expect("Enter, Space and ArrowDown open nothing") { stays.call { !open.call("owner") && text(owner) == "Design" } }

# A read-only selector shows its value with no chevron and opens nothing.
plan = trigger.call("plan")
reach.call("plan")
click(plan)
expect("a read-only selector opens nothing") { stays.call { attr(plan, "aria-expanded") == "false" && count("##{id.call("plan")}-panel").zero? } }
expect("it is aria-readonly with no chevron, and still posts") do
  attr(plan, "aria-readonly") == "true" && count("#{root.call("plan")} [data-slot='astryx-component-selector-chevron']").zero? &&
    value(hidden.call("plan")) == "team"
end

# The original's SelectorOption, drawn by the option hashes and, with
# value_layout:, by the trigger.
part = ->(name, slot) { "#{root.call(name)} [data-slot='astryx-component-selector-#{slot}']" }
rect = ->(selector) { js(%((() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return { top: box.top, bottom: box.bottom, left: box.left, right: box.right }; })())) }
icon_of = ->(selector) { js(%(document.querySelector(#{selector.to_json})?.innerHTML ?? null)) }

# The default trigger shows the chosen row's icon and label on one line.
expect("the default Visibility trigger shows Private alone, 32px tall") do
  text(trigger.call("visibility-default")) == "Private" && height.call("visibility-default") == 32 &&
    count(part.call("visibility-default", "value-description")).zero?
end

# The stacked trigger: icon, label and description, one line taller.
stacked = trigger.call("visibility-stacked")
posted = "#{root.call("visibility-stacked")} input[type='hidden'][name='visibility_stacked']"
expect("the stacked trigger shows Private over its description, exactly one line taller (52px)") do
  text(part.call("visibility-stacked", "value-label")) == "Private" &&
    text(part.call("visibility-stacked", "value-description")) == "Only members can access this space and its content." &&
    height.call("visibility-stacked") == 52 &&
    rect.call(part.call("visibility-stacked", "value-description"))["top"] >= rect.call(part.call("visibility-stacked", "value-label"))["bottom"] - 0.5
end
expect("its value text is one string, and it is still a combobox named Visibility") do
  js(%(document.getElementById(#{"#{id.call("visibility-stacked")}-value".to_json}).textContent)) ==
    "Private Only members can access this space and its content." &&
    attr(stacked, "role") == "combobox" && attr(stacked, "aria-labelledby").nil? &&
    js(%(document.getElementById(#{id.call("visibility-stacked").to_json}).labels[0]?.textContent.trim())) == "Visibility"
end
expect("the trigger draws the row's lock icon") do
  icon_of.call(part.call("visibility-stacked", "value-icon")) == icon_of.call("##{id.call("visibility-stacked")}-option-0 [data-slot='astryx-component-selector-option-icon']")
end
reach.call("visibility-stacked")
click(stacked)
expect("a click opens the visibility list on Private") { soon.call { open.call("visibility-stacked") && lit.call("visibility-stacked") == "Private" } }
click("##{id.call("visibility-stacked")}-option-1")
expect("choosing Public shows its label, description and globe in the trigger") do
  soon.call do
    !open.call("visibility-stacked") && text(part.call("visibility-stacked", "value-label")) == "Public" &&
      text(part.call("visibility-stacked", "value-description")) == "Anyone at the company can find and join this space." &&
      icon_of.call(part.call("visibility-stacked", "value-icon")) == icon_of.call("##{id.call("visibility-stacked")}-option-1 [data-slot='astryx-component-selector-option-icon']")
  end
end
expect("the field posts public, the event says Public, and the trigger keeps its height") do
  value(posted) == "public" && changes.call.last == { "value" => "public", "label" => "Public" } &&
    height.call("visibility-stacked") == 52
end
shot("stacked-value")
reach.call("visibility-stacked")
focus(stacked)
press("ArrowDown")
expect("ArrowDown opens the list on Public") { soon.call { open.call("visibility-stacked") && lit.call("visibility-stacked") == "Public" } }
press("ArrowUp")
press("Enter")
expect("ArrowUp and Enter choose Private again, replacing both lines") do
  soon.call do
    !open.call("visibility-stacked") && text(stacked) == "Private Only members can access this space and its content." &&
      value(posted) == "private"
  end
end

# The inline trigger and inline rows: the description beside the name.
assignee = trigger.call("assignee")
expect("the inline trigger shows Alice Johnson and Owner on one line, 32px tall") do
  label = rect.call(part.call("assignee", "value-label"))
  line = rect.call(part.call("assignee", "value-description"))
  text(assignee) == "Alice Johnson Owner" && height.call("assignee") == 32 &&
    (label["top"] - line["top"]).abs < 0.5 && line["left"] > label["right"]
end
reach.call("assignee")
click(assignee)
expect("the assignee list opens on Alice Johnson") { soon.call { open.call("assignee") && lit.call("assignee") == "Alice Johnson" } }
expect("an inline row keeps its label and description on one line, the description after the label") do
  row = "##{id.call("assignee")}-option-1"
  label = rect.call("#{row} [data-slot='astryx-component-selector-option-label']")
  line = rect.call("#{row} [data-slot='astryx-component-selector-option-description']")
  attr("#{row} [data-slot='astryx-component-selector-option-content']", "data-layout") == "inline" &&
    (label["top"] - line["top"]).abs < 0.5 && line["left"] > label["right"]
end
shot("inline-rows")
click("##{id.call("assignee")}-option-1")
expect("choosing Bob Smith shows Bob Smith and Editor in the trigger") do
  soon.call { !open.call("assignee") && text(assignee) == "Bob Smith Editor" && value(hidden.call("assignee")) == "bob" }
end
click("#{root.call("assignee")} button[data-slot='astryx-component-selector-clear']")
expect("clearing it shows the placeholder alone, the description hidden") do
  soon.call do
    text(assignee) == "Choose a person..." && !visible?(part.call("assignee", "value-description")) &&
      value(hidden.call("assignee")) == "" && changes.call.last == { "value" => nil, "label" => nil }
  end
end
reach.call("assignee")
click(assignee)
expect("the cleared list opens on its first row") { soon.call { open.call("assignee") && lit.call("assignee") == "Alice Johnson" } }
click("##{id.call("assignee")}-option-2")
expect("choosing Carol Diaz brings the description back") do
  soon.call { text(assignee) == "Carol Diaz Viewer" && visible?(part.call("assignee", "value-description")) }
end

# End content: after the text at the row's end, before the chosen row's check.
reach.call("folder")
click(trigger.call("folder"))
# The folders end the page, so their list is held inside the window above
# the trigger and the resting pointer may highlight another row.
expect("the folders open, Inbox chosen") do
  soon.call { open.call("folder") && attr("##{id.call("folder")}-option-0", "aria-selected") == "true" }
end
expect("a row's count sits at the row's end, after its label") do
  row = "##{id.call("folder")}-option-1"
  ending = rect.call("#{row} [data-slot='astryx-component-selector-option-end']")
  content = rect.call("#{row} [data-slot='astryx-component-selector-option-content']")
  label = rect.call("#{row} [data-slot='astryx-component-selector-option-label']")
  box = rect.call(row)
  text("#{row} [data-slot='astryx-component-selector-option-end']") == "3" && (ending["right"] - content["right"]).abs < 0.5 &&
    (box["right"] - 8 - content["right"]).abs < 0.5 && ending["left"] > label["right"]
end
expect("the chosen row's check follows its count, at the row's end") do
  row = "##{id.call("folder")}-option-0"
  ending = rect.call("#{row} [data-slot='astryx-component-selector-option-end']")
  check = rect.call("#{row} [data-slot='astryx-component-selector-mark']")
  box = rect.call(row)
  check["left"] >= ending["right"] + 7.5 && (box["right"] - 8 - check["right"]).abs < 0.5
end
expect("the count is in the muted foreground, a row without one has none") do
  js(%(getComputedStyle(document.querySelector("##{id.call("folder")}-option-1 [data-slot='astryx-component-selector-option-end']")).color)) ==
    js(%(getComputedStyle(document.querySelector("##{id.call("assign")}-option-0 [data-slot='astryx-component-selector-option-description']")).color)) &&
    count("##{id.call("folder")}-option-3 [data-slot='astryx-component-selector-option-end']").zero?
end
shot("end-content")
press("Escape")
expect("Escape shuts the folders") { soon.call { !open.call("folder") } }

# The showcase's role picker: a user icon and a description on every row.
reach.call("assign")
click(trigger.call("assign"))
expect("the roles open on Editor, each row with its icon and description") do
  soon.call { open.call("assign") && lit.call("assign") == "Editor" } &&
    count("##{id.call("assign")}-listbox [data-slot='astryx-component-selector-option-icon']") == 4 &&
    count("##{id.call("assign")}-listbox [data-slot='astryx-component-selector-option-description']") == 4
end
shot("roles")
press("Escape")
expect("Escape shuts the roles") { soon.call { !open.call("assign") } }

# value_icon: false keeps the row's icon out of the trigger, at load and after a choice.
value_icon = part.call("assign", "value-icon")
expect("the role picker's trigger reads Editor with no icon at load") do
  text(trigger.call("assign")) == "Editor" && count("#{value_icon} svg").zero? &&
    js(%(document.querySelector(#{value_icon.to_json}).hidden)) == true
end
click(trigger.call("assign"))
expect("the roles open again") { soon.call { open.call("assign") } }
expect("the role rows keep their icons") { soon.call { count("##{id.call("assign")}-listbox [data-slot='astryx-component-selector-option-icon']") == 4 } }
click("##{id.call("assign")}-option-2")
expect("choosing Viewer shows Viewer and still no icon") do
  soon.call do
    !open.call("assign") && text(trigger.call("assign")) == "Viewer" && count("#{value_icon} svg").zero? &&
      js(%(document.querySelector(#{value_icon.to_json}).hidden)) == true
  end
end
expect("the visibility pair still shows the chosen icon in its trigger") do
  count("#{part.call("visibility-default", "value-icon")} svg") == 1 && count("#{part.call("visibility-stacked", "value-icon")} svg") == 1
end

# The value from outside: a button's command "--value" and the value
# attribute set the value with no change event.
before = changes.call.length
reach.call("fruit")
click(text: "Choose Mango")
expect("the Choose Mango command shows Mango in the trigger and the hidden field") do
  soon.call { text(fruit) == "Mango" && value(hidden.call("fruit")) == "Mango" }
end
expect("marks Mango's row chosen, alone") do
  js(%(Array.from(document.querySelectorAll("##{id.call("fruit")}-listbox [aria-selected='true']")).map((row) => row.dataset.value))) == [ "Mango" ] &&
    !attr(root.call("fruit"), "data-has-value").nil?
end
expect("and dispatches no change") { changes.call.length == before }
value_attribute = "data-community--astryx-component-selector-value-value"
expect("the value attribute follows it") { attr(root.call("fruit"), value_attribute) == "Mango" }
js(%(void document.querySelector(#{root.call("fruit").to_json}).setAttribute(#{value_attribute.to_json}, "Banana")))
expect("writing the value attribute chooses Banana") do
  soon.call { text(fruit) == "Banana" && value(hidden.call("fruit")) == "Banana" && attr("##{id.call("fruit")}-option-1", "aria-selected") == "true" }
end
js(%(void document.querySelector(#{root.call("fruit").to_json}).setAttribute(#{value_attribute.to_json}, "")))
expect("an empty value empties it back to the placeholder") do
  soon.call { text(fruit) == "Select a fruit..." && value(hidden.call("fruit")).empty? && attr(root.call("fruit"), "data-has-value").nil? }
end
expect("still with no change event") { changes.call.length == before }
click(fruit)
expect("the list opens with nothing chosen") { soon.call { open.call("fruit") && count("##{id.call("fruit")}-listbox [aria-selected='true']").zero? } }
click("##{id.call("fruit")}-option-3")
expect("a person's choice still dispatches change, and the attribute follows it") do
  soon.call { !open.call("fruit") && changes.call.length == before + 1 && attr(root.call("fruit"), value_attribute) == "Mango" }
end
click(text: "Choose Mango")
expect("the command on the value it already has changes nothing") do
  stays.call { text(fruit) == "Mango" && changes.call.length == before + 1 }
end

# A value written to the attribute before the controller connected shows at
# once on connect, with no change event; a selector nothing touched keeps the
# server's value.
fruit_root = root.call("fruit")
expect("a selector nothing touched shows the server's value") { text(fruit) == "Mango" && value(hidden.call("fruit")) == "Mango" }
js(<<~JS)
  (() => {
    const root = document.querySelector(#{fruit_root.to_json});
    const parent = root.parentNode;
    const next = root.nextSibling;
    root.remove();
    root.setAttribute(#{value_attribute.to_json}, "Orange");
    parent.insertBefore(root, next);
    return true;
  })()
JS
expect("an attribute changed while disconnected shows in the label, the hidden field and the chosen row on connect") do
  soon.call do
    text(fruit) == "Orange" && value(hidden.call("fruit")) == "Orange" &&
      js(%(Array.from(document.querySelectorAll("##{id.call("fruit")}-listbox [aria-selected='true']")).map((row) => row.dataset.value))) == [ "Orange" ]
  end
end
expect("and dispatches no change") { stays.call { changes.call.length == before + 1 } }

# The status a host's script sets (live_status: true).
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
glyphs = ->(name) { js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} [data-slot='astryx-component-selector-status']".to_json})).map((glyph) => glyph.dataset.status))) }
chevron = ->(name) { count("#{root.call(name)} [data-slot='astryx-component-selector-chevron']") }
message = ->(name) { "##{id.call(name)}-status" }
boxes = ->(name) { js(%(document.querySelectorAll(#{message.call(name).to_json}).length)) }
held = lambda do |name, type, words|
  attr(root.call(name), "data-status") == type && glyphs.call(name) == [ type ] && chevron.call(name).zero? &&
    boxes.call(name) == 1 && attr(message.call(name), "data-type") == type && text(message.call(name)) == words &&
    attr(trigger.call(name), "aria-describedby") == "#{id.call(name)}-status"
end

reach.call("role-error")
expect("the live role starts on the server's error, its glyph in the chevron's place") do
  held.call("role-error", "error", "Please select a role") && attr(trigger.call("role-error"), "aria-invalid") == "true"
end
live.call("role-error", "", "")
expect("clearing it brings the chevron back and takes every status part away") do
  soon.call { chevron.call("role-error") == 1 } && glyphs.call("role-error").empty? && boxes.call("role-error").zero? &&
    attr(root.call("role-error"), "data-status").nil? && attr(trigger.call("role-error"), "aria-invalid").nil? &&
    attr(trigger.call("role-error"), "aria-describedby").nil?
end
live.call("role-error", "warning", "Viewer has limited access")
expect("a warning written in takes the chevron's place with its glyph and message") do
  soon.call { held.call("role-error", "warning", "Viewer has limited access") } && attr(trigger.call("role-error"), "aria-invalid").nil?
end
live.call("role-error", "error", "Choose a role to continue")
expect("an error written in swaps them for the error's and marks the trigger invalid") do
  soon.call { held.call("role-error", "error", "Choose a role to continue") } && attr(trigger.call("role-error"), "aria-invalid") == "true"
end
shot("live-error")
click(trigger.call("role-error"))
expect("the list still opens") { soon.call { open.call("role-error") } }
press("Escape")
expect("and shuts") { soon.call { !open.call("role-error") } }

# A ghost selector's tooltip glyph.
reach.call("density")
# The tooltip variant's glyph button draws its glyph as the attached glyph
# is drawn: in the status colour, 16px, at rest and hovered.
status_colour = lambda do |type|
  css = { "error" => "var(--destructive)", "warning" => "var(--warning-strong, var(--warning))", "success" => "var(--success-strong, var(--success))" }.fetch(type)
  js(%((() => { const probe = document.createElement("span"); probe.style.color = #{css.to_json}; document.body.append(probe); const colour = getComputedStyle(probe).color; probe.remove(); return colour; })()))
end
glyph_drawn = lambda do |name, type|
  selector = "#{root.call(name)} [data-slot='astryx-component-selector-status'] button"
  drawn = js(%((() => { const button = document.querySelector(#{selector.to_json}); const svg = button?.querySelector("svg"); if (!svg) return null; const box = svg.getBoundingClientRect(); return { button: getComputedStyle(button).color, svg: getComputedStyle(svg).color, width: box.width, height: box.height }; })()))
  wanted = status_colour.call(type)
  !drawn.nil? && drawn["button"] == wanted && drawn["svg"] == wanted && drawn["width"].round(1) == 16 && drawn["height"].round(1) == 16
end

expect("the server's tooltip-variant warning glyph is the warning colour at 16px") { soon.call { glyph_drawn.call("density", "warning") } }
density_tip = "#{root.call("density")} [data-slot='astryx-component-selector-status'] button"
live.call("density", "error", "Density is locked")
expect("a tooltip-variant error shows the error glyph as a button, its words hidden in the field") do
  soon.call { glyphs.call("density") == [ "error" ] } && attr(density_tip, "aria-label") == "Error details" &&
    text(message.call("density")) == "Density is locked" && attr(trigger.call("density"), "aria-invalid") == "true"
end
live.call("density", "", "")
expect("cleared, the ghost selector's chevron comes back") do
  soon.call { glyphs.call("density").empty? } && chevron.call("density") == 1 && boxes.call("density").zero?
end

# The tooltip variant's glyph in each status colour, at 16px.
reach.call("density")
%w[error warning success].each do |type|
  live.call("density", type, "Density is #{type}")
  expect("a tooltip-variant #{type} glyph is the #{type} colour at 16px, at rest and hovered") do
    soon.call { glyphs.call("density") == [ type ] && glyph_drawn.call("density", type) } &&
      (hover("#{root.call("density")} [data-slot='astryx-component-selector-status'] button"); sleep 0.3; glyph_drawn.call("density", type))
  end
end

# Host markup in the rows and the trigger (the original's ReactNode icon,
# renderValue and renderOption): the server draws it once per option and a
# choice only copies it, with no id on the page twice.
dot_in = ->(selector) { js(%(document.querySelector(#{selector.to_json})?.querySelector('[data-slot="astryx-component-status-dot"]')?.dataset.variant ?? null)) }
ids_in = ->(selector) { js(%(document.querySelector(#{selector.to_json})?.querySelectorAll("[id]").length ?? -1)) }
shown_slot = ->(name, slot) { js(%((() => { const el = document.querySelector(#{part.call(name, slot).to_json}); return !!el && !el.hidden && el.getBoundingClientRect().width > 0; })())) }
last_change = -> { changes.call.last }

# Status dots: in every row and, for the chosen row, in the trigger.
expect("each status row leads with its status dot, 8px, hidden from assistive technology") do
  js(%(Array.from(document.querySelectorAll("##{id.call("status")}-listbox [data-slot='astryx-component-selector-option-icon'] [data-slot='astryx-component-status-dot']")).map((dot) => dot.dataset.variant))) ==
    %w[neutral accent warning success] &&
    attr("##{id.call("status")}-option-0 [data-slot='astryx-component-selector-option-icon']", "aria-hidden") == "true"
end
expect("the server draws In Progress with its accent dot in the trigger, 8px") do
  text(trigger.call("status")) == "In Progress" && dot_in.call(part.call("status", "value-icon")) == "accent" &&
    js(%(Math.round(document.querySelector(#{"#{part.call("status", "value-icon")} [data-slot='astryx-component-status-dot']".to_json}).getBoundingClientRect().width))) == 8
end
before = changes.call.length
reach.call("status")
focus(trigger.call("status"))
press("ArrowDown")
expect("ArrowDown opens the status list on In Progress") { soon.call { open.call("status") && lit.call("status") == "In Progress" } }
press("ArrowDown")
press("Enter")
expect("Enter chooses In Review: its warning dot is copied into the trigger, alone") do
  soon.call do
    !open.call("status") && text(trigger.call("status")) == "In Review" && dot_in.call(part.call("status", "value-icon")) == "warning" &&
      js(%(document.querySelectorAll(#{"#{part.call("status", "value-icon")} [data-slot='astryx-component-status-dot']".to_json}).length)) == 1 &&
      value(hidden.call("status")) == "in_review"
  end
end
expect("and dispatches change with In Review's value and label") do
  changes.call.length == before + 1 && last_change.call == { "value" => "in_review", "label" => "In Review" }
end
click(trigger.call("status"))
expect("a click opens it again") { soon.call { open.call("status") } }
click("##{id.call("status")}-option-3")
expect("a click on Done copies its success dot into the trigger") do
  soon.call { !open.call("status") && text(trigger.call("status")) == "Done" && dot_in.call(part.call("status", "value-icon")) == "success" }
end
expect("the copied dot carries no id") { ids_in.call(part.call("status", "value-icon")).zero? }

# Avatars: the chosen person's initials in the trigger.
initials = ->(name) { text("#{part.call(name, "value-icon")} [data-slot='astryx-component-avatar']") }
expect("the server draws Priya Shah's 20px avatar in the trigger") do
  initials.call("person") == "PS" &&
    js(%(Math.round(document.querySelector(#{"#{part.call("person", "value-icon")} [data-slot='astryx-component-avatar']".to_json}).getBoundingClientRect().width))) == 20
end
reach.call("person")
click(trigger.call("person"))
expect("the searchable list opens") { soon.call { open.call("person") } }
click("##{id.call("person")}-option-1")
expect("a click on Marcus Chen copies his avatar into the trigger") do
  soon.call { !open.call("person") && text("##{id.call("person")}-value") == "Marcus Chen" && initials.call("person") == "MC" }
end

# Badges: the rows are badges (row_content:) and so is the value
# (value_content:), in place of the icon and the label.
badge_in = ->(selector) { js(%((() => { const badge = document.querySelector(#{selector.to_json})?.querySelector('[data-slot="badge"]'); return badge ? [badge.innerText.trim(), Array.from(badge.classList).find((name) => name.startsWith("astryx-component-badge-")) ?? null] : null; })())) }
expect("each priority row is its badge alone") do
  js(%(Array.from(document.querySelectorAll("##{id.call("work-priority")}-listbox [data-slot='astryx-component-selector-row-content']")).map((row) => row.innerText.trim()))) == %w[High Mid Low None] &&
    count("##{id.call("work-priority")}-listbox [data-slot='astryx-component-selector-option-label']").zero?
end
expect("the trigger shows High's red badge alone: no label, no icon") do
  badge_in.call(part.call("work-priority", "value-content")) == [ "High", "astryx-component-badge-red" ] &&
    shown_slot.call("work-priority", "value-content") && !shown_slot.call("work-priority", "value-label") &&
    !shown_slot.call("work-priority", "value-icon") && text(trigger.call("work-priority")) == "High"
end
reach.call("work-priority")
focus(trigger.call("work-priority"))
press("ArrowDown")
expect("ArrowDown opens the priorities on High") { soon.call { open.call("work-priority") && lit.call("work-priority") == "High" } }
press("ArrowDown")
press("Enter")
expect("Enter chooses Mid: the trigger shows Mid's orange badge, and change carries its label") do
  soon.call do
    !open.call("work-priority") && badge_in.call(part.call("work-priority", "value-content")) == [ "Mid", "astryx-component-badge-orange" ] &&
      value("#{root.call("work-priority")} input[type='hidden'][name='work_priority']") == "mid"
  end && last_change.call == { "value" => "mid", "label" => "Mid" }
end
press("l")
expect("a letter on the shut trigger chooses Low by its label, its badge copied in") do
  soon.call { badge_in.call(part.call("work-priority", "value-content")) == [ "Low", "astryx-component-badge-yellow" ] }
end
expect("the copied badge carries no id") { ids_in.call(part.call("work-priority", "value-content")).zero? }

# Filter chips: the bare field name unset, the whole clause once set.
expect("the unset status chip reads Status, with no value content shown") do
  text(trigger.call("status-filter")) == "Status" && shown_slot.call("status-filter", "value-label") &&
    !shown_slot.call("status-filter", "value-content") && attr(root.call("status-filter"), "data-has-value").nil?
end
expect("the server draws the set priority chip as the whole clause") do
  text(trigger.call("priority-filter")) == "Priority is Urgent" && shown_slot.call("priority-filter", "value-content") &&
    !shown_slot.call("priority-filter", "value-label") &&
    js(%(document.getElementById(#{"#{id.call("priority-filter")}-value".to_json}).textContent)) == "Priority is Urgent"
end
before = changes.call.length
reach.call("status-filter")
click(trigger.call("status-filter"))
expect("a click opens the status chip's list") { soon.call { open.call("status-filter") } }
click("##{id.call("status-filter")}-option-3")
expect("a click on Overdue reads Status is Overdue; change carries the row's own label") do
  soon.call { !open.call("status-filter") && text(trigger.call("status-filter")) == "Status is Overdue" } &&
    !shown_slot.call("status-filter", "value-label") && last_change.call == { "value" => "overdue", "label" => "Overdue" } &&
    changes.call.length == before + 1
end
reach.call("priority-filter")
# A pointer resting where the list opens would highlight the row under it,
# as the original's row hover does: rest it on the words above the chips.
hover(text: "Filter chips: the bare field name unset, the whole clause once set.")
focus(trigger.call("priority-filter"))
press("ArrowDown")
expect("ArrowDown opens the priority chip on Urgent") { soon.call { open.call("priority-filter") && lit.call("priority-filter") == "Urgent" } }
press("ArrowDown")
press("Enter")
expect("Enter chooses High: Priority is High") do
  soon.call { !open.call("priority-filter") && text(trigger.call("priority-filter")) == "Priority is High" } &&
    value("#{root.call("priority-filter")} input[type='hidden'][name='priority_filter']") == "high"
end
js(%(void document.querySelector(#{root.call("priority-filter").to_json}).setAttribute(#{value_attribute.to_json}, "normal")))
expect("a value written from outside reads Priority is Normal, with no change event") do
  soon.call { text(trigger.call("priority-filter")) == "Priority is Normal" } && changes.call.length == before + 2
end
click("#{root.call("priority-filter")} [data-slot='astryx-component-selector-clear']")
expect("the clear button takes the clause out: the chip reads Priority again") do
  soon.call do
    text(trigger.call("priority-filter")) == "Priority" && shown_slot.call("priority-filter", "value-label") &&
      !shown_slot.call("priority-filter", "value-content") && count(part.call("priority-filter", "value-content")).zero? &&
      js(%(document.querySelector(#{part.call("priority-filter", "value-content").to_json}).childNodes.length)).zero?
  end && last_change.call == { "value" => nil, "label" => nil }
end
js(%(void document.getElementById("astryx-selector-demo-markup").scrollIntoView({ block: "start" })))
sleep 0.3
shot("markup")
reach.call("status")
click(trigger.call("status"))
expect("the status list opens over its trigger once more") { soon.call { open.call("status") } }
shot("markup-open")
press("Escape")
expect("and Escape shuts it") { soon.call { !open.call("status") } }
