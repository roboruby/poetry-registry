# frozen_string_literal: true

# The filters sheet arrives open; every other sheet opens from its trigger.
# Each open panel is read for the original's look (its width on the bottom
# edge, the top corners and the three-sided hairline, the shadow and the
# scrim, the 24px grab band and its pill, the heading below the band) and
# its height budget, and closed the ways its purpose allows: an information
# sheet by Escape or a click on the scrim, a form only by Escape or its own
# buttons. Focus returns to the trigger.
panel = %(document.querySelector('[data-slot="drawer-content"][open]'))
open_title = -> { js(%((() => { const open = #{panel}; return open ? open.querySelector('[data-slot="drawer-title"]').textContent.trim() : null; })())) }
style = ->(property, pseudo = nil) { js(%(getComputedStyle(#{panel}#{", #{pseudo.to_json}" if pseudo})[#{property.to_json}])) }
part_style = ->(slot, property, pseudo = nil) { js(%(getComputedStyle(#{panel}.querySelector('[data-slot="#{slot}"]')#{", #{pseudo.to_json}" if pseudo})[#{property.to_json}])) }
# The panel's box in the window: left, top, width, height.
rect = -> { js(%(((r) => [r.left, r.top, r.width, r.height].map((n) => Math.round(n)))(#{panel}.getBoundingClientRect()))) }
# A part's box against the panel's: left, top, width, height.
box = lambda do |slot|
  js(%(((outer, inner) => [inner.left - outer.left, inner.top - outer.top, inner.width, inner.height].map((n) => Math.round(n * 10) / 10))(#{panel}.getBoundingClientRect(), #{panel}.querySelector('[data-slot="#{slot}"]').getBoundingClientRect())))
end
window = -> { js("[window.innerWidth, window.innerHeight]") }
focused = -> { js("document.activeElement.textContent.trim()") }
outside = lambda do
  @page.mouse.move(x: 8, y: 8)
  sleep 0.15
  @page.mouse.click(x: 8, y: 8)
  sleep 0.3
end
radius_xl = js(%((() => { const sample = document.createElement("div"); sample.style.borderRadius = "var(--radius-xl)"; document.body.append(sample); const radius = getComputedStyle(sample).borderTopLeftRadius; sample.remove(); return radius; })()))
border = js(%((() => { const sample = document.createElement("div"); sample.style.color = "var(--border)"; document.body.append(sample); const color = getComputedStyle(sample).color; sample.remove(); return color; })()))

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# The insets the panel publishes, read in its body: the layout's outer and
# inner pairs, its own pair (999px when cleared), and the container's
# block-start on the panel itself, which is only what reaches past the band.
insets = lambda do
  js(<<~JS)
    (() => {
      const open = #{panel};
      const body = open?.querySelector('[data-slot="drawer-body"]');
      if (!body) return null;
      const sample = document.createElement("div");
      sample.style.position = "absolute";
      body.append(sample);
      const read = (name) => { sample.style.width = `var(${name}, 999px)`; return getComputedStyle(sample).width; };
      const answer = ["outer-x", "outer-y", "inner-x", "inner-y", "own-outer-x", "own-outer-y"].map((name) => read(`--astryx-layout-padding-${name}`));
      open.append(sample);
      answer.push(read("--astryx-container-padding-block-start"));
      sample.remove();
      return answer;
    })()
  JS
end

expect("the filters sheet arrives open, as the server drew it") { open_title.call == "Filters" }
expect("a section with no padding of its own inside the open panel, inside a padded section, pads the default 16px, not the outer section's 40px") do
  js(%((() => { const open = #{panel}; open.parentElement.style.setProperty("--astryx-component-section-propagated", "40px"); open.insertAdjacentHTML("beforeend", '<div id="astryx-overlay-reset-probe" data-slot="astryx-component-section"><div data-slot="astryx-component-section-container">Nested</div></div>'); return true; })()))
  held = soon.call { js(%((() => { const box = document.querySelector("#astryx-overlay-reset-probe > [data-slot='astryx-component-section-container']"); return box ? getComputedStyle(box).paddingLeft : null; })())) == "16px" }
  js(%((() => { document.getElementById("astryx-overlay-reset-probe")?.remove(); #{panel}.parentElement.style.removeProperty("--astryx-component-section-propagated"); return true; })()))
  held
end
expect("the panel publishes its whole 16px padding as the layout insets, not the 0px past the band, and clears a layout's own") do
  soon.call { insets.call == %w[16px 16px 16px 16px 999px 999px 0px] }
end
expect("it is as wide as the window up to 640px, centred on the bottom edge") do
  width, height = window.call
  left, top, panel_width, panel_height = rect.call
  panel_width == [ width, 640 ].min && left == ((width - panel_width) / 2.0).round && top + panel_height == height
end
expect("capped, the default, is 62% of the window") { (rect.call[3] - (window.call[1] * 0.62)).abs <= 1 }
expect("its top corners take the container radius and its bottom ones none") do
  style.call("borderTopLeftRadius") == radius_xl && style.call("borderTopRightRadius") == radius_xl && style.call("borderBottomLeftRadius") == "0px"
end
expect("a 1px hairline in the border colour runs on the top and the sides, none on the bottom") do
  style.call("borderTopWidth") == "1px" && style.call("borderLeftWidth") == "1px" && style.call("borderRightWidth") == "1px" &&
    style.call("borderBottomWidth") == "0px" && style.call("borderTopColor") == border && style.call("borderLeftColor") == border
end
expect("it wears the original's high shadow over its scrim, with no blur") do
  style.call("boxShadow") == "rgba(0, 0, 0, 0.1) 0px 2px 2px 0px, rgba(0, 0, 0, 0.1) 0px 8px 24px 0px" &&
    style.call("backgroundColor", "::backdrop") == "rgba(1, 18, 40, 0.4)" && style.call("backdropFilter", "::backdrop") == "none"
end
expect("the grab band is 24px across the top, its pill 36 by 4px, fully round") do
  band = box.call("drawer-swipe-handle")
  band[0] == 1 && band[1] == 1 && band[2] == rect.call[2] - 2 && band[3] == 24 &&
    part_style.call("drawer-swipe-handle", "width", "::after") == "36px" && part_style.call("drawer-swipe-handle", "height", "::after") == "4px" &&
    part_style.call("drawer-swipe-handle", "borderTopLeftRadius", "::after") == "9999px"
end
expect("the heading sits below the band, 16px in, 17px semibold on a 24px line") do
  title = box.call("drawer-title")
  title[0] == 17 && title[1] == 25 && title[3] == 24 &&
    part_style.call("drawer-title", "fontSize") == "17px" && part_style.call("drawer-title", "fontWeight") == "600"
end
expect("the body's content starts 16px under the heading and is padded 16px on its sides") do
  box.call("drawer-body")[1] == 25 + 24 && part_style.call("drawer-body", "paddingTop") == "16px" && part_style.call("drawer-body", "paddingLeft") == "16px" && part_style.call("drawer-body", "paddingRight") == "16px"
end
expect("the panel publishes its padding, at the top only what reaches past the band") do
  %w[--astryx-container-padding-inline-start --astryx-container-padding-block-start --astryx-container-padding-block-end].map do |name|
    js(%((() => { const probe = document.createElement("div"); probe.style.width = "var(#{name})"; #{panel}.append(probe); const width = getComputedStyle(probe).width; probe.remove(); return width; })()))
  end == %w[16px 0px 16px]
end
expect("with motion reduced the panel arrives at once") { style.call("transitionDuration").split(",").all? { |duration| duration.strip == "0s" } }
press "Escape"
expect("Escape closes it") { open_title.call.nil? }

click text: "Open sheet"
expect("the trigger opens it again") { open_title.call == "Filters" }
press "Escape"
expect("Escape closes it and focus returns to its trigger") { open_title.call.nil? && focused.call == "Open sheet" }

click text: "Open sheet"
outside.call
expect("a click on the scrim closes an information sheet") { open_title.call.nil? }

click text: "Open sheet"
click text: "Apply"
expect("its Apply closes it") { open_title.call.nil? }

click text: "Open hug"
expect("hug fits its content, well under the capped height") do
  height = rect.call[3]
  height < window.call[1] * 0.62 && js(%(((body) => body.scrollHeight <= body.clientHeight)(#{panel}.querySelector('[data-slot="drawer-body"]')))) &&
    box.call("drawer-body")[1] + box.call("drawer-body")[3] == height
end
click text: "Close"
expect("its Close closes it") { open_title.call.nil? }

click text: "Open tall"
expect("tall is 92% of the window") { (rect.call[3] - (window.call[1] * 0.92)).abs <= 1 }
press "Escape"

click text: "Edit profile"
expect("the form opens with its subtitle 12px under the heading, 4px apart") do
  open_title.call == "Edit profile" && box.call("drawer-description")[1] == 25 + 24 + 4 && part_style.call("drawer-description", "fontSize") == "12px"
end
expect("its footer closes the column one padding above the bottom edge") do
  footer = box.call("drawer-footer")
  footer[1] + footer[3] == rect.call[3] && part_style.call("drawer-footer", "paddingBottom") == "16px" && part_style.call("drawer-body", "paddingBottom") == "0px"
end
outside.call
expect("a click on the scrim does not close a form") { open_title.call == "Edit profile" }
press "Escape"
expect("Escape closes it and focus returns to its trigger") { open_title.call.nil? && focused.call == "Edit profile" }

js(%(document.querySelectorAll('[data-slot="drawer"]')[1].classList.add("astryx-component-bottom-sheet-padding-8")))
click text: "Open hug"
expect("a padding step pads the sheet on every side, and the heading clears the band by it") do
  box.call("drawer-title")[0..1] == [ 33, 33 ] && part_style.call("drawer-body", "paddingLeft") == "32px" && part_style.call("drawer-body", "paddingBottom") == "32px"
end
press "Escape"
js(%(document.querySelectorAll('[data-slot="drawer"]')[1].classList.remove("astryx-component-bottom-sheet-padding-8")))

click text: "Show directions"
expect("a sheet with snap points keeps the drawer's full-height panel and rests at half the window") do
  width, height = window.call
  top = rect.call[1]
  open_title.call == "Ferry Building" && rect.call[3] == height && (top - (height * 0.5)).abs <= 2 && width.positive?
end
expect("its band is a named button") { attr('[data-slot="drawer-content"][open] [data-slot="drawer-swipe-handle"]', "aria-label").to_s.length.positive? }
click '[data-slot="drawer-content"][open] [data-slot="drawer-swipe-handle"]'
sleep 0.3
expect("a press on the band raises it to 92% of the window") { (rect.call[1] - (window.call[1] * 0.08)).abs <= 2 }
click text: "Start"
expect("its Start closes it") { open_title.call.nil? }

click text: "Show place details"
expect("the no-scrim sheet opens without a modal, so the page stays live") do
  open_title.call == "Central Park" && !js(%(#{panel}.matches(":modal")))
end
click text: "Close details"
expect("its Close details closes it") { open_title.call.nil? }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
click text: "Open sheet"
expect("with motion on the panel rises over 410ms on the original's standard ease") do
  style.call("transitionDuration").include?("0.41s") && style.call("transitionTimingFunction").include?("cubic-bezier(0.24, 1, 0.4, 1)")
end
press "Escape"
sleep 0.6
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

js(%(document.documentElement.classList.add("dark")))
click text: "Open sheet"
expect("in the dark scheme the shadow deepens and the scrim darkens") do
  style.call("boxShadow").include?("rgba(0, 0, 0, 0.3) 0px 8px 24px") && style.call("backgroundColor", "::backdrop") == "rgba(17, 17, 18, 0.6)"
end
press "Escape"
js(%(document.documentElement.classList.remove("dark")))
