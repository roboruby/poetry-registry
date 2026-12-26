# frozen_string_literal: true

# The original's range calendar: its title a level-two heading, one-letter
# weekday heads, only the weeks the month needs, the neighbouring months'
# days disabled, and the chosen range described to a screen reader. In the
# second calendar min: and max: fall inside November, so both arrows say
# disabled, refuse a press, and keep the quiet face's empty fill under the
# pointer.
#
# The third shows two months with a range that starts in November and ends
# in December: side by side at a desktop's width, the band drawn once in
# each month and stopping square at the month's edge mid-week, the other
# month's days pale in each grid, the arrow keys crossing the seam, and a
# pick in the second month moving the range's end. At a phone's width the
# months stack.
#
# The fourth is invalid through Poetry's Field: the error text beside the
# month, describing the month's grid after the chosen range, the band a
# destructive tint and the caps the destructive colour.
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
# What a declaration computes to, read off a sample element: a token's
# colour, a mix of two, a gradient.
computed = lambda do |property, value|
  js(%((() => { const sample = document.createElement("div"); sample.style[#{property.to_json}] = #{value.to_json}; document.body.append(sample); const answer = getComputedStyle(sample)[#{property.to_json}]; sample.remove(); return answer; })()))
end
band = ->(tone, share) { computed.call("backgroundColor", "color-mix(in oklab, var(#{tone}) #{share}%, var(--background))") }
cap = ->(tone) { computed.call("backgroundImage", "radial-gradient(circle closest-side, var(#{tone}) calc(100% - 1px), transparent 100%)") }
clear = "rgba(0, 0, 0, 0)"
# A date is one button in each grid that shows it: its own month's, and a
# copy marked data-outside in the neighbour's.
own = ":not([data-outside])"
copy = "[data-outside]"
day = lambda do |nth, date, which|
  within.call(nth, %(((button) => { const style = getComputedStyle(button); return { fill: style.backgroundColor, cap: style.backgroundImage, left: style.borderTopLeftRadius, right: style.borderTopRightRadius, disabled: button.disabled, marks: ["data-range-start", "data-range-middle", "data-range-end"].filter((mark) => button.hasAttribute(mark)).join(" ") }; })(root.querySelector('[data-slot="calendar-day"][data-date="#{date}"]#{which}'))))
end
grids = lambda do |nth|
  within.call(nth, %(Array.from(root.querySelectorAll('[data-slot="calendar-grid"]')).map((grid) => { const box = grid.getBoundingClientRect(); return [grid.getAttribute("aria-label"), Math.round(box.left), Math.round(box.top), Math.round(box.width)]; })))
end
window = lambda do |wide|
  @page.command("Emulation.setDeviceMetricsOverride", width: wide, height: 900, deviceScaleFactor: 1, mobile: wide < 600)
  sleep 0.3
end

expect("each month title is a level-two heading") do
  js(%(Array.from(document.querySelectorAll('[data-slot="calendar-caption"]')).map((title) => title.tagName))) == %w[H2] * 5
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

# Two months, a range from November 25 to December 8.
window.call(1280)
expect("two grids, November and December 2026, side by side and 12px apart, each the single calendar's width") do
  first, second = grids.call(2)
  [ first[0], second[0] ] == [ "November 2026", "December 2026" ] && first[2] == second[2] &&
    second[1] == first[1] + first[3] + 12 && [ first[3], second[3] ] == [ 252, 252 ]
end
expect("the range across the two months is described once") do
  within.call(2, described) == "Selected range: Wednesday, November 25, 2026 to Tuesday, December 8, 2026"
end
expect("its start cap is in November's grid and its end cap in December's") do
  first = day.call(2, "2026-11-25", own)
  last = day.call(2, "2026-12-08", own)
  first["marks"] == "data-range-start" && last["marks"] == "data-range-end" && [ first, last ].all? { _1["cap"].start_with?(cap.call("--primary")) }
end
expect("November's band stops square at Monday the 30th, and December's starts square at Tuesday the 1st") do
  last = day.call(2, "2026-11-30", own)
  first = day.call(2, "2026-12-01", own)
  [ last["marks"], first["marks"] ] == [ "data-range-middle" ] * 2 && [ last["fill"], first["fill"] ] == [ band.call("--ring", 25) ] * 2 &&
    last["right"] == "0px" && first["left"] == "0px"
end
expect("the copies of those two days in the other month's grid are disabled days outside the band") do
  [ day.call(2, "2026-11-30", copy), day.call(2, "2026-12-01", copy) ].all? { _1["disabled"] && _1["fill"] == clear && _1["cap"] == "none" }
end
focus %([data-slot="calendar-day"][data-date="2026-11-30"]#{own}), nth: 2
press "ArrowRight"
expect("ArrowRight from November 30 lands on December 1 in December's grid") do
  active == "button calendar-day Tuesday, December 1, 2026" &&
    js(%(document.activeElement.closest('[data-slot="calendar-grid"]').getAttribute("aria-label"))) == "December 2026"
end
click %([data-slot="calendar-day"][data-date="2026-12-03"]#{own})
expect("a pick on December 3 moves the range's end there, from a start that stays in November") do
  within.call(2, described) == "Selected range: Wednesday, November 25, 2026 to Thursday, December 3, 2026" &&
    day.call(2, "2026-12-03", own)["marks"] == "data-range-end" && day.call(2, "2026-12-08", own)["marks"] == "" &&
    day.call(2, "2026-12-08", own)["fill"] == clear && day.call(2, "2026-11-30", own)["fill"] == band.call("--ring", 25)
end

# Invalid.
error = '[data-slot="field-error"]'
expect("the invalid calendar shows its error text, small, regular and in the destructive colour") do
  text(error) == "Maximum stay duration is 1 week" &&
    js(%((({ color, fontSize, fontWeight }) => [color, fontSize, fontWeight])(getComputedStyle(document.querySelector('#{error}'))))) ==
      [ computed.call("color", "var(--destructive)"), "14px", "400" ]
end
expect("its grid is described by the chosen range and then by the error, and the calendar's root, which has no role, carries no description") do
  range_id, error_id = within.call(3, %(root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby"))).to_s.split
  error_id == "react-aria-tailwind-rangecalendar-invalid-error" && attr(error, "id") == error_id &&
    js(%(document.getElementById(#{range_id.to_json}).textContent.trim())) == "Selected range: Tuesday, November 10, 2026 to Wednesday, November 18, 2026" &&
    within.call(3, %(root.getAttribute("aria-describedby"))).nil?
end
beside = lambda do
  js(%(((month, words) => [Math.round(words.left - month.right), Math.round(words.top - month.top)])(document.querySelectorAll('[data-slot="calendar"]')[3].getBoundingClientRect(), document.querySelector('#{error}').getBoundingClientRect())))
end
expect("beside its month, 12px away and level with its top") { beside.call == [ 12, 0 ] }
expect("its band is a destructive tint and its caps the destructive colour") do
  middle = day.call(3, "2026-11-12", own)
  ends = [ day.call(3, "2026-11-10", own), day.call(3, "2026-11-18", own) ]
  middle["fill"] == band.call("--destructive", 15) && ends.all? { _1["cap"].start_with?(cap.call("--destructive")) && _1["fill"] == band.call("--destructive", 15) }
end
expect("the valid calendar beside it keeps the ring's tint and the primary caps, and the two tints differ") do
  day.call(0, "2026-11-12", own)["fill"] == band.call("--ring", 25) && day.call(0, "2026-11-05", own)["cap"].start_with?(cap.call("--primary")) && cap.call("--primary") != cap.call("--destructive") &&
    band.call("--ring", 25) != band.call("--destructive", 15)
end
hover '[data-slot="calendar-day"][data-date="2026-11-12"]', nth: 3
expect("under the pointer the invalid band deepens") { day.call(3, "2026-11-12", own)["fill"] == band.call("--destructive", 27) }

# A phone's width.
window.call(390)
expect("at a phone's width the two months stack, each still the single calendar's width") do
  first, second = grids.call(2)
  second[1] == first[1] && second[2] > first[2] + 200 && [ first[3], second[3] ] == [ 252, 252 ]
end
expect("and the error text goes under its month") do
  gap, drop = beside.call
  gap < 0 && drop > 200
end
window.call(1280)
