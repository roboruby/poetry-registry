# frozen_string_literal: true

# Relative timestamps are tab stops named by their words and the full date.
# Hovering one opens the hover card above it with the full time and a copy
# button, focus opens it too, and Escape closes it. Cards built from
# entries show their rows in their zones, and a copy button says it copied.
# An absolute timestamp with no entries has no card and no tab stop; a
# linked one makes its link the trigger; a live one moves with the clock.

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

trigger = ->(words) { %(Array.from(document.querySelectorAll('[data-slot="hover-card-trigger"]')).find((element) => element.textContent.trim() === #{words.to_json})) }
panel = ->(words) { %(document.getElementById(#{trigger.(words)}.id.replace(/-trigger$/, "-content"))) }
open = ->(words) { js(%((() => { const p = #{panel.(words)}; return !!p && !p.hidden && p.hasAttribute("data-open") })())) }
closed = ->(words) { js(%((() => { const p = #{panel.(words)}; return !!p && p.hidden })())) }
rows = ->(words) { js(%(Array.from(#{panel.(words)}.querySelectorAll("dt, dd")).map((cell) => cell.textContent.trim()))) }
center = lambda do |words|
  js(%(void #{trigger.(words)}.scrollIntoView({ block: "center" })))
  sleep 0.4
  js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(#{trigger.(words)}.getBoundingClientRect())))
end
point = lambda do |words|
  x, y = center.(words)
  @page.mouse.move(x:, y:)
end
away = -> { @page.mouse.move(x: 2, y: 2) }

expect("the relative list writes the original's words against now:") do
  js(%(Array.from(document.querySelectorAll("#astryx-component-timestamp-relative time")).map((time) => time.textContent))) ==
    [ "now", "2 minutes ago", "1 hour ago", "yesterday", "3 days ago", "3 months ago" ]
end
expect("a relative time is a tab stop named by its words and the full date, its zone spelled out") do
  js(%(((time) => time.tabIndex === 0 && time.getAttribute("aria-label"))(#{trigger.("1 hour ago")}))) ==
    "1 hour ago, March 1, 2026 at 2:00:00 PM Coordinated Universal Time"
end
expect("its datetime is the instant in ISO 8601") { js(%(#{trigger.("1 hour ago")}.getAttribute("datetime"))) == "2026-03-01T14:00:00.000Z" }
expect("the card starts closed") { closed.("1 hour ago") }

point.("1 hour ago")
expect("hovering a relative time opens its card after the delay") { soon.call { open.("1 hour ago") } }
expect("the card sits above the time") do
  js(%(#{panel.("1 hour ago")}.getBoundingClientRect().bottom <= #{trigger.("1 hour ago")}.getBoundingClientRect().top + 1))
end
expect("its one row is the full time in the app's zone, named by the zone out of sight") do
  rows.("1 hour ago") == [ "Coordinated Universal Time", "March 1, 2026 at 2:00:00 PM UTC" ]
end
expect("the row has a copy button named by its value") do
  js(%(#{panel.("1 hour ago")}.querySelector("[data-astryx-component-timestamp-copy]").getAttribute("aria-label"))) ==
    "Copy March 1, 2026 at 2:00:00 PM UTC"
end
expect("the copy button is the original's 28px ghost square") do
  js(%(((r) => [Math.round(r.width), Math.round(r.height)])(#{panel.("1 hour ago")}.querySelector("[data-astryx-component-timestamp-copy]").getBoundingClientRect()))) == [ 28, 28 ]
end
expect("the panel wears the hover card restyle: 12px of padding, no border") do
  js(%(((s) => s.paddingTop === "12px" && s.borderTopWidth === "0px" && s.boxShadow !== "none")(getComputedStyle(#{panel.("1 hour ago")}))))
end
away.call
expect("leaving closes it") { soon.call { closed.("1 hour ago") } }

js(%(void (document.activeElement && document.activeElement.blur())))
js(%(void #{trigger.("2 minutes ago")}.scrollIntoView({ block: "center" })))
sleep 0.4
js(%(void #{trigger.("2 minutes ago")}.focus()))
expect("keyboard focus opens the card") { soon.call { open.("2 minutes ago") } }
press "Escape"
expect("Escape closes it") { soon.call { closed.("2 minutes ago") } }
expect("and focus stays on the time") { js(%(document.activeElement === #{trigger.("2 minutes ago")})) }
js(%(void (document.activeElement && document.activeElement.blur())))

expect("an absolute time with no entries has no card and no tab stop") do
  js(%((() => { const time = Array.from(document.querySelectorAll("time")).find((element) => element.textContent === "Mar 25, 2026, 8:00 AM");
    return !!time && !time.hasAttribute("tabindex") && !time.closest('[data-slot="hover-card"]') })()))
end
expect("the formats read as the original's in the named zone") do
  js(%(Array.from(document.querySelectorAll("time")).map((time) => time.textContent))).then do |texts|
    [ "Feb 19, 2026", "February 19, 2026", "Thu, Feb 19, 2026", "Feb 19, 2026, 12:00 PM", "12:00 PM", "2026-02-19",
      "2026-02-19 12:00:00", "12:00:00", "1771520400", "Feb 19, 2026, 12:00 PM EST", "12:00 PM EST", "5m ago", "2h ago", "1d ago",
      "Jan 15, 2025, 4:30 AM", "Jun 1, 2024, 10:00 AM" ].all? { texts.include?(_1) }
  end
end

point.("9 days ago")
expect("entries give the card their rows, each in its zone") { soon.call { open.("9 days ago") } }
expect("Local follows timezone_id: and UTC is its own, both marked") do
  rows.("9 days ago") == [ "Local", "Feb 19, 2026, 12:00 PM EST", "UTC", "Feb 19, 2026, 5:00 PM UTC" ]
end
expect("a card with no copyable row has no copy column") do
  js(%(#{panel.("9 days ago")}.querySelectorAll("[data-astryx-component-timestamp-copy]").length)).zero?
end
away.call
expect("it closes") { soon.call { closed.("9 days ago") } }

copyable = %(document.querySelector("#astryx-component-timestamp-copyable time"))
js(%(void #{copyable}.scrollIntoView({ block: "center" })))
sleep 0.4
x, y = js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(#{copyable}.getBoundingClientRect())))
@page.mouse.move(x:, y:)
copy_panel = %(document.getElementById(#{copyable}.id.replace(/-trigger$/, "-content")))
expect("an absolute time with entries opens a card") { soon.call { js(%(!#{copy_panel}.hidden)) } }
expect("its rows: the reader's full time, then UTC and Unix seconds to copy") do
  js(%(Array.from(#{copy_panel}.querySelectorAll("dt, dd")).map((cell) => cell.textContent.trim()))) ==
    [ "Your time", "February 19, 2026 at 12:00:00 PM EST", "UTC", "2026-02-19 17:00:00", "Unix", "1771520400" ]
end
expect("the copy buttons line up in one column") do
  js(%(((buttons) => buttons.length === 2 && Math.abs(buttons[0].getBoundingClientRect().right - buttons[1].getBoundingClientRect().right) < 1)(#{copy_panel}.querySelectorAll("[data-astryx-component-timestamp-copy]"))))
end
unix = %(#{copy_panel}.querySelectorAll("[data-astryx-component-timestamp-copy]")[1])
bx, by = js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(#{unix}.getBoundingClientRect())))
@page.mouse.move(x: bx, y: by)
sleep 0.2
expect("the card stays open while the pointer is on it") { stays.call { js(%(!#{copy_panel}.hidden)) } }
@page.mouse.click(x: bx, y: by)
state = soon.call { js(%(#{unix}.dataset.copied)) }
note("the copy's state (true copied, false failed)", state)
expect("a copy button answers at once: a check and Copied, or the failure words") do
  case state
  when "true" then js(%(#{unix}.getAttribute("aria-label"))) == "Copied" && js(%(#{copy_panel}.querySelector('[role="status"]').textContent)) == "Copied"
  when "false" then js(%(#{unix}.getAttribute("aria-label"))) == "Failed to copy value to clipboard."
  else false
  end
end
expect("the glyph shown is the state's") do
  js(%(Array.from(#{unix}.querySelectorAll("[data-astryx-component-timestamp-glyph]")).filter((glyph) => getComputedStyle(glyph).display !== "none").map((glyph) => glyph.dataset.astryxComponentTimestampGlyph))) ==
    [ state == "true" ? "check" : "x" ]
end
expect("after 1.5s the button is back to Copy and its value") do
  soon.call { js(%(!#{unix}.hasAttribute("data-copied") && #{unix}.getAttribute("aria-label") === "Copy 1771520400")) }
end
away.call
expect("the copyable card closes") { soon.call { js(%(#{copy_panel}.hidden)) } }

link = %(document.querySelector('a[href="#comment-42"]'))
expect("a linked timestamp's link is the card's trigger and its tab stop") do
  js(%(((a) => !!a && a.dataset.slot === "hover-card-trigger" && !a.querySelector("time").hasAttribute("tabindex"))(#{link})))
end
expect("the link takes the surrounding colour") do
  js(%(getComputedStyle(#{link}).color === getComputedStyle(#{link}.closest("div.astryx-component-text")).color))
end
js(%(void #{link}.scrollIntoView({ block: "center" })))
sleep 0.4
js(%(void #{link}.focus()))
expect("focusing the link opens its card") { soon.call { js(%(!document.getElementById(#{link}.id.replace(/-trigger$/, "-content")).hidden)) } }
js(%(void #{link}.blur()))

js(%(void (() => { const copy = document.getElementById("astryx-component-timestamp-live").content.cloneNode(true);
  copy.querySelector("[data-community--astryx-component-timestamp-instant-value]").setAttribute("data-community--astryx-component-timestamp-instant-value", new Date(Date.now() - 42000).toISOString());
  document.getElementById("demo").append(copy); })()))
# The server wrote "30 seconds ago"; the instant now reads 42 seconds back.
live = %(document.querySelector("#astryx-component-timestamp-live-copy time"))
first = soon.call { (text = js(%(#{live}.textContent))) =~ /\A4\d seconds ago\z/ && text }
note("the live time after connect", first)
expect("a live time writes its words from the browser's clock on connect") { first }
expect("and moves on with the clock") { soon.call { js(%(#{live}.textContent)) != first } }
expect("its name follows its words") { js(%(#{live}.getAttribute("aria-label").startsWith(#{live}.textContent + ", "))) }

js(%(void #{live}.scrollIntoView({ block: "center" })))
sleep 0.4
js(%(void #{live}.focus()))
held = js(%(#{live}.textContent))
expect("while the time has focus its words hold still") { stays.call { js(%(#{live}.textContent)) == held } && stays.call { js(%(#{live}.textContent)) == held } }
js(%(void #{live}.blur()))
expect("and catch up when focus leaves") { soon.call { js(%(#{live}.textContent)) != held } }
