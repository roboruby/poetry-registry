# frozen_string_literal: true

# A Turbo Stream replace draws a new card; the controller starts its bar at
# the width the card with that id showed, so the fill's transition eases it
# to the new width instead of jumping. The probe runs with reduced motion,
# so a style here gives the fill a slow transition to watch.
card = "#support-archive-job"
fill = '[data-slot="assistant-ui-elements-job-progress-fill"]'
width = -> { js(%(document.querySelector('#{card} #{fill}').getBoundingClientRect().width)) }
track = -> { js(%(document.querySelector('#{card} [data-slot="assistant-ui-elements-job-progress-bar"]').getBoundingClientRect().width)) }

js(%(void document.head.insertAdjacentHTML("beforeend", `<style>#support-archive-job #{fill} { transition: width 2s linear !important }</style>`)))
before = width.call
expect("the first card's bar starts at 57.5%") { (before / track.call - 0.575).abs < 0.01 }

js(<<~JS)
  (() => {
    const old = document.querySelector('#{card}')
    const next = old.cloneNode(true)
    next.querySelector('#{fill}').style.width = "87.5%"
    old.replaceWith(next)
  })()
JS
wait 0.6
expect("after a replace the new bar eases from the old width") do
  share = width.call / track.call
  share > 0.6 && share < 0.85
end
expect("with its width transition running") { js(%(document.querySelector('#{card} #{fill}').getAnimations().length)) == 1 }
wait 2
expect("and it settles at the new width") { (width.call / track.call - 0.875).abs < 0.01 }

