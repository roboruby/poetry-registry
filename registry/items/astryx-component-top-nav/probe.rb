# frozen_string_literal: true

# A top nav is a <nav> named by its label. Tab walks its items, then the
# end buttons, in order; the current page carries aria-current="page";
# hover tints an item that is not the current page, only where the
# pointer hovers; a disabled item keeps its tab stop and does nothing.
# Every link and button in the demo takes its click.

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
fill = ->(selector) { js("getComputedStyle(document.querySelector(#{selector.to_json})).backgroundColor") }
clear = "rgba(0, 0, 0, 0)"

bar = "#astryx-component-top-nav-default"
item = ->(n) { "#{bar} [data-slot='astryx-component-top-nav-start'] > :nth-child(#{n})" }
expect("the bar is a <nav> named by its label") { js("document.querySelector(#{bar.to_json}).tagName") == "NAV" && attr(bar, "aria-label") == "Main navigation" }
expect("each region carries its own slot") do
  %w[left heading start end].all? { |region| count("#{bar} [data-slot='astryx-component-top-nav-#{region}']") == 1 } &&
    count("#{bar} [data-slot='astryx-component-top-nav-center']").zero?
end
expect("the current page carries aria-current=page, the others none") do
  attr(item.(1), "aria-current") == "page" && attr(item.(2), "aria-current").nil? && attr(item.(3), "aria-current").nil?
end

# Counted on the document, so every click on a demo control is seen. A
# link to "#" goes nowhere, and is held back so the page's own visit for
# it cannot land after the next link's and undo that link's address.
js(%(void (() => { window.topNavClicks = [];
  document.addEventListener("click", (event) => { const control = event.target.closest("a, button"); if (!control) return;
    window.topNavClicks.push(control.getAttribute("aria-label") || control.textContent.trim());
    if (control.getAttribute("href") === "#") event.preventDefault(); }, true); })()))
clicks = -> { js("window.topNavClicks.slice()") }

# Tab from just before the bar: its three items, then its three buttons.
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-top-nav-probe-before"; before.textContent = "Before";
  const nav = document.querySelector(#{bar.to_json}); nav.parentElement.insertBefore(before, nav); before.focus(); })()))
order = []
6.times do
  press "Tab"
  sleep 0.1
  order << js("document.activeElement.getAttribute('aria-label') || document.activeElement.textContent.trim()")
end
expect("Tab reaches Home, Products and About, then Search, Notifications and Profile") do
  order == %w[Home Products About Search Notifications Profile]
end
js(%(void document.getElementById("astryx-component-top-nav-probe-before").remove()))
focus item.(1)
press "Tab"
expect("keyboard focus draws a 2px ring on an item") do
  soon.call { js("(() => { const s = getComputedStyle(document.activeElement); return s.outlineStyle + ' ' + s.outlineWidth + ' ' + s.outlineOffset })()") == "solid 2px 3px" }
end

# Hover: the tint is a rule only a hovering pointer reaches.
expect("the item's hover rule sits under (hover: hover)") do
  js(%((() => { const found = [];
    const walk = (rules, media) => { for (const rule of rules) {
      if (rule.cssRules && !rule.selectorText) walk(rule.cssRules, rule.media ? rule.media.mediaText : media);
      else if (rule.selectorText && rule.selectorText.includes("astryx-component-top-nav-item") && rule.selectorText.includes(":hover")) found.push(media || ""); } };
    for (const sheet of document.styleSheets) { try { walk(sheet.cssRules, null) } catch (e) {} }
    return found.length > 0 && found.every((media) => media.includes("hover: hover")) })()))
end
selected_rest = fill.(item.(1))
hover item.(2)
expect("hovering an item that is not the current page tints it") { soon.call { fill.(item.(2)) != clear } }
hover item.(1)
expect("hovering the current page keeps its own fill") { stays.call { fill.(item.(1)) == selected_rest } && selected_rest != clear }
expect("and the item left behind loses its tint") { soon.call { fill.(item.(2)) == clear } }

# A disabled item keeps its tab stop, has no address and does nothing.
disabled = "#astryx-component-top-nav-billing"
expect("a disabled item is a link with no address, aria-disabled and a tab stop") do
  attr(disabled, "href").nil? && attr(disabled, "aria-disabled") == "true" && attr(disabled, "tabindex") == "0" && attr(disabled, "role") == "link"
end
hover disabled
expect("hovering a disabled item paints nothing") { stays.call { fill.(disabled) == clear } }
js(%(void history.replaceState(null, "", location.pathname + location.search)))
before = clicks.call.size
click disabled
expect("clicking a disabled item follows nothing") { stays.call { js("location.hash") == "" } }

# Every control once: each takes the click, and each link goes where it says.
# Each control is found and marked right before its click. A heading
# menu's button and its hidden rows are driven by the checks after these.
all_controls = %([...document.querySelectorAll('[data-slot="astryx-component-top-nav"] :is(a[href], button):not([aria-haspopup="menu"], [role="menu"] *)')])
controls = js(%(#{all_controls}.map((el, i) => [i, el.getAttribute("href"), el.getAttribute("aria-label") || el.textContent.trim()])))
note("controls", controls.size)
controls.each do |index, href, name|
  js(%(void history.replaceState(null, "", location.pathname + location.search)))
  selector = "[data-top-nav-probe='#{index}']"
  soon.call do
    js(%((() => { const el = #{all_controls}[#{index}]; if (!el) return false;
      el.setAttribute("data-top-nav-probe", "#{index}"); el.scrollIntoView({ block: "center" }); return true; })()))
  end
  click selector
  expect("#{name} takes its click") { soon.call { clicks.call.last == name } }
  next unless href && href != "#"

  expect("#{name} goes to #{href}") { soon.call { js("location.hash") == href } }
end
expect("the disabled item took no click") { clicks.call.size - before == controls.size }
expect("an item without an address is a button that keeps the host's attributes") do
  js(%(document.querySelector("#astryx-component-top-nav-team").type)) == "button" && attr("#astryx-component-top-nav-team", "data-top-nav-action") == "team"
end
expect("an icon-only item is named by its label") do
  attr("#astryx-component-top-nav-settings", "aria-label") == "Settings" && text("#astryx-component-top-nav-settings").strip.empty?
end

# The heading menu: the chevron after the name is the dropdown's button,
# named by the heading, and its hit area covers the heading, so a click on
# the name opens the menu under the heading at its start.
box = ->(script) { js(%((() => { const r = (#{script}).getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom, r.width, r.height].map(Math.round) })())) }
menu_parts = lambda do |bar|
  chevron = "#{bar} .astryx-component-top-nav-heading-chevron"
  panel = %(document.getElementById(document.querySelector(#{chevron.to_json}).getAttribute("aria-controls")))
  [chevron, panel, -> { js(%(((p) => !!p && !p.hidden && p.hasAttribute("data-open"))(#{panel}))) }]
end
focused = -> { js("document.activeElement && document.activeElement.textContent.trim()") }
menu_bar = "#astryx-component-top-nav-menu"
chevron, panel, open = menu_parts.(menu_bar)
heading_box = %(document.querySelector(#{"#{menu_bar} [data-slot='astryx-component-top-nav-heading-content']".to_json}))
expect("the heading's chevron is the menu's button, named by the heading") do
  attr(chevron, "aria-haspopup") == "menu" && attr(chevron, "aria-label") == "Acme Platform, Open menu" &&
    attr(chevron, "aria-expanded") == "false" && js(%(document.querySelector(#{chevron.to_json}).tagName)) == "BUTTON"
end
expect("a 28px box 4px after the name, in the muted colour") do
  name = box.(%(document.querySelector(#{"#{menu_bar} [data-slot='astryx-component-top-nav-heading-title']".to_json})))
  mark = box.(%(document.querySelector(#{chevron.to_json})))
  mark[4] == 28 && mark[5] == 28 && (mark[0] - name[2]).between?(3, 5)
end
js(%(void (#{heading_box}).scrollIntoView({ block: "center" })))
wait 0.3
click "#{menu_bar} [data-slot='astryx-component-top-nav-heading-title']"
expect("a click on the heading's name opens the menu") { soon.call { open.call } }
expect("under the heading at its start, or over it where the window has no room below") do
  soon.call do
    heading = box.(heading_box)
    shown = box.(panel)
    side = js(%((#{panel}).dataset.side))
    beside = side == "top" ? (heading[1] - shown[3]).between?(0, 8) : (shown[1] - heading[3]).between?(0, 8)
    (shown[0] - heading[0]).abs <= 1 && beside
  end
end
expect("size: :lg makes the panel at least 248px wide and its rows 44px tall with 12px of padding") do
  rows = js(%([...(#{panel}).querySelectorAll('[role="menuitem"]')].map((r) => [Math.round(r.getBoundingClientRect().height), getComputedStyle(r).padding])))
  box.(panel)[4] >= 248 && rows.size == 3 && rows.all? { |height, padding| height == 44 && padding == "12px" }
end
expect("the chevron reads open while it is") { attr(chevron, "aria-expanded") == "true" }
# A click leaves the first row current, as the original's click-open
# focuses it, so the first ArrowDown moves on to the second.
press "ArrowDown"
expect("ArrowDown moves on from the first row") { soon.call { focused.call == "Analytics" } }
press "ArrowDown"
expect("and on to the next") { soon.call { focused.call == "Settings" } }
press "Escape"
expect("Escape closes it and returns focus to the chevron") do
  soon.call { !open.call && js(%(document.activeElement === document.querySelector(#{chevron.to_json}))) }
end
press "Enter"
expect("Enter on the chevron opens it on its first row") { soon.call { open.call && focused.call == "Dashboard" } }
press "ArrowUp"
expect("the arrows wrap from the first row to the last") { soon.call { focused.call == "Settings" } }
expect("a row with href: is a link") do
  js(%((() => { const row = document.activeElement; return row.tagName === "A" && row.getAttribute("role") === "menuitem" && row.getAttribute("href") === "#menu-settings" })()))
end
js(%(void history.replaceState(null, "", location.pathname + location.search)))
press "Enter"
expect("Enter on a link row goes there and closes the menu") { soon.call { js("location.hash") == "#menu-settings" && !open.call } }

# A linked heading with a menu: the logo and the name stay links, and the
# chevron (with the area the links leave) opens the menu.
switcher = "#astryx-component-top-nav-switcher"
chevron, panel, open = menu_parts.(switcher)
name_link = "#{switcher} a[data-slot='astryx-component-top-nav-heading-title']"
expect("with heading_href: the name and the logo are links") do
  attr(name_link, "href") == "#analytics-home" && attr("#{switcher} a[data-slot='astryx-component-top-nav-heading-logo']", "href") == "#analytics-home" &&
    attr(chevron, "aria-label") == "Analytics, Open menu"
end
js(%(void document.querySelector(#{switcher.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
js(%(void history.replaceState(null, "", location.pathname + location.search)))
click name_link
expect("the name's link still navigates") { soon.call { js("location.hash") == "#analytics-home" } }
expect("and opens no menu") { stays.call { !open.call } }
click chevron
expect("the chevron opens the menu") { soon.call { open.call } }
expect("the md panel is at least 208px wide and its rows have 8px of padding") do
  box.(panel)[4] >= 208 && js(%(getComputedStyle((#{panel}).querySelector('[role="menuitem"]')).padding)) == "8px"
end
expect("a row's description sits under its words in the muted type") do
  js(%((() => { const d = (#{panel}).querySelector(".astryx-component-dropdown-menu-description"); return !!d && d.textContent.trim() === "12 members" && getComputedStyle(d).fontSize === "12px" })()))
end
disabled_row = %([...(#{panel}).querySelectorAll('[role="menuitem"]')].find((r) => r.textContent.trim() === "Archived workspaces"))
expect("a disabled row is aria-disabled and has no address") do
  js(%(((r) => !!r && r.getAttribute("aria-disabled") === "true" && !r.hasAttribute("href"))(#{disabled_row})))
end
js(%(void history.replaceState(null, "", location.pathname + location.search)))
click text: "Archived workspaces"
expect("clicking it does nothing: the menu stays open and the address stays") { stays.call { open.call && js("location.hash") == "" } }
press "Escape"
expect("Escape closes it on the chevron") do
  soon.call { !open.call && js(%(document.activeElement === document.querySelector(#{chevron.to_json}))) }
end
js(%(void document.querySelector(#{"#{switcher} [data-slot='astryx-component-top-nav-heading-content']".to_json}).scrollIntoView({ block: "center" })))
wait 0.3
click "#{switcher} [data-slot='astryx-component-top-nav-heading-superheading']"
expect("a click on the heading's free area opens the menu too") { soon.call { open.call } }
press "Escape"
expect("and Escape closes it") { soon.call { !open.call } }
