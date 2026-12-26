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

# What the new sections read. A date at the seam of two months is two
# buttons, so a day is always found as its own month's or as the copy; the
# band is drawn on a day's cell, the round ends on its button.
column = ->(key) { "#react-aria-css-rangecalendar-demo-#{key}" }
day = ->(key, iso) { %(#{column.call(key)} [data-slot="calendar-day"][data-date="#{iso}"]:not([data-outside])) }
copy = ->(key, iso) { %(#{column.call(key)} [data-slot="calendar-day"][data-date="#{iso}"][data-outside]) }
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json}))) }
cell = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json}).parentElement).getPropertyValue(#{property.to_json}))) }
token = lambda do |name|
  js(%((() => { const swatch = document.createElement("span"); swatch.style.color = "var(--#{name})"; document.body.append(swatch); const colour = getComputedStyle(swatch).color; swatch.remove(); return colour; })()))
end
# The grid's description of its range: the first id it is described by (the
# field's error, where there is one, comes after it).
range = lambda do |key|
  js(%(((calendar) => document.getElementById(calendar.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby").split(" ")[0]).textContent.trim())(document.querySelector('#{column.call(key)} [data-slot="calendar"]'))))
end
titles = ->(key) { js(%(Array.from(document.querySelectorAll('#{column.call(key)} [data-slot="calendar-caption"]')).map((title) => title.textContent.trim()))) }
months = lambda do
  js(<<~JS.tr("\n", " "))
    Array.from(document.querySelectorAll('#{column.call("months")} [data-slot="calendar-month"]')).map((month) => {
      const at = month.getBoundingClientRect();
      return { left: Math.round(at.left), right: Math.round(at.right), top: Math.round(at.top), bottom: Math.round(at.bottom), width: Math.round(at.width),
               arrows: Array.from(month.querySelectorAll('[data-slot="calendar-nav"] button')).map((button) => button.getAttribute("aria-label")) };
    })
  JS
end
window = ->(wide) { @page.command("Emulation.setDeviceMetricsOverride", width: wide, height: Pilot::WINDOW[1], deviceScaleFactor: 1, mobile: false) && wait(0.4) }
clear = "rgba(0, 0, 0, 0)"
# The band's colour, read from the first calendar's range.
band = cell.call(day.call("week", "2026-11-10"), "background-color")

expect("the month title is a level-two heading") { js(%(#{root}.querySelector('[data-slot="calendar-caption"]').tagName)) == "H2" }
expect("the weekday heads are one letter") { weekdays.call == "S M T W T F S" }
expect("November shows the five weeks it needs, December 1 to 5 disabled") { weeks.call == 5 && outside.call == [ true ] * 5 }
expect("the range is described") do
  described.call == "Selected range: Thursday, November 5, 2026 to Wednesday, November 18, 2026"
end
expect("the band is drawn, and it is not the page's colour") { band != clear && band != token.call("background") }
# The band's hairline takes a whole pixel on this 1x screen; the margins
# beside it give the pixel back.
expect("at rest no calendar scrolls, and every week is 2.25rem tall, in the band or out of it") do
  js(%(Array.from(document.querySelectorAll('[data-slot="calendar"]')).every((calendar) => calendar.scrollWidth === calendar.clientWidth && calendar.scrollHeight === calendar.clientHeight))) &&
    js(%(Array.from(document.querySelectorAll('[data-slot="calendar-week"]')).map((week) => week.getBoundingClientRect().height).filter((height) => height > 0).every((height) => height === 36)))
end

# Several months: a row at the pilot's width, and a range that runs from one
# month into the next, drawn in each month's own days.
expect("two months sit side by side, each seven 2.25rem columns wide, 0.75rem apart") do
  first, second = months.call
  first["top"] == second["top"] && first["width"] == 252 && second["width"] == 252 && second["left"] - first["right"] == 12
end
expect("the previous arrow sits in the first month's header only and the next arrow in the last's") do
  months.call.map { _1["arrows"] } == [ [ "Previous month" ], [ "Next month" ] ]
end
expect("the range runs from November 24 into December, to the 8th") do
  range.call("months") == "Selected range: Tuesday, November 24, 2026 to Tuesday, December 8, 2026"
end
expect("in November's grid the band runs through the month's own days and stops at the 30th with a round cap") do
  %w[2026-11-24 2026-11-28 2026-11-29 2026-11-30].all? { cell.call(day.call("months", _1), "background-color") == band } &&
    cell.call(day.call("months", "2026-11-30"), "border-start-end-radius") != "0px" &&
    %w[2026-12-01 2026-12-05].all? { cell.call(copy.call("months", _1), "background-color") == clear }
end
expect("in December's grid it starts again at the 1st with a round cap and ends at the filled 8th") do
  cell.call(day.call("months", "2026-12-01"), "background-color") == band && cell.call(day.call("months", "2026-12-01"), "border-start-start-radius") != "0px" &&
    style.call(day.call("months", "2026-12-08"), "background-color") == token.call("primary") &&
    %w[2026-11-29 2026-11-30].all? { cell.call(copy.call("months", _1), "background-color") == clear }
end
expect("the two months share one tab stop") { count(%(#{column.call("months")} [data-slot="calendar-day"][tabindex="0"])) == 1 }
focus day.call("months", "2026-11-30")
press "ArrowRight"
expect("ArrowRight from November 30 lands on December 1 in December's own grid") do
  active == "button calendar-day Tuesday, December 1, 2026" && js(%(!document.activeElement.hasAttribute("data-outside")))
end
click %(#{column.call("months")} [aria-label="Next month"])
expect("the next arrow turns both months, as the original's does") { titles.call("months") == [ "January 2027", "February 2027" ] }
click %(#{column.call("months")} [aria-label="Previous month"])
expect("and the previous arrow turns both back") { titles.call("months") == [ "November 2026", "December 2026" ] }
# What this item adds: in a box too narrow for the row, the calendar scrolls
# inside itself, as the original's range calendar does.
js(%(document.querySelector(#{column.call("months").to_json}).style.width = "300px"))
expect("in a 300px box the row of months scrolls inside the calendar and the page stays its width") do
  js(%(((calendar) => [Math.round(calendar.getBoundingClientRect().width), calendar.scrollWidth, getComputedStyle(calendar).overflowX])(document.querySelector('#{column.call("months")} [data-slot="calendar"]')))) == [ 300, 404, "auto" ] &&
    js(%(document.documentElement.scrollWidth <= window.innerWidth))
end
js(%(document.querySelector(#{column.call("months").to_json}).style.width = ""))
window.call(390)
expect("on a narrow screen the months stack") do
  first, second = months.call
  second["top"] - first["bottom"] == 12 && first["left"] == second["left"] && first["width"] == 252
end
window.call(Pilot::WINDOW[0])

# The original's trip calendar: unavailable days and, through Poetry's Field,
# the error line. The original draws no red on a range, and neither does this.
error = %(#{column.call("stay")} [data-slot="field-error"])
taken = day.call("stay", "2026-11-05")
expect("the field around the calendar is invalid and shows its error under the month in the original's small destructive type") do
  attr(%(#{column.call("stay")} [data-slot="field"]), "data-invalid") == "true" && text(error) == "Maximum stay duration is 1 week" &&
    style.call(error, "font-size") == "12px" && style.call(error, "color") == token.call("destructive") &&
    js(%(Math.round(document.querySelector(#{error.to_json}).getBoundingClientRect().top - document.querySelector('#{column.call("stay")} [data-slot="calendar"]').getBoundingClientRect().bottom))) == 8
end
expect("the grid is described by its range and then by the error, and the calendar's root, which has no role, carries no description") do
  described_by = attr(%(#{column.call("stay")} [data-slot="calendar-grid"]), "aria-describedby").to_s.split
  described_by.size == 2 && described_by.last == "react-aria-css-rangecalendar-invalid-error" && attr(error, "id") == described_by.last &&
    range.call("stay") == "Selected range: Monday, November 9, 2026 to Tuesday, November 17, 2026" &&
    attr(%(#{column.call("stay")} [data-slot="calendar"]), "aria-describedby").nil?
end
expect("nothing on the range turns red: its ends keep the primary fill and the band its colour") do
  %w[2026-11-09 2026-11-17].all? { style.call(day.call("stay", _1), "background-color") == token.call("primary") } &&
    cell.call(day.call("stay", "2026-11-12"), "background-color") == band
end
expect("an unavailable day says aria-disabled, is not disabled, and keeps its number's colour under a destructive line") do
  attr(taken, "aria-disabled") == "true" && js(%(!document.querySelector(#{taken.to_json}).disabled)) &&
    style.call(taken, "color") == token.call("foreground") && style.call(taken, "text-decoration-line") == "line-through" &&
    style.call(taken, "text-decoration-color") == token.call("destructive") && style.call(taken, "opacity") == "1"
end
expect("a day before today is disabled instead: pale, and not struck") do
  before = day.call("stay", "2026-11-01")
  js(%(document.querySelector(#{before.to_json}).disabled)) && style.call(before, "opacity") == "0.5" && style.call(before, "text-decoration-line") == "none"
end
click taken
expect("a click on an unavailable day is refused: the range stands") do
  range.call("stay") == "Selected range: Monday, November 9, 2026 to Tuesday, November 17, 2026"
end
focus day.call("stay", "2026-11-09")
press "ArrowLeft"
expect("ArrowLeft from the range's start lands on the unavailable 8th, which wears the focus ring") do
  active == "button calendar-day Sunday, November 8, 2026" && js(%(getComputedStyle(document.activeElement).outlineStyle)) == "solid"
end
press "Enter"
expect("and Enter on it is refused") { range.call("stay") == "Selected range: Monday, November 9, 2026 to Tuesday, November 17, 2026" }
click day.call("stay", "2026-11-23")
wait 0.4 # a day's colour eases over 200ms
expect("a pick past the taken 18th to 20th starts a new range at the picked day, filled with the primary though the field is invalid") do
  js(%(Array.from(document.querySelectorAll('#{column.call("stay")} [data-slot="calendar-day"]:not([data-outside])')).filter((button) => ["data-selected", "data-range-start", "data-range-end"].some((mark) => button.hasAttribute(mark))).map((button) => button.dataset.date))) == [ "2026-11-23" ] &&
    style.call(day.call("stay", "2026-11-23"), "background-color") == token.call("primary")
end
click day.call("stay", "2026-11-25")
expect("and a second pick ends it") { range.call("stay") == "Selected range: Monday, November 23, 2026 to Wednesday, November 25, 2026" }

# contiguous: false, the original's allowsNonContiguousRanges: the range runs
# across unavailable days and the band leaves them out.
expect("the range runs from Thursday the 12th across the weekend to Tuesday the 17th") do
  range.call("across") == "Selected range: Thursday, November 12, 2026 to Tuesday, November 17, 2026"
end
expect("the band leaves the unavailable weekend out, with a round cap before it and after it") do
  %w[2026-11-14 2026-11-15].all? { !attr(day.call("across", _1), "data-range-middle").nil? && cell.call(day.call("across", _1), "background-color") == clear } &&
    cell.call(day.call("across", "2026-11-13"), "background-color") == band && cell.call(day.call("across", "2026-11-13"), "border-start-end-radius") != "0px" &&
    cell.call(day.call("across", "2026-11-16"), "background-color") == band && cell.call(day.call("across", "2026-11-16"), "border-start-start-radius") != "0px"
end
expect("a weekend day inside the range is still drawn unavailable") do
  style.call(day.call("across", "2026-11-14"), "text-decoration-line") == "line-through" && style.call(day.call("across", "2026-11-14"), "text-decoration-color") == token.call("destructive") &&
    style.call(day.call("across", "2026-11-14"), "background-color") == clear
end
click day.call("across", "2026-11-24")
wait 0.4
expect("a pick a week on moves the end across the next weekend too") do
  range.call("across") == "Selected range: Thursday, November 12, 2026 to Tuesday, November 24, 2026" &&
    cell.call(day.call("across", "2026-11-21"), "background-color") == clear && cell.call(day.call("across", "2026-11-20"), "border-start-end-radius") != "0px" &&
    cell.call(day.call("across", "2026-11-23"), "border-start-start-radius") != "0px"
end

click '[aria-label="Next month"]'
expect("December shows five weeks, November 29 and 30 and January 1 and 2 disabled") do
  text('[data-slot="calendar-caption"]') == "December 2026" && weeks.call == 5 && outside.call == [ true ] * 4
end
