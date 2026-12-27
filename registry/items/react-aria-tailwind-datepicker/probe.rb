# frozen_string_literal: true

# The calendar the button opens is the original's: its title a level-two
# heading, one-letter weekday heads, only the weeks the month needs, and
# the neighbouring months' days disabled. An arrow onto one of those days
# turns to its month, where it is live, as the original's does.
calendar = %(Array.from(document.querySelectorAll('[data-slot="calendar"]')).find((root) => root.getBoundingClientRect().height > 0))
shown = ->(code) { js(%(((root) => #{code})(#{calendar}))) }
title = %(root.querySelector('[data-slot="calendar-caption"]'))

click '[data-slot="popover-trigger"]'
wait 0.5
expect("the first button opens November 2026 under a level-two heading") do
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
# calendar button, opens the calendar with focus on its day, as the
# original's does, and changes no segment: Poetry's date field leaves a
# chord alone, and the merged controller opens on it. The keys are pressed
# with Alt held, as a person holds it.
departure = %([data-slot="react-aria-tailwind-datepicker"]:has(input[name="trip[starts_on]"]))
year = %(#{departure} [data-slot="date-field-segment"][data-type="year"])
kept = -> { text(year) == "2026" && value(%(#{departure} input[name="trip[starts_on]"])) == "2026-12-18" }
chord = lambda do |key|
  @page.keyboard.hold(:alt) { @page.keyboard.type(key) }
  wait 0.5
end
focus year
chord.call(:down)
expect("Alt with ArrowDown on Departure's year opens December 2026 with focus on the field's day, and the year is as it was") do
  shown.call(%(#{title}.textContent.trim())) == "December 2026" && active == "button calendar-day Friday, December 18, 2026" && kept.call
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
focus %(#{departure} [data-slot="popover-trigger"])
chord.call(:down)
expect("and so does Alt with ArrowDown on the calendar button") { count('[data-slot="calendar"]') == 1 && kept.call }
press "Escape"
wait 0.4
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.react-aria-tailwind-datepicker [data-slot="popover"] > [data-slot="popover-trigger"]' ]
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
expect("with motion reduced the calendar button changes colour at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.15s" ]
end
