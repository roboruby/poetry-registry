# The band's notch and the arrow: at rest, while the pointer is over the
# card, and while a keyboard focuses it. The probe runs with motion full,
# so the springs run; each check polls with a deadline, since a loaded
# machine is slow to restyle. Then reduced motion lands the notch at once
# and leaves the arrow where it is.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
card = '[data-slot="cult-ui-organic-card-small"]'
path = '[data-slot="cult-ui-organic-card-small-band-path"]'
arrow = '[data-slot="cult-ui-organic-card-small-arrow"]'
js(%{document.head.insertAdjacentHTML("beforeend", '<meta name="turbo-prefetch" content="false">')})
js(%(document.documentElement.dataset.motion = "full"))
shape = -> { js(%(getComputedStyle(document.querySelector(#{path.to_json})).d)).to_s }
shift = -> { js(%(getComputedStyle(document.querySelector(#{arrow.to_json})).translate)).to_s }
rest = -> { shape.call.include?("106.721") && %w[none 0px].include?(shift.call) }
lit = -> { !shape.call.include?("106.721") && shape.call.include?("536.529 111") && shift.call.start_with?("4px") }

expect("the card is one link named by its title") do
  attr(card, "aria-labelledby") == js(%(document.querySelector('[data-slot="cult-ui-organic-card-small-title"]').id))
end
expect("at rest the notch is open and the arrow is home") { soon.call(&rest) }

hover card
expect("hovering the card fills the notch and moves the arrow 4px") { soon.call(&lit) }

@page.mouse.move(x: 1, y: 1)
expect("leaving the card opens the notch and brings the arrow back") { soon.call(&rest) }

js(%(void document.querySelector(#{card.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
js("document.activeElement && document.activeElement.blur()")
press "Tab"
expect("Tab reaches the card") { soon.call { js(%(document.activeElement === document.querySelector(#{card.to_json}))) } }
expect("focus fills the notch and moves the arrow as hovering does") { soon.call(&lit) }

js("document.activeElement.blur()")
js(%(document.documentElement.dataset.motion = "reduce"))
expect("under reduced motion the notch is open again") { soon.call(&rest) }
hover card
expect("under reduced motion hovering fills the notch and leaves the arrow home") do
  soon.call { !shape.call.include?("106.721") && %w[none 0px].include?(shift.call) }
end
