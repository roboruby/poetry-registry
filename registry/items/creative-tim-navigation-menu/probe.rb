# frozen_string_literal: true

# Enter on "Getting started" opens its panel; the first link's title sits above
# its description (a column, not a row) and Escape closes the panel. The
# top-level Docs link stays a row.
link = '[data-slot="navigation-menu-link"]:has(p)'
top = ->(selector) { js(%(document.querySelector(#{selector.to_json}).getBoundingClientRect().top)).to_f }
left = ->(selector) { js(%(document.querySelector(#{selector.to_json}).getBoundingClientRect().left)).to_f }

focus '[data-slot="navigation-menu-trigger"]'
press "Enter"
wait 0.8
expect("the panel opens") { visible?(link) }
expect("the title sits above its description") { top.call("#{link} div") < top.call("#{link} p") }
expect("the description starts where the title does") { (left.call("#{link} div") - left.call("#{link} p")).abs < 1 }
expect("the link is a column") { js(%(getComputedStyle(document.querySelector(#{link.to_json})).flexDirection)) == "column" }
expect("the top-level link stays a row") { js(%(getComputedStyle(document.querySelector('a[href="#"]:not(:has(p))')).flexDirection)) == "row" }
shot("open")
press "Escape"
wait 0.8
expect("Escape closes the panel") { !visible?(link) }
