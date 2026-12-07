# frozen_string_literal: true

# A link in a card's primary column follows itself and leaves the card as
# it is, as the original's link stops its click from reaching the card's
# trigger: the card's toggle sits beside the summary, not round it. The
# toggle opens the card, and the link leaves an open card open. The links
# are held back first: the demo has nowhere to go.
cards = '[data-slot="tool-ui-data-table-cards"]'
link = %(#{cards} a[aria-label="api-gateway (opens in a new tab)"])
open = lambda do
  js(<<~JS)
    (() => {
      const item = document.querySelector(#{link.to_json}).closest('[data-slot="collapsible"]');
      const toggle = item.querySelector("button[aria-expanded]");
      return toggle.getAttribute("aria-expanded") === "true" && item.hasAttribute("data-open");
    })()
  JS
end

js(<<~JS)
  (() => {
    window.dataTableLinks = [];
    document.addEventListener("click", (event) => {
      const link = event.target.closest("a");
      if (!link) return;
      event.preventDefault();
      window.dataTableLinks.push(link.getAttribute("href"));
    }, true);
    return true;
  })()
JS

expect("the api-gateway card starts closed") { !open.call }
click link
expect("a click on its link reaches the link") { js("window.dataTableLinks") == [ "https://example.com/deploys/api-gateway" ] }
expect("and leaves the card closed") { !open.call }
click %(#{cards} button[aria-label="Row 1: api-gateway. Expand for details"])
wait 0.3
expect("the card's toggle opens it") { open.call }
click link
wait 0.3
expect("a click on the link of the open card leaves it open") { open.call && js("window.dataTableLinks").size == 2 }
