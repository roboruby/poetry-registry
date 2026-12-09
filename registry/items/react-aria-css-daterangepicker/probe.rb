# frozen_string_literal: true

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
    "Selected range: Thursday, November 5, 2026 to Wednesday, November 18, 2026"
end
focus '[data-slot="calendar-day"][data-date="2026-11-26"]'
press "ArrowDown"
expect("ArrowDown from November 26 turns to December and lands on the 3rd") do
  shown.call(%(#{title}.textContent.trim())) == "December 2026" && active == "button calendar-day Thursday, December 3, 2026"
end
press "Escape"
wait 0.4

# granularity: :minute adds the original's time segments to both ends: each
# field edits a day and a time, and a range picked in the calendar keeps
# the times.
booking = %([data-slot="react-aria-css-daterangepicker"]:has(input[name="booking[start]"]))
read = ->(edge) { js(%(Array.from(document.querySelectorAll(#{"#{booking} [data-slot=\"date-time-field\"]:has(input[name=\"booking[#{edge}]\"]) [data-slot=\"date-field-segment\"]".to_json})).map((segment) => `${segment.dataset.type}=${segment.textContent}`).join(" "))) }
expect("Booking's start shows its day and time, to the minute") { read.call("start") == "month=11 day=3 year=2026 hour=8 minute=45 dayPeriod=AM" }
expect("and so does its end") { read.call("end") == "month=11 day=14 year=2026 hour=8 minute=45 dayPeriod=AM" }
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
expect("the start's segments show it") { read.call("start") == "month=11 day=1 year=2026 hour=8 minute=45 dayPeriod=AM" }
expect("and the calendar closes") { !visible?(panel) }
click trigger
wait 0.5
click %(#{panel} [data-slot="calendar-day"][data-date="2026-11-20"])
wait 0.5
expect("picking the 20th moves the end there and keeps its 8:45") do
  [ value(%(#{booking} input[name="booking[start]"])), value(%(#{booking} input[name="booking[end]"])) ] == [ "2026-11-01T08:45", "2026-11-20T08:45" ]
end
expect("the end's segments show it") { read.call("end") == "month=11 day=20 year=2026 hour=8 minute=45 dayPeriod=AM" }
