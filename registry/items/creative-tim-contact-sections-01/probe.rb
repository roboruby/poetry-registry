# frozen_string_literal: true

# The demo has no server to post to: hold the submit back so a click stays
# on the page, and count it.
js(%{(() => {
  window.contactSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.contactSubmits += 1; }, true);
})()})

box = "#contact_privacy_policy"
store = 'input[type="checkbox"][name="contact[privacy_policy]"]'

# Every label names the control its for= points at.
ties = js(%{(() => [...document.querySelectorAll("#demo form label")].map((label) => {
  const control = document.getElementById(label.htmlFor);
  return { label: label.textContent.replace(/\\s+/g, " ").trim(), control: control ? control.tagName : null,
           named: control ? [...control.labels].includes(label) : false };
}))()})
note("the labels and their controls", ties)
expect("all five labels are on the page") { ties.size == 5 }
expect("each label is tied to its field by id") { ties.all? { |tie| tie["named"] } }
expect("the fields are two inputs, an email input, a textarea and the checkbox") do
  ties.map { |tie| tie["control"] } == %w[INPUT INPUT INPUT TEXTAREA BUTTON]
end
expect("the email field takes an email") { attr("#contact_email", "type") == "email" }

expect("the privacy box starts unchecked") { attr(box, "aria-checked") == "false" }
click "label[for=\"contact_privacy_policy\"]"
expect("clicking the privacy label's text checks the box") { attr(box, "aria-checked") == "true" }
expect("and the box the form submits is checked") { js("document.querySelector('#{store}').checked") }
click "label[for=\"contact_privacy_policy\"]"
expect("a second click clears it") { attr(box, "aria-checked") == "false" && !js("document.querySelector('#{store}').checked") }

focus box
press " "
expect("Space on the focused box checks it") { attr(box, "aria-checked") == "true" }

expect("the Privacy Policy link sits inside the label") do
  js(%{document.querySelector('label[for="contact_privacy_policy"] a')?.textContent.trim()}) == "Privacy Policy"
end

click text: "Send Message"
expect("Send Message submits the form once") { js("window.contactSubmits") == 1 }
expect("the contact lines are there, their icons decorative") do
  js(%{[...document.querySelectorAll("#demo .mt-14 svg")].every((icon) => icon.getAttribute("aria-hidden") === "true")}) &&
    count("#demo .mt-14 svg") == 3
end
