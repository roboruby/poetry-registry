# frozen_string_literal: true

# Under reduced motion every beam holds still and shows. With motion on the
# first card's beam turns (its angle changes) and the mono card's hue does
# not sway; each colour card carries its palette; the beams take no
# pointer events, so the text under them is what a click reaches.
root = '[data-slot="cult-ui-border-beam-card"]'
cards = %{Array.from(document.querySelectorAll('#{root}'))}
card = ->(index) { %{#{cards}[#{index}]} }
first = %{document.getElementById("border-beam-card-first")}
frame = ->(el) { %{#{el}.querySelector('[data-slot="cult-ui-border-beam-card-beam"]')} }
palette = ->(index) { js(%{getComputedStyle(#{card.call(index)}).getPropertyValue("--bbcard-m1").trim()}) }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
angle = -> { js(%{getComputedStyle(#{first}).getPropertyValue("--bbcard-angle")}) }

expect("five cards render, each with Poetry's card holding the beam's frame") do
  count(root) == 5 && js(%{#{cards}.every((el) => el.querySelector('[data-slot="card"] [data-slot="cult-ui-border-beam-card-beam"]'))})
end
expect("the frame takes the card's corners and covers its box") do
  js(%{(() => { const c = #{first}.querySelector('[data-slot="card"]'), f = #{frame.call(first)};
    const a = c.getBoundingClientRect(), b = f.getBoundingClientRect();
    return getComputedStyle(f).borderRadius === getComputedStyle(c).borderRadius && Math.abs(a.width - b.width) < 3 && Math.abs(a.height - b.height) < 3 })()})
end
expect("under reduced motion the first beam holds still and shows") do
  js(%{getComputedStyle(#{first}).animationName}) == "none" && js(%{getComputedStyle(#{frame.call(first)}, "::after").opacity}).to_f.positive?
end
expect("the colour cards carry their own palettes and the mono card is static") do
  [ 1, 3, 4 ].map { |index| palette.call(index) }.uniq.size == 3 &&
    attr(%{#{root}[data-color="mono"]}, "data-static") == "true"
end
expect("the beam layers take no pointer events and the text is what a click reaches") do
  js(%{getComputedStyle(#{frame.call(first)}).pointerEvents}) == "none" &&
    js(%{getComputedStyle(#{frame.call(first)}.firstElementChild).pointerEvents}) == "none" &&
    js(%{(() => { const t = #{first}.querySelector('[data-slot="card-title"]').getBoundingClientRect();
      const hit = document.elementFromPoint(t.left + 4, t.top + t.height / 2);
      return hit && hit.closest('[data-slot="card-title"]') !== null })()})
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
expect("with motion on the first beam turns on the item's keyframes") do
  js(%{getComputedStyle(#{first}).animationName}).include?("community-cult-ui-border-beam-card-spin") &&
    (start = angle.call) && within.call(3) { angle.call != start }
end
expect("the colourful beam sways its hue and the mono one does not") do
  js(%{getComputedStyle(#{frame.call(first)}, "::after").animationName}) == "community-cult-ui-border-beam-card-hue" &&
    js(%{getComputedStyle(#{frame.call(card.call(2))}, "::after").animationName}) == "none"
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
