# frozen_string_literal: true

# Each field carries its beam layers and its line beam runs on the item's
# keyframes; typing in the input works; the pill group is fully rounded;
# the beam takes no pointer events, so a click reaches the field.
root = '[data-slot="cult-ui-border-beam-input"]'
wraps = %{Array.from(document.querySelectorAll('#{root}'))}
single = %{document.getElementById("border-beam-single-input").closest('#{root}')}
pill = %{document.getElementById("border-beam-pill-search").closest('#{root}')}
frame = ->(el) { %{#{el}.querySelector('[data-slot="cult-ui-border-beam-input-beam"]')} }

within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
edge = -> { js(%{getComputedStyle(#{single}).getPropertyValue("--bbinp-x")}) }

expect("three fields render, each with a beam layer, every one a line beam") do
  count(root) == 3 && js(%{#{wraps}.every((el) => el.dataset.beamSize === "line" && el.querySelector('[data-slot="cult-ui-border-beam-input-beam"] [data-slot="cult-ui-border-beam-input-bloom"]'))})
end
expect("the first holds Poetry's input and the others Poetry's input group") do
  js(%{#{single}.querySelector('input[data-slot="input"]') !== null}) &&
    js(%{#{wraps}.slice(1).every((el) => el.querySelector('[data-slot="input-group"] [data-slot="input-group-control"]'))})
end
expect("the beam covers the control's box") do
  js(%{(() => { const c = #{single}.querySelector('input').getBoundingClientRect(), f = #{frame.call(single)}.getBoundingClientRect();
    return Math.abs(c.width - f.width) < 2 && Math.abs(c.height - f.height) < 2 })()})
end
expect("the pill group is fully rounded and h-9") do
  js(%{(() => { const g = #{pill}.querySelector('[data-slot="input-group"]'), s = getComputedStyle(g);
    return parseFloat(s.borderTopLeftRadius) >= g.getBoundingClientRect().height / 2 - 1 && getComputedStyle(#{frame.call(pill)}).borderRadius === getComputedStyle(#{pill}).borderRadius })()})
end
click "#border-beam-single-input"
type "hello"
expect("typing in the input works") do
  js(%{document.getElementById("border-beam-single-input").value}) == "hello"
end
expect("under reduced motion the beam holds still and shows") do
  js(%{getComputedStyle(#{single}).animationName}) == "none" && js(%{getComputedStyle(#{frame.call(single)}, "::after").opacity}).to_f.positive?
end
expect("the beam layers take no pointer events") do
  js(%{getComputedStyle(#{frame.call(single)}).pointerEvents}) == "none"
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
expect("with motion on the line beam runs on the item's keyframes") do
  js(%{getComputedStyle(#{single}).animationName}).include?("community-cult-ui-border-beam-input-travel") &&
    (start = edge.call) && within.call(3) { edge.call != start }
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
