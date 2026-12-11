# frozen_string_literal: true

# The demo's board loads with its counts and the done card's look. The
# first Backlog card moves right by keyboard to the end of In flight, then
# of Launched (where it takes the done look), refuses to go past the last
# column, and comes back to the end of Backlog; each move keeps focus,
# changes the counts, is announced and dispatches move with the card and
# both column ids. Then a card dragged onto Launched lights the target
# while over it and lands there last.
board = "#kanban-board-demo"
column = ->(id) { %(#{board} [data-column-id="#{id}"]) }
card = ->(id) { %(#{board} [data-card-id="#{id}"]) }
count = ->(id) { text(%(#{column.call(id)} [data-slot="cult-ui-kanban-board-count"])) }
counts = -> { %w[todo in-progress done].map { |id| count.call(id) } }
cards = ->(id) { js(%([...document.querySelectorAll('#{column.call(id)} [data-slot="cult-ui-kanban-board-list"] > li')].map((card) => card.dataset.cardId))) }
done_look = lambda do |id|
  js(%[(() => { const card = document.querySelector('#{card.call(id)}'); const title = card.querySelector('[data-slot="cult-ui-kanban-board-card-title"]'); ] +
     %[return getComputedStyle(card).opacity === "0.5" && getComputedStyle(title).textDecorationLine === "line-through"; })()])
end
moves = -> { js("window.kanbanMoves") }
live = %(#{board} [data-slot="cult-ui-kanban-board-live"])
# A delayed state is read until it holds or two seconds pass.
soon = lambda do |&check|
  deadline = Time.now + 2
  sleep 0.05 until check.call || Time.now > deadline
  check.call
end

expect("Backlog counts 3, In flight 2 and Launched 1") { counts.call == %w[3 2 1] }
expect("the Launched card is at half opacity with its title struck through") { done_look.call("4") }
expect("a Backlog card is not") { !done_look.call("1") }
named = "[...document.querySelectorAll('#{board} [data-slot=\"cult-ui-kanban-board-card\"]')].every((card) => " \
        "card.tabIndex === 0 && document.getElementById(card.getAttribute('aria-labelledby'))?.textContent.trim().length > 0)"
expect("every card is a tab stop named by its title") { js(named) }
expect("the avatar is named for its person") { attr(%(#{card.call("1")} [data-slot="avatar"]), "aria-label") == "Méschac Irung" }

js(%[(() => { window.kanbanMoves = []; document.querySelector('#{board}').addEventListener("community--cult-ui-kanban-board:move", (event) => window.kanbanMoves.push(event.detail)); })()])
focus card.call("1")
press "ArrowRight"
expect("ArrowRight takes the first Backlog card to the end of In flight") { cards.call("in-progress") == %w[3 7 1] && cards.call("todo") == %w[2 6] }
expect("the counts follow: 2, 3 and 1") { counts.call == %w[2 3 1] }
expect("the card keeps focus") { js("document.activeElement?.dataset.cardId") == "1" }
expect("move carries the card and both columns") { moves.call.last == { "cardId" => "1", "fromColumnId" => "todo", "toColumnId" => "in-progress" } }
expect("the move is announced") { soon.call { text(live) == "Draft Q2 nurture email series moved to In flight." } }

press "ArrowRight"
expect("a second ArrowRight lands it last in Launched") { cards.call("done") == %w[4 1] && counts.call == %w[2 2 2] }
expect("where it takes the done look") { done_look.call("1") }
expect("and move says so") { moves.call.last == { "cardId" => "1", "fromColumnId" => "in-progress", "toColumnId" => "done" } }

press "ArrowRight"
expect("ArrowRight in the last column moves nothing and dispatches nothing") { cards.call("done") == %w[4 1] && moves.call.size == 2 }

press "ArrowLeft"
press "ArrowLeft"
expect("ArrowLeft twice brings it back to the end of Backlog") { cards.call("todo") == %w[2 6 1] && cards.call("done") == %w[4] }
expect("without the done look") { !done_look.call("1") }
expect("the counts are 3, 2 and 1 again") { counts.call == %w[3 2 1] }
expect("and focus stayed with it") { js("document.activeElement?.dataset.cardId") == "1" }

# A drag of the last In flight card onto Launched, through the browser's
# drag events with one DataTransfer.
js(%[(() => { const transfer = new DataTransfer(); window.kanbanTransfer = transfer;
  const fire = (target, type) => target.dispatchEvent(new DragEvent(type, { bubbles: true, cancelable: true, dataTransfer: transfer }));
  window.kanbanFire = fire;
  fire(document.querySelector('#{card.call("7")}'), "dragstart");
  const zone = document.querySelector('#{column.call("done")} [data-slot="cult-ui-kanban-board-zone"]');
  fire(zone, "dragenter"); fire(zone, "dragover"); })()])
expect("the dragged card is raised") { !attr(card.call("7"), "data-dragging").nil? }
expect("the target under it is lit") { !attr(%(#{column.call("done")} [data-slot="cult-ui-kanban-board-zone"]), "data-drag-over").nil? }
expect("and its drop line shows") do
  soon.call { js(%[getComputedStyle(document.querySelector('#{column.call("done")} [data-slot="cult-ui-kanban-board-indicator"]')).opacity]) == "1" }
end
js(%[(() => { const zone = document.querySelector('#{column.call("done")} [data-slot="cult-ui-kanban-board-zone"]');
  window.kanbanFire(zone, "drop"); window.kanbanFire(document.querySelector('#{card.call("7")}'), "dragend"); })()])
expect("the drop lands it last in Launched") { cards.call("done") == %w[4 7] && cards.call("in-progress") == %w[3] }
expect("the counts follow: 3, 1 and 2") { counts.call == %w[3 1 2] }
expect("the target is unlit and the card set down") do
  attr(%(#{column.call("done")} [data-slot="cult-ui-kanban-board-zone"]), "data-drag-over").nil? && attr(card.call("7"), "data-dragging").nil?
end
expect("move carries the dragged card") { moves.call.last == { "cardId" => "7", "fromColumnId" => "in-progress", "toColumnId" => "done" } }
