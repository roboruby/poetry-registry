# frozen_string_literal: true

# The demo has no server to post to: hold the submit back so a click stays
# on the page, and count it.
js(%{(() => {
  window.contactSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.contactSubmits += 1; }, true);
})()})

ties = js(%{(() => [...document.querySelectorAll("#demo form label")].map((label) => {
  const control = document.getElementById(label.htmlFor);
  return { label: label.textContent.replace(/\\s+/g, " ").trim(), control: control ? control.tagName : null,
           named: control ? [...control.labels].includes(label) : false };
}))()})
note("the labels and their controls", ties)
expect("all four labels are on the page") { ties.size == 4 }
expect("each label is tied to its field by id") { ties.all? { |tie| tie["named"] } }
expect("the fields are three inputs and a textarea") { ties.map { |tie| tie["control"] } == %w[INPUT INPUT INPUT TEXTAREA] }
expect("the email field takes an email") { attr("#contact_email", "type") == "email" }
expect("the message box is five rows and does not resize") do
  attr("#contact_message", "rows") == "5" && js(%{getComputedStyle(document.querySelector("#contact_message")).resize}) == "none"
end

click "#contact_first_name"
type("Ada")
expect("typing fills the first name") { value("#contact_first_name") == "Ada" }

expect("the contact lines are there, their icons decorative") do
  count("#demo .space-y-6 svg") == 3 &&
    js(%{[...document.querySelectorAll("#demo .space-y-6 svg")].every((icon) => icon.getAttribute("aria-hidden") === "true")})
end
expect("four social links, each named and pointing at a URL") do
  js(%{(() => { const links = [...document.querySelectorAll("#demo a[aria-label]")];
    return links.length === 4 && links.every((a) => a.href.startsWith("https://")); })()})
end

click text: "Send Message"
expect("Send Message submits the form once") { js("window.contactSubmits") == 1 }
