# frozen_string_literal: true

# Every drawer opens from its trigger. Each open panel is read for the
# original's look (flush with its edge, full height, square, the hairline on
# the edge that faces the page, the shadow and the scrim, the title and the
# close button in the header's corner, the footer's row) and its width
# budget, and closed the ways its purpose allows: an information drawer by
# Escape, its close button or a click on the scrim, a form only by Escape,
# its close button or its own buttons. Focus returns to the trigger. The
# non-modal drawer leaves a control on the page clickable.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

open_panel = '[data-slot="drawer-content"][open]'
panel = "document.querySelector(#{open_panel.to_json})"
open_title = -> { js(%((() => { const open = #{panel}; return open ? open.querySelector('[data-slot="drawer-title"]').textContent.trim() : null; })())) }
style = ->(property, pseudo = nil) { js(%(getComputedStyle(#{panel}#{", #{pseudo.to_json}" if pseudo})[#{property.to_json}])) }
part_style = ->(selector, property) { js(%(getComputedStyle(#{panel}.querySelector(#{selector.to_json}))[#{property.to_json}])) }
# The panel's box in the window: left, top, width, height.
rect = -> { js(%(((r) => [r.left, r.top, r.width, r.height].map((n) => Math.round(n)))(#{panel}.getBoundingClientRect()))) }
# A part's box against the panel's: left, top, width, height.
box = lambda do |selector|
  js(%(((outer, inner) => [inner.left - outer.left, inner.top - outer.top, inner.width, inner.height].map((n) => Math.round(n * 10) / 10))(#{panel}.getBoundingClientRect(), #{panel}.querySelector(#{selector.to_json}).getBoundingClientRect())))
end
window = -> { js("[window.innerWidth, window.innerHeight]") }
focused = -> { js("document.activeElement.textContent.trim()") }
opens = ->(title) { soon.call { open_title.call == title } }
closes = -> { soon.call { open_title.call.nil? } }
scrim = lambda do
  @page.mouse.move(x: 8, y: 8)
  sleep 0.15
  @page.mouse.click(x: 8, y: 8)
end
close_button = ".astryx-component-drawer-close"
border = js(%((() => { const sample = document.createElement("div"); sample.style.color = "var(--border)"; document.body.append(sample); const color = getComputedStyle(sample).color; sample.remove(); return color; })()))

click text: "Open drawer"
expect("the trigger opens the details drawer") { opens.call("Details") }
expect("a section with no padding of its own inside the open panel, inside a padded section, pads the default 16px, not the outer section's 40px") do
  js(%((() => { const open = #{panel}; open.parentElement.style.setProperty("--astryx-component-section-propagated", "40px"); open.insertAdjacentHTML("beforeend", '<div id="astryx-overlay-reset-probe" data-slot="astryx-component-section"><div data-slot="astryx-component-section-container">Nested</div></div>'); return true; })()))
  held = soon.call { js(%((() => { const box = document.querySelector("#astryx-overlay-reset-probe > [data-slot='astryx-component-section-container']"); return box ? getComputedStyle(box).paddingLeft : null; })())) == "16px" }
  js(%((() => { document.getElementById("astryx-overlay-reset-probe")?.remove(); #{panel}.parentElement.style.removeProperty("--astryx-component-section-propagated"); return true; })()))
  held
end
expect("it is the demo's 360px wide, flush with the end edge and as tall as the window") do
  width, height = window.call
  rect.call == [ width - 360, 0, 360, height ]
end
expect("its corners are square") do
  %w[borderTopLeftRadius borderTopRightRadius borderBottomLeftRadius borderBottomRightRadius].all? { |corner| style.call(corner) == "0px" }
end
expect("a 1px hairline in the border colour runs on the page-facing edge only") do
  style.call("borderLeftWidth") == "1px" && style.call("borderLeftColor") == border &&
    %w[borderTopWidth borderRightWidth borderBottomWidth].all? { |side| style.call(side) == "0px" }
end
expect("it wears the original's high shadow over its scrim, with no blur") do
  style.call("boxShadow") == "rgba(0, 0, 0, 0.1) 0px 2px 2px 0px, rgba(0, 0, 0, 0.1) 0px 8px 24px 0px" &&
    style.call("backgroundColor", "::backdrop") == "rgba(1, 18, 40, 0.4)" && style.call("backdropFilter", "::backdrop") == "none"
end
expect("its title sits 10px down and 16px in, 20px semibold on a 28px line, and stops short of the close button") do
  box.call('[data-slot="drawer-title"]')[0, 4] == [ 17, 10, 291, 28 ] &&
    js(%(((title) => [title.fontSize, title.lineHeight, title.fontWeight])(getComputedStyle(#{panel}.querySelector('[data-slot="drawer-title"]'))))) == %w[20px 28px 600]
end
expect("the close button is 32px square, 8px from the top and the end, with no fill") do
  box.call(close_button) == [ 320, 8, 32, 32 ] && part_style.call(close_button, "backgroundColor") == "rgba(0, 0, 0, 0)"
end
expect("its glyph is 16px at stroke 1.5 and it is named") do
  js(%(((svg) => [getComputedStyle(svg).width, getComputedStyle(svg).strokeWidth].join(" "))(#{panel}.querySelector("#{close_button} svg")))) == "16px 1.5px" &&
    attr("#{open_panel} #{close_button}", "aria-label") == "Close"
end
expect("the content starts one padding below the header, at the inline padding") do
  box.call("p")[0, 2] == [ 17, 48 ]
end
expect("with motion reduced the panel arrives at once") { style.call("transitionDuration").split(",").all? { |duration| duration.strip == "0s" } }
# The insets the panel publishes, read in its body: the layout's outer and
# inner pairs, its own pair (999px when cleared), and the container's
# block-start there.
insets = lambda do
  js(<<~JS)
    (() => {
      const body = #{panel}?.querySelector('[data-slot="drawer-body"]');
      if (!body) return null;
      const sample = document.createElement("div");
      sample.style.position = "absolute";
      body.append(sample);
      const read = (name) => { sample.style.width = `var(${name}, 999px)`; return getComputedStyle(sample).width; };
      const answer = ["outer-x", "outer-y", "inner-x", "inner-y", "own-outer-x", "own-outer-y"].map((name) => read(`--astryx-layout-padding-${name}`));
      answer.push(read("--astryx-container-padding-block-start"));
      sample.remove();
      return answer;
    })()
  JS
end
expect("the panel publishes its 16px padding as the layout insets, clears a layout's own, and the body keeps them under its 0px block-start") do
  soon.call { insets.call == %w[16px 16px 16px 16px 999px 999px 0px] }
end
hover "#{open_panel} #{close_button}"
expect("a hover paints the close button with the foreground at 5%") { soon.call { part_style.call(close_button, "backgroundImage").include?("gradient") } }
click "#{open_panel} #{close_button}"
expect("the close button closes it and focus returns to its trigger") { closes.call && soon.call { focused.call == "Open drawer" } }

click text: "Open drawer"
expect("the trigger opens it again") { opens.call("Details") }
press "Escape"
expect("Escape closes it and focus returns to its trigger") { closes.call && soon.call { focused.call == "Open drawer" } }

click text: "Open drawer"
opens.call("Details")
scrim.call
expect("a click on the scrim closes an information drawer") { closes.call }

focus text: "Open drawer"
press "Enter"
expect("Enter on the trigger opens it") { opens.call("Details") }
press "Escape"
closes.call

click text: "Open start drawer"
expect("the start drawer sits on the left edge at the default 400px, its hairline on the right") do
  opens.call("Navigation") && rect.call == [ 0, 0, 400, window.call[1] ] &&
    style.call("borderRightWidth") == "1px" && style.call("borderLeftWidth") == "0px" && style.call("borderRightColor") == border
end
press "Escape"
closes.call

click text: "Edit host"
expect("the form opens with its inputs one padding under the header") { opens.call("Edit host") && box.call("input")[0] == 17 }
expect("its footer is an end-aligned row of buttons 8px apart, one padding above the bottom edge") do
  footer = box.call('[data-slot="drawer-footer"]')
  buttons = js(%(Array.from(#{panel}.querySelectorAll('[data-slot="drawer-footer"] button')).map((b) => Math.round(b.getBoundingClientRect().left))))
  gap = js(%(((a, b) => Math.round(b.left - a.right))(...Array.from(#{panel}.querySelectorAll('[data-slot="drawer-footer"] button')).map((b) => b.getBoundingClientRect()))))
  last_right = js(%(Math.round(Array.from(#{panel}.querySelectorAll('[data-slot="drawer-footer"] button')).pop().getBoundingClientRect().right)))
  footer[1] + footer[3] == rect.call[3] && part_style.call('[data-slot="drawer-footer"]', "paddingBottom") == "16px" && buttons.size == 2 && gap == 8 && last_right == rect.call[0] + rect.call[2] - 16
end
scrim.call
expect("a click on the scrim does not close a form") { stays.call { open_title.call == "Edit host" } }
press "Escape"
expect("Escape closes it and focus returns to its trigger") { closes.call && soon.call { focused.call == "Edit host" } }
click text: "Edit host"
opens.call("Edit host")
click text: "Save"
expect("its Save closes it") { closes.call }

click text: "Open modal drawer"
expect("the modal drawer is 400px wide with a scrim over the page") do
  opens.call("Edit details") && rect.call[2] == 400 && js(%(#{panel}.matches(":modal")))
end
press "Escape"
closes.call

click text: "Open non-modal drawer"
expect("the non-modal drawer opens without a modal, so the page stays live") do
  opens.call("Inspector") && !js(%(#{panel}.matches(":modal")))
end
live = "#astryx-drawer-live"
click live
expect("a control on the page behind it is still clickable") { soon.call { attr(live, "aria-checked") == "true" || js(%(document.querySelector(#{live.to_json}).checked)) == true } }
click "#{open_panel} #{close_button}"
expect("its close button closes it") { closes.call }

click text: "Open host details"
expect("a drawer with a subtitle keeps it 12px under the title, and the badge sits before the close button") do
  opens.call("web-prod-04") && box.call('[data-slot="drawer-description"]')[1] == 38 && part_style.call('[data-slot="drawer-description"]', "fontSize") == "12px" &&
    js(%(((badge, close) => badge.right <= close.left && Math.abs((badge.top + badge.bottom) / 2 - (close.top + close.bottom) / 2) <= 1)(#{panel}.querySelector('[data-slot="badge"]').getBoundingClientRect(), #{panel}.querySelector("#{close_button}").getBoundingClientRect())))
end
press "Escape"
closes.call

click text: "Open header with divider"
expect("a header with a divider is ruled off across the panel's width, the body one padding below it") do
  opens.call("Host details") &&
    part_style.call('[data-slot="drawer-header"]', "borderBottomWidth") == "1px" &&
    part_style.call('[data-slot="drawer-header"]', "borderBottomColor") == border &&
    js(%(((panel, header) => { const p = panel.getBoundingClientRect(); const h = header.getBoundingClientRect(); return Math.abs(h.left - (p.left + 1)) <= 1 && Math.abs(h.right - p.right) <= 1; })(#{panel}, #{panel}.querySelector('[data-slot="drawer-header"]'))))
end
expect("its rule sits at the original's 66px, under the subtitle, and the body's content one padding below") do
  header = box.call('[data-slot="drawer-header"]')
  (header[1] + header[3]).round == 66 && box.call(".bg-muted")[1].round == 82
end
press "Escape"
closes.call

click text: "Open start content"
expect("the start button sits before the title, its top 6px under the title's, and the close button stays at the end") do
  opens.call("Instance") &&
    js(%(((back, title, close) => back.right <= title.left && Math.abs(back.top - title.top - 6) <= 1 && back.width === 32 && back.height === 32 && title.right <= close.left)(#{panel}.querySelector(".astryx-component-drawer-start [data-slot=button]").getBoundingClientRect(), #{panel}.querySelector('[data-slot="drawer-title"]').getBoundingClientRect(), #{panel}.querySelector("#{close_button}").getBoundingClientRect())))
end
expect("the start button sits 16px in and 16px down, on the padding line, wears the ghost look and is named") do
  box.call(".astryx-component-drawer-start [data-slot=button]")[0, 2] == [ 17, 16 ] &&
    part_style.call(".astryx-component-drawer-start [data-slot=button]", "backgroundColor") == "rgba(0, 0, 0, 0)" &&
    attr("#{open_panel} .astryx-component-drawer-start [data-slot=button]", "aria-label") == "Back"
end
press "Escape"
closes.call

{ "320px" => 320, "32rem" => 512, "50%" => (window.call[0] / 2.0).round }.each do |label, width|
  click text: label
  expect("the #{label} budget is #{width}px wide") { opens.call("Width budget") && rect.call[2] == width }
  press "Escape"
  closes.call
end

js(%(document.querySelectorAll('[data-slot="drawer"]')[2].classList.add("astryx-component-drawer-padding-8")))
click text: "Edit host"
expect("a padding step pads the panel on every side, and the title clears the top by it less 6px") do
  opens.call("Edit host") && box.call('[data-slot="drawer-title"]')[0, 2] == [ 33, 26 ] && box.call("input")[0] == 33
end
press "Escape"
closes.call
js(%(document.querySelectorAll('[data-slot="drawer"]')[2].classList.remove("astryx-component-drawer-padding-8")))

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
click text: "Open drawer"
expect("with motion on the panel slides in over 410ms on the original's standard ease") do
  opens.call("Details") && style.call("transitionDuration").include?("0.41s") && style.call("transitionTimingFunction").include?("cubic-bezier(0.24, 1, 0.4, 1)")
end
press "Escape"
closes.call
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

js(%(document.documentElement.classList.add("dark")))
click text: "Open drawer"
expect("in the dark scheme the shadow deepens and the scrim darkens") do
  opens.call("Details") && style.call("boxShadow").include?("rgba(0, 0, 0, 0.3) 0px 8px 24px") && style.call("backgroundColor", "::backdrop") == "rgba(17, 17, 18, 0.6)"
end
press "Escape"
closes.call
js(%(document.documentElement.classList.remove("dark")))
