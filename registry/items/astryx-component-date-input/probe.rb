# frozen_string_literal: true

# The Start date field opens its calendar on a press in the input with
# focus kept there; typing "mar 21 2026" sets the date at once and turns
# the calendar to March 2026, and Tab writes it as March 21, 2026 and
# reaches the clear button, whose tooltip says Clear, the calendar still
# open; Escape closes it. Picking a day sets the date, closes the calendar
# and gives focus back to the input; the clear button empties it. "blah"
# and Tab show Invalid date under the field; February 30 and a date past
# the booking window are refused as they are typed, and entry-error
# carries the rejection and its end. ArrowDown opens the calendar and
# Escape closes it; the calendar button opens it with focus on the chosen
# day. A disabled field opens nothing and says why. The box alone is named
# and described by other elements, and a rejection there marks the box and
# dispatches entry-error with no message of its own.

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

input = ->(id) { %(document.getElementById(#{id.to_json})) }
root = ->(id) { %(#{input.call(id)}.closest('[data-slot="astryx-component-date-input"]')) }
scope = ->(id) { %([data-slot="astryx-component-date-input"]:has(##{id})) }
box = ->(id) { %(#{root.call(id)}.querySelector(".astryx-component-date-input-box")) }
toggle = ->(id) { %(#{root.call(id)}.querySelector('[data-slot="popover-trigger"]')) }
panel = ->(id) { %(document.getElementById(#{toggle.call(id)}.getAttribute("aria-controls"))) }
open = ->(id) { js(%(#{input.call(id)}.getAttribute("aria-expanded") === "true" && !#{panel.call(id)}.hidden)) }
closed = ->(id) { js(%(#{input.call(id)}.getAttribute("aria-expanded") === "false" && #{panel.call(id)}.hidden)) }
shows = ->(id) { js(%(#{input.call(id)}.value)) }
posted = ->(id) { js(%(#{root.call(id)}.querySelector('input[type="hidden"]').value)) }
focused = ->(id) { js(%(document.activeElement === #{input.call(id)})) }
status = ->(id) { js(%((document.getElementById(#{"#{id}-entry-error".to_json}) || {}).hidden === false ? document.getElementById(#{"#{id}-entry-error".to_json}).textContent.trim() : null)) }
height = ->(id) { js(%(#{box.call(id)}.getBoundingClientRect().height)) }
reach = lambda do |id|
  js(%(void #{input.call(id)}.scrollIntoView({ block: "center" })))
  sleep 0.2
end
last_change = -> { js("window.astryxDateChanges.at(-1)") }
# The last entry-error a field dispatched: { "id", "error" }, or nil before any.
last_error = ->(id) { js(%(window.astryxDateErrors.filter((report) => report.id === #{id.to_json}).at(-1) ?? null)) }

js(%(void (() => { window.astryxDateChanges = []; document.addEventListener("community--astryx-component-date-input:change", (event) => window.astryxDateChanges.push(event.detail)) })()))
js(%(void (() => { window.astryxDateErrors = []; document.addEventListener("community--astryx-component-date-input:entry-error", (event) => window.astryxDateErrors.push({ id: event.target.querySelector('[data-slot="astryx-component-date-input-input"]').id, error: event.detail.error })) })()))

start = "astryx-date-input-start"
expect("the input is a combobox for a dialog, shut, named Start date, showing Select a date") do
  js(%(((el) => el.getAttribute("role") === "combobox" && el.getAttribute("aria-haspopup") === "dialog" && el.getAttribute("aria-expanded") === "false" && el.labels[0].textContent.includes("Start date") && el.placeholder === "Select a date")(#{input.call(start)})))
end
expect("the calendar button comes first, named Open calendar") do
  js(%(((t, el) => t.getAttribute("aria-label") === "Open calendar" && (t.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING) !== 0)(#{toggle.call(start)}, #{input.call(start)})))
end
expect("the box is 32px with the 1px control edge, its corner and the 8px inset") do
  js(%(((style) => style.borderTopWidth === "1px" && parseFloat(style.borderTopLeftRadius) > 0 && style.paddingLeft === "8px" && style.columnGap === "8px")(getComputedStyle(#{box.call(start)})))) &&
    height.call(start) == 32
end
expect("the sizes are 28, 32 and 36px") do
  height.call("astryx-date-input-small") == 28 && height.call("astryx-date-input-medium") == 32 && height.call("astryx-date-input-large") == 36
end
expect("a preset date is written by the server and posted as ISO") do
  shows.call("astryx-date-input-event") == "April 6, 2026" && posted.call("astryx-date-input-event") == "2026-04-06"
end
expect("the four formats write March 21, 2026 as the original does") do
  [ shows.call("astryx-date-input-format-date"), shows.call("astryx-date-input-format-long"),
    shows.call("astryx-date-input-format-weekday"), shows.call("astryx-date-input-format-iso") ] ==
    [ "Mar 21, 2026", "March 21, 2026", "Sat, Mar 21, 2026", "2026-03-21" ]
end

# A press in the input opens the calendar, focus staying in the input.
reach.call(start)
click "##{start}"
expect("a press in the input opens the calendar") { soon.call { open.call(start) } }
expect("focus stays in the input") { stays.call { focused.call(start) && open.call(start) } }
expect("the panel sits 4px under the box, at its start, as wide as the calendar") do
  soon.call do
    js(%(((b, p) => Math.abs(p.left - b.left) < 1 && Math.abs(p.top - b.bottom - 4) < 1 && p.width < b.width && p.width > 200)(#{box.call(start)}.getBoundingClientRect(), #{panel.call(start)}.getBoundingClientRect())))
  end
end
expect("the input points at the open dialog and the button says Close calendar") do
  js(%(#{input.call(start)}.getAttribute("aria-controls") === #{panel.call(start)}.id && #{panel.call(start)}.getAttribute("role") === "dialog" && #{toggle.call(start)}.getAttribute("aria-label") === "Close calendar"))
end
expect("the calendar opens on today's month, today ringed") do
  js(%(#{panel.call(start)}.querySelector('[data-date="2026-03-11"]').hasAttribute("data-today")))
end
shot "open"

# Typing a whole date sets it at once and turns the calendar; Tab writes it.
type "aug 21 2026"
expect("a typed whole date is set at once and posted") { soon.call { posted.call(start) == "2026-08-21" && last_change.call == { "value" => "2026-08-21" } } }
expect("the open calendar turns to the typed month with the day chosen") do
  soon.call { js(%(((p) => !!p.querySelector('[data-date="2026-08-21"]') && p.querySelector('[data-date="2026-08-21"]').hasAttribute("data-selected"))(#{panel.call(start)}))) }
end
expect("the text waits while typing") { shows.call(start) == "aug 21 2026" }
press "Tab"
expect("Tab writes the date in the field's format") { soon.call { shows.call(start) == "August 21, 2026" } }
expect("Tab reaches the clear button, named Clear Start date") do
  soon.call { js(%(document.activeElement?.getAttribute("aria-label") === "Clear Start date")) }
end
expect("the clear button's tooltip says Clear") do
  soon.call { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => !tip.hidden && tip.textContent.trim() === "Clear"))) }
end
expect("the calendar stays open while focus stays in the field") { stays.call { open.call(start) } }
shot "typed"
press "Escape"
expect("Escape peels the tooltip first, the calendar still open") do
  soon.call { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).every((tip) => tip.hidden || tip.textContent.trim() !== "Clear"))) } &&
    open.call(start)
end
press "Escape"
expect("a second Escape closes the calendar") { soon.call { closed.call(start) } }

# Picking a day: the date, the calendar shut, focus back in the input.
reach.call(start)
click "##{start}"
expect("the calendar opens again on the date's month") do
  soon.call { open.call(start) && js(%(!!#{panel.call(start)}.querySelector('[data-date="2026-08-21"][data-selected]'))) }
end
day = js(%("#" + #{panel.call(start)}.id + ' [data-date="2026-08-25"]'))
click day
expect("picking a day sets it, writes it and posts it") do
  soon.call { shows.call(start) == "August 25, 2026" && posted.call(start) == "2026-08-25" && last_change.call == { "value" => "2026-08-25" } }
end
expect("picking closes the calendar and gives focus back to the input") { soon.call { closed.call(start) && focused.call(start) } }

# The clear button empties the date and focuses the input.
click %(#{scope.call(start)} [data-slot="astryx-component-date-input-clear"] button)
expect("the clear button empties the field and the value") do
  soon.call { shows.call(start) == "" && posted.call(start) == "" && last_change.call == { "value" => nil } }
end
expect("focus is back in the input and the clear button is gone") do
  soon.call { focused.call(start) && !visible?(%(#{scope.call(start)} [data-slot="astryx-component-date-input-clear"])) }
end

# Text that is no date: kept, with Invalid date under the field.
type "blah"
press "Tab"
expect("blah and Tab keep the text and show Invalid date under the field") do
  soon.call { shows.call(start) == "blah" && status.call(start) == "Invalid date" }
end
expect("the field turns to the error edge with the error glyph, the text muted, aria-invalid set") do
  js(%(((r, el) => r.hasAttribute("data-rejected") && el.getAttribute("aria-invalid") === "true" && getComputedStyle(r.querySelector('[data-slot="astryx-component-date-input-entry-glyph"]')).display !== "none" && getComputedStyle(el).color !== getComputedStyle(#{input.call("astryx-date-input-event")}).color)(#{root.call(start)}, #{input.call(start)})))
end
expect("the input is described by the rejection, which is announced") do
  js(%(#{input.call(start)}.getAttribute("aria-describedby").split(" ").includes(#{"#{start}-entry-error".to_json}) && #{root.call(start)}.querySelector('[role="alert"]').textContent === "Invalid date"))
end
expect("the value is untouched") { posted.call(start) == "" }
shot "invalid"

# A date that cannot be, and one outside the window, are refused as typed.
subscription = "astryx-date-input-subscription"
reach.call(subscription)
focus "##{subscription}"
type "feb 30 2026"
expect("February 30 says Enter a real date as soon as it is whole") { soon.call { status.call(subscription) == "Enter a real date" } }
press "Enter"
booking = "astryx-date-input-booking"
reach.call(booking)
focus "##{booking}"
type "3/25/2026"
expect("a date past the window names its bounds") do
  soon.call { status.call(booking) == "Enter a date from March 8, 2026 to March 21, 2026" }
end
expect("entry-error carries the rejection's kind, text and date") do
  soon.call { last_error.call(booking)&.dig("error") == { "kind" => "outOfRange", "text" => "3/25/2026", "value" => "2026-03-25" } }
end
expect("the window's days outside it are disabled in the calendar") do
  js(%(((p) => p.querySelector('[data-date="2026-03-07"]').disabled && !p.querySelector('[data-date="2026-03-08"]').disabled)(#{panel.call(booking)})))
end
js(%(#{input.call(booking)}.select()))
type "3/12/2026"
expect("correcting it to a date inside commits it and ends the rejection") do
  soon.call { posted.call(booking) == "2026-03-12" && status.call(booking).nil? }
end
expect("the rejection's end dispatches entry-error with null") { soon.call { last_error.call(booking)&.key?("error") && last_error.call(booking)["error"].nil? } }
press "Enter"
expect("Enter writes it in the field's format") { soon.call { shows.call(booking) == "March 12, 2026" } }

# ArrowDown opens, Escape closes; the button opens with focus on the day.
event = "astryx-date-input-event"
reach.call(event)
focus "##{event}"
press "ArrowDown"
expect("ArrowDown opens the calendar with focus kept in the input") { soon.call { open.call(event) } && stays.call { focused.call(event) } }
press "Escape"
expect("Escape closes it, focus in the input") { soon.call { closed.call(event) && focused.call(event) } }
reach.call(event)
click %(#{scope.call(event)} [data-slot="popover-trigger"])
expect("the calendar button opens it with focus on the chosen day") do
  soon.call { open.call(event) && js(%(document.activeElement?.dataset.date === "2026-04-06")) }
end
press "Escape"
expect("Escape closes it") { soon.call { closed.call(event) } }

# A disabled field opens nothing and says why.
locked = "astryx-date-input-locked"
reach.call(locked)
expect("a disabled field is read only with its tab stops, and has no calendar") do
  js(%(((el, r) => el.readOnly && el.getAttribute("aria-disabled") === "true" && !r.querySelector('[data-slot="popover-trigger"]') && r.querySelector('[data-slot="astryx-component-date-input-toggle"]').getAttribute("aria-disabled") === "true")(#{input.call(locked)}, #{root.call(locked)})))
end
focus "##{locked}"
expect("focus in a disabled field shows why") do
  soon.call { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => !tip.hidden && tip.textContent.includes("Editor role")))) }
end
expect("the reason describes the input") do
  js(%(#{input.call(locked)}.getAttribute("aria-describedby").includes(#{"#{locked}-disabled-reason".to_json})))
end

# The box alone, named by another element.
alone = "astryx-date-input-alone"
expect("the box alone is named by another element and posts its date") do
  js(%(#{input.call(alone)}.getAttribute("aria-labelledby") === "astryx-date-input-alone-name" && #{input.call(alone)}.labels.length === 0)) &&
    posted.call(alone) == "2026-03-16" && height.call(alone) == 28
end
expect("described_by: describes the input from the server's markup on") do
  js(%(#{input.call(alone)}.getAttribute("aria-describedby") === "astryx-date-input-alone-hint"))
end

# Alone, a rejection marks the box and dispatches entry-error, with no
# message of its own.
reach.call(alone)
focus "##{alone}"
js(%(#{input.call(alone)}.select()))
type "feb 30 2026"
expect("alone, a rejection dispatches entry-error with its kind and text") do
  soon.call { last_error.call(alone)&.dig("error") == { "kind" => "nonexistent", "text" => "feb 30 2026", "value" => nil } }
end
expect("alone, it sets the error edge, the glyph and aria-invalid, and announces the reason") do
  js(%(((r, el) => r.hasAttribute("data-rejected") && el.getAttribute("aria-invalid") === "true" && getComputedStyle(r.querySelector('[data-slot="astryx-component-date-input-entry-glyph"]')).display !== "none" && r.querySelector('[role="alert"]').textContent === "Enter a real date")(#{root.call(alone)}, #{input.call(alone)})))
end
expect("alone, it shows no message of its own and keeps its description") do
  js(%(((r, el) => !document.getElementById(#{"#{alone}-entry-error".to_json}) && Array.from(r.querySelectorAll("*")).every((node) => node.getAttribute("role") === "alert" || node.children.length > 0 || !node.textContent.includes("Enter a real date")) && el.getAttribute("aria-describedby") === "astryx-date-input-alone-hint")(#{root.call(alone)}, #{input.call(alone)})))
end
js(%(#{input.call(alone)}.select()))
type "mar 16 2026"
expect("alone, the rejection's end dispatches entry-error with null and clears the marks") do
  soon.call { last_error.call(alone)&.key?("error") && last_error.call(alone)["error"].nil? && js(%(!#{root.call(alone)}.hasAttribute("data-rejected") && !#{input.call(alone)}.hasAttribute("aria-invalid"))) }
end
press "Enter"

# The status a host's script sets (live_status: true): it writes the
# field's status and message values, and the edge, the glyph, the message,
# aria-invalid and aria-describedby follow together.
live = lambda do |id, type, words = ""|
  js(<<~JS)
    (() => {
      const root = document.getElementById(#{id.to_json}).closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{words.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{type.to_json});
      return true;
    })()
  JS
end
glyphs = ->(id) { js(%(Array.from(#{root.call(id)}.querySelectorAll('[data-slot="astryx-component-date-input-status"]')).filter((glyph) => getComputedStyle(glyph).display !== "none").map((glyph) => glyph.dataset.status))) }
own_glyph = ->(id) { visible?(%(#{scope.call(id)} [data-slot="astryx-component-date-input-entry-glyph"])) }
edge = ->(id) { js(%(#{root.call(id)}.getAttribute("data-status"))) }
boxes = ->(id) { js(%(document.querySelectorAll(#{"##{id}-status".to_json}).length)) }
border = ->(id) { js(%(getComputedStyle(#{box.call(id)}).borderTopColor)) }
described = ->(id) { js(%(#{input.call(id)}.getAttribute("aria-describedby"))) }
invalid = ->(id) { js(%(#{input.call(id)}.getAttribute("aria-invalid"))) }
held = lambda do |id, type, words, ids|
  edge.call(id) == type && glyphs.call(id) == [ type ] && boxes.call(id) == 1 && visible?("##{id}-status") &&
    attr("##{id}-status", "data-type") == type && text("##{id}-status") == words && described.call(id) == ids
end
desc = "#{booking}-desc"
window_words = "Enter a date from March 8, 2026 to March 21, 2026"

js("document.activeElement?.blur()")
reach.call(booking)
expect("a live field at rest shows no status and keeps its glyphs in templates") do
  edge.call(booking).nil? && glyphs.call(booking).empty? && boxes.call(booking).zero? && described.call(booking) == desc &&
    js(%(#{root.call(booking)}.querySelectorAll("template").length)) == 3
end
live.call(booking, "error", "Pick a booking date.")
expect("an error written in shows the error edge, glyph and message, after the description") do
  soon.call { held.call(booking, "error", "Pick a booking date.", "#{desc} #{booking}-status") }
end
expect("and marks the input invalid, in the destructive edge the server's error draws") do
  invalid.call(booking) == "true" && border.call(booking) == border.call("astryx-date-input-booked")
end
live.call(booking, "warning", "Weekends book up fast.")
expect("a warning swaps the edge, the glyph and the message, and takes aria-invalid off") do
  soon.call { held.call(booking, "warning", "Weekends book up fast.", "#{desc} #{booking}-status") } && invalid.call(booking).nil?
end

# The seam meets a rejection: its own message takes a warning's place; a
# host's error with a message wins over it; either clearing leaves the other.
focus "##{booking}"
js(%(#{input.call(booking)}.select()))
type "3/25/2026"
expect("a date past the window under a live warning shows its own message in the warning's place") do
  soon.call { status.call(booking) == window_words } && !visible?("##{booking}-status") && glyphs.call(booking).empty? &&
    own_glyph.call(booking) && invalid.call(booking) == "true" && described.call(booking) == "#{desc} #{booking}-entry-error" &&
    border.call(booking) == border.call("astryx-date-input-booked")
end
shot "seam-rejection"
live.call(booking, "error", "Choose a day in the booking window.")
expect("a host's error with a message written in wins over the rejection") do
  soon.call { visible?("##{booking}-status") && text("##{booking}-status") == "Choose a day in the booking window." } &&
    status.call(booking).nil? && glyphs.call(booking) == [ "error" ] && !own_glyph.call(booking) &&
    invalid.call(booking) == "true" && described.call(booking) == "#{desc} #{booking}-status" &&
    js(%(#{root.call(booking)}.hasAttribute("data-rejected") && !#{root.call(booking)}.hasAttribute("data-own-error")))
end
live.call(booking, "", "")
expect("the host clearing its status leaves the rejection's own message") do
  soon.call { status.call(booking) == window_words } && boxes.call(booking).zero? && own_glyph.call(booking) && edge.call(booking).nil? &&
    invalid.call(booking) == "true" && described.call(booking) == "#{desc} #{booking}-entry-error"
end
live.call(booking, "error")
expect("a host's error with no message does not win: the rejection's message stays") do
  soon.call { edge.call(booking) == "error" } && stays.call { status.call(booking) == window_words && own_glyph.call(booking) }
end
js(%(#{input.call(booking)}.select()))
type "3/14/2026"
expect("an edit that reads ends the rejection: the host's bare error shows its glyph, still invalid") do
  soon.call { status.call(booking).nil? && posted.call(booking) == "2026-03-14" } && glyphs.call(booking) == [ "error" ] &&
    !own_glyph.call(booking) && invalid.call(booking) == "true" && described.call(booking) == desc
end
press "Enter"
live.call(booking, "", "")
expect("clearing takes every part away") do
  soon.call { glyphs.call(booking).empty? } && edge.call(booking).nil? && boxes.call(booking).zero? &&
    invalid.call(booking).nil? && described.call(booking) == desc
end

# Tooltip: the glyph is a button whose tooltip shows the message, drawn as
# the attached glyph is: 20px, in the status colour.
tip_id = "astryx-date-input-tip"
tip = %(#{scope.call(tip_id)} [data-slot="astryx-component-date-input-status"] button)
glyph_look = lambda do |selector|
  JSON.parse(js(<<~JS))
    (() => {
      const svg = document.querySelector(#{"#{selector} svg".to_json});
      const box = svg.getBoundingClientRect();
      return JSON.stringify({ size: Math.round(box.width), color: getComputedStyle(svg).color });
    })()
  JS
end
reach.call(tip_id)
expect("the server's tooltip-variant warning glyph is 20px in the warning colour, not the muted one") do
  look = glyph_look.call(tip)
  look["size"] == 20 && look["color"] == js(%(getComputedStyle(#{root.call(tip_id)}.querySelector('[data-slot="astryx-component-date-input-status"]')).color)) &&
    look["color"] != js(%(getComputedStyle(#{toggle.call(tip_id)}).color))
end
live.call(tip_id, "error", "This plan cannot renew.")
expect("a tooltip-variant error shows the error glyph as a button named Error details, 20px in the destructive colour") do
  soon.call { glyphs.call(tip_id) == [ "error" ] } && attr(tip, "aria-label") == "Error details" && edge.call(tip_id) == "error" &&
    glyph_look.call(tip).then { |look| look["size"] == 20 && look["color"] == border.call(tip_id) }
end
expect("its hidden message says the words and describes the input") do
  text("##{tip_id}-status") == "This plan cannot renew." && attr("##{tip_id}-status", "data-slot") == "astryx-component-field-message" &&
    described.call(tip_id) == "#{tip_id}-status" && invalid.call(tip_id) == "true"
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus tip
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "This plan cannot renew.") } }
press "Escape"
live.call(tip_id, "warning")
expect("a status with no message shows the plain glyph, not a button") do
  soon.call { glyphs.call(tip_id) == [ "warning" ] } && count(tip).zero? && boxes.call(tip_id).zero? && described.call(tip_id).nil?
end
