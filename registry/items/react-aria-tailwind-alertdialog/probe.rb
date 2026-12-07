# frozen_string_literal: true

# The real alert dialog opens in the original's Modal frame: a 450px panel,
# rounded-2xl (18px in the default theme), a hairline, shadow-2xl and a 90%
# height cap, fixed in the window over a half-black overlay blurred 16px.
# The corner icon sits 24px in from the panel's padding edge, and the action
# takes focus as the original's does; Escape closes and gives focus back.
panel = 'dialog[data-slot="alert-dialog-content"]'
open_panel = %(Array.from(document.querySelectorAll('#{panel}')).find((dialog) => dialog.open))
frame = ->(property) { js(%(getComputedStyle(#{open_panel}).#{property})) }
overlay = ->(property) { js(%(getComputedStyle(#{open_panel}, "::backdrop").#{property})) }
corner = lambda do
  js(%(((dialog) => { const box = dialog.getBoundingClientRect(); const icon = dialog.querySelector('[data-slot="alert-dialog-media"]').getBoundingClientRect(); return [box.right - icon.right, icon.top - box.top]; })(#{open_panel})))
end

click text: "Delete project"
wait 0.5
expect("the trigger opens the destructive dialog") { js(%(#{open_panel}?.querySelector('[data-slot="alert-dialog-title"]').textContent)) == "Delete project?" }
expect("the panel is the Modal's 450px, fixed in the window") do
  frame.call("maxWidth") == "450px" && frame.call("width") == "450px" && frame.call("position") == "fixed"
end
expect("with the Modal's corner, hairline and deep shadow") do
  frame.call("borderTopLeftRadius") == "18px" && frame.call("borderTopWidth") == "1px" &&
    frame.call("boxShadow") == "oklab(0 0 0 / 0.25) 0px 25px 50px -12px"
end
expect("capped at 90% of the window's height") { frame.call("maxHeight") == "#{(js("innerHeight") * 0.9).round}px" }
expect("over a half-black overlay blurred 16px") { overlay.call("backgroundColor") == "oklab(0 0 0 / 0.5)" && overlay.call("backdropFilter") == "blur(16px)" }
expect("the icon sits 24px in from the top right, inside the hairline") { corner.call == [ 25, 25 ] }
expect("the action takes focus") { active.include?("alert-dialog-action") }
press "Escape"
wait 0.5
expect("Escape closes it") { js(open_panel).nil? }
expect("and gives focus back to its trigger") { active.include?("Delete project") }
