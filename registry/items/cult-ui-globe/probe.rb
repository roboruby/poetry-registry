# frozen_string_literal: true

# The first globe is the plain one, the second carries the title and the
# ring. Each draws with the globe kernel: the kernel anchors every place
# and says on :root which face the viewer, and the chips of those show,
# sharp, over their places while the rest stay hidden and blurred.
#
# Motion is reduced at first: the globe stands still, a sideways drag and
# the arrow keys turn it at once, and the ring holds. With data-motion
# "full" the globe turns 0.18 radians a second, 0.8 of that under the
# pointer, the ring turns, a fast drag glides on after the release and
# slows to a stop, and a tilt pulled past 0.4 eases back to it.
plain = '[data-slot="cult-ui-globe"]'
canvas = "#{plain} canvas"

# Polls until the block answers true or the deadline passes.
until_true = lambda do |seconds = 5, &check|
  deadline = Time.now + seconds
  loop do
    break true if check.call
    break false if Time.now > deadline

    sleep 0.1
  end
end

chips = lambda do |nth = 0|
  js(<<~JS)
    (() => {
      const globe = document.querySelectorAll('[data-slot="cult-ui-globe"]')[#{nth}];
      const box = globe.getBoundingClientRect();
      return Array.from(globe.querySelectorAll('[data-slot="cult-ui-globe-marker"], [data-slot="cult-ui-globe-arc"]')).map((chip) => {
        const rect = chip.getBoundingClientRect();
        const style = getComputedStyle(chip);
        return { words: chip.textContent.trim(), opacity: Number(style.opacity), filter: style.filter,
                 left: rect.left - box.left, top: rect.top - box.top };
      });
    })()
  JS
end
shown = ->(nth = 0) { chips.call(nth).select { _1["opacity"] > 0.99 } }
places = ->(nth = 0) { chips.call(nth).to_h { [ _1["words"], [ _1["left"].round, _1["opacity"].round(2) ] ] } }

# The controller's own turn, offsets and glide, read through Stimulus.
globe = lambda do
  js(<<~JS)
    (() => {
      const it = window.Stimulus.getControllerForElementAndIdentifier(document.querySelector('#{plain}'), "community--cult-ui-globe");
      return { turned: it.turned, phi: it.offset.phi, theta: it.offset.theta, glide: Math.abs(it.glide.phi) + Math.abs(it.glide.theta), at: performance.now() };
    })()
  JS
end
rate = lambda do |seconds = 1.2|
  first = globe.call
  sleep seconds
  last = globe.call
  (last["turned"] - first["turned"]) / ((last["at"] - first["at"]) / 1000.0)
end
middle = lambda do
  js("(() => { const c = document.querySelector('#{canvas}'); c.scrollIntoView({ block: 'center' }); " \
     "const r = c.getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2, r.height]; })()")
end
drag = lambda do |from, to, steps: 8|
  @page.mouse.move(x: from[0], y: from[1])
  @page.mouse.down
  steps.times { |step| @page.mouse.move(x: from[0] + ((to[0] - from[0]) * (step + 1) / steps), y: from[1] + ((to[1] - from[1]) * (step + 1) / steps)) }
  @page.mouse.up
end

facing = <<~JS
  (() => {
    const ids = JSON.parse(document.querySelector('#{plain}').getAttribute("data-community--cult-ui-globe-markers-value"));
    const root = getComputedStyle(document.documentElement);
    return ids.filter(({ id }) => root.getPropertyValue("--cobe-visible-" + id) !== "").length;
  })()
JS
expect("the kernel has drawn: the places that face the viewer are set on :root") { until_true.call(8) { js(facing).positive? } }
expect("the canvas is drawn and shown") { until_true.call { attr(canvas, "data-ready") == "" } }
expect("some chips show over their places, and the rest stay hidden") do
  until_true.call { shown.call.size.between?(1, chips.call.size - 1) }
end
note "chips at rest", chips.call
expect("a shown chip is sharp") { shown.call.all? { _1["filter"] == "none" } }
expect("a hidden chip is blurred") { chips.call.reject { _1["opacity"] > 0.99 }.all? { _1["filter"].include?("blur") } }
expect("every shown chip sits over its globe") do
  shown.call.all? { _1["left"].between?(-60, 580) && _1["top"].between?(-40, 560) }
end
expect("the canvas is an image named for its places") do
  attr(canvas, "role") == "img" && attr(canvas, "aria-label").to_s.include?("San Francisco") && attr(canvas, "aria-label").include?("SF → Tokyo")
end

held = globe.call["turned"]
wait 0.6
expect("motion reduced, the globe does not turn on its own") { globe.call["turned"] == held && held.zero? }

before = places.call
at = middle.call
drag.call(at, [ at[0] + 80, at[1] ])
expect("a sideways drag turns it at once: a chip moves with its place") { until_true.call { places.call != before } }
expect("and leaves no glide behind") { globe.call["glide"].zero? && globe.call["phi"] > 0.2 }

before = places.call
focus canvas
press "ArrowLeft"
press "ArrowLeft"
expect("the arrow keys turn it too") { until_true.call { places.call != before } }
note "after the keys", globe.call

expect("the second globe has its title and its ring") do
  text('[data-slot="cult-ui-globe-heading"]') == "CULT PRO" &&
    text('[data-slot="cult-ui-globe-ring"]').start_with?("Ship-ready sections · Ship-ready")
end
expect("the plain globe has neither") do
  js("document.querySelector('#{plain}').querySelector('[data-slot=\"cult-ui-globe-heading\"], [data-slot=\"cult-ui-globe-ring\"]') === null")
end
ring = "getComputedStyle(document.querySelector('[data-slot=\"cult-ui-globe-ring\"]')).animationName"
expect("motion reduced, the ring holds still") { js(ring) == "none" }
expect("the second globe's chips show too, on anchors of its own") { until_true.call { shown.call(1).any? } }
expect("no chip carries a style attribute") { count('[data-slot="cult-ui-globe-marker"][style], [data-slot="cult-ui-globe-arc"][style]').zero? }

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the globe starts to turn") { until_true.call { globe.call["turned"].positive? } }
expect("and the ring turns") { js(ring) == "community-cult-ui-globe-orbit" }
@page.mouse.move(x: 4, y: 4)
free = rate.call
note "turn, radians a second", free
expect("it turns about 0.18 radians a second") { free.between?(0.12, 0.2) }
hover canvas
under = rate.call
note "under the pointer", under
expect("under the pointer it turns at about 0.8 of that") { (under / free).between?(0.65, 0.92) }
@page.mouse.move(x: 4, y: 4)

before = places.call
expect("a chip follows its place as the globe turns") { until_true.call { places.call != before } }

at = middle.call
drag.call([ at[0] - 60, at[1] ], [ at[0] + 60, at[1] ], steps: 3)
released = globe.call["phi"]
expect("a fast drag glides on after the release") { until_true.call(2) { globe.call["phi"] > released + 0.2 } }
expect("and the glide slows to a stop") { until_true.call(8) { globe.call["glide"] < 0.0002 } }

at = middle.call
drag.call([ at[0], at[1] + (at[2] / 2) - 10 ], [ at[0], at[1] - (at[2] / 2) - 150 ], steps: 10)
note "tilt after an upward drag", globe.call["theta"]
expect("a tilt pulled past 0.4 eases back to it") { until_true.call(6) { globe.call["theta"].between?(-0.405, 0.4) } }
js("delete document.documentElement.dataset.motion")
