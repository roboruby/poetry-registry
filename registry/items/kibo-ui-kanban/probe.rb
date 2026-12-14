# frozen_string_literal: true

# The board at rest holds 6, 5 and 4 cards, each a focusable sortable
# described by the keyboard instructions. With a real mouse: a 3px move
# lifts nothing; past 5px the card hides, a faded copy shows where it will
# land and a ringed copy follows the pointer. Dropped above a card of
# another column it lands there, and :change carries the new order; dropped
# below its neighbour it reorders its own column. With the lifted copy's
# centre on a column's own centre, that column wears its ring and the
# landing is in it; Escape then puts the card back with no :change.
# By keyboard: Space lifts, the arrows move within and across columns,
# Escape puts it back, Enter drops it, focus stays on the card throughout
# and each step is announced.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

board = "#kibo-ui-kanban-demo"
column = ->(id) { "#{board} [data-slot='kibo-ui-kanban-board'][data-kibo-ui-kanban-column='#{id}']" }
card = ->(id) { "#{board} [data-kibo-ui-kanban-id='#{id}']" }
ghost = "#{board} [data-ghost]"
overlay = "#{board} [data-overlay]"
all = ->(selector) { js("document.querySelectorAll(#{selector.to_json}).length").to_i }
# A column's cards by id, in order, as the board holds them.
ids = lambda do |id|
  js("Array.from(document.querySelectorAll(#{"#{column.(id)} [data-slot='kibo-ui-kanban-cards'] > [data-kibo-ui-kanban-id]".to_json})).map((item) => item.dataset.kiboUiKanbanId)")
end
box = lambda do |selector|
  js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2, top: r.top, bottom: r.bottom, height: r.height }; })()")
end
bring = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'nearest', inline: 'nearest' })") }
events = -> { js("window.__kanban") }
last = ->(type) { events.call.reverse.find { _1["type"] == type }&.dig("detail") }
announced = -> { js("Array.from(document.querySelectorAll('[aria-live]')).map((region) => region.textContent).join(' | ')") }
at_rest = -> { all.(ghost).zero? && all.(overlay).zero? && attr(board, "data-dragging").nil? }
# A person's drag: press on the card's middle, move in steps to the point, and (unless held) let go.
drag = lambda do |selector, to_x, to_y, release: true, steps: 14|
  bring.(selector)
  from = box.(selector)
  @page.mouse.move(x: from["x"], y: from["y"])
  sleep 0.1
  @page.mouse.down
  (1..steps).each do |n|
    @page.mouse.move(x: from["x"] + (to_x - from["x"]) * n / steps, y: from["y"] + (to_y - from["y"]) * n / steps)
    sleep 0.03
  end
  @page.mouse.move(x: to_x + 1, y: to_y)
  sleep 0.15
  @page.mouse.up if release
  sleep 0.2
end

js(<<~JS)
  (() => {
    window.__kanban = [];
    const root = document.querySelector(#{board.to_json});
    for (const type of ["dragstart", "dragover", "dragend", "dragcancel", "change"]) {
      root.addEventListener(`community--kibo-ui-kanban:${type}`, (event) => window.__kanban.push({ type, detail: event.detail }));
    }
    return true;
  })()
JS

# --- at rest -----------------------------------------------------------------

expect("the columns hold 6, 5 and 4 cards") { [ ids.("planned").size, ids.("in-progress").size, ids.("done").size ] == [ 6, 5, 4 ] }
expect("the board is a region named Kanban board") { attr(board, "role") == "region" && attr(board, "aria-label") == "Kanban board" }
expect("a card is a focusable sortable described by the instructions") do
  described = attr(card.("feature-1"), "aria-describedby")
  attr(card.("feature-1"), "tabindex") == "0" && attr(card.("feature-1"), "aria-roledescription") == "sortable" &&
    js("document.getElementById(#{described.to_json})?.textContent.includes('press space or enter')")
end
expect("each column's cards scroll in a region named for the column") do
  attr("#{column.('in-progress')} [data-slot='scroll-area-viewport']", "aria-label") == "In Progress"
end
expect("an owner's avatar names them") { attr("#{card.('feature-1')} [data-slot='avatar']", "aria-label") == "Lena Hartmann" }

# --- the pointer -----------------------------------------------------------

from = box.(card.("feature-2"))
@page.mouse.move(x: from["x"], y: from["y"])
@page.mouse.down
@page.mouse.move(x: from["x"] + 2, y: from["y"] + 1)
sleep 0.2
expect("a 3px move lifts nothing") { at_rest.call && js("getComputedStyle(document.querySelector(#{card.('feature-2').to_json})).translate") == "none" }
@page.mouse.up
sleep 0.2
expect("and dispatches nothing") { events.call.empty? }

target = box.(card.("feature-8"))
drag.(card.("feature-1"), target["x"], target["y"] - 12, release: false)
expect("past 5px the card hides and one faded copy shows where it will land") do
  soon.call { !visible?(card.("feature-1")) && all.(ghost) == 1 && js("getComputedStyle(document.querySelector(#{ghost.to_json})).opacity") == "0.3" }
end
expect("the landing is in In Progress, above Disintermediate B2B relationships") do
  js("(() => { const g = document.querySelector(#{ghost.to_json}); return g.parentElement.dataset.kiboUiKanbanColumn === 'in-progress' && g.nextElementSibling?.dataset.kiboUiKanbanId === 'feature-8'; })()")
end
expect("a ringed copy follows the pointer, fixed above the board") do
  js(<<~JS)
    (() => {
      const copy = document.querySelector(#{overlay.to_json});
      const style = getComputedStyle(copy);
      const surface = getComputedStyle(copy.querySelector("[data-slot='card']"));
      const r = copy.getBoundingClientRect();
      return style.position === "fixed" && copy.hasAttribute("data-lifted") && surface.boxShadow.includes("0px 0px 0px 2px") &&
        Math.abs(r.x + r.width / 2 - #{target['x'] + 1}) < 2 && Math.abs(r.y + r.height / 2 - #{target['y'] - 12}) < 2;
    })()
  JS
end
expect("the copies name nothing and are inert") do
  js("[...document.querySelectorAll('#{board} [data-ghost], #{board} [data-overlay]')].every((copy) => copy.inert && copy.getAttribute('aria-hidden') === 'true' && !copy.querySelector('[id], [role=button]') && !('kiboUiKanbanId' in copy.dataset))")
end
expect("dragstart said which card, over nothing yet") { events.call.first == { "type" => "dragstart", "detail" => { "active" => "feature-1", "over" => nil } } }
expect("dragover followed it over the board") { events.call.any? { _1["type"] == "dragover" && _1["detail"]["active"] == "feature-1" } }
expect("the pick-up was announced") { soon.call { announced.call.include?('"Evolve dynamic metrics"') } }
shot("mid-drag")
@page.mouse.up
sleep 0.3
expect("letting go drops it there and the copies go") do
  soon.call { at_rest.call && ids.("in-progress") == %w[feature-7 feature-1 feature-8 feature-9 feature-10 feature-11] }
end
expect("Planned has one card fewer") { ids.("planned") == %w[feature-2 feature-3 feature-4 feature-5 feature-6] }
expect("dragend said which card") { last.("dragend")&.dig("active") == "feature-1" }
expect(":change carried every card with its column, in order") do
  data = last.("change")&.dig("data") || []
  data.size == 15 && data.find { _1["id"] == "feature-1" } == { "id" => "feature-1", "column" => "in-progress" } &&
    data.select { _1["column"] == "in-progress" }.map { _1["id"] } == %w[feature-7 feature-1 feature-8 feature-9 feature-10 feature-11]
end
expect("the dropped card is visible again") { visible?(card.("feature-1")) }

below = box.(card.("feature-13"))
drag.(card.("feature-12"), below["x"], below["y"] + 18)
expect("dropped below its neighbour, a card reorders its own column") do
  soon.call { ids.("done") == %w[feature-13 feature-12 feature-14 feature-15] }
end
expect("and :change follows") { last.("change")["data"].select { _1["column"] == "done" }.map { _1["id"] } == %w[feature-13 feature-12 feature-14 feature-15] }

changes = events.call.count { _1["type"] == "change" }
middle = box.(column.("done"))
drag.(card.("feature-2"), middle["x"], middle["y"], release: false, steps: 18)
# The pointer pressed the card's middle, so the copy's centre is the pointer: put it on the column's centre.
@page.mouse.move(x: middle["x"], y: middle["y"])
sleep 0.2
expect("with the copy's centre on Done's own, Done wears its ring") do
  soon.call { attr(column.("done"), "data-over") && js("getComputedStyle(document.querySelector(#{column.('done').to_json})).boxShadow").match?(/0px 0px 0px 2px/) }
end
expect("and the landing is in Done") { js("document.querySelector(#{ghost.to_json}).closest('[data-kibo-ui-kanban-column]').dataset.kiboUiKanbanColumn") == "done" }
expect("only one column is marked") { all.("#{board} [data-over]") == 1 }
press("Escape")
expect("Escape puts the card back where it was") { soon.call { at_rest.call && ids.("planned").first == "feature-2" && visible?(card.("feature-2")) } }
@page.mouse.up
sleep 0.2
expect("with no ring left, no :change and a :dragcancel") do
  all.("#{board} [data-over]").zero? && events.call.count { _1["type"] == "change" } == changes && last.("dragcancel")&.dig("active") == "feature-2"
end
expect("the cancel was announced") { soon.call { announced.call.include?('Cancelled dragging the card "Brand smart functionalities"') } }

viewport = "#{column.('in-progress')} [data-slot='scroll-area-viewport']"
js("void (document.querySelector(#{viewport.to_json}).scrollTop = 0)")
edge = box.(viewport)
drag.(card.("feature-7"), edge["x"], edge["bottom"] - 6, release: false)
expect("held near the bottom of its column, a carried card scrolls it") do
  soon.call { js("document.querySelector(#{viewport.to_json}).scrollTop").to_f > 20 }
end
press("Escape")
@page.mouse.up
expect("and Escape still puts it back") { soon.call { at_rest.call && ids.("in-progress").first == "feature-7" } }

# --- the keyboard ----------------------------------------------------------

focus(card.("feature-2"))
press(" ")
expect("Space lifts the focused card in place, ringed and pressed") do
  attr(card.("feature-2"), "data-lifted") && attr(card.("feature-2"), "aria-pressed") == "true" && all.(overlay).zero?
end
press("ArrowDown")
expect("ArrowDown moves it below the next card") { ids.("planned").first(2) == %w[feature-3 feature-2] }
expect("focus stays on it") { js("document.activeElement === document.querySelector(#{card.('feature-2').to_json})") }
expect("the step is announced with its place") { soon.call { announced.call.include?("position 2 of 5") } }
press("ArrowRight")
expect("ArrowRight moves it to In Progress at the same place") { ids.("in-progress")[1] == "feature-2" && ids.("planned").size == 4 }
press("Escape")
expect("Escape puts it back at the top of Planned, unlifted") do
  ids.("planned").first == "feature-2" && attr(card.("feature-2"), "data-lifted").nil? && ids.("in-progress").size == 6
end
expect("focus is still on it") { js("document.activeElement === document.querySelector(#{card.('feature-2').to_json})") }
press(" ")
press("ArrowRight")
press("ArrowRight")
press("ArrowUp")
press("Enter")
expect("Enter drops it in Done") { ids.("done").first == "feature-2" && attr(card.("feature-2"), "data-lifted").nil? }
expect("the drop dispatched :dragend over Done and :change") do
  last.("dragend") == { "active" => "feature-2", "over" => "done" } && last.("change")["data"].find { _1["id"] == "feature-2" }["column"] == "done"
end
expect("and was announced") { soon.call { announced.call.include?('Dropped the card "Brand smart functionalities" into the "Done" column') } }
