# frozen_string_literal: true

# Run settings arrives open as the server drew it, on the original's surface:
# 4px of padding, the container corner, the low shadow, rows 2px apart, its
# radio and checkbox rows 40px tall with 24px markers filled when checked.
# Arrows move the highlight and Escape closes a menu and returns focus to its
# trigger. Actions opens from the keyboard (Enter and ArrowDown) and on a
# click, its rows are 32px with the panel's corner less its padding, focus
# paints the tint, and Delete is red. A checkbox row toggles its mark and a
# radio row moves the mark, both keeping the menu open. A disabled row does
# nothing when clicked. A sub-menu opens beside its row, at least 160px wide.
# A small trigger's menu, and its flyout, take the small rows and markers,
# and a plain rule sits with no margin.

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

trigger = ->(menu) { %(document.querySelector("##{menu} [data-slot='dropdown-menu-trigger']")) }
panel = ->(menu) { %(document.getElementById(#{trigger.call(menu)}.getAttribute("aria-controls"))) }
open = ->(menu) { js(%(#{trigger.call(menu)}.getAttribute("aria-expanded") === "true" && !#{panel.call(menu)}.hidden)) }
closed = ->(menu) { js(%(#{trigger.call(menu)}.getAttribute("aria-expanded") === "false" && #{panel.call(menu)}.hidden)) }
row = ->(menu, words) { %(Array.from(#{panel.call(menu)}.querySelectorAll('[role^="menuitem"]')).find((element) => element.textContent.trim() === #{words.to_json})) }
css = ->(element, property) { js(%(getComputedStyle(#{element}).getPropertyValue(#{property.to_json}))) }
height = ->(element) { js(%(#{element}.getBoundingClientRect().height)) }
token = lambda do |name|
  js(%((() => { const probe = document.createElement("i"); probe.style.color = "var(#{name})"; document.body.append(probe);
    const color = getComputedStyle(probe).color; probe.remove(); return color; })()))
end
# The pointer rests in the window's far corner, so a panel that opens under
# where it last clicked does not take the highlight from the keyboard.
park = lambda do
  corner = js("[innerWidth - 4, innerHeight - 4]")
  @page.mouse.move(x: corner[0], y: corner[1])
  sleep 0.2
end
on_trigger = lambda do |menu|
  park.call
  js(%(void #{trigger.call(menu)}.scrollIntoView({ block: "center" })))
  sleep 0.3
  js(%(#{trigger.call(menu)}.focus()))
end
holds_focus = ->(menu) { js(%(document.activeElement === #{trigger.call(menu)})) }
marker = ->(menu, words) { %(#{row.call(menu, words)}.querySelector('[data-slot$="-item-indicator"]')) }

settings = "astryx-component-dropdown-menu-settings"
actions = "astryx-component-dropdown-menu-actions"
team = "astryx-component-dropdown-menu-team"
submenu = "astryx-component-dropdown-menu-submenu"
primary = token.call("--primary")

expect("Run settings arrives open, its panel moved out to the end of the page") do
  soon.call { open.call(settings) && js(%(!document.getElementById(#{settings.to_json}).contains(#{panel.call(settings)}))) }
end
expect("the other menus start closed") { [ actions, team, submenu ].all? { |menu| closed.call(menu) } }
expect("the panel is the popover surface: 4px padding, no border, the container corner, the low shadow") do
  css.call(panel.call(settings), "padding-top") == "4px" && css.call(panel.call(settings), "border-top-width") == "0px" &&
    css.call(panel.call(settings), "border-top-left-radius").to_f >= 12 && css.call(panel.call(settings), "box-shadow").include?("8px")
end
expect("its rows stack 2px apart in a column") do
  css.call(panel.call(settings), "display") == "flex" && css.call(panel.call(settings), "row-gap") == "2px"
end
expect("a radio and a checkbox row are 40px tall with a 24px marker") do
  height.call(row.call(settings, "Fast")) == 40 && height.call(row.call(settings, "Notify me")) == 40 &&
    height.call(marker.call(settings, "Fast")) == 24 && height.call(marker.call(settings, "Retry on failure")) == 24
end
expect("checked markers are filled with the primary colour, unchecked ones are edged and empty") do
  css.call(marker.call(settings, "Balanced"), "background-color") == primary &&
    css.call(marker.call(settings, "Notify me"), "background-color") == primary &&
    css.call(marker.call(settings, "Fast"), "background-color") != primary &&
    css.call(marker.call(settings, "Retry on failure"), "border-top-width") == "1px"
end
expect("a group's heading is the muted 12px type") do
  heading = %(#{panel.call(settings)}.querySelector('[data-slot="dropdown-menu-label"]'))
  css.call(heading, "font-size") == "12px" && height.call(heading) == 28
end
expect("a trigger is the original's 32px secondary button; the icon trigger a 32px square") do
  height.call(trigger.call(actions)) == 32 &&
    js(%((() => { const icon = document.querySelector('[data-slot="dropdown-menu-trigger"][data-size="icon"]').getBoundingClientRect(); return icon.width === 32 && icon.height === 32; })()))
end
expect("the trigger's chevron is 16px at the 1.5 stroke") do
  chevron = %(#{trigger.call(actions)}.querySelector("svg"))
  height.call(chevron) == 16 && css.call(chevron, "stroke-width") == "1.5px"
end
note "the panel's corner and a row's corner", [ css.call(panel.call(settings), "border-top-left-radius"), css.call(row.call(settings, "Fast"), "border-top-left-radius") ]

js(%(#{row.call(settings, "Fast")}.focus()))
press "ArrowDown"
expect("ArrowDown moves the highlight to the next row") { soon.call { js(%(document.activeElement === #{row.call(settings, "Balanced")})) } }
expect("the highlighted row takes the focus tint") { soon.call { css.call(row.call(settings, "Balanced"), "background-color") != "rgba(0, 0, 0, 0)" } }
press "Escape"
expect("Escape closes the open menu") { soon.call { closed.call(settings) } }
note "what holds focus once the server-open menu closes", active

click "##{settings} [data-slot='dropdown-menu-trigger']"
expect("a click opens Run settings again") { soon.call { open.call(settings) } }
expect("its trigger keeps the pressed tint while open") { css.call(trigger.call(settings), "background-image").include?("gradient") }
click text: "Retry on failure"
expect("a checkbox row toggles its mark on") do
  soon.call { js(%(#{row.call(settings, "Retry on failure")}.getAttribute("aria-checked") === "true")) && css.call(marker.call(settings, "Retry on failure"), "background-color") == primary }
end
expect("the menu stays open after a checkbox row") { stays.call { open.call(settings) } }
click text: "Fast"
expect("a radio row moves the mark") do
  soon.call do
    js(%(#{row.call(settings, "Fast")}.getAttribute("aria-checked") === "true" && #{row.call(settings, "Balanced")}.getAttribute("aria-checked") === "false"))
  end
end
expect("Balanced's marker empties") { soon.call { css.call(marker.call(settings, "Balanced"), "background-color") != primary } }
press "Escape"
expect("Escape closes it") { soon.call { closed.call(settings) } }
expect("focus returns to its trigger") { soon.call { holds_focus.call(settings) } }

on_trigger.call(actions)
press "Enter"
expect("Enter on the focused trigger opens Actions") { soon.call { open.call(actions) } }
expect("a keyboard open highlights the first row") { soon.call { js(%(document.activeElement === #{row.call(actions, "Edit")})) } }
press "ArrowDown"
expect("ArrowDown moves to Duplicate") { soon.call { js(%(document.activeElement === #{row.call(actions, "Duplicate")})) } }
expect("an action row is 32px tall, its corner the panel's less 4px") do
  height.call(row.call(actions, "Edit")) == 32 &&
    css.call(row.call(actions, "Edit"), "border-top-left-radius").to_f == css.call(panel.call(actions), "border-top-left-radius").to_f - 4
end
expect("the panel is never narrower than its trigger") do
  js(%(#{panel.call(actions)}.getBoundingClientRect().width >= #{trigger.call(actions)}.getBoundingClientRect().width))
end
expect("Delete is in the destructive colour") { css.call(row.call(actions, "Delete"), "color") == token.call("--destructive") }
press "Escape"
expect("Escape closes Actions") { soon.call { closed.call(actions) } }
expect("focus returns to the Actions trigger") { soon.call { holds_focus.call(actions) } }

on_trigger.call(actions)
press "ArrowDown"
expect("ArrowDown on the trigger opens it too") { soon.call { open.call(actions) } }
press "Escape"
expect("and Escape closes it") { soon.call { closed.call(actions) } }

click "##{actions} [data-slot='dropdown-menu-trigger']"
expect("a click opens Actions") { soon.call { open.call(actions) } }
hover text: "Move to folder"
expect("the pointer moves the highlight to the row under it") { soon.call { js(%(document.activeElement === #{row.call(actions, "Move to folder")})) } }
press "Escape"
expect("Escape closes it after a click") { soon.call { closed.call(actions) } }

click "##{team} [data-slot='dropdown-menu-trigger']"
expect("Manage team opens") { soon.call { open.call(team) } }
expect("a disabled row is dimmed to half") { css.call(row.call(team, "Transfer ownership"), "opacity") == "0.5" }
click text: "Transfer ownership"
expect("clicking a disabled row does nothing: the menu stays open") { stays.call { open.call(team) } }
press "Escape"
expect("Escape closes Manage team") { soon.call { closed.call(team) } }

click "##{submenu} [data-slot='dropdown-menu-trigger']"
expect("the sub-menu's menu opens") { soon.call { open.call(submenu) } }
sub_trigger = %(#{panel.call(submenu)}.querySelector('[data-slot="dropdown-menu-sub-trigger"]'))
sub_panel = %(document.getElementById(#{sub_trigger}.getAttribute("aria-controls")))
click text: "Move to"
expect("Move to opens its flyout") { soon.call { js(%(#{sub_trigger}.getAttribute("aria-expanded") === "true" && !#{sub_panel}.hidden)) } }
expect("the flyout is the same surface, at least 160px wide, 4px out from its row with their tops level") do
  soon.call do
    css.call(sub_panel, "padding-top") == "4px" && js(%(#{sub_panel}.getBoundingClientRect().width >= 160)) &&
      js(%(Math.abs(#{sub_panel}.getBoundingClientRect().left - #{sub_trigger}.getBoundingClientRect().right - 4) < 1 &&
        Math.abs(#{sub_panel}.getBoundingClientRect().top - #{sub_trigger}.getBoundingClientRect().top) < 1))
  end
end
expect("its row stays tinted while the flyout is open") { css.call(sub_trigger, "background-color") != "rgba(0, 0, 0, 0)" }
press "Escape"
press "Escape"
expect("Escape closes the flyout and the menu") { soon.call { closed.call(submenu) } }

described = %(document.getElementById(document.querySelectorAll('[data-slot="dropdown-menu-trigger"]')[7].getAttribute("aria-controls")))
click '[data-slot="dropdown-menu-trigger"]', nth: 7
expect("the descriptions menu opens") { soon.call { js(%(!#{described}.hidden)) } }
expect("a row with a description is 52px: the 14px label over the muted 12px description") do
  description = %(#{described}.querySelector(".astryx-component-dropdown-menu-description"))
  height.call(%(#{described}.querySelector('[role="menuitem"]'))) == 52 && css.call(description, "font-size") == "12px" &&
    css.call(description, "color") == token.call("--muted-foreground")
end
press "Escape"
expect("Escape closes the descriptions menu") { soon.call { js(%(#{described}.hidden)) } }

# A small trigger's menu takes the small rows, as the original's menu takes
# its button's size: action and sub-menu rows 4px by 8px (28px), checkbox
# and radio rows 36px with a 20px marker, a 12px check and an 8px dot; its
# flyout the same. A plain rule has no margin, 2px from the rows either
# side; with_separator keeps its 4px.
small = "astryx-component-dropdown-menu-small"
leads = ->(menu, words) { %(Array.from(#{panel.call(menu)}.querySelectorAll('[role^="menuitem"]')).find((element) => element.textContent.trim().startsWith(#{words.to_json}))) }
rules = ->(menu) { %(#{panel.call(menu)}.querySelectorAll('[data-slot="dropdown-menu-separator"]')) }
expect("the small trigger is the original's 28px button") { height.call(trigger.call(small)) == 28 }
expect("its panel carries the small class beside the restyle's") do
  js(%(#{panel.call(small)}.classList.contains("astryx-component-dropdown-menu") && #{panel.call(small)}.classList.contains("astryx-component-dropdown-menu-sm")))
end
click "##{small} [data-slot='dropdown-menu-trigger']"
expect("the small menu opens") { soon.call { open.call(small) } }
expect("its rows fit under the 300px cap with no scrolling") do
  js(%(#{panel.call(small)}.scrollHeight <= #{panel.call(small)}.clientHeight && #{panel.call(small)}.getBoundingClientRect().height <= 300))
end
expect("a small action row is 28px tall, 4px by 8px") do
  soon.call { height.call(leads.call(small, "Undo")) == 28 } &&
    css.call(leads.call(small, "Undo"), "padding-top") == "4px" && css.call(leads.call(small, "Undo"), "padding-bottom") == "4px" &&
    css.call(leads.call(small, "Undo"), "padding-left") == "8px" && css.call(leads.call(small, "Undo"), "padding-right") == "8px"
end
expect("a small sub-menu row is 28px too") { height.call(leads.call(small, "Find")) == 28 }
expect("a small checkbox row is 36px with a 20px box and a 12px check") do
  box = marker.call(small, "Word wrap")
  height.call(row.call(small, "Word wrap")) == 36 && height.call(box) == 20 && js(%(#{box}.getBoundingClientRect().width)) == 20 &&
    height.call(%(#{box}.querySelector("svg"))) == 12
end
expect("a small radio row's circle is 20px with an 8px dot when chosen") do
  circle = marker.call(small, "Indent with spaces")
  height.call(circle) == 20 && js(%(getComputedStyle(#{circle}, "::after").width)) == "8px"
end
expect("the plain rule has no margin: 2px from the rows on either side") do
  js(%((() => { const rule = #{rules.call(small)}[0]; const box = rule.getBoundingClientRect();
    const above = rule.previousElementSibling.getBoundingClientRect(); const below = rule.nextElementSibling.getBoundingClientRect();
    return getComputedStyle(rule).marginTop === "0px" && getComputedStyle(rule).marginBottom === "0px" &&
      Math.abs(box.top - above.bottom - 2) < 0.5 && Math.abs(below.top - box.bottom - 2) < 0.5; })()))
end
expect("with_separator keeps its 4px above and below") do
  js(%((() => { const rule = getComputedStyle(#{rules.call(small)}[1]); return rule.marginTop === "4px" && rule.marginBottom === "4px"; })()))
end
small_sub = %(#{panel.call(small)}.querySelector('[data-slot="dropdown-menu-sub-trigger"]'))
small_flyout = %(document.getElementById(#{small_sub}.getAttribute("aria-controls")))
click text: "Find"
expect("Find opens its flyout") { soon.call { js(%(#{small_sub}.getAttribute("aria-expanded") === "true" && !#{small_flyout}.hidden)) } }
expect("the flyout's rows are small too") do
  soon.call { js(%(Array.from(#{small_flyout}.querySelectorAll('[role="menuitem"]')).every((item) => item.getBoundingClientRect().height === 28))) }
end
press "Escape"
press "Escape"
expect("Escape closes the small menu") { soon.call { closed.call(small) } }
expect("a default menu's action row stays 32px") do
  click "##{actions} [data-slot='dropdown-menu-trigger']"
  held = soon.call { open.call(actions) && height.call(row.call(actions, "Edit")) == 32 }
  press "Escape"
  held && soon.call { closed.call(actions) }
end
