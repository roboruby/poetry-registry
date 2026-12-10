# frozen_string_literal: true

# The island rests where the queue ends (medium, after long) once the
# queue has played: with motion on (script/probe --motion) the button is
# disabled until then, so every check waits for it with a deadline. The
# button cycles compact, large and on, the badges follow, the island's
# width follows the size, and only the current size's content shows.
island = "#dynamic-blob"
box = '#dynamic-blob > [data-slot="cult-ui-dynamic-island-island"]'
button = 'button[commandfor="dynamic-blob"]'
state = ->(size) { "#dynamic-blob [data-slot=\"cult-ui-dynamic-island-state\"][data-size=\"#{size}\"]" }
badges = -> { text('[data-slot="badge"]', nth: 0) + " / " + text('[data-slot="badge"]', nth: 1) }
width = -> { js(%(document.querySelector('#{box}').getBoundingClientRect().width)).round }
enabled = -> { !js(%(document.querySelector('#{button}').disabled)) }

hold = lambda do |what, seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  sleep 0.05 until check.call || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
  expect(what) { check.call }
end

motion = !js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
note("motion on", motion)
note("the button at first", enabled.call ? "enabled" : "disabled while the queue plays")
js(%((() => { window.cultUiIslandSteps = []; document.getElementById("dynamic-blob").addEventListener("community--cult-ui-dynamic-island:change", (event) => window.cultUiIslandSteps.push(event.detail.size)); return true; })()))
hold.("the cycle button is enabled once the queue has played", 20) { enabled.call }
if motion
  expect("the queue played its sizes in order") do
    steps = js("window.cultUiIslandSteps")
    steps.empty? || %w[compact large tall long medium].last(steps.size) == steps
  end
end

hold.("the island rests at medium, after long") { attr(island, "data-size") == "medium" && attr(island, "data-previous") == "long" }
expect("the badges read prev - long and cur -medium") { badges.call == "prev - long / cur -medium" }
hold.("medium is 371px wide") { width.call == 371 }
expect("medium's content shows and the other sizes' are hidden") do
  visible?(state.("medium")) && !visible?(state.("compact")) && !visible?(state.("large")) && !visible?('[data-slot="cult-ui-dynamic-island-fallback"]')
end

click text: "Click to cycle states"
hold.("a click cycles to compact") { attr(island, "data-size") == "compact" }
hold.("the badges read prev - medium and cur -compact") { badges.call == "prev - medium / cur -compact" }
hold.("compact is 235px wide") { width.call == 235 }
expect("compact's content shows and medium's is hidden") { visible?(text: "newcult.co") && !visible?(state.("medium")) }

click text: "Click to cycle states"
hold.("the next click takes it to large") { attr(island, "data-size") == "large" && badges.call == "prev - compact / cur -large" }
hold.("large is 371px wide and 84px tall") do
  js(%((() => { const box = document.querySelector('#{box}').getBoundingClientRect(); return [Math.round(box.width), Math.round(box.height)] })())) == [ 371, 84 ]
end
expect("large's title shows") { visible?(text: "loading") && !visible?(text: "newcult.co") }

focus button
press "Enter"
hold.("Enter on the focused button takes it to tall") { attr(island, "data-size") == "tall" && visible?(text: "any cool cults?") }
expect("each change dispatched change with its size") { js("window.cultUiIslandSteps").last(3) == %w[compact large tall] }
