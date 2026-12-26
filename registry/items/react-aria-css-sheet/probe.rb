# frozen_string_literal: true

# The class on Poetry's drawer is the sheet that swipes. It sits on the
# bottom edge with its surface running on below the window, a drag down
# from its handle dismisses it, and a drag up gives a few pixels and
# springs back, except for a person who asked for reduced motion. With
# snap points it opens at its first point and shows its backdrop only at
# its last, and a sheet opened from it there stands on the bottom edge
# over it. Sheets nested inside one another stack: each one below steps
# back and loses its handle, only the bottom-most dims the page, and
# Escape or a swipe closes the one in front alone. Poetry's sheet wears
# the look with no gesture.
dim = "oklab(0 0 0 / 0.4)"
sheets = '[data-slot="drawer"].react-aria-css-sheet > dialog[data-slot="drawer-content"]'
heading = ':scope > [data-slot="drawer-header"] > [data-slot="drawer-title"]'
grip = ':scope > [data-slot="drawer-swipe-handle"]'
# The sheet that carries a title, as a JavaScript expression.
find = lambda do |title|
  "Array.from(document.querySelectorAll('#{sheets}')).find((sheet) => sheet.querySelector('#{heading}').textContent.trim() === #{title.to_json})"
end
read = ->(title, code) { js("((sheet) => #{code})(#{find.(title)})") }
open = ->(title) { read.(title, "sheet.open") }
style = ->(title, property, pseudo = nil) { read.(title, "getComputedStyle(sheet#{", #{pseudo.to_json}" if pseudo}).#{property}") }
handle_opacity = ->(title) { read.(title, "getComputedStyle(sheet.querySelector('#{grip}')).opacity") }
box = lambda do |title|
  read.(title, "((b) => ({ top: Math.round(b.top), bottom: Math.round(innerHeight - b.bottom), width: Math.round(b.width), height: Math.round(b.height) }))(sheet.getBoundingClientRect())")
end
# A person's drag: the pointer goes down on the handle, travels, and is let go.
grab = lambda do |title|
  x, y = read.(title, "((b) => [b.x + b.width / 2, b.y + b.height / 2])(sheet.querySelector('#{grip}').getBoundingClientRect())")
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  [ x, y ]
end
pull = lambda do |from, by|
  @page.mouse.move(x: from[0], y: from[1] + by, steps: 10)
  sleep 0.1
end
motion = lambda do |value|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                         { name: "prefers-reduced-motion", value: value } ])
end

# Reduced motion first, whichever way the probe was started.
motion.("reduce")

click text: "Open sheet"
wait 0.8
rest = box.("Notice")
note "the sheet at rest", rest
expect("the drawer opens over a 40 percent black backdrop, unblurred") do
  open.("Notice") && style.("Notice", "backgroundColor", "::backdrop") == dim && style.("Notice", "backdropFilter", "::backdrop") == "blur(0px)"
end
expect("it sits on the bottom edge: round above, square below, its popover surface padded 32px") do
  rest["bottom"].zero? && style.("Notice", "borderTopLeftRadius") == "32px" && style.("Notice", "borderBottomRightRadius") == "0px" &&
    style.("Notice", "borderTopWidth") == "0px" && style.("Notice", "paddingTop") == "32px"
end
expect("its surface runs on 48px below the window, in the sheet's own colour") do
  style.("Notice", "height", "::after") == "48px" && style.("Notice", "backgroundColor", "::after") == style.("Notice", "backgroundColor") &&
    style.("Notice", "overflowY") == "visible"
end
expect("its handle is the 80 by 6 pill, 12px from the top") do
  read.("Notice", "((handle) => { const pill = getComputedStyle(handle, '::after'); const b = handle.getBoundingClientRect(); " \
                  "return pill.width === '80px' && pill.height === '6px' && Math.round(b.top + b.height / 2 - 3 - sheet.getBoundingClientRect().top) === 12 })" \
                  "(sheet.querySelector('#{grip}'))")
end

from = grab.("Notice")
pull.(from, -100)
expect("under reduced motion a drag up against the open edge moves nothing") { box.("Notice")["top"] == rest["top"] }
@page.mouse.up
wait 0.3
expect("and the sheet is still open, its step back left out of what it eases") do
  open.("Notice") && style.("Notice", "transitionProperty") == "transform, opacity"
end

from = grab.("Notice")
pull.(from, (rest["height"] * 0.7).round)
expect("a drag down from the handle carries the sheet with the pointer") do
  read.("Notice", "sheet.hasAttribute('data-swiping')") && (box.("Notice")["top"] - rest["top"] - (rest["height"] * 0.7).round).abs <= 2
end
@page.mouse.up
wait 0.8
expect("released past half its height, it closes") { !open.("Notice") }

# The give, with motion on.
motion.("no-preference")
click text: "Open sheet"
wait 0.9
from = grab.("Notice")
pull.(from, -100)
given = box.("Notice")
note "the sheet pulled 100px up", given
expect("a drag 100px up against the open edge gives 10px, the square root, and leaves the backdrop alone") do
  rest["top"] - given["top"] == 10 && read.("Notice", "sheet.style.getPropertyValue('--drawer-swipe-movement-y')") == "-10px" &&
    read.("Notice", "sheet.style.getPropertyValue('--drawer-swipe-progress')") == "0"
end
expect("no gap opens under it: the continued surface reaches below the window") do
  given["bottom"] == 10 && style.("Notice", "height", "::after").to_f > given["bottom"]
end
@page.mouse.up
wait 0.9
expect("let go, it springs back and stays open") { open.("Notice") && box.("Notice") == rest && !read.("Notice", "sheet.hasAttribute('data-swiping')") }
expect("with motion on, the step back eases with the drawer's own slide") { style.("Notice", "transitionProperty") == "transform, opacity, scale" }
press "Escape"
wait 0.8
expect("Escape closes it and focus returns to its trigger") { !open.("Notice") && active.to_s.include?("Open sheet") }
motion.("reduce")

snap_handle = "#{sheets}[data-snap-points] > [data-slot=\"drawer-swipe-handle\"]"
click text: "Open with snap points"
wait 0.8
expect("the drawer with snap points opens at its first point") { open.("Directions") && read.("Directions", "sheet.getAttribute('data-snap-index')") == "0" }
first = box.("Directions")
note "the sheet at its first point", first
expect("half of it is lowered out of the window") { (first["bottom"] + first["height"] / 2.0).abs < 2 }
expect("the backdrop is hidden there") { style.("Directions", "opacity", "::backdrop") == "0" }

click snap_handle
wait 0.8
full = box.("Directions")
note "the sheet at its last point", full
expect("the handle raises the sheet to its last point, all of it in view, on the bottom edge") do
  read.("Directions", "sheet.getAttribute('data-snap-index')") == "1" && full["bottom"].zero? && full["top"] >= 32
end
expect("the backdrop shows there, 40 percent black") do
  style.("Directions", "opacity", "::backdrop") == "1" && style.("Directions", "backgroundColor", "::backdrop") == dim
end

click snap_handle
wait 0.8
expect("a second press takes it back to the first point, and the backdrop away") do
  read.("Directions", "sheet.getAttribute('data-snap-index')") == "0" && style.("Directions", "opacity", "::backdrop") == "0"
end

# A sheet with snap points as the one below, resting at its first point.
# The plain sheet opened from it stands where it would stand alone (Poetry
# once lowered it by the offset of the sheet it sits in, out of the
# window), and the one below steps back about the place it rests at.
click text: "Route options"
wait 0.8
route = box.("Route options")
lowered = box.("Directions")
note "Route options over Directions at its first point", [ route, lowered ]
expect("a plain sheet opened from the one at its first point stands on the bottom edge, all of it in view") do
  open.("Route options") && route["bottom"].zero? && route["top"] >= 32 && style.("Route options", "transform") == "matrix(1, 0, 0, 1, 0, 0)"
end
expect("the one below keeps its point and steps back from there: 1000/1120 of its size, 16px up") do
  read.("Directions", "sheet.getAttribute('data-snap-index')") == "0" && style.("Directions", "scale") == "0.8929" &&
    (first["top"] - lowered["top"] - 16).abs <= 1 && (lowered["width"] - first["width"] * 0.8929).abs <= 1
end
expect("neither dims the page there: the one below shows its backdrop at its last point only") do
  style.("Directions", "opacity", "::backdrop") == "0" && style.("Route options", "backgroundColor", "::backdrop") == "rgba(0, 0, 0, 0)"
end
press "Escape"
wait 0.8
expect("Escape closes the sheet in front alone, and the one below stands at its first point as it did") do
  !open.("Route options") && open.("Directions") && style.("Directions", "scale") == "none" && box.("Directions") == first &&
    active.to_s.include?("Route options")
end
press "Escape"
wait 0.8
expect("Escape closes the drawer and focus returns to its trigger") { !open.("Directions") && active.to_s.include?("Open with snap points") }

# The stack: Settings, Account inside it, Advanced inside that.
click text: "Settings"
wait 0.8
alone = box.("Settings")
note "Settings alone", alone
expect("a sheet with nothing over it stands at its full size, with its handle") do
  style.("Settings", "scale") == "none" && handle_opacity.("Settings") == "1"
end

click text: "Account"
wait 0.8
under_one = box.("Settings")
note "Settings under Account", under_one
expect("Account opens over Settings, which steps back to 1000/1120 of its size and rises 16px") do
  open.("Account") && open.("Settings") && style.("Settings", "scale") == "0.8929" &&
    (alone["top"] - under_one["top"] - 16).abs <= 1 && (under_one["width"] - alone["width"] * 0.8929).abs <= 1
end
expect("the sheet in front is not scaled with it") { style.("Account", "scale") == "none" && box.("Account")["width"] == alone["width"] }
expect("the handle of the sheet below fades") { handle_opacity.("Settings") == "0" && handle_opacity.("Account") == "1" }
expect("only the bottom-most sheet dims the page") do
  style.("Settings", "backgroundColor", "::backdrop") == dim && style.("Account", "backgroundColor", "::backdrop") == "rgba(0, 0, 0, 0)"
end

click text: "Advanced"
wait 0.8
under_two = box.("Settings")
note "Settings under Account and Advanced", under_two
expect("a third sheet sends the first back another step, 30px up, and the second to the first step") do
  open.("Advanced") && style.("Settings", "scale") == "0.7972" && (alone["top"] - under_two["top"] - 30).abs <= 1 &&
    style.("Account", "scale") == "0.8929" && style.("Advanced", "scale") == "none"
end
shot "stack"
expect("the hairline round each sheet is 6 percent of the foreground, over a 12 percent shadow") do
  style.("Advanced", "boxShadow").match?(%r{/ 0\.06\) 0px 0px 0px 1px, .+/ 0\.12\) 0px 8px 20px})
end
js("document.documentElement.classList.add('dark')")
expect("in the dark scheme they are 20 and 50 percent, as the original's: the line is what tells stacked sheets apart") do
  style.("Advanced", "boxShadow").match?(%r{/ 0\.2\) 0px 0px 0px 1px, .+/ 0\.5\) 0px 8px 20px})
end
js("document.documentElement.classList.remove('dark')")

press "Escape"
wait 0.8
expect("Escape closes the sheet in front alone, and focus returns to the button that opened it") do
  !open.("Advanced") && open.("Account") && open.("Settings") && active.to_s.include?("Advanced")
end
expect("the two below come forward a step") { style.("Account", "scale") == "none" && style.("Settings", "scale") == "0.8929" }

from = grab.("Account")
pull.(from, (box.("Account")["height"] * 0.7).round)
@page.mouse.up
wait 0.8
expect("a swipe down closes the sheet in front alone, and the one below stands forward with its handle") do
  !open.("Account") && open.("Settings") && style.("Settings", "scale") == "none" && box.("Settings") == alone &&
    handle_opacity.("Settings") == "1"
end

click text: "Account"
wait 0.8
@page.mouse.click(x: 12, y: 12)
wait 0.8
expect("a click outside closes the sheet in front alone") { !open.("Account") && open.("Settings") && style.("Settings", "scale") == "none" }
press "Escape"
wait 0.8
expect("Escape closes the last sheet") { !open.("Settings") }

# Poetry's sheet in the same look: no gesture, off the edge.
plain = "document.querySelector('[data-slot=\"sheet-content\"].react-aria-css-sheet')"
click text: "Open without the swipe"
wait 0.6
expect("the plain sheet opens over the same backdrop, floating 8px off the bottom edge") do
  js("((sheet) => sheet.open && getComputedStyle(sheet, '::backdrop').backgroundColor === '#{dim}' && " \
     "Math.round(innerHeight - sheet.getBoundingClientRect().bottom) === 8)(#{plain})")
end
press "Escape"
wait 0.6
expect("Escape closes it") { !js("#{plain}.open") }
