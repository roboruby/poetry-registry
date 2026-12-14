# frozen_string_literal: true

# The roadmap, driven the way a person would: it opens with today in view;
# a press that travels 3px moves nothing and selects the card; a drag of a
# month moves the card a month (its left edge, its dates and the event
# follow); the end handle stretches a 15-day feature to about a month and
# its sidebar duration says so; the arrow keys move a focused card a day
# and Shift with an arrow its end; a right click opens the card's menu
# (Copy link, Remove from roadmap) and a marker's (Remove marker); a
# sidebar item scrolls the timeline to its feature; the add button shows in
# an empty column and the marker trigger over the header, each with its
# date. The read-only board moves nothing, and stacks a lane's overlapping
# stays on two lines. Every state that follows an event is polled.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

root = '#kibo-ui-gantt-roadmap [data-slot="kibo-ui-gantt"]'
lanes = '#kibo-ui-gantt-lanes [data-slot="kibo-ui-gantt"]'
bar = ->(id, board = root) { %(#{board} [data-slot="kibo-ui-gantt-feature"][data-kibo-ui-gantt-id="#{id}"]) }
item = ->(id, board = root) { %(#{board} [data-slot="kibo-ui-gantt-sidebar-item"][data-kibo-ui-gantt-id="#{id}"]) }
duration = ->(id, board = root) { text(%(#{item.call(id, board)} [data-slot="kibo-ui-gantt-sidebar-item-duration"])) }
dates = ->(id, board = root) { [ attr(bar.call(id, board), "data-kibo-ui-gantt-start"), attr(bar.call(id, board), "data-kibo-ui-gantt-end") ] }
left = ->(id, board = root) { js(%(parseFloat(document.querySelector(#{bar.call(id, board).to_json}).style.left))) }
width = ->(id, board = root) { js(%(parseFloat(document.querySelector(#{bar.call(id, board).to_json}).style.width))) }
events = -> { js("window.kiboUiGanttEvents") }
days = ->(from, to) { (Date.parse(to) - Date.parse(from)).to_i }

# Brings an element to the middle of the board's view, then answers a
# point inside it: x px from its shown left edge (right of the sticky
# sidebar), or the middle of what shows, at its middle.
point = lambda do |selector, x = nil|
  js(%((() => { document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center", inline: "nearest" }); return true; })()))
  sleep 0.2
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const board = element.closest('[data-slot="kibo-ui-gantt"]').getBoundingClientRect();
      const box = element.getBoundingClientRect();
      const from = Math.max(box.left, board.left + 301);
      const to = Math.min(box.right, board.right - 1);
      return [#{x ? "from + #{x}" : "(from + to) / 2"}, box.top + box.height / 2];
    })()
  JS
end
# Presses at a point, moves the pointer by the steps, and lets go.
drag = lambda do |(x, y), steps|
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  steps.each do |step|
    @page.mouse.move(x: x + step, y: y)
    sleep 0.03
  end
  @page.mouse.up
end
# A right click at a point.
right_click = lambda do |(x, y)|
  @page.mouse.move(x: x, y: y)
  @page.mouse.down(button: :right)
  @page.mouse.up(button: :right)
end
open_menu = '[data-slot="context-menu-content"][data-open]'

js(<<~JS)
  (() => {
    window.kiboUiGanttEvents = [];
    for (const name of ["move", "select", "copy-link", "remove", "add", "create-marker", "remove-marker"]) {
      document.addEventListener(`community--kibo-ui-gantt:${name}`, (event) => window.kiboUiGanttEvents.push([name, event.detail]));
    }
    return true;
  })()
JS

expect("the board is a named region the keyboard reaches") do
  attr(root, "role") == "region" && attr(root, "aria-label") == "Roadmap" && attr(root, "tabindex") == "0"
end
expect("it opens with the today line in the timeline's view, beside the sidebar") do
  soon.call do
    js(<<~JS)
      (() => {
        const board = document.querySelector(#{root.to_json}).getBoundingClientRect();
        const today = document.querySelector('#{root} [data-slot="kibo-ui-gantt-today"]').getBoundingClientRect();
        return today.left > board.left + 300 && today.left < board.right;
      })()
    JS
  end
end
expect("the header names 2026 and its months") do
  js(%(Array.from(document.querySelectorAll('#{root} [data-slot="kibo-ui-gantt-header-title"]')).map((each) => each.textContent))) == %w[2025 2026 2027] &&
    js(%(document.querySelectorAll('#{root} [data-slot="kibo-ui-gantt-header-cell"]')[23].textContent.trim())) == "Dec"
end
expect("the sidebar reads Rails' words for each feature's span (Nov 18 to Aug 2 is 9 months, 15 days is 15 days)") do
  duration.call("feature-1") == "9 months" && duration.call("feature-8") == "15 days"
end

# A press that travels 3px is a click, not a drag.
start = point.call("#{bar.call("feature-2")} [data-slot=\"kibo-ui-gantt-feature-button\"]", 20)
before = left.call("feature-2")
drag.call(start, [ 1, 2, 3 ])
expect("a 3px press moves nothing: the card keeps its place and its dates") do
  left.call("feature-2") == before && dates.call("feature-2") == %w[2026-12-02 2027-03-01]
end
expect("and it is a click: :select says feature-2, no :move") do
  soon.call { events.call == [ [ "select", { "id" => "feature-2" } ] ] }
end

# A drag of 150px (a month's column) moves the card about a month.
start = point.call("#{bar.call("feature-2")} [data-slot=\"kibo-ui-gantt-feature-button\"]", 20)
drag.call(start, [ 10, 40, 80, 120, 150 ])
moved = dates.call("feature-2")
note("dragged a month", moved)
expect("dragged 150px, both dates move by the same month's worth of days") do
  shift = days.call("2026-12-02", moved[0])
  shift.between?(29, 32) && days.call("2027-03-01", moved[1]) == shift
end
expect("its left edge follows, about 150px on") { (left.call("feature-2") - before).between?(140, 160) }
expect(":move carries the id and both new dates, and no click selected it again") do
  soon.call { events.call[1..] == [ [ "move", { "id" => "feature-2", "startAt" => moved[0], "endAt" => moved[1] } ] ] }
end

# The end handle stretches a 15-day feature by half a month's column.
wide = width.call("feature-8")
start = point.call(%(#{bar.call("feature-8")} [data-edge="end"]))
drag.call(start, [ 10, 30, 50, 75 ])
stretched = dates.call("feature-8")
note("stretched", stretched)
expect("the end moves about 15 days on, the start stays") do
  stretched[0] == "2026-12-08" && days.call("2026-12-23", stretched[1]).between?(14, 17)
end
expect("the card widens about 75px") { (width.call("feature-8") - wide).between?(68, 82) }
expect("the sidebar's duration reads about 1 month") { soon.call { duration.call("feature-8") == "about 1 month" } }
expect("the end handle's date follows") do
  text(%(#{bar.call("feature-8")} [data-edge="end"] [data-slot="kibo-ui-gantt-feature-handle-date"])) ==
    Date.parse(stretched[1]).strftime("%b %d, %Y")
end
expect(":move says so") { soon.call { events.call.last == [ "move", { "id" => "feature-8", "startAt" => stretched[0], "endAt" => stretched[1] } ] } }

# The keyboard: arrows move a day, Shift with an arrow moves the end.
count_before = events.call.length
button = "#{bar.call("feature-2")} [data-slot=\"kibo-ui-gantt-feature-button\"]"
point.call(button)
focus button
press "ArrowRight"
after_arrow = dates.call("feature-2")
expect("ArrowRight moves the focused card a day") do
  days.call(moved[0], after_arrow[0]) == 1 && days.call(moved[1], after_arrow[1]) == 1
end
expect("one :move when the key comes up") do
  soon.call { events.call[count_before..] == [ [ "move", { "id" => "feature-2", "startAt" => after_arrow[0], "endAt" => after_arrow[1] } ] ] }
end
@page.keyboard.hold(:shift) { @page.keyboard.type(:left) }
after_shift = dates.call("feature-2")
expect("Shift+ArrowLeft brings its end a day in, its start stays") do
  after_shift[0] == after_arrow[0] && days.call(after_arrow[1], after_shift[1]) == -1
end
expect("the card's button names its dates for a screen reader") do
  text(%(#{button} [data-kibo-ui-gantt-dates])).include?(Date.parse(after_shift[1]).strftime("%b %d, %Y"))
end

# The card's menu.
right_click.call(point.call("#{bar.call("feature-1")} [data-slot=\"kibo-ui-gantt-feature-button\"]", 20))
expect("a right click opens the card's menu: View feature, Copy link, Remove from roadmap") do
  soon.call { js(%((() => { const menu = document.querySelector('#{open_menu}'); return menu ? Array.from(menu.querySelectorAll('[role="menuitem"]')).map((each) => each.textContent.trim()) : null; })())) == [ "View feature", "Copy link", "Remove from roadmap" ] }
end
click text: "Copy link"
expect(":copy-link says feature-1") { soon.call { events.call.last == [ "copy-link", { "id" => "feature-1" } ] } }
right_click.call(point.call("#{bar.call("feature-1")} [data-slot=\"kibo-ui-gantt-feature-button\"]", 20))
soon.call { visible?(open_menu) }
click text: "Remove from roadmap"
expect("Remove hides the card and its sidebar item, and says :remove") do
  soon.call do
    !visible?(bar.call("feature-1")) && !visible?(item.call("feature-1")) && events.call.last == [ "remove", { "id" => "feature-1" } ]
  end
end
expect("focus is not left on a hidden card") { soon.call { js(%(document.activeElement.closest("[hidden]") === null)) } }

# A marker's menu: right click where its own label is on top.
label_point = js(<<~JS)
  (() => {
    const label = document.querySelector('#{root} [data-slot="kibo-ui-gantt-marker"][data-kibo-ui-gantt-id="marker-5"] [data-slot="context-menu-trigger"]');
    label.scrollIntoView({ block: "nearest", inline: "center" });
    const box = label.getBoundingClientRect();
    for (let x = box.left + 2; x < box.right; x += 4) {
      if (label.contains(document.elementFromPoint(x, box.top + 8))) return [x, box.top + 8];
    }
    return null;
  })()
JS
note("marker label point", label_point)
right_click.call(label_point)
expect("a right click on a marker opens Remove marker") do
  soon.call { js(%((() => { const menu = document.querySelector('#{open_menu}'); return menu ? menu.textContent.trim() : null; })())) == "Remove marker" }
end
click text: "Remove marker"
expect(":remove-marker says marker-5") { soon.call { events.call.last == [ "remove-marker", { "id" => "marker-5" } ] } }

# A sidebar item scrolls the timeline to its feature's start.
click item.call("feature-3")
expect("Extend virtual smart contracts' item scrolls the timeline to July 21 and says :select") do
  soon.call do
    expected = js(%(Math.round(18 * 150 + 21 * 150 / 31)))
    js(%(document.querySelector(#{root.to_json}).scrollLeft)) == expected && events.call.last == [ "select", { "id" => "feature-3" } ]
  end
end

# The add button over an empty column (the first group's heading row).
js(%((() => { document.querySelector(#{root.to_json}).scrollTop = 0; return true; })()))
sleep 0.1
gap = js(%((() => { const board = document.querySelector(#{root.to_json}).getBoundingClientRect(); const box = document.querySelector('#{root} [data-slot="kibo-ui-gantt-group"]').getBoundingClientRect(); return [board.left + 380, box.top + 18]; })()))
@page.mouse.move(x: gap[0] - 4, y: gap[1])
@page.mouse.move(x: gap[0], y: gap[1])
expect("hovering an empty column shows the add button there") { soon.call { visible?("#{root} [data-slot=\"kibo-ui-gantt-adder\"]") } }
adder_date = attr("#{root} [data-slot=\"kibo-ui-gantt-adder\"]", "data-kibo-ui-gantt-date")
@page.mouse.click(x: gap[0], y: gap[1])
expect(":add carries the day under the pointer") { soon.call { events.call.last == [ "add", { "date" => adder_date } ] && adder_date.match?(/\A2026-0[78]-\d\d\z/) } }

# The marker trigger over the header follows the pointer's day.
head = js(%((() => { const board = document.querySelector(#{root.to_json}).getBoundingClientRect(); return [board.left + 420, board.top + 32]; })()))
@page.mouse.move(x: head[0] - 6, y: head[1])
@page.mouse.move(x: head[0], y: head[1])
expect("the trigger shows under the pointer with its day") do
  soon.call { js(%(getComputedStyle(document.querySelector('#{root} [data-slot="kibo-ui-gantt-creator"]')).opacity)) == "1" }
end
creator_date = attr("#{root} [data-slot=\"kibo-ui-gantt-creator\"]", "data-kibo-ui-gantt-date")
expect("its pill reads that day") do
  text("#{root} [data-slot=\"kibo-ui-gantt-creator-date\"]") == Date.parse(creator_date).strftime("%b %d, %Y")
end
click "#{root} [data-slot=\"kibo-ui-gantt-creator\"] button"
expect(":create-marker carries it") { soon.call { events.call.last == [ "create-marker", { "date" => creator_date } ] } }
focus "#{root} [data-slot=\"kibo-ui-gantt-creator\"] button"
press "ArrowRight"
expect("ArrowRight on the focused trigger moves its day on") do
  soon.call { days.call(creator_date, attr("#{root} [data-slot=\"kibo-ui-gantt-creator\"]", "data-kibo-ui-gantt-date")) == 1 }
end

# The read-only board.
expect("the read-only board has no handles, no menus, no add button and no trigger") do
  count("#{lanes} [data-slot=\"kibo-ui-gantt-feature-handle\"]").zero? && count("#{lanes} [data-slot=\"context-menu\"]").zero? &&
    count("#{lanes} [data-slot=\"kibo-ui-gantt-adder\"]").zero? && count("#{lanes} [data-slot=\"kibo-ui-gantt-creator\"]").zero?
end
expect("Room 101's overlapping stays take two lines, its sidebar item as tall as its row") do
  js(<<~JS)
    (() => {
      const row = document.querySelector('#{lanes} [data-slot="kibo-ui-gantt-row"]').getBoundingClientRect().height;
      const side = document.querySelector('#{lanes} [data-slot="kibo-ui-gantt-sidebar-item"]').getBoundingClientRect().height;
      const second = document.querySelector('#{bar.call("stay-2", lanes)}').getBoundingClientRect().top - document.querySelector('#{bar.call("stay-1", lanes)}').getBoundingClientRect().top;
      return [row, side, second];
    })()
  JS
    .then { it == [ 72, 72, 36 ] }
end
expect("Room 101 runs Dec 15 to Feb 20: 2 months") { duration.call("Room 101", lanes) == "2 months" }
count_before = events.call.length
drag.call(point.call("#{bar.call("stay-1", lanes)} [data-slot=\"kibo-ui-gantt-feature-button\"]"), [ 20, 60, 100 ])
expect("a drag on the read-only board moves nothing") do
  dates.call("stay-1", lanes) == %w[2026-12-15 2027-01-04] && events.call[count_before..].none? { it.first == "move" }
end
