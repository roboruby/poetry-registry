# frozen_string_literal: true

# The original's variants, transition and onIndexChange. In the custom
# variants demo the phrases run on the spring of 900, 80 and 10 (its
# settling time and a linear() easing); at a turn the next phrase comes up
# out of its 4px blur while the last blurs away, and the loop dispatches
# a change with the new index. The steps turn the reduced-motion
# preference off and put the loop back on the page, so it connects again.
loop_root = '[data-slot="motion-primitives-text-loop"][data-variants]'
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
@page.mouse.move(x: 2, y: 2)
timing = js(%{(() => { const s = getComputedStyle(document.querySelector('#{loop_root} [data-slot="word-rotate-word"]')); return [s.transitionDuration, s.transitionTimingFunction.slice(0, 20)]; })()})
note("a phrase's transition duration and easing", timing)
expect("the spring of 900, 80 and 10 times the phrases on a linear() easing") do
  timing[0].split(", ").uniq.size == 1 && timing[0].to_f.between?(1, 2.5) && timing[1].start_with?("linear(")
end
expect("a waiting phrase rests at the initial look, blurred and faded") do
  js(%{(() => { const s = getComputedStyle(document.querySelectorAll('#{loop_root} [data-slot="word-rotate-word"]')[1]); return [s.opacity, s.filter]; })()}) == [ "0", "blur(4px)" ]
end

js(<<~JS)
  (() => {
    const old = document.querySelector('#{loop_root}');
    const root = old.cloneNode(true);
    old.replaceWith(root);
    window.changes = [];
    root.addEventListener("community--motion-primitives-text-loop:change", (event) => window.changes.push(event.detail.index));
    const words = () => root.querySelectorAll('[data-slot="word-rotate-word"]');
    window.frames = [];
    const start = performance.now();
    const frame = () => {
      const now = performance.now() - start;
      const [first, second] = words();
      window.frames.push([Math.round(now), getComputedStyle(second).filter, getComputedStyle(first).filter]);
      if (now < 3200) requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
    return true;
  })()
JS
wait 3.4
frames = js("window.frames")
blur = ->(filter) { filter.to_s[/blur\((\d+\.?\d*)px\)/, 1]&.to_f }
coming = frames.map { blur.(_1[1]) }.compact
leaving = frames.map { blur.(_1[2]) }.compact
note("the second phrase's blur as it comes in, every tenth frame", coming.each_slice(10).map(&:first))
expect("at the turn the next phrase comes up out of its blur") { coming.any? { _1 > 0.1 && _1 < 3.9 } && coming.last < 0.1 }
expect("while the last one blurs away") { leaving.any? { _1 > 0.1 && _1 < 3.9 } }
note("the change events' indexes", js("window.changes"))
expect("the turn dispatches a change with index 1, the original's onIndexChange") { js("window.changes").first == 1 }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "reduce" } ])

# Items with markup of their own: each phrase keeps its icon, and a screen
# reader hears the first one's words.
rich = %{[...document.querySelectorAll('[data-slot="motion-primitives-text-loop"]')].find((loop) => loop.querySelector("svg"))}
expect("each phrase with markup keeps its icon and its words") do
  js(%{[...#{rich}.querySelectorAll('[data-slot="word-rotate-word"]')].map((word) => [word.querySelectorAll("svg").length, word.textContent.trim()])}) ==
    [ [ 1, "quick" ], [ 1, "light" ], [ 1, "yours" ] ]
end
expect("a screen reader hears the first one's words") { js(%{#{rich}.querySelector(".sr-only")?.textContent.trim()}) == "quick" }
