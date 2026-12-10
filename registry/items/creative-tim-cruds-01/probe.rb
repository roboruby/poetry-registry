# frozen_string_literal: true

# The demo has no server to post to: hold the submit back and count it.
js(%{(() => {
  window.crudSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.crudSubmits += 1; }, true);
})()})

expect("five labelled fields are on the page") { count("#demo form label") >= 5 }
expect("the price field takes a number") { attr("#item_price", "type") == "number" }
expect("the details field is four rows") { attr("#item_details", "rows") == "4" }
expect("the select shows its placeholder") { text("#demo form").include?("Select a category") }

click text: "Select a category"
click text: "Footwear"
expect("choosing Footwear shows it") { text("#item_category") == "Footwear" }
expect("and the form holds footwear") { js(%{new FormData(document.querySelector("#demo form")).get("item[category]")}) == "footwear" }

click text: "Save Changes"
expect("Save Changes submits the form once") { js("window.crudSubmits") == 1 }
click text: "Remove Item"
expect("Remove Item is a plain button and does not submit") { js("window.crudSubmits") == 1 }
