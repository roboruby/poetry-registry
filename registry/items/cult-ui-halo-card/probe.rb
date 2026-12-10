# frozen_string_literal: true

# The rim brightens while the pointer is over a card or focus is inside it,
# and settles when it leaves; the footer holds the two buttons; under the
# probe's reduced motion the blobs hold still and the light along the rim
# is not drawn.
card = '[data-slot="cult-ui-halo-card"]'
glow = lambda do |nth|
  js(%{parseFloat(getComputedStyle(document.querySelectorAll('[data-slot="cult-ui-halo-card-glow"]')[#{nth}]).opacity)})
end

resting = glow.call(0)
note("the first card's rim at rest", resting)
expect("the rim rests at 0.72 of full, dimmed to 0.82 of that under reduced motion") { (resting - 0.5904).abs < 0.01 }

hover "#{card} [data-slot='cult-ui-halo-card-title']"
wait 0.5
expect("hovering the card brightens its rim") { glow.call(0) > resting + 0.1 }

hover "#{card}[aria-label='Minimal animated card']"
wait 0.5
expect("the rim settles when the pointer leaves for the other card") { (glow.call(0) - resting).abs < 0.01 }
expect("and the other card's rim brightens") { glow.call(1) > resting + 0.1 }

press "Tab"
expect("Tab reaches the header's action first") { active.include?("More options") }
wait 0.5
expect("focus inside the card brightens its rim with the pointer elsewhere") { glow.call(0) > resting + 0.1 }

footer = '[data-slot="cult-ui-halo-card-footer"] button'
expect("the footer holds two buttons, Cancel and Continue") do
  js(%{Array.from(document.querySelectorAll('#{footer}')).map((button) => button.innerText.trim())}) == %w[Cancel Continue]
end
expect("the Continue button sits on its own rim") do
  count('[data-slot="cult-ui-halo-card-button"][data-variant="primary"] [data-slot="cult-ui-halo-card-button-glow"]') == 1
end

expect("under reduced motion the light along the rim is not drawn") do
  js(%{Array.from(document.querySelectorAll('[data-slot="cult-ui-halo-card-trail"]')).every((trail) => getComputedStyle(trail).display === "none")})
end
expect("and the blobs hold still") do
  js(%{getComputedStyle(document.querySelector('[data-slot="cult-ui-halo-card-blob-primary"]')).animationName}) == "none"
end
