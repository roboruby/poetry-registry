# frozen_string_literal: true

# The block at rest shows the cart beside the order summary, $332.64 for
# four items. A quantity step and Remove change the line, the subtotal,
# the tax, the total and the count at once. A promo code typed shows
# "Press Apply", an unknown one is refused on Apply, and WELCOME10 takes
# 10% off, which costs the free delivery. A press on a later step, or
# Continue, on an empty Shipping step shows every field's error, blocks
# the step in the stepper with the error glyph, keeps the step and
# focuses the email. Canada relabels the postal code, hides the state and
# swaps the postal error's sentence. Filled in, the step advances. The
# gift box rewords the note, a delivery choice changes the total,
# Overnight to Canada shows the delivery list's error until another
# choice, every status drawn by the field from its values, Back
# returns a step, the summary becomes a collapsed card above the steps at
# 390px, the billing box shows its note, and Pay on a filled Payment step
# completes the order on the page.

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

block = "[data-slot='astryx-template-checkout-wizard']"
aside = "#{block} .astryx-template-checkout-wizard-aside"
figure = ->(name) { text("#{aside} [data-astryx-template-checkout-wizard-figure='#{name}']") }
panel = ->(index) { "#{block} [data-astryx-template-checkout-wizard-panel='#{index}']" }
step = ->(index) { "#checkout-stepper [data-slot='astryx-component-stepper-step'][data-index='#{index}']" }
current = -> { js("document.querySelector(\"#checkout-stepper [aria-current='step']\")?.getAttribute('data-index')") }
statuses = ->(index) { js("Array.from(document.querySelectorAll(#{"#{panel.(index)} [data-slot='astryx-component-field-status']".to_json})).filter((status) => status.checkVisibility()).map((status) => status.innerText.trim())") }
fill = lambda do |id, words|
  focus("##{id}")
  type(words)
end
# Empties a field as a person selecting its text and deleting would.
clear = ->(id) { js("(() => { const field = document.getElementById(#{id.to_json}); field.value = ''; field.dispatchEvent(new Event('input', { bubbles: true })); return true; })()") }
submits = -> { js("window.__posted") }
js("(() => { window.__posted = 0; document.addEventListener('submit', () => { window.__posted += 1 }); return true; })()")

# --- at rest ---------------------------------------------------------------

expect("at rest the cart shows beside the summary") { soon.call { visible?(panel.(0)) && visible?(aside) } }
expect("the summary reads four items") { figure.("count") == "4 items" }
expect("subtotal $308.00, free standard delivery, tax $24.64") do
  figure.("subtotal") == "$308.00" && figure.("delivery") == "Free" && figure.("tax") == "$24.64"
end
expect("and a total of $332.64") { figure.("total") == "$332.64" }
expect("the stepper starts on Cart") { current.call == "0" }
expect("each checked field renders once: no template holds a copy of a field") do
  js(%(Array.from(document.querySelectorAll(#{"#{block} template".to_json})).every((template) => !template.content.querySelector('[data-slot="field"]')))) &&
    %w[email first-name state postal-code delivery cvc promo].all? { |key| js(%(document.querySelectorAll("#checkout-#{key}").length)) == 1 }
end

# --- quantities and Remove ---------------------------------------------------

click("button[aria-label='Increment Quantity of Stoneware Dinner Plate']")
expect("a quantity step makes the plate's line $144.00") { soon.call { figure.("line-plate") == "$144.00" } }
expect("and its summary line Qty 2") { figure.("quantity-plate") == "Reactive glaze · 10 in · Qty 2" }
expect("the subtotal, the tax and the total follow at once") do
  figure.("subtotal") == "$380.00" && figure.("tax") == "$30.40" && figure.("total") == "$410.40"
end
expect("and the count reads five items") { figure.("count") == "5 items" }

click("#{panel.(0)} [data-astryx-template-checkout-wizard-remove='bowl']")
expect("Remove drops the bowl's row from the cart") do
  soon.call { !visible?("#{panel.(0)} [data-astryx-template-checkout-wizard-item='bowl']") }
end
expect("and from the summary") { !visible?("#{aside} [data-astryx-template-checkout-wizard-item='bowl']") }
expect("the count badge reads four items again") { figure.("count") == "4 items" }
expect("the total is $324.00") { figure.("subtotal") == "$300.00" && figure.("total") == "$324.00" }

# --- the promo code ----------------------------------------------------------

promo_edge = -> { attr("[data-slot='astryx-component-text-input']:has(#checkout-promo)", "data-status") }
fill.("checkout-promo", "nope")
expect("a typed code asks for Apply") { soon.call { statuses.(0).include?("Press Apply to check this code.") } }
click(text: "Apply")
expect("an unknown code is refused") { soon.call { statuses.(0).include?("That promo code is not valid.") } }
expect("the promo field's edge and glyph turn to the warning's") { promo_edge.call == "warning" && count("[data-slot='astryx-component-text-input']:has(#checkout-promo) [data-slot='astryx-component-text-input-status'][data-status='warning']") == 1 }
expect("and the summary has no discount") { !visible?("#{aside} [data-astryx-template-checkout-wizard-row='promo']") }
clear.("checkout-promo")
expect("an emptied field shows no status") { soon.call { statuses.(0).empty? } }
expect("and no edge") { promo_edge.call.nil? && attr("#checkout-promo", "aria-describedby").nil? }
fill.("checkout-promo", "welcome10")
press("Enter")
expect("WELCOME10 applies on Enter") { soon.call { statuses.(0).include?("WELCOME10 · 10% off applied.") } }
expect("the promo field's edge turns to the success's") { promo_edge.call == "success" && attr("#checkout-promo", "aria-describedby") == "checkout-promo-status" }
expect("and Enter stays on the cart") { stays.call { current.call == "0" && visible?(panel.(0)) } }
expect("the summary takes 10% off") { figure.("promo-label") == "WELCOME10 · 10% off" && figure.("discount") == "−$30.00" }
expect("which costs the free delivery") { figure.("delivery") == "$4.95" }
expect("and says how far free shipping is") do
  text("#{aside} [data-astryx-template-checkout-wizard-row='free-shipping'] [data-slot='astryx-component-banner-title']") ==
    "$30.00 away from free standard shipping"
end
expect("the total is $296.55") { figure.("tax") == "$21.60" && figure.("total") == "$296.55" }

# --- Shipping: refused empty, then filled -------------------------------------

click(text: "Continue")
expect("Continue moves to Shipping") { soon.call { current.call == "1" && visible?(panel.(1)) && !visible?(panel.(0)) } }
expect("Back now reads Back") { text("#{block} [data-astryx-template-checkout-wizard-figure='back']") == "Back" }

click("#{step.(3)} [data-slot='astryx-component-stepper-target']")
expect("a press on Payment checks Shipping first and stops there") { stays.call { current.call == "1" && visible?(panel.(1)) } }
expect("showing its errors") { soon.call { statuses.(1).include?("Enter an email address for order updates.") } }
click(text: "Continue")
expect("Continue on an empty Shipping step keeps the step") { stays.call { current.call == "1" && visible?(panel.(1)) } }
expect("every empty field shows its error") do
  messages = statuses.(1)
  messages.include?("Enter an email address for order updates.") && messages.count("Required") == 5 &&
    messages.include?("Enter a 5-digit ZIP code, with an optional 4-digit suffix.")
end
expect("with errors showing, the city, state and ZIP labels share one top") do
  tops = js(<<~JS)
    (() => {
      const row = document.querySelector('#checkout-city').closest('[data-slot="astryx-component-form-layout"]')
      return Array.from(row.querySelectorAll(':scope > [data-slot="field"]')).map((field) => field.querySelector('[data-slot="field-label"]').getBoundingClientRect().top)
    })()
  JS
  tops.size >= 3 && (tops.max - tops.min).abs < 0.5
end
expect("the email field is marked invalid") { attr("#checkout-email", "aria-invalid") == "true" }
expect("the stepper blocks Shipping with the error glyph") do
  attr(step.(1), "data-status") == "error" && visible?("#{step.(1)} .astryx-template-checkout-wizard-error-glyph") &&
    !visible?("#{step.(1)} .astryx-template-checkout-wizard-step-glyph")
end
expect("and names it so") { attr("#{step.(1)} [data-slot='astryx-component-stepper-target']", "aria-label").end_with?(", error") }
expect("the actions count the problems") do
  text("#{block} [data-astryx-template-checkout-wizard-blocked]").include?("7 problems above need fixing first.")
end
expect("focus moves to the email") { soon.call { js("document.activeElement?.id") == "checkout-email" } }

click("#checkout-country")
expect("the country list opens") { soon.call { visible?(text: "Canada") } }
click(text: "Canada")
expect("Canada relabels the postal code") { soon.call { text("label[for='checkout-postal-code']").start_with?("Postal code") } }
expect("with its example") { attr("#checkout-postal-code", "placeholder") == "K1A 0B1" }
expect("and its own error sentence") { soon.call { statuses.(1).include?("Enter a Canadian postal code, for example K1A 0B1.") } }
expect("the state goes, with its error") { !visible?("#checkout-state") && statuses.(1).count("Required") == 4 }
click("#checkout-country")
soon.call { visible?(text: "United States") }
click(text: "United States")
expect("back in the US the state returns") { soon.call { visible?("#checkout-state") && text("label[for='checkout-postal-code']").start_with?("ZIP code") } }
focus("#checkout-email")
type("ada@example.com")
expect("a fixed field drops its error as it is typed") { soon.call { attr("#checkout-email", "aria-invalid").nil? } }
fill.("checkout-first-name", "Ada")
fill.("checkout-last-name", "Lovelace")
fill.("checkout-address", "12 St James's Square")
fill.("checkout-city", "Portland")
click("#checkout-state")
expect("the state list opens") { soon.call { visible?(text: "Oregon") } }
click(text: "Oregon")
fill.("checkout-postal-code", "97201")
expect("filled in, the step's errors are gone") { soon.call { statuses.(1).empty? } }
expect("and the stepper's error with them") { soon.call { attr(step.(1), "data-status").nil? && visible?("#{step.(1)} .astryx-template-checkout-wizard-step-glyph") } }
click(text: "Continue")
expect("Continue moves to Delivery") { soon.call { current.call == "2" && visible?(panel.(2)) } }

# --- Delivery, Back, Payment and completion -----------------------------------

click(text: "This is a gift")
expect("the gift box rewords the note") { soon.call { text("label[for='checkout-note']").start_with?("Gift message") } }
expect("with its example and description") do
  attr("#checkout-note", "placeholder") == "Happy birthday — hope these get plenty of use." &&
    text("#checkout-note-desc") == "Printed on a card. Prices are left off the packing slip."
end
click(text: "Expedited")
expect("Expedited delivery changes the total to $301.55") do
  soon.call { figure.("delivery-label") == "Expedited delivery" && figure.("delivery") == "$9.95" && figure.("total") == "$301.55" }
end

# The delivery list's own error: Overnight outside the US.
delivery_radios = -> { (1..3).map { |n| attr("#checkout-delivery-option-#{n}", "aria-invalid") } }
click(text: "Overnight")
expect("Overnight in the US shows no error") { soon.call { figure.("delivery-label") == "Overnight delivery" } && statuses.(2).empty? }
click(text: "Back")
expect("Back to Shipping to send it to Canada") { soon.call { current.call == "1" } }
click("#checkout-country")
soon.call { visible?(text: "Canada") }
click(text: "Canada")
clear.("checkout-postal-code")
fill.("checkout-postal-code", "K1A 0B1")
click(text: "Continue")
expect("a Canadian address passes Shipping") { soon.call { current.call == "2" && visible?(panel.(2)) } }
click(text: "Continue")
expect("Continue with Overnight to Canada shows the delivery list's error and keeps the step") do
  soon.call { statuses.(2).include?("Overnight delivery is only available in the US.") } && current.call == "2"
end
expect("the group and its required radios are invalid, the group described by the message") do
  attr("#checkout-delivery", "aria-invalid") == "true" && attr("#checkout-delivery", "aria-describedby") == "checkout-delivery-status" &&
    delivery_radios.call == %w[true true true]
end
expect("the stepper blocks Delivery and focus moves to the list's first radio") do
  attr(step.(2), "data-status") == "error" && soon.call { js("document.activeElement?.id") == "checkout-delivery-option-1" }
end
click(text: "Expedited")
expect("choosing Expedited clears the error at once") do
  soon.call { statuses.(2).empty? } && attr("#checkout-delivery", "aria-invalid").nil? &&
    attr("#checkout-delivery", "aria-describedby").nil? && delivery_radios.call == %w[false false false]
end
expect("and the stepper's error with it") { soon.call { attr(step.(2), "data-status").nil? } }
click(text: "Back")
soon.call { current.call == "1" }
click("#checkout-country")
soon.call { visible?(text: "United States") }
click(text: "United States")
clear.("checkout-postal-code")
fill.("checkout-postal-code", "97201")
click(text: "Continue")
expect("back in the US, Shipping passes again") { soon.call { current.call == "2" } }
click(text: "Back")
expect("Back returns to Shipping, as filled") { soon.call { current.call == "1" && value("#checkout-city") == "Portland" } }
click(text: "Continue")
expect("Continue passes it again") { soon.call { current.call == "2" } }
click(text: "Continue")
expect("Continue moves to Payment") { soon.call { current.call == "3" && visible?(panel.(3)) } }
expect("whose button reads Pay $301.55") { text("#{block} [data-astryx-template-checkout-wizard-figure='next']") == "Pay $301.55" }

# --- a narrow block ----------------------------------------------------------

narrow = "#{block} .astryx-template-checkout-wizard-narrow"
js("(() => { document.querySelector(#{block.to_json}).parentElement.style.width = '390px'; return true; })()")
expect("at 390px the summary is a card above the steps, the side one gone") { soon.call { visible?(narrow) && !visible?(aside) } }
expect("first in reading order too") do
  js("Boolean(document.querySelector(#{narrow.to_json}).compareDocumentPosition(document.getElementById('checkout-stepper')) & Node.DOCUMENT_POSITION_FOLLOWING)")
end
expect("closed, its trigger carries the total") do
  attr("#{narrow} [data-slot='collapsible-trigger']", "aria-expanded") == "false" &&
    text("#{narrow} [data-slot='collapsible-trigger']").include?("Order summary · $301.55")
end
expect("the stepper takes its narrow form") { soon.call { visible?("#checkout-stepper [data-slot='astryx-component-stepper-summary']") } }
click("#{narrow} [data-slot='collapsible-trigger']")
expect("the card opens on the order's rows") { soon.call { visible?("#{narrow} [data-astryx-template-checkout-wizard-item='mug']") } }
js("(() => { document.querySelector(#{block.to_json}).parentElement.style.width = ''; return true; })()")
expect("back at full width the summary sits beside the form") { soon.call { visible?(aside) && !visible?(narrow) } }

fill.("checkout-card-number", "4242 4242 4242 4242")
fill.("checkout-card-name", "Ada Lovelace")
fill.("checkout-expiry", "12/30")
fill.("checkout-cvc", "123")
click(text: "Billing address matches the shipping address")
expect("an unticked billing box shows its note") { soon.call { visible?(text: "Connect a billing-address step") } }
click(text: "Pay $301.55")
expect("Pay completes the order on the page") { soon.call { visible?(text: "Thanks for your order") } }
expect("for its total") { text("#{block} [data-astryx-template-checkout-wizard-done]").include?("completed an order for $301.55") }
expect("in place of the steps") { !visible?("#checkout-stepper") && !visible?(panel.(3)) && !visible?(text: "Continue") }
expect("and nothing was posted") { submits.call.to_i.positive? && js("location.pathname").end_with?("/items/astryx-template-checkout-wizard") }
