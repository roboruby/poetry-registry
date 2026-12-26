# frozen_string_literal: true

# The typeahead's behaviour: a query that matches nothing opens the menu
# on its empty text; a query that matches filters the rows and highlights
# the first; ArrowDown and Enter choose, and the field shows the choice as
# a token with the hidden value set; Escape shuts an open menu; the clear
# button empties the value; the menu holds at most its limit; a disabled
# field opens nothing.
field = ->(name) { "astryx-typeahead-demo-#{name}" }
input = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-typeahead"]:has(##{field.call(name)})) }
menu = ->(name) { "##{field.call(name)}-menu" }
shown = lambda do |name|
  js(%(Array.from(document.querySelectorAll("#{menu.call(name)} [data-slot='autocomplete-item']")) ) +
     %(.filter((row) => !row.hidden && !row.closest("[hidden]")).map((row) => row.querySelector("[data-slot$='item-label']").textContent)))
end
open = ->(name) { js(%(document.querySelector(#{menu.call(name).to_json}).matches(":popover-open"))) }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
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

# The wiring: a combobox over a listbox, named by the field's label.
fruit = input.call("fruit")
expect("the input is a combobox for a list, shut") do
  attr(fruit, "role") == "combobox" && attr(fruit, "aria-autocomplete") == "list" && attr(fruit, "aria-expanded") == "false" &&
    attr(fruit, "aria-controls") == "#{field.call("fruit")}-listbox"
end
expect("the label names the input") { js(%(document.getElementById(#{field.call("fruit").to_json}).labels[0]?.textContent.trim())) == "Fruit" }
expect("the field is 32px tall at md") { js(%(document.querySelector('#{root.call("fruit")} .astryx-component-typeahead-box').getBoundingClientRect().height)).round == 32 }
expect("the small field is 28px and the large 36px") do
  js(%(document.querySelector('#{root.call("small")} .astryx-component-typeahead-box').getBoundingClientRect().height)).round == 28 &&
    js(%(document.querySelector('#{root.call("department")} .astryx-component-typeahead-box').getBoundingClientRect().height)).round == 36
end

# A query that matches nothing: the menu opens on the empty text.
reach.call("fruit")
focus(fruit)
expect("focus alone opens nothing without entries on focus") { stays.call { !open.call("fruit") } }
type("zzz")
expect("a query that matches nothing opens the menu on its empty text") do
  soon.call { open.call("fruit") && visible?("##{field.call("fruit")}-listbox [data-slot='astryx-component-typeahead-empty']") }
end
expect("the empty text reads No results found") { text("##{field.call("fruit")}-listbox [data-slot='astryx-component-typeahead-empty']") == "No results found" }
expect("and no row shows") { shown.call("fruit").empty? }
shot("empty")

# A query that matches: the rows filter and the first is highlighted.
3.times { press("Backspace") }
expect("an emptied query shuts the menu") { soon.call { !open.call("fruit") } }
type("e")
expect("the query e shows the six fruits holding an e") do
  soon.call { open.call("fruit") && shown.call("fruit") == %w[Apple Cherry Date Elderberry Grape Honeydew] }
end
expect("the first row is highlighted") do
  soon.call { attr(fruit, "aria-activedescendant") == js(%(document.querySelector("#{menu.call("fruit")} [data-highlighted]")?.id)) && text("#{menu.call("fruit")} [data-highlighted] [data-slot$='item-label']") == "Apple" }
end
expect("the menu sits under the field, at least as wide") do
  js(<<~JS)
    (() => {
      const box = document.querySelector('#{root.call("fruit")} .astryx-component-typeahead-box').getBoundingClientRect()
      const panel = document.querySelector(#{menu.call("fruit").to_json}).getBoundingClientRect()
      return Math.abs(panel.top - box.bottom - 4) < 1.5 && Math.abs(panel.left - box.left) < 1.5 && panel.width >= box.width - 0.5
    })()
  JS
end
shot("open")

# ArrowDown and Enter choose the second row.
press("ArrowDown")
expect("ArrowDown moves the highlight to Cherry") { soon.call { text("#{menu.call("fruit")} [data-highlighted] [data-slot$='item-label']") == "Cherry" } }
press("Enter")
expect("Enter chooses: the menu shuts") { soon.call { !open.call("fruit") && attr(fruit, "aria-expanded") == "false" } }
token = "#{root.call("fruit")} [data-slot='astryx-component-typeahead-lane'] > [data-slot='astryx-component-token']"
expect("the field shows Cherry as a token") { soon.call { visible?(token) && text("#{token} [data-slot='astryx-component-token-label']") == "Cherry" } }
expect("the hidden value is cherry and the input is empty") do
  value("#{root.call("fruit")} input[type='hidden'][name='fruit']") == "cherry" && value(fruit) == ""
end
expect("the token's button takes focus") { soon.call { active.start_with?("button astryx-component-token-control") } }
expect("Cherry's row is chosen") { attr("#{menu.call("fruit")} [data-value='cherry']", "aria-selected") == "true" }
shot("chosen")

# A press on the token edits; Escape shuts the menu, then puts the token back.
click(token)
expect("a press on the token puts Cherry back in the input, the menu open") do
  soon.call { value(fruit) == "Cherry" && open.call("fruit") && active.start_with?("input") }
end
press("Escape")
expect("Escape shuts the menu") { soon.call { !open.call("fruit") } }
expect("and keeps the edit") { stays.call { value(fruit) == "Cherry" } }
press("Escape")
expect("a second Escape puts the token back and focuses it") do
  soon.call { visible?(token) && value(fruit) == "" && active.start_with?("button astryx-component-token-control") }
end

# The clear button empties the value.
clear = "#{root.call("fruit")} button[data-slot='astryx-component-typeahead-clear']"
expect("the clear button shows while a value is chosen, named Clear selection") { visible?(clear) && attr(clear, "aria-label") == "Clear selection" }
click(clear)
expect("the clear button empties the value") do
  soon.call { value("#{root.call("fruit")} input[type='hidden'][name='fruit']") == "" && !visible?(token) && !visible?(clear) }
end
expect("and focuses the input") { soon.call { active.start_with?("input") } }
expect("no row is chosen") { count("#{menu.call("fruit")} [aria-selected='true']").zero? && js(%(document.querySelectorAll("#{menu.call("fruit")} [aria-selected='true']").length)).zero? }

# Entries on focus, capped: the menu opens on focus with three rows.
reach.call("country")
click(input.call("country"))
expect("entries on focus open the menu on focus") { soon.call { open.call("country") } }
expect("max_menu_items: 3 shows three rows") { soon.call { shown.call("country") == %w[Australia Brazil Canada] } }
type("an")
expect("a query keeps the cap: three of the matches") { soon.call { shown.call("country") == %w[Canada France Germany] } }
press("Escape")
expect("Escape shuts it") { soon.call { !open.call("country") } }

# Rows with a start and a description: the team opens on focus.
reach.call("member")
click(input.call("member"))
expect("the team opens on focus, five rows with a role under each name") do
  soon.call { open.call("member") && shown.call("member").size == 5 }
end
expect("each row holds an icon, the name and the role") do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{menu.call("member")} [data-slot='autocomplete-item']".to_json})).every((row) =>
      !!row.querySelector("[data-slot$='item-start'] svg") && row.querySelector("[data-slot$='item-description']")?.textContent.length > 0)
  JS
end
shot("people")
press("Escape")
expect("Escape shuts the team") { soon.call { !open.call("member") } }

# Editing a chosen person: the avatar row shows its check.
reach.call("assignee")
assignee_token = "#{root.call("assignee")} [data-slot='astryx-component-typeahead-lane'] > [data-slot='astryx-component-token']"
click(assignee_token)
expect("editing Carol Williams shows her row, chosen, with her avatar") do
  soon.call do
    open.call("assignee") && shown.call("assignee") == [ "Carol Williams" ] &&
      visible?("#{menu.call("assignee")} [data-value='carol'] [data-slot='astryx-component-typeahead-check']") &&
      js(%(!!document.querySelector("#{menu.call("assignee")} [data-value='carol'] [data-slot$='item-start'] [data-slot*='avatar']")))
  end
end
shot("assignee")
press("Escape")
press("Escape")
expect("two Escapes put Carol Williams back") { soon.call { visible?(assignee_token) && value("#{root.call("assignee")} input[type='hidden']") == "carol" } }

# Backspace on a chosen token clears it and says so.
reach.call("small")
small_token = "#{root.call("small")} [data-slot='astryx-component-typeahead-lane'] > [data-slot='astryx-component-token']"
expect("the small field shows Fig, 20px tall") do
  text("#{small_token} [data-slot='astryx-component-token-label']") == "Fig" && js(%(document.querySelector(#{small_token.to_json}).getBoundingClientRect().height)).round == 20
end
focus("#{small_token} button")
press("Backspace")
expect("Backspace on the token clears it") { soon.call { !visible?(small_token) && value("#{root.call("small")} input[type='hidden']") == "" } }
expect("and says Cleared Fig") { soon.call { text("#{root.call("small")} [data-slot='astryx-component-typeahead-live']") == "Cleared Fig" } }

# The error status: the edge is the destructive colour, the input invalid.
office = input.call("office")
expect("an error marks the input invalid and describes it by the message") do
  attr(office, "aria-invalid") == "true" && attr(office, "aria-describedby").to_s.include?("#{field.call("office")}-status")
end

# A disabled field opens nothing and explains itself.
reach.call("locked")
locked_token = "#{root.call("locked")} [data-slot='astryx-component-typeahead-lane'] > [data-slot='astryx-component-token']"
click(locked_token)
expect("a press on a disabled field opens nothing") { stays.call { !open.call("locked") && value(input.call("locked")) == "" } }
expect("its token keeps a tab stop, aria-disabled") { attr("#{locked_token} button", "aria-disabled") == "true" }
js("document.activeElement?.blur()")
hover(office)
focus("#{locked_token} button")
press("Backspace")
expect("Backspace on a disabled token keeps the value") { stays.call { value("#{root.call("locked")} input[type='hidden']") == "bob" } }
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "Only the owner can change the reviewer") } }
press("Tab")

# The status a host's script sets (live_status: true): it writes the
# field's status and message values, and the edge, the glyph, the message,
# aria-invalid and aria-describedby follow together.
live = lambda do |name, status, message = ""|
  js(<<~JS)
    (() => {
      const root = document.getElementById(#{field.call(name).to_json}).closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json});
      return true;
    })()
  JS
end
glyphs = ->(name) { js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} [data-slot='astryx-component-typeahead-status']".to_json})).map((glyph) => glyph.dataset.status))) }
edge = ->(name) { attr(root.call(name), "data-status") }
message = ->(name) { "##{field.call(name)}-status" }
boxes = ->(name) { js(%(document.querySelectorAll(#{message.call(name).to_json}).length)) }
held = lambda do |name, type, words|
  edge.call(name) == type && glyphs.call(name) == [ type ] && boxes.call(name) == 1 &&
    attr(message.call(name), "data-type") == type && text(message.call(name)) == words &&
    attr(input.call(name), "aria-describedby") == "#{field.call(name)}-status"
end

reach.call("office")
expect("the live office starts on the server's error, with its glyph and message") do
  held.call("office", "error", "Please select an office location") && attr(office, "aria-invalid") == "true"
end
live.call("office", "", "")
expect("clearing it takes every status part away") do
  soon.call { glyphs.call("office").empty? } && edge.call("office").nil? && boxes.call("office").zero? &&
    attr(office, "aria-invalid").nil? && attr(office, "aria-describedby").nil?
end
live.call("office", "warning", "Check the office list.")
expect("a warning written in shows its edge, glyph and message and takes aria-invalid off") do
  soon.call { held.call("office", "warning", "Check the office list.") } && attr(office, "aria-invalid").nil?
end
live.call("office", "error", "Choose an office to continue.")
expect("an error written in swaps them and marks the input invalid") do
  soon.call { held.call("office", "error", "Choose an office to continue.") } && attr(office, "aria-invalid") == "true"
end
expect("the error edge is the destructive colour") do
  js(%((() => { const probe = document.createElement("i"); probe.style.color = "var(--destructive)"; document.body.append(probe);
    const want = getComputedStyle(probe).color; probe.remove();
    return getComputedStyle(document.querySelector(#{"#{root.call("office")} .astryx-component-typeahead-box".to_json})).borderTopColor === want })())).to_s == "true"
end
shot("live-error")
click(office)
type("lon")
expect("the field still searches under a live error") { soon.call { open.call("office") && shown.call("office").include?("London") } }
press("Escape")
live.call("office", "", "")
expect("clearing again leaves nothing behind") do
  soon.call { glyphs.call("office").empty? } && edge.call("office").nil? && boxes.call("office").zero? &&
    attr(office, "aria-invalid").nil? && attr(office, "aria-describedby").nil?
end

# Tooltip: the glyph is a button whose tooltip shows the message, drawn as
# the attached glyph is: 20px in the status colour.
reach.call("approver")
tip = "#{root.call("approver")} [data-slot='astryx-component-typeahead-status'] button"
expect("the server's tooltip glyph is a button in the status colour at 20px") do
  js(%((() => { const button = document.querySelector(#{tip.to_json}); const wrap = button.closest("[data-slot='astryx-component-typeahead-status']");
    return [getComputedStyle(button).color === getComputedStyle(wrap).color, Math.round(button.querySelector("svg").getBoundingClientRect().width)].join("|") })())) == "true|20"
end
live.call("approver", "error", "This approver left the company.")
expect("a tooltip-variant error shows the error glyph as a button named Error details") do
  soon.call { glyphs.call("approver") == [ "error" ] } && attr(tip, "aria-label") == "Error details" && edge.call("approver") == "error"
end
expect("its hidden message says the words and describes the input") do
  text(message.call("approver")) == "This approver left the company." && attr(message.call("approver"), "data-slot") == "astryx-component-field-message" &&
    attr(input.call("approver"), "aria-describedby") == "#{field.call("approver")}-status" && attr(input.call("approver"), "aria-invalid") == "true"
end
expect("the stamped glyph is in the status colour at 20px") do
  js(%((() => { const button = document.querySelector(#{tip.to_json}); const wrap = button.closest("[data-slot='astryx-component-typeahead-status']");
    return [getComputedStyle(button).color === getComputedStyle(wrap).color, Math.round(button.querySelector("svg").getBoundingClientRect().width)].join("|") })())) == "true|20"
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus(tip)
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "This approver left the company.") } }
press("Escape")
live.call("approver", "warning")
expect("a status with no message shows the plain glyph, not a button") do
  soon.call { glyphs.call("approver") == [ "warning" ] } && count(tip).zero? && boxes.call("approver").zero? &&
    attr(input.call("approver"), "aria-describedby").nil?
end
