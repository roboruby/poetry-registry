# frozen_string_literal: true

# The sheet opens with its 40 percent backdrop. The drawer with snap points
# wears the same look, opens at its first point with the backdrop hidden,
# shows the backdrop only at its last point (its full height), and hides
# it again on the way down.
sheet = '[data-slot="sheet-content"].react-aria-css-sheet'
drawer = '[data-slot="drawer"].react-aria-css-sheet [data-slot="drawer-content"]'
dim = "oklab(0 0 0 / 0.4)"
backdrop = ->(at, property) { js(%(getComputedStyle(document.querySelector('#{at}'), "::backdrop").#{property})) }
open = ->(at) { js(%(document.querySelector('#{at}').open)) }
box = -> { js(%((() => { const b = document.querySelector('#{drawer}').getBoundingClientRect(); return { top: Math.round(b.top), bottom: Math.round(innerHeight - b.bottom), height: Math.round(b.height) } })())) }

click text: "Open sheet"
wait 0.6
expect("the sheet opens over a 40 percent black backdrop") { open.(sheet) && backdrop.(sheet, "backgroundColor") == dim }
press "Escape"
wait 0.6
expect("Escape closes the sheet") { !open.(sheet) }

click text: "Open with snap points"
wait 0.8
expect("the drawer opens at its first snap point") { open.(drawer) && attr(drawer, "data-snap-index") == "0" }
expect("it wears the sheet's 32px radius on every corner and its popover surface") do
  js(%((() => { const s = getComputedStyle(document.querySelector('#{drawer}')); return s.borderTopLeftRadius === "32px" && s.borderBottomRightRadius === "32px" && s.borderTopWidth === "0px" && s.paddingTop === "32px" })()))
end
expect("its handle is the 80 by 6 pill, 12px from the top") do
  js(%((() => { const d = document.querySelector('#{drawer}'); const h = d.querySelector('[data-slot="drawer-swipe-handle"]'); const pill = getComputedStyle(h, "::after"); const b = h.getBoundingClientRect(); return pill.width === "80px" && pill.height === "6px" && Math.round(b.top + b.height / 2 - 3 - d.getBoundingClientRect().top) === 12 })()))
end
first = box.()
note "the sheet at its first point", first
expect("half of it is lowered out of the window") { (first["bottom"] + first["height"] / 2.0 - 8).abs < 2 }
expect("the backdrop is hidden there") { backdrop.(drawer, "opacity") == "0" }

click "#{drawer} [data-slot=\"drawer-swipe-handle\"]"
wait 0.8
full = box.()
note "the sheet at its last point", full
expect("the handle raises the sheet to its last point, all of it in view, 8px off the bottom") { attr(drawer, "data-snap-index") == "1" && full["bottom"] == 8 && full["top"] >= 24 }
expect("the backdrop shows there, 40 percent black, unblurred") do
  backdrop.(drawer, "opacity") == "1" && backdrop.(drawer, "backgroundColor") == dim && backdrop.(drawer, "backdropFilter") == "blur(0px)"
end

click "#{drawer} [data-slot=\"drawer-swipe-handle\"]"
wait 0.8
expect("a second press takes it back to the first point, and the backdrop away") { attr(drawer, "data-snap-index") == "0" && backdrop.(drawer, "opacity") == "0" }

press "Escape"
wait 0.8
expect("Escape closes the drawer and focus returns to its trigger") { !open.(drawer) && active.to_s.include?("Open with snap points") }
