# frozen_string_literal: true

# Under reduced motion every beam holds still, Get started's beam stays
# off, the toggle reads Play beam and the hint says why. With motion on
# the md beam turns; Pause fades Get started's beam out, sets aria-pressed
# false and names the toggle Play beam; Play brings the beam back.
root = '[data-slot="cult-ui-border-beam-button"]'
md = %{document.querySelector('#{root}[data-beam-size="md"]')}
start = %{document.getElementById("border-beam-get-started")}
frame = ->(el) { %{#{el}.querySelector('[data-slot="cult-ui-border-beam-button-beam"]')} }
toggle = '[commandfor="border-beam-get-started"]'

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
opacity = -> { js(%{parseFloat(getComputedStyle(#{start}).getPropertyValue("--bbtn-opacity"))}) }
angle = -> { js(%{getComputedStyle(#{md}).getPropertyValue("--bbtn-angle")}) }
name = -> { js(%{document.getElementById("border-beam-toggle-name").innerText.trim()}) }
hint = -> { js(%{Array.from(document.querySelectorAll("#border-beam-hint span")).filter((span) => span.offsetParent).map((span) => span.textContent).join("")}) }

expect("sixteen beams render, each inside Poetry's button") do
  count(root) == 16 && js(%{Array.from(document.querySelectorAll('#{root}')).every((el) => el.querySelector('[data-slot="button"] [data-slot="cult-ui-border-beam-button-beam"]'))})
end
expect("the beam takes the button's corners") do
  js(%{getComputedStyle(#{md}.querySelector('[data-slot="cult-ui-border-beam-button-beam"]')).borderRadius}) ==
    js(%{getComputedStyle(#{md}.querySelector('[data-slot="button"]')).borderRadius})
end
expect("under reduced motion the md beam holds still and shows") do
  js(%{getComputedStyle(#{md}).animationName}) == "none" && js(%{getComputedStyle(#{frame.call(md)}, "::after").opacity}).to_f.positive?
end
expect("under reduced motion Get started's beam stays off") do
  js(%{getComputedStyle(#{frame.call(start)}, "::after").opacity}).to_f.zero?
end
expect("the toggle reads Play beam, pressed, and the hint says reduced motion is on") do
  name.call == "Play beam" && attr(toggle, "aria-pressed") == "true" && hint.call.start_with?("Reduced motion is on")
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
expect("with motion on the md beam turns on the item's keyframes") do
  js(%{getComputedStyle(#{md}).animationName}).include?("community-cult-ui-border-beam-button-spin") &&
    js(%{getComputedStyle(#{frame.call(md)}, "::after").animationName}) == "community-cult-ui-border-beam-button-hue" &&
    (first = angle.call) && within.call(2) { angle.call != first }
end
expect("the toggle reads Pause beam and the hint gives the tip") do
  within.call(2) { name.call == "Pause beam" } && hint.call.start_with?("Tip:")
end
expect("Get started's beam is on") { within.call(2) { opacity.call > 0.99 } }

click toggle
expect("Pause fades Get started's beam out") do
  js(%(#{start}.dataset.active)) == "false" && within.call(3) { opacity.call < 0.01 }
end
expect("and the fade ends: no longer fading, deactivate dispatched") { within.call(3) { !js(%{#{start}.hasAttribute("data-fading")}) } }
expect("the toggle is no longer pressed and reads Play beam") do
  attr(toggle, "aria-pressed") == "false" && name.call == "Play beam"
end
expect("the button itself stays clickable") { js(%{getComputedStyle(#{start}.querySelector('[data-slot="button"]')).pointerEvents}) != "none" }

click toggle
expect("Play brings the beam back, pressed, reading Pause beam") do
  within.call(3) { opacity.call > 0.99 } && attr(toggle, "aria-pressed") == "true" && name.call == "Pause beam"
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
