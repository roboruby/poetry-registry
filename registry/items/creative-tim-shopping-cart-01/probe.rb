# frozen_string_literal: true

# The demo has no server: hold every submit back and count the promo post.
js(%{(() => {
  window.promoSubmits = 0;
  document.addEventListener("submit", (event) => {
    event.preventDefault();
    if (event.target.querySelector('[name="promo_code"]')) window.promoSubmits += 1;
  }, true);
})()})

removes = '#demo a[data-turbo-method="delete"]'
expect("each row has a remove link that sends delete") { count(removes) == 2 }
expect("and names the product it removes") do
  js(%{[...document.querySelectorAll('#{removes}')].map((link) => link.getAttribute("aria-label"))}) ==
    [ "Remove Wool Suit", "Remove Premium Suit" ]
end

click '#demo [name="promo_code"]'
type("SAVE10")
click text: "Apply"
expect("Apply submits the promo form once") { js("window.promoSubmits") == 1 }

click "#cart_quantity_1"
click '[data-slot=select-content][data-open] [data-slot=select-item][data-value="3"]'
expect("choosing 3 shows it in the trigger") { text("#cart_quantity_1 [data-slot=select-value]") == "3" }
expect("and the cart form holds it") { value('select[name="cart[quantity_1]"]') == "3" }
