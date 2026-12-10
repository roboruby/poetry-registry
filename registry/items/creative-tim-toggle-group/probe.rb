# Segments keep the toggle's own padding, are equal in width, the outline group
# carries a shadow, and pressing an item still works with the joined corners.
scope = ".creative-tim-toggle-group"
icons = %(#{scope} [data-slot="toggle-group"][data-variant="outline"])
texts = %(#{scope} [data-slot="toggle-group"]:not([data-variant="outline"]))
item = %([data-slot="toggle-group-item"])
read = lambda do |selector, index, property|
  js(%(getComputedStyle(document.querySelectorAll(#{"#{selector} #{item}".to_json})[#{index}])[#{property.to_json}]))
end
box = lambda do |selector, index|
  js(%(document.querySelectorAll(#{"#{selector} #{item}".to_json})[#{index}].getBoundingClientRect().width))
end

note("icon widths", (0..2).map { |i| box.call(icons, i).to_f }.inspect)
note("item shadow", read.call(icons, 1, "boxShadow"))
expect("a middle icon segment is 33px wide, 16px icon, 8px padding and a border, not Poetry's 41") { (box.call(icons, 1).to_f - 33).abs < 0.6 }
expect("an icon segment is 36px tall") { read.call(icons, 1, "height") == "36px" }
expect("a segment keeps the toggle's 8px padding") { read.call(icons, 1, "paddingLeft") == "8px" }
group_shadow = js(%(getComputedStyle(document.querySelector(#{icons.to_json})).boxShadow))
note("outline group shadow", group_shadow)
expect("the outline group has a shadow") { group_shadow != "none" }
expect("an item has no visible shadow") { read.call(icons, 1, "boxShadow").scan(/rgba\([^)]*\)/).all? { |c| c.end_with?(", 0)") } }
widths = (0..2).map { |i| box.call(texts, i).to_f.round(1) }
note("text segment widths", widths.inspect)
expect("text segments are equal") { (widths.max - widths.min) < 0.5 }
expect("the text segment keeps the 8px padding") { read.call(texts, 0, "paddingLeft") == "8px" }

click %(#{icons} #{item}[data-value="italic"])
expect("italic is pressed") { attr(%(#{icons} #{item}[data-value="italic"]), "aria-pressed") == "true" }
expect("bold stays pressed in a multiple group") { attr(%(#{icons} #{item}[data-value="bold"]), "aria-pressed") == "true" }
expect("the first segment's left corner is round") { read.call(icons, 0, "borderTopLeftRadius").to_f > 0 }
expect("a middle segment is square") { read.call(icons, 1, "borderTopLeftRadius") == "0px" }
click %(#{texts} #{item}[data-value="open"])
expect("open is checked") { attr(%(#{texts} #{item}[data-value="open"]), "aria-checked") == "true" }
