# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by clicks.
# The first calendar picks one date: April 15 is the accent circle, a click
# on the 20th moves it there and leaves the 15th, today, with its hairline
# ring, and the arrow keys move focus. The second shows a range from
# January 10 to 20: the band sits behind its middle days, ends round at the
# span's ends and at each week's edge, and today inside it is ringed in the
# text colour. The third is bounded by min: and max:: its early days are
# dimmed and refuse a click, the previous arrow is dimmed, and the next one
# turns the month.
calendar = ->(nth) { %(document.querySelectorAll('[data-slot="calendar"]')[#{nth}]) }
day = ->(nth, date) { %(#{calendar.call(nth)}.querySelector('[data-slot="calendar-day"][data-date="#{date}"]')) }
style = ->(element, property) { js(%(getComputedStyle(#{element})[#{property.to_json}])) }
band = ->(nth, date, property) { js(%(getComputedStyle(#{day.call(nth, date)}.parentElement, "::before")[#{property.to_json}])) }
box = ->(element) { js(%(((box) => [Math.round(box.width), Math.round(box.height)])(#{element}.getBoundingClientRect()))) }
chosen = ->(nth, date) { js(%(#{day.call(nth, date)}.parentElement.getAttribute("aria-selected"))) == "true" }
# What a token resolves to inside the demo, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".astryx-component-calendar").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
transparent = "rgba(0, 0, 0, 0)"
primary = token.call("background-color", "var(--primary)")

expect("a day is a 28px circle in a 32px cell") do
  box.call(day.call(0, "2026-04-08")) == [ 28, 28 ] && box.call(%(#{day.call(0, "2026-04-08")}.parentElement)) == [ 32, 32 ] &&
    style.call(day.call(0, "2026-04-08"), "borderTopLeftRadius") == "9999px"
end
expect("the calendar is the original's 248 by 292, its padding 12px") do
  box.call(calendar.call(0)) == [ 248, 292 ] && style.call(calendar.call(0), "paddingTop") == "12px"
end
expect("the month is 14px semibold and the weekdays 12px on a 36px row") do
  caption = %(#{calendar.call(0)}.querySelector('[data-slot="calendar-caption"]'))
  weekday = %(#{calendar.call(0)}.querySelector('[data-slot="calendar-weekday"]'))
  style.call(caption, "fontSize") == "14px" && style.call(caption, "fontWeight") == "600" &&
    style.call(weekday, "fontSize") == "12px" && box.call(weekday)[1] == 36
end
expect("April 15 is chosen: its cell says so and it wears the accent fill") do
  chosen.call(0, "2026-04-15") && style.call(day.call(0, "2026-04-15"), "backgroundColor") == primary &&
    style.call(day.call(0, "2026-04-15"), "color") == token.call("color", "var(--primary-foreground)")
end
expect("March 29, the month before's, is disabled and dimmed to 30%") do
  js(%(#{day.call(0, "2026-03-29")}.disabled)) && style.call(day.call(0, "2026-03-29"), "opacity") == "0.3"
end

hover %([data-slot="calendar-day"][data-date="2026-04-09"])
expect("a hover tints a day") { style.call(day.call(0, "2026-04-09"), "backgroundImage") != "linear-gradient(rgba(0, 0, 0, 0), rgba(0, 0, 0, 0))" }

click %([data-slot="calendar-day"][data-date="2026-04-20"])
expect("a click on April 20 chooses it, at once in the accent") do
  chosen.call(0, "2026-04-20") && style.call(day.call(0, "2026-04-20"), "backgroundColor") == primary
end
expect("and April 15 lets go, left with today's 1px ring") do
  !chosen.call(0, "2026-04-15") && style.call(day.call(0, "2026-04-15"), "backgroundColor") == transparent &&
    style.call(day.call(0, "2026-04-15"), "boxShadow") == "#{token.call("color", "color-mix(in oklab, var(--foreground) 20%, transparent)")} 0px 0px 0px 1px inset"
end
press "ArrowRight"
expect("ArrowRight moves focus to April 21") { attr(":focus", "data-date") == "2026-04-21" }
press "ArrowDown"
expect("ArrowDown moves it a week on, to April 28") { attr(":focus", "data-date") == "2026-04-28" }
expect("the keyboard's focus draws a 2px ring 3px off the day") do
  focused = "document.activeElement"
  js(%(#{focused}.matches(":focus-visible"))) && style.call(focused, "outlineStyle") == "solid" &&
    style.call(focused, "outlineWidth") == "2px" && style.call(focused, "outlineOffset") == "3px"
end

expect("January 10 and 20 end the range in the accent circle") do
  style.call(day.call(1, "2026-01-10"), "backgroundColor") == primary && style.call(day.call(1, "2026-01-20"), "backgroundColor") == primary
end
expect("a middle day has no fill of its own and sits on the band") do
  style.call(day.call(1, "2026-01-13"), "backgroundColor") == transparent &&
    band.call(1, "2026-01-13", "backgroundColor") == token.call("background-color", "color-mix(in oklab, var(--primary) 20%, transparent)")
end
expect("the band runs edge to edge across a middle day, 2px in from top and bottom") do
  band.call(1, "2026-01-13", "left") == "0px" && band.call(1, "2026-01-13", "right") == "0px" && band.call(1, "2026-01-13", "top") == "2px"
end
expect("a Saturday start is a circle of band behind its fill") do
  band.call(1, "2026-01-10", "left") == "2px" && band.call(1, "2026-01-10", "right") == "2px"
end
expect("the band ends round at the week's edges: Sunday the 11th and Saturday the 17th") do
  band.call(1, "2026-01-11", "left") == "2px" && band.call(1, "2026-01-11", "borderTopLeftRadius") == "9999px" &&
    band.call(1, "2026-01-11", "right") == "0px" &&
    band.call(1, "2026-01-17", "right") == "2px" && band.call(1, "2026-01-17", "borderTopRightRadius") == "9999px"
end
expect("and round at its end, the 20th") do
  band.call(1, "2026-01-20", "left") == "0px" && band.call(1, "2026-01-20", "right") == "2px" &&
    band.call(1, "2026-01-20", "borderTopRightRadius") == "9999px"
end
expect("no band past the range") { band.call(1, "2026-01-21", "content") == "none" }
expect("today inside the range is ringed in the text colour") do
  style.call(day.call(1, "2026-01-14"), "boxShadow") == "#{token.call("color", "var(--foreground)")} 0px 0px 0px 1px inset"
end

expect("January 5, before min:, is disabled and dimmed to 30%") do
  js(%(#{day.call(2, "2026-01-05")}.disabled)) && style.call(day.call(2, "2026-01-05"), "opacity") == "0.3"
end
click %([data-slot="calendar-day"][data-date="2026-01-05"]), nth: 1
expect("a click on it chooses nothing") { !chosen.call(2, "2026-01-05") }
previous = %(#{calendar.call(2)}.querySelector('[aria-label="Previous month"]'))
following = %(#{calendar.call(2)}.querySelector('[aria-label="Next month"]'))
expect("the previous arrow has nowhere to go and is dimmed to half") do
  js(%(#{previous}.getAttribute("aria-disabled"))) == "true" && style.call(previous, "opacity") == "0.5"
end
expect("the arrows are 32px squares with 8px corners and a 16px chevron at stroke 1.5") do
  box.call(following) == [ 32, 32 ] && style.call(following, "borderTopLeftRadius") == "8px" &&
    box.call(%(#{following}.querySelector("svg"))) == [ 16, 16 ] && style.call(%(#{following}.querySelector("svg")), "strokeWidth") == "1.5px"
end
click '[aria-label="Next month"]', nth: 2
expect("the next arrow turns the month to February") do
  js(%(#{calendar.call(2)}.querySelector('[data-slot="calendar-caption"]').textContent.trim())) == "February 2026"
end

# Right to left the arrows swap sides. Poetry turns their chevrons, so the
# item must not turn them again: twice round they would point back in.
turned = lambda do |label|
  js(<<~JS)
    ((svg) => {
      const { scale, transform, rotate } = getComputedStyle(svg);
      return [scale, transform, rotate];
    })(#{calendar.call(0)}.querySelector('[aria-label="#{label}"] svg'))
  JS
end
sides = -> { [ "Previous month", "Next month" ].map { |label| js(%(#{calendar.call(0)}.querySelector('[aria-label="#{label}"]').getBoundingClientRect().left)) } }
js(%(document.documentElement.setAttribute("dir", "rtl")))
expect("right to left the arrows swap sides and each chevron is turned round once") do
  sides.call.then { |previous_left, next_left| previous_left > next_left } &&
    [ "Previous month", "Next month" ].all? { |label| turned.call(label) == [ "-1 1", "none", "none" ] }
end
