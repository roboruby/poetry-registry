# frozen_string_literal: true

# The selected row is the current page; a row with nested rows opens and
# shuts them with aria-expanded, and so does the chevron beside a link;
# the collapse button narrows the column to the 48px rail, hides the
# labels and shows each row's name in its tooltip on focus (only there);
# expanding brings the labels back. The rail's row with nested rows opens
# them in a flyout, and the heading opens its menu. A heading whose lines
# link keeps each link; beside a menu its free area opens the menu. A
# labelled collapse button keeps its name; one outside the nav commands
# it by its id and leaves the other navs alone. A resizable column's
# handle sizes it by key and drag, the width survives a reload, and the
# rail hides the handle and is its own width.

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

app = "#astryx-component-side-nav-app"
rail = "#astryx-component-side-nav-rail"
# The row (or the link beside a chevron) in a nav whose label is the text, as JavaScript.
row = lambda do |nav, label, tag = ""|
  rows = "#{nav} #{tag}.astryx-component-side-nav-row, #{nav} #{tag}.astryx-component-side-nav-primary"
  %([...document.querySelectorAll(#{rows.to_json})].find((e) => e.querySelector(".astryx-component-side-nav-label")?.textContent.trim() === #{label.to_json}))
end
group_of = ->(control) { %(document.getElementById((#{control}).getAttribute("aria-controls"))) }
width = ->(selector) { js(%(Math.round(document.querySelector(#{selector.to_json}).getBoundingClientRect().width))) }
# The tooltip bubble a trigger names while it is open, or null.
bubble = ->(trigger) { js(%(((t) => { const b = t && document.getElementById(t.getAttribute("aria-describedby")); return b && b.hasAttribute("data-open") ? b.textContent.trim() : null })(#{trigger}))) }

expect("the selected row is a link marked as the current page") do
  js(%((() => { const link = document.querySelector("#astryx-component-side-nav-showcase a[aria-current='page']"); return link && link.textContent.trim() })())) == "Dashboard"
end
expect("a hidden section header still names its group") do
  js(%((() => { const group = [...document.querySelectorAll("#astryx-component-side-nav-showcase [role='group']")].find((g) => document.getElementById(g.getAttribute("aria-labelledby"))?.textContent === "Support");
    return group && getComputedStyle(group.querySelector(".astryx-component-side-nav-section-header")).position })())) == "absolute"
end

settings = row.(app, "Settings", "button")
js(%(void (#{settings}).scrollIntoView({ block: "center" })))
expect("a row with nested rows starts open, its toggle aria-expanded") do
  js(%((#{settings}).getAttribute("aria-expanded"))) == "true" && js(%(#{group_of.(settings)}.dataset.state)) == "open"
end
js(%(void (#{settings}).click()))
expect("its toggle shuts the group: aria-expanded false, inert, no height") do
  soon.call do
    js(%((#{settings}).getAttribute("aria-expanded"))) == "false" &&
      js(%(((g) => g.inert && g.getAttribute("aria-hidden") === "true" && Math.round(g.getBoundingClientRect().height) === 0)(#{group_of.(settings)})))
  end
end
js(%(void (#{settings}).click()))
expect("and opens it again, its rows showing") do
  soon.call do
    js(%((#{settings}).getAttribute("aria-expanded"))) == "true" &&
      js(%(((g) => !g.inert && g.getBoundingClientRect().height > 90)(#{group_of.(settings)})))
  end
end

chevron = %(document.querySelector(#{"#{app} .astryx-component-side-nav-toggle".to_json}))
expect("a link with nested rows has a chevron beside it, shut") do
  js(%((#{chevron}).getAttribute("aria-expanded"))) == "false" && js(%((#{chevron}).getAttribute("aria-label"))) == "Expand Projects"
end
js(%(void (#{chevron}).click()))
expect("the chevron opens the group and renames itself") do
  soon.call { js(%((#{chevron}).getAttribute("aria-expanded"))) == "true" && js(%(#{group_of.(chevron)}.dataset.state)) == "open" }
end
expect("and is named for what it will do") { js(%((#{chevron}).getAttribute("aria-label"))) == "Collapse Projects" }

inbox = row.(app, "Inbox", "a")
js(%(void (#{inbox}).scrollIntoView({ block: "center" })))
wait 0.3
js(%(void (#{inbox}).focus()))
expect("while expanded, focusing a row shows no tooltip") { stays.call { bubble.(inbox).nil? } }
js(%(void document.activeElement.blur()))

toggle = "#{app} [data-astryx-component-side-nav-collapse-button]"
expect("the collapse button starts expanded, named for collapsing") do
  attr(toggle, "aria-expanded") == "true" && attr(toggle, "aria-label") == "Collapse sidebar"
end
click toggle
expect("it narrows the column to the 48px rail") { soon.call { width.(app) == 48 } }
expect("the rail hides the labels") do
  js(%((() => { const label = (#{inbox}).querySelector(".astryx-component-side-nav-label"); return Math.round(label.getBoundingClientRect().width) <= 1 })()))
end
expect("and the button says it expands now") { attr(toggle, "aria-expanded") == "false" && attr(toggle, "aria-label") == "Expand sidebar" }
expect("rows without an icon step aside") { js(%((#{row.(app, "General", "a")}).getClientRects().length)).zero? }
expect("the top content's wide button gives way to its icon twin") do
  js(%((() => { const shown = (c) => document.querySelector(#{app.to_json} + " ." + c).getClientRects().length > 0;
    return !shown("astryx-component-side-nav-when-expanded") && shown("astryx-component-side-nav-when-collapsed") })()))
end

js(%(void (#{inbox}).scrollIntoView({ block: "center" })))
wait 0.3
js(%(void (#{inbox}).focus()))
expect("a focused rail row shows its name in a tooltip") { soon.call { bubble.(inbox) == "Inbox" } }
js(%(void document.activeElement.blur()))
expect("which closes on blur") { soon.call { bubble.(inbox).nil? } }

click toggle
expect("expanding brings the column back to 260px") { soon.call { width.(app) == 260 } }
expect("and the labels back") do
  js(%((() => { const label = (#{inbox}).querySelector(".astryx-component-side-nav-label"); return label.getBoundingClientRect().width > 20 })()))
end

flyout = %(document.querySelector(#{"#{rail} .astryx-component-side-nav-flyout-trigger".to_json}))
js(%(void (#{flyout}).scrollIntoView({ block: "center" })))
expect("a rail row with nested rows is a button for its flyout") { js(%((#{flyout}).getAttribute("aria-haspopup"))) == "dialog" }
js(%(void (#{flyout}).click()))
expect("which opens them beside the rail under its name") do
  soon.call do
    js(%(((p) => p && !p.hidden && p.textContent.includes("General") && p.textContent.includes("Security"))(document.getElementById((#{flyout}).getAttribute("aria-controls")))))
  end
end
press "Escape"
expect("and Escape closes it") { soon.call { js(%(document.getElementById((#{flyout}).getAttribute("aria-controls")).hidden)) } }

heading = %(document.querySelector(#{"#{app} button.astryx-component-side-nav-heading".to_json}))
js(%(void (#{heading}).scrollIntoView({ block: "center" })))
js(%(void (#{heading}).click()))
expect("the heading opens its menu") do
  soon.call { js(%(((m) => m && !m.hidden && m.textContent.includes("Acme Corp"))(document.getElementById((#{heading}).getAttribute("aria-controls"))))) }
end
press "Escape"
expect("Escape closes the heading's menu") do
  soon.call { js(%(document.getElementById((#{heading}).getAttribute("aria-controls")).hidden)) }
end
js(%(void (#{heading}).click()))
menu_panel = %(document.getElementById((#{heading}).getAttribute("aria-controls")))
expect("menu_size: :lg makes the panel at least 248px wide and its rows 44px tall with 12px of padding") do
  soon.call do
    js(%(((p) => !p.hidden && p.getBoundingClientRect().width >= 248 && [...p.querySelectorAll('[role="menuitem"]')].every((r) =>
      Math.round(r.getBoundingClientRect().height) === 44 && getComputedStyle(r).padding === "12px"))(#{menu_panel})))
  end
end
press "Escape"
expect("Escape closes it again") { soon.call { js(%(#{menu_panel}.hidden)) } }
js(%(void (#{heading}).focus()))
press "Enter"
expect("Enter on the heading opens the menu on its first row") do
  soon.call { js(%(((p) => !p.hidden && document.activeElement && document.activeElement.textContent.trim() === "Personal Account")(#{menu_panel}))) }
end
press "ArrowUp"
expect("the arrows wrap from the first row to the last, as the original's") do
  soon.call { js(%(document.activeElement && document.activeElement.textContent.trim() === "Sign out")) }
end
press "Escape"

# A heading whose superheading and subheading link on their own: each
# line with an address is its own link, and the icon links to href:,
# named by the heading.
linked = "#astryx-component-side-nav-links"
line_href = lambda do |nav, words|
  js(%([...document.querySelectorAll(#{"#{nav} .astryx-component-side-nav-heading-text a[href]".to_json})].find((a) => a.textContent.trim() === #{words.to_json})?.getAttribute("href") ?? null))
end
expect("each linked line of the heading is its own link to its address") do
  line_href.(linked, "Acme Corp") == "#acme-corp" && line_href.(linked, "Analytics") == "#analytics-home" && line_href.(linked, "Production") == "#production"
end
icon_link = "#{linked} a.astryx-component-side-nav-heading-icon-link"
expect("and the icon is a link to href:, named by the heading") do
  attr(icon_link, "href") == "#analytics-home" && attr(icon_link, "aria-label") == "Analytics"
end
expect("the linked superheading and subheading are 10px and muted, the name 14px semibold") do
  js(%((() => { const lines = [...document.querySelectorAll(#{"#{linked} .astryx-component-side-nav-heading-text a[href]".to_json})];
    const size = (a) => { const s = getComputedStyle(a.querySelector(".astryx-component-text") || a); return s.fontSize + " " + s.fontWeight };
    return lines.map(size).join(", ") })())) == "10px 400, 14px 600, 10px 400"
end

# A labelled collapse button with its own icon keeps its name in both
# states, and still collapses.
labelled = "#{linked} [data-astryx-component-side-nav-collapse-button]"
expect("a collapse button with label: is named by it, and draws the block's icon, not the chevron") do
  attr(labelled, "aria-label") == "Toggle navigation" && attr(labelled, "aria-expanded") == "true" &&
    js(%((() => { const b = document.querySelector(#{labelled.to_json});
      return b.querySelectorAll('svg path[d="M9 3v18"]').length === 1 && !b.querySelector(".astryx-component-side-nav-collapse-chevron") })()))
end
js(%(void document.querySelector(#{labelled.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
click labelled
expect("it narrows its nav to the rail") { soon.call { width.(linked) == 48 } }
expect("and keeps its label while the nav is a rail") do
  soon.call { attr(labelled, "aria-label") == "Toggle navigation" && attr(labelled, "aria-expanded") == "false" }
end
expect("in the rail the heading shows its icon link alone") do
  js(%((() => { const h = document.querySelector(#{"#{linked} .astryx-component-side-nav-heading".to_json});
    const shown = [...h.querySelectorAll("a[href]")].filter((a) => a.getClientRects().length > 0);
    return shown.length === 1 && shown[0].classList.contains("astryx-component-side-nav-heading-icon-link") })()))
end
click labelled
expect("and widens it again, its label unchanged") do
  soon.call { width.(linked) == 260 && attr(labelled, "aria-label") == "Toggle navigation" && attr(labelled, "aria-expanded") == "true" }
end

# A heading with a menu and links: the name, the superheading and the
# icon stay links, and the chevron after the name opens the menu, its hit
# area covering what the links leave.
outside = "#astryx-component-side-nav-outside"
trigger = "#{outside} .astryx-component-side-nav-heading-trigger"
outside_panel = %(document.getElementById(document.querySelector(#{trigger.to_json}).getAttribute("aria-controls")))
outside_open = -> { js(%(((p) => !!p && !p.hidden && p.hasAttribute("data-open"))(#{outside_panel}))) }
expect("with a menu, the name, the superheading and the icon stay links") do
  attr("#{outside} a.astryx-component-side-nav-heading-title", "href") == "#product" && line_href.(outside, "Acme Corp") == "#acme-corp" &&
    attr("#{outside} a.astryx-component-side-nav-heading-icon-link", "href") == "#product"
end
expect("and the chevron after the name is the menu's button, named by the heading") do
  attr(trigger, "aria-label") == "Product Name, Open menu" && attr(trigger, "aria-haspopup") == "menu" && attr(trigger, "aria-expanded") == "false"
end
js(%(void document.querySelector(#{outside.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
# The link a click follows is recorded on the document and held back, so
# no visit for it can land while the steps go on.
js(%(void (() => { window.sideNavFollowed = [];
  document.addEventListener("click", (event) => { const link = event.target.closest(#{"#{outside} .astryx-component-side-nav-heading a[href]".to_json});
    if (!link) return; window.sideNavFollowed.push(link.getAttribute("href")); event.preventDefault(); }, true); })()))
click "#{outside} a.astryx-component-side-nav-heading-title"
expect("a click on the name follows its link") { soon.call { js("window.sideNavFollowed.slice()") == [ "#product" ] } }
expect("and opens no menu") { stays.call { !outside_open.call } }
click "#{outside} .astryx-component-side-nav-heading-text a[href='#acme-corp']"
expect("so does a click on the linked superheading") { soon.call { js("window.sideNavFollowed.slice()") == [ "#product", "#acme-corp" ] } }
expect("which opens no menu either") { stays.call { !outside_open.call } }
click "#{outside} .astryx-component-side-nav-heading-sub"
expect("a click on the heading's free area (the subheading's text) opens the menu") do
  soon.call { outside_open.call && js(%((#{outside_panel}).textContent)).include?("Personal Account") }
end
expect("under the whole heading at its start") do
  soon.call do
    js(%((() => { const h = document.querySelector(#{"#{outside} .astryx-component-side-nav-heading".to_json}).getBoundingClientRect();
      const p = (#{outside_panel}).getBoundingClientRect(); return Math.abs(p.left - h.left) <= 1 && p.top - h.bottom >= 0 && p.top - h.bottom <= 8 })()))
  end
end
expect("the chevron reads open while it is") { soon.call { attr(trigger, "aria-expanded") == "true" } }
press "Escape"
expect("Escape closes it and returns focus to the chevron") do
  soon.call { !outside_open.call && js(%(document.activeElement === document.querySelector(#{trigger.to_json}))) }
end

# A collapse button outside the nav commands it by its id: it narrows and
# widens that nav, flips its own aria-expanded, name and chevron, and
# leaves the other navs alone.
remote = "[commandfor='astryx-component-side-nav-outside']"
expect("the outside button names the nav it controls and starts expanded") do
  attr(remote, "aria-controls") == "astryx-component-side-nav-outside" && attr(remote, "aria-expanded") == "true" &&
    attr(remote, "aria-label") == "Collapse sidebar"
end
js(%(void document.querySelector(#{remote.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
click remote
expect("it narrows its nav to the rail") { soon.call { width.(outside) == 48 } }
expect("and says it expands now, its chevron turned") do
  soon.call do
    attr(remote, "aria-expanded") == "false" && attr(remote, "aria-label") == "Expand sidebar" &&
      js(%(getComputedStyle(document.querySelector(#{"#{remote} .astryx-component-side-nav-collapse-chevron".to_json})).rotate)) == "180deg"
  end
end
expect("the other navs stay as they were") { width.(app) == 260 && width.(linked) == 260 && width.(rail) == 48 }
click remote
expect("a second press widens it again and names the button for collapsing") do
  soon.call { width.(outside) == 260 && attr(remote, "aria-expanded") == "true" && attr(remote, "aria-label") == "Collapse sidebar" }
end

# An outside collapse button is shown beside a collapsible nav and hidden
# beside one that is not; in an app shell's phone form it is hidden too.
fixed_button = "[commandfor='astryx-component-side-nav-fixed']"
expect("the outside button beside a collapsible nav is shown") { visible?(remote) && js(%(!document.querySelector(#{remote.to_json}).hidden)) }
expect("the outside button of a nav that is not collapsible is hidden") do
  soon.call { js(%(document.querySelector(#{fixed_button.to_json}).hidden)) && !visible?(fixed_button) }
end
expect("and the nav itself shows no collapse button") { count("#astryx-component-side-nav-fixed [data-astryx-component-side-nav-collapse-button]").zero? }

# A resizable column: its handle over the end edge sizes it within its
# bounds by key and by drag, keeps the width across a reload, hides while
# the column is the rail (its own 48px), and brings the width back on
# expanding. Enter, a double-click and a drag released under 160px make
# the rail.
resizable = "#astryx-component-side-nav-resizable"
handle = "#{resizable}-handle"
save_key = "astryx-resizable:astryx-component-side-nav-resizable"
rail_toggle = "#{resizable} [data-astryx-component-side-nav-collapse-button]"
# Polls for up to fifteen seconds, through a reload.
later = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 15
  loop do
    held = begin
      check.call
    rescue StandardError
      false
    end
    return held if held || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.2
  end
end
handle_shown = -> { js(%((() => { const h = document.querySelector(#{handle.to_json}); return !!h && h.getClientRects().length > 0 })())) }
grip = -> { js(%(getComputedStyle(document.querySelector(#{"#{handle} [data-slot='astryx-component-resize-handle-pill']".to_json})).opacity)) }
saved = -> { js(%(JSON.parse(localStorage.getItem(#{save_key.to_json}) || "null"))) }
inline_width = -> { js(%(document.querySelector(#{resizable.to_json}).style.width)) }
# Presses the grab zone and moves it dx pixels; lifts after the pointer
# has stood still, so the lift carries no throw.
drag = lambda do |dx|
  js(<<~JS)
    void (() => {
      const zone = document.querySelector(#{"#{handle} [data-slot='astryx-component-resize-handle-zone']".to_json});
      const box = zone.getBoundingClientRect();
      const x = box.left + box.width / 2;
      window.sideNavDrag = { zone, x, y: box.top + box.height / 2, dx: #{dx} };
      const fire = (type, clientX) => zone.dispatchEvent(new PointerEvent(type, { bubbles: true, cancelable: true, composed: true,
        pointerId: 7, pointerType: "mouse", isPrimary: true, button: 0, buttons: 1, clientX, clientY: window.sideNavDrag.y }));
      fire("pointerdown", x);
      for (let step = 1; step <= 5; step++) fire("pointermove", x + (#{dx} * step) / 5);
    })()
  JS
  wait 0.15
  js(<<~JS)
    void (() => {
      const { zone, x, y, dx } = window.sideNavDrag;
      zone.dispatchEvent(new PointerEvent("pointerup", { bubbles: true, cancelable: true, composed: true,
        pointerId: 7, pointerType: "mouse", isPrimary: true, button: 0, buttons: 0, clientX: x + dx, clientY: y }));
    })()
  JS
end
expand = lambda do
  js(%(void document.querySelector(#{rail_toggle.to_json}).scrollIntoView({ block: "center" })))
  wait 0.3
  click rail_toggle
end

js(%(void localStorage.removeItem(#{save_key.to_json})))
js(%(void document.querySelector(#{resizable.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
expect("a resizable column starts at 260px, its handle a separator inside it naming it") do
  width.(resizable) == 260 && handle_shown.call && attr(handle, "role") == "separator" &&
    attr(handle, "aria-controls") == "astryx-component-side-nav-resizable" && attr(handle, "aria-label") == "Resize sidebar" &&
    js(%(document.querySelector(#{handle.to_json}).parentElement.id)) == "astryx-component-side-nav-resizable" &&
    [ attr(handle, "aria-valuenow"), attr(handle, "aria-valuemin"), attr(handle, "aria-valuemax") ] == %w[260 200 360]
end
expect("the handle lies over the column's end edge, 16px across, inside it") do
  js(%((() => { const n = document.querySelector(#{resizable.to_json}).getBoundingClientRect(); const h = document.querySelector(#{handle.to_json}).getBoundingClientRect();
    return Math.round(h.width) === 16 && Math.abs(h.right - n.right) < 1 && Math.abs(h.top - n.top) < 1 && Math.abs(h.bottom - n.bottom) < 1 })()))
end
expect("its grip is hidden at rest") { grip.call == "0" }
focus rail_toggle
press "Tab"
expect("Tab from the collapse button reaches the handle") { js(%(document.activeElement === document.querySelector(#{handle.to_json}))) }
expect("keyboard focus shows the grip, its ring drawn inside the column") do
  soon.call do
    js(%(((h) => h.matches(":focus-visible") && getComputedStyle(h).outlineOffset)(document.querySelector(#{handle.to_json})))) == "-2px" &&
      grip.call == "1"
  end
end
press "ArrowRight"
expect("ArrowRight widens it by 10px") { soon.call { width.(resizable) == 270 } }
press "End"
expect("End takes it to its 360px maximum") { soon.call { width.(resizable) == 360 && attr(handle, "aria-valuenow") == "360" } }
press "ArrowRight"
expect("and no further") { stays.call { width.(resizable) == 360 } }
press "Home"
expect("Home takes it to its 200px minimum") { soon.call { width.(resizable) == 200 } }
press "ArrowLeft"
expect("and no less") { stays.call { width.(resizable) == 200 } }
10.times { press "ArrowRight" }
expect("ten steps up make it 300px") { soon.call { width.(resizable) == 300 } }
expect("the width is saved under the nav's id") { soon.call { saved.call == { "size" => 300, "isCollapsed" => false } } }

js("void (window.sideNavBeforeReload = true)")
js("void location.reload()")
expect("after a reload the column comes back at 300px") do
  later.call { js("window.sideNavBeforeReload === undefined") && inline_width.call == "300px" && width.(resizable) == 300 }
end
expect("the other columns are as they were") { soon.call { width.(app) == 260 && width.(rail) == 48 } }

expand.call
expect("collapsing makes the 48px rail, over the 300px the handle wrote") do
  soon.call { width.(resizable) == 48 && inline_width.call == "300px" && !attr(resizable, "data-collapsed").nil? }
end
expect("and hides the handle") { soon.call { !handle_shown.call } }
expand.call
expect("expanding brings back the 300px and the handle") { soon.call { width.(resizable) == 300 && handle_shown.call } }

focus handle
press "Enter"
expect("Enter on the handle narrows the column to the rail") { soon.call { width.(resizable) == 48 && !handle_shown.call } }
expect("and focus moves to the collapse button, named for expanding") do
  soon.call { js(%(document.activeElement === document.querySelector(#{rail_toggle.to_json}))) && attr(rail_toggle, "aria-label") == "Expand sidebar" }
end
press "Enter"
expect("which widens it back to 300px") { soon.call { width.(resizable) == 300 && handle_shown.call } }

drag.call(40)
expect("a drag 40px out widens it to 340px") { soon.call { width.(resizable) == 340 && attr(handle, "aria-valuenow") == "340" } }
expect("and it stays expanded") { stays.call { attr(resizable, "data-collapsed").nil? } }
drag.call(-160)
expect("a drag released at 180px stops at the 200px minimum, no rail") do
  soon.call { width.(resizable) == 200 } && stays.call { attr(resizable, "data-collapsed").nil? }
end
js(%(void document.querySelector(#{handle.to_json}).focus()))
press "End"
expect("End again: 360px") { soon.call { width.(resizable) == 360 } }
drag.call(-220)
expect("a drag released under 160px makes the rail") { soon.call { width.(resizable) == 48 && !attr(resizable, "data-collapsed").nil? } }
expand.call
expect("which opens at the 360px the drag started from") { soon.call { width.(resizable) == 360 && saved.call == { "size" => 360, "isCollapsed" => false } } }
js(%(void document.querySelector(#{"#{handle} [data-slot='astryx-component-resize-handle-zone']".to_json}).dispatchEvent(new MouseEvent("dblclick", { bubbles: true, cancelable: true }))))
expect("a double-click on the handle makes the rail") { soon.call { width.(resizable) == 48 } }
expand.call
expect("and expanding brings the 360px back") { soon.call { width.(resizable) == 360 } }

js(%(void document.querySelector(#{handle.to_json}).focus()))
press "Home"
6.times { press "ArrowRight" }
expect("back at 260px") { soon.call { width.(resizable) == 260 } }
js(%(void localStorage.removeItem(#{save_key.to_json})))

# Phone form: the nav sits in a shell with breakpoint md while the query
# (width < 768px) matches; the query is answered by hand, so the check
# does not depend on the window's width.
js(<<~JS)
  void (() => {
    const panel = document.querySelector("#astryx-component-side-nav-outside").closest(".flex-col")
    panel.classList.add("astryx-component-app-shell")
    panel.dataset.breakpoint = "md"
    const listeners = new Set()
    const query = { matches: true, media: "(width < 768px)",
      addEventListener: (type, listener) => listeners.add(listener), removeEventListener: (type, listener) => listeners.delete(listener) }
    window.sideNavPhone = { query, listeners, set(matches) { query.matches = matches; for (const listener of [...listeners]) listener({ matches }) } }
    window.matchMedia = () => query
    const nav = document.querySelector("#astryx-component-side-nav-outside")
    const parent = nav.parentNode
    const next = nav.nextSibling
    nav.remove()
    parent.insertBefore(nav, next)
  })()
JS
expect("in the phone form the outside collapse button is hidden") do
  soon.call { js(%(document.querySelector(#{remote.to_json}).hidden)) && !visible?(remote) }
end
js("window.sideNavPhone.set(false)")
expect("and shown again when the query stops matching") do
  soon.call { js(%(!document.querySelector(#{remote.to_json}).hidden)) && visible?(remote) }
end
js("window.sideNavPhone.set(true)")
expect("and hidden when it matches again") { soon.call { js(%(document.querySelector(#{remote.to_json}).hidden)) } }
