# frozen_string_literal: true

# The picker reads its value before any script runs: the server's rows put Dec 13 2026 9 00 AM
# on the band, and once connected the reels still show it. Every reel has one of Poetry's
# segments lying over it (a spinbutton in a group named Send at), and the field's native input
# holds the ISO value under its name. An arrow key on a focused segment changes it and its reel
# turns to the new entry; a typed number sets a segment; the minute steps by five, and a typed
# minute between two entries goes to the nearer one when it is left; the year's keys stop at
# the ends of its reel. With motion on, a drag on a reel turns it and it lands on a
# whole entry, reporting one change once it rests; the year dragged past its last entry
# stretches and comes back; a tap above the band turns that entry in; the wheel turns a reel;
# and a demo button sets the value and the reels turn to it, one after another.
root = '[data-slot="liquid-glass-date-reel"]'
input = %(#{root} input[name="send_at"])
segment = ->(type) { %(#{root} [data-slot="date-field-segment"][data-type="#{type}"]) }
reel = ->(type) { %(#{root} [data-slot="liquid-glass-date-reel-reel"][data-type="#{type}"]) }
forms = /\A\d{4}-\d{2}-\d{2}T\d{2}:\d{2}\z/

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# Where a reel stands, in entries, read from its drum: the row nearest the band, its entry's
# index less its offset (from its height on the drum).
position = lambda do |type|
  js(<<~JS)
    (() => {
      const column = document.querySelector(#{reel.call(type).to_json});
      const labels = [...column.querySelector('[data-slot="liquid-glass-date-reel-sizer"]').children].map((entry) => entry.textContent);
      let best = null;
      for (const row of column.querySelector('[data-slot="liquid-glass-date-reel-drum"]').children) {
        const m = /translate3d\\(0px, (-?[\\d.]+)px, 0px\\) scale\\(([\\d.]+)/.exec(row.style.transform);
        if (!m || !row.textContent) continue;
        if (!best || Number(m[2]) > best.scale) best = { y: Number(m[1]), scale: Number(m[2]), text: row.textContent };
      }
      const off = Math.asin(Math.max(-1, Math.min(1, best.y / (3.36 * 36)))) / (20 * Math.PI / 180);
      return labels.indexOf(best.text) - off;
    })()
  JS
end
# What the band shows on a reel: its sharp row at the band.
banded = lambda do |type|
  js(<<~JS)
    [...document.querySelector(#{reel.call(type).to_json}).querySelector('[data-slot="liquid-glass-date-reel-lens"]').children]
      .find((row) => /translate3d\\(0px, -?0(\\.0+)?px/.test(row.style.transform) || (!row.style.transform && row.dataset.liquidGlassDateReelRow === "0"))?.textContent
  JS
end
band = -> { %w[month day year hour minute dayPeriod].map { banded.call(_1) } }
centre = lambda do |type|
  js(%{(() => { const r = document.querySelector(#{reel.call(type).to_json}).getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()})
end
@page.execute(%(window.__changes = []; document.addEventListener("community--liquid-glass-date-reel:change", (event) => window.__changes.push(event.detail.value))))
changes = -> { js("window.__changes") }

# Read before any script: the server's markup puts the value's row of each reel on the band.
require "net/http"
require "nokogiri"
served = ::Nokogiri::HTML(Net::HTTP.get(URI(@page.current_url))).css('[data-slot="liquid-glass-date-reel-lens"]').map do |lens|
  lens.at_css('[data-liquid-glass-date-reel-row="0"]').text
end
expect("the server renders Dec 13 2026 9 00 AM on the band") { served == %w[Dec 13 2026 9 00 AM] }
expect("and once connected the reels show it still") { band.call == %w[Dec 13 2026 9 00 AM] }
expect("the field's input holds the ISO value under its name") { value(input) == "2026-12-13T09:00" }
expect("every reel has a segment of Poetry's field lying over it") do
  %w[month day year hour minute dayPeriod].all? do |type|
    js(%{(() => { const s = document.querySelector(#{segment.call(type).to_json}).getBoundingClientRect(); const r = document.querySelector(#{reel.call(type).to_json}).getBoundingClientRect(); return Math.abs(s.left - r.left) < 1 && Math.abs(s.width - r.width) < 1 && Math.abs(s.height - r.height) < 1; })()})
  end
end
expect("the segments are spinbuttons in a group named Send at") do
  js(%{document.querySelector('#{root} [role="group"]').getAttribute("aria-label")}) == "Send at" &&
    count(%(#{root} [role="group"] [role="spinbutton"])) == 6
end
expect("the reels are hidden from assistive technology") { attr(%(#{root} [data-slot="liquid-glass-date-reel-reels"]), "aria-hidden") == "true" }

# The keyboard, with motion reduced (the reels go to their entry at once).
focus segment.call("day")
press "ArrowUp"
expect("ArrowUp on the day makes it the 14th") { value(input) == "2026-12-14T09:00" }
expect("and the day's reel turns to 14") { within.call(2) { banded.call("day") == "14" } }
expect("focus stays on the day") { js("document.activeElement.dataset.type") == "day" }
focus segment.call("hour")
type "11"
expect("typing 11 in the hour sets it") { within.call(2) { value(input) == "2026-12-14T11:00" } }
expect("and the hour's reel turns to 11") { within.call(2) { banded.call("hour") == "11" } }
focus segment.call("minute")
press "ArrowUp"
expect("ArrowUp on the minute goes to the next entry, five minutes on") { value(input) == "2026-12-14T11:05" }
expect("and the minute's reel turns to 05") { within.call(2) { banded.call("minute") == "05" } }
type "13"
expect("a typed 13, between two entries, is taken to 15 once the minute is left") do
  within.call(2) { value(input) == "2026-12-14T11:15" && banded.call("minute") == "15" }
end
expect("focus stays where typing moved it, on AM/PM") { js("document.activeElement.dataset.type") == "dayPeriod" }
focus segment.call("minute")
2.times { press "ArrowDown" }
expect("ArrowDown twice goes back two entries, to 05") { value(input) == "2026-12-14T11:05" }
focus segment.call("year")
press "End"
last_year = js(%{[...document.querySelector(#{reel.call("year").to_json}).querySelector('[data-slot="liquid-glass-date-reel-sizer"]').children].at(-1).textContent})
expect("End takes the year to its reel's last year") { value(input) == "#{last_year}-12-14T11:05" }
press "ArrowUp"
expect("and ArrowUp stops there") { value(input) == "#{last_year}-12-14T11:05" }
expect("the year's reel shows it") { within.call(2) { banded.call("year") == last_year } }
expect("each change was reported") { changes.call.size >= 4 && changes.call.all? { _1.match?(forms) } }

# With motion on.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
@page.execute("window.__changes = []")
x, y = centre.call("month")
@page.mouse.move(x: x, y: y)
@page.mouse.down
6.times do |step|
  sleep 0.05
  @page.mouse.move(x: x, y: y - (14 * (step + 1)))
end
sleep 0.2
@page.mouse.up
expect("a drag of two rows on the month turns it to February") { within.call(4) { value(input) == "#{last_year}-02-14T11:05" } }
expect("its reel lands on a whole entry") { within.call(3) { (position.call("month") - 1).abs < 0.001 } }
expect("and the change was reported once, when it came to rest") { within.call(2) { changes.call == [ "#{last_year}-02-14T11:05" ] } }

x, y = centre.call("year")
@page.mouse.move(x: x, y: y)
@page.mouse.down
8.times do |step|
  sleep 0.04
  @page.mouse.move(x: x, y: y - (20 * (step + 1)))
end
stretched = position.call("year")
last = js(%{document.querySelector(#{reel.call("year").to_json}).querySelector('[data-slot="liquid-glass-date-reel-sizer"]').children.length - 1})
note "the year held 160 px past its last entry stands at", stretched.round(3)
expect("the year dragged past its last entry stretches beyond it, less than the drag") { stretched > last + 0.5 && stretched < last + 3 }
sleep 0.3
@page.mouse.up
expect("and comes back to its last entry") { within.call(3) { (position.call("year") - last).abs < 0.001 } }
expect("its value is still the last year") { value(input).start_with?(last_year) }

x, y = centre.call("hour")
@page.mouse.move(x: x, y: y - 41)
@page.mouse.down
@page.mouse.up
expect("a tap a row above the band turns the hour before in") { within.call(3) { value(input).end_with?("T10:05") } }
expect("and its reel lands on 10") { within.call(3) { banded.call("hour") == "10" && (position.call("hour") - 9).abs < 0.001 } }

x, y = centre.call("minute")
@page.mouse.move(x: x, y: y)
@page.command("Input.dispatchMouseEvent", type: "mouseWheel", x: x, y: y, deltaX: 0, deltaY: 120)
expect("a wheel of two rows turns the minute on by two entries") { within.call(3) { value(input).end_with?("T10:15") } }

@page.execute("window.__changes = []")
click text: "Monday, 9:00"
expect("Monday, 9:00 sets the value") { within.call(3) { value(input) == "2026-12-14T09:00" } }
expect("and the reels turn to it, one after another") do
  within.call(5) { band.call == %w[Dec 14 2026 9 00 AM] && (position.call("year") - 100).abs < 0.001 }
end
expect("reporting it") { changes.call.last == "2026-12-14T09:00" }
click text: "In an hour"
expect("In an hour turns them to 3 PM on the 12th") { within.call(5) { band.call == %w[Dec 12 2026 3 00 PM] } }

# A press focuses the segment without its ring; a key brings the ring back.
x, y = centre.call("day")
@page.mouse.move(x: x, y: y)
@page.mouse.down
@page.mouse.up
expect("a press focuses the day without a focus ring") do
  js("document.activeElement.dataset.type") == "day" &&
    js("getComputedStyle(document.activeElement).boxShadow") == "none"
end
press "ArrowDown"
expect("a key shows the ring") { js("getComputedStyle(document.activeElement).boxShadow") != "none" }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
