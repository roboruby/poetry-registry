# frozen_string_literal: true

# The original's range calendar: its title a level-two heading, one-letter
# weekday heads, only the weeks the month needs, the neighbouring months'
# days disabled, and the chosen range described to a screen reader. In the
# second calendar min: and max: fall inside November, so both arrows say
# disabled, refuse a press, and keep the quiet face's empty fill under the
# pointer.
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
  js(%(Array.from(document.querySelectorAll('[data-slot="calendar-caption"]')).map((title) => title.tagName))) == %w[H2 H2]
end
expect("the weekday heads are one letter") { within.call(0, weekdays) == "S M T W T F S" }
expect("November shows the five weeks it needs, December 1 to 5 disabled") do
  [ 0, 1 ].all? { weeks.call(_1) == 5 && outside.call(_1) == [ true ] * 5 }
end
expect("each range is described") do
  within.call(0, described) == "Selected range: Thursday, November 5, 2026 to Wednesday, November 18, 2026" &&
    within.call(1, described) == "Selected range: Tuesday, November 10, 2026 to Thursday, November 12, 2026"
end
expect("the bounded calendar's arrows both say disabled, the free one's do not") do
  attr(previous, "aria-disabled", nth: 1) == "true" && attr(following, "aria-disabled", nth: 1) == "true" &&
    attr(previous, "aria-disabled").nil? && attr(following, "aria-disabled").nil?
end
click previous, nth: 1
expect("a press on the bounded calendar's previous arrow leaves November") { caption.call(1) == "November 2026" }
expect("the arrow under the pointer keeps no fill and is not dimmed: its grey is the text's") { face.call(1) == [ "rgba(0, 0, 0, 0)", "1" ] }
