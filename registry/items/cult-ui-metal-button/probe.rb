# frozen_string_literal: true

# Sixteen metal buttons draw their rings: the metal on the button's edge,
# the face clear. Under reduced motion every ring holds its first frame,
# the pause control reads Play metal and the hint says why. Gold sets the
# preset on every button, moves aria-pressed to itself, names the dark
# panel's button Gold and warms the rings. With motion on the rings run;
# Pause stops Get started's and its own ring (the others run on), flips
# the control's name, title and aria-pressed, and Get started still takes
# a click; Play runs them again.
root = '[data-slot="cult-ui-metal-button"]'
ring = '[data-slot="cult-ui-metal-button-ring"]'
start = "#metal-get-started"
start_button = '#metal-get-started > [data-slot="button"]'
continue_root = %{document.querySelector('#{root}:not([data-metal-variant="circle"])')}
toggle = '[data-cult-ui-metal-button-pause="toggle"]'
gold = '[data-cult-ui-metal-button-preset="gold"]'
chromatic = '[data-cult-ui-metal-button-preset="chromatic"]'
panel = %(.dark #{root})

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# Counts each ring canvas's copies from the shared sheet, from here on.
js(<<~JS)
  (() => {
    if (window.metalProbeCopies) return true;
    window.metalProbeCopies = new WeakMap();
    const draw = CanvasRenderingContext2D.prototype.drawImage;
    CanvasRenderingContext2D.prototype.drawImage = function (...args) {
      const canvas = this.canvas;
      if (canvas && canvas.dataset && canvas.dataset.slot === "cult-ui-metal-button-ring") {
        window.metalProbeCopies.set(canvas, (window.metalProbeCopies.get(canvas) || 0) + 1);
      }
      return draw.apply(this, args);
    };
    return true;
  })()
JS

ring_of = ->(element) { %{(#{element}).querySelector('#{ring}')} }
copies = ->(element) { js(%{window.metalProbeCopies.get(#{ring_of.call(element)}) || 0}) }
# The ring's pixels: a digest, the top edge's most opaque pixel, the
# centre's alpha, and the average red less blue where the metal shows.
pixels = lambda do |element|
  js(<<~JS)
    (() => {
      const canvas = #{ring_of.call(element)};
      const { width, height } = canvas;
      const data = canvas.getContext("2d").getImageData(0, 0, width, height).data;
      let digest = 0, edge = 0, warmth = 0, shown = 0;
      for (let index = 0; index < data.length; index += 4) {
        digest = (digest * 31 + data[index] + data[index + 1] * 3 + data[index + 2] * 7 + data[index + 3] * 11) % 1000000007;
        if (data[index + 3] > 0) { warmth += data[index] - data[index + 2]; shown++; }
      }
      for (let x = Math.floor(width * 0.3); x < width * 0.7; x++) edge = Math.max(edge, data[x * 4 + 3]);
      const middle = (Math.floor(height / 2) * width + Math.floor(width / 2)) * 4 + 3;
      return { digest, edge, centre: data[middle], warmth: shown ? warmth / shown : 0 };
    })()
  JS
end
start_el = %{document.querySelector("#{start}")}
toggle_el = %{document.querySelector('#{toggle}')}
hint = -> { js(%{Array.from(document.querySelectorAll("#metal-hint span")).filter((span) => span.offsetParent).map((span) => span.textContent).join("")}) }
# Whether a ring's copies and pixels stay as they are for a while.
holds_still = lambda do |element, seconds = 1.0|
  before = [ copies.call(element), pixels.call(element)["digest"] ]
  sleep seconds
  [ copies.call(element), pixels.call(element)["digest"] ] == before
end
# Whether a ring's copies move on; the ring is brought into view first,
# as a ring off screen stands still.
advances = lambda do |element|
  js(%{void (#{element}).scrollIntoView({ block: "center" })})
  sleep 0.3
  first = copies.call(element)
  within.call(3) { copies.call(element) >= first + 3 }
end

expect("sixteen metal buttons render, each inside its own ring") do
  count(root) == 16 &&
    js(%{Array.from(document.querySelectorAll('#{root}')).every((el) => el.querySelector('[data-slot="button"] #{ring}'))})
end
expect("every ring is drawn (data-ready)") do
  within.call(5) { js(%{document.querySelectorAll('#{root}[data-ready]').length}) == 16 }
end
expect("Get started's ring holds metal on its edge and leaves the face clear") do
  shown = pixels.call(start_el)
  note("ring pixels", shown)
  shown["edge"] > 40 && shown["centre"].zero?
end
expect("the ring takes the button's corners") do
  js(%{getComputedStyle(#{ring_of.call(start_el)}).borderTopLeftRadius}) ==
    js(%{getComputedStyle(document.querySelector('#{start_button}')).borderTopLeftRadius})
end

expect("under reduced motion every ring stands still") do
  js(%{document.querySelectorAll('#{root}[data-paused]').length}) == 16 && holds_still.call(start_el)
end
expect("the pause control reads Play metal, pressed, and the hint says reduced motion is on") do
  attr(toggle, "aria-label") == "Play metal" && attr(toggle, "title") == "Play metal" &&
    attr(toggle, "aria-pressed") == "true" && hint.call.start_with?("Reduced motion is on")
end

before = pixels.call(start_el)["warmth"]
click gold
expect("Gold sets the preset on every metal button") do
  within.call(2) do
    js(%{Array.from(document.querySelectorAll('#{root}')).every((el) => el.dataset.preset === "gold" && } +
       %{el.getAttribute("data-community--cult-ui-metal-button-preset-value") === "gold")})
  end
end
expect("Gold is pressed and Chromatic is not") { attr(gold, "aria-pressed") == "true" && attr(chromatic, "aria-pressed") == "false" }
expect("the dark panel's button reads Gold") { text(panel) == "Gold" }
expect("the still ring is drawn again in gold: warmer") do
  within.call(2) do
    after = pixels.call(start_el)["warmth"]
    after > before && after.positive?
  end
end
expect("and stays still after the preset changes") { holds_still.call(start_el, 0.6) }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
expect("with motion on Get started's ring runs") { advances.call(start_el) }
expect("the pause control reads Pause metal, pressed, and the hint gives the tip") do
  within.call(2) { attr(toggle, "aria-label") == "Pause metal" } && attr(toggle, "title") == "Pause metal" &&
    attr(toggle, "aria-pressed") == "true" && hint.call.start_with?("Tip:")
end

click toggle
expect("Pause names the control Play metal and unpresses it") do
  within.call(2) { attr(toggle, "aria-label") == "Play metal" } && attr(toggle, "title") == "Play metal" &&
    attr(toggle, "aria-pressed") == "false" && js(%{#{toggle_el}.hasAttribute("data-paused")})
end
expect("Pause stops Get started's ring and the control's own") do
  sleep 0.2
  js(%{#{start_el}.hasAttribute("data-paused")}) && holds_still.call(start_el) &&
    holds_still.call(%{#{toggle_el}.closest('#{root}')}, 0.4)
end
expect("the rings outside the interactive group run on") { advances.call(continue_root) }

js(%{void document.querySelector('#{start_button}').addEventListener("click", () => { window.metalProbeClicks = (window.metalProbeClicks || 0) + 1 })})
click start_button
expect("Get started still takes a click while its ring is paused") do
  js("window.metalProbeClicks") == 1 && js(<<~JS)
    (() => {
      const button = document.querySelector('#{start_button}');
      const box = button.getBoundingClientRect();
      return button.contains(document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2));
    })()
  JS
end

click toggle
expect("Play runs the ring again, pressed, reading Pause metal") do
  within.call(2) { attr(toggle, "aria-label") == "Pause metal" } && attr(toggle, "aria-pressed") == "true" &&
    !js(%{#{toggle_el}.hasAttribute("data-paused")}) && advances.call(start_el)
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
expect("reduced motion again holds the ring still") do
  within.call(2) { js(%{#{start_el}.hasAttribute("data-paused")}) } && holds_still.call(start_el, 0.6)
end
