# frozen_string_literal: true

# The original's variants play as given: the custom group's items start
# blurred, 60px up and tipped back 90 degrees, and reach their own style
# on a spring, each a little after the one before; a preset group still
# plays its preset. The steps turn the reduced-motion preference off and
# put the groups back on the page, so their controllers connect again.
groups = '[data-slot="motion-primitives-animated-group"]'
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
# Puts every group back, then records each frame's transform (inline, where
# the engine writes it), filter and opacity (computed, as Web Animations
# run them) on the nth group's first two items for a while.
watch = lambda do |nth|
  js(<<~JS)
    (() => {
      const groups = [...document.querySelectorAll('#{groups}')];
      for (const group of groups) group.replaceWith(group.cloneNode(true));
      const items = [...document.querySelectorAll('#{groups}')[#{nth}].children].slice(0, 2);
      window.frames = [];
      const until = performance.now() + 1500;
      const frame = () => {
        window.frames.push(items.map((item) => { const style = getComputedStyle(item); return [item.style.transform, style.filter, style.opacity]; }));
        if (performance.now() < until) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
custom = js(%{[...document.querySelectorAll('#{groups}')].findIndex((group) => group.parentElement.textContent.includes("Custom variants"))})
expect("the demo has a custom variants group") { custom.to_i >= 0 }
watch.(custom)
wait 1.7
frames = js("window.frames")
first = frames.map(&:first)
note("the first item's transform, filter and opacity, first frames", first.first(3))
expect("the first item starts blurred, up and tipped back") do
  first.any? { |transform, filter, _| transform.to_s.include?("rotateX") && transform.to_s.include?("translateY(-") && filter.to_s.include?("blur") }
end
expect("it overshoots past rest on the spring's bounce") { first.any? { |transform, _, _| transform.to_s[/translateY\((\d+\.?\d*)px\)/, 1].to_f > 0.5 } }
# The first frame where an item has left -60px, its hidden offset.
moved = ->(look) { (y = look[0].to_s[/translateY\((-?\d+\.?\d*)px\)/, 1]) && y.to_f > -59 }
first_start = frames.index { moved.(_1[0]) }
second_start = frames.index { moved.(_1[1]) }
note("frames until the first and second items move", [ first_start, second_start ])
expect("the second item starts after the first") { first_start && second_start && second_start > first_start }
expect("and both rest at their own style") { js(%{[...document.querySelectorAll('#{groups}')[#{custom}].children].every((item) => !item.style.transform && !item.style.filter)}) }

watch.(1)
wait 0.4
bounce = js("window.frames").map { _1.first.first.to_s }
expect("a preset group still plays its preset (bounce drops from 50px up)") { bounce.any? { _1.include?("translateY(-") } }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "reduce" } ])
