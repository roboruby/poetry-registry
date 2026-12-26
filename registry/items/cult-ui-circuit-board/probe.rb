# frozen_string_literal: true

# The traces run on SVG animation elements: under reduced motion (how a
# probe runs) the board's timeline is paused on its still frame, and it runs
# again when the page allows motion. The three cards link where the
# original's do, in a new tab.
board = '[data-slot="cult-ui-circuit-board-svg"]'
paused = -> { js(%(document.querySelector('#{board}').animationsPaused())) }
moment = -> { js(%(document.querySelector('#{board}').getCurrentTime())) }

expect("reduced motion pauses the traces") { paused.call == true }
expect("on the still frame, a second into the timeline") { (moment.call - 1).abs < 0.01 }
wait 0.3
expect("and the frame does not move on") { (moment.call - 1).abs < 0.01 }

js(%(document.documentElement.dataset.motion = "full"))
wait 0.3
expect("data-motion full runs them again") { paused.call == false }
expect("and the timeline moves on") { moment.call > 1.1 }
js(%(document.documentElement.dataset.motion = "reduce"))
wait 0.1
expect("data-motion reduce pauses them once more") { paused.call == true }
js(%(delete document.documentElement.dataset.motion))

links = js(<<~JS)
  Array.from(document.querySelectorAll('[data-slot="cult-ui-circuit-board-card"]'))
    .map((card) => [card.getAttribute("href"), card.target, card.rel].join(" "))
JS
expect("three cards, each opening its site in a new tab") do
  links == [
    "https://react.dev _blank noopener noreferrer",
    "https://turbo.build/pack _blank noopener noreferrer",
    "https://swc.rs _blank noopener noreferrer"
  ]
end
expect("the cards are named React, Turbopack and Speedy Web Compiler") do
  (1..3).map { |n| text(%([data-slot="cult-ui-circuit-board-card"]:nth-child(#{n}) h3)) } ==
    [ "React", "Turbopack", "Speedy Web Compiler" ]
end
expect("every gradient a stroke names is on the page") do
  js(<<~JS)
    Array.from(document.querySelectorAll('#{board} [stroke^="url(#"], #{board} [fill^="url(#"]'))
      .every((part) => document.getElementById((part.getAttribute("stroke") || part.getAttribute("fill")).slice(5, -1)))
  JS
end
