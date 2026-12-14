# frozen_string_literal: true

# A filter is added by click and by keyboard: Add filter opens the field
# picker, a pick adds a chip reading "Select condition" and opens its
# condition menu, a condition opens the value editor, and the value lands
# on the chip and in the change event's query. A chip's condition and
# value change from their menus, the several-pick list stays open as it
# ticks, and the kebab and Delete remove a chip. A search that matches no
# field says so. The choice editors commit. In the builder Add group adds
# a group, the combinator toggles And and Or, and a rule moves from its
# menu and by Alt with an arrow. The tables' rows follow the seeded
# queries. Escape closes each popover and puts focus back on its trigger.
# A page command sets the query with no event. Every state that follows an
# event is polled until it holds.

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 4
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
center = lambda do |selector|
  js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" })))
  wait 0.2
end
# The id of the open panel a trigger controls, or "".
panel = lambda do |trigger|
  js(%((() => { const t = document.querySelector(#{trigger.to_json}); const c = t && document.getElementById(t.getAttribute("aria-controls"));
    return c && !c.hidden ? c.id : ""; })()))
end
chips = lambda do |root|
  js(%(Array.from(document.querySelectorAll("#{root} [data-slot='reui-filters-chip']")).map((chip) => chip.getAttribute("aria-label"))))
end
focused = -> { js("document.activeElement ? (document.activeElement.id || document.activeElement.dataset.slot || '') : ''") }
js(%(void (() => { window.reuiFiltersChanges = [];
  document.addEventListener("community--reui-filters:change", (event) => window.reuiFiltersChanges.push({ id: event.target.id, reason: event.detail.reason, value: event.detail.value })); })()))
last_change = -> { js("window.reuiFiltersChanges.length ? JSON.stringify(window.reuiFiltersChanges[window.reuiFiltersChanges.length - 1]) : ''") }
changes = -> { js("window.reuiFiltersChanges.length") }

top = "#filters-top"
chip = ->(n, part) { "#{top} [data-slot='reui-filters-chip']:nth-child(#{n}) [data-reui-filters-segment='#{part}']" }
builder = "#{top} [data-reui-filters-segment='builder']"

expect("the server renders the seeded chips, the second named in full") do
  chips.(top) == [ "Assignee has any of 4 selected", "Priority is Urgent" ]
end
expect("the tables hold the rows the seeded queries keep: 10 staff and 7 deals") do
  js(%(document.querySelectorAll("[data-slot='table-body'] [data-slot='table-row']").length)) == 17
end

# Adding a filter by click.
center.(builder)
click builder
expect("Add filter opens the field picker, focus in its search") do
  soon.call { panel.(builder) != "" && js("document.activeElement?.getAttribute(\"role\")") == "combobox" }
end
type "zzzz"
expect("a search that matches no field says so") do
  soon.call { js(%(!!Array.from(document.querySelectorAll("[data-slot='reui-cascader-empty']")).find((e) => !e.hidden && e.checkVisibility()))) }
end
js(%(void (() => { const input = document.activeElement; input.value = ""; input.dispatchEvent(new Event("input", { bubbles: true })); })()))
type "Descr"
wait 0.3
press "ArrowDown"
press "Enter"
expect("picking Description adds a chip reading Select condition") do
  soon.call { chips.(top).last == "Description Select condition, incomplete filter" }
end
expect("its condition menu opens on the new chip") { soon.call { panel.(chip.(3, "operator")) != "" } }
click "##{panel.(chip.(3, "operator"))} [data-slot='reui-cascader-item'][data-value='contains']"
expect("picking contains opens the value editor, focus in its box") do
  soon.call { panel.(chip.(3, "value")) != "" && js("document.activeElement?.dataset.reuiFiltersInput") == "value" }
end
type "migration"
press "Enter"
expect("the value lands on the chip") { soon.call { chips.(top).last == "Description contains migration" } }
expect("the change event carries the query with the new rule") do
  soon.call { last_change.call.include?(%("path":["description"],"operator":"contains","value":"migration")) }
end
expect("the query readout follows") do
  soon.call { js(%(document.querySelector("[data-reui-filters-for='filters-top']").textContent)).include?("migration") }
end

# Adding a filter by keyboard.
focus builder
press "Enter"
expect("Enter on Add filter opens the picker, focus in its search") do
  soon.call { panel.(builder) != "" && js("document.activeElement?.getAttribute(\"role\")") == "combobox" }
end
type "Score"
wait 0.3
press "ArrowDown"
press "Enter"
expect("ArrowDown and Enter pick Score and its condition menu opens, focus in it") do
  soon.call { panel.(chip.(4, "operator")) != "" && js("document.activeElement?.getAttribute(\"role\")") == "combobox" }
end
press "ArrowDown"
press "Enter"
expect("ArrowDown and Enter take the first condition, equals, and the number editor opens, focus in its box") do
  soon.call { panel.(chip.(4, "value")) != "" && js("document.activeElement?.dataset.reuiFiltersInput") == "value" }
end
type "42"
press "Enter"
expect("the number lands on the chip") { soon.call { chips.(top)[3] == "Score equals 42" } }

# Changing a chip's condition and value.
center.(chip.(2, "operator"))
click chip.(2, "operator")
expect("Priority's condition menu opens") { soon.call { panel.(chip.(2, "operator")) != "" } }
click "##{panel.(chip.(2, "operator"))} [data-slot='reui-cascader-item'][data-value='is_not']"
expect("picking is not changes the condition and keeps the value") { soon.call { chips.(top)[1] == "Priority is not Urgent" } }
expect("an edited condition closes its menu") { soon.call { panel.(chip.(2, "operator")) == "" } }
click chip.(2, "value")
expect("Priority's options open, Urgent checked") do
  soon.call { panel.(chip.(2, "value")) != "" && js(%(!!document.querySelector("##{panel.(chip.(2, "value"))} [data-slot='reui-cascader-item'][data-value='urgent'][aria-selected='true']"))) }
end
click "##{panel.(chip.(2, "value"))} [data-slot='reui-cascader-item'][data-value='low']"
expect("a single pick commits and closes") { soon.call { chips.(top)[1] == "Priority is not Low" && panel.(chip.(2, "value")) == "" } }

# The several-pick list.
click chip.(1, "value")
expect("Assignee's list opens with the picks stacked first") do
  soon.call do
    id = panel.(chip.(1, "value"))
    id != "" && js(%(Array.from(document.querySelectorAll("##{id} [data-slot='reui-cascader-item']")).slice(0, 4).map((e) => e.dataset.value).join(","))) == "ada,alan,grace,katherine"
  end
end
assignee = panel.(chip.(1, "value"))
click "##{assignee} [data-slot='reui-cascader-item'][data-value='edsger']"
expect("a tick commits and the list stays open") { soon.call { chips.(top)[0] == "Assignee has any of 5 selected" && panel.(chip.(1, "value")) != "" } }
click "##{assignee} [data-slot='reui-cascader-item'][data-value='unassigned']"
expect("the exclusive row clears the other picks") { soon.call { chips.(top)[0] == "Assignee has any of Unassigned" } }
press "Escape"
expect("Escape closes the list and puts focus back on its trigger") do
  soon.call { panel.(chip.(1, "value")) == "" && focused.call == js(%(document.querySelector(#{chip.(1, "value").to_json}).id)) }
end

# Removing chips.
click chip.(4, "menu")
expect("the kebab opens its menu") { soon.call { js(%(!!document.querySelector("[data-slot='dropdown-menu-content']:not([hidden]) [data-reui-filters-do='remove']"))) } }
click "[data-slot='dropdown-menu-content']:not([hidden]) [data-reui-filters-do='remove']"
expect("Remove takes the Score chip away") { soon.call { chips.(top).size == 3 } }
focus "#{top} [data-slot='reui-filters-chip']:nth-child(3)"
press "Delete"
expect("Delete on a chip removes it and focus moves to the chip in its place") do
  soon.call { chips.(top).size == 2 && js("document.activeElement.dataset.slot") == "reui-filters-chip" }
end
center.(builder)
click builder
expect("Add filter's picker opens") { soon.call { panel.(builder) != "" } }
press "Escape"
expect("Escape closes the picker and puts focus back on Add filter") do
  soon.call { panel.(builder) == "" && focused.call == js(%(document.querySelector(#{builder.to_json}).id)) }
end

# The choice editors.
choice = "#demo section:nth-of-type(4)"
choice_chip = ->(n, part) { "#{choice} [data-slot='reui-filters-chip']:nth-child(#{n}) [data-reui-filters-segment='#{part}']" }
center.(choice_chip.(1, "value"))
click choice_chip.(1, "value")
expect("Channel's toggles open, Web and iOS pressed") do
  soon.call { js(%(Array.from(document.querySelectorAll("##{panel.(choice_chip.(1, "value"))} [data-slot='toggle-group-item'][aria-pressed='true']")).map((e) => e.dataset.value).join(","))) == "web,ios" }
end
click "##{panel.(choice_chip.(1, "value"))} [data-slot='toggle-group-item'][data-value='api']"
expect("a toggle commits and the panel stays") do
  soon.call { chips.(choice)[0] == "Channel has any of 3 selected" && panel.(choice_chip.(1, "value")) != "" }
end
press "Escape"
wait 0.3
click choice_chip.(4, "value")
expect("2FA's switch opens, on") { soon.call { js(%(document.querySelector("##{panel.(choice_chip.(4, "value"))} [data-slot='switch']")?.getAttribute("aria-checked"))) == "true" } }
click "##{panel.(choice_chip.(4, "value"))} [data-slot='switch']"
expect("the switch commits off and closes") { soon.call { chips.(choice)[3] == "2FA is off" && panel.(choice_chip.(4, "value")) == "" } }

# The builder, in place.
tracker = "#filters-tracker"
count_readout = -> { js(%(document.querySelector("[data-reui-filters-for='filters-tracker'][data-reui-filters-show='count']").textContent)) }
expression = -> { js(%(document.querySelector("[data-reui-filters-for='filters-tracker'][data-reui-filters-show='expression']").textContent)) }
expect("the builder reads the seeded tree back") do
  expression.call == "state is any of ('in-progress', 'blocked') AND (story_points between 3 and 8 OR subject contains 'migration') AND repository_stars >= 100"
end
center.("#{tracker} [data-reui-filters-do='combinator']")
click "#{tracker} [data-reui-filters-do='combinator']"
expect("the combinator toggles the root to Or") do
  soon.call { expression.call.start_with?("state is any of ('in-progress', 'blocked') OR (") }
end
click "#{tracker} [data-reui-filters-do='combinator']"
expect("and back to And") { soon.call { expression.call.include?(") AND repository_stars") } }
click "#{tracker} [data-reui-filters-do='add-group']"
expect("Add group adds an empty group card") do
  soon.call { js(%(document.querySelectorAll("#{tracker} [data-reui-filters-group]").length)) == 2 }
end
row_menu = "#{tracker} [data-reui-filters-node='seed-4'] [data-reui-filters-segment='menu']"
center.(row_menu)
click row_menu
expect("a row's menu offers Move up") { soon.call { js(%(!!document.querySelector("[data-slot='dropdown-menu-content']:not([hidden]) [data-reui-filters-do='move-up']:not([hidden])"))) } }
click "[data-slot='dropdown-menu-content']:not([hidden]) [data-reui-filters-do='move-up']:not([hidden])"
expect("Move up puts the stars rule before the group") do
  soon.call { expression.call == "state is any of ('in-progress', 'blocked') AND repository_stars >= 100 AND (story_points between 3 and 8 OR subject contains 'migration')" }
end
focus "#{tracker} [data-reui-filters-node='seed-4'] [data-reui-filters-cell='field']"
press "Alt+ArrowDown"
js(%(void (() => { const cell = document.querySelector("#{tracker} [data-reui-filters-node='seed-4'] [data-reui-filters-cell='field']");
  cell.focus(); cell.dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", altKey: true, bubbles: true, cancelable: true })); })()))
expect("Alt with ArrowDown moves it back after the group") do
  soon.call { expression.call.end_with?("'migration') AND repository_stars >= 100") }
end
before = changes.call
click "#demo [commandfor='filters-tracker'][command='--query']"
expect("Nest two levels sets the deeper query, with no change event") do
  soon.call { count_readout.call == "4" && expression.call.include?("(state is 'blocked' OR (story_points >= 8 AND repository_branch starts with 'release/'))") && changes.call == before }
end

# The builder in its popover.
pipeline = "#filters-pipeline [data-reui-filters-segment='advanced']"
center.(pipeline)
click pipeline
expect("Advanced filter opens the builder with its four rules") do
  soon.call { panel.(pipeline) != "" && js(%(document.querySelectorAll("##{panel.(pipeline)} [data-slot='reui-filters-row']:not([data-reui-filters-group])").length)) == 4 }
end
amount = "#filters-pipeline-adv-content [data-reui-filters-node='seed-2'] [data-reui-filters-segment='value']"
click amount
expect("a cell's own popover opens inside it") { soon.call { panel.(amount) != "" } }
press "Escape"
expect("Escape closes the cell's popover and focus returns to the cell") do
  soon.call { panel.(amount) == "" && focused.call == js(%(document.querySelector(#{amount.to_json}).id)) }
end
press "Escape"
expect("a second Escape closes the builder and focus returns to Advanced filter") do
  soon.call { panel.(pipeline) == "" && focused.call == js(%(document.querySelector(#{pipeline.to_json}).id)) }
end
