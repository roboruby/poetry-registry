# frozen_string_literal: true

# A click on the screen shows the next built-in screen, and Enter and Space
# on the focused screen do the same, round to the wallpaper again; a click
# on a dock tile leaves the screen as it is. A focused tile names itself in
# its tooltip. The pointer on the camera turns its light on, and 700 ms
# later off. Each state is waited for up to a deadline: the machine may be
# loaded.
display = "#apple-pro-display-xdr-demo"
cycle = '[data-slot="cult-ui-apple-pro-display-xdr-cycle"]'
camera = '[data-slot="cult-ui-apple-pro-display-xdr-camera"]'
safari = '[data-slot="dock"] button[aria-label="Safari"]'
zoom = '[data-slot="dock"] button[aria-label="Zoom"]'
mode = -> { attr(display, "data-mode") }
pane = ->(name) { "[data-slot=\"cult-ui-apple-pro-display-xdr-pane\"][data-screen=\"#{name}\"]" }

hold = lambda do |what, seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  sleep 0.05 until check.call || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
  expect(what) { check.call }
end

expect("the display opens on the wallpaper") { mode.call == "wallpaper" && visible?(pane.("wallpaper")) }
expect("and only the wallpaper shows") { %w[grading photo gradient].none? { |name| visible?(pane.(name)) } }
expect("the screen is a named button") { attr(cycle, "aria-label") == "Cycle demo screen content" }
expect("the dock holds nine apps and Downloads") { count('[data-slot="dock"] [data-slot="tooltip-trigger"]') == 10 }

click cycle
hold.("a click on the screen shows the photo screen") { mode.call == "photo" && visible?(pane.("photo")) && !visible?(pane.("wallpaper")) }

click safari
wait 0.5
expect("a click on a dock tile leaves the screen as it is") { mode.call == "photo" }

focus zoom
hold.("a focused tile names itself in its tooltip") do
  js(%((() => { const tip = [...document.querySelectorAll('[role="tooltip"]')].find((el) => el.textContent.trim() === "Zoom"); return !!tip && tip.checkVisibility(); })()))
end

focus cycle
press "Enter"
hold.("Enter on the focused screen shows the gradient") { mode.call == "gradient" && visible?(pane.("gradient")) }
press " "
hold.("Space shows the grading screen") { mode.call == "grading" && visible?(pane.("grading")) }
click cycle
hold.("and the next click comes round to the wallpaper") { mode.call == "wallpaper" && visible?(pane.("wallpaper")) }

hover camera
hold.("the pointer on the camera turns its light on") { !attr(camera, "data-led").nil? }
hold.("and 700 ms later it goes off", 3) { attr(camera, "data-led").nil? }
