# frozen_string_literal: true

# The configuration banner's chevron closes and opens its details by
# pointer and keyboard, its name and tooltip following; the summary starts
# closed. Dismiss removes a banner and gives focus back to where it came
# from, by keyboard and by pointer, and both events reach the page.
changes = "#astryx-component-banner-demo-changes"
toggle = "#{changes} .astryx-component-banner-control[aria-expanded]"
details = "#{changes} [data-slot=\"astryx-component-banner-content\"]"
header = "#{changes} [data-slot=\"astryx-component-banner-header\"]"
# The chevron's tooltip, wherever it is: it moves to the body while it shows.
tip = "##{attr(toggle, "id").sub(/-trigger\z/, "-content")} [data-slot=\"astryx-component-banner-tip\"]"
summary = "#astryx-component-banner-demo-summary"
summary_toggle = "#{summary} .astryx-component-banner-control[aria-expanded]"
corner = ->(selector) { js("getComputedStyle(document.querySelector(#{selector.to_json})).borderBottomLeftRadius") }
heard = -> { js("JSON.stringify(window.astryxBannerHeard)") }

js(<<~JS)
  (() => {
    window.astryxBannerHeard = [];
    document.addEventListener("community--astryx-component-banner:toggle", (event) => astryxBannerHeard.push(["toggle", event.target.id, event.detail.open]));
    document.addEventListener("community--astryx-component-banner:dismiss", (event) => astryxBannerHeard.push(["dismiss", event.target.id]));
  })()
JS

box = ->(selector) { js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [box.width, box.height]; })()") }
expect("a title alone makes a 44px header, a title and description 64px, as the original's") do
  headers = js(%(Array.from(document.querySelectorAll('[data-slot="astryx-component-banner-header"]')).slice(0, 4).map((header) => header.getBoundingClientRect().height)))
  headers == [ 44, 44, 64, 64 ]
end
expect("the chevron and dismiss are 28px square") { box.(toggle) == [ 28, 28 ] && box.("#{changes} [aria-label^=\"Dismiss\"]") == [ 28, 28 ] }

expect("the configuration banner starts open, its chevron named Collapse") do
  attr(toggle, "aria-expanded") == "true" && attr(toggle, "aria-label") == "Collapse" && visible?(details)
end
expect("the chevron controls the details") { attr(toggle, "aria-controls") == attr(details, "id") }
expect("the header gives its bottom corners to the open details") { corner.(header) == "0px" }
expect("the summary starts closed (the original's default), its chevron named Expand") do
  attr(summary_toggle, "aria-expanded") == "false" && attr(summary_toggle, "aria-label") == "Expand" &&
    !visible?("#{summary} [data-slot=\"astryx-component-banner-content\"]")
end
expect("a banner whose content is not collapsible shows it with no chevron") do
  js(%(Array.from(document.querySelectorAll('[data-slot="astryx-component-banner"]')).some((banner) => banner.textContent.includes("3 fields need attention") && !banner.querySelector("[aria-expanded]") && !banner.querySelector('[data-slot="astryx-component-banner-content"]').hidden)))
end

hover toggle
wait 0.5
expect("hovering the chevron shows its tooltip, Collapse") { visible?(tip) && text(tip) == "Collapse" }

click toggle
expect("a click closes the details") { attr(toggle, "aria-expanded") == "false" && !visible?(details) }
expect("and names the chevron Expand, its tooltip too") { attr(toggle, "aria-label") == "Expand" && text(tip) == "Expand" }
expect("the closed header takes all four corners") { corner.(header) != "0px" }
expect("toggle is dispatched with open false") { heard.call == %([["toggle","astryx-component-banner-demo-changes",false]]) }

focus toggle
press "Enter"
expect("Enter opens the details again") { attr(toggle, "aria-expanded") == "true" && visible?(details) && attr(toggle, "aria-label") == "Collapse" }
press " "
expect("Space closes them") { attr(toggle, "aria-expanded") == "false" && !visible?(details) }

# Dismiss by keyboard: Tab from the summary's chevron to the next banner's
# dismiss, then Enter.
focus summary_toggle
press "Tab"
expect("Tab reaches the dismiss button named for its banner") { active == "button tooltip-trigger Dismiss Deployment complete" }
press "Enter"
expect("Enter removes the banner") { js(%(document.getElementById("astryx-component-banner-demo-deployed") === null)) }
expect("and gives focus back to the chevron it came from") { active == "button tooltip-trigger Expand" }
expect("dismiss is dispatched from the banner") { JSON.parse(heard.call).last == [ "dismiss", "astryx-component-banner-demo-deployed" ] }

# Dismiss by pointer: the press records the focused Retry button.
focus "#astryx-component-banner-demo-retry"
click "#astryx-component-banner-demo-maintenance .astryx-component-banner-control"
expect("a click removes the maintenance banner") { js(%(document.getElementById("astryx-component-banner-demo-maintenance") === null)) }
expect("and gives focus back to Retry") { active.end_with?("Retry") }
expect("no tooltip is left showing") { count('[data-slot="tooltip-content"]').zero? }
