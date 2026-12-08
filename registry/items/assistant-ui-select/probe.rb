# frozen_string_literal: true

# The popup moves as the original's does beside its trigger: it fades in
# from 95% with a 2-unit slide from the side it opens on (below here), and
# fades out to 95%. The probe runs with reduced motion, so a style here
# gives the transitions two seconds to watch. The demo's open list is
# closed first, so the first select's popup is the only one about.
look = <<~JS
  (() => {
    const content = document.getElementById(document.querySelector('[data-slot="select-trigger"]').getAttribute("aria-controls"))
    const matrix = new DOMMatrix(getComputedStyle(content).transform)
    return { opacity: Number(getComputedStyle(content).opacity), scale: matrix.a, y: matrix.f, shown: content.checkVisibility(),
             ending: content.hasAttribute("data-ending-style"), border: getComputedStyle(content).borderTopWidth }
  })()
JS
js(%(void document.head.insertAdjacentHTML("beforeend", `<style>[data-slot="select-content"] { transition-property: opacity, transform !important; transition-duration: 2s !important; transition-timing-function: linear !important }</style>`)))
js(%(void document.querySelectorAll('[data-slot="select-trigger"]')[2].click()))
wait 2.4

js(%(void document.querySelector('[data-slot="select-trigger"]').click()))
wait 0.6
opening = js(look)
note "opening", opening
expect("the popup fades in") { opening["opacity"].between?(0.1, 0.7) }
expect("from 95% and from above, as it opens below") { opening["scale"].between?(0.951, 0.99) && opening["y"].between?(-7.5, -1) }
wait 1.8
expect("and settles in place") { js(look).then { |now| now["opacity"] == 1 && now["scale"] == 1 && now["y"].zero? } }

press "Escape"
wait 0.4
closing = js(look)
note "closing", closing
expect("closed, it keeps its look and fades out to 95% before it goes") do
  closing["shown"] && closing["ending"] && closing["border"] == "0px" && closing["opacity"].between?(0.3, 0.95) && closing["scale"].between?(0.951, 0.995) && closing["y"].zero?
end
wait 2
expect("then it is gone") { !js(look)["shown"] }
