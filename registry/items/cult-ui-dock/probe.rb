# frozen_string_literal: true

# The dock's demo: a click opens a card (aria-pressed, the dot under it
# and its open icon in place of its image) and a second click closes it;
# Enter on a focused card does the same; a divider dragged far up stops
# 100px up; and with motion on, the card under the pointer widens past its
# 40px, while reduced motion keeps it at 40px.
within = lambda do |seconds, &check|
  deadline = Time.now + seconds
  held = check.call
  until held || Time.now > deadline
    wait 0.05
    held = check.call
  end
  held
end
card = '[data-slot="cult-ui-dock-card"][aria-label="Light Sky Blue"]'
dot = "#{card} + [data-slot=\"cult-ui-dock-dot\"]"
icon = "#{card} [data-slot=\"cult-ui-dock-open\"]"
image = "#{card} [data-slot=\"cult-ui-dock-image\"]"

expect("every card rests closed") { count('[data-slot="cult-ui-dock-card"][aria-pressed="true"]').zero? }
expect("the dot and the open icon are hidden at rest") { !visible?(dot) && !visible?(icon) && visible?(image) }
click card
expect("a click opens the card at once") { attr(card, "aria-pressed") == "true" }
expect("the dot shows under it") { within.call(2) { visible?(dot) } }
expect("its open icon, a pentagon, takes the image's place") do
  within.call(2) do
    visible?(icon) && !visible?(image) &&
      js(%{document.querySelector('#{icon} svg path')?.getAttribute("d")?.startsWith("M10.83 2.38") === true})
  end
end
click card
expect("a second click closes it") { attr(card, "aria-pressed") == "false" }
expect("the dot and the icon go and the image is back") { !visible?(dot) && !visible?(icon) && visible?(image) }

other = '[data-slot="cult-ui-dock-card"][aria-label="Perfume"]'
focus other
press "Enter"
expect("Enter on a focused card opens it") { attr(other, "aria-pressed") == "true" }
press "Enter"
expect("and Enter again closes it") { attr(other, "aria-pressed") == "false" }

divider = '[data-slot="cult-ui-dock"] [data-slot="draggable"]'
x, y = js(%{((box) => [box.x + box.width / 2, box.y + box.height / 2])(document.querySelector('#{divider}').getBoundingClientRect())})
@page.mouse.move(x: x, y: y)
@page.mouse.down
@page.mouse.move(x: x, y: y - 160, steps: 8)
@page.mouse.up
wait 0.2
lift = -> { js(%{parseFloat(getComputedStyle(document.querySelector('#{divider}')).translate.split(" ")[1] || "0")}) }
note("the divider's offset after a drag 160px up", lift.call)
expect("a divider dragged 160px up stops 100px up") { (lift.call + 100).abs < 1 }

reduced = js(%{matchMedia("(prefers-reduced-motion: reduce)").matches})
target = '[data-slot="cult-ui-dock-card"][aria-label="Tumbleweed"]'
width = -> { js(%{document.querySelector('#{target}').getBoundingClientRect().width}) }
hover target
if reduced
  wait 0.4
  expect("with motion reduced the card under the pointer keeps its 40px") { (width.call - 40).abs < 0.5 }
else
  expect("the card under the pointer widens past its 40px") { within.call(3) { width.call > 40.5 } }
  note("its width", width.call)
end
