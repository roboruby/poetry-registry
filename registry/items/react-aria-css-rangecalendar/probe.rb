# frozen_string_literal: true

# The original's range calendar: its title a level-two heading, one-letter
# weekday heads, only the weeks the month needs, the neighbouring months'
# days disabled, and the chosen range described to a screen reader. Next
# month keeps the weeks to the month it turns to.
root = %(document.querySelector('[data-slot="calendar"]'))
weeks = -> { js(%(Array.from(#{root}.querySelectorAll('[data-slot="calendar-week"]')).filter((week) => week.getBoundingClientRect().height > 0).length)) }
outside = -> { js(%(Array.from(#{root}.querySelectorAll('[data-slot="calendar-day"][data-outside]')).filter((day) => day.getBoundingClientRect().height > 0).map((day) => day.disabled))) }
weekdays = -> { js(%(Array.from(#{root}.querySelectorAll('[data-slot="calendar-weekday"]')).map((day) => day.textContent.trim()).join(" "))) }
described = -> { js(%(document.getElementById(#{root}.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby")).textContent.trim())) }

expect("the month title is a level-two heading") { js(%(#{root}.querySelector('[data-slot="calendar-caption"]').tagName)) == "H2" }
expect("the weekday heads are one letter") { weekdays.call == "S M T W T F S" }
expect("November shows the five weeks it needs, December 1 to 5 disabled") { weeks.call == 5 && outside.call == [ true ] * 5 }
expect("the range is described") do
  described.call == "Selected range: Thursday, November 5, 2026 to Wednesday, November 18, 2026"
end
click '[aria-label="Next month"]'
expect("December shows five weeks, November 29 and 30 and January 1 and 2 disabled") do
  text('[data-slot="calendar-caption"]') == "December 2026" && weeks.call == 5 && outside.call == [ true ] * 4
end
