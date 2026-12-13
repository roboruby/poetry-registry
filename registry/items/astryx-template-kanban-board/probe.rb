# frozen_string_literal: true

# The board at rest counts 2, 2, 0 and 3 cards, In review showing its empty
# state, and the header badge counts all 7. Move to Done on Task 4821 moves
# it into Done above Task 4788 (it keeps its place in the board's order),
# the counts follow and its menu then offers To-do in place of Done. A
# pointer drag lifts a card past 5px of travel: a copy follows the pointer,
# the card hides, one landing slot shows in the lane under the pointer, and
# letting go there drops the card at the slot and clears that lane's empty
# state. Letting go outside every lane, or a cancelled pointer, puts the
# card back; a press on a card's menu button lifts nothing. A finger lifts
# a card after a 500ms hold, and a finger that moves first lifts nothing.
# The menu's hidden row is passed over by the keyboard. The toolbar's and
# the menu's demo actions show their toasts.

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

block = "#kanban-board"
board = "#{block} .astryx-template-kanban-board-board"
lane = ->(column) { "#{block} .astryx-template-kanban-board-lane[data-astryx-template-kanban-board-column='#{column}']" }
empty = ->(column) { "#{lane.(column)} .astryx-template-kanban-board-empty" }
card = ->(item) { "#kanban-board-item-#{item}" }
menu_button = ->(item) { "#{card.(item)} button[aria-label='Work item actions']" }
row = ->(item, column) { "[data-astryx-template-kanban-board-card='kanban-board-item-#{item}'][data-astryx-template-kanban-board-move='#{column}']" }
floating = "#{block} .astryx-template-kanban-board-floating"
slot = "#{block} .astryx-template-kanban-board-slot"

counts = lambda do
  js("Array.from(document.querySelectorAll('#{block} [data-community--astryx-template-kanban-board-target=\"count\"]')).map((count) => count.textContent.trim())")
end
# A lane's cards as they show, by reference.
refs = lambda do |column|
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{lane.(column)} .astryx-template-kanban-board-list > [data-slot='card']".to_json}))
      .filter((card) => !card.hasAttribute("data-carried"))
      .map((card) => card.querySelector(".astryx-component-badge-label").textContent.trim())
  JS
end
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
center = lambda do |selector|
  js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()")
end
# A pointer event as a person's: pointerdown on an element, the rest on the window.
pointer = lambda do |type, x, y, on: nil, kind: "mouse"|
  js(<<~JS)
    (() => {
      const target = #{on ? "document.querySelector(#{on.to_json})" : "window"};
      const init = { bubbles: true, cancelable: true, composed: true, clientX: #{x}, clientY: #{y}, button: 0,
                     buttons: #{type == "pointerup" || type == "pointercancel" ? 0 : 1}, pointerId: 7, pointerType: #{kind.to_json}, isPrimary: true };
      target.dispatchEvent(new PointerEvent(#{type.to_json}, init));
      return true;
    })()
  JS
end
# Every match, shown or not (count() reads the shown ones).
all = ->(selector) { js("document.querySelectorAll(#{selector.to_json}).length").to_i }
lifted = -> { all.(floating) == 1 && all.("#{block} [data-carried]") == 1 }
at_rest = -> { all.(floating).zero? && all.(slot).zero? && all.("#{block} [data-carried]").zero? }
js("(() => { window.__moves = []; document.querySelector('#{block}').addEventListener('community--astryx-template-kanban-board:move', (event) => window.__moves.push(event.detail)); return true; })()")

# --- at rest ---------------------------------------------------------------

expect("the lanes count 2, 2, 0 and 3 at load") { soon.call { counts.call == %w[2 2 0 3] } }
expect("In review shows its empty state, alone of the lanes") do
  visible?(empty.("in-review")) && %w[todo in-progress done].none? { visible?(empty.(_1)) }
end
expect("the header's badge counts all 7 cards") { text("#{block} [role='toolbar'] .astryx-component-badge-label") == "7" }
expect("the title is the page's level-1 heading") { attr("#kanban-board-title", "aria-level") == "1" }
expect("the board is a keyboard stop, a region named by the title") do
  attr(board, "role") == "region" && attr(board, "tabindex") == "0" && attr(board, "aria-labelledby") == "kanban-board-title"
end
expect("To-do holds Task 4821, then Task 4842") { refs.("todo") == [ "Task 4821", "Task 4842" ] }
expect("a card's menu offers no move to its own lane") { attr(row.("t1", "todo"), "hidden") && !attr(row.("t1", "done"), "hidden") }
shadow = ->(item) { js("getComputedStyle(document.querySelector(#{card.(item).to_json})).boxShadow") }
expect("a card at rest has no shadow") { !shadow.("t2").include?("12px") }
hover("#{card.('t2')} h4")
expect("hovering a card raises it to the medium shadow") { soon.call { shadow.("t2").include?("12px") } }
expect("its cursor offers a grab") { js("getComputedStyle(document.querySelector(#{card.('t2').to_json})).cursor") == "grab" }

# --- Move to ---------------------------------------------------------------

click(menu_button.("t1"))
expect("the card's menu opens") { soon.call { visible?(row.("t1", "done")) } }
click(row.("t1", "done"))
expect("Move to Done puts Task 4821 in Done, above Task 4788") do
  soon.call { refs.("done") == [ "Task 4821", "Task 4788", "Task 4789", "Task 4790" ] }
end
expect("the counts become 1, 2, 0 and 4") { counts.call == %w[1 2 0 4] }
expect("and the badge still counts 7") { text("#{block} [role='toolbar'] .astryx-component-badge-label") == "7" }
expect("its menu now offers To-do, not Done") { attr(row.("t1", "done"), "hidden") && !attr(row.("t1", "todo"), "hidden") }
expect("the move is dispatched for the page") { soon.call { js("window.__moves.at(-1)") == { "id" => "t1", "column" => "done", "index" => 0 } } }
note("focus after Move to", active)

click(menu_button.("t1"))
soon.call { visible?(text: "Open") }
click(text: "Open")
expect("Open shows its demo toast") { soon.call { toasts.call.include?("Demo: Task 4821 would open here") } }
click(menu_button.("t1"))
soon.call { visible?(text: "Assign to me") }
click(text: "Assign to me")
expect("Assign to me shows its demo toast") { soon.call { toasts.call.include?("Demo: Task 4821 would be assigned to you here") } }

# --- a pointer drag --------------------------------------------------------

js("document.querySelector(#{board.to_json}).scrollLeft = 0")
from = center.("#{card.('t2')} h4")
held = js("(() => { const box = document.querySelector(#{card.('t2').to_json}).getBoundingClientRect(); return [box.x, box.y, box.width]; })()")
pointer.("pointerdown", *from, on: "#{card.('t2')} h4")
pointer.("pointermove", from[0] + 2, from[1] + 2)
expect("4px of travel lifts nothing") { at_rest.call }
to = center.("#{lane.('in-review')} [data-community--astryx-template-kanban-board-target='region']")
pointer.("pointermove", from[0] + 10, from[1] + 4)
pointer.("pointermove", *to)
expect("past 5px the card lifts: a copy in hand, the card hidden in its lane") { soon.call { lifted.call && !visible?(card.("t2")) } }
expect("the copy follows the pointer at the grab offset, at the card's width") do
  js(<<~JS)
    (() => {
      const copy = document.querySelector(#{floating.to_json}).getBoundingClientRect();
      const x = #{to[0]} - (#{from[0]} - #{held[0]});
      const y = #{to[1]} - (#{from[1]} - #{held[1]});
      return Math.abs(copy.x - x) < 1 && Math.abs(copy.y - y) < 1 && Math.abs(copy.width - #{held[2]}) < 1;
    })()
  JS
end
expect("the copy wears the high shadow over the card's fill") do
  js("(() => { const style = getComputedStyle(document.querySelector(#{floating.to_json})); return style.boxShadow !== 'none' && style.position === 'fixed' && style.zIndex === '1000'; })()")
end
expect("it names nothing, wires nothing, and is inert") do
  js("(() => { const copy = document.querySelector(#{floating.to_json}); return copy.inert && copy.querySelectorAll('[id], [data-controller], [data-action]').length === 0 && !copy.id; })()")
end
expect("one landing slot shows, in In review") { count(slot) == 1 && count("#{lane.('in-review')} .astryx-template-kanban-board-slot") == 1 }
expect("In review's empty state gives way to it") { !visible?(empty.("in-review")) }
expect("To-do, left with only the carried card, shows its empty state") { visible?(empty.("todo")) }
expect("the page's text cannot be selected while dragging") { js("document.body.style.userSelect") == "none" }
pointer.("pointerup", *to)
expect("letting go drops the card into In review") { soon.call { at_rest.call && refs.("in-review") == [ "Task 4842" ] } }
expect("and clears its empty state") { !visible?(empty.("in-review")) && visible?(empty.("todo")) }
expect("the counts become 0, 2, 1 and 4") { counts.call == %w[0 2 1 4] }
expect("and selection comes back") { js("document.body.style.userSelect") != "none" }

# A drop at a place: Task 4790 above the first card of Done.
js("document.querySelector(#{board.to_json}).scrollLeft = 10000")
from = center.("#{card.('r3')} h4")
top_card = js("(() => { const box = document.querySelector(#{card.('t1').to_json}).getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 4]; })()")
pointer.("pointerdown", *from, on: "#{card.('r3')} h4")
pointer.("pointermove", from[0], from[1] - 20)
pointer.("pointermove", *top_card)
expect("the slot goes before the first card whose middle is below the pointer") do
  soon.call { js("document.querySelector(#{slot.to_json})?.nextElementSibling?.id") == "kanban-board-item-t1" }
end
pointer.("pointerup", *top_card)
expect("and the card lands there") { soon.call { refs.("done") == [ "Task 4790", "Task 4821", "Task 4788", "Task 4789" ] } }
expect("with its place dispatched") { js("window.__moves.at(-1)") == { "id" => "r3", "column" => "done", "index" => 0 } }

# --- put back --------------------------------------------------------------

js("document.querySelector(#{board.to_json}).scrollLeft = 0")
from = center.("#{card.('p2')} h4")
outside = center.("#kanban-board-title")
pointer.("pointerdown", *from, on: "#{card.('p2')} h4")
pointer.("pointermove", from[0] + 30, from[1])
pointer.("pointermove", *outside)
expect("outside every lane there is no landing slot") { soon.call { lifted.call && count(slot).zero? } }
pointer.("pointerup", *outside)
expect("letting go there puts the card back") { soon.call { at_rest.call && refs.("in-progress") == [ "Task 4825", "Task 4833" ] } }

pointer.("pointerdown", *from, on: "#{card.('p2')} h4")
pointer.("pointermove", *center.("#{lane.('todo')} [data-community--astryx-template-kanban-board-target='region']"))
expect("a second drag lifts the card") { soon.call { lifted.call } }
pointer.("pointercancel", 0, 0)
expect("a cancelled pointer puts it back") { soon.call { at_rest.call && refs.("in-progress") == [ "Task 4825", "Task 4833" ] } }
expect("and the counts never moved") { counts.call == %w[0 2 1 4] }

# --- a press on the menu button --------------------------------------------

from = center.(menu_button.("p1"))
pointer.("pointerdown", *from, on: menu_button.("p1"))
pointer.("pointermove", from[0] - 60, from[1] + 40)
expect("a press on a card's menu button lifts nothing") { stays.call { at_rest.call } }
pointer.("pointerup", from[0] - 60, from[1] + 40)
press("Escape") if visible?(row.("p1", "done"))

# --- a finger --------------------------------------------------------------

from = center.("#{card.('p1')} h4")
pointer.("pointerdown", *from, on: "#{card.('p1')} h4", kind: "touch")
expect("a finger lifts nothing at once") { at_rest.call }
expect("but lifts the card after a 500ms hold") { soon.call { lifted.call } }
pointer.("pointercancel", *from, kind: "touch")
expect("and a cancel puts it back") { soon.call { at_rest.call } }

pointer.("pointerdown", *from, on: "#{card.('p1')} h4", kind: "touch")
pointer.("pointermove", from[0], from[1] + 20, kind: "touch")
expect("a finger that moves first is scrolling, and lifts nothing") { stays.call { at_rest.call } }
pointer.("pointerup", from[0], from[1] + 20, kind: "touch")

# --- the keyboard ----------------------------------------------------------

highlighted = -> { js("document.querySelector('[role=\"menuitem\"][data-highlighted]')?.textContent.trim() ?? document.activeElement?.textContent.trim()") }
focus(menu_button.("t2"))
press("Enter")
expect("Enter opens the card's menu") { soon.call { visible?(row.("t2", "done")) } }
press("End")
expect("End reaches Move to Done") { soon.call { highlighted.call == "Move to Done" } }
press("ArrowUp")
expect("ArrowUp passes over the hidden Move to In review") { soon.call { highlighted.call == "Move to In progress" } }
press("Enter")
# Its drop into an empty lane put it last in the board's order, and a
# move keeps that place: it lands after the two already there.
expect("Enter moves Task 4842 to In progress, last by the board's order") do
  soon.call { refs.("in-progress") == [ "Task 4825", "Task 4833", "Task 4842" ] }
end
expect("both emptied lanes show their empty states") { soon.call { visible?(empty.("todo")) && visible?(empty.("in-review")) } }
note("focus after a keyboard move", active)

# --- the toolbar -----------------------------------------------------------

click("#{block} button[aria-label='Sort']")
expect("Sort shows its demo toast") { soon.call { toasts.call.include?("Demo: sort options would open here") } }
click("#{block} button[aria-label='Sort']")
expect("a second Sort replaces the first toast") { soon.call { toasts.call.count("Demo: sort options would open here") == 1 } }
click(text: "Add task")
expect("Add task shows its demo toast") { soon.call { toasts.call.include?("Demo: a new task form would open here") } }
