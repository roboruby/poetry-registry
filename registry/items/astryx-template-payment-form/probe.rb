# frozen_string_literal: true

# The payment form at rest shows no error, hides the billing address and
# the gift message, and totals $253.35 with standard delivery. Place Order
# on the empty form shows "Required" under the thirteen required fields
# and no toast, and posts nothing. From then on an error clears as its
# field is filled, without the field losing focus, and comes back when it
# is emptied; unchecking the billing box shows the billing address and
# adds its four errors, checking it again takes them away. Expedited makes
# Shipping $9.95 and Total $258.35. Remove asks first, and its Remove shows
# the item's toast, one at a time. The gift box shows the message. A full
# form, with no address, shows the order's demo toast.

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

block = "[data-slot='astryx-template-payment-form']"
target = "[data-community--astryx-template-payment-form-target='check']"
required = %w[email first-name last-name address city zip state phone card-number expiry-month expiry-year cvc card-name]
billing = %w[billing-address billing-city billing-zip billing-state]
field = ->(key) { "#{block} #{target}:has(#payment-form-#{key}) [data-slot='field']" }
message = ->(key) { "#{field.(key)} [data-slot='astryx-component-field-status']" }
errors = -> { (required + billing).select { |key| count(message.(key)) == 1 } }
focused = -> { js("document.activeElement && document.activeElement.id") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
figure = ->(name) { text("#{block} [data-astryx-template-payment-form-figure='#{name}']") }
toasts = ->(words) { js(%(Array.from(document.querySelectorAll('[data-slot="toast"]')).filter((toast) => toast.textContent.includes(#{words.to_json})).length)) }
remove_toasts = -> { js(%(Array.from(document.querySelectorAll('[data-slot="toast"]')).filter((toast) => toast.textContent.includes("would be removed from your cart")).length)) }
dialog = ->(item) { "#payment-form-remove-#{item} [data-slot='alert-dialog-content']" }
remove = ->(item) { "#payment-form-remove-#{item} > button" }
order = "#{block} button[type='submit']"
# Brings the block's button that reads the label into view.
into_label = lambda do |label|
  js(%(void Array.from(document.querySelectorAll(#{"#{block} button".to_json})).find((button) => button.textContent.trim() === #{label.to_json}).scrollIntoView({ block: 'center' })))
end
# Closes every toast, so none covers what the next step clicks.
clear_toasts = lambda do
  js(%(document.querySelectorAll('[data-slot="toast-close"]').forEach((button) => button.click())))
  soon.() { count("[data-slot='toast']") == 0 }
end

# A saved demo has no server: hold every submit back on the block's parent,
# after the block's own handler and before the page's, noting whether the
# block had already held it back itself.
js(%((() => { window.paymentFormHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.paymentFormHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))
held = -> { js("window.paymentFormHeld") }

# --- at rest ---------------------------------------------------------------------

expect("the heading is the block's h1 and names its section") do
  text("#{block} h1") == "Payment Request" && attr(block, "aria-labelledby") == attr("#{block} h1", "id")
end
expect("no field shows an error at rest") { errors.().empty? }
expect("each required field takes the field's status seam and renders once") do
  (required + billing).all? do |key|
    attr(field.(key), "data-controller").to_s.include?("community--astryx-component-field") &&
      js(%(document.querySelectorAll(#{"#payment-form-#{key}".to_json}).length)) == 1
  end
end
expect("the billing address and the gift message are hidden at rest") do
  !visible?("#payment-form-billing-address") && !visible?("#payment-form-gift-message") && !visible?("#payment-form-gift-to")
end
expect("standard delivery: Shipping $4.95, Total $253.35") { figure.("shipping") == "$4.95" && figure.("total") == "$253.35" }
expect("the summary lists three items, the badge on the bowl only") do
  count("#{block} [data-slot='astryx-component-thumbnail']") == 3 &&
    count("#{block} .astryx-component-badge-green") == 1 &&
    js(%(document.querySelector(#{"#{block} .astryx-component-badge-green".to_json}).closest('.astryx-template-payment-form-item-name').textContent.includes('Cereal Bowl')))
end
expect("the summary sits beside the form at this width") do
  js(%((() => { const form = document.querySelector(#{"#{block} .astryx-template-payment-form-form".to_json}).getBoundingClientRect(); const summary = document.querySelector(#{"#{block} .astryx-template-payment-form-summary".to_json}).getBoundingClientRect(); return summary.left >= form.right && Math.abs(summary.width - form.width) < 2; })()))
end

# --- Place Order on the empty form -------------------------------------------------

into_view.(order)
click order
expect("Place Order shows Required under each of the thirteen required fields") do
  soon.() { errors.() == required } && required.all? { |key| text(message.(key)) == "Required" }
end
expect("each errored field is marked invalid") { required.all? { |key| attr(field.(key), "data-invalid") == "true" } }
expect("a form with errors shows no toast and does not post") do
  stays.() { toasts.("your order would be placed") == 0 } && held.() == [ true ]
end
expect("no focus move: Place Order keeps it") { js("document.activeElement && document.activeElement.type") == "submit" }

# --- an error clears as its field is filled --------------------------------------

into_view.("#payment-form-email")
focus "#payment-form-email"
type "a"
expect("typing in Email clears its error at once, and only its error") do
  soon.() { errors.() == required - [ "email" ] } && attr(field.("email"), "data-invalid") == "false"
end
expect("Email keeps its text and its focus") { value("#payment-form-email") == "a" && focused.() == "payment-form-email" }
press "Backspace"
expect("emptying Email brings its error back, focus kept") { soon.() { errors.() == required } && focused.() == "payment-form-email" }
type "ada@example.com"
expect("filling it again clears it again") { soon.() { errors.() == required - [ "email" ] } }

# --- the billing address ----------------------------------------------------------

into_view.("#payment-form-billing-same")
click "#payment-form-billing-same"
expect("unchecking the billing box shows the billing address") do
  soon.() { visible?("#payment-form-billing-address") && visible?("#payment-form-billing-state") }
end
expect("and adds its four errors") { soon.() { errors.() == required - [ "email" ] + billing } }
into_view.("#payment-form-billing-city")
focus "#payment-form-billing-city"
type "Boston"
expect("a billing field clears as it is filled") { soon.() { errors.() == required - [ "email" ] + billing - [ "billing-city" ] } }
into_view.("#payment-form-billing-same")
click "#payment-form-billing-same"
expect("checking it again hides the billing address and takes its errors away") do
  soon.() { !visible?("#payment-form-billing-address") && errors.() == required - [ "email" ] }
end

# --- the delivery choice --------------------------------------------------------

into_view.("#payment-form-delivery")
click text: "Expedited (1–2 business days)"
expect("Expedited makes Shipping $9.95 and Total $258.35") { soon.() { figure.("shipping") == "$9.95" && figure.("total") == "$258.35" } }
click text: "Standard (3–7 business days)"
expect("Standard puts them back") { soon.() { figure.("shipping") == "$4.95" && figure.("total") == "$253.35" } }

# --- Remove asks first -------------------------------------------------------------

into_view.(remove.("3"))
click remove.("3")
expect("Remove on the bowl opens its confirmation") do
  soon.() { js(%(document.querySelector(#{dialog.("3").to_json}).open)) } &&
    text("#{dialog.("3")} [data-slot='alert-dialog-title']") == "Remove Cereal Bowl from your cart?" &&
    text("#{dialog.("3")} [data-slot='alert-dialog-description']") == "This demo won't change your cart."
end
expect("Cancel takes focus") { soon.() { js("document.activeElement && document.activeElement.textContent.trim()") == "Cancel" } }
click "#{dialog.("3")} [data-slot='alert-dialog-action']"
expect("its Remove closes it and shows the bowl's toast") do
  soon.() { !js(%(document.querySelector(#{dialog.("3").to_json}).open)) && toasts.("Demo: Cereal Bowl would be removed from your cart here") == 1 }
end
into_view.(remove.("1"))
click remove.("1")
soon.() { js(%(document.querySelector(#{dialog.("1").to_json}).open)) }
click "#{dialog.("1")} [data-slot='alert-dialog-action']"
expect("a second Remove replaces the first toast") do
  soon.() { toasts.("Demo: Speckled Stoneware Mug would be removed from your cart here") == 1 } &&
    soon.() { remove_toasts.() == 1 }
end
into_view.(remove.("2"))
click remove.("2")
soon.() { js(%(document.querySelector(#{dialog.("2").to_json}).open)) }
press "Escape"
expect("Escape cancels: no toast, focus back on Remove") do
  soon.() { !js(%(document.querySelector(#{dialog.("2").to_json}).open)) } &&
    soon.() { js("document.activeElement && document.activeElement.textContent.trim()") == "Remove" } &&
    stays.() { toasts.("Stoneware Dinner Plate would be removed") == 0 }
end
clear_toasts.()

# --- the other demo actions ----------------------------------------------------

{ "Sign In" => "Demo: sign-in would start here", "Save" => "Demo: this item would be saved for later here",
  "PayPal" => "Demo: PayPal checkout would start here", "Google Pay" => "Demo: Google Pay checkout would start here",
  "Apply" => "Demo: the promo code would be applied here", "Continue Shopping" => "Demo: the store would open here" }.each do |label, words|
  into_label.(label)
  click text: label
  expect("#{label} shows its toast") { soon.() { toasts.(words) == 1 } }
  clear_toasts.() if %w[Save Apply].include?(label)
end
into_label.("PayPal")
click text: "PayPal"
expect("a second PayPal press replaces its toast") { soon.() { toasts.("Demo: PayPal checkout would start here") == 1 } && stays.() { toasts.("Demo: PayPal checkout would start here") == 1 } }
clear_toasts.()

# --- the gift message -------------------------------------------------------------

into_view.("#payment-form-add-gift-message")
click "#payment-form-add-gift-message"
expect("the gift box shows To, From and the message") do
  soon.() { visible?("#payment-form-gift-message") && visible?("#payment-form-gift-to") && visible?("#payment-form-gift-from") }
end
click "#payment-form-add-gift-message"
expect("unchecking it hides them again") { soon.() { !visible?("#payment-form-gift-message") } }

# --- Enter in the promo code ----------------------------------------------------

into_view.("#payment-form-promo-code")
focus "#payment-form-promo-code"
type "CLAY20"
press "Enter"
expect("Enter in the promo code does not place the order") { stays.() { held.() == [ true ] } }

# --- a full form, with no address -------------------------------------------------

{ "first-name" => "Ada", "last-name" => "Lovelace", "address" => "12 St James's Square", "city" => "London",
  "zip" => "10001", "phone" => "555 0100", "card-number" => "4242 4242 4242 4242", "cvc" => "123", "card-name" => "Ada Lovelace" }.each do |key, words|
  into_view.("#payment-form-#{key}")
  focus "#payment-form-#{key}"
  type words
end
{ "state" => "Alabama", "expiry-month" => "01", "expiry-year" => "2025" }.each do |key, choice|
  into_view.("#payment-form-#{key}")
  click "#payment-form-#{key}"
  expect("the #{key} list opens") { soon.() { attr("#payment-form-#{key}", "aria-expanded") == "true" } }
  click text: choice
  expect("choosing #{choice} closes it and clears its error") do
    soon.() { attr("#payment-form-#{key}", "aria-expanded") == "false" && count(message.(key)).zero? } && text("#payment-form-#{key}").include?(choice)
  end
end
expect("every field filled clears every error") { soon.() { errors.().empty? } }
into_view.(order)
click order
expect("with no address, Place Order on a full form shows the order's demo toast and posts nothing") do
  soon.() { toasts.("Demo: your order would be placed here") == 1 } && errors.().empty? && held.() == [ true, true ]
end
