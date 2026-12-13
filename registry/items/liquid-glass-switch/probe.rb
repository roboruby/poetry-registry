# frozen_string_literal: true

# Every enabled switch draws its glass: the root is marked ready, its canvas
# holds pixels, and Poetry's track and thumb under it clear. Read at a point
# of the track clear of the knob, the canvas shows the fill's colour while on
# and the track's grey while off. A click on the control toggles aria-checked,
# the hidden checkbox and the drawing; Space on the focused control and a
# click on the label toggle it too, and holding the knob and dragging it
# across sets it by where it is let go. Green's track draws green. The
# disabled switch keeps its state on a click, form.reset() brings back the
# state the server rendered, drawing included, and after a morph the glass
# draws again. With motion on, a held press swells the knob into the lens.
notifications = "#notifications"
airplane = "#airplane"
root_of = ->(id) { %{document.querySelector("#{id}").closest('[data-slot="liquid-glass-switch"]')} }
input_of = ->(name) { %{document.querySelector('input[type="checkbox"][name="#{name}"]')} }
checked = ->(id) { attr(id, "aria-checked") == "true" }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# The canvas at a point of the track clear of the knob: the left fifth when
# the knob is at the right (on), the right fifth when it is at the left (off).
js(<<~JS)
  (() => {
    const solid = document.createElement("canvas").getContext("2d", { willReadFrequently: true });
    const rgb = (css) => {
      solid.clearRect(0, 0, 1, 1);
      solid.fillStyle = "#000";
      solid.fillStyle = css;
      solid.fillRect(0, 0, 1, 1);
      return Array.from(solid.getImageData(0, 0, 1, 1).data.slice(0, 3));
    };
    window.liquidGlassSwitchProbe = (id, on) => {
      const root = document.getElementById(id).closest('[data-slot="liquid-glass-switch"]');
      const canvas = root.querySelector('[data-slot="liquid-glass-switch-canvas"]');
      const along = on ? 0.2 : 0.8;
      const x = Math.round(canvas.width * (60 + 137 * along) / 257);
      const y = Math.round(canvas.height * 80 / 240);
      const pixel = Array.from(canvas.getContext("2d").getImageData(x, y, 1, 1).data);
      const fill = rgb(getComputedStyle(root).getPropertyValue("--liquid-glass-switch-fill").trim());
      const far = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
      return { pixel, fill, filled: pixel[3] > 200 && far(pixel, fill) < 60 };
    };
    return true;
  })()
JS
# What the drawing shows of a switch that should be on (true) or off (false).
sample = ->(id, on) { js(%{window.liquidGlassSwitchProbe("#{id.delete("#")}", #{on})}) }
shows_on = ->(id) { sample.call(id, true)["filled"] }
shows_off = lambda do |id|
  drawn = sample.call(id, false)
  drawn["pixel"][3] > 200 && !drawn["filled"]
end
ready = ->(id) { js(%{#{root_of.call(id)}.hasAttribute("data-liquid-glass-switch-ready")}) }
shown = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{root_of.call(id)}.querySelector('[data-slot="liquid-glass-switch-canvas"]');
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end

enabled = %w[#notifications #airplane #colour-default #colour-green #colour-orange #colour-pink #size-sm #size-md #size-lg #wifi]
expect("every enabled switch draws its glass and marks its root ready") do
  within.call(10) { enabled.all? { |id| ready.call(id) } }
end
expect("the canvas holds the glass's pixels") do
  note("Notifications' canvas pixels", shown.call(notifications))
  shown.call(notifications) > 400 && shown.call(airplane) > 400
end
expect("once ready, Poetry's track under it clears: no fill, no border, no thumb") do
  look = js(<<~JS)
    (() => {
      const control = document.getElementById("notifications");
      const style = getComputedStyle(control);
      const thumb = getComputedStyle(control.querySelector('[data-slot="switch-thumb"]')).visibility;
      return [style.backgroundColor, style.borderTopColor, thumb];
    })()
  JS
  note("Poetry's track", look)
  look == [ "rgba(0, 0, 0, 0)", "rgba(0, 0, 0, 0)", "hidden" ]
end
expect("the disabled switch draws its glass too, dimmed to 40%") do
  within.call(5) { ready.call("#locked") } &&
    js(%{getComputedStyle(#{root_of.call("#locked")}.querySelector('[data-slot="liquid-glass-switch-box"]')).opacity}) == "0.4"
end
expect("Notifications draws the fill (on), Airplane mode the track's grey (off)") do
  note("Notifications", sample.call(notifications, true))
  note("Airplane mode", sample.call(airplane, false))
  checked.call(notifications) && shows_on.call(notifications) && !checked.call(airplane) && shows_off.call(airplane)
end
expect("Green's track draws green") do
  drawn = sample.call("#colour-green", true)
  note("Green", drawn)
  drawn["filled"] && drawn["fill"] == [ 52, 199, 89 ] && drawn["pixel"][1] > drawn["pixel"][0] + 60
end
expect("the label names the switch, the description describes it") do
  attr(notifications, "aria-labelledby") == "notifications-label" &&
    attr(notifications, "aria-describedby") == "notifications-description" &&
    text("#notifications-label") == "Notifications" && attr(airplane, "aria-describedby").nil?
end

click airplane
expect("a click on Airplane mode turns it on: aria-checked, the hidden checkbox and the drawing") do
  within.call(2) { checked.call(airplane) && js(%{#{input_of.call("airplane")}.checked}) && shows_on.call(airplane) }
end
click airplane
expect("a second click turns it off, drawing included") do
  within.call(2) { !checked.call(airplane) && !js(%{#{input_of.call("airplane")}.checked}) && shows_off.call(airplane) }
end

js(%{void document.getElementById("notifications").scrollIntoView({ block: "center" })})
focus notifications
press " "
expect("Space on the focused control turns Notifications off") do
  within.call(2) { !checked.call(notifications) && !js(%{#{input_of.call("notifications")}.checked}) && shows_off.call(notifications) }
end
expect("focus stays on the control, and its outline is drawn in the ring colour") do
  look = js(<<~JS)
    (() => {
      const control = document.getElementById("notifications");
      const style = getComputedStyle(control);
      const ring = document.createElement("span");
      ring.style.color = "var(--ring)";
      document.body.append(ring);
      const colour = getComputedStyle(ring).color;
      ring.remove();
      return [document.activeElement.id, style.outlineStyle, style.outlineWidth, style.outlineColor === colour];
    })()
  JS
  note("focus", look)
  look == [ "notifications", "solid", "2px", true ]
end

click text: "Notifications"
expect("a click on the label turns it on again") do
  within.call(2) { checked.call(notifications) && js(%{#{input_of.call("notifications")}.checked}) && shows_on.call(notifications) }
end

js(%{void document.getElementById("locked").scrollIntoView({ block: "center" })})
before = attr("#locked", "aria-checked")
js(%{void document.getElementById("locked").click()})
click text: "Sync over cellular"
expect("the disabled switch keeps its state on a click, on it or on its label") do
  sleep 0.3
  attr("#locked", "aria-checked") == before && before == "true" && shows_on.call("#locked")
end

# Motion on for the knob's slide and the press.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
# The lens's size: how many of the canvas's pixels the glass covers (opaque).
covered = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{root_of.call(id)}.querySelector('[data-slot="liquid-glass-switch-canvas"]');
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 240) count++;
      return count;
    })()
  JS
end
centre = lambda do |id, along|
  js(%{(() => { const b = document.getElementById("#{id}").getBoundingClientRect(); return [b.x + b.width * #{along}, b.y + b.height / 2]; })()})
end

js(%{void document.getElementById("notifications").scrollIntoView({ block: "center" })})
sleep 0.4
rest = covered.call("#notifications")
spot = centre.call("notifications", 0.8)
@page.mouse.move(x: spot[0], y: spot[1])
@page.mouse.down
expect("with motion on, a held press swells the knob: the glass covers a fifth more of the canvas") do
  swollen = within.call(2) { covered.call("#notifications") > rest * 1.2 }
  note("pixels the glass covers at rest and held", [ rest, covered.call("#notifications") ])
  swollen
end
expect("holding the knob alone does not toggle it") { checked.call(notifications) }
@page.mouse.up
expect("let go, it is a tap: Notifications turns off, and the glass settles back to its rest size") do
  within.call(3) { !checked.call("#notifications") && (covered.call("#notifications") - rest).abs < rest * 0.05 && shows_off.call("#notifications") }
end

# Hold the off knob of Airplane mode, drag it across the track and let go at the far end.
js(%{void document.getElementById("airplane").scrollIntoView({ block: "center" })})
sleep 0.3
from = centre.call("airplane", 0.25)
to = centre.call("airplane", 0.95)
@page.mouse.move(x: from[0], y: from[1])
@page.mouse.down
8.times do |step|
  @page.mouse.move(x: from[0] + (to[0] - from[0]) * (step + 1) / 8.0, y: from[1])
  sleep 0.03
end
sleep 0.2
expect("dragged across, the knob is not yet toggled until it is let go") { !checked.call(airplane) }
@page.mouse.up
expect("let go past the middle, it is on: aria-checked, the hidden checkbox and the drawing") do
  within.call(3) { checked.call(airplane) && js(%{#{input_of.call("airplane")}.checked}) && shows_on.call(airplane) }
end

# Drag it back a little (the knob is nearer its end than the middle) and let go: it stays on.
from = centre.call("airplane", 0.8)
to = centre.call("airplane", 0.7)
@page.mouse.move(x: from[0], y: from[1])
@page.mouse.down
6.times do |step|
  @page.mouse.move(x: from[0] + (to[0] - from[0]) * (step + 1) / 6.0, y: from[1])
  sleep 0.05
end
sleep 0.3
@page.mouse.up
expect("let go short of the middle, it stays on") do
  sleep 0.3
  checked.call(airplane) && shows_on.call(airplane)
end
# Drag it all the way back: it goes off.
from = centre.call("airplane", 0.8)
to = centre.call("airplane", 0.0)
@page.mouse.move(x: from[0], y: from[1])
@page.mouse.down
8.times do |step|
  @page.mouse.move(x: from[0] + (to[0] - from[0]) * (step + 1) / 8.0, y: from[1])
  sleep 0.05
end
sleep 0.3
@page.mouse.up
expect("dragged back to the start and let go, it is off") do
  within.call(3) { !checked.call(airplane) && !js(%{#{input_of.call("airplane")}.checked}) && shows_off.call(airplane) }
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

click airplane
expect("Airplane mode is on before the reset") { within.call(2) { checked.call(airplane) && shows_on.call(airplane) } }
js(%{void document.getElementById("liquid-glass-switch-form").reset()})
expect("form.reset() brings back the rendered state: Airplane mode off, drawing included") do
  within.call(3) { !checked.call(airplane) && !js(%{#{input_of.call("airplane")}.checked}) && shows_off.call(airplane) }
end
expect("and Notifications on") { within.call(2) { checked.call(notifications) && shows_on.call(notifications) } }

# What a Turbo morph does to the server's markup: the ready mark, the
# canvas's size and its surface property go, and turbo:morph-element bubbles.
js(<<~JS)
  (() => {
    const root = #{root_of.call(airplane)};
    const canvas = root.querySelector('[data-slot="liquid-glass-switch-canvas"]');
    root.removeAttribute("data-liquid-glass-switch-ready");
    for (const name of ["width", "height", "style"]) canvas.removeAttribute(name);
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
    return true;
  })()
JS
expect("after a morph the glass is mounted again: sized, drawn and marked ready") do
  within.call(5) do
    ready.call(airplane) && shown.call(airplane) > 400 &&
      js(%{#{root_of.call(airplane)}.querySelector('[data-slot="liquid-glass-switch-canvas"]').width}) < 400
  end && shows_off.call(airplane)
end

# The dark scheme: a default-filled switch that is on pairs the light primary with a dark knob, so the
# knob does not vanish into the track (centre of the knob against the track beside it).
js(%{void document.documentElement.classList.add("dark")})
js(%{void document.getElementById("notifications").scrollIntoView({ block: "center" })})
js(<<~JS)
  (() => {
    window.liquidGlassSwitchLightness = (id) => {
      const root = document.getElementById(id).closest('[data-slot="liquid-glass-switch"]');
      const canvas = root.querySelector('[data-slot="liquid-glass-switch-canvas"]');
      const at = (along) => {
        const x = Math.round(canvas.width * (60 + 137 * along) / 257);
        const y = Math.round(canvas.height * 80 / 240);
        const [r, g, b] = canvas.getContext("2d").getImageData(x, y, 1, 1).data;
        return 0.2126 * r + 0.7152 * g + 0.0722 * b;
      };
      // The knob's centre sits 92 units along the track; the track beside it at a fifth.
      return { knob: at(92 / 137), track: at(0.2) };
    };
    return true;
  })()
JS
expect("in the dark scheme a default-filled switch that is on draws a knob clearly different in lightness from its track") do
  seen = nil
  held = within.call(4) do
    seen = js(%{window.liquidGlassSwitchLightness("notifications")})
    checked.call(notifications) && (seen["knob"] - seen["track"]).abs > 80
  end
  note("knob and track lightness in the dark scheme", seen)
  held
end
js(%{void document.documentElement.classList.remove("dark")})
