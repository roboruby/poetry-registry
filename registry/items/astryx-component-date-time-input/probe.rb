# frozen_string_literal: true

# The Meeting time field at rest: two boxes side by side, the date input
# named by the label and the time input "Meeting time time", nothing
# posted. Typing "mar 21 2026" and Tab writes March 21, 2026, fills the
# time with the browser's clock, posts both joined and reaches the clear
# button. A typed time joins the date; an emptied time keeps its time; the
# clear button empties both. February 30 shows "Enter a real date" under
# the row; a rejected date replaces the host's error, a refused time
# replaces a warning and not an error with a message. On the booking
# window's first and last days the time is pulled inside the bounds and
# the time box refuses times beyond them. A time typed with no date is
# dropped on leaving, and the arrows step nothing. The row wraps at 300px.
# The heights, the 24-hour time with seconds, the disabled and busy fields.
# The calendar is named Choose date and time.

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

field = ->(name) { "astryx-date-time-input-#{name}" }
input = ->(name) { %(document.getElementById(#{field.call(name).to_json})) }
time_input = ->(name) { %(document.getElementById(#{"#{field.call(name)}-time".to_json})) }
root = ->(name) { %(#{input.call(name)}.closest('[data-slot="astryx-component-date-time-input"]')) }
scope = ->(name) { %([data-slot="astryx-component-date-time-input"]:has(##{field.call(name)})) }
date_box = ->(name) { %(#{root.call(name)}.querySelector(".astryx-component-date-input-box")) }
time_box = ->(name) { %(#{root.call(name)}.querySelector(".astryx-component-time-input-box")) }
shows = ->(name) { js(%(#{input.call(name)}.value)) }
shows_time = ->(name) { js(%(#{time_input.call(name)}.value)) }
posted = ->(name) { js(%(#{root.call(name)}.querySelector('[data-slot="astryx-component-date-time-input-value"]').value)) }
message = lambda do |name|
  js(%(((e) => e && !e.hidden && getComputedStyle(e).display !== "none" ? e.textContent.trim() : null)(document.getElementById(#{"#{field.call(name)}-entry-status".to_json}))))
end
host_status = ->(name) { js(%(getComputedStyle(document.getElementById(#{"#{field.call(name)}-status".to_json})).display !== "none")) }
reach = lambda do |name|
  js(%(void #{input.call(name)}.scrollIntoView({ block: "center" })))
  sleep 0.2
end
select_date = ->(name) { js(%(void (#{input.call(name)}.focus(), #{input.call(name)}.select()))) }
select_time = ->(name) { js(%(void (#{time_input.call(name)}.focus(), #{time_input.call(name)}.select()))) }
changes = ->(name) { js(%(window.astryxDateTimeChanges.filter((change) => change.id === #{field.call(name).to_json}).length)) }
last_change = ->(name) { js(%(window.astryxDateTimeChanges.filter((change) => change.id === #{field.call(name).to_json}).at(-1)?.value ?? null)) }
height = ->(box) { js(%(#{box}.getBoundingClientRect().height)).round }

js(<<~JS)
  (() => {
    window.astryxDateTimeChanges = [];
    document.addEventListener("community--astryx-component-date-time-input:change", (event) => {
      const id = event.target.querySelector('[data-slot="astryx-component-date-input-input"]').id;
      window.astryxDateTimeChanges.push({ id, value: event.detail.value });
    });
    return true;
  })()
JS

# At rest.
meeting = "meeting"
expect("the date input is named by the label and shows Select a date") do
  js(%(((el) => document.getElementById(el.getAttribute("aria-labelledby")).textContent === "Meeting time" && el.labels[0].textContent.includes("Meeting time") && el.placeholder === "Select a date")(#{input.call(meeting)})))
end
expect("the time input is named Meeting time time and shows Select a time") do
  js(%(((el) => document.getElementById(el.getAttribute("aria-labelledby")).textContent === "Meeting time time" && el.placeholder === "Select a time")(#{time_input.call(meeting)})))
end
expect("nothing is posted") { posted.call(meeting) == "" }
expect("the calendar is named Choose date and time") do
  js(%(((r) => document.getElementById(r.querySelector('[aria-haspopup="dialog"]').getAttribute("aria-controls"))?.getAttribute("aria-label") === "Choose date and time")(#{root.call(meeting)})))
end
expect("the two 32px boxes share a row, 8px apart and as wide as each other") do
  js(%(((d, t) => d.top === t.top && Math.abs(t.left - d.right - 8) < 0.5 && Math.abs(d.width - t.width) < 0.5 && d.width >= 196)(#{date_box.call(meeting)}.getBoundingClientRect(), #{time_box.call(meeting)}.getBoundingClientRect()))) &&
    height.call(date_box.call(meeting)) == 32 && height.call(time_box.call(meeting)) == 32
end

# A narrow row wraps each box onto its own line.
js(%(void (document.getElementById("astryx-date-time-input-showcase").style.width = "300px")))
expect("at 300px the time box wraps under the date box, each the row's width") do
  soon.call do
    js(%(((d, t) => t.top >= d.bottom + 7.5 && Math.abs(d.left - t.left) < 0.5 && Math.abs(d.width - 300) < 0.5 && Math.abs(t.width - 300) < 0.5)(#{date_box.call(meeting)}.getBoundingClientRect(), #{time_box.call(meeting)}.getBoundingClientRect())))
  end
end
js(%(void (document.getElementById("astryx-date-time-input-showcase").style.width = "")))

# Type a date and Tab: the time takes the browser's clock.
reach.call(meeting)
click "##{field.call(meeting)}"
type "mar 21 2026"
press "Tab"
expect("Tab writes the date as March 21, 2026") { soon.call { shows.call(meeting) == "March 21, 2026" } }
expect("the empty time fills with the browser's clock, and both post joined") do
  soon.call do
    js(<<~JS)
      ((posted, shown) => {
        const match = /^2026-03-21T(\\d{2}):(\\d{2})$/.exec(posted);
        if (!match) return false;
        const now = new Date();
        const hour = Number(match[1]);
        const late = ((now.getHours() * 60 + now.getMinutes()) - (hour * 60 + Number(match[2])) + 1440) % 1440;
        return late <= 1 && shown === `${hour % 12 || 12}:${match[2]} ${hour < 12 ? "AM" : "PM"}`;
      })(#{posted.call(meeting).to_json}, #{shows_time.call(meeting).to_json})
    JS
  end
end
expect("the change event carries the joined value") { soon.call { last_change.call(meeting) == posted.call(meeting) } }
expect("Tab reaches the clear button, named Clear Meeting time") do
  soon.call { js(%(document.activeElement?.getAttribute("aria-label") === "Clear Meeting time")) }
end
shot "typed"

# A typed time joins the date; an emptied time keeps the one it had.
select_time.call(meeting)
type "2:30 pm"
press "Tab"
expect("a typed time joins the date") do
  soon.call { posted.call(meeting) == "2026-03-21T14:30" && shows_time.call(meeting) == "2:30 PM" && last_change.call(meeting) == "2026-03-21T14:30" }
end
select_time.call(meeting)
press "Backspace"
press "Tab"
expect("an emptied time comes back, the value kept") do
  soon.call { shows_time.call(meeting) == "2:30 PM" } && stays.call { posted.call(meeting) == "2026-03-21T14:30" }
end

# Clear empties both.
before = changes.call(meeting)
reach.call(meeting)
click %(#{scope.call(meeting)} [data-slot="astryx-component-date-input-clear"] button)
expect("the clear button empties the date, the time and the value") do
  soon.call { shows.call(meeting) == "" && shows_time.call(meeting) == "" && posted.call(meeting) == "" }
end
expect("it dispatches null once, and focus is in the date input") do
  soon.call { changes.call(meeting) == before + 1 && last_change.call(meeting).nil? && js(%(document.activeElement === #{input.call(meeting)})) }
end

# An invalid date: its message under the row, nothing posted.
press "Escape"
select_date.call(meeting)
type "feb 30 2026"
press "Enter"
expect("February 30 shows Enter a real date under the row") { soon.call { message.call(meeting) == "Enter a real date" } }
expect("the date box takes the error edge with no glyph in it, and the value stays empty") do
  js(%(((r) => r.querySelector('[data-slot="astryx-component-date-input"]').hasAttribute("data-rejected") && getComputedStyle(r.querySelector('[data-slot="astryx-component-date-input-entry-glyph"]')).display === "none")(#{root.call(meeting)}))) &&
    posted.call(meeting) == ""
end
expect("the message sits under the row, the only copy of it, and the date box has none of its own") do
  js(%(((r, row, entry) => entry.getBoundingClientRect().top > row.bottom && !r.querySelector('[data-slot="astryx-component-date-input"] [data-slot$="entry-error"]') && Array.from(r.querySelectorAll('[data-slot="astryx-component-date-input"] *')).every((node) => node.getAttribute("role") === "alert" || node.children.length > 0 || !node.textContent.includes("Enter a real date")))(#{root.call(meeting)}, #{root.call(meeting)}.querySelector('[data-slot="astryx-component-date-time-input-row"]').getBoundingClientRect(), document.getElementById(#{"#{field.call(meeting)}-entry-status".to_json}))))
end
expect("both inputs are described by the message and invalid") do
  js(%([#{input.call(meeting)}, #{time_input.call(meeting)}].every((el, index) => (el.getAttribute("aria-describedby") || "").split(" ").includes(#{"#{field.call(meeting)}-entry-status".to_json}) && (index > 0 || el.getAttribute("aria-invalid") === "true"))))
end
shot "invalid"
select_date.call(meeting)
type "mar 21 2026"
expect("a real date ends the message") { soon.call { message.call(meeting).nil? && posted.call(meeting).start_with?("2026-03-21T") } }
expect("and the inputs are described as the server wrote them") do
  js(%([#{input.call(meeting)}, #{time_input.call(meeting)}].every((el) => !(el.getAttribute("aria-describedby") || "").includes("-entry-"))))
end
press "Escape"

# A host's error: a rejected date replaces it; a refused time does not.
booked = "booked"
reach.call(booked)
select_date.call(booked)
type "blah"
press "Enter"
expect("a rejected date replaces the host's error") { soon.call { message.call(booked) == "Invalid date" && !host_status.call(booked) } }
select_date.call(booked)
type "jan 25 2026"
press "Enter"
expect("the host's error comes back") { soon.call { message.call(booked).nil? && host_status.call(booked) } }
press "Escape"
select_time.call(booked)
type "abc"
press "Enter"
expect("a refused time leaves the host's error with its message") do
  soon.call { js(%(#{time_input.call(booked)}.getAttribute("aria-invalid") === "true")) } && stays.call { message.call(booked).nil? && host_status.call(booked) }
end
select_time.call(booked)
type "9:00 am"
press "Tab"

# A refused time replaces a warning.
preferred = "preferred"
reach.call(preferred)
select_time.call(preferred)
type "abc"
press "Enter"
expect("a refused time shows Invalid time in the warning's place") do
  soon.call { message.call(preferred) == "Invalid time" && !host_status.call(preferred) }
end
expect("the time input is described by it") do
  js(%(#{time_input.call(preferred)}.getAttribute("aria-describedby").split(" ").includes(#{"#{field.call(preferred)}-entry-status".to_json})))
end
select_time.call(preferred)
type "2:00 pm"
press "Tab"
expect("a good time brings the warning back") { soon.call { message.call(preferred).nil? && host_status.call(preferred) } }

# Attached: the status tucks under the row, its glyph in the date box; a
# rejection takes its place there. Tooltip: the glyph is a button.
returning = "return"
expect("an attached status tucks under the row with the glyph in the date box") do
  js(%(((r, status) => status.dataset.variant === "attached" && status.getBoundingClientRect().top < r.querySelector('[data-slot="astryx-component-date-time-input-row"]').getBoundingClientRect().bottom && !!r.querySelector('[data-slot="astryx-component-date-input-status"] svg'))(#{root.call(returning)}, document.getElementById(#{"#{field.call(returning)}-status".to_json}))))
end
reach.call(returning)
select_date.call(returning)
type "blah"
press "Enter"
expect("an attached rejection tucks in the status's place") do
  soon.call { message.call(returning) == "Invalid date" && !host_status.call(returning) && js(%(document.getElementById(#{"#{field.call(returning)}-entry-status".to_json}).dataset.variant === "attached")) }
end
select_date.call(returning)
type "feb 2 2026"
press "Enter"
press "Escape"
expect("the tooltip variant's glyph is a button in the date box, and no box shows") do
  js(%(((r) => !!r.querySelector('[data-slot="astryx-component-date-input-status"] button') && !r.parentElement.querySelector('[data-slot="astryx-component-field-status"]:not([hidden])'))(#{root.call("renewal")})))
end

# The booking window: the first and last days bound the time.
appointment = "appointment"
time_root = %(#{root.call(appointment)}.querySelector('[data-slot="astryx-component-time-input"]'))
expect("the description describes both inputs") do
  js(%([#{input.call(appointment)}, #{time_input.call(appointment)}].every((el) => (el.getAttribute("aria-describedby") || "").split(" ").includes(#{"#{field.call(appointment)}-desc".to_json}))))
end
reach.call(appointment)
select_date.call(appointment)
type "mar 15 2026"
press "Enter"
expect("a day inside the window posts with a time") { soon.call { posted.call(appointment).start_with?("2026-03-15T") } }
select_time.call(appointment)
type "8:00 am"
press "Tab"
expect("any time is taken on a day inside the window") { soon.call { posted.call(appointment) == "2026-03-15T08:00" } }
select_date.call(appointment)
type "mar 10 2026"
press "Enter"
expect("moving to the first day pulls the time up to 9:00 AM") do
  soon.call { posted.call(appointment) == "2026-03-10T09:00" && shows_time.call(appointment) == "9:00 AM" }
end
expect("the time box takes the first day's bound") do
  js(%(#{time_root}.getAttribute("data-community--astryx-component-time-input-min-value") === "09:00"))
end
press "Escape"
select_time.call(appointment)
press "ArrowDown"
expect("ArrowDown cannot go below it") { stays.call { shows_time.call(appointment) == "9:00 AM" && posted.call(appointment) == "2026-03-10T09:00" } }
select_time.call(appointment)
type "8:30 am"
expect("a time before it is refused as soon as it is whole") do
  soon.call { message.call(appointment) == "Invalid time" } && posted.call(appointment) == "2026-03-10T09:00"
end
select_time.call(appointment)
type "11:00 pm"
press "Tab"
expect("a time after it is taken") { soon.call { posted.call(appointment) == "2026-03-10T23:00" && message.call(appointment).nil? } }
select_date.call(appointment)
type "mar 20 2026"
press "Enter"
expect("moving to the last day pulls the time down to 5:00 PM") do
  soon.call { posted.call(appointment) == "2026-03-20T17:00" && shows_time.call(appointment) == "5:00 PM" }
end
expect("the time box takes the last day's bound and drops the first's") do
  js(%(#{time_root}.getAttribute("data-community--astryx-component-time-input-max-value") === "17:00" && #{time_root}.getAttribute("data-community--astryx-component-time-input-min-value") === ""))
end
select_date.call(appointment)
type "mar 25 2026"
expect("a day past the window names its bounds under the row") do
  soon.call { message.call(appointment) == "Enter a date from March 10, 2026 to March 20, 2026" } && posted.call(appointment) == "2026-03-20T17:00"
end
select_date.call(appointment)
type "mar 20 2026"
press "Enter"
press "Escape"

# No date: the arrows step nothing, and a typed time is dropped on leaving.
small = "small"
reach.call(small)
select_time.call(small)
press "ArrowUp"
expect("without a date the arrows step nothing") { stays.call { shows_time.call(small) == "" } }
type "9:15 am"
expect("the typed time stays while the time box has focus") { shows_time.call(small) == "9:15 am" }
press "Tab"
expect("leaving drops it") { soon.call { shows_time.call(small) == "" } && changes.call(small).zero? }

# Heights, formats, disabled and busy.
expect("the sizes are 28 and 36px for both boxes") do
  [ height.call(date_box.call("small")), height.call(time_box.call("small")), height.call(date_box.call("large")), height.call(time_box.call("large")) ] == [ 28, 28, 36, 36 ]
end
expect("a 24-hour time with seconds is written and posted whole") do
  shows.call("departure") == "March 21, 2026" && shows_time.call("departure") == "14:30:45" && posted.call("departure") == "2026-03-21T14:30:45"
end
locked = "locked"
expect("a disabled field keeps both tab stops, read only") do
  js(%([#{input.call(locked)}, #{time_input.call(locked)}].every((el) => el.readOnly && el.getAttribute("aria-disabled") === "true")))
end
reach.call(locked)
focus "##{field.call(locked)}-time"
expect("focus in a disabled box says why") do
  soon.call { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => !tip.hidden && tip.textContent.includes("Editor role")))) }
end
busy = "busy"
expect("a busy field spins in the date box, both boxes dimmed and held") do
  js(%(((r) => !!r.querySelector('[data-slot="astryx-component-date-input-spinner"]') && getComputedStyle(r.querySelector(".astryx-component-date-input-box")).opacity === "0.5" && getComputedStyle(r.querySelector(".astryx-component-time-input-box")).opacity === "0.5")(#{root.call(busy)}))) &&
    js(%(#{input.call(busy)}.readOnly && #{time_input.call(busy)}.getAttribute("aria-disabled") === "true"))
end

# The status a host's script sets (live_status: true): it writes the
# field's status and message values, and both edges, the message under the
# row, both inputs' aria-invalid and aria-describedby follow together.
live = lambda do |name, type, words = ""|
  js(<<~JS)
    (() => {
      const root = #{input.call(name)}.closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{words.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{type.to_json});
      return true;
    })()
  JS
end
edges = ->(name) { js(%(Array.from(#{root.call(name)}.querySelectorAll('[data-slot="astryx-component-date-input"], [data-slot="astryx-component-time-input"]')).map((box) => box.getAttribute("data-status")))) }
borders = ->(name) { [ js(%(getComputedStyle(#{date_box.call(name)}).borderTopColor)), js(%(getComputedStyle(#{time_box.call(name)}).borderTopColor)) ] }
boxes = ->(name) { js(%(document.querySelectorAll(#{"##{field.call(name)}-status".to_json}).length)) }
described = ->(name) { [ js(%(#{input.call(name)}.getAttribute("aria-describedby"))), js(%(#{time_input.call(name)}.getAttribute("aria-describedby"))) ] }
invalid = ->(name) { [ js(%(#{input.call(name)}.getAttribute("aria-invalid"))), js(%(#{time_input.call(name)}.getAttribute("aria-invalid"))) ] }
words = ->(name) { boxes.call(name) == 1 && host_status.call(name) ? js(%(document.getElementById(#{"#{field.call(name)}-status".to_json}).textContent.trim())) : nil }
desc = "#{field.call(appointment)}-desc"
status_id = "#{field.call(appointment)}-status"
entry_id = "#{field.call(appointment)}-entry-status"
window_words = "Enter a date from March 10, 2026 to March 20, 2026"

js("document.activeElement?.blur()")
reach.call(appointment)
expect("a live field at rest shows no status, its message boxes in templates") do
  edges.call(appointment) == [ nil, nil ] && boxes.call(appointment).zero? && described.call(appointment) == [ desc, desc ] &&
    invalid.call(appointment) == [ nil, nil ] && js(%(#{input.call(appointment)}.closest('[data-slot="field"]').querySelectorAll("template").length)) == 3
end
live.call(appointment, "error", "Choose an appointment.")
expect("an error written in shows both error edges and the message under the row with its glyph") do
  soon.call { words.call(appointment) == "Choose an appointment." } && edges.call(appointment) == %w[error error] &&
    attr("##{status_id}", "data-variant") == "detached" && count("##{status_id} [data-slot='astryx-component-field-status-icon']") == 1
end
expect("both inputs turn invalid, described by the message after the description") do
  soon.call { invalid.call(appointment) == %w[true true] } && described.call(appointment) == [ "#{desc} #{status_id}" ] * 2
end
expect("both edges take the destructive colour the server's error draws") do
  borders.call(appointment) == borders.call(booked) && borders.call(appointment).uniq.size == 1
end
live.call(appointment, "warning", "Afternoons are busy.")
expect("a warning swaps the edges and the message, and takes aria-invalid off both inputs") do
  soon.call { words.call(appointment) == "Afternoons are busy." } && edges.call(appointment) == %w[warning warning] &&
    soon.call { invalid.call(appointment) == [ nil, nil ] } && described.call(appointment) == [ "#{desc} #{status_id}" ] * 2
end

# The seam meets a rejection: a rejected date's message takes a warning's
# place; a host's error with a message wins over it; either clearing
# leaves the other. A refused time meets it the same way.
select_date.call(appointment)
type "mar 25 2026"
expect("a day past the window under a live warning shows its message in the warning's place") do
  soon.call { message.call(appointment) == window_words } && !host_status.call(appointment) &&
    described.call(appointment) == [ "#{desc} #{entry_id}" ] * 2 && invalid.call(appointment).first == "true"
end
shot "seam-rejection"
live.call(appointment, "error", "Book inside the window.")
expect("a host's error with a message written in wins over the rejected date") do
  soon.call { message.call(appointment).nil? && words.call(appointment) == "Book inside the window." } &&
    described.call(appointment) == [ "#{desc} #{status_id}" ] * 2 && invalid.call(appointment) == %w[true true]
end
live.call(appointment, "", "")
expect("the host clearing its status leaves the rejected date's message") do
  soon.call { message.call(appointment) == window_words } && boxes.call(appointment).zero? && edges.call(appointment) == [ nil, nil ] &&
    described.call(appointment) == [ "#{desc} #{entry_id}" ] * 2 && invalid.call(appointment) == [ "true", nil ]
end
select_date.call(appointment)
type "mar 20 2026"
press "Enter"
press "Escape"
expect("a date inside the window ends it") { soon.call { message.call(appointment).nil? } && described.call(appointment) == [ desc, desc ] }
live.call(appointment, "warning", "Afternoons are busy.")
select_time.call(appointment)
type "abc"
press "Enter"
expect("a refused time under a live warning shows Invalid time in its place") do
  soon.call { message.call(appointment) == "Invalid time" } && !host_status.call(appointment) && invalid.call(appointment).last == "true"
end
live.call(appointment, "error", "Pick a time.")
expect("a host's error with a message wins over the refused time") do
  soon.call { message.call(appointment).nil? && words.call(appointment) == "Pick a time." } && invalid.call(appointment) == %w[true true]
end
select_time.call(appointment)
type "4:00 pm"
press "Tab"
live.call(appointment, "", "")
expect("clearing takes every part away") do
  soon.call { boxes.call(appointment).zero? && edges.call(appointment) == [ nil, nil ] } && message.call(appointment).nil? &&
    invalid.call(appointment) == [ nil, nil ] && described.call(appointment) == [ desc, desc ] &&
    posted.call(appointment) == "2026-03-20T16:00"
end

# Tooltip: the date box's glyph is a button whose tooltip shows the
# message, drawn as the attached glyph is: 20px, in the status colour.
renewal = "renewal"
tip = %(#{scope.call(renewal)} [data-slot="astryx-component-date-input-status"] button)
glyph_look = lambda do |selector|
  JSON.parse(js(<<~JS))
    (() => {
      const svg = document.querySelector(#{"#{selector} svg".to_json});
      const box = svg.getBoundingClientRect();
      return JSON.stringify({ size: Math.round(box.width), color: getComputedStyle(svg).color });
    })()
  JS
end
reach.call(renewal)
live.call(renewal, "error", "This plan cannot renew.")
expect("a tooltip-variant error shows the error glyph as a button named Error details, 20px in the destructive colour") do
  soon.call { count(tip) == 1 && attr(tip, "aria-label") == "Error details" } && edges.call(renewal) == %w[error error] &&
    glyph_look.call(tip).then { |look| look["size"] == 20 && look["color"] == borders.call(renewal).first }
end
expect("its hidden message describes both inputs") do
  text("##{field.call(renewal)}-status") == "This plan cannot renew." &&
    described.call(renewal) == [ "#{field.call(renewal)}-status" ] * 2 && invalid.call(renewal) == %w[true true]
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus tip
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "This plan cannot renew.") } }
press "Escape"
live.call(renewal, "", "")
expect("clearing takes the glyph and the message away") do
  soon.call { count(tip).zero? } && boxes.call(renewal).zero? && edges.call(renewal) == [ nil, nil ] && invalid.call(renewal) == [ nil, nil ]
end
