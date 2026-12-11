# frozen_string_literal: true

# The selected row is the current page; a row with nested rows opens and
# shuts them with aria-expanded, and so does the chevron beside a link;
# the collapse button narrows the column to the 48px rail, hides the
# labels and shows each row's name in its tooltip on focus (only there);
# expanding brings the labels back. The rail's row with nested rows opens
# them in a flyout, and the heading opens its menu.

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
