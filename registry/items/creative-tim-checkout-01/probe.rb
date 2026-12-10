# frozen_string_literal: true

# The demo has no server to post to: hold the submit back so a click stays
# on the page, and count it.
js(%{(() => {
  window.checkoutSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.checkoutSubmits += 1; }, true);
})()})

box = "#order_terms"
store = 'input[type="checkbox"][name="order[terms]"]'

expect("the terms box starts unchecked") { attr(box, "aria-checked") == "false" }
js("document.querySelector('label[for=order_terms]').click()")
expect("clicking the terms label's text checks the box") { attr(box, "aria-checked") == "true" }
expect("and the box the form submits is checked") { js("document.querySelector('#{store}').checked") }
expect("the label holds the two links") do
  js(%{[...document.querySelectorAll('label[for="order_terms"] a')].map((a) => a.textContent.trim()).join("|")}) == "Terms & Conditions|Privacy Policy"
end
expect("the email field takes an email") { attr("#order_email", "type") == "email" }

click "button[type=submit]"
expect("Place Order submits the form once") { js("window.checkoutSubmits") == 1 }
expect("the order summary shows the total") { text("#demo").include?("$2,095") }
