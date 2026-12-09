# frozen_string_literal: true

# The field button inside a field's input group (Referral code's clear
# button) wears the original's tint, the primary mixed into the
# background, and while held down it shrinks to 0.9; released, it is
# whole again.
button = %([data-slot="input-group-addon"] [data-slot="button"][aria-label="Clear referral code"])
scale = -> { js(%(getComputedStyle(document.querySelector(#{button.to_json})).scale)) }
tint = js(<<~JS)
  (() => {
    const swatch = document.createElement("div");
    swatch.style.background = "color-mix(in oklab, var(--primary) 8%, var(--background))";
    document.querySelector(#{button.to_json}).parentElement.append(swatch);
    const colour = getComputedStyle(swatch).backgroundColor;
    swatch.remove();
    return colour;
  })()
JS

expect("Referral code's clear button wears the primary's tint") { js(%(getComputedStyle(document.querySelector(#{button.to_json})).backgroundColor)) == tint }
expect("and rests at full size") { [ "none", "1" ].include?(scale.call) }
box = js(%((() => { const box = document.querySelector(#{button.to_json}).getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()))
@page.mouse.move(x: box[0], y: box[1])
sleep 0.15
@page.mouse.down
sleep 0.35
expect("held down, it shrinks to 0.9") { scale.call == "0.9" }
@page.mouse.up
sleep 0.35
expect("released, it is whole again") { [ "none", "1" ].include?(scale.call) }
