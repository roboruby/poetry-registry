# frozen_string_literal: true

# The count springs as the original's does: stiffness 100, damping 60 and
# mass 1, so overdamped that the count to 12,480 creeps up and never passes
# it (4,795 at 0.3 s, 10,168 at 1 s, 12,405 at 3 s and 12,478 at 5 s, worked
# out with the engine's own formula; poetry-motion's gentle spring, which
# the port used before, shows 10,457 at 0.3 s). The proof runs with motion
# reduced, where the ticker shows its number still, so the steps turn
# motion on for the page (data-motion="full", the switch poetry-motion
# reads), put a fresh copy of the 12,480 in place so its controller
# connects again and counts, and read the digits each time they change.
# The bands take a reading two frames early or late.
ticker = '[data-slot="magicui-number-ticker"] [data-slot="number-ticker"]'
digits = '[data-slot="number-ticker-display"]'

expect("every count springs at stiffness 100, damping 60 and mass 1") do
  js(%(Array.from(document.querySelectorAll('#{ticker}')).map((t) => t.getAttribute("data-poetry--motion--number-ticker-spring-value")))).uniq == [ "100 60 1" ]
end

js(<<~JS)
  (() => {
    document.documentElement.dataset.motion = "full";
    const ticker = Array.from(document.querySelectorAll('#{ticker}')).find((t) => t.querySelector('#{digits}').textContent.trim() === "12,480");
    ticker.scrollIntoView({ block: "center" });
    const copy = ticker.cloneNode(true);
    const shown = copy.querySelector('#{digits}');
    window.countReadings = [];
    new MutationObserver(() => window.countReadings.push([performance.now(), Number(shown.textContent.replace(/[^\\d.]/g, ""))]))
      .observe(shown, { childList: true, characterData: true, subtree: true });
    ticker.replaceWith(copy);
    return true;
  })()
JS
wait 5.6
readings = js("window.countReadings")
start = readings.first&.first
at = ->(seconds) { readings.min_by { |time, _| (time - start - (seconds * 1000)).abs }&.last }

note("the count at 0.3, 1, 3 and 5 s", [ 0.3, 1, 3, 5 ].map { at.call(_1) })
expect("with motion on, the count starts from 0 (within its first frame)") { readings.first&.last.to_f.between?(0, 500) && readings.size > 1 }
expect("0.3 s in it shows about 4,795") { at.call(0.3)&.between?(4_300, 5_300) }
expect("1 s in, about 10,168") { at.call(1)&.between?(10_000, 10_350) }
expect("3 s in, about 12,405") { at.call(3)&.between?(12_390, 12_420) }
expect("5 s in, about 12,478, still short of the number") { at.call(5)&.between?(12_470, 12_479) }
expect("it never passes 12,480") { readings.any? && readings.all? { |_, count| count <= 12_480 } }
