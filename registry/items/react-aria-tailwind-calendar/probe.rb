# frozen_string_literal: true

# The original's month: its title a level-two heading, one-letter weekday
# heads named by the full day, only the weeks the month needs, and the
# neighbouring months' days disabled. Next month keeps all of it and names
# the grid and the days after the month it turns to. In the third calendar
# min: and max: fall inside November, so both arrows say disabled, refuse a
# press, and keep the quiet face's empty fill under the pointer.
#
# The fourth calendar shows two months as the original's visibleDuration
# does: side by side and 12px apart at a desktop's width, the previous arrow
# in the first header only and the next in the last, each title centred in
# the room beside its arrow, one tab stop, a chosen day at the seam drawn
# chosen in its own month only, the arrow keys crossing from grid to grid,
# and both months turned by one press. At a phone's width they stack, and
# each title sits over its own grid.
#
# The fifth is invalid through Poetry's Field: the error text beside the
# month, describing the month's grid, and the selected day in the
# destructive colour wherever it is put.
within = ->(nth, code) { js(%(((root) => #{code})(document.querySelectorAll('[data-slot="calendar"]')[#{nth}]))) }
caption = ->(nth) { within.call(nth, %(root.querySelector('[data-slot="calendar-caption"]').textContent.trim())) }
captions = ->(nth) { within.call(nth, %(Array.from(root.querySelectorAll('[data-slot="calendar-caption"]')).map((title) => title.textContent.trim()))) }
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
# A token's computed colour, read off a sample element.
token = lambda do |name|
  js(%((() => { const sample = document.createElement("div"); sample.style.color = "var(#{name})"; document.body.append(sample); const value = getComputedStyle(sample).color; sample.remove(); return value; })()))
end
# A date is one button in each grid that shows it: its own month's, and a
# copy marked data-outside in the neighbour's.
own = ":not([data-outside])"
copy = "[data-outside]"
day = lambda do |nth, date, which|
  within.call(nth, %(((button) => { const style = getComputedStyle(button); return [style.backgroundColor, style.color, button.disabled]; })(root.querySelector('[data-slot="calendar-day"][data-date="#{date}"]#{which}'))))
end
# Each grid of a calendar: its name, where it starts and how wide it is.
grids = lambda do |nth|
  within.call(nth, %(Array.from(root.querySelectorAll('[data-slot="calendar-grid"]')).map((grid) => { const box = grid.getBoundingClientRect(); return [grid.getAttribute("aria-label"), Math.round(box.left), Math.round(box.top), Math.round(box.width)]; })))
end
# Each header of a calendar: its height, and for each part its name and how
# far it sits from the header's two ends.
headers = lambda do |nth|
  within.call(nth, %(Array.from(root.querySelectorAll('[data-slot="calendar-nav"]')).map((nav) => { const outer = nav.getBoundingClientRect(); return [Math.round(outer.height), Array.from(nav.children).map((part) => { const box = part.getBoundingClientRect(); return [part.getAttribute("aria-label") || part.dataset.slot, Math.round(box.left - outer.left), Math.round(outer.right - box.right)]; })]; })))
end
window = lambda do |wide|
  @page.command("Emulation.setDeviceMetricsOverride", width: wide, height: 900, deviceScaleFactor: 1, mobile: wide < 600)
  sleep 0.3
end

expect("each month title is a level-two heading") do
  js(%(Array.from(document.querySelectorAll('[data-slot="calendar-caption"]')).map((title) => title.tagName))) == %w[H2] * 6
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
hover '[data-slot="calendar-day"][data-date="2026-11-20"]', nth: 2
expect("a day in range takes the hover fill") { day.call(2, "2026-11-20", own)[0] != "rgba(0, 0, 0, 0)" }
hover '[data-slot="calendar-day"][data-date="2026-11-03"]', nth: 2
expect("a disabled day under the pointer takes none") { day.call(2, "2026-11-03", own)[0] == "rgba(0, 0, 0, 0)" }

# Two months.
window.call(1280)
expect("two grids, November and December 2026, side by side and 12px apart, each the single calendar's width") do
  first, second = grids.call(3)
  [ first[0], second[0] ] == [ "November 2026", "December 2026" ] && first[2] == second[2] &&
    second[1] == first[1] + first[3] + 12 && [ first[3], second[3] ] == [ 252, 252 ]
end
expect("the previous arrow in the first header only, the next in the last only, each title centred beside its one arrow") do
  headers.call(3) == [ [ 32, [ [ "Previous month", 0, 220 ], [ "calendar-caption", 40, 8 ] ] ],
                       [ 32, [ [ "calendar-caption", 8, 40 ], [ "Next month", 220, 0 ] ] ] ]
end
expect("a single calendar's header is the same height, its title between the two arrows") do
  headers.call(0) == [ [ 32, [ [ "Previous month", 0, 220 ], [ "calendar-caption", 40, 40 ], [ "Next month", 220, 0 ] ] ] ]
end
expect("one day in the two months takes Tab") { within.call(3, %(root.querySelectorAll('[data-slot="calendar-day"][tabindex="0"]').length)) == 1 }
expect("November 30, chosen, wears the primary fill in November's grid") do
  day.call(3, "2026-11-30", own) == [ token.call("--primary"), token.call("--primary-foreground"), false ]
end
expect("and its copy in December's grid is a disabled day: no fill, and paler than a day of the month") do
  fill, ink, disabled = day.call(3, "2026-11-30", copy)
  fill == "rgba(0, 0, 0, 0)" && disabled && ink != day.call(3, "2026-12-01", own)[1] && ink != token.call("--primary-foreground")
end
focus %([data-slot="calendar"] [data-slot="calendar-day"][data-date="2026-11-30"]#{own}), nth: 3
press "ArrowRight"
expect("ArrowRight from November 30 lands on December 1 in December's grid, and no month turns") do
  active == "button calendar-day Tuesday, December 1, 2026" &&
    js(%(document.activeElement.closest('[data-slot="calendar-grid"]').getAttribute("aria-label"))) == "December 2026" &&
    !js(%(document.activeElement.hasAttribute("data-outside"))) && captions.call(3) == [ "November 2026", "December 2026" ]
end
click following, nth: 3
expect("the next arrow turns both months: January and February 2027") do
  captions.call(3) == [ "January 2027", "February 2027" ] && grids.call(3).map(&:first) == [ "January 2027", "February 2027" ]
end
click previous, nth: 3
expect("and the previous arrow turns both back") { captions.call(3) == [ "November 2026", "December 2026" ] }

# Invalid.
error = '[data-slot="field-error"]'
selected = ->(nth) { within.call(nth, %(getComputedStyle(root.querySelector('[data-slot="calendar-day"][data-selected]#{own}')).backgroundColor)) }
expect("the invalid calendar shows its error text, small, regular and in the destructive colour") do
  text(error) == "Selected date unavailable." &&
    js(%((({ color, fontSize, fontWeight }) => [color, fontSize, fontWeight])(getComputedStyle(document.querySelector('#{error}'))))) ==
      [ token.call("--destructive"), "14px", "400" ]
end
expect("the error describes the month's grid, which a screen reader lands on, and the calendar's root, which has no role, carries no description") do
  attr(error, "id") == "react-aria-tailwind-calendar-invalid-error" &&
    within.call(4, %([root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby"), root.getAttribute("aria-describedby")])) ==
      [ "react-aria-tailwind-calendar-invalid-error", nil ]
end
expect("a calendar in no field describes its grid by nothing") { within.call(0, %(root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby"))).nil? }
beside = lambda do
  js(%(((month, words) => [Math.round(words.left - month.right), Math.round(words.top - month.top)])(document.querySelectorAll('[data-slot="calendar"]')[4].getBoundingClientRect(), document.querySelector('#{error}').getBoundingClientRect())))
end
expect("beside its month, 12px away and level with its top") { beside.call == [ 12, 0 ] }
expect("its selected day wears the destructive fill, the valid calendars' the primary") do
  selected.call(4) == token.call("--destructive") && selected.call(3) == token.call("--primary") && token.call("--destructive") != token.call("--primary")
end
click '[data-slot="calendar-day"][data-date="2026-11-20"]', nth: 4
expect("a day picked in the invalid calendar takes the destructive fill, and the 14th gives it up") do
  within.call(4, %(root.querySelector('[data-slot="calendar-day"][data-selected]').dataset.date)) == "2026-11-20" &&
    selected.call(4) == token.call("--destructive") && day.call(4, "2026-11-14", own)[0] == "rgba(0, 0, 0, 0)"
end

# A phone's width.
window.call(390)
expect("at a phone's width the two months stack, each still the single calendar's width") do
  first, second = grids.call(3)
  second[1] == first[1] && second[2] > first[2] + 200 && [ first[3], second[3] ] == [ 252, 252 ]
end
expect("stacked, each header keeps the room of the arrow it lacks, so each title sits over its grid") do
  headers.call(3) == [ [ 32, [ [ "Previous month", 0, 220 ], [ "calendar-caption", 44, 44 ] ] ],
                       [ 32, [ [ "calendar-caption", 44, 44 ], [ "Next month", 220, 0 ] ] ] ]
end
expect("and the error text goes under its month") do
  gap, drop = beside.call
  gap < 0 && drop > 200
end
window.call(1280)

# Right to left.
arrows = lambda do
  within.call(0, %(((first, last) => [first.getAttribute("aria-label"), first.getBoundingClientRect().left > last.getBoundingClientRect().left, getComputedStyle(first.querySelector("svg")).scale, getComputedStyle(last.querySelector("svg")).scale])(...root.querySelectorAll('[data-slot="calendar-nav"] > [data-slot="button"]'))))
end
expect("left to right the previous arrow is at the left, its chevron as drawn") { arrows.call == [ "Previous month", false, "none", "none" ] }
js(%(document.querySelector(".react-aria-tailwind-calendar").setAttribute("dir", "rtl")))
expect("right to left it is at the right, and both chevrons are mirrored") { arrows.call == [ "Previous month", true, "-1 1", "-1 1" ] }
js(%(document.querySelector(".react-aria-tailwind-calendar").removeAttribute("dir")))

click following
expect("next month shows December 2026") { caption.call(0) == "December 2026" }
expect("in five weeks, November 29 and 30 and January 1 and 2 disabled") { weeks.call(0) == 5 && outside.call(0) == [ true ] * 4 }
expect("the grid and the days are named after December") do
  attr('[data-slot="calendar-grid"]', "aria-label") == "December 2026" &&
    attr('[data-slot="calendar-day"][data-date="2026-12-16"]', "aria-label") == "Wednesday, December 16, 2026"
end
click following
expect("January 2027 needs six weeks, and shows them") { caption.call(0) == "January 2027" && weeks.call(0) == 6 }
