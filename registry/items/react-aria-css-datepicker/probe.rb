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

# Alt with ArrowDown or ArrowUp in the field's row, on a segment or on the
# chevron, opens the calendar with focus on its day, as the original's
# does, and changes no segment: Poetry's date field leaves a chord alone,
# and the picker's controller opens on it. The keys are pressed with Alt
# held, as a person holds it.
due = %([data-slot="react-aria-css-datepicker"]:has(input[name="event[due_on]"]))
year = %(#{due} [data-slot="date-field-segment"][data-type="year"])
kept = -> { text(year) == "2026" && value(%(#{due} input[name="event[due_on]"])) == "2026-10-01" }
chord = lambda do |key|
  @page.keyboard.hold(:alt) { @page.keyboard.type(key) }
  wait 0.5
end
focus year
chord.call(:down)
expect("Alt with ArrowDown on Due on's year opens October 2026 with focus on the field's day, and the year is as it was") do
  shown.call(%(#{title}.textContent.trim())) == "October 2026" && active == "button calendar-day Thursday, October 1, 2026" && kept.call
end
press "Escape"
wait 0.4
expect("Escape closes it and gives the year its focus back, as the original's does") do
  count('[data-slot="calendar"]') == 0 && js(%(document.activeElement === document.querySelector(#{year.to_json})))
end
focus year
chord.call(:up)
expect("Alt with ArrowUp on the year opens it too, and changes nothing") { count('[data-slot="calendar"]') == 1 && kept.call }
press "Escape"
wait 0.4
focus %(#{due} [data-slot="popover-trigger"])
chord.call(:down)
expect("and so does Alt with ArrowDown on the chevron") { count('[data-slot="calendar"]') == 1 && kept.call }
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

# unavailable: is the original's isDateUnavailable. Appointment date holds
# its forms example, "today" held to Monday, November 2: no day before it,
# no weekend, and three taken stretches (the 2nd to the 7th, the 16th to
# the 18th, the 25th and the 26th). A taken day says it is unavailable and
# is struck through, keeps focus and the arrow keys, and refuses a press,
# Enter and Space: the field keeps its value and the calendar stays open.
appointment = %([data-slot="react-aria-css-datepicker"]:has(input[name="appointment[date]"]))
held = %(#{appointment} input[name="appointment[date]"])
# A day's own button in the open calendar: whether it is disabled, what it
# says to a screen reader, whether it is marked unavailable, and its strike.
day = lambda do |date|
  shown.call(%(((button) => [button.disabled, button.getAttribute("aria-disabled"), button.hasAttribute("data-unavailable"), getComputedStyle(button).textDecorationLine])(root.querySelector('[data-slot="calendar-day"][data-date="#{date}"]:not([data-outside])'))))
end
chosen = -> { shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-day"][data-selected]')).map((button) => button.dataset.date))) }
untouched = -> { chosen.call == [] && value(held) == "" && count('[data-slot="calendar"]') == 1 }
# The chevron's size and face: at rest, and pressed while its calendar is
# open, as the original's is (its picker hands the open state to the button).
face = -> { js(%(((button) => [getComputedStyle(button).scale, getComputedStyle(button).backgroundColor])(document.querySelector(#{"#{appointment} [data-slot=\"popover-trigger\"]".to_json})))) }
rest = face.call
click %(#{appointment} [data-slot="popover-trigger"])
wait 0.5
expect("while its calendar is open the chevron stays pressed: a deeper face, a tenth smaller") do
  rest.first == "none" && face.call.first == "0.9" && face.call.last != rest.last
end
expect("Appointment date's chevron opens November 2026 with focus on its first day in reach, the taken 2nd") do
  shown.call(%(#{title}.textContent.trim())) == "November 2026" && active == "button calendar-day Monday, November 2, 2026"
end
expect("a Saturday and a day of a taken stretch are unavailable: said so, struck through, not disabled") do
  [ day.("2026-11-14"), day.("2026-11-17") ] == [ [ false, "true", true, "line-through" ] ] * 2
end
expect("an open day is none of that, and the Sunday before the earliest day is disabled as well") do
  day.("2026-11-13") == [ false, nil, false, "none" ] && day.("2026-11-01").first(3) == [ true, "true", true ]
end
click '[data-slot="calendar-day"][data-date="2026-11-17"]'
wait 0.3
expect("a press on the taken 17th picks nothing: no day chosen, the field empty, the calendar open") { untouched.call }
# A click that reaches the button itself, as a screen reader's does.
shown.call(%(root.querySelector('[data-slot="calendar-day"][data-date="2026-11-17"]').click()))
wait 0.3
expect("nor does a click that reaches the button itself") { untouched.call }
focus '[data-slot="calendar-day"][data-date="2026-11-13"]'
press "ArrowRight"
expect("ArrowRight from Friday the 13th lands on the unavailable Saturday") do
  active == "button calendar-day Saturday, November 14, 2026"
end
press "Enter"
press " "
wait 0.3
expect("Enter and Space on it pick nothing") { untouched.call }
press "ArrowLeft"
press "Enter"
wait 0.5
expect("Enter on the open Friday picks it: the field holds the 13th and the calendar closes") do
  value(held) == "2026-11-13" && count('[data-slot="calendar"]') == 0
end
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.react-aria-css-datepicker [data-slot="popover"] > [data-slot="popover-trigger"]' ]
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
expect("with motion reduced the chevron's press lands at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.2s" ]
end
