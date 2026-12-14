# frozen_string_literal: true

# A click opens the menu with its rows, Escape closes it and returns focus
# to the button, Enter and ArrowDown open it from the keyboard. Hovering the
# button shows its name in a tooltip, and so does focusing it by keyboard;
# the tooltip is gone while the menu is open and does not return for the
# focus a mouse choice hands back. A disabled menu opens nothing. The rows
# take the button's size, and content_class: reaches the panel.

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


# The menu's rows take the button's size, as the original's menu does:
# 28px rows (4px by 8px) under a small button, 32px under the default one,
# 36px under a large one. content_class: joins the host's classes to the
# panel's, and a small menu's flyout, given the panel's classes, is small too.
# The panel's own rows (a closed flyout's rows wait inside it, unseen).
row_heights = lambda do |selector|
  js(%((() => { const menu = #{panel.(selector)};
    return [...menu.querySelectorAll('[role="menuitem"]')].filter((row) => row.closest('[role="menu"]') === menu).map((row) => row.getBoundingClientRect().height); })()))
end
{ "SM actions" => 28, "MD actions" => 32, "LG actions" => 36 }.each do |name, tall|
  sized = %(button[aria-label="#{name}"])
  park.call
  into_view.(sized)
  click sized
  expect("#{name} opens its menu") { soon.call { expanded.(sized) == "true" } }
  expect("#{name}'s rows are #{tall}px tall") { soon.call { row_heights.(sized).all? { _1 == tall } } }
  press "Escape"
  expect("#{name} closes on Escape") { soon.call { expanded.(sized) == "false" } }
end
expect("the default size's panel carries the restyle's class alone") do
  js(%((() => { const list = #{panel.(more)}.classList; return list.contains("astryx-component-dropdown-menu") && !list.contains("astryx-component-dropdown-menu-sm") && !list.contains("astryx-component-dropdown-menu-lg"); })()))
end

row_menu = %(button[aria-label="Conversation options"])
expect("a small menu's panel carries the small class and the host's content_class") do
  js(%((() => { const list = #{panel.(row_menu)}.classList; return list.contains("astryx-component-dropdown-menu") && list.contains("astryx-component-dropdown-menu-sm") && list.contains("[--astryx-component-dropdown-menu-width:10rem]"); })()))
end
expect("the small button is 28px square") { js(%((() => { const box = #{el.(row_menu)}.getBoundingClientRect(); return box.width === 28 && box.height === 28; })())) }
park.call
into_view.(row_menu)
click row_menu
expect("the small menu opens") { soon.call { expanded.(row_menu) == "true" } }
expect("its action and sub-menu rows are 28px, 4px by 8px") do
  first = %(#{panel.(row_menu)}.querySelector('[role="menuitem"]'))
  soon.call { row_heights.(row_menu).all? { _1 == 28 } } &&
    js(%((() => { const style = getComputedStyle(#{first}); return style.paddingTop === "4px" && style.paddingLeft === "8px"; })()))
end
expect("the host's content_class sets the panel's 160px minimum width") { js(%(#{panel.(row_menu)}.getBoundingClientRect().width)) >= 160 }
flyout_row = %(#{panel.(row_menu)}.querySelector('[data-slot="dropdown-menu-sub-trigger"]'))
click text: "Move to"
expect("Move to opens its flyout of small rows") do
  soon.call do
    js(%((() => { const flyout = document.getElementById(#{flyout_row}.getAttribute("aria-controls"));
      return #{flyout_row}.getAttribute("aria-expanded") === "true" && !flyout.hidden &&
        [...flyout.querySelectorAll('[role="menuitem"]')].every((row) => row.getBoundingClientRect().height === 28); })()))
  end
end
press "Escape"
press "Escape"
expect("Escape twice closes the flyout and the menu") { soon.call { expanded.(row_menu) == "false" } }
