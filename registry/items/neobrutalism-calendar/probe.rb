# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: the month is the page tint inside a 2px ink
# frame with a 5px corner and the hard shadow; every day is a 36px box on
# the card's surface with a 2px ink border; the picked day takes the main
# fill and moves with a click; a range is one bar a row, closed only at the
# row's ends, before and after a turn of the month; the arrows are flat
# 28px boxes; the dropdown caption is two such boxes; nothing changes under
# the pointer; keyboard focus draws an ink outline; and in dark the ink
# follows the page's text. Every state that follows an event is polled to
# a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, opacity: style.opacity,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        transform: style.textTransform, translate: style.translate,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor, style.outlineOffset]
      };
    })()
  JS
end
# What a value resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-calendar").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or three seconds pass.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end
into_view = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end

single = "#neobrutalism-calendar-single"
range = "#neobrutalism-calendar-range"
dropdown = "#neobrutalism-calendar-dropdown"
day = ->(calendar, iso) { %(#{calendar} [data-slot="calendar-day"][data-date="#{iso}"]) }
previous = %(#{single} [data-slot="calendar-nav"] > [data-slot="button"]:first-child)
range_next = %(#{range} [data-slot="calendar-nav"] > [data-slot="button"]:last-child)

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
line = %w[2px 2px 2px 2px]
round = %w[5px 5px 5px 5px]
square = %w[0px 0px 0px 0px]

# At rest.
expect("the month is the page tint in the page's text, inside a 2px ink border with a 5px corner and the hard shadow 4px down and right") do
  root = look.call(single)
  root["background"] == tint && root["color"] == ink && root["widths"] == line && root["colors"].uniq == [ ink ] &&
    root["corners"] == round && root["shadow"] == "#{ink} 4px 4px 0px 0px" && root["padding"] == "12px"
end
expect("a month of five weeks is 280 by 312.8, as the original measures") do
  root = look.call(single)
  root["width"] == 280 && (root["height"] - 312.8).abs < 0.1
end
expect("the month name is 14px on 20px in bold, not capitalised") do
  caption = look.call(%(#{single} [data-slot="calendar-caption"]))
  caption["font"] == %w[14px 20px 700] && caption["transform"] == "none" && caption["height"] == 20
end
expect("the weekdays are 12.8px on 20.8px at weight 500 in the page's text") do
  weekday = look.call(%(#{single} [data-slot="calendar-weekday"]))
  weekday["font"] == [ "12.8px", "20.8px", "500" ] && weekday["color"] == ink && weekday["width"] == 36 &&
    (weekday["height"] - 20.8).abs < 0.1
end
expect("a plain day is a 36px box on the card's surface with a 2px ink border and a 5px corner, 14px on 20px at weight 500") do
  plain = look.call(day.call(single, "2026-12-15"))
  plain["width"] == 36 && plain["height"] == 36 && plain["background"] == card && plain["color"] == ink &&
    plain["widths"] == line && plain["colors"].uniq == [ ink ] && plain["corners"] == round &&
    plain["font"] == %w[14px 20px 500] && plain["shadow"] == "none" && plain["opacity"] == "1"
end
expect("the rows are 8px apart and the days touch") do
  first = look.call(day.call(single, "2026-12-06"))
  next_day = look.call(day.call(single, "2026-12-07"))
  below = look.call(day.call(single, "2026-12-13"))
  (next_day["x"] - (first["x"] + 36)).abs < 0.01 && (below["y"] - (first["y"] + 44)).abs < 0.01
end
expect("the picked day has the main fill with black figures") do
  picked = look.call(day.call(single, "2026-12-11"))
  picked["background"] == main && picked["color"] == black && picked["widths"] == line && picked["corners"] == round
end
expect("the neighbouring months' days are at half strength with their box") do
  outside = look.call(day.call(single, "2026-11-29"))
  outside["opacity"] == "0.5" && outside["background"] == card && outside["widths"] == line
end
expect("the previous arrow is a flat 28px box on the card's surface with a 2px ink border, a 5px corner and a 16px chevron") do
  arrow = look.call(previous)
  chevron = look.call("#{previous} svg")
  arrow["width"] == 28 && arrow["height"] == 28 && arrow["background"] == card && arrow["widths"] == line &&
    arrow["colors"].uniq == [ ink ] && arrow["corners"] == round && arrow["shadow"] == "none" &&
    chevron["width"] == 16 && chevron["color"] == ink
end

# The range: one bar a row, its border and corners only at the row's ends.
expect("the day before the range stays a plain box") do
  before = look.call(day.call(range, "2026-01-11"))
  before["background"] == card && before["widths"] == line && before["corners"] == round
end
expect("the range's first day keeps its left border and corners and opens to the right, padded 2px there") do
  start = look.call(day.call(range, "2026-01-12"))
  start["background"] == main && start["color"] == black && start["widths"] == %w[2px 0px 2px 2px] &&
    start["corners"] == %w[5px 0px 0px 5px] && start["padding"] == "0px 2px 0px 0px"
end
expect("a middle day of a row has no left or right border and no corners, padded 2px each side") do
  middle = look.call(day.call(range, "2026-01-14"))
  middle["background"] == main && middle["widths"] == %w[2px 0px 2px 0px] && middle["corners"] == square &&
    middle["padding"] == "0px 2px"
end
expect("a row's last day closes the bar on the right, and the next row's first opens it on the left") do
  last = look.call(day.call(range, "2026-01-17"))
  first = look.call(day.call(range, "2026-01-18"))
  last["widths"] == %w[2px 2px 2px 0px] && last["corners"] == %w[0px 5px 5px 0px] &&
    first["widths"] == %w[2px 0px 2px 2px] && first["corners"] == %w[5px 0px 0px 5px]
end

# The dropdown caption.
expect("each caption dropdown is a box on the card's surface with a 2px ink border and a 5px corner, its label 28px high, 14px in bold") do
  %w[month year].all? do |unit|
    box = look.call(%(#{dropdown} [data-calendar-unit="#{unit}"]))
    label = look.call(%(#{dropdown} [data-calendar-unit="#{unit}"] [data-slot="calendar-caption-label"]))
    box["background"] == card && box["widths"] == line && box["colors"].uniq == [ ink ] && box["corners"] == round &&
      label["height"] == 28 && label["font"] == %w[14px 20px 700] && label["padding"] == "0px 8px"
  end
end
expect("today, not picked, has no fill: the tint shows through") do
  today = look.call(day.call(dropdown, "2026-12-11"))
  today["background"] == "rgba(0, 0, 0, 0)" && today["widths"] == line
end
expect("the dropdown caption keeps the caption row at the arrows' 28px") do
  row = look.call(%(#{dropdown} [data-slot="calendar-nav"]))
  (row["height"] - 44).abs < 0.01
end

# The pointer: nothing changes under it.
into_view.call(day.call(single, "2026-12-15"))
hover day.call(single, "2026-12-15")
wait 0.3
expect("a hovered day keeps its fill, its text and its place") do
  hovered = look.call(day.call(single, "2026-12-15"))
  js(%(document.querySelector(#{day.call(single, "2026-12-15").to_json}).matches(":hover"))) &&
    hovered["background"] == card && hovered["color"] == ink && hovered["translate"] == "none"
end
hover previous
wait 0.3
expect("a hovered arrow keeps its fill and its place") do
  arrow = look.call(previous)
  arrow["background"] == card && [ "0px", "0px 0px" ].include?(arrow["translate"]) && arrow["shadow"] == "none"
end

# A click moves the pick, and today drops its fill.
click day.call(single, "2026-12-15")
expect("clicking the 15th gives it the main fill") do
  poll.call { (now = look.call(day.call(single, "2026-12-15"))) && now["background"] == main && now["color"] == black }
end
expect("and the 11th, today, loses the pick and shows the tint") do
  poll.call { look.call(day.call(single, "2026-12-11"))["background"] == "rgba(0, 0, 0, 0)" }
end

# The keyboard: an arrow key moves focus, which draws a 2px ink outline 2px off.
press "ArrowRight"
expect("ArrowRight moves focus to the 16th, which draws a 2px ink outline 2px off the box") do
  poll.call do
    focused.call(day.call(single, "2026-12-16")) && look.call(day.call(single, "2026-12-16"))["outline"] == [ "solid", "2px", ink, "2px" ]
  end
end
js(%((document.activeElement.blur(), true)))

# A turn of the month: February, where the range ends.
into_view.call(range_next)
click range_next
expect("Next turns the range calendar to February 2026") do
  poll.call { text(%(#{range} [data-slot="calendar-caption"])) == "February 2026" }
end
expect("February's first row is one bar, open on the left at the row's start") do
  poll.call do
    first = look.call(day.call(range, "2026-02-01"))
    middle = look.call(day.call(range, "2026-02-04"))
    first["background"] == main && first["widths"] == %w[2px 0px 2px 2px] && middle["widths"] == %w[2px 0px 2px 0px]
  end
end
expect("the range's last day, the 11th, closes the bar with its right border and corners, and the 12th is a plain box") do
  poll.call do
    last = look.call(day.call(range, "2026-02-11"))
    after = look.call(day.call(range, "2026-02-12"))
    last["background"] == main && last["widths"] == %w[2px 2px 2px 0px] && last["corners"] == %w[0px 5px 5px 0px] &&
      last["padding"] == "0px 0px 0px 2px" && after["background"] == card && after["widths"] == line
  end
end

# Ten more turns reach December 2026, where max: shuts out the days after
# the 11th and the next arrow has nowhere to go.
%w[March April May June July August September October November December].each do |month|
  click range_next
  poll.call { text(%(#{range} [data-slot="calendar-caption"])) == "#{month} 2026" }
end
expect("in December 2026 the range calendar's days after today are disabled at half strength, box and all") do
  poll.call do
    shut = look.call(day.call(range, "2026-12-12"))
    open = look.call(day.call(range, "2026-12-10"))
    js(%(document.querySelector(#{day.call(range, "2026-12-12").to_json}).disabled)) && shut["opacity"] == "0.5" &&
      shut["background"] == card && shut["widths"] == line && open["opacity"] == "1"
  end
end
expect("and the next arrow is aria-disabled at half strength, still a flat 28px box") do
  poll.call do
    arrow = look.call(range_next)
    attr(range_next, "aria-disabled") == "true" && arrow["opacity"] == "0.5" && arrow["width"] == 28 && arrow["widths"] == line
  end
end
js(%((document.querySelector(#{day.call(range, "2026-12-12").to_json}).click(), true)))
wait 0.3
expect("a click on a shut-out day picks nothing") do
  !js(%(document.querySelector(#{day.call(range, "2026-12-12").to_json}).matches("[data-selected], [data-range-start], [data-range-end]")))
end

# Tab from the dropdown calendar's previous arrow reaches the month select,
# and its box draws the ink outline.
dropdown_previous = %(#{dropdown} [data-slot="calendar-nav"] > [data-slot="button"]:first-child)
into_view.call(dropdown_previous)
focus dropdown_previous
press "Tab"
expect("Tab reaches the month select, and its box draws a 2px ink outline 2px off with no ring") do
  poll.call do
    box = look.call(%(#{dropdown} [data-calendar-unit="month"]))
    focused.call(%(#{dropdown} [data-calendar-unit="month"] select)) && box["outline"] == [ "solid", "2px", ink, "2px" ] &&
      box["shadow"] == "none"
  end
end
js(%((document.activeElement.blur(), true)))

# In dark the ink follows the page's text, the tint turns navy, and the
# bright fill keeps its black figures.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark a day's border and the month's frame are the page's light text colour") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call(day.call(single, "2026-12-03"))["colors"].uniq == [ dark_ink ] &&
      look.call(single)["colors"].uniq == [ dark_ink ] && look.call(previous)["colors"].uniq == [ dark_ink ]
  end
end
expect("and the tint turns navy, the days the dark card in the light text, the picked day still main with black figures") do
  dark_card = token.call("background-color", "var(--card)")
  dark_ink = token.call("color", "var(--foreground)")
  dark_tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
  plain = look.call(day.call(single, "2026-12-03"))
  picked = look.call(day.call(single, "2026-12-15"))
  dark_tint != tint && look.call(single)["background"] == dark_tint && plain["background"] == dark_card &&
    plain["color"] == dark_ink && picked["background"] == main && picked["color"] == black
end
js(%((document.documentElement.classList.remove("dark"), true)))
