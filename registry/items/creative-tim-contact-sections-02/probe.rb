# frozen_string_literal: true

# The demo has no server to post to: hold the submit back so a click stays
# on the page, and count it.
js(%{(() => {
  window.contactSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.contactSubmits += 1; }, true);
})()})

box = "#contact_privacy_policy"
store = 'input[type="checkbox"][name="contact[privacy_policy]"]'

ties = js(%{(() => [...document.querySelectorAll("#demo form label")].map((label) => {
  const control = document.getElementById(label.htmlFor);
  return { label: label.textContent.replace(/\\s+/g, " ").trim(), control: control ? control.tagName : null,
           named: control ? [...control.labels].includes(label) : false };
}))()})
note("the labels and their controls", ties)
expect("all six labels are on the page") { ties.size == 6 }
expect("each label is tied to its field by id") { ties.all? { |tie| tie["named"] } }
expect("the fields are four inputs, a phone input, a textarea and the checkbox") do
  ties.map { |tie| tie["control"] } == %w[INPUT INPUT INPUT INPUT TEXTAREA BUTTON]
end
expect("the email field takes an email") { attr("#contact_email", "type") == "email" }
expect("the phone field is a tel input with its pattern and length") do
  attr("#contact_phone", "type") == "tel" && attr("#contact_phone", "maxlength") == "16" &&
    attr("#contact_phone", "pattern").to_s.include?("\\d{4}")
end
expect("a phone in another shape is refused by the field") do
  js(%{(() => { const f = document.querySelector("#contact_phone"); f.value = "12345"; return f.validity.patternMismatch })()}) &&
    js(%{(() => { const f = document.querySelector("#contact_phone"); f.value = "+1 123-456-7890"; return f.validity.valid })()})
end

expect("the privacy box starts unchecked") { attr(box, "aria-checked") == "false" }
js(%{document.querySelector('label[for="contact_privacy_policy"]').click()})
expect("clicking the privacy label checks the box") { attr(box, "aria-checked") == "true" }
expect("and the box the form submits is checked") { js("document.querySelector('#{store}').checked") }
js(%{document.querySelector('label[for="contact_privacy_policy"]').click()})
expect("a second click clears it") { attr(box, "aria-checked") == "false" && !js("document.querySelector('#{store}').checked") }

focus box
press " "
expect("Space on the focused box checks it") { attr(box, "aria-checked") == "true" }

expect("the Privacy Policy link sits inside the label") do
  js(%{document.querySelector('label[for="contact_privacy_policy"] a')?.textContent.trim()}) == "Privacy Policy"
end
expect("the photo is an image that loads") do
  js(%{(() => { const i = document.querySelector("#demo section img"); return !!i && i.complete && i.naturalWidth > 0 })()})
end

js(%{document.querySelector("#contact_phone").value = ""})
click text: "Send Message"
expect("Send Message submits the form once") { js("window.contactSubmits") == 1 }
