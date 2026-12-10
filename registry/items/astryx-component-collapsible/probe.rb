# frozen_string_literal: true

# Each row is a standalone disclosure drawn as a flat row. General opens and
# closes on a click, its trailing chevron turning a half turn; Build cache
# opens and closes from the keyboard, its leading chevron turning a quarter
# turn; a press paints the row and a hover does not; Audit log is disabled.
trigger = ->(label) { %(Array.from(document.querySelectorAll('[data-slot="collapsible-trigger"]')).find((element) => element.textContent.trim() === #{label.to_json})) }
panel = ->(label) { %(document.getElementById(#{trigger.call(label)}.getAttribute("aria-controls"))) }
open = ->(label) { js(%(#{trigger.call(label)}.getAttribute("aria-expanded") === "true" && !#{panel.call(label)}.hidden)) }
closed = ->(label) { js(%(#{trigger.call(label)}.getAttribute("aria-expanded") === "false" && #{panel.call(label)}.hidden)) }
# The chevron's computed turn in whole degrees, read from its transform.
turn = lambda do |label|
  js(%(((matrix) => Math.round(Math.atan2(matrix.b, matrix.a) * 180 / Math.PI))(new DOMMatrix(getComputedStyle(#{trigger.call(label)}.querySelector("svg")).transform))))
end
style = ->(label, property) { js(%(getComputedStyle(#{trigger.call(label)})[#{property.to_json}])) }
transparent = "rgba(0, 0, 0, 0)"

expect("at rest General is closed and Notifications open, as the server drew them") do
  closed.call("General") && open.call("Notifications")
end
expect("an open row's chevron is turned a half turn, a closed one's not at all") do
  turn.call("Notifications").abs == 180 && turn.call("General").zero?
end
expect("at rest a trigger paints no background, border or shadow") do
  style.call("General", "backgroundColor") == transparent && style.call("General", "borderTopWidth") == "0px" &&
    style.call("General", "boxShadow") == "none"
end
expect("the trigger's type is the original's large step, 17px semibold") do
  style.call("Deployment details", "fontSize") == "17px" && style.call("Deployment details", "fontWeight") == "600"
end
expect("and a card row's label takes the body step, 14px") do
  js(%(getComputedStyle(#{trigger.call("General")}.querySelector("span span")).fontSize)) == "14px"
end
expect("a row is as tall as its 17px chevron, the label's leading trimmed") do
  js(%(#{trigger.call("General")}.getBoundingClientRect().height)).round == 17
end
expect("the chevron is the secondary text colour") do
  js(%(getComputedStyle(#{trigger.call("General")}.querySelector("svg")).color)) ==
    js(%(getComputedStyle(#{panel.call("Notifications")}.querySelector("p")).color))
end

hover text: "General"
expect("a hover paints no fill") { style.call("General", "backgroundColor") == transparent }

click text: "General"
expect("a click on General opens it") { open.call("General") }
expect("and turns its chevron a half turn") { turn.call("General").abs == 180 }
click text: "General"
expect("a second click closes it") { closed.call("General") }
expect("and turns its chevron back") { turn.call("General").zero? }

at = js(%(((box) => [box.x + box.width / 2, box.y + box.height / 2])(#{trigger.call("Privacy")}.getBoundingClientRect())))
@page.mouse.move(x: at[0], y: at[1])
sleep 0.15
@page.mouse.down
sleep 0.1
pressed = style.call("Privacy", "backgroundColor")
@page.mouse.up
sleep 0.2
expect("held down, the row paints the pressed overlay") { pressed != transparent }
expect("and released, it opens Privacy") { open.call("Privacy") }

js(%(#{trigger.call("Build cache")}.focus()))
press "Enter"
expect("Enter on the focused Build cache opens it") { open.call("Build cache") }
expect("and turns its leading chevron a quarter turn") { turn.call("Build cache") == 90 }
press " "
expect("Space closes it again") { closed.call("Build cache") && turn.call("Build cache").zero? }
expect("the keyboard's focus draws a 2px ring 3px off the row") do
  js(%(document.activeElement === #{trigger.call("Build cache")} && document.activeElement.matches(":focus-visible"))) &&
    style.call("Build cache", "outlineStyle") == "solid" && style.call("Build cache", "outlineWidth") == "2px" &&
    style.call("Build cache", "outlineOffset") == "3px"
end

click text: "Audit log"
expect("the disabled Audit log does not open") { closed.call("Audit log") }
expect("and is dimmed to half") { style.call("Audit log", "opacity") == "0.5" }
