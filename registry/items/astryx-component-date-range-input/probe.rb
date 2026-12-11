# frozen_string_literal: true

# The Date range field is a button named "Date range: Select date range"
# with a calendar button before it out of the tab order. A click opens a
# dialog named Choose date range under the box: the two presets in a group
# beside two linked months, March and April 2026, under one header. The
# first day picked marks a start and keeps the dialog open; a hovered day
# previews the range; the second ends it, writes "Mar 5 – Apr 2" into the
# trigger and both ISO dates into the hidden fields, dispatches change and
# closes the dialog, focus back on the trigger. The header's arrows turn
# both months; ArrowRight from a first month's last day moves focus into
# the second. A preset fills the range; clear empties both fields and
# focuses the trigger; Escape clears a marked start, then closes, focus on
# the trigger. Picks too long for the stay's week are disabled, as is the
# preset that breaks it. A host's write of the value moves the trigger and
# fields without a change event. A disabled field opens nothing on click
# and says why. The control alone is named by another element.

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

trigger = ->(id) { %(document.getElementById(#{id.to_json})) }
root = ->(id) { %(#{trigger.call(id)}.closest('[data-slot="astryx-component-date-range-input"]')) }
scope = ->(id) { %([data-slot="astryx-component-date-range-input"]:has(##{id})) }
box = ->(id) { %(#{root.call(id)}.querySelector(".astryx-component-date-range-input-box")) }
toggle = ->(id) { %(#{root.call(id)}.querySelector('[data-slot="astryx-component-date-range-input-toggle"]')) }
panel = ->(id) { %(document.getElementById(#{trigger.call(id)}.getAttribute("aria-controls"))) }
open = ->(id) { js(%(#{trigger.call(id)}.getAttribute("aria-expanded") === "true" && !#{panel.call(id)}.hidden)) }
closed = ->(id) { js(%(#{trigger.call(id)}.getAttribute("aria-expanded") === "false" && #{panel.call(id)}.hidden)) }
shows = ->(id) { js(%(#{trigger.call(id)}.textContent.trim())) }
posted = lambda do |id|
  js(%(((r) => [r.querySelector('[data-slot$="-start-value"]')?.value, r.querySelector('[data-slot$="-end-value"]')?.value])(#{root.call(id)})))
end
focused = ->(id) { js(%(document.activeElement === #{trigger.call(id)})) }
day = ->(id, iso) { %("#" + #{panel.call(id)}.id + ' [data-slot="calendar-day"][data-date="#{iso}"]:not([data-outside])') }
caption = ->(id) { js(%(#{panel.call(id)}.querySelector('[data-slot="astryx-component-date-range-input-caption"]').textContent.trim())) }
months = ->(id) { js(%(Array.from(#{panel.call(id)}.querySelectorAll('[data-slot="calendar-grid"]')).map((grid) => grid.getAttribute("aria-label")))) }
reach = lambda do |id|
  js(%(void #{trigger.call(id)}.scrollIntoView({ block: "center" })))
  sleep 0.2
end
last_change = -> { js("window.astryxRangeChanges.at(-1)") }
changes = -> { js("window.astryxRangeChanges.length") }

js(%(void (() => { window.astryxRangeChanges = []; document.addEventListener("community--astryx-component-date-range-input:change", (event) => window.astryxRangeChanges.push(event.detail)) })()))

showcase = "astryx-date-range-input-showcase"
expect("the trigger is a button for a dialog, shut, named Date range: Select date range, showing the placeholder") do
  js(%(((el) => el.tagName === "BUTTON" && el.getAttribute("aria-haspopup") === "dialog" && el.getAttribute("aria-expanded") === "false" && el.getAttribute("aria-label") === "Date range: Select date range" && el.textContent.trim() === "Select date range" && el.labels[0].textContent.includes("Date range"))(#{trigger.call(showcase)})))
end
expect("the calendar button comes first, out of the tab order, named Open calendar") do
  js(%(((t, el) => t.tabIndex === -1 && t.getAttribute("aria-label") === "Open calendar" && (t.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING) !== 0)(#{toggle.call(showcase)}, #{trigger.call(showcase)})))
end
expect("the box is 32px with the 1px control edge, its corner and the 8px inset, the placeholder muted") do
  js(%(((style, el) => style.borderTopWidth === "1px" && parseFloat(style.borderTopLeftRadius) > 0 && style.paddingLeft === "8px" && style.columnGap === "8px" && getComputedStyle(el).color !== getComputedStyle(#{trigger.call("astryx-date-range-input-booking")}).color)(getComputedStyle(#{box.call(showcase)}), #{trigger.call(showcase)}))) &&
    js(%(#{box.call(showcase)}.getBoundingClientRect().height)) == 32
end
expect("a server range shows short dates in today's year and posts nothing without name:") do
  shows.call("astryx-date-range-input-confirmed") == "Mar 1 – Mar 31" &&
    js(%(#{trigger.call("astryx-date-range-input-confirmed")}.getAttribute("aria-label"))) == "Confirmed period: Mar 1 – Mar 31"
end
expect("the error status sets aria-invalid and the error edge") do
  js(%(((el, b) => el.getAttribute("aria-invalid") === "true" && getComputedStyle(b).borderTopColor !== getComputedStyle(#{box.call(showcase)}).borderTopColor)(#{trigger.call("astryx-date-range-input-booking")}, #{box.call("astryx-date-range-input-booking")})))
end

# A click on the trigger opens the dialog.
reach.call(showcase)
click "##{showcase}"
expect("a click on the trigger opens the dialog") { soon.call { open.call(showcase) } }
expect("the dialog is named Choose date range and the calendar button says Close calendar") do
  js(%(#{panel.call(showcase)}.getAttribute("role") === "dialog" && #{panel.call(showcase)}.getAttribute("aria-label") === "Choose date range" && #{toggle.call(showcase)}.getAttribute("aria-label") === "Close calendar"))
end
expect("the presets are a group named Preset date ranges with one button each") do
  js(%(((g) => g.getAttribute("role") === "group" && g.getAttribute("aria-label") === "Preset date ranges" && Array.from(g.querySelectorAll("button")).map((b) => b.textContent.trim()).join("|") === "Last 7 days|Last 30 days")(#{panel.call(showcase)}.querySelector('[data-slot="astryx-component-date-range-input-presets"]'))))
end
expect("two linked months, March and April 2026, under one header") do
  soon.call { months.call(showcase) == [ "March 2026", "April 2026" ] && caption.call(showcase) == "March 2026 – April 2026" }
end
expect("the dialog sits 4px under the box, at its start, the presets beside the months") do
  soon.call do
    js(%(((b, p, g, m) => Math.abs(p.left - b.left) < 1 && Math.abs(p.top - b.bottom - 4) < 1 && g.right <= m.left + 1 && Math.abs(g.top - m.top) < 1)(#{box.call(showcase)}.getBoundingClientRect(), #{panel.call(showcase)}.getBoundingClientRect(), #{panel.call(showcase)}.querySelector('[data-slot="astryx-component-date-range-input-presets"]').getBoundingClientRect(), #{panel.call(showcase)}.querySelector('[data-slot="astryx-component-date-range-input-pane"]').getBoundingClientRect())))
  end
end
expect("today is ringed and days outside the months are disabled") do
  js(%(((p) => p.querySelector('[data-date="2026-03-11"]:not([data-outside])').hasAttribute("data-today") && Array.from(p.querySelectorAll('[data-outside]')).every((d) => d.disabled))(#{panel.call(showcase)})))
end
shot "open"

# The first pick marks a start; a hover previews; the second ends the range.
click js(day.call(showcase, "2026-03-05"))
expect("the first pick marks a start and keeps the dialog open") do
  soon.call { js(%(document.querySelector(#{day.call(showcase, "2026-03-05")}).hasAttribute("data-selected"))) } && stays.call { open.call(showcase) }
end
expect("the start is announced") do
  soon.call { js(%(#{root.call(showcase)}.querySelector('[role="status"]').textContent.startsWith("Start date ") && #{root.call(showcase)}.querySelector('[role="status"]').textContent.endsWith("Select an end date."))) }
end
expect("nothing is committed yet") { posted.call(showcase) == [ "", "" ] && changes.call.zero? }
hover js(day.call(showcase, "2026-04-02"))
expect("a hovered day in the second month previews the range across both") do
  soon.call do
    js(%(((p) => p.querySelector('[data-date="2026-03-05"]:not([data-outside])').parentElement.getAttribute("data-astryx-component-date-range-input-preview") === "start" && p.querySelector('[data-date="2026-03-20"]:not([data-outside])').parentElement.hasAttribute("data-astryx-component-date-range-input-preview") && p.querySelector('[data-date="2026-04-02"]:not([data-outside])').parentElement.getAttribute("data-astryx-component-date-range-input-preview") === "end")(#{panel.call(showcase)})))
  end
end
shot "preview"
click js(day.call(showcase, "2026-04-02"))
expect("picking two days writes the range text into the trigger and both ISO dates into the hidden fields") do
  soon.call { shows.call(showcase) == "Mar 5 – Apr 2" && posted.call(showcase) == %w[2026-03-05 2026-04-02] }
end
expect("the change event carries both ISO dates") { last_change.call == { "value" => { "start" => "2026-03-05", "end" => "2026-04-02" } } }
expect("the trigger is renamed for the range") do
  js(%(#{trigger.call(showcase)}.getAttribute("aria-label"))) == "Date range: Mar 5 – Apr 2"
end
expect("the pick closes the dialog and gives focus back to the trigger") { soon.call { closed.call(showcase) && focused.call(showcase) } }

# Opened again, the range spans both months; the arrows turn both.
reach.call(showcase)
click "##{showcase}"
expect("the dialog opens again with the range across both months") do
  soon.call do
    open.call(showcase) &&
      js(%(((p) => p.querySelector('[data-date="2026-03-05"]:not([data-outside])').hasAttribute("data-range-start") && p.querySelector('[data-date="2026-03-31"]:not([data-outside])').hasAttribute("data-range-middle") && p.querySelector('[data-date="2026-04-02"]:not([data-outside])').hasAttribute("data-range-end"))(#{panel.call(showcase)})))
  end
end
shot "range"
click %(##{js(%(#{panel.call(showcase)}.id))} [data-astryx-component-date-range-input-step="1"])
expect("Next month turns both months") do
  soon.call { months.call(showcase) == [ "April 2026", "May 2026" ] && caption.call(showcase) == "April 2026 – May 2026" }
end
click %(##{js(%(#{panel.call(showcase)}.id))} [data-astryx-component-date-range-input-step="-1"])
expect("Previous month turns them back") { soon.call { months.call(showcase) == [ "March 2026", "April 2026" ] } }
focus js(day.call(showcase, "2026-03-31"))
press "ArrowRight"
expect("ArrowRight from the first month's last day moves focus into the second, the months kept") do
  soon.call { js(%(document.activeElement?.dataset.date === "2026-04-01" && document.activeElement.closest('[data-slot="calendar"]') === #{panel.call(showcase)}.querySelectorAll('[data-slot="calendar"]')[1])) } &&
    months.call(showcase) == [ "March 2026", "April 2026" ]
end
focus js(day.call(showcase, "2026-04-30"))
press "ArrowRight"
expect("ArrowRight past the second month turns both") do
  soon.call { js(%(document.activeElement?.dataset.date === "2026-05-01")) && months.call(showcase) == [ "April 2026", "May 2026" ] && caption.call(showcase) == "April 2026 – May 2026" }
end

# Escape clears a marked start first, then closes.
press "Enter"
expect("Enter on a day marks a start") { soon.call { js(%(document.querySelector(#{day.call(showcase, "2026-05-01")}).hasAttribute("data-selected"))) } }
press "Escape"
expect("Escape clears the marked start and keeps the dialog open") do
  soon.call { !js(%(document.querySelector(#{day.call(showcase, "2026-05-01")}).hasAttribute("data-selected"))) } && stays.call { open.call(showcase) }
end
press "Escape"
expect("Escape again closes the dialog and returns focus to the trigger") { soon.call { closed.call(showcase) && focused.call(showcase) } }
expect("the range is untouched") { posted.call(showcase) == %w[2026-03-05 2026-04-02] }

# A preset fills the range.
reach.call(showcase)
click "##{showcase}"
expect("the dialog opens on the range's months") { soon.call { open.call(showcase) && months.call(showcase) == [ "March 2026", "April 2026" ] } }
click %(##{js(%(#{panel.call(showcase)}.id))} [data-slot="astryx-component-date-range-input-preset"]), text: "Last 7 days"
expect("a preset fills the range and closes the dialog") do
  soon.call { posted.call(showcase) == %w[2026-03-05 2026-03-11] && shows.call(showcase) == "Mar 5 – Mar 11" && closed.call(showcase) }
end
expect("the preset's change event carries its dates") { last_change.call == { "value" => { "start" => "2026-03-05", "end" => "2026-03-11" } } }
expect("the chosen preset is current") do
  js(%(Array.from(#{panel.call(showcase)}.querySelectorAll('[aria-current="true"]')).map((b) => b.textContent.trim()).join("|"))) == "Last 7 days"
end

# Clear empties both fields and returns focus to the trigger.
reach.call(showcase)
click %(#{scope.call(showcase)} [data-slot="astryx-component-date-range-input-clear"] button)
expect("clear empties both fields and the trigger shows the placeholder") do
  soon.call { posted.call(showcase) == [ "", "" ] && shows.call(showcase) == "Select date range" && last_change.call == { "value" => nil } }
end
expect("clear returns focus to the trigger and hides itself") do
  soon.call { focused.call(showcase) && !visible?(%(#{scope.call(showcase)} [data-slot="astryx-component-date-range-input-clear"])) }
end

# Escape from a fresh dialog closes it and returns focus to the trigger.
press "Enter"
expect("Enter on the trigger opens the dialog") { soon.call { open.call(showcase) } }
press "Escape"
expect("Escape closes the dialog and returns focus to the trigger") { soon.call { closed.call(showcase) && focused.call(showcase) } }

# The stay: a week at most; longer picks and the two-week preset are refused.
stay = "astryx-date-range-input-stay"
reach.call(stay)
click "##{stay}"
expect("the stay opens on March and April, the days before Mar 8 disabled") do
  soon.call { open.call(stay) && months.call(stay) == [ "March 2026", "April 2026" ] } &&
    js(%(document.querySelector(#{day.call(stay, "2026-03-07")}).disabled && !document.querySelector(#{day.call(stay, "2026-03-08")}).disabled))
end
expect("near the page's end the dialog keeps its whole height under the field, inside the window") do
  soon.call do
    js(%(((b, p, s) => Math.abs(p.top - b.bottom - 4) < 1 && p.bottom <= innerHeight && s.scrollHeight <= s.clientHeight)(#{box.call(stay)}.getBoundingClientRect(), #{panel.call(stay)}.getBoundingClientRect(), #{panel.call(stay)}.querySelector('[data-slot="astryx-component-date-range-input-scroller"]'))))
  end
end
expect("the preset that breaks the week is refused but focusable") do
  js(%(((b) => b.getAttribute("aria-disabled") === "true" && !b.disabled)(Array.from(#{panel.call(stay)}.querySelectorAll('[data-slot="astryx-component-date-range-input-preset"]')).find((b) => b.textContent.includes("Two weeks")))))
end
expect("the previous month is refused at the minimum") do
  js(%(#{panel.call(stay)}.querySelector('[data-astryx-component-date-range-input-step="-1"]').getAttribute("aria-disabled"))) == "true"
end
click js(day.call(stay, "2026-03-16"))
expect("a marked start disables the days more than a week away") do
  soon.call { js(%(document.querySelector(#{day.call(stay, "2026-03-23")}).disabled && !document.querySelector(#{day.call(stay, "2026-03-22")}).disabled && document.querySelector(#{day.call(stay, "2026-03-09")}).disabled && !document.querySelector(#{day.call(stay, "2026-03-10")}).disabled)) }
end
click js(day.call(stay, "2026-03-12"))
expect("a pick before the start ends the range in date order") do
  soon.call { posted.call(stay) == %w[2026-03-12 2026-03-16] && shows.call(stay) == "Mar 12 – Mar 16" && closed.call(stay) }
end

# A host's script writes the range.
js(%(void #{root.call(stay)}.setAttribute("data-community--astryx-component-date-range-input-value-value", "2026-04-01/2026-04-05")))
expect("a host's write moves the trigger and the fields without a change event") do
  before = changes.call
  soon.call { shows.call(stay) == "Apr 1 – Apr 5" && posted.call(stay) == %w[2026-04-01 2026-04-05] } && changes.call == before
end

# A disabled field does not open on click and says why.
locked = "astryx-date-range-input-locked"
reach.call(locked)
expect("a disabled trigger keeps its tab stop, aria-disabled, with no dialog") do
  js(%(((el, r) => el.tabIndex === 0 && el.getAttribute("aria-disabled") === "true" && !el.hasAttribute("aria-controls") && !r.querySelector('[role="dialog"]'))(#{trigger.call(locked)}, #{root.call(locked)})))
end
focus "##{locked}"
expect("focus on a disabled field shows why") do
  soon.call { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => !tip.hidden && tip.textContent.includes("Editor role")))) }
end
click "##{locked}"
expect("a click opens nothing") { stays.call { js(%(#{trigger.call(locked)}.getAttribute("aria-expanded") === "false")) && js(%(!document.querySelector('[data-slot="popover-content"][aria-label="Choose date range"]:not([hidden])'))) } }
expect("the reason describes the trigger") do
  js(%(#{trigger.call(locked)}.getAttribute("aria-describedby").includes(#{"#{locked}-disabled-reason".to_json})))
end
expect("a busy field is aria-busy and shows a spinner") do
  js(%(((el, r) => el.getAttribute("aria-busy") === "true" && el.getAttribute("aria-disabled") === "true" && !!r.querySelector('[data-slot="astryx-component-date-range-input-spinner"]'))(#{trigger.call("astryx-date-range-input-busy")}, #{root.call("astryx-date-range-input-busy")})))
end

# The control alone, named by another element.
alone = "astryx-date-range-input-alone"
expect("the control alone is named by another element and its own text, and posts its range") do
  js(%(#{trigger.call(alone)}.getAttribute("aria-labelledby") === "astryx-date-range-input-alone-name astryx-date-range-input-alone" && #{trigger.call(alone)}.labels.length === 0 && #{trigger.call(alone)}.getAttribute("aria-describedby") === "astryx-date-range-input-alone-hint")) &&
    posted.call(alone) == %w[2026-03-16 2026-03-20] && js(%(#{box.call(alone)}.getBoundingClientRect().height)) == 28
end
reach.call(alone)
click "##{alone}"
expect("number_of_months: 1 shows one month under its own name") do
  soon.call { open.call(alone) && months.call(alone) == [ "March 2026" ] && caption.call(alone) == "March 2026" }
end
press "Escape"
expect("Escape closes it") { soon.call { closed.call(alone) } }
