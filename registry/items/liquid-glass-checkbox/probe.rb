# frozen_string_literal: true

# Every enabled checkbox draws its glass: the root is marked ready, its
# canvas holds pixels, and Poetry's box under it clears. Read at a point
# inside the box, the canvas shows the fill's colour while checked and the
# stage's while not. A click on the control toggles aria-checked, the hidden
# checkbox and the drawing; Space on the focused control and a click on the
# label toggle it too. Green's box draws green. The disabled checkbox keeps
# its state on a click, form.reset() brings back the state the server
# rendered, drawing included, and after a morph the glass draws again. With
# motion on, a held press swells the cap.
remember = "#remember-device"
circle = "#circle-box"
root_of = ->(id) { %{document.querySelector("#{id}").closest('[data-slot="liquid-glass-checkbox"]')} }
input_of = ->(id) { %{document.getElementById("#{id}-input")} }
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

# The canvas at a point of the box (dx, dy in boxes from its centre), the
# fill's colour and the stage's, as [r, g, b]; and which of the two the
# pixel is nearer.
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
    window.liquidGlassCheckboxProbe = (id, dx = 0.25, dy = 0.25) => {
      const root = document.getElementById(id).closest('[data-slot="liquid-glass-checkbox"]');
      const canvas = root.querySelector('[data-slot="liquid-glass-checkbox-canvas"]');
      const x = Math.round(canvas.width * (90 + dx * 100) / 180);
      const y = Math.round(canvas.height * (90 + dy * 100) / 260);
      const pixel = Array.from(canvas.getContext("2d").getImageData(x, y, 1, 1).data);
      const fill = rgb(getComputedStyle(root).getPropertyValue("--liquid-glass-checkbox-fill").trim());
      let ground = root.parentElement;
      while (ground && getComputedStyle(ground).backgroundColor === "rgba(0, 0, 0, 0)") ground = ground.parentElement;
      const stage = rgb(getComputedStyle(ground || document.body).backgroundColor);
      const far = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
      return { pixel, fill, stage, filled: pixel[3] > 200 && far(pixel, fill) < far(pixel, stage) };
    };
    return true;
  })()
JS
sample = ->(id) { js(%{window.liquidGlassCheckboxProbe("#{id.delete("#")}")}) }
filled = ->(id) { sample.call(id)["filled"] }
ready = ->(id) { js(%{#{root_of.call(id)}.hasAttribute("data-liquid-glass-checkbox-ready")}) }
shown = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{root_of.call(id)}.querySelector('[data-slot="liquid-glass-checkbox-canvas"]');
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end

enabled = %w[#remember-device #circle-box #colour-default #colour-green #colour-orange #colour-pink #size-sm #size-md #size-lg #email-me]
expect("every enabled checkbox draws its glass and marks its root ready") do
  within.call(10) { enabled.all? { |id| ready.call(id) } }
end
expect("the canvas holds the glass's pixels") do
  note("Remember this device's canvas pixels", shown.call(remember))
  shown.call(remember) > 400 && shown.call(circle) > 400
end
expect("once ready, Poetry's box under it clears: no fill, no border, no check") do
  box = js(<<~JS)
    (() => {
      const control = document.getElementById("remember-device");
      const style = getComputedStyle(control);
      const check = getComputedStyle(control.querySelector('[data-slot="checkbox-indicator"]')).visibility;
      return [style.backgroundColor, style.borderTopColor, check];
    })()
  JS
  note("Poetry's box", box)
  box == [ "rgba(0, 0, 0, 0)", "rgba(0, 0, 0, 0)", "hidden" ]
end
expect("the disabled checkbox draws its glass too, dimmed to 40%") do
  within.call(5) { ready.call("#locked") } &&
    js(%{getComputedStyle(#{root_of.call("#locked")}.querySelector('[data-slot="liquid-glass-checkbox-box"]')).opacity}) == "0.4"
end
expect("Remember this device draws the fill (checked), Circle the stage (unchecked)") do
  note("Remember this device", sample.call(remember))
  note("Circle", sample.call(circle))
  checked.call(remember) && filled.call(remember) && !checked.call(circle) && !filled.call(circle)
end
expect("Green's box draws green") do
  drawn = sample.call("#colour-green")
  note("Green", drawn)
  drawn["filled"] && drawn["fill"] == [ 52, 199, 89 ] && drawn["pixel"][1] > drawn["pixel"][0] + 60
end
expect("a colour of its own takes a white check; the default takes the theme's primary-foreground") do
  mark = ->(id) { js(%{getComputedStyle(#{root_of.call(id)}).getPropertyValue("--liquid-glass-checkbox-mark").trim()}) }
  foreground = js(%{getComputedStyle(document.documentElement).getPropertyValue("--primary-foreground").trim()})
  note("checks", [ mark.call("#colour-green"), mark.call("#colour-default"), foreground ])
  mark.call("#colour-green") == "#fff" && mark.call("#colour-default") == foreground
end

click circle
expect("a click on Circle checks it: aria-checked, the hidden checkbox and the drawing") do
  within.call(2) { checked.call(circle) && js(%{#{input_of.call("circle-box")}.checked}) && filled.call(circle) }
end
click circle
expect("a second click unchecks it, drawing included") do
  within.call(2) { !checked.call(circle) && !js(%{#{input_of.call("circle-box")}.checked}) && !filled.call(circle) }
end

js(%{void document.getElementById("remember-device").scrollIntoView({ block: "center" })})
focus remember
press " "
expect("Space on the focused control unchecks Remember this device") do
  within.call(2) { !checked.call(remember) && !filled.call(remember) }
end
expect("focus stays on the control, and its outline is drawn in the ring colour") do
  look = js(<<~JS)
    (() => {
      const control = document.getElementById("remember-device");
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
  look == [ "remember-device", "solid", "2px", true ]
end

click text: "Remember this device"
expect("a click on the label checks it again") do
  within.call(2) { checked.call(remember) && js(%{#{input_of.call("remember-device")}.checked}) && filled.call(remember) }
end

click text: "Email me about updates"
expect("a click on a label with a description checks it") do
  within.call(2) { checked.call("#email-me") && filled.call("#email-me") }
end
expect("the description describes the control, the label names it") do
  attr("#email-me", "aria-labelledby") == "email-me-label" && attr("#email-me", "aria-describedby") == "email-me-description" &&
    text("#email-me-label") == "Email me about updates"
end

js(%{void document.getElementById("locked").scrollIntoView({ block: "center" })})
before = attr("#locked", "aria-checked")
js(%{void document.getElementById("locked").click()})
click text: "Sync over cellular"
expect("the disabled checkbox keeps its state on a click, on it or on its label") do
  sleep 0.3
  attr("#locked", "aria-checked") == before && before == "true" && filled.call("#locked")
end

click circle
expect("Circle is checked before the reset") { within.call(2) { checked.call(circle) && filled.call(circle) } }
js(%{void document.getElementById("liquid-glass-checkbox-form").reset()})
expect("form.reset() brings back the rendered state: Circle unchecked, drawing included") do
  within.call(3) { !checked.call(circle) && !js(%{#{input_of.call("circle-box")}.checked}) && !filled.call(circle) }
end
expect("and Remember this device checked") { within.call(2) { checked.call(remember) && filled.call(remember) } }

# What a Turbo morph does to the server's markup: the ready mark, the
# canvas's size and its surface property go, and turbo:morph-element bubbles.
js(<<~JS)
  (() => {
    const root = #{root_of.call(circle)};
    const canvas = root.querySelector('[data-slot="liquid-glass-checkbox-canvas"]');
    root.removeAttribute("data-liquid-glass-checkbox-ready");
    for (const name of ["width", "height", "style"]) canvas.removeAttribute(name);
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
    return true;
  })()
JS
expect("after a morph the glass is mounted again: sized, drawn and marked ready") do
  within.call(5) do
    ready.call(circle) && shown.call(circle) > 400 &&
      js(%{#{root_of.call(circle)}.querySelector('[data-slot="liquid-glass-checkbox-canvas"]').width}) < 120
  end && !filled.call(circle)
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
# The cap's size: how many of the canvas's pixels the glass covers (opaque).
covered = lambda do
  js(<<~JS)
    (() => {
      const canvas = #{root_of.call(remember)}.querySelector('[data-slot="liquid-glass-checkbox-canvas"]');
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 240) count++;
      return count;
    })()
  JS
end
js(%{void document.getElementById("remember-device").scrollIntoView({ block: "center" })})
sleep 0.3
rest = covered.call
spot = js(%{(() => { const b = document.getElementById("remember-device").getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()})
@page.mouse.move(x: spot[0], y: spot[1])
@page.mouse.down
expect("with motion on, a held press swells the cap: it covers a fifth more of the canvas") do
  swollen = within.call(2) { covered.call > rest * 1.2 }
  note("pixels the cap covers at rest and held", [ rest, covered.call ])
  swollen
end
@page.mouse.up
expect("let go, it settles back") { within.call(3) { covered.call == rest } }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
