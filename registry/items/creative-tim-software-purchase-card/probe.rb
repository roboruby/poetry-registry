# The second card posts: hold the submit back, then read where each form goes.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))
approve = 'form[action="/purchases/42/approve"]'
discard = 'form[action="/purchases/42"]'
method_of = ->(form) { js(%((document.querySelector(#{"#{form} input[name=\"_method\"]".to_json}) || {}).value || "none")) }
expect("Approve submits to its URL by POST") { count(approve) == 1 && attr(approve, "method") == "post" && method_of.(approve) == "none" }
expect("Discard submits to its URL as DELETE") { count(discard) == 1 && method_of.(discard) == "delete" }
expect("each posting button is a submit button") { attr("#{approve} button", "type") == "submit" && attr("#{discard} button", "type") == "submit" }
expect("the first card's buttons are plain buttons, in no form") do
  js(%([...document.querySelectorAll('[data-slot="creative-tim-software-purchase-card"]')[0].querySelectorAll("button")].map((button) => `${button.type}:${!!button.form}`).join(" "))) == "button:false button:false"
end
click "#{approve} button"
expect("the page stays put after Approve is pressed") { count(approve) == 1 }
expect("per-seat labels the price Monthly Cost, flat-rate Price") do
  js(%([...document.querySelectorAll('[data-slot="creative-tim-software-purchase-card-row"] span:first-child')].map((label) => label.textContent).filter((text) => /Cost|Price$/.test(text)).join("|"))) == "Monthly Cost|Price"
end
