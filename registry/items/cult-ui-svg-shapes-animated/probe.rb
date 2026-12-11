# frozen_string_literal: true

# With motion reduced (the probe's start) every shape is drawn at once.
# Motion turned on arms the shapes: one far down the page is undrawn until
# it is scrolled to, then draws within a deadline, each element carrying
# its place and duration. Replay arms every shape again, one out of view
# included, and each draws when it is on screen. The centre dot of the Sri
# Yantra fades in, and motion reduced again shows everything drawn.
# The machine may be loaded: every state is waited for with a deadline.
settle = lambda do |limit = 6, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

js(<<~JS)
  (() => {
    const all = () => [...document.querySelectorAll('svg[data-slot="cult-ui-svg-shapes-animated"]')];
    window.shapeOf = (title) => all().find((svg) => svg.querySelector("title").textContent === title);
    window.shapeDashes = (title) => [...window.shapeOf(title).querySelectorAll('[data-draw-el="stroke"]')].map((el) => getComputedStyle(el).strokeDasharray);
    window.shapeCount = () => all().length;
    window.shapesIn = (draw) => all().filter((svg) => svg.dataset.draw === draw).length;
    window.shapeTiming = (title) => {
      const els = [...window.shapeOf(title).querySelectorAll("[data-draw-el]")];
      const p = "--community-cult-ui-svg-shapes-animated";
      return [els.length, els[70].style.getPropertyValue(p + "-delay"), els[70].style.getPropertyValue(p + "-duration"), els[85].dataset.duration];
    };
    window.shapeDotOpacity = (title) => getComputedStyle(window.shapeOf(title).querySelector('[data-draw-el="fade"]')).opacity;
  })()
JS
dashes = ->(title) { js("window.shapeDashes(#{title.to_json})") }
state = ->(title) { js("window.shapeOf(#{title.to_json}).dataset.draw") }
scroll_to = ->(title) { js("void window.shapeOf(#{title.to_json}).scrollIntoView({ block: 'center' })") }

far = "Dodecahedron wireframe projection"
first = "Equilateral triangle shape"
metatron = "Metatron's Cube — 13 circles connected by lines"
sri = "Sri Yantra — nine interlocking triangles"

expect("the page holds 43 shapes") { js("window.shapeCount()") == 43 }
expect("every shape is named for assistive technology") do
  js("[...document.querySelectorAll('svg[data-slot=\"cult-ui-svg-shapes-animated\"]')].every((s) => s.getAttribute('role') === 'img' && s.querySelector('title').textContent.length > 0)")
end
expect("motion reduced, every shape stays drawn") do
  settle.call { js("window.shapesIn('still')") == 43 } &&
    dashes.call(far).none? { |dash| dash.match?(/\A0px,? 1px\z/) }
end

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the shape far down the page is armed and undrawn") do
  settle.call { state.call(far) == "armed" && dashes.call(far).all? { |dash| dash.match?(/\A0px,? 1px\z/) } }
end
expect("the one in view has drawn") { settle.call { state.call(first) == "drawn" && dashes.call(first).all? { |dash| dash.match?(/\A1px,? 1px\z/) } } }

timing = js("window.shapeTiming(#{metatron.to_json})")
note "Metatron's elements, the 71st's delay and duration", timing
expect("Metatron's lines take 0.45 s from their place in the order, its nodes 0.55") do
  timing[0] == 91 && timing[1] == "630ms" && timing[2] == "0.45s" && timing[3] == "0.55"
end

scroll_to.call(far)
expect("scrolled to, the far shape draws within a deadline") do
  settle.call { state.call(far) == "drawn" && dashes.call(far).all? { |dash| dash.match?(/\A1px,? 1px\z/) } }
end

scroll_to.call(sri)
expect("the Sri Yantra's centre dot fades in once it is on screen") do
  settle.call do
    js("window.shapeDotOpacity(#{sri.to_json})") == "1"
  end
end

js("void (window.replayed = 0, document.addEventListener(\"community--cult-ui-svg-shapes-animated:replay\", () => { window.replayed += 1 }))")
js("document.querySelectorAll('[data-cult-ui-svg-shapes-animated-replay]')[4].click()")
expect("Replay arms every shape again") { settle.call { js("window.replayed") == 43 } }
expect("one out of view waits undrawn") { state.call(first) == "armed" && dashes.call(first).all? { |dash| dash.match?(/\A0px,? 1px\z/) } }
expect("the Sri Yantra, on screen, draws again") do
  settle.call { state.call(sri) == "drawn" && dashes.call(sri).all? { |dash| dash.match?(/\A1px,? 1px\z/) } }
end
scroll_to.call(first)
expect("and the one out of view draws when it is scrolled to") do
  settle.call { state.call(first) == "drawn" && dashes.call(first).all? { |dash| dash.match?(/\A1px,? 1px\z/) } }
end

click text: "Replay animations"
expect("a click on a Replay button itself does the same") { settle.call { js("window.replayed") == 86 } }

js("document.documentElement.dataset.motion = 'reduce'")
expect("motion reduced again draws every shape at once") do
  settle.call { js("window.shapesIn('still')") == 43 }
end
js("delete document.documentElement.dataset.motion")
