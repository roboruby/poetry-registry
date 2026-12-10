# frozen_string_literal: true

# The track is 8px tall and primary at 20%, not Poetry's 6px muted bar, in
# both schemes; the indicator stays the solid primary.
track = '.creative-tim-progress [data-slot="progress-track"]'
style = ->(property) { js(%(getComputedStyle(document.querySelector(#{track.to_json}))[#{property.to_json}])) }
swatch = ->(token) { js(%((() => { const s = document.createElement("div"); s.style.backgroundColor = "color-mix(in oklab, var(--primary) #{token}, transparent)"; document.body.append(s); const c = getComputedStyle(s).backgroundColor; s.remove(); return c; })())) }
muted = js(%((() => { const s = document.createElement("div"); s.style.backgroundColor = "var(--muted)"; document.body.append(s); const c = getComputedStyle(s).backgroundColor; s.remove(); return c; })()))

js(%(document.documentElement.classList.remove("dark")))
note("light track", style.call("backgroundColor"))
expect("light track is 8px tall") { style.call("height") == "8px" }
expect("light track is primary at 20%") { style.call("backgroundColor") == swatch.call("20%") }
expect("light track is not muted") { style.call("backgroundColor") != muted }
js(%(document.documentElement.classList.add("dark")))
note("dark track", style.call("backgroundColor"))
expect("dark track is 8px tall") { style.call("height") == "8px" }
expect("dark track is primary at 20%") { style.call("backgroundColor") == swatch.call("20%") }
shot("dark")
js(%(document.documentElement.classList.remove("dark")))
