# frozen_string_literal: true

# The drawer from the right opens over a half-black, unblurred backdrop,
# flat on the page's background (the dark scheme's too) with square
# corners, text at the page's size and a semibold title; its corner button
# closes it. The bottom drawer rounds its top edge, draws the 100 by 8px
# handle 16px below it, centres its header, pads header and footer 16px and
# stands at most 80 percent of the window tall; Escape closes it and focus
# returns to its trigger.
panel = ->(direction) { %([data-slot="drawer"].creative-tim-drawer [data-slot="drawer-content"][data-swipe-direction="#{direction}"]) }
right = panel.("right")
bottom = panel.("down")
css = ->(at, property, pseudo = nil) { js(%(getComputedStyle(document.querySelector('#{at}'), #{pseudo ? %("#{pseudo}") : "null"}).#{property})) }
token = ->(name) { js(%((() => { const swatch = document.createElement("i"); swatch.style.color = "var(--#{name})"; document.body.append(swatch); const colour = getComputedStyle(swatch).color; swatch.remove(); return colour })())) }
open = ->(at) { js(%(document.querySelector('#{at}').open)) }
corners = ->(at) { %w[borderTopLeftRadius borderTopRightRadius borderBottomRightRadius borderBottomLeftRadius].map { css.(at, _1) } }
flat = ->(at) { css.(at, "boxShadow") == "none" || css.(at, "boxShadow").split(/,(?![^(]*\))/).all? { _1.include?("rgba(0, 0, 0, 0)") } }

click text: "Open Drawer"
wait 0.8
expect("the drawer opens from the right") { open.(right) }
note "its backdrop", [ css.(right, "backgroundColor", "::backdrop"), css.(right, "backdropFilter", "::backdrop") ]
expect("over a 50 percent black backdrop with no blur") do
  css.(right, "backgroundColor", "::backdrop") == "oklab(0 0 0 / 0.5)" && css.(right, "backdropFilter", "::backdrop") == "blur(0px)"
end
expect("on the page's background, with no shadow and square corners") do
  css.(right, "backgroundColor") == token.("background") && flat.(right) && corners.(right).uniq == [ "0px" ]
end
expect("its text at the page's size, its title semibold") do
  css.(right, "fontSize") == "16px" && css.("#{right} [data-slot=\"drawer-title\"]", "fontWeight") == "600"
end
js(%(document.documentElement.classList.add("dark")))
wait 0.3
expect("in the dark scheme the panel takes the page's background, not the popover's") do
  css.(right, "backgroundColor") == token.("background") && token.("background") != token.("popover")
end
js(%(document.documentElement.classList.remove("dark")))
wait 0.3
click %(#{right} button[aria-label="Close"])
wait 0.8
expect("the corner button closes it") { !open.(right) }

click text: "Open Drawer Bottom"
wait 0.8
expect("the bottom drawer opens") { open.(bottom) }
note "its corners", corners.(bottom)
expect("it rounds its top edge only, at the theme's radius") { corners.(bottom) == %w[10px 10px 0px 0px] }
expect("it stands at most 80 percent of the window tall") { css.(bottom, "maxHeight") == "#{(js("innerHeight") * 0.8).round(1).to_s.delete_suffix(".0")}px" }
expect("its handle is a 100 by 8px pill, 16px below the top edge") do
  %w[width height marginTop].map { css.(bottom, _1, "::before") } == %w[100px 8px 16px]
end
expect("its header is centred and padded 16px all round, as is its footer") do
  header = "#{bottom} [data-slot=\"drawer-header\"]"
  css.(header, "textAlign") == "center" && css.(header, "padding") == "16px" && css.("#{bottom} [data-slot=\"drawer-footer\"]", "padding") == "16px"
end
press "Escape"
wait 0.8
expect("Escape closes it and focus returns to its trigger") { !open.(bottom) && active.to_s.include?("Open Drawer Bottom") }
