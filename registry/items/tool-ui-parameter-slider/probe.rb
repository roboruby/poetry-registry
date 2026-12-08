# frozen_string_literal: true

# The second card's buttons are the original's action buttons: Reset asks
# for a second press, Escape takes the first one back, :before-action can
# refuse, and a promise given to :action's waitUntil spins the button and
# holds the other one until it settles.
card = '[data-tool-ui-id="model-settings"]'
reset = "#{card} [data-action-id=\"reset\"]"
apply = "#{card} [data-action-id=\"apply\"]"
label = ->(button) { text("#{button} [data-slot=\"tool-ui-parameter-slider-button-label\"]") }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeActions = []
  document.addEventListener("community--tool-ui-parameter-slider:action", (event) => window.probeActions.push(event.detail.id))
JS
actions = -> { js("window.probeActions.join(',')") }

expect("Run again names its shortcut") { attr(apply, "aria-label") == "Run again (⌘↵)" }
click reset
expect("a first press of Reset asks to confirm") { label.call(reset) == "Reset all?" && !attr(reset, "data-confirming").nil? }
expect("and runs nothing yet") { actions.call == "" }
press "Escape"
expect("Escape takes the first press back") { label.call(reset) == "Reset" && attr(reset, "data-confirming").nil? }
click reset
click reset
expect("a second press resets") { actions.call == "reset" && label.call(reset) == "Reset" }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeRefuse = (event) => { if (event.detail.id === "apply") event.preventDefault() }
  document.addEventListener("community--tool-ui-parameter-slider:before-action", window.probeRefuse)
JS
click apply
expect("a refused action does not run") { actions.call == "reset" }
js(%(document.removeEventListener("community--tool-ui-parameter-slider:before-action", window.probeRefuse)))

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  document.addEventListener("community--tool-ui-parameter-slider:action", (event) => {
    if (event.detail.id === "apply") event.detail.waitUntil(new Promise((resolve) => { window.probeFinish = resolve }))
  }, { once: true })
JS
click apply
expect("Run again runs") { actions.call == "reset,apply" }
expect("and spins while the host works") { !attr(apply, "data-loading").nil? && attr(apply, "aria-busy") == "true" }
expect("with Reset held") { js(%(document.querySelector(#{reset.to_json}).disabled)) }
click apply
expect("a press while it runs does nothing") { actions.call == "reset,apply" }
js("window.probeFinish()")
expect("once the work settles the spinner goes") { attr(apply, "data-loading").nil? && attr(apply, "aria-busy").nil? }
expect("and Reset is back") { !js(%(document.querySelector(#{reset.to_json}).disabled)) }
