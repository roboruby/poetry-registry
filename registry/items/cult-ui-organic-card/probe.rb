# The band's slope and the badge in the notch: at rest, while the pointer
# is over the card, and while a keyboard focuses the card's link. The probe
# runs with motion reduced, so the hover lands at once; each check still
# polls with a deadline, since a loaded machine is slow to restyle.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
card = '[data-slot="cult-ui-organic-card"]'
# The demo has no /north page: a pointer resting on the card must not
# fetch its link ahead.
js(%{document.head.insertAdjacentHTML("beforeend", '<meta name="turbo-prefetch" content="false">')})
path = '[data-slot="cult-ui-organic-card-band-path"]'
icon = '[data-slot="cult-ui-organic-card-footer-icon"]'
shape = -> { js(%(getComputedStyle(document.querySelector(#{path.to_json})).d)).to_s }
size = -> { js(%(getComputedStyle(document.querySelector(#{icon.to_json})).scale)).to_s }
rest = -> { shape.call.include?("518.641") && %w[none 1].include?(size.call) }
lit = -> { shape.call.match?(/H\s*470\s/) && size.call == "1.1" }

expect("the card is one link to /north") { attr(card, "href") == "/north" }
expect("at rest the slope starts at x 518.6 and the badge is its own size") { soon.call(&rest) }

hover card
expect("hovering the card slides the slope to x 470 and grows the badge by a tenth") { soon.call(&lit) }

@page.mouse.move(x: 1, y: 1)
expect("leaving the card puts the slope and the badge back") { soon.call(&rest) }

js(%(void document.querySelector(#{card.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
js("document.activeElement && document.activeElement.blur()")
press "Tab"
expect("Tab reaches the card's link") { soon.call { js(%(document.activeElement === document.querySelector(#{card.to_json}))) } }
expect("a keyboard focus slides the slope and grows the badge as hovering does") { soon.call(&lit) }
