# frozen_string_literal: true

# The original's month: its title a level-two heading, one-letter weekday
# heads named by the full day, only the weeks the month needs, and the
# neighbouring months' days disabled. Next month keeps all of it and names
# the grid and the days after the month it turns to. The range calendar
# describes its range to a screen reader.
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
following = '[aria-label="Next month"]'

# What the new sections read. A date at the seam of two months is two
# buttons, so a day is always found as its own month's or as the copy.
column = ->(key) { "#react-aria-css-calendar-demo-#{key}" }
day = ->(key, iso) { %(#{column.call(key)} [data-slot="calendar-day"][data-date="#{iso}"]:not([data-outside])) }
copy = ->(key, iso) { %(#{column.call(key)} [data-slot="calendar-day"][data-date="#{iso}"][data-outside]) }
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json}))) }
token = lambda do |name|
  js(%((() => { const swatch = document.createElement("span"); swatch.style.color = "var(--#{name})"; document.body.append(swatch); const colour = getComputedStyle(swatch).color; swatch.remove(); return colour; })()))
end
chosen = ->(key) { js(%(Array.from(document.querySelectorAll('#{column.call(key)} [data-slot="calendar-day"][data-selected]:not([data-outside])')).map((button) => button.dataset.date))) }
titles = ->(key) { js(%(Array.from(document.querySelectorAll('#{column.call(key)} [data-slot="calendar-caption"]')).map((title) => title.textContent.trim()))) }
# Each month of the two: its box, and where its title and its arrow sit.
months = lambda do
  js(<<~JS.tr("\n", " "))
    Array.from(document.querySelectorAll('#{column.call("months")} [data-slot="calendar-month"]')).map((month) => {
      const box = (element) => { const at = element.getBoundingClientRect(); return { left: Math.round(at.left), right: Math.round(at.right), top: Math.round(at.top), bottom: Math.round(at.bottom), width: Math.round(at.width) }; };
      const nav = month.querySelector('[data-slot="calendar-nav"]');
      return { box: box(month), nav: box(nav), title: box(nav.querySelector('[data-slot="calendar-caption"]')), grid: box(month.querySelector('[data-slot="calendar-grid"]')),
               arrows: Array.from(nav.querySelectorAll("button")).map((button) => ({ name: button.getAttribute("aria-label"), ...box(button) })) };
    })
  JS
end
window = ->(wide) { @page.command("Emulation.setDeviceMetricsOverride", width: wide, height: Pilot::WINDOW[1], deviceScaleFactor: 1, mobile: false) && wait(0.4) }

expect("every month title is a level-two heading") do
  js(%(Array.from(document.querySelectorAll('[data-slot="calendar-caption"]')).map((title) => title.tagName))) == %w[H2] * 6
end
expect("the weekday heads are one letter, each named by its full day") do
  within.call(0, weekdays) == "S M T W T F S" && attr('[data-slot="calendar-weekday"]', "aria-label") == "Sunday"
end
expect("November shows the five weeks it needs in both calendars") { weeks.call(0) == 5 && weeks.call(1) == 5 }
expect("December 1 to 5 close the last week, disabled") { outside.call(0) == [ true ] * 5 && outside.call(1) == [ true ] * 5 }
expect("the grid is named by the month") { attr('[data-slot="calendar-grid"]', "aria-label") == "November 2026" }
expect("the range is described") do
  within.call(1, described) == "Selected range: Tuesday, November 10, 2026 to Tuesday, November 17, 2026"
end
expect("the range calendar's month is as wide as the single one's, its days 2.25rem columns with 2rem round ends") do
  style.call(day.call("range", "2026-11-10"), "width") == "32px" && style.call(day.call("range", "2026-11-10"), "height") == "32px" &&
    within.call(0, %(root.getBoundingClientRect().width)) == 252 && within.call(1, %(root.getBoundingClientRect().width)) == 252 &&
    within.call(1, %(root.querySelector('[data-slot="calendar-week"]').getBoundingClientRect().width)) == 252
end
# The band's hairline takes a whole pixel on this 1x screen; the margins
# beside it give the pixel back.
expect("no week of the range calendar pushes past its month, and each is 2.25rem tall, in the band or out of it") do
  within.call(1, %(root.scrollWidth === root.clientWidth)) &&
    within.call(1, %(Array.from(root.querySelectorAll('[data-slot="calendar-week"]')).map((week) => week.getBoundingClientRect().height).filter((height) => height > 0).every((height) => height === 36)))
end

# Several months: a row at the pilot's width, the arrows at its two ends,
# one tab stop, and a chosen day never drawn chosen in the next month's grid.
expect("two months sit side by side, each seven 2.25rem columns wide, 0.75rem apart") do
  first, second = months.call.map { _1["box"] }
  first["top"] == second["top"] && first["width"] == 252 && second["width"] == 252 && second["left"] - first["right"] == 12
end
expect("their grids are named November 2026 and December 2026") do
  js(%(Array.from(document.querySelectorAll('#{column.call("months")} [data-slot="calendar-grid"]')).map((grid) => grid.getAttribute("aria-label")))) == [ "November 2026", "December 2026" ]
end
expect("the previous arrow sits in the first month's header only and the next arrow in the last's") do
  months.call.map { |month| month["arrows"].map { _1["name"] } } == [ [ "Previous month" ], [ "Next month" ] ]
end
expect("each title is centred in the room beside its one arrow, as the original's is") do
  first, second = months.call
  first["title"]["left"] == first["arrows"][0]["right"] && first["title"]["right"] == first["nav"]["right"] &&
    second["title"]["left"] == second["nav"]["left"] && second["title"]["right"] == second["arrows"][0]["left"] &&
    first["nav"]["bottom"] - first["nav"]["top"] == 32 && second["nav"]["bottom"] - second["nav"]["top"] == 32
end
expect("December 1, chosen, wears the fill in December's grid") do
  chosen.call("months") == [ "2026-12-01" ] && style.call(day.call("months", "2026-12-01"), "background-color") == token.call("primary") &&
    style.call(day.call("months", "2026-12-01"), "color") == token.call("primary-foreground")
end
expect("and is a plain disabled day where it closes November's grid: no fill, pale") do
  js(%(document.querySelector(#{copy.call("months", "2026-12-01").to_json}).disabled)) &&
    style.call(copy.call("months", "2026-12-01"), "background-color") == "rgba(0, 0, 0, 0)" && style.call(copy.call("months", "2026-12-01"), "opacity") == "0.5"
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
# In a box too narrow for two full months they squeeze, the days with them,
# down to seven 1.75rem columns.
js(%(document.querySelector(#{column.call("months").to_json}).style.width = "450px"))
expect("in a 450px box the months squeeze to share it, the days with them") do
  months.call.map { _1["box"]["width"] } == [ 219, 219 ] && style.call(day.call("months", "2026-11-10"), "width").to_f.between?(27, 27.6)
end
js(%(document.querySelector(#{column.call("months").to_json}).style.width = "300px"))
expect("and stop at seven 1.75rem columns") do
  months.call.map { _1["box"]["width"] } == [ 196, 196 ] && style.call(day.call("months", "2026-11-10"), "width") == "24px"
end
js(%(document.querySelector(#{column.call("months").to_json}).style.width = ""))
window.call(390)
expect("on a narrow screen the months stack, each title over its grid") do
  first, second = months.call
  second["box"]["top"] - first["box"]["bottom"] == 12 && first["box"]["left"] == second["box"]["left"] &&
    [ first, second ].all? { (_1["title"]["left"] + _1["title"]["right"] - _1["grid"]["left"] - _1["grid"]["right"]).abs <= 1 }
end
window.call(Pilot::WINDOW[0])

# Unavailable days: a second state beside disabled. Struck through in the
# destructive colour at full strength, focusable, and never chosen.
saturday = day.call("unavailable", "2026-11-14")
monday = day.call("unavailable", "2026-11-16")
expect("a Saturday is unavailable and not disabled: it says aria-disabled and can still take focus") do
  attr(saturday, "aria-disabled") == "true" && !attr(saturday, "data-unavailable").nil? && js(%(!document.querySelector(#{saturday.to_json}).disabled))
end
expect("it is struck through in the destructive colour at full strength") do
  style.call(saturday, "text-decoration-line") == "line-through" && style.call(saturday, "color") == token.call("destructive") && style.call(saturday, "opacity") == "1"
end
expect("a day before the first day allowed is disabled instead: pale, and not struck") do
  before = day.call("unavailable", "2026-11-03")
  js(%(document.querySelector(#{before.to_json}).disabled)) && style.call(before, "opacity") == "0.5" && style.call(before, "text-decoration-line") == "none"
end
expect("a day that is both (December 1, closing November's grid) keeps the destructive number, pale") do
  both = copy.call("unavailable", "2026-12-01")
  style.call(both, "color") == token.call("destructive") && style.call(both, "opacity") == "0.5" && style.call(both, "text-decoration-line") == "line-through"
end
click monday
expect("Monday the 16th can be chosen") { chosen.call("unavailable") == [ "2026-11-16" ] }
click saturday
expect("a click on the unavailable Saturday is refused: the 16th stays the choice") { chosen.call("unavailable") == [ "2026-11-16" ] }
focus monday
press "ArrowLeft"
expect("ArrowLeft from the 16th lands on the unavailable Sunday, which wears the focus ring") do
  active == "button calendar-day Sunday, November 15, 2026" && js(%(getComputedStyle(document.activeElement).outlineStyle)) == "solid"
end
press "Enter"
press " "
expect("Enter and Space on it are refused too") { chosen.call("unavailable") == [ "2026-11-16" ] }
click %(#{column.call("unavailable")} [aria-label="Next month"])
wait 0.4 # a day's colour eases over 200ms
expect("after a turn December's weekends are struck through in the destructive colour too") do
  titles.call("unavailable") == [ "December 2026" ] && style.call(day.call("unavailable", "2026-12-05"), "text-decoration-line") == "line-through" &&
    style.call(day.call("unavailable", "2026-12-05"), "color") == token.call("destructive")
end

# Invalid, through Poetry's Field: the error line under the month and the
# chosen day's destructive fill. Nothing else in the calendar turns red.
# The error describes the month's grid, which a screen reader lands on.
error = %(#{column.call("invalid")} [data-slot="field-error"])
expect("the field around the calendar is invalid and shows its error under the month in the original's small destructive type") do
  attr(%(#{column.call("invalid")} [data-slot="field"]), "data-invalid") == "true" && text(error) == "We are closed on weekends" &&
    style.call(error, "font-size") == "12px" && style.call(error, "color") == token.call("destructive") &&
    js(%(Math.round(document.querySelector(#{error.to_json}).getBoundingClientRect().top - document.querySelector('#{column.call("invalid")} [data-slot="calendar"]').getBoundingClientRect().bottom))) == 8
end
expect("the error describes the month's grid, and the calendar's root, which has no role, carries no description") do
  attr(error, "id") == "react-aria-css-calendar-invalid-error" &&
    attr(%(#{column.call("invalid")} [data-slot="calendar-grid"]), "aria-describedby") == "react-aria-css-calendar-invalid-error" &&
    attr(%(#{column.call("invalid")} [data-slot="calendar"]), "aria-describedby").nil?
end
expect("a calendar in no field describes its grid by nothing") { attr(%(#{column.call("single")} [data-slot="calendar-grid"]), "aria-describedby").nil? }
expect("the chosen day's fill is the destructive colour, where a valid calendar's is the primary") do
  style.call(day.call("invalid", "2026-11-14"), "background-color") == token.call("destructive") &&
    style.call(day.call("invalid", "2026-11-14"), "color") == token.call("background")
end
expect("the other days and the month title keep their colour inside the invalid field") do
  style.call(day.call("invalid", "2026-11-10"), "color") == token.call("foreground") &&
    style.call(%(#{column.call("invalid")} [data-slot="calendar-caption"]), "color") == token.call("foreground")
end
click day.call("invalid", "2026-11-18")
wait 0.4
expect("a day picked while the field is invalid takes the destructive fill") do
  chosen.call("invalid") == [ "2026-11-18" ] && style.call(day.call("invalid", "2026-11-18"), "background-color") == token.call("destructive")
end

click following
expect("next month shows December 2026") { caption.call(0) == "December 2026" }
expect("in five weeks, November 29 and 30 and January 1 and 2 disabled") { weeks.call(0) == 5 && outside.call(0) == [ true ] * 4 }
expect("the grid and the days are named after December") do
  attr('[data-slot="calendar-grid"]', "aria-label") == "December 2026" &&
    attr(day.call("single", "2026-12-16"), "aria-label") == "Wednesday, December 16, 2026"
end
click following
expect("January 2027 needs six weeks, and shows them") { caption.call(0) == "January 2027" && weeks.call(0) == 6 }
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.react-aria-css-calendar button[data-slot="calendar-day"]' ]
lengths = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const read = #{parts_that_move.to_json}.map((part) => getComputedStyle(document.querySelector(part)).transitionDuration);
      delete root.dataset.motion;
      return read;
    })()
  JS
end
expect("with motion reduced a day's press lands at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.2s, 0.2s, 0.2s" ]
end
