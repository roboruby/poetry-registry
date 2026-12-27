# frozen_string_literal: true

# The profile form arrives open; every other dialog opens from its trigger.
# Each open panel is read for the original's look (corner, shadow, padding,
# width, the title and the close button in the header's corner) and closed
# the ways its purpose allows: an information dialog by Escape, its close
# button or a click outside; a form by Escape or its close button; a
# required one only from its footer. Focus returns to the trigger.
panel = %(document.querySelector('[data-slot="dialog-content"][open]'))
open_title = -> { js(%((() => { const open = #{panel}; return open ? open.querySelector('[data-slot="dialog-title"]').textContent.trim() : null; })())) }
style = ->(property, pseudo = nil) { js(%(getComputedStyle(#{panel}#{", #{pseudo.to_json}" if pseudo})[#{property.to_json}])) }
# A part's box against the panel's: left, top, width, height.
box = lambda do |slot|
  js(%(((outer, inner) => [inner.left - outer.left, inner.top - outer.top, inner.width, inner.height].map((n) => Math.round(n * 10) / 10))(#{panel}.getBoundingClientRect(), #{panel}.querySelector('[data-slot="#{slot}"]').getBoundingClientRect())))
end
# The space between a part's bottom edge and the panel's.
below = ->(slot) { js(%(((outer, inner) => Math.round((outer.bottom - inner.bottom) * 10) / 10)(#{panel}.getBoundingClientRect(), #{panel}.querySelector('[data-slot="#{slot}"]').getBoundingClientRect()))) }
size = -> { js(%(((r) => [Math.round(r.width), Math.round(r.height)])(#{panel}.getBoundingClientRect()))) }
focused = -> { js("document.activeElement.textContent.trim()") }
outside = lambda do
  @page.mouse.move(x: 8, y: 8)
  sleep 0.15
  @page.mouse.click(x: 8, y: 8)
  sleep 0.3
end
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# The original's card layout (a ruled header, the content, a ruled footer)
# as the layout ports render it, put in an open panel to read the padding
# its parts take from the insets the panel publishes.
layout_markup = <<~HTML.delete("\n")
  <div id="astryx-component-dialog-probe-layout" data-slot="astryx-component-layout" data-height="fill" data-has-header data-has-footer><div data-slot="astryx-component-layout-inner" class="flex flex-col">
  <div data-slot="astryx-component-layout-area" class="contents" data-area="header"><div class="shrink-0" data-slot="astryx-component-layout-header" data-divider="true"><div data-slot="astryx-component-layout-header-inner" class="box-border mx-auto"><h3 class="astryx-component-text astryx-component-heading" data-slot="astryx-component-heading" data-color="primary" data-display="block" data-level="3">Edit Profile</h3></div></div></div>
  <div data-slot="astryx-component-layout-middle" class="flex flex-row flex-1 min-h-0"><div data-slot="astryx-component-layout-area" class="grow min-h-0 min-w-0" data-area="content"><div class="box-border h-full flex-1 min-h-0" data-slot="astryx-component-layout-content"><span class="astryx-component-text" data-slot="astryx-component-text" data-type="body" data-color="secondary" data-display="inline">Update your display name, bio, and profile photo. Changes are saved immediately.</span></div></div></div>
  <div data-slot="astryx-component-layout-area" class="contents" data-area="footer"><div class="shrink-0" data-slot="astryx-component-layout-footer" data-divider="true"><div data-slot="astryx-component-layout-footer-inner" class="box-border mx-auto"><div class="flex flex-row justify-end gap-2" data-slot="astryx-component-stack"><button class="cn-button cn-button-variant-ghost cn-button-size-default inline-flex shrink-0 items-center justify-center whitespace-nowrap" data-slot="button" data-variant="ghost" type="button">Cancel</button><button class="cn-button cn-button-variant-default cn-button-size-default inline-flex shrink-0 items-center justify-center whitespace-nowrap" data-slot="button" data-variant="default" type="button">Save changes</button></div></div></div></div>
  </div></div>
HTML
# The padding of the injected layout's header, content and footer.
layout_padding = lambda do
  js(<<~JS)
    (() => {
      const layout = document.getElementById("astryx-component-dialog-probe-layout");
      if (!layout) return null;
      return ["header-inner", "content", "footer-inner"].map((slot) => {
        const style = getComputedStyle(layout.querySelector(`[data-slot="astryx-component-layout-${slot}"]`));
        return [style.paddingTop, style.paddingRight, style.paddingBottom, style.paddingLeft].join(" ");
      });
    })()
  JS
end
radius_xl = js(%((() => { const sample = document.createElement("div"); sample.style.borderRadius = "var(--radius-xl)"; document.body.append(sample); const radius = getComputedStyle(sample).borderTopLeftRadius; sample.remove(); return radius; })()))

expect("the profile form arrives open, as the server drew it") { open_title.call == "Edit profile" }
expect("the panel takes the container corner, the original's high shadow and one 16px padding") do
  style.call("borderTopLeftRadius") == radius_xl && style.call("boxShadow") == "rgba(0, 0, 0, 0.1) 0px 2px 2px 0px, rgba(0, 0, 0, 0.1) 0px 8px 24px 0px" &&
    style.call("padding") == "16px" && style.call("borderTopWidth") == "0px"
end
expect("the form's width class makes it the original's 480px") { size.call.first == 480 }
expect("the overlay is the original's, with no blur") do
  style.call("backgroundColor", "::backdrop") == "rgba(1, 18, 40, 0.4)" && style.call("backdropFilter", "::backdrop") == "none"
end
expect("the subtitle sits under the title, 12px in the secondary colour") do
  box.call("dialog-description")[0, 2] == [ 16, 38 ] && js(%(getComputedStyle(#{panel}.querySelector('[data-slot="dialog-description"]')).fontSize)) == "12px"
end
expect("the content starts one padding below the subtitle") { js(%(#{panel}.querySelector(":scope > .gap-4").getBoundingClientRect().top - #{panel}.getBoundingClientRect().top)).round(1) == 65.1 }
expect("the footer is a row at the end, one padding above the bottom edge") do
  below.call("dialog-footer") == 16 && js(%(getComputedStyle(#{panel}.querySelector('[data-slot="dialog-footer"]')).flexDirection)) == "row"
end
outside.call
expect("a click outside does not close a form") { open_title.call == "Edit profile" }
press "Escape"
expect("Escape closes it") { open_title.call.nil? }

click text: "Open dialog"
expect("the trigger opens the showcase") { open_title.call == "Modal Title" }
expect("the showcase is the original's 400 by 84") { size.call == [ 400, 84 ] }
expect("its title sits 10px down and 16px in, 20px semibold on a 28px line, and stops 36px short of the end") do
  box.call("dialog-title") == [ 16, 10, 332, 28 ] &&
    js(%(((title) => [title.fontSize, title.lineHeight, title.fontWeight])(getComputedStyle(#{panel}.querySelector('[data-slot="dialog-title"]'))))) == %w[20px 28px 600]
end
expect("the close button is 32px square, 8px from the top and the end, with no fill") do
  box.call("dialog-close") == [ 360, 8, 32, 32 ] &&
    js(%(getComputedStyle(#{panel}.querySelector('[data-slot="dialog-close"]')).backgroundColor)) == "rgba(0, 0, 0, 0)"
end
expect("the content starts one padding below the header") { js(%(#{panel}.querySelector("p").getBoundingClientRect().top - #{panel}.getBoundingClientRect().top)) == 48 }
expect("with motion reduced the panel appears at once") { style.call("animationName") == "none" }
expect("a layout put in the open panel pads its header, content and footer 16px, the panel's padding") do
  soon.call { open_title.call == "Modal Title" } &&
    js(%((() => { #{panel}.insertAdjacentHTML("beforeend", #{layout_markup.to_json}); return true; })())) &&
    soon.call { layout_padding.call == [ "16px 16px 16px 16px" ] * 3 }
end
expect("with the panel at padding 6 they pad 24px, not 16px") do
  js(%((() => { #{panel}.classList.add("astryx-component-dialog-padding-6"); return true; })())) &&
    soon.call { layout_padding.call == [ "24px 24px 24px 24px" ] * 3 }
end
expect("a section with no padding of its own inside the open panel, inside a padded section, pads the default 16px, not the outer section's 40px") do
  js(%((() => { const open = #{panel}; open.parentElement.style.setProperty("--astryx-component-section-propagated", "40px"); open.insertAdjacentHTML("beforeend", '<div id="astryx-overlay-reset-probe" data-slot="astryx-component-section"><div data-slot="astryx-component-section-container">Nested</div></div>'); return true; })()))
  held = soon.call { js(%((() => { const box = document.querySelector("#astryx-overlay-reset-probe > [data-slot='astryx-component-section-container']"); return box ? getComputedStyle(box).paddingLeft : null; })())) == "16px" }
  js(%((() => { document.getElementById("astryx-overlay-reset-probe")?.remove(); #{panel}.parentElement.style.removeProperty("--astryx-component-section-propagated"); return true; })()))
  held
end
js(%((() => { document.getElementById("astryx-component-dialog-probe-layout").remove(); #{panel}.classList.remove("astryx-component-dialog-padding-6"); })()))
press "Escape"
expect("Escape closes it and focus returns to its trigger") { open_title.call.nil? && focused.call == "Open dialog" }

click text: "Open dialog"
outside.call
expect("a click outside closes an information dialog") { open_title.call.nil? }

click text: "Edit profile"
close = '[data-slot="dialog-content"][open] [data-slot="dialog-close"]'
hover close
expect("a hover paints the close button with the foreground at 5%") { js(%(getComputedStyle(document.querySelector(#{close.to_json})).backgroundImage)).include?("gradient") }
click close
expect("the close button closes the form and focus returns to its trigger") { open_title.call.nil? && focused.call == "Edit profile" }

focus text: "Open dialog"
press "Enter"
expect("Enter on the trigger opens the dialog") { open_title.call == "Modal Title" }
note("what the dialog focuses as it opens", active)
expect("the keyboard's focus draws a 2px ring 3px off the close button") do
  js(%((() => { const button = document.querySelector('[data-slot="dialog-content"][open] [data-slot="dialog-close"]'); button.focus(); const look = getComputedStyle(button); return button.matches(":focus-visible") && look.outlineStyle === "solid" && look.outlineWidth === "2px" && look.outlineOffset === "3px"; })()))
end
press "Escape"

click text: "Transfer ownership"
expect("the required dialog opens with no close button") { open_title.call == "Transfer project ownership" && count(close).zero? }
expect("and its title spans the whole header") { box.call("dialog-title")[2] == 368 }
outside.call
expect("a click outside does not close it") { open_title.call == "Transfer project ownership" }
click text: "Cancel"
expect("its Cancel closes it") { open_title.call.nil? }

click text: "Open documentation"
expect("the fullscreen dialog fills the window, square") do
  size.call == js("[window.innerWidth, window.innerHeight]") && style.call("borderTopLeftRadius") == "0px"
end
expect("its header and footer are ruled off across the full width") do
  header = box.call("dialog-header")
  footer = box.call("dialog-footer")
  header[0].zero? && header[2] == size.call.first && footer[0].zero? &&
    js(%(getComputedStyle(#{panel}.querySelector('[data-slot="dialog-header"]')).borderBottomWidth)) == "1px" &&
    js(%(getComputedStyle(#{panel}.querySelector('[data-slot="dialog-footer"]')).borderTopWidth)) == "1px"
end
expect("and its footer rests one padding above the bottom edge") { below.call("dialog-footer") == 16 }
click text: "Close"
expect("the footer's Close closes it") { open_title.call.nil? }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
click text: "Open dialog"
expect("with motion on the panel rises and scales in on the item's keyframes, over 550ms") do
  style.call("animationName") == "community-astryx-component-dialog-enter" && style.call("animationDuration") == "0.55s"
end
expect("and the overlay is there at once") { style.call("animationName", "::backdrop") == "none" }
press "Escape"
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

js(%(document.documentElement.classList.add("dark")))
click text: "Open dialog"
expect("in the dark scheme the shadow deepens and the overlay darkens") do
  style.call("boxShadow").include?("rgba(0, 0, 0, 0.3) 0px 8px 24px") && style.call("backgroundColor", "::backdrop") == "rgba(17, 17, 18, 0.6)"
end
press "Escape"
js(%(document.documentElement.classList.remove("dark")))
