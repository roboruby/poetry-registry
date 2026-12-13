# frozen_string_literal: true

# The number input's behaviour: the field at rest in words and focused as
# the plain number; ArrowUp and the wheel stepping; typed text kept as a
# draft and committed on blur; text that is no number refused at Enter with
# Invalid number and kept through blur; grouped text read; a number past a
# bound clamped; the clear button; the steppers at their bounds, a click
# and a hold that commits once; a fraction refused in a whole-number
# field; cents stepping; a host's warning replaced and a host's error
# kept; a number written by a host's script and a morph; a disabled field
# that takes nothing and explains itself; a read-only field; the box alone.
field = ->(name) { "astryx-number-input-demo-#{name}" }
input = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-number-input"]:has(##{field.call(name)})) }
hidden = ->(name) { "#{root.call(name)} input[type='hidden']" }
button = ->(name, direction) { "#{root.call(name)} [data-slot='astryx-component-number-input-#{direction}']" }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
end
select_all = ->(name) { js(%(void document.getElementById(#{field.call(name).to_json}).select())) }
height = ->(name) { js(%(document.querySelector('#{root.call(name)} .astryx-component-number-input-box').getBoundingClientRect().height)).round }
changes = ->(name) { JSON.parse(js(%(JSON.stringify(window.numberInputChanges.filter((change) => change.id === #{field.call(name).to_json}).map((change) => change.value))))) }
errors = -> { JSON.parse(js("JSON.stringify(window.numberInputErrors)")) }
disabled = ->(name, direction) { attr(button.call(name, direction), "aria-disabled") == "true" }
pointer = lambda do |name, direction, type|
  js(%(void document.querySelector(#{button.call(name, direction).to_json}).dispatchEvent(new PointerEvent(#{type.to_json}, { bubbles: true, cancelable: true, button: 0, pointerId: 1, pointerType: "mouse", isPrimary: true }))))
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
  window.numberInputChanges = [];
  window.numberInputErrors = [];
  document.addEventListener("community--astryx-component-number-input:change", (event) => {
    window.numberInputChanges.push({ id: event.target.querySelector("input[role='spinbutton']")?.id, value: event.detail.value });
  });
  document.addEventListener("community--astryx-component-number-input:entry-error", (event) => {
    window.numberInputErrors.push(event.detail.error ? event.detail.error.kind : null);
  });
  return true;
  })()
JS

# At rest: the number in words, the units, the sizes, the host's states.
quantity = input.call("quantity")
expect("Quantity reads 0 items at rest and posts 0") { value(quantity) == "0 items" && value(hidden.call("quantity")) == "0" }
expect("the input is a spinbutton named by its label, with 0 items as its value text") do
  attr(quantity, "role") == "spinbutton" && attr(quantity, "aria-valuenow") == "0" && attr(quantity, "aria-valuetext") == "0 items" &&
    js(%(document.getElementById(#{field.call("quantity").to_json}).labels[0]?.textContent.trim())) == "Quantity"
end
expect("the steppers are named after the field and kept out of the tab order") do
  attr(button.call("quantity", "increment"), "aria-label") == "Increment Quantity" &&
    attr(button.call("quantity", "decrement"), "aria-label") == "Decrement Quantity" && attr(button.call("quantity", "increment"), "tabindex") == "-1"
end
expect("the stepper column is 16px wide and spans the box inside its border") do
  js(%((() => { const c = document.querySelector(#{"#{root.call("quantity")} [data-slot='astryx-component-number-input-steppers']".to_json}).getBoundingClientRect();
    const b = document.querySelector(#{"#{root.call("quantity")} .astryx-component-number-input-box".to_json}).getBoundingClientRect();
    return Math.round(c.width) === 16 && Math.round(c.height) === Math.round(b.height) - 2 && Math.round(b.right - c.right) === 1 })()))
end
expect("the field is 32px tall at md, 28px at sm and 36px at lg") { height.call("quantity") == 32 && height.call("small") == 28 && height.call("large") == 36 }
expect("the units describe the input") { attr(input.call("progress"), "aria-describedby").to_s.split.include?("#{field.call("progress")}-units") }
expect("the host's error marks the input invalid and describes it by the message") do
  attr(input.call("budget"), "aria-invalid") == "true" && attr(input.call("budget"), "aria-describedby").to_s.include?("#{field.call("budget")}-status")
end
expect("Guests at its greatest number has its increment disabled") { disabled.call("guests", "increment") && !disabled.call("guests", "decrement") }

# Focus shows the plain number; ArrowUp steps.
reach.call("quantity")
focus(quantity)
expect("focus shows the plain number") { soon.call { value(quantity) == "0" } }
press("ArrowUp")
expect("ArrowUp steps to 1 and commits it") { soon.call { value(quantity) == "1" && value(hidden.call("quantity")) == "1" && changes.call("quantity") == [ 1 ] } }
press("ArrowDown")
press("ArrowDown")
expect("two ArrowDowns reach -1 with no bound below") { soon.call { value(hidden.call("quantity")) == "-1" } }
js(%(void document.getElementById(#{field.call("quantity").to_json}).dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowUp", shiftKey: true, bubbles: true, cancelable: true }))))
expect("a modified arrow does nothing") { stays.call { value(hidden.call("quantity")) == "-1" } }

# Typing is a draft until blur.
select_all.call("quantity")
type("12")
expect("typed 12 stays a draft: nothing commits yet") { stays.call { value(hidden.call("quantity")) == "-1" && value(quantity) == "12" } }
press("Tab")
expect("blur commits 12 and writes 12 items") { soon.call { value(hidden.call("quantity")) == "12" && value(quantity) == "12 items" } }
expect("one change event carried 12") { changes.call("quantity").last == 12 }

# Text that is no number is refused at Enter and kept through blur.
reach.call("quantity")
focus(quantity)
select_all.call("quantity")
type("abc")
expect("abc shows nothing while it is typed") { stays.call { attr(quantity, "aria-invalid").nil? } }
press("Enter")
expect("Enter refuses it: the input is invalid, the text stays, nothing commits") do
  soon.call { attr(quantity, "aria-invalid") == "true" && value(quantity) == "abc" && value(hidden.call("quantity")) == "12" }
end
expect("Invalid number shows under the field and describes the input") do
  visible?("##{field.call("quantity")}-entry-error [data-slot='astryx-component-field-status']") && text("##{field.call("quantity")}-entry-error") == "Invalid number" &&
    attr(quantity, "aria-describedby").to_s.include?("#{field.call("quantity")}-entry-error")
end
expect("the error glyph shows before the steppers") { visible?("#{root.call("quantity")} [data-slot='astryx-component-number-input-invalid-glyph']") }
expect("the alert says Invalid number") { soon.call { text("#{root.call("quantity")} [data-slot='astryx-component-number-input-alert']") == "Invalid number" } }
expect("the refusal was reported as unreadable") { errors.call.last == "unreadable" }
shot("invalid")
press("Tab")
expect("blur keeps the refused text and the committed number") { stays.call { value(quantity) == "abc" && attr(quantity, "aria-invalid") == "true" && value(hidden.call("quantity")) == "12" } }
reach.call("quantity")
focus(quantity)
select_all.call("quantity")
type("7")
expect("an edit that reads ends the refusal at once") { soon.call { attr(quantity, "aria-invalid").nil? && !visible?("##{field.call("quantity")}-entry-error [data-slot='astryx-component-field-status']") } }
expect("the refusal's end was reported") { errors.call.last.nil? }
press("Tab")
expect("Tab commits 7 items") { soon.call { value(quantity) == "7 items" && value(hidden.call("quantity")) == "7" } }
reach.call("quantity")
js(%((() => { const field = document.getElementById(#{field.call("quantity").to_json}); field.setSelectionRange(0, field.value.length); field.focus(); return true })()))
expect("focus arriving with 7 items selected selects the plain 7 instead") do
  soon.call { js(%((() => { const field = document.activeElement; return field.value === "7" && field.selectionStart === 0 && field.selectionEnd === 1 })())) }
end
type("9")
press("Tab")
expect("so typing replaces it: 9 items") { soon.call { value(quantity) == "9 items" && value(hidden.call("quantity")) == "9" } }

# Grouped text reads; a malformed group is refused.
reach.call("quantity")
focus(quantity)
select_all.call("quantity")
type("1,234")
press("Enter")
expect("1,234 commits 1234 at Enter") { soon.call { value(hidden.call("quantity")) == "1234" && attr(quantity, "aria-invalid").nil? } }
select_all.call("quantity")
type("1,23")
press("Enter")
expect("1,23 is refused") { soon.call { attr(quantity, "aria-invalid") == "true" && value(hidden.call("quantity")) == "1234" } }
select_all.call("quantity")
type("5")
press("Tab")

# The wheel over the focused input steps.
reach.call("quantity")
focus(quantity)
js(%(void document.getElementById(#{field.call("quantity").to_json}).dispatchEvent(new WheelEvent("wheel", { deltaY: -100, bubbles: true, cancelable: true }))))
expect("a wheel turn up steps 5 to 6") { soon.call { value(hidden.call("quantity")) == "6" } }
press("Tab")

# A number past a bound commits at the bound; the arrows stop there.
progress = input.call("progress")
reach.call("progress")
focus(progress)
select_all.call("progress")
type("150")
press("Tab")
expect("150 commits at 100") { soon.call { value(progress) == "100" && value(hidden.call("progress")) == "100" } }
reach.call("progress")
focus(progress)
press("ArrowUp")
expect("ArrowUp at 100 does nothing") { stays.call { value(hidden.call("progress")) == "100" } }
select_all.call("progress")
type("-5")
press("Enter")
expect("-5 at Enter commits 0 and writes it back at once") { soon.call { value(progress) == "0" && value(hidden.call("progress")) == "0" } }
expect("the clear button shows, named Clear Progress") do
  visible?("#{root.call("progress")} [data-slot='astryx-component-number-input-clear']") &&
    attr("#{root.call("progress")} [data-slot='astryx-component-number-input-clear']", "aria-label") == "Clear Progress"
end
click("#{root.call("progress")} [data-slot='astryx-component-number-input-clear']")
expect("clear empties the number and hides") do
  soon.call { value(progress) == "" && value(hidden.call("progress")) == "" && !visible?("#{root.call("progress")} [data-slot='astryx-component-number-input-clear']") }
end
expect("and focuses the input") { soon.call { js("document.activeElement.id") == field.call("progress") } }
expect("the change event carried null") { changes.call("progress").last.nil? }
press("Tab")

reach.call("team")
focus(input.call("team"))
select_all.call("team")
type("0")
press("Enter")
expect("0 in Team Size commits at 1 at Enter") { soon.call { value(input.call("team")) == "1" && value(hidden.call("team")) == "1" } }
press("Tab")

# The steppers: at the bound, a click, and a hold.
guests = input.call("guests")
reach.call("guests")
click(button.call("guests", "increment"))
expect("the disabled increment does nothing") { stays.call { value(hidden.call("guests")) == "8" && changes.call("guests").empty? } }
click(button.call("guests", "decrement"))
expect("decrement steps 8 to 7, focuses the input, and enables increment") do
  soon.call { value(hidden.call("guests")) == "7" && js("document.activeElement.id") == field.call("guests") && !disabled.call("guests", "increment") }
end
select_all.call("guests")
type("1")
press("Enter")
press("ArrowDown")
expect("at 1 decrement is disabled and ArrowDown does nothing") { stays.call { value(hidden.call("guests")) == "1" && disabled.call("guests", "decrement") } }
select_all.call("guests")
type("2.5")
press("Enter")
expect("2.5 in a whole-number field is refused as fractional") { soon.call { attr(guests, "aria-invalid") == "true" && errors.call.last == "fractional" } }
select_all.call("guests")
type("2")
press("Tab")
expect("2 ends it") { soon.call { attr(guests, "aria-invalid").nil? && value(hidden.call("guests")) == "2" } }
before = changes.call("guests").size
pointer.call("guests", "increment", "pointerdown")
expect("a held increment repeats into the field, stopping at 8") { soon.call { value(guests) == "8" } }
expect("and commits nothing while held") { changes.call("guests").size == before && value(hidden.call("guests")) == "2" }
pointer.call("guests", "increment", "pointerup")
js(%(void document.querySelector(#{button.call("guests", "increment").to_json}).dispatchEvent(new MouseEvent("click", { bubbles: true, cancelable: true, detail: 1 }))))
expect("letting go commits 8 once, and the click after it steps nothing") { soon.call { value(hidden.call("guests")) == "8" } && stays.call { changes.call("guests").size == before + 1 } }

# Cents: the step's grid.
price = input.call("price")
reach.call("price")
expect("the price shows its dollar icon and USD") do
  count("#{root.call("price")} [data-slot='astryx-component-number-input-icon'] svg") == 1 && text("#{root.call("price")} [data-slot='astryx-component-number-input-units']") == "USD"
end
focus(price)
press("ArrowUp")
expect("ArrowUp steps 19.99 to 20 on the cents grid") { soon.call { value(hidden.call("price")) == "20" } }
press("ArrowDown")
expect("ArrowDown steps back to 19.99") { soon.call { value(hidden.call("price")) == "19.99" } }
press("Tab")

# Start content: a letter in the icon's seat, decorative, the input named
# by its hidden label alone. Chrome's accessibility tree says so.
ax_node = lambda do |selector|
  backend = @page.at_css(selector)&.backend_node_id
  backend && @page.command("Accessibility.getPartialAXTree", backendNodeId: backend, fetchRelatives: false)["nodes"].first
end
{ "x" => [ "X", "Horizontal position", "56" ], "y" => [ "Y", "Vertical position", "136" ] }.each do |name, (letter, label, number)|
  start = "#{root.call(name)} [data-slot='astryx-component-number-input-icon']"
  reach.call(name)
  muted = "#{root.call("price")} [data-slot='astryx-component-number-input-units']"
  expect("the #{letter} field shows #{letter} at the box's start, aria-hidden, in the units' muted colour") do
    text(start) == letter && visible?(start) && attr(start, "aria-hidden") == "true" && count("#{start} svg").zero? &&
      js("getComputedStyle(document.querySelector(#{start.to_json})).color") == js("getComputedStyle(document.querySelector(#{muted.to_json})).color")
  end
  expect("the letter is out of the accessibility tree") { ax_node.(start)&.fetch("ignored", false) == true }
  expect("and the #{letter} input's accessible name is its label, #{label}") do
    node = ax_node.(input.call(name))
    node&.dig("name", "value") == label && node&.dig("role", "value") == "spinbutton" && value(input.call(name)) == number
  end
end
focus(input.call("x"))
press("ArrowUp")
expect("the lettered field steps and commits like any other") { soon.call { changes.call("x").last == 57 && value(hidden.call("x")) == "57" } }
press("Tab")

# A host's warning gives way to the refusal; a host's error stays.
headcount = input.call("headcount")
reach.call("headcount")
focus(headcount)
select_all.call("headcount")
type("lots")
press("Enter")
expect("a refusal replaces the warning with Invalid number") do
  soon.call { visible?("##{field.call("headcount")}-entry-error [data-slot='astryx-component-field-status']") && !visible?("##{field.call("headcount")}-status") }
end
shot("warning-refused")
select_all.call("headcount")
type("120")
expect("a number brings the warning back") { soon.call { visible?("##{field.call("headcount")}-status") } }
press("Tab")
budget = input.call("budget")
reach.call("budget")
focus(budget)
select_all.call("budget")
type("x")
press("Enter")
expect("a refusal keeps the host's error message, and the alert says Invalid number") do
  soon.call { visible?("##{field.call("budget")}-status") && !visible?("##{field.call("budget")}-entry-error [data-slot='astryx-component-field-status']") } &&
    soon.call { text("#{root.call("budget")} [data-slot='astryx-component-number-input-alert']") == "Invalid number" }
end
select_all.call("budget")
type("10")
press("Tab")

# A host's script writes the number; a morph keeps it unless the server changed it.
quantity_changes = changes.call("quantity").size
js(%(void document.querySelector(#{root.call("quantity").to_json}).setAttribute("data-community--astryx-component-number-input-number-value", "30")))
expect("a number written by a host's script shows as 30 items") { soon.call { value(quantity) == "30 items" && value(hidden.call("quantity")) == "30" } }
expect("and dispatches no change") { stays.call { changes.call("quantity").size == quantity_changes } }
morph = lambda do |server|
  js(<<~JS)
    (() => {
      const root = document.querySelector(#{root.call("quantity").to_json});
      root.setAttribute("data-community--astryx-component-number-input-number-value", #{server.to_json});
      root.querySelector("input[role='spinbutton']").value = "";
      root.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
      return true;
    })()
  JS
end
morph.call("0")
expect("a morph that renders the server's 0 again keeps 30 items") { soon.call { value(quantity) == "30 items" } && stays.call { value(hidden.call("quantity")) == "30" } }
morph.call("4")
expect("a morph that renders a new number shows 4 items") { soon.call { value(quantity) == "4 items" && value(hidden.call("quantity")) == "4" } }

# A disabled field takes nothing and explains itself.
locked = input.call("locked")
reach.call("locked")
expect("the disabled field keeps a tab stop, aria-disabled and read only, and posts nothing") do
  attr(locked, "aria-disabled") == "true" && !attr(locked, "readonly").nil? && count(hidden.call("locked")).zero? &&
    disabled.call("locked", "increment") && disabled.call("locked", "decrement")
end
js("document.activeElement?.blur()")
click(button.call("locked", "increment"))
focus(locked)
press("ArrowUp")
type("1")
expect("clicks and keys change nothing") { stays.call { value(locked) == "4" } }
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "Editing is locked while the order is processing") } }
expect("and describes the input") { attr(locked, "aria-describedby").to_s.include?("#{field.call("locked")}-disabled-reason") }
js("document.activeElement?.blur()")

# Read only: posts, but nothing steps it.
readonly = input.call("readonly")
reach.call("readonly")
focus(readonly)
press("ArrowUp")
expect("a read-only field steps nothing and still posts 42") do
  stays.call { value(readonly) == "42" && value(hidden.call("readonly")) == "42" } && disabled.call("readonly", "increment")
end
press("Tab")

# The box alone: named by the label beside it, no status of its own.
seats = input.call("seats")
reach.call("seats")
expect("the box alone is named by the element beside it") do
  attr(seats, "aria-labelledby") == "astryx-number-input-demo-seats-label" && value(seats) == "2" &&
    count("#{root.call("seats")} [data-slot='astryx-component-number-input-error']").zero?
end
focus(seats)
select_all.call("seats")
type("many")
press("Enter")
expect("a refusal still marks it invalid with the error edge") do
  soon.call { attr(seats, "aria-invalid") == "true" && js(%(document.querySelector(#{root.call("seats").to_json}).hasAttribute("data-rejected"))) }
end
press("Escape")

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
glyphs = ->(name) { js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} [data-slot='astryx-component-number-input-status']".to_json})).filter((glyph) => getComputedStyle(glyph).display !== "none").map((glyph) => glyph.dataset.status))) }
own_glyph = ->(name) { visible?("#{root.call(name)} [data-slot='astryx-component-number-input-invalid-glyph']") }
edge = ->(name) { attr(root.call(name), "data-status") }
message = ->(name) { "##{field.call(name)}-status" }
entry = ->(name) { "##{field.call(name)}-entry-error" }
shown_entry = ->(name) { "##{field.call(name)}-entry-error [data-slot='astryx-component-field-status']" }
boxes = ->(name) { js(%(document.querySelectorAll(#{message.call(name).to_json}).length)) }
border = ->(name) { js(%(getComputedStyle(document.querySelector(#{"#{root.call(name)} .astryx-component-number-input-box".to_json})).borderTopColor)) }
described = ->(name) { attr(input.call(name), "aria-describedby") }
team = input.call("team")
desc = "#{field.call("team")}-desc"
held = lambda do |name, type, words, ids|
  edge.call(name) == type && glyphs.call(name) == [ type ] && boxes.call(name) == 1 && visible?(message.call(name)) &&
    attr(message.call(name), "data-type") == type && text(message.call(name)) == words && described.call(name) == ids
end

js("document.activeElement?.blur()")
reach.call("team")
expect("a live field at rest shows no status and keeps its glyphs in templates") do
  edge.call("team").nil? && glyphs.call("team").empty? && boxes.call("team").zero? && described.call("team") == desc &&
    js(%(document.querySelectorAll(#{"#{root.call("team")} template".to_json}).length)) == 3
end
live.call("team", "error", "Enter a team size.")
expect("an error written in shows the error edge, glyph and message, after the description") do
  soon.call { held.call("team", "error", "Enter a team size.", "#{desc} #{field.call("team")}-status") }
end
expect("and marks the input invalid, in the destructive edge the server's error draws") do
  attr(team, "aria-invalid") == "true" && border.call("team") == border.call("budget")
end
live.call("team", "warning", "Larger than most teams.")
expect("a warning swaps the edge, the glyph and the message, and takes aria-invalid off") do
  soon.call { held.call("team", "warning", "Larger than most teams.", "#{desc} #{field.call("team")}-status") } && attr(team, "aria-invalid").nil?
end

# The seam meets the refusal: Invalid number takes a warning's place; a
# host's error with a message wins over it; either clearing leaves the other.
focus(team)
select_all.call("team")
type("lots")
press("Enter")
expect("a refusal under a live warning shows Invalid number in its place") do
  soon.call { visible?(shown_entry.call("team")) && text(entry.call("team")) == "Invalid number" } && !visible?(message.call("team")) &&
    glyphs.call("team").empty? && own_glyph.call("team") && attr(team, "aria-invalid") == "true" &&
    described.call("team") == "#{desc} #{field.call("team")}-entry-error" && border.call("team") == border.call("budget")
end
expect("reported as unreadable") { errors.call.last == "unreadable" }
shot("seam-refusal")
live.call("team", "error", "Team size must be a number.")
expect("a host's error with a message written in wins over the refusal") do
  soon.call { visible?(message.call("team")) && text(message.call("team")) == "Team size must be a number." } &&
    !visible?(shown_entry.call("team")) && glyphs.call("team") == [ "error" ] && !own_glyph.call("team") &&
    attr(team, "aria-invalid") == "true" && described.call("team") == "#{desc} #{field.call("team")}-status" &&
    js(%(document.querySelector(#{root.call("team").to_json}).hasAttribute("data-rejected")))
end
live.call("team", "", "")
expect("the host clearing its status leaves the refusal's own Invalid number") do
  soon.call { visible?(shown_entry.call("team")) } && boxes.call("team").zero? && own_glyph.call("team") && edge.call("team").nil? &&
    attr(team, "aria-invalid") == "true" && described.call("team") == "#{desc} #{field.call("team")}-entry-error" &&
    border.call("team") == border.call("budget")
end
live.call("team", "error")
expect("a host's error with no message does not win: Invalid number stays") do
  soon.call { edge.call("team") == "error" } && stays.call { visible?(shown_entry.call("team")) && own_glyph.call("team") && glyphs.call("team").empty? }
end
select_all.call("team")
type("12")
expect("an edit that reads ends the refusal: the host's bare error shows its glyph, still invalid") do
  soon.call { !visible?(shown_entry.call("team")) } && glyphs.call("team") == [ "error" ] && !own_glyph.call("team") &&
    attr(team, "aria-invalid") == "true" && described.call("team") == desc
end
press("Tab")
live.call("team", "", "")
expect("clearing takes every part away") do
  soon.call { glyphs.call("team").empty? } && edge.call("team").nil? && boxes.call("team").zero? &&
    attr(team, "aria-invalid").nil? && described.call("team") == desc && border.call("team") != border.call("budget")
end
expect("the field still commits with the status gone") { value(hidden.call("team")) == "12" }

# Tooltip: the glyph is a button whose tooltip shows the message, drawn as
# the attached glyph is: 20px, in the status colour.
tip = "#{root.call("attendees")} [data-slot='astryx-component-number-input-status'] button"
glyph_look = lambda do |selector|
  JSON.parse(js(<<~JS))
    (() => {
      const svg = document.querySelector(#{"#{selector} svg".to_json});
      const box = svg.getBoundingClientRect();
      return JSON.stringify({ size: Math.round(box.width), color: getComputedStyle(svg).color });
    })()
  JS
end
reach.call("attendees")
expect("the server's tooltip-variant warning glyph is 20px in the warning colour, not the muted one") do
  look = glyph_look.call(tip)
  look["size"] == 20 && look["color"] == js(%(getComputedStyle(document.querySelector(#{"#{root.call("attendees")} [data-slot='astryx-component-number-input-status']".to_json})).color)) &&
    look["color"] != js(%(getComputedStyle(document.querySelector(#{"#{root.call("attendees")} [data-slot='astryx-component-number-input-units']".to_json})).color))
end
live.call("attendees", "error", "Over the room's capacity.")
expect("a tooltip-variant error shows the error glyph as a button named Error details, 20px in the destructive colour") do
  soon.call { glyphs.call("attendees") == [ "error" ] } && attr(tip, "aria-label") == "Error details" && edge.call("attendees") == "error" &&
    glyph_look.call(tip).then { |look| look["size"] == 20 && look["color"] == border.call("attendees") }
end
expect("its hidden message says the words and describes the input") do
  text(message.call("attendees")) == "Over the room's capacity." && attr(message.call("attendees"), "data-slot") == "astryx-component-field-message" &&
    described.call("attendees") == "#{field.call("attendees")}-status #{field.call("attendees")}-units" && attr(input.call("attendees"), "aria-invalid") == "true"
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus(tip)
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "Over the room's capacity.") } }
press("Escape")
live.call("attendees", "warning")
expect("a status with no message shows the plain glyph, not a button") do
  soon.call { glyphs.call("attendees") == [ "warning" ] } && count(tip).zero? && boxes.call("attendees").zero? &&
    described.call("attendees") == "#{field.call("attendees")}-units"
end
