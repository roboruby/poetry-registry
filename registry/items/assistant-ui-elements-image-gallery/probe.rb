# frozen_string_literal: true

# A thumbnail opens the lightbox at its image with the panel itself
# focused, as the original's is; the arrows step and stop at the ends, and
# Escape closes and gives focus back to the thumbnail that opened it.
gallery = "#image_gallery_trip"
panel = "#{gallery} [data-slot=\"dialog-content\"]"
thumb = ->(index) { "#{gallery} [data-slot=\"assistant-ui-elements-image-gallery-thumb\"][data-index=\"#{index}\"]" }
counter = "#{gallery} [data-slot=\"assistant-ui-elements-image-gallery-counter\"]"
focused = ->(selector) { js(%(document.activeElement === document.querySelector(#{selector.to_json}))) }

js(%(document.addEventListener("community--assistant-ui-elements-image-gallery:open", (event) => { window.opened = event.detail.id })))
click thumb.call(1)
expect("the second thumbnail opens the lightbox") { js(%(document.querySelector(#{panel.to_json}).open)) }
expect("at its own image") { text(counter) == "2 / 8" }
expect("and dispatches open with its id") { js("window.opened") == "lake" }
expect("the panel itself has focus, not its first control") { focused.call(panel) }

press "ArrowRight"
expect("ArrowRight shows the next image") { text(counter) == "3 / 8" }
press "Tab"
expect("Tab from the panel reaches a control inside it") { js(%(document.querySelector(#{panel.to_json}).contains(document.activeElement) && document.activeElement !== document.querySelector(#{panel.to_json}))) }
press "Escape"
wait 0.4 # Poetry's dialog holds its exit for the panel's 150 ms transition
expect("Escape closes the lightbox") { !js(%(document.querySelector(#{panel.to_json}).open)) }
expect("and focus goes back to the thumbnail that opened it") { focused.call(thumb.call(1)) }

focus thumb.call(0)
press "Enter"
expect("Enter on a thumbnail opens the lightbox with the panel focused too") { text(counter) == "1 / 8" && focused.call(panel) }
expect("and the focused panel draws no ring, as the original's outline-none") do
  js(%(getComputedStyle(document.querySelector(#{panel.to_json})).outlineStyle)) == "none"
end
press "Escape"
wait 0.4
