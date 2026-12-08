# frozen_string_literal: true

# The original's variants, transition and rich triggers. In the variant
# demo a trigger holds markup, a chevron beside the question that turns a
# quarter when its section opens, with no chevron of Poetry's; opening runs
# the panel's height and its content's scale from 70% on the spring of 120
# and 20 (its settling time, about 0.58 s, and a linear() easing), and
# closing runs them back. The first accordion keeps its 0.2 s eased fade.
# The steps turn the reduced-motion preference off for the page.
variants = '[data-slot="motion-primitives-accordion"][data-effect="variants"]'
trigger = "#{variants} [data-slot=\"accordion-trigger\"]"
panel = "#{variants} [data-slot=\"accordion-content\"]"
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
# Clicks the first trigger in the same task as it starts recording, every
# frame for a while, the first panel's content scale and opacity and the panel's height.
watch = lambda do
  js(<<~JS)
    (() => {
      const panel = document.querySelector('#{panel}');
      window.frames = [];
      const start = performance.now();
      const frame = () => {
        const now = performance.now() - start;
        const content = panel.firstElementChild;
        const style = content ? getComputedStyle(content) : null;
        window.frames.push([Math.round(now), style?.scale, style?.opacity, panel.getBoundingClientRect().height]);
        if (now < 1100) requestAnimationFrame(frame);
      };
      document.querySelector('#{trigger}').click();
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
scales = ->(frames) { frames.filter_map { (s = _1[1].to_s) == "none" || s.empty? ? nil : s.split.first.to_f } }

expect("the trigger holds the host's markup, a chevron beside the question") do
  js(%{(() => { const t = document.querySelector('#{trigger}'); return !!t.querySelector('div > svg') && t.textContent.includes("How do I start"); })()})
end
expect("and Poetry's chevron is gone") do
  js(%{getComputedStyle(document.querySelector('#{trigger} [data-slot="accordion-trigger-icon"]')).display}) == "none"
end
timing = js(%{(() => { const s = getComputedStyle(document.querySelector('#{panel}')); return [s.animationDuration, s.animationTimingFunction.slice(0, 30)]; })()})
note("the variant panel's duration and easing", timing)
expect("the spring of 120 and 20 times it: about 0.58 s on a linear() easing") { timing[0] == "0.579s" && timing[1].start_with?("linear(") }
expect("the first accordion keeps its 0.2 s eased fade") do
  js(%{getComputedStyle(document.querySelector('[data-slot="motion-primitives-accordion"][data-effect="fade"] [data-slot="accordion-content"]')).animationDuration}) == "0.2s"
end

watch.call
wait 1.3
frames = js("window.frames")
opening = scales.(frames)
note("the content's scale while it opens, first frames", opening.first(5))
expect("opening, the content scales up from 70%") { opening.any? { _1.between?(0.7, 0.8) } && opening.any? { _1 > 0.9 && _1 < 1 } }
expect("and the panel grows") { frames.map(&:last).uniq.size > 4 }
expect("the chevron turns a quarter") do
  sleep 0.3
  js(%{getComputedStyle(document.querySelector('#{trigger} div > svg')).rotate}) == "90deg"
end

watch.call
wait 1.3
closing = scales.(js("window.frames"))
expect("closing, it scales back down toward 70%") { closing.any? { _1 < 0.85 } }
expect("and the section closes") { js(%{document.querySelector('#{trigger}').getAttribute("aria-expanded")}) == "false" }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "reduce" } ])
