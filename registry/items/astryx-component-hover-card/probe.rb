# frozen_string_literal: true

# A card opens above its trigger after the hover delay, opens on keyboard
# focus, wears the restyle's surface, and closes when the pointer leaves.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
trigger = %(document.querySelector('[data-slot="hover-card-trigger"][href="#focus-trap"]'))
panel = %(document.querySelector('[data-slot="hover-card-content"]:has(+ *), [data-slot="hover-card-content"]') && Array.from(document.querySelectorAll('[data-slot="hover-card-content"]')).find((element) => element.textContent.includes("A pattern that keeps keyboard focus")))
open = -> { js(%((() => { const p = #{panel}; return !!p && !p.hidden && p.hasAttribute("data-open") })())) }
closed = -> { js(%((() => { const p = #{panel}; return !!p && p.hidden })())) }

expect("a card drawn open arrives open") do
  js(%(Array.from(document.querySelectorAll('[data-slot="hover-card-content"]')).some((element) => !element.hidden && element.textContent.includes("Software Engineer"))))
end
expect("the definition card starts closed") { soon.call { closed.call } }

js(%(#{trigger}.scrollIntoView({ block: "center" })))
sleep 0.4
center = js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(#{trigger}.getBoundingClientRect())))
@page.mouse.move(x: center[0], y: center[1])
expect("hovering the trigger opens the card after the delay") { soon.call { open.call } }
expect("the card sits above its trigger") do
  js(%(#{panel}.getBoundingClientRect().bottom <= #{trigger}.getBoundingClientRect().top + 1))
end
expect("the panel is the restyle's surface: container corners, 12px padding, no border, a shadow") do
  js(%(((s) => s.paddingTop === "12px" && s.paddingLeft === "12px" && s.borderTopLeftRadius === (() => { const e = document.createElement("div"); e.style.borderRadius = "var(--radius-xl)"; document.body.append(e); const r = getComputedStyle(e).borderTopLeftRadius; e.remove(); return r })() && s.borderTopWidth === "0px" && s.boxShadow !== "none" && s.backgroundColor !== "rgba(0, 0, 0, 0)")(getComputedStyle(#{panel}))))
end
expect("the text trigger shows a dashed underline") do
  js(%(((s) => s.textDecorationLine.includes("underline") && s.textDecorationStyle === "dashed")(getComputedStyle(#{trigger}))))
end

@page.mouse.move(x: 4, y: 4)
expect("leaving closes the card") { soon.call { closed.call } }

js(%(document.activeElement && document.activeElement.blur()))
js(%(#{trigger}.scrollIntoView({ block: "center" })))
sleep 0.4
js(%(#{trigger}.focus()))
expect("keyboard focus opens the card") { soon.call { open.call } }
js(%(#{trigger}.blur()))
expect("blur closes it") { soon.call { closed.call } }
