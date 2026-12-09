# frozen_string_literal: true

# The demo's selects pass align_item_with_trigger: true, as the original's
# popup is item-aligned: it opens over the trigger with the chosen item on
# the value, keeps the restyle's look there, and closes at once, never
# shown back beside the trigger. Where Poetry falls back to placing it
# beside the trigger (a touch screen), it moves as the original's does
# there: it fades in from 95% with a 2-unit slide from the side it opens
# on (below here), and fades out to 95%. The probe runs with reduced
# motion, so styles here give the transitions two seconds to watch. The
# demo's open list is closed first, so one popup is about at a time.
look = <<~JS
  ((index) => {
    const trigger = document.querySelectorAll('[data-slot="select-trigger"]')[index]
    const content = document.getElementById(trigger.getAttribute("aria-controls"))
    const style = getComputedStyle(content)
    const matrix = new DOMMatrix(style.transform)
    const value = trigger.querySelector('[data-slot="select-value"]').getBoundingClientRect()
    const chosen = content.querySelector('[data-slot="select-item"][data-selected] [data-slot="select-item-text"]')?.getBoundingClientRect()
    return { opacity: Number(style.opacity), scale: matrix.a, y: matrix.f, shown: content.checkVisibility(),
             ending: content.hasAttribute("data-ending-style"), border: style.borderTopWidth, ring: style.boxShadow.includes("0px 0px 0px 1px"),
             aligned: content.hasAttribute("data-align-item-with-trigger"),
             dx: chosen ? chosen.left - value.left : null, dy: chosen ? (chosen.top + chosen.height / 2) - (value.top + value.height / 2) : null }
  })
JS
js(%(void document.querySelectorAll('[data-slot="select-trigger"]')[2].click()))
wait 0.6

# Transitions back, two seconds long, everywhere but where the restyle turns them off.
js(%(void document.head.insertAdjacentHTML("beforeend", `<style>html body [data-slot="select-content"][data-slot][data-slot][data-slot][data-slot] { transition: opacity 2s linear, transform 2s linear }</style>`)))
js(%(void document.querySelectorAll('[data-slot="select-trigger"]')[1].click()))
wait 0.6
over = js("(#{look})(1)")
note "over the trigger", over
expect("the popup opens over its trigger, the chosen item on the value") { over["aligned"] && over["dx"].abs <= 1 && over["dy"].abs <= 1 }
expect("with the restyle's ring and no border there, at rest") { over["ring"] && over["border"] == "0px" && over["opacity"] == 1 && over["scale"] == 1 }
press "Escape"
wait 0.15
expect("and it closes at once, never shown back beside its trigger") { !js("(#{look})(1)")["shown"] }

# Beside the trigger, as a touch screen gets it: the first select without the alignment.
js(%(void document.querySelector('[data-slot="select"]').setAttribute("data-poetry--core--select-align-item-with-trigger-value", "false")))
js(%(void document.head.insertAdjacentHTML("beforeend", `<style>[data-slot="select-content"] { transition-property: opacity, transform !important; transition-duration: 2s !important; transition-timing-function: linear !important }</style>`)))
js(%(void document.querySelector('[data-slot="select-trigger"]').click()))
wait 0.6
opening = js("(#{look})(0)")
note "opening", opening
expect("beside its trigger the popup fades in") { !opening["aligned"] && opening["opacity"].between?(0.1, 0.7) }
expect("from 95% and from above, as it opens below") { opening["scale"].between?(0.951, 0.99) && opening["y"].between?(-7.5, -1) }
wait 1.8
expect("and settles in place") { js("(#{look})(0)").then { |now| now["opacity"] == 1 && now["scale"] == 1 && now["y"].zero? } }

press "Escape"
wait 0.4
closing = js("(#{look})(0)")
note "closing", closing
expect("closed, it keeps its look and fades out to 95% before it goes") do
  closing["shown"] && closing["ending"] && closing["border"] == "0px" && closing["opacity"].between?(0.3, 0.95) && closing["scale"].between?(0.951, 0.995) && closing["y"].zero?
end
wait 2
expect("then it is gone") { !js("(#{look})(0)")["shown"] }
