# frozen_string_literal: true

# A right-click on a surface opens the menu at the pointer on the original's
# surface: 4px padding, no border, the container corner, the low shadow, at
# least 160px wide, rows 2px apart. Arrows move the highlight, the highlighted
# row takes the tint, Delete is red, and Escape closes the menu. Checkbox and
# radio rows draw the 24px markers and keep the menu open, a disabled row does
# nothing, a sub-menu opens beside its row, and a row with a description is 52px.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

surface = ->(menu) { %(document.querySelector("##{menu} [data-slot='context-menu-trigger']")) }
panel = ->(menu) { %(document.getElementById(#{surface.call(menu)}.getAttribute("aria-controls"))) }
open = ->(menu) { js(%(!#{panel.call(menu)}.hidden && #{panel.call(menu)}.hasAttribute("data-open"))) }
closed = ->(menu) { js(%(#{panel.call(menu)}.hidden)) }
row = ->(menu, words) { %(Array.from(#{panel.call(menu)}.querySelectorAll('[role^="menuitem"]')).find((element) => element.textContent.trim().startsWith(#{words.to_json}))) }
css = ->(element, property) { js(%(getComputedStyle(#{element}).getPropertyValue(#{property.to_json}))) }
height = ->(element) { js(%(#{element}.getBoundingClientRect().height)) }
token = lambda do |name|
  js(%((() => { const probe = document.createElement("i"); probe.style.color = "var(#{name})"; document.body.append(probe);
    const color = getComputedStyle(probe).color; probe.remove(); return color; })()))
end
# A right-click at a point inside the surface.
right_click = lambda do |menu, dx = 40, dy = 40|
  js(%(void #{surface.call(menu)}.scrollIntoView({ block: "center" })))
  sleep 0.3
  js(%((() => { const surface = #{surface.call(menu)}; const box = surface.getBoundingClientRect();
    surface.dispatchEvent(new MouseEvent("contextmenu", { bubbles: true, cancelable: true, clientX: box.left + #{dx}, clientY: box.top + #{dy}, button: 2 })); })()))
end

basic = "astryx-component-context-menu-basic"
rows = "astryx-component-context-menu-rows"
heading = "astryx-component-context-menu-heading"
settings = "astryx-component-context-menu-settings"
primary = token.call("--primary")

expect("every menu starts closed") { [ basic, rows, heading, settings ].all? { |menu| closed.call(menu) } }
right_click.call(basic)
expect("a right-click opens the menu, its panel moved out to the end of the page") do
  soon.call { open.call(basic) && js(%(!document.getElementById(#{basic.to_json}).contains(#{panel.call(basic)}))) }
end
expect("the panel is the popover surface: 4px padding, no border, the container corner, the low shadow") do
  css.call(panel.call(basic), "padding-top") == "4px" && css.call(panel.call(basic), "border-top-width") == "0px" &&
    css.call(panel.call(basic), "border-top-left-radius").to_f >= 12 && css.call(panel.call(basic), "box-shadow").include?("8px") &&
    css.call(panel.call(basic), "background-color") == token.call("--popover")
end
expect("it is at least 160px wide, its rows 2px apart") do
  js(%(#{panel.call(basic)}.getBoundingClientRect().width >= 160)) && css.call(panel.call(basic), "row-gap") == "2px"
end
expect("it opens at the pointer, to its right and below") do
  js(%((() => { const s = #{surface.call(basic)}.getBoundingClientRect(); const p = #{panel.call(basic)}.getBoundingClientRect();
    return Math.abs(p.left - (s.left + 40)) < 12 && Math.abs(p.top - (s.top + 40)) < 12; })()))
end
expect("an action row is 32px tall, its corner the panel's less 4px") do
  height.call(row.call(basic, "Cut")) == 32 &&
    css.call(row.call(basic, "Cut"), "border-top-left-radius").to_f == css.call(panel.call(basic), "border-top-left-radius").to_f - 4
end
expect("an open moves focus into the panel") { soon.call { js(%(#{panel.call(basic)}.contains(document.activeElement))) } }
js(%(#{row.call(basic, "Cut")}.focus()))
press "ArrowDown"
expect("ArrowDown moves the highlight to Copy") { soon.call { js(%(document.activeElement === #{row.call(basic, "Copy")})) } }
expect("the highlighted row takes the focus tint") { soon.call { css.call(row.call(basic, "Copy"), "background-color") != "rgba(0, 0, 0, 0)" } }
press "ArrowUp"
expect("ArrowUp moves it back to Cut") { soon.call { js(%(document.activeElement === #{row.call(basic, "Cut")})) } }
press "Escape"
expect("Escape closes the menu") { soon.call { closed.call(basic) } }

right_click.call(basic, 80, 60)
expect("a second right-click opens it again") { soon.call { open.call(basic) } }
press "Escape"
expect("and Escape closes it") { soon.call { closed.call(basic) } }

right_click.call(rows)
expect("the rows menu opens") { soon.call { open.call(rows) } }
expect("a row with a description is 52px: the 14px label over the muted 12px description") do
  description = %(#{panel.call(rows)}.querySelector(".astryx-component-context-menu-description"))
  height.call(row.call(rows, "Rename")) == 52 && css.call(description, "font-size") == "12px" &&
    css.call(description, "color") == token.call("--muted-foreground")
end
expect("a row's icon is 16px at the 1.5 stroke") do
  icon = %(#{row.call(rows, "Rename")}.querySelector("svg"))
  height.call(icon) == 16 && css.call(icon, "stroke-width") == "1.5px"
end
expect("the destructive row is in the destructive colour") { css.call(row.call(rows, "Delete"), "color") == token.call("--destructive") }
press "Escape"
expect("Escape closes the rows menu") { soon.call { closed.call(rows) } }

right_click.call(heading)
expect("the heading menu opens") { soon.call { open.call(heading) } }
label = %(#{panel.call(heading)}.querySelector('[data-slot="context-menu-label"]'))
expect("a group's heading is the muted 12px type") do
  css.call(label, "font-size") == "12px" && css.call(label, "color") == token.call("--muted-foreground") && height.call(label) == 28
end
expect("a disabled row is dimmed to half") { css.call(row.call(heading, "Paste"), "opacity") == "0.5" }
js(%(#{row.call(heading, "Paste")}.click()))
expect("clicking a disabled row does nothing: the menu stays open") { stays.call { open.call(heading) } }
expect("a shortcut hint is muted") do
  css.call(%(#{row.call(heading, "Cut")}.querySelector('[data-slot="context-menu-shortcut"]')), "color") == token.call("--muted-foreground")
end
sub_trigger = %(#{panel.call(heading)}.querySelector('[data-slot="context-menu-sub-trigger"]'))
sub_panel = %(document.getElementById(#{sub_trigger}.getAttribute("aria-controls")))
click text: "More tools"
expect("More tools opens its flyout, the same surface") do
  soon.call { js(%(!#{sub_panel}.hidden)) && css.call(sub_panel, "padding-top") == "4px" && js(%(#{sub_panel}.getBoundingClientRect().width >= 160)) }
end
press "Escape"
press "Escape"
expect("Escape closes the flyout and the menu") { soon.call { closed.call(heading) } }

right_click.call(settings)
expect("the settings menu opens") { soon.call { open.call(settings) } }
expect("a checkbox and a radio row are 40px tall with a 24px marker") do
  marker = ->(words) { %(#{row.call(settings, words)}.querySelector('[data-slot$="-item-indicator"]')) }
  height.call(row.call(settings, "Notify")) == 40 && height.call(row.call(settings, "Fast")) == 40 &&
    height.call(marker.call("Notify")) == 24 && height.call(marker.call("Fast")) == 24
end
expect("checked markers are filled with the primary colour, unchecked ones are not") do
  marker = ->(words) { %(#{row.call(settings, words)}.querySelector('[data-slot$="-item-indicator"]')) }
  css.call(marker.call("Notify"), "background-color") == primary && css.call(marker.call("Balanced"), "background-color") == primary &&
    css.call(marker.call("Retry"), "background-color") != primary && css.call(marker.call("Fast"), "background-color") != primary
end
js(%(#{row.call(settings, "Retry")}.click()))
expect("a checkbox row toggles on and the menu stays open") do
  soon.call { js(%(#{row.call(settings, "Retry")}.getAttribute("aria-checked") === "true")) } && stays.call { open.call(settings) }
end
js(%(#{row.call(settings, "Fast")}.click()))
expect("a radio row moves the mark") do
  soon.call { js(%(#{row.call(settings, "Fast")}.getAttribute("aria-checked") === "true" && #{row.call(settings, "Balanced")}.getAttribute("aria-checked") === "false")) }
end
press "Escape"
expect("Escape closes it") { soon.call { closed.call(settings) } }
