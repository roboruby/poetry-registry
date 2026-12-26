# frozen_string_literal: true

# The trigger's words travel to the note's placeholder as the panel grows,
# and back as it shrinks, as the original demo's second shared piece does: a
# copy flies between the two places while both wait hidden, and is gone
# once it lands. The placeholder hides once the note has words, and the
# panel closes on Escape with focus back on the trigger. Motion is turned
# on for the page, since the probe runs with it reduced.
trigger_label = '[data-slot="motion-primitives-morphing-popover-trigger"] [data-slot="motion-primitives-morphing-popover-label"]'
panel_label = '[data-slot="motion-primitives-morphing-popover-content"] [data-slot="motion-primitives-morphing-popover-label"]'
box = ->(selector) { js(%{(() => { const b = document.querySelector('#{selector}').getBoundingClientRect(); return [b.left, b.top]; })()}) }

# Records, every frame for a while, where the flying copy is.
watch = lambda do
  js(<<~JS)
    (() => {
      window.flight = [];
      const until = performance.now() + 700;
      const frame = () => {
        const copy = Array.from(document.body.children).find((element) => element.style.position === "fixed" && element.textContent.trim() === "Add Note");
        if (copy) { const b = copy.getBoundingClientRect(); window.flight.push([b.left, b.top]); }
        if (performance.now() < until) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
# Whether some recorded place lies strictly between two places, on both axes.
between = lambda do |places, from, to|
  places.any? do |left, top|
    [ [ left, from[0], to[0] ], [ top, from[1], to[1] ] ].all? { |at, a, b| at > [ a, b ].min + 2 && at < [ a, b ].max - 2 }
  end
end
copies = -> { js(%{Array.from(document.body.children).filter((element) => element.style.position === "fixed").length}) }

js(%(document.documentElement.dataset.motion = "full"))
from = box.(trigger_label)
watch.call
click 'button[aria-controls$="-content"]'
wait 0.8
to = box.(panel_label)
flight = js("window.flight")
note("the words' place while the panel opens, from the trigger to the placeholder", [ from, flight.first(3), to ])
expect("the trigger's words fly to the placeholder as the panel opens") { between.(flight, from, to) }
expect("and the copy is gone once it lands, the placeholder showing") do
  copies.call.zero? && js(%{getComputedStyle(document.querySelector('#{panel_label}')).visibility}) == "visible"
end

type "Bring the lamp"
expect("the placeholder hides once the note has words") { js(%{getComputedStyle(document.querySelector('#{panel_label}')).opacity}) == "0" }
js(%{(() => { const field = document.querySelector('textarea[name="note"]'); field.value = ""; return true; })()})

watch.call
press "Escape"
wait 0.8
flight = js("window.flight")
expect("on Escape the words fly back to the trigger") { between.(flight, to, from) }
expect("and land there, the copy gone") do
  copies.call.zero? && js(%{getComputedStyle(document.querySelector('#{trigger_label}')).visibility}) == "visible"
end
# Focus returns when the close has run; a loaded machine runs it late.
on_trigger = -> { active.start_with?("button") && active.include?("Add Note") }
10.times { on_trigger.call ? break : wait(0.2) }
expect("focus is back on the trigger") { on_trigger.call }
js(%(delete document.documentElement.dataset.motion))
