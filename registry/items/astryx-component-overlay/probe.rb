# frozen_string_literal: true

# An overlay's scrim: shown at load when always, clipped and transparent
# until the container is hovered or holds focus when it reveals on hover or
# focus (its button reachable by Tab while hidden), ignoring hover when it
# is focus-only, hidden and inert when forced closed, a strip along the
# bottom edge for a bottom strip, and white text on a dark scrim.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
scrim = ->(name) { "#astryx-component-overlay-#{name} > [data-slot='astryx-component-overlay-scrim']" }
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json}))[#{property.to_json}])) }
box = ->(selector) { js(%((() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom]; })())) }
shown = ->(name) { style.(scrim.(name), "opacity") == "1" && style.(scrim.(name), "clipPath") == "none" }
hidden = ->(name) { style.(scrim.(name), "opacity") == "0" && style.(scrim.(name), "clipPath") == "inset(50%)" }
# A control just before the overlay, focused, so Tab lands in the overlay.
focus_before = lambda do |name|
  js(%((() => { document.getElementById("astryx-component-overlay-probe-before")?.remove();
    const before = document.createElement("button"); before.id = "astryx-component-overlay-probe-before"; before.textContent = "Before";
    const root = document.getElementById("astryx-component-overlay-#{name}"); root.parentElement.parentElement.insertBefore(before, root.parentElement);
    before.scrollIntoView({ block: "center" }); before.focus(); return null; })()))
  wait 0.4
end

expect("an always scrim is shown at load and fills its container") do
  scrim_box = box.(scrim.("always"))
  root_box = box.("#astryx-component-overlay-always")
  soon.call { shown.("always") } && style.(scrim.("always"), "visibility") == "visible" &&
    scrim_box.zip(root_box).all? { |a, b| (a - b).abs < 1.5 }
end
expect("the container takes its picture's 16px radius") { style.("#astryx-component-overlay-always", "borderRadius") == "16px" }
expect("the always scrim's text reads white on the dark scheme") do
  lightness = js(%((() => { const c = getComputedStyle(document.querySelector("#astryx-component-overlay-always [data-slot='astryx-component-text']")).color; const m = c.match(/[\\d.]+/g).map(Number); return c.startsWith("oklch") ? m[0] : Math.min(m[0], m[1], m[2]) / 255; })()))
  lightness.to_f > 0.95
end

hover "p"
expect("a hover scrim is hidden until hovered") { soon.call { hidden.("hover") } }
hover "#astryx-component-overlay-hover"
expect("hovering the container shows the scrim") { soon.call { shown.("hover") } }
hover "p"
expect("leaving hides it again") { soon.call { hidden.("hover") } }

focus_before.("hover")
press "Tab"
expect("Tab reaches the button while the scrim is hidden, and focus shows it") do
  soon.call { js(%(document.activeElement.closest("#astryx-component-overlay-hover") !== null && document.activeElement.matches("button"))) == true } &&
    soon.call { shown.("hover") }
end
js(%((() => { document.getElementById("astryx-component-overlay-probe-before")?.remove(); document.activeElement.blur(); return null; })()))

hover "p"
hover "#astryx-component-overlay-focus"
expect("a focus-only scrim ignores hover") { stays.call { hidden.("focus") } }
hover "p"
focus_before.("focus")
press "Tab"
expect("a focus-only scrim shows on focus inside") { soon.call { shown.("focus") } }
js(%((() => { document.getElementById("astryx-component-overlay-probe-before")?.remove(); document.activeElement.blur(); return null; })()))

hover "#astryx-component-overlay-closed"
expect("open: false stays hidden under hover and is inert") do
  stays.call { style.(scrim.("closed"), "visibility") == "hidden" && style.(scrim.("closed"), "opacity") == "0" } &&
    !attr(scrim.("closed"), "inert").nil?
end
hover "p"

expect("the bottom strip sits on the container's bottom edge and is shorter than it") do
  strip = box.(scrim.("strip"))
  root = box.("#astryx-component-overlay-strip")
  (strip[3] - root[3]).abs < 1.5 && (strip[0] - root[0]).abs < 1.5 && (strip[2] - root[2]).abs < 1.5 && strip[1] > root[1] + 20
end
expect("a strip is revealed and the no-scrim overlay draws no tint") do
  style.(scrim.("top"), "backgroundColor") == "rgba(0, 0, 0, 0)" && style.(scrim.("strip"), "backgroundColor") != "rgba(0, 0, 0, 0)"
end
