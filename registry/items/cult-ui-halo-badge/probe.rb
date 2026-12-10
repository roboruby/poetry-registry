# frozen_string_literal: true

# A rimmed badge's rim rests at its value and rises while the pointer is over
# it; the live dot is hidden from screen readers and holds still under the
# probe's reduced motion; the ghost badge is Poetry's plain badge; a
# single-digit count is a 20px circle.
badge = '[data-slot="cult-ui-halo-badge"]'
glow = lambda do |nth|
  js(%{parseFloat(getComputedStyle(document.querySelectorAll('[data-slot="cult-ui-halo-badge-glow"]')[#{nth}]).opacity)})
end

resting = glow.call(0)
note("the first badge's rim at rest", resting)
expect("the rim rests at 0.72 of full, dimmed to 0.82 of that under reduced motion") { (resting - 0.5904).abs < 0.01 }

hover "#{badge}[data-variant='secondary']"
wait 0.5
expect("hovering a badge brightens its rim") { glow.call(0) > resting + 0.1 }
hover "h1, h2"
wait 0.5
expect("the rim falls back when the pointer leaves") { (glow.call(0) - resting).abs < 0.01 }

expect("the single-digit count is a 20px circle") do
  js(%{(() => { const r = document.querySelector('[data-shape="circle"]').getBoundingClientRect(); return Math.round(r.width) === 20 && Math.round(r.height) === 20 })()})
end
expect("a two-digit count is a pill at least 20px wide") do
  js(%{(() => { const r = document.querySelector('[data-shape="count"]').getBoundingClientRect(); return r.width > 20 && Math.round(r.height) === 20 })()})
end

dot = '[data-slot="cult-ui-halo-badge-dot"]'
expect("the live dot is there and hidden from screen readers") { count(dot) == 1 && attr(dot, "aria-hidden") == "true" }
expect("under reduced motion the dot does not pulse and stays lit") do
  js(%{(() => { const s = getComputedStyle(document.querySelector('#{dot}')); return s.animationName === "none" && s.opacity === "1" })()})
end
expect("the destructive badge's rim is its own red") do
  js(%{getComputedStyle(document.querySelector('[data-variant="destructive"] [data-slot="cult-ui-halo-badge-blob-primary"]')).backgroundImage.includes("153, 27, 27")})
end
expect("the ghost badge is Poetry's badge with no rim") do
  js(%{(() => { const g = document.querySelector('[data-slot="badge"][data-variant="ghost"]'); return !!g && g.textContent.includes("Static label") && !g.querySelector('[data-slot="cult-ui-halo-badge-glow"]') })()})
end
