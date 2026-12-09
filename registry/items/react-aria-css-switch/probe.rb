# frozen_string_literal: true

# The invalid switch (its field's error hands it aria-invalid="true") wears
# the original's invalid tint: off, its track and handle take a wash of the
# destructive colour edged in it, unlike a valid switch's; held down, the
# handle clears its fill; on, the track fills with the destructive colour.
invalid = %([data-slot="switch"][aria-invalid="true"])
valid = %([data-slot="switch"][aria-checked="false"]:not([aria-invalid]):not(:disabled))
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
destructive = js(<<~JS)
  (() => {
    const swatch = document.createElement("div");
    swatch.style.backgroundColor = "var(--destructive)";
    document.body.append(swatch);
    const colour = getComputedStyle(swatch).backgroundColor;
    swatch.remove();
    return colour;
  })()
JS
thumb = ->(target) { "#{target} [data-slot=\"switch-thumb\"]" }

expect("one switch in the demo is invalid") { count(invalid) == 1 }
expect("off, its track is tinted, unlike a valid one's") { style.call(invalid, "backgroundColor") != style.call(valid, "backgroundColor") }
expect("and edged in the destructive colour") { style.call(invalid, "boxShadow").include?(destructive) }
expect("its handle wears the same wash and edge") do
  style.call(thumb.call(invalid), "backgroundColor") == style.call(invalid, "backgroundColor") &&
    style.call(thumb.call(invalid), "boxShadow").include?(destructive)
end

box = js(%((() => { const box = document.querySelector(#{invalid.to_json}).getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()))
@page.mouse.move(x: box[0], y: box[1])
sleep 0.15
@page.mouse.down
sleep 0.3
expect("held down, the handle clears its fill") { style.call(thumb.call(invalid), "backgroundColor") == "rgba(0, 0, 0, 0)" }
@page.mouse.up
sleep 0.4
expect("released, the switch is on") { attr(invalid, "aria-checked") == "true" }
expect("and its track fills with the destructive colour") { style.call(invalid, "backgroundColor") == destructive }
