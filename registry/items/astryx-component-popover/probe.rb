# frozen_string_literal: true

# The Filter popover opens from the keyboard and on a click, Tab moves into it,
# Escape closes it and returns focus to the trigger, and a click outside closes it. The Settings
# panel arrives open, as the server drew it.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
trigger = %(Array.from(document.querySelectorAll('[data-slot="popover-trigger"]')).find((element) => element.textContent.trim() === "Filter"))
panel = %(document.getElementById(#{trigger}.getAttribute("aria-controls")))
open = -> { js(%(#{trigger}.getAttribute("aria-expanded") === "true" && !#{panel}.hidden)) }
closed = -> { js(%(#{trigger}.getAttribute("aria-expanded") === "false" && #{panel}.hidden)) }
inside = -> { js(%(#{panel}.contains(document.activeElement))) }

expect("a panel arrives open as the server drew it") do
  js(%(Array.from(document.querySelectorAll('[data-slot="popover-content"]')).some((element) => !element.hidden && element.textContent.includes("Receive push notifications"))))
end
expect("the Filter panel starts closed") { soon.call { closed.call } }

js(%(#{trigger}.focus()))
press "Enter"
expect("Enter on the focused trigger opens the panel") { soon.call { open.call } }
expect("focus moves into the panel") { soon.call { inside.call } }
expect("the panel is the popover surface: container corner, no border, 12px padding") do
  js(%(((style) => style.borderTopWidth === "0px" && style.paddingTop === "12px" && parseFloat(style.borderTopLeftRadius) > 8)(getComputedStyle(#{panel}))))
end
expect("the panel is at least as wide as the trigger") do
  js(%(#{panel}.getBoundingClientRect().width >= #{trigger}.getBoundingClientRect().width))
end

press "Tab"
expect("Tab stays inside the panel") { soon.call { inside.call } }

press "Escape"
expect("Escape closes the panel") { soon.call { closed.call } }
expect("focus returns to the trigger") { soon.call { js(%(document.activeElement === #{trigger})) } }

center = js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(#{trigger}.getBoundingClientRect())))
@page.mouse.move(x: center[0], y: center[1])
sleep 0.15
@page.mouse.click(x: center[0], y: center[1])
expect("a click opens it again") { soon.call { open.call } }
@page.mouse.move(x: 4, y: 4)
sleep 0.15
@page.mouse.click(x: 4, y: 4)
expect("a click outside closes it") { soon.call { closed.call } }
