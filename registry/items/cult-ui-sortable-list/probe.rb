# frozen_string_literal: true

# The demo's list loads with its four steps. Checking a step shows Delete
# and the trash pod, unchecking takes them away, and the trash deletes the
# step: the rows renumber, focus moves on and the deletion is announced.
# Up and Down move a focused step, keeping focus; a checked step does not
# move, and moving another unchecks it. Settings opens a step in place on
# its tabs; the title field retitles the row, the close button and Apply
# Changes close it, and Apply toasts. Plus adds steps up to six, then is
# disabled; Reset brings the four back. Last, a step dragged by the pointer
# past the next one takes its place.
list = "#agent-workflow"
row = ->(id) { %(#{list} [data-item-id="#{id}"]) }
part = ->(id, name) { %(#{row.call(id)} [data-slot="cult-ui-sortable-list-#{name}"]) }
box = ->(id) { %(#{part.call(id, "check")} > [role="checkbox"]) }
order = -> { js(%([...document.querySelectorAll('#{list} [data-slot="cult-ui-sortable-list-list"] > li')].map((item) => item.dataset.itemId))) }
titles = -> { js(%([...document.querySelectorAll('#{list} [data-slot="cult-ui-sortable-list-list"] > li [data-slot="cult-ui-sortable-list-title"]')].map((title) => title.textContent.trim()))) }
numbers = -> { js(%([...document.querySelectorAll('#{list} [data-slot="cult-ui-sortable-list-list"] > li [data-slot="cult-ui-sortable-list-number"]')].map((number) => number.textContent.trim()))) }
shown = ->(selector) { js(%[(() => { const element = document.querySelector('#{selector}'); if (!element) return false; const style = getComputedStyle(element); ] + %[return style.visibility === "visible" && style.opacity === "1" && element.getBoundingClientRect().width > 0; })()]) }
events = -> { js("window.sortableEvents") }
last = ->(type) { events.call.reverse.find { _1["type"] == type }&.dig("detail") }
live = %(#{list} [data-slot="cult-ui-sortable-list-live"])
add = %([commandfor="agent-workflow"][command="--add"])
# A delayed state is read until it holds or two seconds pass.
soon = lambda do |&check|
  deadline = Time.now + 2
  sleep 0.05 until check.call || Time.now > deadline
  check.call
end

expect("the four steps load in order") { titles.call == [ "Gather Data", "Analyze Copy", "Create Suggestions", "Recommendations" ] }
expect("numbered 1 to 4") { numbers.call == %w[1 2 3 4] }
named = "[...document.querySelectorAll('#{list} [data-slot=\"cult-ui-sortable-list-item\"]')].every((item) => " \
        "item.tabIndex === 0 && document.getElementById(item.getAttribute('aria-labelledby'))?.textContent.trim().length > 0)"
expect("every step is a tab stop named by its title") { js(named) }
expect("no Delete and no pod at rest") { !shown.call(part.call(1, "delete")) && !shown.call(part.call(1, "pod")) }

js(%[(() => { window.sortableEvents = []; const list = document.querySelector('#{list}');
  for (const type of ["check", "reorder", "remove", "add", "reset"]) list.addEventListener(`community--cult-ui-sortable-list:${type}`, (event) => window.sortableEvents.push({ type, detail: event.detail })); })()])

click box.call(1)
expect("checking a step shows Delete in place of its title") { soon.call { shown.call(part.call(1, "delete")) && !shown.call(part.call(1, "title")) } }
expect("and slides out the seam and the trash pod") { soon.call { shown.call(part.call(1, "connector")) && shown.call(part.call(1, "pod")) } }
expect("the checked row narrows") do
  soon.call { js(%[document.querySelector('#{part.call(1, "row")}').getBoundingClientRect().width < document.querySelector('#{part.call(2, "row")}').getBoundingClientRect().width - 40]) }
end
expect("check carries the step and its state") { last.call("check") == { "id" => "1", "checked" => true } }

click box.call(1)
expect("unchecking brings the title back and takes the pod away") do
  soon.call { shown.call(part.call(1, "title")) && !shown.call(part.call(1, "delete")) && !shown.call(part.call(1, "pod")) }
end
expect("and check says so") { last.call("check") == { "id" => "1", "checked" => false } }

click box.call(2)
expect("a second step checks") { soon.call { shown.call(part.call(2, "pod")) } }
click part.call(2, "remove")
expect("its trash deletes it") { soon.call { order.call == %w[1 3 5] } }
expect("the rows renumber 1 to 3") { numbers.call == %w[1 2 3] }
expect("focus moves to the step that took its place") { soon.call { js("document.activeElement?.dataset.itemId") == "3" } }
expect("the deletion is announced") { soon.call { text(live) == "Analyze Copy deleted." } }
expect("remove carries the step and the new order") { last.call("remove") == { "id" => "2", "order" => %w[1 3 5] } }

focus row.call(3)
press "ArrowUp"
expect("ArrowUp moves the focused step up one") { order.call == %w[3 1 5] }
expect("it keeps focus") { js("document.activeElement?.dataset.itemId") == "3" }
expect("the numbers follow the order") { numbers.call == %w[1 2 3] && text(part.call(3, "number")) == "1" }
expect("the move is announced") { soon.call { text(live) == "Create Suggestions moved to position 1 of 3." } }
expect("reorder carries the step, both places and the order") { last.call("reorder") == { "id" => "3", "from" => 1, "to" => 0, "order" => %w[3 1 5] } }
press "ArrowUp"
expect("ArrowUp on the first step moves nothing") { order.call == %w[3 1 5] && events.call.count { _1["type"] == "reorder" } == 1 }

click box.call(5)
focus row.call(5)
press "ArrowUp"
expect("a checked step does not move") { order.call == %w[3 1 5] }
focus row.call(1)
press "ArrowUp"
expect("moving another step unchecks it") { order.call == %w[1 3 5] && attr(box.call(5), "aria-checked") == "false" }
expect("and its pod goes") { soon.call { !shown.call(part.call(5, "pod")) } }

click part.call(1, "open")
expect("settings opens the step in place") { !attr(row.call(1), "data-open").nil? && attr(part.call(1, "open"), "aria-expanded") == "true" }
expect("on its three tabs") { soon.call { count(%(#{row.call(1)} [data-slot="tabs-trigger"])) == 3 } }
expect("with the title field showing the step's title") { value(%(#{row.call(1)} [data-cult-ui-sortable-list-field="title"])) == "Gather Data" }
expect("and focus on the close button") { js("document.activeElement?.dataset.slot") == "cult-ui-sortable-list-close" }
expect("the checkbox, number and title are out of the way") { !visible?(part.call(1, "lead")) }
focus %(#{row.call(1)} [data-cult-ui-sortable-list-field="title"])
press "End"
type " Again"
expect("typing in the title field retitles the row") { text(part.call(1, "title")) == "Gather Data Again" }
click %(#{row.call(1)} [data-slot="tabs-trigger"]), nth: 2
expect("the Settings tab shows three sliders") { soon.call { count(%(#{row.call(1)} [data-slot="slider-thumb"])) == 3 } }
expect("its line echoes the title") { soon.call { text(%(#{row.call(1)} [data-slot="tabs-content"]:not([hidden]) p)).include?("gather data again stage") } }
click text: "Apply Changes"
expect("Apply Changes closes the step") { soon.call { attr(row.call(1), "data-open").nil? && visible?(part.call(1, "title")) } }
expect("and toasts Changes saved") { soon.call { visible?(text: "Changes saved") } }
expect("focus goes back to the settings button") { soon.call { js("document.activeElement?.id") == attr(part.call(1, "open"), "id") } }

click part.call(5, "open")
expect("another step opens") { soon.call { !attr(row.call(5), "data-open").nil? } }
click part.call(5, "close")
expect("and its close button closes it") { soon.call { attr(row.call(5), "data-open").nil? } }

click add
expect("Plus adds a step titled by its number") { soon.call { titles.call.size == 4 && titles.call.last == "Item 4" } }
expect("numbered 4") { numbers.call.last == "4" }
expect("the addition is announced") { soon.call { text(live) == "Item 4 added." } }
expect("add dispatches with the new order") { last.call("add")&.dig("order")&.size == 4 }
ids = js(%([...document.querySelectorAll('#{list} [id]')].map((element) => element.id)))
expect("the new step's ids are its own") { ids.size == ids.uniq.size }
click add
click add
expect("Plus adds up to six steps") { soon.call { titles.call.size == 6 && titles.call.last == "Item 6" } }
expect("then is disabled") { js("document.querySelector('#{add}').disabled") }
new_id = order.call.last
click part.call(new_id, "open")
expect("a new step opens on its own tabs") { soon.call { !attr(row.call(new_id), "data-open").nil? && count(%(#{row.call(new_id)} [data-slot="tabs-trigger"])) == 3 } }
click part.call(new_id, "close")

click %([commandfor="agent-workflow"][command="--reset"])
expect("Reset brings back the four steps as they loaded") do
  soon.call { titles.call == [ "Gather Data", "Analyze Copy", "Create Suggestions", "Recommendations" ] && numbers.call == %w[1 2 3 4] }
end
expect("Plus is enabled again") { !js("document.querySelector('#{add}').disabled") }
expect("reset dispatches the order") { last.call("reset") == { "order" => %w[1 2 3 5] } }

# A drag of the first step by the pointer, past the middle of the second.
js("void document.querySelector('#{row.call(1)}').scrollIntoView({ block: 'center' })")
wait 0.2
first = js(%[(() => { const box = document.querySelector('#{part.call(1, "number")}').getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()])
step = js(%[document.querySelector('#{row.call(2)}').getBoundingClientRect().top - document.querySelector('#{row.call(1)}').getBoundingClientRect().top])
@page.mouse.move(x: first[0], y: first[1])
@page.mouse.down
(1..10).each do |n|
  @page.mouse.move(x: first[0], y: first[1] + (step * n / 10.0))
  sleep 0.03
end
expect("the dragged step is raised") { !attr(row.call(1), "data-dragging").nil? }
expect("and takes the second place while held past it") { order.call == %w[2 1 3 5] }
@page.mouse.up
expect("dropped, it stays there and is set down") { soon.call { order.call == %w[2 1 3 5] && attr(row.call(1), "data-dragging").nil? } }
expect("reorder carries the drag") { last.call("reorder") == { "id" => "1", "from" => 0, "to" => 1, "order" => %w[2 1 3 5] } }
expect("the move is announced") { soon.call { text(live) == "Gather Data moved to position 2 of 4." } }
