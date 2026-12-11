# frozen_string_literal: true

# A click opens the menu with its rows, Escape closes it and returns focus
# to the button, Enter and ArrowDown open it from the keyboard. Hovering the
# button shows its name in a tooltip, and so does focusing it by keyboard;
# the tooltip is gone while the menu is open and does not return for the
# focus a mouse choice hands back. A disabled menu opens nothing.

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

more = %(button[aria-label="More options"])
files = %(button[aria-label="File actions"])
locked = %(button[aria-label="Locked actions"])
el = ->(selector) { %(document.querySelector(#{selector.to_json})) }
expanded = ->(selector) { js(%(#{el.(selector)}.getAttribute("aria-expanded"))) }
panel = ->(selector) { %(document.getElementById(#{el.(selector)}.getAttribute("aria-controls"))) }
rows = ->(selector) { js(%([...#{panel.(selector)}.querySelectorAll('[role="menuitem"]')].map((row) => row.textContent.trim()))) }
# The tooltip's words while it is open, or nil.
tip = lambda do
  js(%((() => { const bubble = [...document.querySelectorAll('[role="tooltip"]')].find((b) => b.hasAttribute("data-open") && !b.hidden); return bubble && bubble.textContent.trim() })()))
end
park = lambda do
  corner = js("[innerWidth - 4, innerHeight - 4]")
  @page.mouse.move(x: corner[0], y: corner[1])
  sleep 0.3
end
into_view = ->(selector) { js(%(void #{el.(selector)}.scrollIntoView({ block: "center" }))); sleep 0.3 }

expect("the trigger is a button named More options, with a menu popup") do
  js(%((() => { const b = #{el.(more)}; return b.tagName === "BUTTON" && b.getAttribute("aria-haspopup") === "menu" && b.getAttribute("aria-expanded") === "false" && b.textContent.trim() === "" })()))
end
expect("the button carries the menu's slot and the tooltip's trigger wraps it") do
  js(%((() => { const b = #{el.(more)}; return b.dataset.slot === "dropdown-menu-trigger" && b.closest("[data-slot=tooltip-trigger]").contains(b) })()))
end
expect("the button has no aria-describedby while its tooltip is closed") do
  js(%(!#{el.(more)}.hasAttribute("aria-describedby")))
end

# The sections menu arrives open, in titled groups.
sections = %(button[aria-label="Document actions"])
expect("the sections menu arrives open with its rows") { expanded.(sections) == "true" && rows.(sections) == %w[Edit Duplicate Delete] }

# A pointer: the tooltip shows, a click replaces it with the menu.
into_view.(more)
park.call
hover more
expect("hovering the button shows the More options tooltip") { soon.call { tip.call == "More options" } }
click more
expect("a click opens the menu") { soon.call { expanded.(more) == "true" } }
expect("the open menu lists its rows") { soon.call { rows.(more) == %w[Edit Duplicate Delete] } }
expect("the tooltip is gone while the menu is open") { stays.call { tip.call.nil? } }
press "Escape"
expect("Escape closes the menu") { soon.call { expanded.(more) == "false" } }
expect("focus returns to the button") { soon.call { js(%(document.activeElement === #{el.(more)})) } }

# Keyboard: Enter, then ArrowDown, open it.
park.call
js(%(document.activeElement.blur()))
focus more
press "Enter"
expect("Enter opens the menu") { soon.call { expanded.(more) == "true" } }
expect("the first row takes focus") { soon.call { js(%(document.activeElement.textContent.trim())) == "Edit" } }
expect("the tooltip is not showing while the menu is open") { stays.call { tip.call.nil? } }
press "Escape"
expect("Escape closes it again") { soon.call { expanded.(more) == "false" } }
js(%(document.activeElement.blur()))
focus more
press "ArrowDown"
expect("ArrowDown opens the menu") { soon.call { expanded.(more) == "true" } }
press "Escape"
soon.call { expanded.(more) == "false" }

# Keyboard focus shows the tooltip: scrolled into view first, as Poetry's
# tooltip closes on any scroll. Tab from one button to the next.
js(%(document.activeElement.blur()))
park.call
into_view.(more)
focus more
press "Tab"
expect("Tab moves to the next menu button") { soon.call { js(%(document.activeElement === #{el.(files)})) } }
expect("keyboard focus shows that button's tooltip") { soon.call { tip.call == "File actions" } }
press "Enter"
expect("Enter opens its menu and the tooltip goes") { soon.call { expanded.(files) == "true" } && stays.call { tip.call.nil? } }
expect("a menu of icons, a rule and the last row lists its rows") { rows.(files) == %w[Edit Duplicate Delete] }
press "Escape"
expect("Escape closes it") { soon.call { expanded.(files) == "false" } }

# A mouse choice closes the menu and hands focus back with no tooltip.
park.call
js(%(document.activeElement.blur()))
into_view.(more)
click more
soon.call { expanded.(more) == "true" }
click text: "Duplicate"
expect("choosing a row closes the menu") { soon.call { expanded.(more) == "false" } }
expect("the focus a mouse choice hands back shows no tooltip") { stays.call { tip.call.nil? } }

# A disabled menu opens nothing.
into_view.(locked)
expect("a disabled menu button is disabled") { js(%(#{el.(locked)}.disabled)) }
click locked
expect("clicking a disabled menu opens nothing") { stays.call { expanded.(locked) == "false" } }

