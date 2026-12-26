# frozen_string_literal: true

# The calendar button sits in the field's row, as the original's
# FieldButton does: the group's own child after the dates' row, 24px
# square, 4px in from the group's inner end edge and centred. So the
# field's hover border, its focused border and its keyboard ring hold while
# the pointer or the keyboard is on the button. The panel still hangs from
# the whole field, pads itself the original's 8px, and opens from the
# button by a press, Enter and Space; Escape gives the button its focus
# back. While a calendar is open its button stays pressed and the field's
# border is at rest, as on the original's page.
picker = ->(index) { %(document.querySelectorAll('[data-slot="react-aria-tailwind-daterangepicker"]')[#{index}]) }
# Where a picker's button, row and panel sit, and what its field shows.
# The open panel is in body: it is found through the button's aria-controls.
read = lambda do |index|
  js(<<~JS)
    ((root) => {
      const round = (number) => Math.round(number * 100) / 100;
      const group = root.querySelector('[data-slot="react-aria-tailwind-daterangepicker-group"]');
      const row = root.querySelector('[data-slot="react-aria-tailwind-daterangepicker-fields"]');
      const triggers = root.querySelectorAll('[data-slot="popover-trigger"]');
      const button = triggers[0];
      const panel = document.getElementById(button.getAttribute("aria-controls"));
      const g = group.getBoundingClientRect(), b = button.getBoundingClientRect(), r = row.getBoundingClientRect(), p = panel.getBoundingClientRect();
      const field = getComputedStyle(group), pad = getComputedStyle(panel);
      const above = panel.getAttribute("data-side") === "top";
      return {
        triggers: triggers.length, inRow: button.parentElement === group && button.previousElementSibling === row,
        expanded: button.getAttribute("aria-expanded") === "true",
        size: [round(b.width), round(b.height)],
        left: round(b.left - g.left), right: round(g.right - b.right), top: round(b.top - g.top), bottom: round(g.bottom - b.bottom),
        rowToButton: round(b.left - r.right), buttonToRow: round(r.left - b.right),
        width: round(g.width), scrolls: row.scrollWidth > row.clientWidth,
        border: field.borderTopColor, ring: field.outlineWidth,
        buttonRing: getComputedStyle(button).outlineWidth, fill: getComputedStyle(button).backgroundColor,
        open: !panel.hidden && p.width > 0,
        start: round(p.left - g.left), end: round(g.right - p.right), off: round(above ? g.top - p.bottom : p.top - g.bottom),
        padding: [pad.paddingTop, pad.paddingRight, pad.paddingBottom, pad.paddingLeft]
      };
    })(#{picker.(index)})
  JS
end
# A place to the half pixel: the fields' widths are fractions, their edges are not.
at = ->(value, place) { (value - place).abs <= 0.5 }
button = '[data-slot="popover-trigger"]'
row = '[data-slot="react-aria-tailwind-daterangepicker-fields"]'

rows = [ 0, 1, 2 ].map { read.(_1) }
trip = rows[0]
expect("each picker has one calendar button, the group's own child after the dates' row") do
  rows.all? { _1["triggers"] == 1 && _1["inRow"] }
end
expect("the button is 24px square, 5px from the group's end and 6px from its top and bottom, the dates' row ending where it starts") do
  rows.all? do |picked|
    picked["size"] == [ 24, 24 ] && at.(picked["right"], 5) && at.(picked["top"], 6) && at.(picked["bottom"], 6) && at.(picked["rowToButton"], 0)
  end
end
expect("Trip dates' open panel hangs from the field, not the button: start edges together, 8px under it") do
  trip["open"] && at.(trip["start"], 0) && at.(trip["off"], 8)
end
expect("the panel pads itself 8px on every side, the original's p-2, not the theme's popover padding") do
  trip["padding"] == [ "8px" ] * 4
end
expect("while its calendar is open the button is pressed and the field's border is at rest") do
  trip["fill"] != rows[1]["fill"] && trip["border"] == rows[1]["border"]
end

# Trip dates' calendar, open from the start, is the original's range
# calendar: its title a level-two heading, one-letter weekday heads, only
# the weeks the month needs, the neighbouring months' days disabled, and
# the chosen range described to a screen reader. An arrow onto a
# neighbouring month's day turns to its month, where it is live.
calendar = %(Array.from(document.querySelectorAll('[data-slot="calendar"]')).find((root) => root.getBoundingClientRect().height > 0))
shown = ->(code) { js(%(((root) => #{code})(#{calendar}))) }
title = %(root.querySelector('[data-slot="calendar-caption"]'))

expect("the open calendar shows November 2026 under a level-two heading") do
  shown.call(%([#{title}.tagName, #{title}.textContent.trim()])) == [ "H2", "November 2026" ]
end
expect("its weekday heads are one letter") do
  shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-weekday"]')).map((day) => day.textContent.trim()).join(" "))) == "S M T W T F S"
end
expect("it shows the five weeks November needs, December 1 to 5 disabled") do
  shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-week"]')).filter((week) => week.getBoundingClientRect().height > 0).length)) == 5 &&
    shown.call(%(Array.from(root.querySelectorAll('[data-slot="calendar-day"][data-outside]')).filter((day) => day.getBoundingClientRect().height > 0).map((day) => day.disabled))) == [ true ] * 5
end
expect("the range is described") do
  shown.call(%(document.getElementById(root.querySelector('[data-slot="calendar-grid"]').getAttribute("aria-describedby")).textContent.trim())) ==
    "Selected range: Thursday, November 12, 2026 to Thursday, November 19, 2026"
end
focus '[data-slot="calendar-day"][data-date="2026-11-26"]'
press "ArrowDown"
expect("ArrowDown from November 26 turns to December and lands on the 3rd") do
  shown.call(%(#{title}.textContent.trim())) == "December 2026" && active == "button calendar-day Thursday, December 3, 2026"
end

# A real press on the open calendar's own button is the toggle's: it is not
# taken for a press outside, which would close the panel for the click to
# open it again.
click button
wait 0.4
expect("a press on the open calendar's own button closes it") { !read.(0)["expanded"] && !read.(0)["open"] }

# The pointer, on Stay.
rest = read.(1)["border"]
hover row, nth: 1
hovered = read.(1)["border"]
hover button, nth: 1
expect("Stay's field keeps its hover border while the pointer is on the button") do
  hovered != rest && read.(1)["border"] == hovered
end
click button, nth: 1
wait 0.4
stay = read.(1)
expect("a press on Stay's button opens its calendar on the field: start edges together, 8px off it") do
  stay["expanded"] && stay["open"] && at.(stay["start"], 0) && at.(stay["off"], 8)
end
expect("open, its button is pressed as Trip dates' was") { stay["fill"] == trip["fill"] }

# The keyboard.
press "Escape"
wait 0.4
expect("Escape closes it and gives the button its focus back") do
  !read.(1)["open"] && active == "button popover-trigger Calendar Stay"
end
press "Enter"
wait 0.4
expect("Enter on the button opens it") { read.(1)["open"] }
press "Escape"
wait 0.4
press " "
wait 0.4
expect("Space on the button opens it") { read.(1)["open"] }
press "Escape"
wait 0.4
js(%((() => { const segments = #{picker.(1)}.querySelectorAll('[data-slot="date-field-segment"]'); segments[segments.length - 1].focus(); })()))
focused = read.(1)["border"]
press "Tab"
keyed = read.(1)
expect("Tab from the end date lands on the button; the field keeps its focused border and draws its ring, the button its own") do
  active == "button popover-trigger Calendar Stay" && focused != rest && focused != hovered &&
    keyed["border"] == focused && keyed["ring"] == "2px" && keyed["buttonRing"] == "2px"
end

# Alt with ArrowDown or ArrowUp in the field's row, on a segment of either
# date or on the button, opens the calendar, as the original's group does,
# and changes no segment: Poetry's date field leaves a chord alone, and
# the merged controller opens on it. The keys are pressed with Alt held.
years = %(#{picker.(1)}.querySelectorAll('[data-slot="date-field-segment"][data-type="year"]'))
kept = -> { js(%(Array.from(#{years}).map((segment) => segment.textContent.trim()))) == %w[2026 2026] }
chord = lambda do |key|
  @page.keyboard.hold(:alt) { @page.keyboard.type(key) }
  wait 0.4
end
js(%(void #{years}[0].focus()))
chord.(:down)
expect("Alt with ArrowDown on the start date's year opens the calendar, and both dates are as they were") { read.(1)["open"] && kept.() }
press "Escape"
wait 0.4
js(%(void #{years}[1].focus()))
chord.(:up)
expect("Alt with ArrowUp on the end date's year opens it too, and changes nothing") { read.(1)["open"] && kept.() }
press "Escape"
wait 0.4
js(%(void #{picker.(1)}.querySelector('[data-slot="popover-trigger"]').focus()))
chord.(:down)
expect("and so does Alt with ArrowDown on the button") { read.(1)["open"] && kept.() }
press "Escape"
wait 0.4

# A parent narrower than the dates: they scroll inside their row, which
# still ends at the button. The field keeps its 208px floor.
js(%(#{picker.(1)}.style.maxWidth = "208px"))
narrow = read.(1)
js(%(#{picker.(1)}.style.maxWidth = ""))
expect("in a parent 208px wide the field is 208px, its dates scroll inside their row and the row ends at the button") do
  at.(narrow["width"], 208) && narrow["scrolls"] && at.(narrow["rowToButton"], 0) && at.(narrow["right"], 5) && narrow["size"] == [ 24, 24 ]
end

click button, nth: 2
expect("the disabled picker's button opens nothing") { !read.(2)["expanded"] && !read.(2)["open"] }

# Right to left the row turns: the button at the left, its 4px outside it,
# and the panel on the field's start edge, now the right.
js(%(document.querySelector("#demo").setAttribute("dir", "rtl")))
turned = read.(1)
expect("right to left the button is 5px from the group's left edge and the dates' row starts where it ends") do
  at.(turned["left"], 5) && at.(turned["buttonToRow"], 0) && at.(turned["top"], 6) && turned["size"] == [ 24, 24 ]
end
click button, nth: 1
wait 0.4
turned = read.(1)
expect("and its calendar opens on the field's start edge, now the right, 8px off it") do
  turned["open"] && at.(turned["end"], 0) && at.(turned["off"], 8)
end
press "Escape"
