# frozen_string_literal: true

# The list at rest holds 6, 5 and 4 rows, each a focusable draggable
# described by the keyboard instructions. With a real mouse: a 3px move lifts
# nothing; past 5px the row follows the pointer and the group it overlaps
# most darkens; dropped over another group it lands there by its place in
# the data and :change carries the new order; dropped on its own group, or
# on none, or with Escape, it goes back with no :change. By keyboard: Space
# lifts, ArrowUp and ArrowDown move between groups, Escape puts it back,
# Enter drops it, focus stays on the row and each step is announced.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

list = "#kibo-ui-list-demo"
group = ->(id) { "#{list} [data-slot='kibo-ui-list-group'][data-kibo-ui-list-group='#{id}']" }
row = ->(id) { "#{list} [data-kibo-ui-list-id='#{id}']" }
# A group's rows by id, in order, as the list holds them.
ids = lambda do |id|
  js("Array.from(document.querySelectorAll(#{"#{group.(id)} [data-slot='kibo-ui-list-items'] > [data-kibo-ui-list-id]".to_json})).map((item) => item.dataset.kiboUiListId)")
end
box = lambda do |selector|
  js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2, top: r.top, bottom: r.bottom, height: r.height }; })()")
end
bring = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center', inline: 'nearest' })") }
events = -> { js("window.__list") }
last = ->(type) { events.call.reverse.find { _1["type"] == type }&.dig("detail") }
announced = -> { js("Array.from(document.querySelectorAll('[aria-live]')).map((region) => region.textContent).join(' | ')") }
over = -> { js("Array.from(document.querySelectorAll(#{"#{list} [data-over]".to_json})).map((each) => each.dataset.kiboUiListGroup)") }
at_rest = -> { over.call.empty? && attr(list, "data-dragging").nil? }
background = ->(id) { js("getComputedStyle(document.querySelector(#{group.(id).to_json})).backgroundColor") }
# A person's drag: press on the row's middle, move in steps to the point, and (unless held) let go.
drag = lambda do |selector, to_y, release: true, steps: 14|
  bring.(selector)
  from = box.(selector)
  @page.mouse.move(x: from["x"], y: from["y"])
  sleep 0.1
  @page.mouse.down
  (1..steps).each do |n|
    @page.mouse.move(x: from["x"] + 1, y: from["y"] + (to_y - from["y"]) * n / steps)
    sleep 0.03
  end
  sleep 0.15
  @page.mouse.up if release
  sleep 0.2
end

js(<<~JS)
  (() => {
    window.__list = [];
    const root = document.querySelector(#{list.to_json});
    for (const type of ["dragstart", "dragover", "dragend", "dragcancel", "change"]) {
      root.addEventListener(`community--kibo-ui-list:${type}`, (event) => window.__list.push({ type, detail: event.detail }));
    }
    return true;
  })()
JS

# --- at rest -----------------------------------------------------------------

expect("the groups hold 6, 5 and 4 rows") { [ ids.("planned").size, ids.("in-progress").size, ids.("done").size ] == [ 6, 5, 4 ] }
expect("the list is a region named List") { attr(list, "role") == "region" && attr(list, "aria-label") == "List" }
expect("a row is a focusable draggable described by the instructions") do
  described = attr(row.("feature-1"), "aria-describedby")
  attr(row.("feature-1"), "tabindex") == "0" && attr(row.("feature-1"), "aria-roledescription") == "draggable" &&
    js("document.getElementById(#{described.to_json})?.textContent.includes('press space or enter')")
end
expect("an owner's avatar names them") { attr("#{row.('feature-1')} [data-slot='avatar']", "aria-label") == "Lena Hartmann" }
expect("the headers show their dot and name") do
  js("document.querySelector(#{"#{group.('done')} [data-slot='kibo-ui-list-title']".to_json}).textContent") == "Done" &&
    visible?("#{group.('done')} [data-slot='kibo-ui-list-dot']")
end
expect("a row's dot reads its group's colour") do
  js("(() => { const dot = document.querySelector(#{"#{row.('feature-1')} > div".to_json}); return getComputedStyle(dot).backgroundColor; })()") ==
    js("getComputedStyle(document.querySelector(#{"#{group.('planned')} [data-slot='kibo-ui-list-dot']".to_json})).backgroundColor")
end
resting = background.("done")

# --- the pointer -----------------------------------------------------------

from = box.(row.("feature-2"))
@page.mouse.move(x: from["x"], y: from["y"])
@page.mouse.down
@page.mouse.move(x: from["x"] + 1, y: from["y"] + 3)
sleep 0.2
expect("a 3px move lifts nothing") { at_rest.call && js("getComputedStyle(document.querySelector(#{row.('feature-2').to_json})).translate") == "none" }
@page.mouse.up
sleep 0.2
expect("and dispatches nothing") { events.call.empty? }

target = box.(row.("feature-13"))
drag.(row.("feature-1"), target["y"], release: false)
expect("past 5px the row follows the pointer down the page") do
  soon.call { js("getComputedStyle(document.querySelector(#{row.('feature-1').to_json})).translate") != "none" }
end
expect("the row stays in its list while it is carried") { ids.("planned").first == "feature-1" }
expect("the group it overlaps most darkens, and only that one") do
  soon.call { over.call == [ "done" ] && background.("done") != resting }
end
expect("dragstart said which row, over nothing yet") { events.call.first == { "type" => "dragstart", "detail" => { "active" => "feature-1", "over" => nil } } }
expect("dragover named the group") { last.("dragover") == { "active" => "feature-1", "over" => "done" } }
expect("the group under the row was announced") { soon.call { announced.call.include?('Dragged "Evolve dynamic metrics" over the "Done" group') } }
shot("mid-drag")
@page.mouse.up
sleep 0.3
expect("letting go over Done moves it there, by its place in the data") do
  soon.call { at_rest.call && ids.("done") == %w[feature-1 feature-12 feature-13 feature-14 feature-15] }
end
expect("Planned has one row fewer") { ids.("planned") == %w[feature-2 feature-3 feature-4 feature-5 feature-6] }
expect("the dropped row sits where it belongs and is no longer shifted") { js("getComputedStyle(document.querySelector(#{row.('feature-1').to_json})).translate") == "none" }
expect("dragend said which row and which group") { last.("dragend") == { "active" => "feature-1", "over" => "done" } }
expect(":change carried every row with its group, in order") do
  data = last.("change")&.dig("data") || []
  data.size == 15 && data.find { _1["id"] == "feature-1" } == { "id" => "feature-1", "group" => "done" } &&
    data.select { _1["group"] == "done" }.map { _1["id"] } == %w[feature-1 feature-12 feature-13 feature-14 feature-15]
end
expect("its dot now reads Done's colour") do
  js("getComputedStyle(document.querySelector(#{"#{row.('feature-1')} > div".to_json})).backgroundColor") ==
    js("getComputedStyle(document.querySelector(#{"#{group.('done')} [data-slot='kibo-ui-list-dot']".to_json})).backgroundColor")
end

changes = events.call.count { _1["type"] == "change" }
own = box.(row.("feature-3"))
drag.(row.("feature-2"), own["y"] + 40)
expect("dropped on its own group a row goes back, with no :change") do
  soon.call { at_rest.call && ids.("planned").first == "feature-2" && events.call.count { _1["type"] == "change" } == changes }
end
expect("and dragend names its own group") { last.("dragend") == { "active" => "feature-2", "over" => "planned" } }

drag.(row.("feature-2"), box.(row.("feature-9"))["y"], release: false)
expect("the group under the row darkens again") { soon.call { over.call == [ "in-progress" ] } }
press("Escape")
expect("Escape puts the row back and clears the colour") do
  soon.call { at_rest.call && ids.("planned").first == "feature-2" && js("getComputedStyle(document.querySelector(#{row.('feature-2').to_json})).translate") == "none" }
end
@page.mouse.move(x: 10, y: box.(row.("feature-9"))["y"] + 30)
sleep 0.1
@page.mouse.up
sleep 0.2
expect("with no :change and a :dragcancel, and the pointer still down does not drag it again") do
  events.call.count { _1["type"] == "change" } == changes && last.("dragcancel")&.dig("active") == "feature-2" &&
    ids.("planned").first == "feature-2" && at_rest.call
end
expect("the cancel was announced") { soon.call { announced.call.include?('Cancelled dragging "Brand smart functionalities"') } }

# --- the keyboard ----------------------------------------------------------

focus(row.("feature-2"))
press(" ")
expect("Space lifts the focused row in place, ringed and pressed") do
  attr(row.("feature-2"), "data-lifted") && attr(row.("feature-2"), "aria-pressed") == "true"
end
press("ArrowDown")
expect("ArrowDown moves it into In Progress, by its place in the data") { ids.("in-progress").first == "feature-2" && ids.("planned").size == 4 }
expect("focus stays on it") { js("document.activeElement === document.querySelector(#{row.('feature-2').to_json})") }
expect("the step is announced") { soon.call { announced.call.include?('Moved "Brand smart functionalities" to the "In Progress" group') } }
press("Escape")
expect("Escape puts it back at the top of Planned, unlifted") do
  ids.("planned").first == "feature-2" && attr(row.("feature-2"), "data-lifted").nil? && ids.("in-progress").size == 5
end
expect("focus is still on it") { js("document.activeElement === document.querySelector(#{row.('feature-2').to_json})") }
press(" ")
press("ArrowDown")
press("ArrowDown")
press("Enter")
expect("Enter drops it in Done") { ids.("done").include?("feature-2") && attr(row.("feature-2"), "data-lifted").nil? }
expect("the drop dispatched :dragend over Done and :change") do
  last.("dragend") == { "active" => "feature-2", "over" => "done" } && last.("change")["data"].find { _1["id"] == "feature-2" }["group"] == "done"
end
expect("and was announced") { soon.call { announced.call.include?('Dropped "Brand smart functionalities" into the "Done" group') } }
