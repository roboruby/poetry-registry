# frozen_string_literal: true

# The slider draws its glass: the root is marked ready, its canvas holds
# pixels, and Poetry's track, fill and thumb under it clear. Read at points
# of the track, the canvas shows the fill's colour left of the value and the
# track's right of it. With motion on: ArrowRight on the focused thumb raises
# the value, Poetry's hidden input carries it, the area shows the focus ring,
# and the counter beside the label rolls its digits to it; a press on the
# glass swells it into the lens, a drag moves the value by the distance
# dragged (not to the pointer), and letting go closes the lens; a press on
# the track away from the glass jumps there, and the fill follows. After a
# morph the glass draws again.
root = "#brightness"
thumb = %(#brightness [data-slot="slider-thumb"])
input = %(#brightness input[type="hidden"][name="brightness"])
said = %(#brightness [data-slot="liquid-glass-liquid-glass-counter"] .sr-only)

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# The canvas at a point of the track (0 at its start, 1 at its end), the
# fill's colour and the stage's, as [r, g, b]; and which of the two the
# pixel is nearer. The canvas reaches 30 px past the track's start and its
# middle is 30 px down (the md size's 80 design units of 0.375 px).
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
    const root = document.getElementById("brightness");
    const canvas = root.querySelector('[data-slot="liquid-glass-slider-canvas"]');
    const area = root.querySelector('[data-slot="liquid-glass-slider-area"]');
    window.liquidGlassSliderProbe = {
      at(fraction) {
        const box = canvas.getBoundingClientRect();
        const scale = canvas.width / box.width;
        const x = Math.round((30 + fraction * area.offsetWidth) * scale);
        const y = Math.round(30 * scale);
        const pixel = Array.from(canvas.getContext("2d").getImageData(x, y, 1, 1).data);
        const fill = rgb(getComputedStyle(root).getPropertyValue("--liquid-glass-slider-fill").trim());
        let ground = root.parentElement;
        while (ground && getComputedStyle(ground).backgroundColor === "rgba(0, 0, 0, 0)") ground = ground.parentElement;
        const stage = rgb(getComputedStyle(ground || document.body).backgroundColor);
        const far = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
        return { pixel, fill, stage, filled: pixel[3] > 200 && far(pixel, fill) < far(pixel, stage) };
      },
      // How many of the canvas's pixels are drawn (alpha above 8): the lens and its shadow.
      shown() {
        const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
        let count = 0;
        for (let index = 3; index < data.length; index += 4) if (data[index] > 8) count++;
        return count;
      },
      // A point of the track in the window, for the pointer.
      point(fraction) {
        const box = area.getBoundingClientRect();
        return [box.left + fraction * box.width, box.top + box.height / 2];
      },
      width() { return area.offsetWidth; },
      // The counter's columns, and whether any digit is between rest and its place.
      reel() {
        const columns = [...root.querySelectorAll(".community-liquid-glass-liquid-glass-reel-col")];
        const digits = columns.map((column) => [...column.querySelectorAll(".community-liquid-glass-liquid-glass-reel-digit")]);
        const rolling = digits.flat().some((cell) => cell.style.transform && cell.style.transform !== "none");
        const showing = digits.map((cells) => cells.findIndex((cell) => cell.style.opacity === "1")).join("");
        return { columns: columns.length, rolling, showing };
      }
    };
    return true;
  })()
JS
at = ->(fraction) { js("window.liquidGlassSliderProbe.at(#{fraction})") }
shown = -> { js("window.liquidGlassSliderProbe.shown()") }
reel = -> { js("window.liquidGlassSliderProbe.reel()") }
value = -> { attr(thumb, "aria-valuenow").to_f }
ready = -> { js(%{document.querySelector("#{root}").hasAttribute("data-liquid-glass-slider-ready")}) }

expect("the slider draws its glass and marks its root ready") { within.call(10) { ready.call } }
expect("the canvas holds the glass's pixels") do
  note("pixels drawn", shown.call)
  shown.call > 2000
end
expect("once ready, Poetry's track, fill and thumb under it clear") do
  look = js(<<~JS)
    (() => {
      const root = document.getElementById("brightness");
      const of = (slot) => getComputedStyle(root.querySelector(`[data-slot="${slot}"]`)).backgroundColor;
      return [of("slider-track"), of("slider-range"), of("slider-thumb")];
    })()
  JS
  note("Poetry's parts", look)
  look.uniq == [ "rgba(0, 0, 0, 0)" ]
end
expect("the value is 40: the canvas shows the fill at a tenth of the track and the track at 75%") do
  note("a tenth", at.call(0.1))
  note("75%", at.call(0.75))
  value.call == 40 && at.call(0.1)["filled"] && !at.call(0.75)["filled"]
end
expect("the counter shows 40 in drums, and its copy says it") do
  within.call(3) { reel.call["columns"] == 2 && reel.call["showing"] == "40" } && text(said) == "40"
end
expect("the thumb is named by the label") do
  id = attr(thumb, "aria-labelledby")
  !id.to_s.empty? && js(%{document.getElementById("#{id}").textContent}) == "Brightness"
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%{void document.getElementById("brightness").scrollIntoView({ block: "center" })})
sleep 0.3
focus thumb
press "ArrowRight"
expect("with motion on, ArrowRight raises the value to 41, and Poetry's hidden input carries it") do
  within.call(2) { value.call == 41 && attr(input, "value") == "41" }
end
expect("the counter's digits roll to it") do
  rolled = within.call(1) { reel.call["rolling"] }
  note("rolling seen", rolled)
  rolled && within.call(3) { !reel.call["rolling"] && reel.call["showing"] == "41" } && text(said) == "41"
end
expect("the area shows the focus ring, in the ring colour") do
  look = js(<<~JS)
    (() => {
      const area = document.querySelector('#brightness [data-slot="liquid-glass-slider-area"]');
      const style = getComputedStyle(area);
      const ring = document.createElement("span");
      ring.style.color = "var(--ring)";
      document.body.append(ring);
      const colour = getComputedStyle(ring).color;
      ring.remove();
      return [document.activeElement.getAttribute("data-slot"), style.outlineStyle, style.outlineWidth, style.outlineColor === colour];
    })()
  JS
  note("focus", look)
  look == [ "slider-thumb", "solid", "2px", true ]
end
5.times { press "ArrowLeft" }
expect("five ArrowLefts take it to 36, and the counter rolls down to it") do
  within.call(2) { value.call == 36 } && within.call(4) { !reel.call["rolling"] && reel.call["showing"] == "36" }
end

js(%{void document.activeElement.blur()})
rest = shown.call
x, y = js("window.liquidGlassSliderProbe.point(0.36)")
@page.mouse.move(x: x + 6, y: y)
@page.mouse.down
expect("a press on the glass swells it into the lens, and does not move the value") do
  swollen = within.call(2) { shown.call > rest * 1.3 }
  note("pixels drawn at rest and held", [ rest, shown.call ])
  swollen && value.call == 36
end
width = js("window.liquidGlassSliderProbe.width()")
10.times { |step| @page.mouse.move(x: x + 6 + (80 * (step + 1) / 10.0), y: y); sleep 0.016 }
expected = 36 + (80.0 / width * 100).round
expect("dragged 80 px, the value moves by 80 px of the track (from where the glass was taken)") do
  note("value after the drag, and expected", [ value.call, expected ])
  within.call(2) { (value.call - expected).abs <= 1 } && attr(input, "value") == value.call.to_i.to_s
end
@page.mouse.up
expect("let go, the lens closes back to the pill") { within.call(3) { (shown.call - rest).abs < rest * 0.1 } }

x, y = js("window.liquidGlassSliderProbe.point(0.9)")
@page.mouse.move(x: x, y: y)
@page.mouse.down
expect("a press on the track away from the glass jumps the value there") { within.call(2) { value.call == 90 } }
@page.mouse.up
expect("and the fill follows: the canvas shows it at 75% of the track") do
  within.call(3) { at.call(0.75)["filled"] } && within.call(4) { !reel.call["rolling"] && reel.call["showing"] == "90" }
end
expect("the form submits the value under its name") do
  js(%{new FormData(document.getElementById("liquid-glass-slider-form")).get("brightness")}) == "90"
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "reduce" } ])

# What a Turbo morph does to the server's markup: the ready mark, the
# canvas's size and its surface property go, and turbo:morph-element bubbles.
js(<<~JS)
  (() => {
    const root = document.getElementById("brightness");
    const canvas = root.querySelector('[data-slot="liquid-glass-slider-canvas"]');
    root.removeAttribute("data-liquid-glass-slider-ready");
    for (const name of ["width", "height", "style"]) canvas.removeAttribute(name);
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
    return true;
  })()
JS
expect("after a morph the glass is mounted again: sized, drawn and marked ready") do
  within.call(5) { ready.call && shown.call > 2000 } && at.call(0.75)["filled"]
end
