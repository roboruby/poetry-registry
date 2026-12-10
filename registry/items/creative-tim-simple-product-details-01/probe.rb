# frozen_string_literal: true

# The demo has no server to post to: hold the submit back so a click stays
# on the page, and keep what the form would have sent.
js(%{(() => {
  window.cartPosts = [];
  document.addEventListener("submit", (event) => {
    event.preventDefault();
    window.cartPosts.push([...new FormData(event.target).entries()].filter(([name]) => name.startsWith("cart_item")));
  }, true);
})()})
# Nor is there a product page: a pointer that comes to rest on a similar
# item (the page scrolls under it) must not fetch its link ahead.
js(%{document.head.insertAdjacentHTML("beforeend", '<meta name="turbo-prefetch" content="false">')})

checked = ->(id) { js("document.getElementById('#{id}').checked") }
fill = ->(id) { js("getComputedStyle(document.getElementById('#{id}').closest('label')).backgroundColor") }

expect("M is the size chosen at rest") { checked.("cart_item_size_m") && !checked.("cart_item_size_l") }
chosen = fill.("cart_item_size_m")
plain = fill.("cart_item_size_l")
expect("the chosen size is drawn filled, the others outlined") { chosen != plain }

click 'label:has(#cart_item_size_l)'
expect("clicking L checks it and unchecks M") { checked.("cart_item_size_l") && !checked.("cart_item_size_m") }
# The pointer leaves L, which would show the chosen size's hover shade.
hover "#demo h3"
expect("and L is drawn as the chosen size, M as the others") do
  fill.("cart_item_size_l") == chosen && fill.("cart_item_size_m") == plain
end

focus "#cart_item_size_xs"
press " "
expect("Space on a focused size chooses it") { checked.("cart_item_size_xs") && !checked.("cart_item_size_l") }
expect("the focused size shows a ring") do
  js("getComputedStyle(document.getElementById('cart_item_size_xs').closest('label')).boxShadow") != "none"
end

expect("no colour is chosen at rest") { js("document.querySelectorAll('input[name=\"cart_item[color]\"]:checked').length") == 0 }
expect("each swatch is named by its colour") do
  js(%{[...document.querySelectorAll('input[name="cart_item[color]"]')].map((input) => input.labels[0].textContent.trim()).join("|")}) ==
    "Black|White|Light grey"
end
click 'label:has(#cart_item_color_white)'
expect("clicking the white swatch chooses white") { checked.("cart_item_color_white") }

heart = 'button[aria-label="Favorite"]'
expect("the heart starts unpressed") { attr(heart, "aria-pressed") == "false" }
click heart
expect("clicking the heart presses it") { attr(heart, "aria-pressed") == "true" }
expect("and fills it") { js("getComputedStyle(document.querySelector('#{heart} svg')).fill") != "none" }
click heart
expect("a second click releases it") { attr(heart, "aria-pressed") == "false" }
expect("and empties it") { js("getComputedStyle(document.querySelector('#{heart} svg')).fill") == "none" }

click text: "Add to Cart"
expect("Add to Cart posts the size and the colour") do
  js("JSON.stringify(window.cartPosts)") == '[[["cart_item[size]","XS"],["cart_item[color]","white"]]]'
end
expect("the heart does not submit the form") { js("window.cartPosts.length") == 1 }

description = 'button[aria-controls$="-description-panel"]'
delivery = 'button[aria-controls$="-delivery-panel"]'
expect("Description is open at rest") { attr(description, "aria-expanded") == "true" }
expect("Delivery & Returns is closed at rest") { attr(delivery, "aria-expanded") == "false" }
click text: "Delivery & Returns"
expect("clicking a closed item opens it") { attr(delivery, "aria-expanded") == "true" }
expect("its panel shows") { visible?('[id$="-delivery-panel"]') }
expect("and Description closes") { attr(description, "aria-expanded") == "false" }
click text: "Delivery & Returns"
expect("a second click closes it again") { attr(delivery, "aria-expanded") == "false" }

expect("each similar item links to its product") do
  js(%{[...document.querySelectorAll("#demo h4 a")].map((a) => a.getAttribute("href")).join("|")}) ==
    "/products/black-bustier-top|/products/black-high-waist-jeans"
end
