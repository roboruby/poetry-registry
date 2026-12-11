# frozen_string_literal: true

# The first group loads with Dashboard selected. A click on Layers moves
# aria-current and the well, ring and gap there and dispatches change; Tab
# then Enter selects the next button; under the probe's reduced motion the
# well lands with no slide and the ring stands still, and with motion on
# (data-motion="full") the well slides in and the ring turns. The toggle
# flips html.dark and its name, and flips them back.
group = "#gradient-button-group-demo"
item = ->(id) { %(#{group} button[value="#{id}"]) }
slot = "cult-ui-gradient-button-group"
selected = -> { js(%([...document.querySelectorAll('#{group} [data-slot="#{slot}-item"][aria-current="page"]')].map((b) => b.value))) }
# Polls a check until it holds or two seconds pass.
poll = lambda do |&check|
  deadline = Time.now + 2
  loop do
    break true if check.call
    break false if Time.now > deadline

    sleep 0.05
  end
end
# Whether a button's indicator is drawn over the button, and still.
landed = lambda do |id|
  js(%((() => {
    const button = document.querySelector('#{item.call(id)}');
    const indicator = button.querySelector('[data-slot="#{slot}-indicator"]');
    const a = button.getBoundingClientRect(), b = indicator.getBoundingClientRect();
    return b.width > 0 && Math.abs(a.x - b.x) < 0.5 && Math.abs(a.y - b.y) < 0.5 && indicator.getAnimations().length === 0;
  })()))
end
face = ->(id, property) { js(%(getComputedStyle(document.querySelector('#{item.call(id)} [data-slot="#{slot}-face"]')).#{property})) }

expect("Dashboard is the one selected on load") { selected.call == [ "dashboard" ] }
expect("its well and ring are drawn over it") { poll.call { landed.call("dashboard") } }
expect("the nav is named Main") { attr(%(#{group} nav), "aria-label") == "Main" }
expect("the ring stands still under reduced motion") do
  js(%(getComputedStyle(document.querySelector('#{group} [data-slot="#{slot}-spin"]')).animationName)) == "none"
end

js(%((() => { window.gradientButtonGroupChanges = []; document.querySelector('#{group}').addEventListener("community--cult-ui-gradient-button-group:change", (event) => window.gradientButtonGroupChanges.push(event.detail.id)) })()))
js(%(document.querySelector('#{item.call("layers")}').addEventListener("click", (event) => { window.gradientButtonGroupSlides = event.currentTarget.querySelector('[data-slot="#{slot}-indicator"]').getAnimations().length }, { once: true })))
click item.call("layers")
expect("a click on Layers moves aria-current to it") { selected.call == [ "layers" ] }
expect("and the well lands over Layers with no slide under reduced motion") do
  js("window.gradientButtonGroupSlides") == 0 && poll.call { landed.call("layers") }
end
expect("Dashboard's well is gone") { js(%(getComputedStyle(document.querySelector('#{item.call("dashboard")} [data-slot="#{slot}-indicator"]')).display)) == "none" }
expect("Layers' face is full size and opacity, Dashboard's at rest") do
  poll.call { face.call("layers", "scale") == "1" && face.call("layers", "opacity") == "1" && face.call("dashboard", "scale") == "0.985" }
end
expect("change carried layers") { js("window.gradientButtonGroupChanges") == [ "layers" ] }
click item.call("layers")
expect("a second click on Layers changes nothing") { selected.call == [ "layers" ] && js("window.gradientButtonGroupChanges") == [ "layers" ] }

js(%(document.querySelector('#{item.call("layers")}').focus()))
press "Tab"
expect("Tab reaches Storage") { js("document.activeElement.value") == "storage" }
press "Enter"
expect("and Enter selects it") { selected.call == [ "storage" ] && poll.call { landed.call("storage") } }
expect("with a change for storage") { js("window.gradientButtonGroupChanges") == %w[layers storage] }

# Motion on: the well slides in from Storage and the ring turns.
js(%(document.documentElement.dataset.motion = "full"))
js(%(document.querySelector('#{item.call("analytics")}').addEventListener("click", (event) => { const indicator = event.currentTarget.querySelector('[data-slot="#{slot}-indicator"]'); window.gradientButtonGroupSlides = indicator.getAnimations().length; window.gradientButtonGroupFrom = getComputedStyle(indicator).translate }, { once: true })))
click item.call("analytics")
expect("with motion on, Analytics' well slides in from Storage, to its right") do
  js("window.gradientButtonGroupSlides") == 1 && js("window.gradientButtonGroupFrom").to_f > 100
end
expect("and lands over Analytics") { poll.call { landed.call("analytics") } }
expect("the ring turns with motion on") do
  js(%(getComputedStyle(document.querySelector('#{item.call("analytics")} [data-slot="#{slot}-spin"]')).animationName)) == "community-cult-ui-gradient-button-group-spin"
end
js(%(delete document.documentElement.dataset.motion))

toggle = %(#{group} [data-slot="#{slot}-toggle"])
dark = -> { js("document.documentElement.classList.contains('dark')") }
name = -> { js(%([...document.querySelectorAll('#{toggle} [data-slot^="#{slot}-to-"]')].filter((label) => getComputedStyle(label).display !== "none").map((label) => label.textContent))) }
was_dark = dark.call
expect("the toggle offers the other scheme") { name.call == [ was_dark ? "Switch to light mode" : "Switch to dark mode" ] }
click toggle
expect("a click on the toggle flips html.dark") { dark.call == !was_dark }
expect("and its name") { name.call == [ was_dark ? "Switch to dark mode" : "Switch to light mode" ] }
expect("its glyph follows: a sun in dark, a moon in light") do
  shown = js(%([...document.querySelectorAll('#{toggle} svg')].filter((svg) => getComputedStyle(svg).display !== "none").length))
  sun = js(%(getComputedStyle(document.querySelector('#{toggle} svg')).display)) != "none"
  shown == 1 && sun == dark.call
end
click toggle
expect("a second click flips it back") { dark.call == was_dark && name.call == [ was_dark ? "Switch to light mode" : "Switch to dark mode" ] }
js(%(localStorage.removeItem("poetry-color-scheme")))
