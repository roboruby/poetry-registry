# frozen_string_literal: true

# The delete confirmation arrives open; every other alert opens from its
# trigger. The open panel is read for the original's look (width, corner,
# shadow, padding, the level-2 title over the secondary description, the
# ghost Cancel beside the destructive action at the end of the footer), then
# answered the ways an alert allows: Escape and Cancel cancel, the action
# closes it, a click outside does nothing, and focus returns to the trigger.
# At 640px and below the action sits above Cancel and both fill the footer.
panel = %(document.querySelector('[data-slot="alert-dialog-content"][open]'))
open_title = -> { js(%((() => { const open = #{panel}; return open ? open.querySelector('[data-slot="alert-dialog-title"]').textContent.trim() : null; })())) }
style = ->(property, pseudo = nil) { js(%(getComputedStyle(#{panel}#{", #{pseudo.to_json}" if pseudo})[#{property.to_json}])) }
part_style = ->(slot, property) { js(%(getComputedStyle(#{panel}.querySelector('[data-slot="#{slot}"]'))[#{property.to_json}])) }
# A part's box against the panel's: left, top, width, height.
box = lambda do |slot|
  js(%(((outer, inner) => [inner.left - outer.left, inner.top - outer.top, inner.width, inner.height].map((n) => Math.round(n * 10) / 10))(#{panel}.getBoundingClientRect(), #{panel}.querySelector('[data-slot="#{slot}"]').getBoundingClientRect())))
end
# The space between a part's bottom edge and the panel's.
below = ->(slot) { js(%(((outer, inner) => Math.round((outer.bottom - inner.bottom) * 10) / 10)(#{panel}.getBoundingClientRect(), #{panel}.querySelector('[data-slot="#{slot}"]').getBoundingClientRect()))) }
width = -> { js(%(Math.round(#{panel}.getBoundingClientRect().width))) }
focused = -> { js("document.activeElement.textContent.trim()") }
# A token's computed colour, read off a sample element.
token = lambda do |name|
  js(%((() => { const sample = document.createElement("div"); sample.style.color = "var(#{name})"; document.body.append(sample); const value = getComputedStyle(sample).color; sample.remove(); return value; })()))
end
radius_xl = js(%((() => { const sample = document.createElement("div"); sample.style.borderRadius = "var(--radius-xl)"; document.body.append(sample); const radius = getComputedStyle(sample).borderTopLeftRadius; sample.remove(); return radius; })()))
outside = lambda do
  @page.mouse.move(x: 8, y: 8)
  sleep 0.15
  @page.mouse.click(x: 8, y: 8)
  sleep 0.3
end
window = lambda do |wide, high|
  @page.command("Emulation.setDeviceMetricsOverride", width: wide, height: high, deviceScaleFactor: 1, mobile: wide < 600)
  sleep 0.3
end
stacked = lambda do
  cancel = box.call("alert-dialog-cancel")
  action = box.call("alert-dialog-action")
  inner = width.call - 32
  action[1] + action[3] + 8 == cancel[1] && action[2] == inner && cancel[2] == inner && action[0] == 16 && cancel[0] == 16
end

expect("the delete confirmation arrives open, as the server drew it") { open_title.call == "Delete item?" }
expect("the panel is 400px wide at the container corner, with the original's high shadow and one 16px padding") do
  width.call == 400 && style.call("borderTopLeftRadius") == radius_xl &&
    style.call("boxShadow") == "rgba(0, 0, 0, 0.1) 0px 2px 2px 0px, rgba(0, 0, 0, 0.1) 0px 8px 24px 0px" &&
    style.call("padding") == "16px" && style.call("borderTopWidth") == "0px"
end
expect("the overlay is the original's, with no blur") do
  style.call("backgroundColor", "::backdrop") == "rgba(1, 18, 40, 0.4)" && style.call("backdropFilter", "::backdrop") == "none"
end
# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
expect("a section with no padding of its own inside the open panel, inside a padded section, pads the default 16px, not the outer section's 40px") do
  js(%((() => { const open = #{panel}; open.parentElement.style.setProperty("--astryx-component-section-propagated", "40px"); open.insertAdjacentHTML("beforeend", '<div id="astryx-overlay-reset-probe" data-slot="astryx-component-section"><div data-slot="astryx-component-section-container">Nested</div></div>'); return true; })()))
  held = soon.call { js(%((() => { const box = document.querySelector("#astryx-overlay-reset-probe > [data-slot='astryx-component-section-container']"); return box ? getComputedStyle(box).paddingLeft : null; })())) == "16px" }
  js(%((() => { document.getElementById("astryx-overlay-reset-probe")?.remove(); #{panel}.parentElement.style.removeProperty("--astryx-component-section-propagated"); return true; })()))
  held
end
# The layout insets the open panel publishes, and its own pair (999px when
# cleared), read off a sample element inside it.
insets = lambda do
  js(<<~JS)
    (() => {
      const open = #{panel};
      if (!open) return null;
      const sample = document.createElement("div");
      sample.style.position = "absolute";
      open.append(sample);
      const read = (name) => { sample.style.width = `var(--astryx-layout-padding-${name}, 999px)`; return getComputedStyle(sample).width; };
      const answer = ["outer-x", "outer-y", "inner-x", "inner-y", "own-outer-x", "own-outer-y"].map(read);
      sample.remove();
      return answer;
    })()
  JS
end
expect("the panel publishes its 16px padding as the layout insets, as the original's Dialog does, and clears a layout's own") do
  soon.call { insets.call == %w[16px 16px 16px 16px 999px 999px] }
end
expect("the title is a level-2 heading, 20px semibold on a 28px line, at the panel's padding") do
  js(%(#{panel}.querySelector('[data-slot="alert-dialog-title"]').tagName)) == "H2" && box.call("alert-dialog-title")[0, 2] == [ 16, 16 ] &&
    %w[fontSize lineHeight fontWeight textAlign].map { part_style.call("alert-dialog-title", _1) } == %w[20px 28px 600 start]
end
expect("the description sits straight under it, 14px on a 20px line in the secondary colour") do
  box.call("alert-dialog-description")[0, 2] == [ 16, 44 ] &&
    %w[fontSize lineHeight fontWeight].map { part_style.call("alert-dialog-description", _1) } == %w[14px 20px 400] &&
    part_style.call("alert-dialog-description", "color") == token.call("--muted-foreground")
end
expect("Cancel takes focus as the alert opens") { active == "button alert-dialog-cancel Cancel" }
expect("above 640px the ghost Cancel and the destructive Delete sit 8px apart at the end of one row, 32px tall") do
  cancel = box.call("alert-dialog-cancel")
  action = box.call("alert-dialog-action")
  cancel[1] == action[1] && (cancel[0] + cancel[2] + 8 - action[0]).abs < 0.5 && (action[0] + action[2] - (400 - 16)).abs < 0.5 &&
    cancel[3] == 32 && action[3] == 32 &&
    part_style.call("alert-dialog-cancel", "backgroundColor") == "rgba(0, 0, 0, 0)" &&
    part_style.call("alert-dialog-action", "backgroundColor") == token.call("--destructive") &&
    part_style.call("alert-dialog-action", "color") == token.call("--background")
end
expect("the footer sits one padding under the description and one above the bottom edge") do
  description = box.call("alert-dialog-description")
  box.call("alert-dialog-footer")[1] == description[1] + description[3] + 16 && below.call("alert-dialog-footer") == 16
end
outside.call
expect("a click outside does not close it") { open_title.call == "Delete item?" }
press "Escape"
expect("Escape cancels it") { open_title.call.nil? }

click text: "Delete item"
expect("its trigger opens it again, with Cancel focused") { open_title.call == "Delete item?" && active == "button alert-dialog-cancel Cancel" }
press "Escape"
expect("Escape closes it and focus returns to the trigger") { open_title.call.nil? && focused.call == "Delete item" }
click text: "Delete item"
click text: "Delete"
expect("the action closes it, and focus returns to the trigger") { open_title.call.nil? && focused.call == "Delete item" }
click text: "Delete item"
hover '[data-slot="alert-dialog-content"][open] [data-slot="alert-dialog-cancel"]'
expect("a hover paints Cancel with the foreground at 5%") { part_style.call("alert-dialog-cancel", "backgroundImage").include?("gradient") }
click text: "Cancel"
expect("Cancel closes it") { open_title.call.nil? && focused.call == "Delete item" }

click text: "Revoke access"
expect("the busy action keeps its width, hides its words and shows the spinner, undimmed") do
  action = '[data-slot="alert-dialog-content"][open] [data-slot="alert-dialog-action"]'
  attr(action, "data-loading") && attr(action, "disabled") && box.call("alert-dialog-action")[2] > 50 &&
    js(%(getComputedStyle(document.querySelector(#{"#{action} [data-slot=\"label\"]".to_json})).color)) == "rgba(0, 0, 0, 0)" &&
    count("#{action} [data-slot=\"spinner\"] svg") == 1 && part_style.call("alert-dialog-action", "opacity") == "1"
end
click '[data-slot="alert-dialog-content"][open] [data-slot="alert-dialog-action"]'
expect("a click on the busy action does nothing: the alert stays open") { open_title.call == "Revoke access?" }
click text: "Cancel"
expect("Cancel closes it") { open_title.call.nil? && focused.call == "Revoke access" }

click text: "Transfer ownership"
expect("a width class makes the alert 480px") { width.call == 480 }
press "Escape"

click text: "Sign out everywhere"
expect("the action takes the variant it is given, the primary fill here") do
  part_style.call("alert-dialog-action", "backgroundColor") == token.call("--primary")
end
press "Escape"

window.call(640, 900)
click text: "Delete item"
expect("at 640px the action sits above Cancel, both the footer's full width") { stacked.call }
press "Escape"
window.call(641, 900)
click text: "Delete item"
expect("at 641px they are one row again") { box.call("alert-dialog-cancel")[1] == box.call("alert-dialog-action")[1] }
press "Escape"

window.call(390, 844)
click text: "Delete item"
expect("on a 390px window the panel keeps 16px clear on each side") { width.call == 358 }
expect("and the action sits above Cancel, both full width") { stacked.call }
press "Escape"
click text: "Transfer ownership"
expect("a requested width still keeps inside the window") { width.call == 358 }
press "Escape"
@page.command("Emulation.setTouchEmulationEnabled", enabled: true, maxTouchPoints: 5)
@page.command("Emulation.setEmulatedMedia", features: [ { name: "pointer", value: "coarse" }, { name: "prefers-reduced-motion", value: "reduce" } ])
expect("the window now has a coarse pointer, as a phone's") { js(%(matchMedia("(pointer: coarse)").matches)) }
click text: "Delete item"
expect("a phone gets the 320px of an iOS alert") { width.call == 320 }
press "Escape"
@page.command("Emulation.setEmulatedMedia", features: [ { name: "pointer", value: "coarse" }, { name: "prefers-reduced-motion", value: "no-preference" } ])
click text: "Delete item"
expect("with motion on, a phone's alert scales down into place as it and the overlay fade in") do
  style.call("animationName") == "community-astryx-component-alert-dialog-present" &&
    style.call("animationName", "::backdrop") == "community-astryx-component-alert-dialog-fade"
end
press "Escape"
@page.command("Emulation.setTouchEmulationEnabled", enabled: false)
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
window.call(1280, 900)
click text: "Delete item"
expect("with a mouse it rises and scales in on the item's keyframes, over 550ms") do
  style.call("animationName") == "community-astryx-component-alert-dialog-enter" && style.call("animationDuration") == "0.55s"
end
expect("and the overlay is there at once") { style.call("animationName", "::backdrop") == "none" }
press "Escape"
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
click text: "Delete item"
expect("with motion reduced it appears at once") { style.call("animationName") == "none" }
press "Escape"

js(%(document.documentElement.classList.add("dark")))
click text: "Delete item"
expect("in the dark scheme the shadow deepens and the overlay darkens") do
  style.call("boxShadow").include?("rgba(0, 0, 0, 0.3) 0px 8px 24px") && style.call("backgroundColor", "::backdrop") == "rgba(17, 17, 18, 0.6)"
end
press "Escape"
js(%(document.documentElement.classList.remove("dark")))
