# frozen_string_literal: true

# The calendar the chevron opens is the original's: its title a level-two
# heading, one-letter weekday heads, only the weeks the month needs, and
# the neighbouring months' days disabled. An arrow onto one of those days
# turns to its month, where it is live, as the original's does.
calendar = %(Array.from(document.querySelectorAll('[data-slot="calendar"]')).find((root) => root.getBoundingClientRect().height > 0))
shown = ->(code) { js(%(((root) => #{code})(#{calendar}))) }
title = %(root.querySelector('[data-slot="calendar-caption"]'))

click '[data-slot="popover-trigger"]'
wait 0.5
expect("the first chevron opens November 2026 under a level-two heading") do
  shown.call(%([#{title}.tagName, #{title}.textContent.trim()])) == [ "H2", "November 2026" ]
end
expect("its weekday heads are one letter") do
  shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-weekday"]')).map((day) => day.textContent.trim()).join(" "))) == "S M T W T F S"
end
expect("it shows the five weeks November needs, December 1 to 5 disabled") do
  shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-week"]')).filter((week) => week.getBoundingClientRect().height > 0).length)) == 5 &&
    shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-day"][data-outside]')).filter((day) => day.getBoundingClientRect().height > 0).map((day) => day.disabled))) == [ true ] * 5
end
focus '[data-slot="calendar-day"][data-date="2026-11-26"]'
press "ArrowDown"
expect("ArrowDown from November 26 turns to December and lands on the 3rd") do
  shown.call(%(#{title}.textContent.trim())) == "December 2026" && active == "button calendar-day Thursday, December 3, 2026"
end
press "Escape"
wait 0.4

# granularity: :minute adds the original's time segments: the field edits
# the day and the time, and a day picked in the calendar keeps the time.
timed = %([data-slot="react-aria-css-datepicker"]:has(input[name="event[starts_at]"]))
segments = js(%(Array.from(document.querySelectorAll(#{"#{timed} [data-slot=\"date-field-segment\"]".to_json})).map((segment) => `${segment.dataset.type}=${segment.textContent}`).join(" ")))
expect("the timed picker shows the day and the time, to the minute") do
  segments == "month=11 day=12 year=2026 hour=8 minute=45 dayPeriod=AM"
end
click %(#{timed} [data-slot="popover-trigger"])
wait 0.5
expect("its chevron opens November 2026 with the 12th selected") do
  shown.call(%([#{title}.textContent.trim(), root.querySelector('[data-slot="calendar-day"][aria-selected="true"], [data-slot="calendar-day"][data-selected]')?.dataset.date])) == [ "November 2026", "2026-11-12" ]
end
click '[data-slot="calendar-day"][data-date="2026-11-20"]'
wait 0.5
expect("picking the 20th keeps 8:45") { value(%(#{timed} input[name="event[starts_at]"])) == "2026-11-20T08:45" }
expect("and the segments show it") do
  js(%(Array.from(document.querySelectorAll(#{"#{timed} [data-slot=\"date-field-segment\"]".to_json})).map((segment) => segment.textContent).join(" "))) == "11 20 2026 8 45 AM"
end
expect("and the calendar closes") { count('[data-slot="calendar"]') == 0 }
