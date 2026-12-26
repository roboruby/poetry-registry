# frozen_string_literal: true

# Every drawer opens from its toggle. Each open panel is read for the original's look (320px,
# full height, the hairline on its inner edge, the header row) and closed the
# ways a person closes it, with focus returning to the toggle.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
panel = %(document.querySelector('[data-slot="sheet-content"][open]'))
title = -> { js(%((() => { const open = #{panel}; return open ? open.querySelector('[data-slot="sheet-title"]').textContent.trim() : null; })())) }
rect = -> { js(%(((r) => [Math.round(r.left), Math.round(r.right), Math.round(r.top), Math.round(r.bottom), Math.round(r.width)])(#{panel}.getBoundingClientRect()))) }
style = ->(property) { js(%(getComputedStyle(#{panel})[#{property.to_json}])) }
part = lambda do |slot|
  js(%(((outer, inner) => [inner.left - outer.left, inner.top - outer.top, inner.width, inner.height].map((n) => Math.round(n * 10) / 10))(#{panel}.getBoundingClientRect(), #{panel}.querySelector('[data-slot="#{slot}"]').getBoundingClientRect())))
end
toggle_focused = ->(id) { js(%(document.activeElement.id === #{id.to_json})) }
window_width = js("window.innerWidth")

click "#astryx-mobile-nav-basic-toggle"
expect("the toggle opens the basic drawer, named Navigation") { soon.call { title.call == "Navigation" } }
expect("it rests at the start edge, 320px wide and the window's full height") do
  soon.call { r = rect.call; r[0] == 0 && r[4] == [ 320, (window_width * 0.85).floor ].min && r[2] == 0 && r[3] == js("window.innerHeight") }
end
expect("its hairline is on the inner edge only and its surface is the theme's background") do
  style.call("borderRightWidth") == "1px" && style.call("borderLeftWidth") == "0px" && style.call("borderTopWidth") == "0px" &&
    style.call("backgroundColor") == js(%(getComputedStyle(document.body).getPropertyValue("--background") && (() => { const s = document.createElement("i"); s.style.backgroundColor = "var(--background)"; document.body.append(s); const c = getComputedStyle(s).backgroundColor; s.remove(); return c; })()))
end
expect("the overlay is the original's scrim with no blur") do
  js(%(getComputedStyle(#{panel}, "::backdrop").backgroundColor)).start_with?("rgba(1, 18, 40") && js(%(getComputedStyle(#{panel}, "::backdrop").backdropFilter)) == "none"
end
expect("the header row is 48px high with 8px padding, a rule under it, and the title 20px semibold") do
  header = part.call("sheet-header")
  header[3] == 48 && style.call("fontSize") == "14px" &&
    js(%(getComputedStyle(#{panel}.querySelector('[data-slot="sheet-header"]')).borderBottomWidth)) == "1px" &&
    js(%(getComputedStyle(#{panel}.querySelector('[data-slot="sheet-header"]')).paddingLeft)) == "8px" &&
    js(%(((t) => [t.fontSize, t.fontWeight])(getComputedStyle(#{panel}.querySelector('[data-slot="sheet-title"]'))))) == %w[20px 600]
end
expect("the close button is the 32px ghost button at the header's end, 8px in from the rule") { part.call("sheet-close") == [ 279, 8, 32, 32 ] }
expect("the navigation rows are 32px high and 34px apart, the selected one filled") do
  rows = js(%(Array.from(#{panel}.querySelectorAll("a")).map((a) => Math.round(a.getBoundingClientRect().top * 10) / 10)))
  js(%(Math.round(#{panel}.querySelector("a").getBoundingClientRect().height))) == 32 && (rows[1] - rows[0]).round(1) == 34 &&
    js(%(getComputedStyle(#{panel}.querySelector('a[aria-current="page"]')).backgroundColor)) != "rgba(0, 0, 0, 0)"
end
expect("a section with no padding of its own inside the open panel, inside a padded section, pads the default 16px, not the outer section's 40px") do
  js(%((() => { const open = #{panel}; open.parentElement.style.setProperty("--astryx-component-section-propagated", "40px"); open.insertAdjacentHTML("beforeend", '<div id="astryx-overlay-reset-probe" data-slot="astryx-component-section"><div data-slot="astryx-component-section-container">Nested</div></div>'); return true; })()))
  held = soon.call { js(%((() => { const box = document.querySelector("#astryx-overlay-reset-probe > [data-slot='astryx-component-section-container']"); return box ? getComputedStyle(box).paddingLeft : null; })())) == "16px" }
  js(%((() => { document.getElementById("astryx-overlay-reset-probe")?.remove(); #{panel}.parentElement.style.removeProperty("--astryx-component-section-propagated"); return true; })()))
  held
end
expect("the page's own scrim styles no other sheet or dialog") { js(%(document.querySelectorAll('[data-slot="sheet-content"]:not(.astryx-component-mobile-nav)').length)) == 0 }
shot "basic-open"

press "Escape"
expect("Escape closes it") { soon.call { title.call.nil? } }
expect("focus returns to the toggle") { soon.call { toggle_focused.call("astryx-mobile-nav-basic-toggle") } }

click "#astryx-mobile-nav-basic-toggle"
expect("the toggle opens it, named Navigation") { soon.call { title.call == "Navigation" && rect.call[0] == 0 } }
expect("the toggle is a ghost icon button with a name") do
  attr("#astryx-mobile-nav-basic-toggle", "aria-label") == "Open navigation" && attr("#astryx-mobile-nav-basic-toggle", "data-variant") == "ghost"
end
click '[data-slot="sheet-close"]'
expect("the close button closes it") { soon.call { title.call.nil? } }
expect("focus returns to the toggle after the close button") { soon.call { toggle_focused.call("astryx-mobile-nav-basic-toggle") } }

click "#astryx-mobile-nav-end-toggle"
expect("the end drawer is titled Settings and rests at the right edge") do
  soon.call { title.call == "Settings" && rect.call[1] == window_width && rect.call[4] == [ 320, (window_width * 0.85).floor ].min }
end
expect("its hairline is on the start side") { style.call("borderLeftWidth") == "1px" && style.call("borderRightWidth") == "0px" }
shot "end-open"
press "Escape"
expect("Escape closes the end drawer") { soon.call { title.call.nil? } }

click "#astryx-mobile-nav-untitled-toggle"
expect("the untitled drawer is named Navigation and shows no heading") do
  soon.call { title.call == "Navigation" } && part.call("sheet-title")[2] <= 1 &&
    js(%(#{panel}.getAttribute("aria-labelledby") === #{panel}.querySelector('[data-slot="sheet-title"]').id))
end
expect("the close button is alone at the header's end") { part.call("sheet-header")[3] == 48 && part.call("sheet-close")[1] == 8 }
shot "untitled-open"
press "Escape"
expect("Escape closes it and focus returns to its toggle") { soon.call { title.call.nil? && toggle_focused.call("astryx-mobile-nav-untitled-toggle") } }
