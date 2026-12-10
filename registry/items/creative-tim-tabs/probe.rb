trigger = '[data-slot="tabs-trigger"]:not([data-active])'
active = '[data-slot="tabs-trigger"][data-active]'
scheme = ->(dark) { js(%(document.documentElement.classList.toggle("dark", #{dark}))) }
tone = ->(selector) { js(%(getComputedStyle(document.querySelector('#{selector}')).color)) }
scheme.call(false)
wait(0.6)
light = tone.call(trigger)
note("inactive trigger, light", light)
expect("an inactive trigger is the full foreground in light") { light == tone.call(active) }
scheme.call(true)
wait(0.6)
dark = tone.call(trigger)
note("inactive trigger, dark", dark)
expect("an inactive trigger is dimmed in dark") { dark != tone.call(active) }
scheme.call(false)
wait(0.6)
click text: "Vue"
expect("Vue's panel shows") { text('[data-slot="tabs-content"]:not([hidden])').include?("Single file") }
