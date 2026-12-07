# frozen_string_literal: true

# The original's month: its title a level-two heading, one-letter weekday
# heads named by the full day, only the weeks the month needs, and the
# neighbouring months' days disabled. Next month keeps all of it and names
# the grid and the days after the month it turns to. In the third calendar
# min: and max: fall inside November, so both arrows say disabled, refuse a
# press, and keep the quiet face's empty fill under the pointer.
within = ->(nth, code) { js(%(((root) => #{code})(document.querySelectorAll('[data-slot="calendar"]')[#{nth}]))) }
caption = ->(nth) { within.call(nth, %(root.querySelector('[data-slot="calendar-caption"]').textContent.trim())) }
weeks = lambda do |nth|
  within.call(nth, %(Array.from(root.querySelectorAll('[data-slot="calendar-week"]')).filter((week) => week.getBoundingClientRect().height > 0).length))
end
outside = lambda do |nth|
  within.call(nth, %(Array.from(root.querySelectorAll('[data-slot="calendar-day"][data-outside]')).filter((day) => day.getBoundingClientRect().height > 0).map((day) => day.disabled)))
end
weekdays = %(Array.from(root.querySelectorAll('[data-slot="calendar-weekday"]')).map((day) => day.textContent.trim()).join(" "))
described = %(document.getElementById(root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby")).textContent.trim())
previous = '[aria-label="Previous month"]'
following = '[aria-label="Next month"]'
face = ->(nth) { js(%((({ backgroundColor, opacity }) => [backgroundColor, opacity])(getComputedStyle(document.querySelectorAll('#{previous}')[#{nth}])))) }

expect("each month title is a level-two heading") do
  js(%(Array.from(document.querySelectorAll('[data-slot="calendar-caption"]')).map((title) => title.tagName))) == %w[H2 H2 H2]
end
expect("the weekday heads are one letter, each named by its full day") do
  within.call(0, weekdays) == "S M T W T F S" && attr('[data-slot="calendar-weekday"]', "aria-label") == "Sunday"
end
expect("November shows the five weeks it needs in every calendar") { [ 0, 1, 2 ].all? { weeks.call(_1) == 5 } }
expect("December 1 to 5 close the last week, disabled") { [ 0, 1, 2 ].all? { outside.call(_1) == [ true ] * 5 } }
expect("the range is described") do
  within.call(1, described) == "Selected range: Tuesday, November 10, 2026 to Tuesday, November 17, 2026"
end
expect("the bounded calendar's arrows both say disabled") do
  attr(previous, "aria-disabled", nth: 2) == "true" && attr(following, "aria-disabled", nth: 2) == "true"
end
expect("the free calendars' arrows do not") { attr(previous, "aria-disabled").nil? && attr(following, "aria-disabled").nil? }
click previous, nth: 2
expect("a press on the bounded calendar's previous arrow leaves November") { caption.call(2) == "November 2026" }
expect("the arrow under the pointer keeps no fill and is not dimmed: its grey is the text's") { face.call(2) == [ "rgba(0, 0, 0, 0)", "1" ] }
# A day before min: is disabled and, as React Aria sets no hover state on a
# disabled cell, takes no fill under the pointer; a day in range does.
fill = ->(date) { js(%(getComputedStyle(document.querySelectorAll('[data-slot="calendar-day"][data-date="#{date}"]')[2]).backgroundColor)) }
hover '[data-slot="calendar-day"][data-date="2026-11-20"]', nth: 2
expect("a day in range takes the hover fill") { fill.call("2026-11-20") != "rgba(0, 0, 0, 0)" }
hover '[data-slot="calendar-day"][data-date="2026-11-03"]', nth: 2
expect("a disabled day under the pointer takes none") { fill.call("2026-11-03") == "rgba(0, 0, 0, 0)" }
click following
expect("next month shows December 2026") { caption.call(0) == "December 2026" }
expect("in five weeks, November 29 and 30 and January 1 and 2 disabled") { weeks.call(0) == 5 && outside.call(0) == [ true ] * 4 }
expect("the grid and the days are named after December") do
  attr('[data-slot="calendar-grid"]', "aria-label") == "December 2026" &&
    attr('[data-slot="calendar-day"][data-date="2026-12-16"]', "aria-label") == "Wednesday, December 16, 2026"
end
click following
expect("January 2027 needs six weeks, and shows them") { caption.call(0) == "January 2027" && weeks.call(0) == 6 }
