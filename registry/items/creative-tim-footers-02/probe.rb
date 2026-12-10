# frozen_string_literal: true

# The demo has no server to post to: hold the submit back and count it.
js(%{(() => {
  window.footerSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.footerSubmits += 1; }, true);
})()})

box = "#subscription_terms"
store = 'input[type="checkbox"][name="subscription[terms]"]'

expect("the email field takes an email") { attr("#subscription_email", "type") == "email" }
expect("the terms box starts unchecked") { attr(box, "aria-checked") == "false" }
js(%{document.querySelector('label[for="subscription_terms"]').click()})
expect("clicking the label's text checks the box") { attr(box, "aria-checked") == "true" }
expect("and the box the form submits is checked") { js("document.querySelector('#{store}').checked") }
expect("the terms link sits inside the label") do
  js(%{document.querySelector('label[for="subscription_terms"] a')?.textContent.trim()}) == "terms and conditions"
end

click "form button[type=submit]"
expect("Subscribe submits the form once") { js("window.footerSubmits") == 1 }
expect("the copyright line shows the year the demo passes") { text("footer > div > p").include?("2025 Creative Tim") }
