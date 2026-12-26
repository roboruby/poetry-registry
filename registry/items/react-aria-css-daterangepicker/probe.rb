# frozen_string_literal: true

# The chevron button sits in the field's row, as the original's FieldButton
# does: the group's own child after the dates' row, 24px square, 4px in
# from the group's end, top and bottom, the end date 28px before it.
picker = ->(name) { %([data-slot="react-aria-css-daterangepicker"]:has(input[name="#{name}[start]"])) }
# Where a picker's button, row and panel sit, what its fields hold and
# what its calendar has chosen. The open panel is in body: it is found
# through the button's aria-controls.
read = lambda do |name|
  js(<<~JS)
    ((root) => {
      const round = (number) => Math.round(number * 100) / 100;
      const group = root.querySelector('[data-slot="react-aria-css-daterangepicker-group"]');
      const row = root.querySelector('[data-slot="react-aria-css-daterangepicker-fields"]');
      const triggers = root.querySelectorAll('[data-slot="popover-trigger"]');
      const button = triggers[0];
      const panel = document.getElementById(button.getAttribute("aria-controls"));
      const calendar = panel.querySelector('[data-slot="calendar"]');
      // The button's box as laid out: while its calendar is open it is drawn a tenth smaller, about its centre.
      const drawn = button.getBoundingClientRect(), dx = (button.offsetWidth - drawn.width) / 2, dy = (button.offsetHeight - drawn.height) / 2;
      const b = { left: drawn.left - dx, right: drawn.right + dx, top: drawn.top - dy, bottom: drawn.bottom + dy, width: button.offsetWidth, height: button.offsetHeight };
      const g = group.getBoundingClientRect(), r = row.getBoundingClientRect();
      const e = row.lastElementChild.getBoundingClientRect(), p = panel.getBoundingClientRect();
      const field = getComputedStyle(group);
      return {
        triggers: triggers.length, inRow: button.parentElement === group && button.previousElementSibling === row,
        size: [round(b.width), round(b.height)],
        left: round(b.left - g.left), right: round(g.right - b.right), top: round(b.top - g.top), bottom: round(g.bottom - b.bottom),
        rowToButton: round(b.left - r.right), buttonToRow: round(r.left - b.right), endToButton: round(b.left - e.right),
        width: round(g.width), scrolls: row.scrollWidth > row.clientWidth,
        ring: field.outlineStyle === "none" ? "0px" : field.outlineWidth,
        buttonRing: getComputedStyle(button).outlineStyle === "none" ? "0px" : getComputedStyle(button).outlineWidth,
        scale: getComputedStyle(button).scale,
        open: button.getAttribute("aria-expanded") === "true" && !panel.hidden && p.width > 0,
        start: round(p.left - g.left), end: round(g.right - p.right),
        held: ["start", "end"].map((edge) => root.querySelector(`input[name$="[${edge}]"]`).value),
        range: ["start", "end"].map((edge) => calendar.getAttribute(`data-poetry--core--calendar-range-${edge}-value`))
      };
    })(document.querySelector(#{picker.(name).to_json}))
  JS
end
# A place to the half pixel: the fields' widths are fractions, their edges are not.
at = ->(value, place) { (value - place).abs <= 0.5 }
names = %w[trip vacation visit stay booking conference archived]

rows = names.map { read.(_1) }
expect("each picker has one chevron button, the group's own child after the dates' row") do
  rows.all? { _1["triggers"] == 1 && _1["inRow"] }
end
expect("the button is 24px square, 4px from the group's end, top and bottom, and the dates' row ends where it starts") do
  rows.all? do |row|
    row["size"] == [ 24, 24 ] && at.(row["right"], 4) && at.(row["top"], 4) && at.(row["bottom"], 4) && at.(row["rowToButton"], 0)
  end
end
expect("the end date keeps the original's 28px before the button") { rows.all? { at.(_1["endToButton"], 28) } }
expect("Vacation's open panel hangs from the field, not the button: their start edges together") do
  rows[1]["open"] && at.(rows[1]["start"], 0)
end
expect("while its calendar is open Vacation's button stays pressed, a tenth smaller; the others are at rest") do
  rows.map { _1["scale"] } == [ "none", "0.9" ] + [ "none" ] * 5
end

# Vacation's calendar, open from the start, is the original's range
# calendar: its title a level-two heading, one-letter weekday heads, only
# the weeks the month needs, the neighbouring months' days disabled, and
# the chosen range described to a screen reader. An arrow onto a
# neighbouring month's day turns to its month, where it is live.
calendar = %(Array.from(document.querySelectorAll('[data-slot="calendar"]')).find((root) => root.getBoundingClientRect().height > 0))
shown = ->(code) { js(%(((root) => #{code})(#{calendar}))) }
title = %(root.querySelector('[data-slot="calendar-caption"]'))

expect("the open calendar shows November 2026 under a level-two heading") do
  shown.call(%([#{title}.tagName, #{title}.textContent.trim()])) == [ "H2", "November 2026" ]
end
expect("its weekday heads are one letter") do
  shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-weekday"]')).map((day) => day.textContent.trim()).join(" "))) == "S M T W T F S"
end
expect("it shows the five weeks November needs, December 1 to 5 disabled") do
  shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-week"]')).filter((week) => week.getBoundingClientRect().height > 0).length)) == 5 &&
    shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-day"][data-outside]')).filter((day) => day.getBoundingClientRect().height > 0).map((day) => day.disabled))) == [ true ] * 5
end
expect("the range is described") do
  shown.call(%(document.getElementById(root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby")).textContent.trim())) ==
    "Selected range: Thursday, November 12, 2026 to Tuesday, November 24, 2026"
end

# unavailable: is the original's isDateUnavailable, and contiguous: false
# its allowsNonContiguousRanges. Vacation holds the forms example, "today"
# held to Monday, November 2: no day before it, no weekend, and three
# taken stretches (the 2nd to the 7th, the 16th to the 18th, the 25th and
# the 26th). Its range, the 12th to the 24th, runs across taken days. A
# taken day says it is unavailable, keeps focus and the arrow keys, and
# refuses a press and Enter.
# A day's own button in the open calendar: whether it is disabled, what it
# says to a screen reader, whether it is marked unavailable, whether it is
# inside the range, and its strike.
day = lambda do |date|
  shown.call(%(((button) => [button.disabled, button.getAttribute("aria-disabled"), button.hasAttribute("data-unavailable"), button.hasAttribute("data-range-middle"), getComputedStyle(button).textDecorationLine])(root.querySelector('[data-slot="calendar-day"][data-date="#{date}"]:not([data-outside])'))))
end
expect("inside Vacation's range the taken 14th and 17th are unavailable: said so, struck through, not disabled, and still in the range") do
  [ day.("2026-11-14"), day.("2026-11-17") ] == [ [ false, "true", true, true, "line-through" ] ] * 2
end
expect("an open day of the range is none of that, and the Sunday before the earliest day is disabled as well") do
  day.("2026-11-13") == [ false, nil, false, true, "none" ] && day.("2026-11-01").first(3) == [ true, "true", true ]
end
click '[data-slot="calendar-day"][data-date="2026-11-17"]'
wait 0.3
expect("a press on the taken 17th picks nothing: the range, the fields and the open calendar stay") do
  read.("vacation").values_at("held", "range", "open") == [ %w[2026-11-12 2026-11-24] ] * 2 + [ true ]
end
focus '[data-slot="calendar-day"][data-date="2026-11-13"]'
press "ArrowRight"
expect("ArrowRight from Friday the 13th lands on the unavailable Saturday") do
  active == "button calendar-day Saturday, November 14, 2026"
end
press "Enter"
wait 0.3
expect("and Enter on it picks nothing") do
  read.("vacation").values_at("held", "range", "open") == [ %w[2026-11-12 2026-11-24] ] * 2 + [ true ]
end
click '[data-slot="calendar-day"][data-date="2026-11-27"]'
wait 0.5
expect("a pick of the 27th moves the end there, across the taken 25th and 26th: both fields fill and the calendar closes") do
  read.("vacation").values_at("held", "range", "open") == [ %w[2026-11-12 2026-11-27] ] * 2 + [ false ]
end
click %(#{picker.("vacation")} [data-slot="popover-trigger"])
wait 0.5
focus '[data-slot="calendar-day"][data-date="2026-11-26"]'
press "ArrowDown"
expect("ArrowDown from November 26 turns to December and lands on the 3rd") do
  shown.call(%(#{title}.textContent.trim())) == "December 2026" && active == "button calendar-day Thursday, December 3, 2026"
end
press "Escape"
wait 0.4

# Site visit has the same days taken and the default, a range that may
# hold none of them: a pick that would run across a taken day starts a new
# range at the picked day, and the fields wait for its end.
site = %(#{picker.("visit")} [data-slot="popover-trigger"])
click site
wait 0.5
expect("Site visit's chevron opens November 2026 with the 9th to the 13th chosen") do
  shown.call(%(#{title}.textContent.trim())) == "November 2026" && read.("visit")["range"] == %w[2026-11-09 2026-11-13]
end
click '[data-slot="calendar-day"][data-date="2026-11-19"]'
wait 0.5
expect("a pick of the 19th, past the taken 14th to 18th, starts a new range there: the fields keep theirs and the calendar stays open") do
  read.("visit").values_at("held", "range", "open") == [ %w[2026-11-09 2026-11-13], [ "2026-11-19", "" ], true ]
end
click '[data-slot="calendar-day"][data-date="2026-11-20"]'
wait 0.5
expect("a pick of the 20th ends it: the fields hold the 19th to the 20th and the calendar closes") do
  read.("visit").values_at("held", "range", "open") == [ %w[2026-11-19 2026-11-20] ] * 2 + [ false ]
end

# granularity: :minute adds the original's time segments to both ends: each
# field edits a day and a time, and a range picked in the calendar keeps
# the times.
booking = picker.("booking")
segments = ->(edge) { js(%(Array.from(document.querySelectorAll(#{"#{booking} [data-slot=\"date-time-field\"]:has(input[name=\"booking[#{edge}]\"]) [data-slot=\"date-field-segment\"]".to_json})).map((segment) => `${segment.dataset.type}=${segment.textContent}`).join(" "))) }
expect("Booking's start shows its day and time, to the minute") { segments.call("start") == "month=11 day=3 year=2026 hour=8 minute=45 dayPeriod=AM" }
expect("and so does its end") { segments.call("end") == "month=11 day=14 year=2026 hour=8 minute=45 dayPeriod=AM" }
trigger = %(#{booking} [data-slot="popover-trigger"])
click trigger
wait 0.5
panel = "##{attr(trigger, "aria-controls")}"
expect("its chevron opens November 2026 with the 3rd to the 14th chosen") do
  js(%(((root) => [root.querySelector('[data-slot="calendar-caption"]').textContent.trim(), document.getElementById(root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby")).textContent.trim()])(document.querySelector(#{panel.to_json})))) ==
    [ "November 2026", "Selected range: Tuesday, November 3, 2026 to Saturday, November 14, 2026" ]
end
# A day before the range's start moves the start there, a day after its
# end moves the end; each pick closes the calendar.
click %(#{panel} [data-slot="calendar-day"][data-date="2026-11-01"])
wait 0.5
expect("picking the 1st moves the start there and keeps its 8:45") do
  [ value(%(#{booking} input[name="booking[start]"])), value(%(#{booking} input[name="booking[end]"])) ] == [ "2026-11-01T08:45", "2026-11-14T08:45" ]
end
expect("the start's segments show it") { segments.call("start") == "month=11 day=1 year=2026 hour=8 minute=45 dayPeriod=AM" }
expect("and the calendar closes") { !visible?(panel) }
click trigger
wait 0.5
click %(#{panel} [data-slot="calendar-day"][data-date="2026-11-20"])
wait 0.5
expect("picking the 20th moves the end there and keeps its 8:45") do
  [ value(%(#{booking} input[name="booking[start]"])), value(%(#{booking} input[name="booking[end]"])) ] == [ "2026-11-01T08:45", "2026-11-20T08:45" ]
end
expect("the end's segments show it") { segments.call("end") == "month=11 day=20 year=2026 hour=8 minute=45 dayPeriod=AM" }

# The keyboard, on Stay: the button is the stop after the end date, the
# group draws its focus outline while it has focus, Enter and Space open
# the calendar, and Escape gives the button its focus back.
stay = picker.("stay")
js(%((() => { const segments = document.querySelector(#{stay.to_json}).querySelectorAll('[data-slot="date-field-segment"]'); segments[segments.length - 1].focus(); })()))
press "Tab"
expect("Tab from Stay's end date lands on its button: the group keeps its focus outline and the button draws its own ring") do
  active == "button popover-trigger Calendar Stay" && read.("stay").values_at("ring", "buttonRing") == [ "2px", "2px" ]
end
press "Enter"
wait 0.5
expect("Enter on the button opens the calendar on the field's start edge") { read.("stay")["open"] && at.(read.("stay")["start"], 0) }
press "Escape"
wait 0.4
expect("Escape closes it and gives the button its focus back") do
  !read.("stay")["open"] && active == "button popover-trigger Calendar Stay"
end
press " "
wait 0.5
expect("Space on the button opens it") { read.("stay")["open"] }
press "Escape"
wait 0.4
# Alt with ArrowDown or ArrowUp in the field's row, on a segment of either
# date or on the button, opens the calendar, as the original's group does,
# and changes no segment: Poetry's date field leaves a chord alone, and
# the picker's controller opens on it. The keys are pressed with Alt held.
year = ->(edge) { %(#{stay} [data-slot="date-field"]:has(input[name="stay[#{edge}]"]) [data-slot="date-field-segment"][data-type="year"]) }
kept = -> { text(year.("start")) == "2026" && text(year.("end")) == "2026" && read.("stay")["held"] == %w[2026-11-12 2026-11-19] }
chord = lambda do |key|
  @page.keyboard.hold(:alt) { @page.keyboard.type(key) }
  wait 0.5
end
focus year.("start")
chord.(:down)
expect("Alt with ArrowDown on the start date's year opens the calendar, and both dates are as they were") { read.("stay")["open"] && kept.() }
press "Escape"
wait 0.4
focus year.("end")
chord.(:up)
expect("Alt with ArrowUp on the end date's year opens it too, and changes nothing") { read.("stay")["open"] && kept.() }
press "Escape"
wait 0.4
focus %(#{stay} [data-slot="popover-trigger"])
chord.(:down)
expect("and so does Alt with ArrowDown on the button") { read.("stay")["open"] && kept.() }
press "Escape"
wait 0.4
click %(#{picker.("archived")} [data-slot="popover-trigger"])
expect("the disabled picker's button opens nothing") { !read.("archived")["open"] }

# A parent narrower than the dates: they scroll inside their row, which
# still ends at the button. The field keeps the original's 220px floor.
js(%(document.querySelector(#{stay.to_json}).style.maxWidth = "220px"))
narrow = read.("stay")
js(%(document.querySelector(#{stay.to_json}).style.maxWidth = ""))
expect("in a parent 220px wide the field is 220px, its dates scroll inside their row and the row ends at the button") do
  at.(narrow["width"], 220) && narrow["scrolls"] && at.(narrow["rowToButton"], 0) && at.(narrow["right"], 4) && narrow["size"] == [ 24, 24 ]
end

# Right to left the row turns: the button at the left, 4px in, and the
# panel on the field's start edge, now the right.
js(%(document.querySelector("#demo").setAttribute("dir", "rtl")))
turned = read.("stay")
expect("right to left the button is 4px from the group's left edge and the dates' row starts where it ends") do
  at.(turned["left"], 4) && at.(turned["buttonToRow"], 0) && at.(turned["top"], 4) && turned["size"] == [ 24, 24 ]
end
