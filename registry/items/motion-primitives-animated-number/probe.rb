# frozen_string_literal: true

# The count springs as the original's does, on the spring it falls back to
# (stiffness 100, damping 10, mass 1): the count to 12,480 passes it by
# about a sixth and settles back (14,032 at 0.3 s, 14,515 at its furthest,
# 12,507 at 1 s and 12,480 from about 2.1 s, worked out with the engine's
# own formula; poetry-motion's gentle spring, which the port used before,
# never passes 12,480). The proof runs with motion reduced, where the number
# shows still, so the steps turn motion on for the page
# (data-motion="full", the switch poetry-motion reads), put a fresh copy of
# the counting number in place so its controller connects again and counts
# on load, and read the digits each time they change. The bands take a
# reading two frames early or late.
ticker = '[data-slot="motion-primitives-animated-number"] [data-slot="number-ticker"]'
digits = '[data-slot="number-ticker-display"]'

expect("every number springs at stiffness 100, damping 10 and mass 1") do
  js(%(Array.from(document.querySelectorAll('#{ticker}')).map((t) => t.getAttribute("data-poetry--motion--number-ticker-spring-value")))).uniq == [ "100 10 1" ]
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
wait 3.4
readings = js("window.countReadings")
start = readings.first&.first
at = ->(seconds) { readings.min_by { |time, _| (time - start - (seconds * 1000)).abs }&.last }
furthest = readings.map(&:last).max

note("the count at 0.3, 1 and 3 s, and its furthest", [ 0.3, 1, 3 ].map { at.call(_1) } << furthest)
expect("with motion on, the count starts from 0 (within its first frame)") { readings.first&.last.to_f.between?(0, 500) && readings.size > 1 }
expect("0.3 s in it has passed 12,480, at about 14,032") { at.call(0.3)&.between?(13_200, 14_450) }
expect("at its furthest it reaches about 14,515") { furthest.to_f.between?(14_400, 14_530) }
expect("1 s in it is back near the number, at about 12,507") { at.call(1)&.between?(12_470, 12_530) }
expect("3 s in it rests on 12,480") { at.call(3) == 12_480 && readings.last&.last == 12_480 }

# A new value from the server, by a real Turbo morph: the stream carries the
# number already written, and the digits still spring from the one that was
# showing, never flashing the new one first, pass it on this spring and rest.
js(<<~JS)
  (() => {
    const root = Array.from(document.querySelectorAll('[data-slot="motion-primitives-animated-number"]')).find((r) => r.textContent.includes("12,480"));
    root.id = "morphed-number";
    const next = root.cloneNode(true);
    next.querySelector('[data-slot="number-ticker"]').setAttribute("data-poetry--motion--number-ticker-value-value", "20000");
    const texts = document.createTreeWalker(next, NodeFilter.SHOW_TEXT);
    while (texts.nextNode()) texts.currentNode.data = texts.currentNode.data.replace("12,480", "20,000");
    window.morphReadings = [];
    const until = performance.now() + 3300;
    const read = () => {
      window.morphReadings.push(Number(document.querySelector('#morphed-number #{digits}').textContent.replace(/[^\\d.]/g, "")));
      if (performance.now() < until) requestAnimationFrame(read);
    };
    window.Turbo.renderStreamMessage(`<turbo-stream action="replace" method="morph" target="morphed-number"><template>${next.outerHTML}</template></turbo-stream>`);
    requestAnimationFrame(read);
    return true;
  })()
JS
wait 3.6
changes = js("window.morphReadings")
note("the digits after a morph to 20,000", changes.each_slice(12).map(&:first))
expect("a morphed value starts from the number shown, not from 0 or from the new one") { changes.first(3).all? { _1.between?(12_400, 14_000) } }
expect("springs past the new one") { changes.max.between?(20_500, 22_000) }
expect("and rests on it") { changes.last == 20_000 }
expect("a screen reader is given the new number") { text("#morphed-number .sr-only") == "20,000" }
