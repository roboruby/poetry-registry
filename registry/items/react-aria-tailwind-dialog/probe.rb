# frozen_string_literal: true

# The real dialog opens in the original's Modal, which this item brings
# along: a 450px panel, rounded-2xl (18px in the default theme), a hairline,
# shadow-2xl and a 90% height cap, over a half-black overlay blurred 16px,
# with the Dialog's own 24px padding.
panel = 'dialog[data-slot="dialog-content"]'
frame = ->(property) { js(%(getComputedStyle(document.querySelector('#{panel}')).#{property})) }
overlay = ->(property) { js(%(getComputedStyle(document.querySelector('#{panel}'), "::backdrop").#{property})) }

click '[data-slot="dialog"] > button'
wait 0.5
expect("the trigger opens the dialog") { js(%(document.querySelector('#{panel}').open)) }
expect("the panel is the Modal's 450px") { frame.call("maxWidth") == "450px" && frame.call("width") == "450px" }
expect("with the Modal's corner, hairline and deep shadow") do
  frame.call("borderTopLeftRadius") == "18px" && frame.call("borderTopWidth") == "1px" &&
    frame.call("boxShadow") == "oklab(0 0 0 / 0.25) 0px 25px 50px -12px"
end
expect("capped at 90% of the window's height") { frame.call("maxHeight") == "#{(js("innerHeight") * 0.9).round}px" }
expect("and the Dialog's 24px padding") { frame.call("paddingTop") == "24px" }
expect("over a half-black overlay blurred 16px") { overlay.call("backgroundColor") == "oklab(0 0 0 / 0.5)" && overlay.call("backdropFilter") == "blur(16px)" }
press "Escape"
wait 0.5
expect("Escape closes it") { !js(%(document.querySelector('#{panel}').open)) }
