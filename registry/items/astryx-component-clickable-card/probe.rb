# frozen_string_literal: true

# A click on a card's surface, away from any title, is a click on its one
# control; a nested button or link acts alone and the card does not; Tab
# reaches the card's control, then the nested button; an action card
# dispatches its event; a disabled card keeps its tab stop and does
# nothing; hover tints the card only where the device hovers.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
card = ->(id) { "##{id} [data-slot='card']" }
cover = ->(id) { "##{id} .astryx-component-clickable-card-cover" }
style = ->(sel, prop) { js(%(getComputedStyle(document.querySelector(#{sel.to_json})).getPropertyValue(#{prop.to_json}) || getComputedStyle(document.querySelector(#{sel.to_json}))[#{prop.to_json}])).to_s.strip }

# Hold navigation and count what the page tries to do.
js(<<~JS)
  (() => {
  window.__clicks = { cover: 0, product: 0, link: 0, action: 0, disabled: 0 }
  window.__hash = []
  document.addEventListener("click", (event) => {
    const t = event.target
    if (t.closest("#astryx-component-clickable-card-cart, #astryx-component-clickable-card-star")) window.__clicks.product += 1
    if (t.closest("#astryx-component-clickable-card-team")) window.__clicks.link += 1
    if (t.closest("a[href]")) { window.__hash.push(t.closest("a[href]").getAttribute("href")); event.preventDefault() }
    if (t.closest("#astryx-component-clickable-card-disabled")) window.__clicks.disabled += 1
  }, true)
  document.addEventListener("community--astryx-component-clickable-card:click", () => { window.__clicks.action += 1 })
  })()
JS
hashes = -> { js("JSON.stringify(window.__hash)") }
clicks = ->(key) { js("window.__clicks[#{key.to_json}]").to_i }

settings = "astryx-component-clickable-card-settings"
expect("a link card holds one real anchor named by its label") do
  js(%(((a) => a && a.tagName + "|" + a.getAttribute("href") + "|" + a.getAttribute("aria-label"))(document.querySelector(#{cover.(settings).to_json})))) == "A|#settings|Settings"
end
expect("the card's control takes no room of its own") do
  js(%(((r) => r.width + "x" + r.height)(document.querySelector(#{cover.(settings).to_json}).getBoundingClientRect()))) == "0x0"
end

click text: "Click anywhere on this card to navigate. Nested buttons and links work independently."
expect("a click on the card's text follows the card's link") { soon.call { hashes.call == %(["#settings"]) } }

js("window.__hash = []")
click "#astryx-component-clickable-card-cart"
expect("a click on the nested button runs the button") { clicks.call("product") == 1 }
expect("and does not follow the card's link") { stays.call { hashes.call == "[]" } }

js("window.__hash = []")
click "#astryx-component-clickable-card-team"
expect("a nested link follows its own address only") { soon.call { hashes.call == %(["#team-design-systems"]) } }

# Tab: the card's control first, then the nested button.
focus "#astryx-component-clickable-card-elevated a.astryx-component-clickable-card-cover"
press "Tab"
expect("Tab from the card before it lands on the next card's control") do
  js(%(document.activeElement.classList.contains("astryx-component-clickable-card-cover") && document.activeElement.getAttribute("aria-label"))) == "Product"
end
expect("a focused control draws the ring on its card") do
  style.(card.("astryx-component-clickable-card-product"), "outlineStyle") == "solid" &&
    style.(card.("astryx-component-clickable-card-product"), "outlineWidth") == "2px"
end
press "Tab"
expect("the next Tab reaches the nested button") { js("document.activeElement.id") == "astryx-component-clickable-card-cart" }
expect("a nested control's focus does not draw the card's ring") do
  style.(card.("astryx-component-clickable-card-product"), "outlineStyle") != "solid"
end

# An action card dispatches; the disabled card does nothing.
click text: "Click anywhere to open"
expect("an action card's click dispatches its event once") { soon.call { clicks.call("action") == 1 } }
expect("an action card's control is a button") do
  js(%(document.querySelector(#{cover.("astryx-component-clickable-card-action").to_json}).tagName)) == "BUTTON"
end
focus cover.("astryx-component-clickable-card-action")
press "Enter"
expect("Enter on an action card dispatches it") { soon.call { clicks.call("action") == 2 } }

dis = "astryx-component-clickable-card-disabled"
expect("a disabled card keeps its tab stop and has no destination") do
  js(%(((a) => [a.tagName, a.hasAttribute("href"), a.getAttribute("aria-disabled"), a.tabIndex].join("|"))(document.querySelector(#{cover.(dis).to_json})))) == "A|false|true|0"
end
expect("a disabled card is half strength with the default cursor") do
  style.(card.(dis), "opacity") == "0.5" && style.(card.(dis), "cursor") == "default"
end
js("window.__hash = []")
click text: "Archive is unavailable"
expect("a click on a disabled card goes nowhere") { stays.call { hashes.call == "[]" } }
hover card.(dis)
wait 0.4
expect("a disabled card paints no hover") { style.(card.(dis), "--astryx-component-clickable-card-overlay") == "transparent" }

# Hover paints the overlay where the device hovers; this run's does.
overlay = ->(id) { style.(card.(id), "--astryx-component-clickable-card-overlay") }
hover card.(settings)
wait 0.4
hovering = js(%(matchMedia("(hover: hover)").matches))
expect("hover tints the card only under (hover: hover)") do
  hovering ? overlay.(settings).include?("5%") : overlay.(settings) == "transparent"
end
note("hover media", hovering)
