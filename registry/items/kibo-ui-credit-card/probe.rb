# frozen_string_literal: true

# The first card turns over on hover and back when the pointer leaves, on
# keyboard focus, and, where the device has no hover, on a tap; the second,
# a back alone, has no flipper. Every state that follows an event is polled
# until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 4
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

card = "#kibo-ui-credit-card-chase"
flipper = "#{card} [data-slot=\"kibo-ui-credit-card-flipper\"]"
# The flipper's turn: the first entry of its computed matrix, 1 at rest and -1 once half way round.
turn = -> { js(%((() => { const m = new DOMMatrix(getComputedStyle(document.querySelector('#{flipper}')).transform); return Math.round(m.m11 * 100) / 100; })())) }
# The face a viewer would meet at the middle of the card.
facing = lambda do
  js(%((() => {
    const box = document.querySelector('#{card}').getBoundingClientRect();
    const hit = document.elementFromPoint(box.left + box.width / 2, box.top + box.height * 0.8);
    return hit && hit.closest('[data-slot^="kibo-ui-credit-card-"][data-slot$="front"], [data-slot^="kibo-ui-credit-card-"][data-slot$="back"]')?.dataset.slot;
  })()))
end

expect("the card sits at rest with its front facing") { turn.call == 1.0 && facing.call == "kibo-ui-credit-card-front" }
expect("the flipper is a named focus stop") do
  attr(flipper, "tabindex") == "0" && attr(flipper, "aria-label") == "Flip credit card"
end
expect("the back sits turned half round, behind the front") do
  js(%(getComputedStyle(document.querySelector('#{card} [data-slot="kibo-ui-credit-card-back"]')).backfaceVisibility)) == "hidden"
end

hover card
expect("hovering the card turns it over") { soon.call { turn.call == -1.0 } }
expect("the back faces the viewer, its security code readable") do
  soon.call { facing.call == "kibo-ui-credit-card-back" } && text(card + ' [data-slot="kibo-ui-credit-card-cvv"]') == "123"
end
shot("hovered")

hover "#kibo-ui-credit-card-back-only"
expect("leaving the card turns it back") { soon.call { turn.call == 1.0 && facing.call == "kibo-ui-credit-card-front" } }

# Keyboard: Tab arrives at the first card's flipper and turns it over.
js(%((() => { document.querySelector('#{flipper}').scrollIntoView({ block: "center" }); })()))
wait 0.3
hover "#kibo-ui-credit-card-back-only"
js(%((() => { document.activeElement.blur(); })()))
press "Tab"
expect("Tab reaches the flipper") { active.to_s.include?("kibo-ui-credit-card-flipper") }
hover "body"
expect("keyboard focus turns the card over") { soon.call { turn.call == -1.0 } }
js(%((() => { document.activeElement.blur(); })()))
expect("losing focus turns it back") { soon.call { turn.call == 1.0 } }

# A tap where the device has no hover.
expect("a click on a hover device does not set the flipped state") do
  click card
  hover "#kibo-ui-credit-card-back-only"
  attr(flipper, "data-flipped").nil?
end
# A touch screen answers that it cannot hover.
js(%((() => { window.matchMedia = () => ({ matches: false }); })()))
click card
hover "#kibo-ui-credit-card-back-only"
expect("a tap turns the card over and it stays over once the pointer is gone") do
  soon.call { attr(flipper, "data-flipped") && turn.call == -1.0 }
end
click card
hover "#kibo-ui-credit-card-back-only"
expect("a second tap turns it back") { soon.call { attr(flipper, "data-flipped").nil? && turn.call == 1.0 } }

back_only = "#kibo-ui-credit-card-back-only"
expect("a back alone has no flipper and shows flat") do
  count("#{back_only} [data-slot=\"kibo-ui-credit-card-flipper\"]") == 0 &&
    text("#{back_only} [data-slot=\"kibo-ui-credit-card-number\"]") == "0123 4567 8901 2345"
end
