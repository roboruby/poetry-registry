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

# The demo's links go to anchors on its own page: the browser follows
# them, where a Turbo visit would draw the whole page again mid-check.
js(%(void document.addEventListener("turbo:click", (event) => { if (new URL(event.detail.url).pathname === location.pathname) event.preventDefault(); }, true)))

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

# A menu a resting pointer opened on its way is closed before the next
# step, so its panel never lies over what the step aims at.
open_panels = %(document.querySelectorAll('[data-slot="dropdown-menu-content"][data-open], [data-slot="popover-content"][data-open]').length)
settle = lambda do
  3.times do
    break if js(open_panels).zero?

    press "Escape"
  end
  soon.call { js(open_panels).zero? }
end

# Every control once: each takes the click, and each link goes where it says.
# Each control is found and marked right before its click. The menus'
# buttons and their hidden rows are driven by the checks after these.
all_controls = %([...document.querySelectorAll('[data-slot="astryx-component-top-nav"] :is(a[href], button):not([aria-haspopup], [role="menu"] *, [role="dialog"] *)')])
controls = js(%(#{all_controls}.map((el, i) => [i, el.getAttribute("href"), el.getAttribute("aria-label") || el.textContent.trim()])))
note("controls", controls.size)
controls.each do |index, href, name|
  settle.call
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
  [ chevron, panel, -> { js(%(((p) => !!p && !p.hidden && p.hasAttribute("data-open"))(#{panel}))) } ]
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

# The bar's menus. The pointer is moved by hand where a check must read a
# menu at once: the hover helper rests 0.2s, which is a menu's whole hide
# delay, and the click helper rests 0.15s, a menu's whole show delay.
move = lambda do |selector|
  x, y = js(%((() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2] })()))
  @page.mouse.move(x: x, y: y)
end
press_on = lambda do |selector|
  x, y = js(%((() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2] })()))
  @page.mouse.click(x: x, y: y)
end
# Holds only if the block stays true for the whole of a short while.
holds_for = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.03
  end
  check.call
end
# A menu's trigger, by the place of its wrapper among the start region's
# own wrappers, so the selector holds whatever the page draws again.
trigger_in = ->(bar, nth = 1) { "#{bar} [data-slot='astryx-component-top-nav-start'] > div:nth-of-type(#{nth}) .astryx-component-top-nav-trigger" }
panel_for = ->(trigger) { %(document.getElementById(document.querySelector(#{trigger.to_json}).getAttribute("aria-controls"))) }
shown = ->(trigger) { js(%(((p) => !!p && !p.hidden && p.hasAttribute("data-open"))(#{panel_for.(trigger)}))) }
inside = ->(trigger) { js(%(((p) => !!p && p.contains(document.activeElement))(#{panel_for.(trigger)}))) }
on_trigger = ->(trigger) { js(%(document.activeElement === document.querySelector(#{trigger.to_json}))) }
to_center = lambda do |selector|
  js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" })))
  wait 0.3
end
row_title = -> { js(%((() => { const t = document.activeElement && document.activeElement.querySelector('[data-slot="astryx-component-top-nav-dropdown-title"]'); return t ? t.textContent.trim() : "" })())) }
link_text = -> { js(%((() => { const e = document.activeElement; return e ? e.textContent.replace(/\\s+/g, " ").trim() : "" })())) }
clear_hash = -> { js(%(void history.replaceState(null, "", location.pathname + location.search))) }
js(%(void (() => { window.topNavOpenChanges = [];
  document.addEventListener("community--astryx-component-top-nav:open-change", (event) => window.topNavOpenChanges.push(event.detail.open)); })()))

# A bar menu (TopNavMenu): a trigger in the item's look, its rows a tile,
# a title and a description.
tools = "#astryx-component-top-nav-tools"
tools_trigger = trigger_in.(tools)
tools_panel = panel_for.(tools_trigger)
away = "#{tools} [data-slot='astryx-component-top-nav-heading']"
settle.call
to_center.(tools)
move.(away)
wait 0.35
expect("the menu's trigger is a 32px button with a 14px chevron after its label, shut") do
  js(%((() => { const b = document.querySelector(#{tools_trigger.to_json}); const c = b.lastElementChild; const r = b.getBoundingClientRect(); const g = c.getBoundingClientRect();
    return b.tagName === "BUTTON" && b.type === "button" && b.getAttribute("aria-haspopup") === "menu" && b.getAttribute("aria-expanded") === "false" &&
      c.tagName.toLowerCase() === "svg" && Math.round(r.height) === 32 && Math.round(g.width) === 14 && b.textContent.trim() === "Tools" })()))
end
move.(tools_trigger)
expect("the pointer coming onto it opens nothing at once") { holds_for.(0.07) { !shown.(tools_trigger) } }
expect("it opens after its delay, with focus left where it was") { soon.call { shown.(tools_trigger) } && !inside.(tools_trigger) }
expect("the panel is a menu named by the trigger, 4px under it at its start, at least 280px wide") do
  trigger_box = box.(%(document.querySelector(#{tools_trigger.to_json})))
  panel_box = box.(tools_panel)
  js(%(((p) => p.getAttribute("role") === "menu" && p.getAttribute("aria-labelledby") === document.querySelector(#{tools_trigger.to_json}).id)(#{tools_panel}))) &&
    (panel_box[1] - trigger_box[3]).between?(3, 5) && (panel_box[0] - trigger_box[0]).abs <= 1 && panel_box[4] >= 280
end
expect("its rows are links 68px tall: a 40px tile, a 14px semibold title over a 12px description") do
  rows = js(%([...(#{tools_panel}).querySelectorAll('[role="menuitem"]')].map((r) => { const tile = r.querySelector('[data-slot="astryx-component-top-nav-dropdown-tile"]').getBoundingClientRect();
    const t = getComputedStyle(r.querySelector('[data-slot="astryx-component-top-nav-dropdown-title"]')); const d = getComputedStyle(r.querySelector('[data-slot="astryx-component-top-nav-dropdown-description"]'));
    return [r.tagName, Math.round(r.getBoundingClientRect().height), Math.round(tile.width), Math.round(tile.height), t.fontSize, t.fontWeight, d.fontSize, d.color !== t.color] })))
  note("rows", rows)
  rows.size == 3 && rows.all? { |tag, height, width, tall, title, weight, words, muted| tag == "A" && height == 68 && width == 40 && tall == 40 && title == "14px" && weight == "600" && words == "12px" && muted }
end
expect("while open the trigger reads in the foreground on the 5% tint, its chevron turned up") do
  js(%((() => { const b = document.querySelector(#{tools_trigger.to_json}); const s = getComputedStyle(b);
    return b.getAttribute("aria-expanded") === "true" && s.backgroundColor !== "rgba(0, 0, 0, 0)" && getComputedStyle(b.lastElementChild).rotate === "180deg" })()))
end
move.(away)
expect("the pointer leaving keeps it open for its delay") { holds_for.(0.1) { shown.(tools_trigger) } }
expect("then it closes") { soon.call { !shown.(tools_trigger) } }
wait 0.35
move.(tools_trigger)
soon.call { shown.(tools_trigger) }
press_on.(tools_trigger)
expect("a click within half a second of the hover's opening keeps it open") { holds_for.(0.6) { shown.(tools_trigger) } }
wait 0.2
press_on.(tools_trigger)
expect("a later click closes it") { soon.call { !shown.(tools_trigger) } }
move.(away)
wait 0.35
click tools_trigger
expect("a click opens it") { soon.call { shown.(tools_trigger) } }
press "Escape"
expect("Escape closes it and returns focus to the trigger") { soon.call { !shown.(tools_trigger) && on_trigger.(tools_trigger) } }
move.(away)
wait 0.35
focus tools_trigger
press "Enter"
expect("Enter on the trigger opens it with focus on the first row") { soon.call { shown.(tools_trigger) && row_title.call == "Analytics" } }
press "ArrowDown"
expect("ArrowDown moves to the next row") { soon.call { row_title.call == "Team Members" } }
press "ArrowDown"
press "ArrowDown"
expect("and wraps from the last row to the first") { soon.call { row_title.call == "Analytics" } }
press "ArrowUp"
expect("ArrowUp wraps from the first row to the last") { soon.call { row_title.call == "Settings" } }
press "t"
expect("a typed first letter moves to the row it begins") { soon.call { row_title.call == "Team Members" } }
press "Home"
expect("Home goes to the first row") { soon.call { row_title.call == "Analytics" } }
press "End"
expect("End goes to the last row") { soon.call { row_title.call == "Settings" } }
press "Escape"
expect("Escape closes it and returns focus to the trigger, from a row") { soon.call { !shown.(tools_trigger) && on_trigger.(tools_trigger) } }
press "ArrowDown"
expect("ArrowDown on the trigger opens it on its first row") { soon.call { shown.(tools_trigger) && row_title.call == "Analytics" } }
clear_hash.call
press "Enter"
expect("a keyboard pick follows the row's link, closes it and returns focus to the trigger") do
  soon.call { js("location.hash") == "#analytics" && !shown.(tools_trigger) && on_trigger.(tools_trigger) }
end
# Any link followed on the page makes Turbo keep a snapshot, before which
# Poetry closes every open layer: this row's link is held back, so what
# holds the menu open is the pick's own rule.
js(%(void (() => { window.topNavPicks = []; document.addEventListener("poetry:menu:select", (event) => { if (event.target.matches('[role="menuitem"]')) window.topNavPicks.push(event.target.textContent.trim().slice(0, 12)); }, true);
  document.addEventListener("click", (event) => { if (event.target.closest('a[href="#team"][role="menuitem"]')) event.preventDefault(); }, true); })()))
click tools_trigger
soon.call { shown.(tools_trigger) }
click text: "Team Members"
expect("a mouse pick is taken and leaves the menu open") { soon.call { js("window.topNavPicks.slice()") == [ "Team Members" ] } && holds_for.(0.4) { shown.(tools_trigger) } }
press "Escape"
soon.call { !shown.(tools_trigger) }
resources = trigger_in.("#astryx-component-top-nav-dropdowns", 2)
expect("rows given no icon or description keep the empty tile and the title alone") do
  js(%(((p) => [...p.querySelectorAll('[role="menuitem"]')].every((r) => { const tile = r.querySelector('[data-slot="astryx-component-top-nav-dropdown-tile"]');
    return !!tile && !tile.querySelector("svg") && !r.querySelector('[data-slot="astryx-component-top-nav-dropdown-description"]') }))(#{panel_for.(resources)})))
end

# A mega menu (TopNavMegaMenu): a group of links under the whole bar.
mega = "#astryx-component-top-nav-mega"
mega_trigger = trigger_in.(mega)
mega_panel = panel_for.(mega_trigger)
mega_away = "#{mega} [data-slot='astryx-component-top-nav-heading']"
settle.call
to_center.(mega)
move.(mega_away)
wait 0.35
js(%(void (window.topNavOpenChanges = [])))
move.(mega_trigger)
expect("the pointer resting on the mega menu's trigger opens it after its delay, focus left where it was") do
  holds_for.(0.07) { !shown.(mega_trigger) } && soon.call { shown.(mega_trigger) } && !inside.(mega_trigger)
end
expect("its panel holds a role=group named by the label") do
  js(%(((p) => { const g = p.querySelector('[role="group"]'); return !!g && g.getAttribute("aria-label") === "Products" })(#{mega_panel})))
end
expect("flush under the whole bar at its start, at most 960px wide and inside the window") do
  bar_box = box.(%(document.querySelector(#{mega.to_json})))
  panel_box = box.(mega_panel)
  note("bar and panel", [ bar_box, panel_box, js("window.innerWidth") ])
  (panel_box[0] - bar_box[0]).abs <= 1 && (panel_box[1] - bar_box[3]).abs <= 1 && panel_box[4] <= 960 && panel_box[2] <= js("window.innerWidth") - 15
end
expect("four items in two columns 8px apart, each a link with a 40px tile and a 20px icon") do
  items = js(%([...(#{mega_panel}).querySelectorAll('[data-slot="astryx-component-top-nav-mega-item"]')].map((i) => { const r = i.getBoundingClientRect();
    const t = i.querySelector('[data-slot="astryx-component-top-nav-mega-tile"]').getBoundingClientRect(); const g = i.querySelector("svg").getBoundingClientRect();
    return [i.tagName, Math.round(r.left), Math.round(r.top), Math.round(r.right), Math.round(t.width), Math.round(g.width)] })))
  note("items", items)
  items.size == 4 && items.all? { |tag, *_, tile, icon| tag == "A" && tile == 40 && icon == 20 } &&
    items[0][2] == items[1][2] && (items[1][1] - items[0][3]) == 8 && items[2][2] > items[0][2]
end
expect("a muted featured column at the end: What's New, its words and its link with an arrow") do
  js(%(((p) => { const f = p.querySelector('[data-slot="astryx-component-top-nav-mega-featured"]'); const link = f && f.querySelector("a");
    return !!f && getComputedStyle(f).backgroundColor !== getComputedStyle(p).backgroundColor &&
      f.querySelector('[data-slot="astryx-component-top-nav-featured-title"]').textContent === "What's New" &&
      link.getAttribute("href") === "#changelog" && link.textContent.replace(/\\s+/g, " ").trim() === "Read the changelog →" })(#{mega_panel})))
end
move.(mega_away)
expect("the pointer leaving keeps the panel for its delay") { holds_for.(0.1) { shown.(mega_trigger) } }
expect("then it closes") { soon.call { !shown.(mega_trigger) } }
expect("each opening and closing dispatches open-change") { soon.call { js("window.topNavOpenChanges.slice()") == [ true, false ] } }
wait 0.35
click mega_trigger
expect("a click opens it with focus on its first link") { soon.call { shown.(mega_trigger) && link_text.call.start_with?("Deploy") } }
press "ArrowDown"
expect("ArrowDown moves to the next link") { soon.call { link_text.call.start_with?("Documentation") } }
press "Home"
press "ArrowUp"
expect("ArrowUp wraps from the first link to the last, the card's") { soon.call { link_text.call == "Read the changelog →" } }
press "Home"
expect("Home goes to the first link") { soon.call { link_text.call.start_with?("Deploy") } }
press "Escape"
expect("Escape closes it and returns focus to the trigger") { soon.call { !shown.(mega_trigger) && on_trigger.(mega_trigger) } }
press "Enter"
expect("Enter on the trigger opens it with focus on its first link") { soon.call { shown.(mega_trigger) && link_text.call.start_with?("Deploy") } }
clear_hash.call
press "Enter"
expect("a keyboard pick follows the link, closes the panel and returns focus to the trigger") do
  soon.call { js("location.hash") == "#deploy" && !shown.(mega_trigger) && on_trigger.(mega_trigger) }
end

# The heading's menu opens as soon as the pointer comes onto the heading.
menu_bar = "#astryx-component-top-nav-menu"
chevron, panel, open = menu_parts.(menu_bar)
settle.call
to_center.(menu_bar)
move.("#{menu_bar} [data-slot='astryx-component-top-nav-end'] button")
wait 0.35
move.("#{menu_bar} [data-slot='astryx-component-top-nav-heading-title']")
expect("the pointer coming onto the heading opens its menu at once") { soon.call { open.call } }
expect("with focus left where it was") { !js(%(((p) => p.contains(document.activeElement))(#{panel}))) }
move.("#{menu_bar} [data-slot='astryx-component-top-nav-end'] button")
expect("the pointer leaving keeps it for its delay") { holds_for.(0.1) { open.call } }
expect("then it closes") { soon.call { !open.call } }

# The heading's end content, and an item whose own content shows.
ends = "#astryx-component-top-nav-end-content"
expect("end_content: sits at the heading row's trailing edge, after its text") do
  js(%((() => { const e = document.querySelector(#{"#{ends} [data-slot='astryx-component-top-nav-heading-end']".to_json}); const t = document.querySelector(#{"#{ends} [data-slot='astryx-component-top-nav-heading-text']".to_json});
    return !!e && e.textContent.trim() === "Beta" && e.getBoundingClientRect().left >= t.getBoundingClientRect().right && e.parentElement === t.parentElement })()))
end
expect("an item's body: shows in place of its label and names it") do
  text("#astryx-component-top-nav-inbox") == "Inbox 3" && attr("#astryx-component-top-nav-inbox", "aria-label").nil?
end
