# frozen_string_literal: true

# The product detail page at rest shows the first thumbnail's picture in
# the hero, Snow and Matte chosen, a quantity of 1 with Decrease disabled,
# and Composition open. A thumbnail shows its own picture and leaves one
# chosen. Increase and Decrease step the box by one and are disabled at 1
# and 10 however the number moved, typing included. Add to Cart's toast
# carries the quantity and the glaze; Buy it now shows its own. Delivery &
# Returns opens beside Composition.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-product-detail']"
target = ->(name) { "#{block} [data-community--astryx-template-product-detail-target='#{name}']" }
decrease = target.("decrease")
increase = target.("increase")
box = "#product-detail-quantity"
thumb = ->(n) { "#{block} .astryx-template-product-detail-thumbs input[value='picture-#{n}']" }
hero = ->(n) { "#{block} [data-astryx-template-product-detail-hero='picture-#{n}']" }
shown_heroes = -> { js("Array.from(document.querySelectorAll(#{"#{block} .astryx-template-product-detail-hero".to_json})).filter((img) => img.getClientRects().length > 0).map((img) => img.dataset.astryxTemplateProductDetailHero)") }
checked = -> { js("Array.from(document.querySelectorAll(#{"#{block} .astryx-template-product-detail-thumbs input:checked".to_json})).map((input) => input.value)") }
segment = ->(control, value) { "#{block} [role='radiogroup'][aria-label='#{control}'] [data-value='#{value}']" }
section = ->(value) { "#{block} [data-astryx-component-collapsible-group-item][data-value='#{value}']" }
trigger = ->(value) { "#{section.(value)} [data-slot='collapsible-trigger']" }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
disabled = ->(selector) { attr(selector, "aria-disabled") == "true" }
press_times = lambda do |selector, times|
  times.times { click(selector) }
end

# --- at rest -------------------------------------------------------------------

expect("the product's name is the page's h1") { text("#{block} h1") == "Solstice Mug & Plate Set" }
expect("the product column stays 32px from the top of the scrolling content") do
  js("(() => { const style = getComputedStyle(document.querySelector(#{"#{block} .astryx-template-product-detail-info".to_json})); return [style.position, style.top]; })()") == %w[sticky 32px]
end
expect("the hero shows the first picture, and the first thumbnail is chosen") { soon.call { shown_heroes.call == %w[picture-1] && checked.call == %w[picture-1] } }
expect("the thumbnails are radios named Product image 1 to 6") do
  js("Array.from(document.querySelectorAll(#{"#{block} .astryx-template-product-detail-thumbs input".to_json})).map((input) => input.type + ':' + input.getAttribute('aria-label')).join('|')") ==
    (1..6).map { "radio:Product image #{_1}" }.join("|")
end
expect("four filled stars and one outlined for the 4.3 rating") do
  js("document.querySelectorAll(#{"#{block} .astryx-template-product-detail-star-filled".to_json}).length") == 4 && text("#{block}").include?("4.3 (128)")
end
expect("Snow and Matte are chosen") do
  attr(segment.("Glaze", "snow"), "aria-checked") == "true" && attr(segment.("Finish", "matte"), "aria-checked") == "true"
end
expect("the quantity rests at 1, Decrease disabled and Increase not") { value(box) == "1" && disabled.(decrease) && !disabled.(increase) }
expect("the buttons are named, with no tooltip") do
  attr(decrease, "aria-label") == "Decrease quantity" && attr(increase, "aria-label") == "Increase quantity" &&
    attr(decrease, "data-slot") == "button" && attr(increase, "data-slot") == "button"
end
expect("Composition rests open, the others shut") do
  attr(trigger.("composition"), "aria-expanded") == "true" && attr(trigger.("delivery"), "aria-expanded") == "false" &&
    attr(trigger.("dimensions"), "aria-expanded") == "false"
end
expect("each section's trigger is a level-3 heading read as level 2") do
  js("Array.from(document.querySelectorAll(#{"#{block} [data-slot=\"collapsible-trigger\"] h3".to_json})).map((h) => h.getAttribute('aria-level') + h.textContent.trim()).join('|')") ==
    "2Composition|2Delivery & Returns|2Dimensions"
end

# --- the gallery ---------------------------------------------------------------

into_view.(thumb.(3))
wait(0.2)
click(thumb.(3))
expect("thumbnail 3 shows its picture in the hero") { soon.call { shown_heroes.call == %w[picture-3] } }
expect("and leaves one thumbnail chosen") { checked.call == %w[picture-3] }
click(thumb.(3))
expect("a second click keeps it chosen") { stays.call { checked.call == %w[picture-3] && shown_heroes.call == %w[picture-3] } }
focus(thumb.(3))
press("ArrowRight")
expect("an arrow key chooses the next thumbnail, and the hero follows") { soon.call { checked.call == %w[picture-4] && shown_heroes.call == %w[picture-4] } }

# --- the quantity ----------------------------------------------------------------

into_view.(box)
wait(0.2)
click(decrease)
expect("a click on the disabled Decrease does nothing") { stays.call { value(box) == "1" } }
click(increase)
click(increase)
expect("Increase twice makes the box read 3") { soon.call { value(box) == "3" } }
expect("and Decrease is enabled") { soon.call { !disabled.(decrease) } }
click(decrease)
expect("Decrease brings it back to 2, still enabled") { soon.call { value(box) == "2" && !disabled.(decrease) } }
press_times.(increase, 8)
expect("eight more Increases reach 10, and Increase is disabled") { soon.call { value(box) == "10" && disabled.(increase) } }
click(increase)
expect("a click on the disabled Increase does nothing") { stays.call { value(box) == "10" } }
expect("the disabled Increase keeps its Tab stop") { js("document.querySelector(#{increase.to_json}).disabled") == false }
press_times.(decrease, 5)
expect("five Decreases bring it to 5, Increase enabled again") { soon.call { value(box) == "5" && !disabled.(increase) } }
focus(box)
js("document.querySelector(#{box.to_json}).select()")
type("10")
press("Enter")
expect("typing 10 in the box disables Increase") { soon.call { disabled.(increase) && !disabled.(decrease) } }
js("document.querySelector(#{box.to_json}).select()")
type("1")
press("Enter")
expect("typing 1 disables Decrease and enables Increase") { soon.call { disabled.(decrease) && !disabled.(increase) } }
press("ArrowUp")
press("ArrowUp")
expect("the box's own ArrowUp moves the buttons too") { soon.call { value(box) == "3" && !disabled.(decrease) } }

# --- the actions ------------------------------------------------------------------

into_view.(segment.("Glaze", "sage"))
wait(0.2)
click(segment.("Glaze", "sage"))
expect("Sage is chosen") { soon.call { attr(segment.("Glaze", "sage"), "aria-checked") == "true" } }
cart = "Demo: 3 × Solstice Mug & Plate Set (Sage) would be added to the cart here"
into_view.("#{block} button[data-action='community--astryx-template-product-detail#cart']")
wait(0.2)
click(text: "Add to Cart")
expect("Add to Cart after Sage and 3 shows its toast with both") { soon.call { toasts.call.include?(cart) } }
click(text: "Add to Cart")
expect("a second Add to Cart replaces the first") { soon.call { toasts.call.count(cart) == 1 } && stays.call { toasts.call.count(cart) == 1 } }
click(increase)
click(segment.("Glaze", "charcoal"))
click(text: "Add to Cart")
expect("the toast follows a new quantity and glaze") do
  soon.call { toasts.call.include?("Demo: 4 × Solstice Mug & Plate Set (Charcoal) would be added to the cart here") }
end
click(text: "Buy it now")
expect("Buy it now shows its demo toast") { soon.call { toasts.call.include?("Demo: checkout for Solstice Mug & Plate Set would start here") } }

# --- the sections -----------------------------------------------------------------

delivery_words = "Free shipping on all ceramics orders over $75. Each piece is individually wrapped in recycled kraft paper and cushioned for transit. " \
                 "Returns accepted within 30 days — items must be unused and in original packaging. Replacement pieces available individually."
into_view.(trigger.("delivery"))
wait(0.2)
click(trigger.("delivery"))
expect("Delivery & Returns opens, its words shown") do
  soon.call { attr(trigger.("delivery"), "aria-expanded") == "true" && visible?(text: delivery_words) }
end
expect("while Composition stays open") { attr(trigger.("composition"), "aria-expanded") == "true" }
click(trigger.("composition"))
expect("Composition closes on its own") { soon.call { attr(trigger.("composition"), "aria-expanded") == "false" && attr(trigger.("delivery"), "aria-expanded") == "true" } }
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-product-detail") }
