# frozen_string_literal: true

# The Fruit blend trigger opens its grid on a click, on ArrowDown and on
# Enter, with focus on the chosen cell; the arrow keys move across the grid
# row by row; choosing a cell (Enter or a click) writes the trigger's label
# and the hidden field, closes the panel and gives focus back to the
# trigger; Escape closes it and gives focus back too. The deadline's radios
# are a draft that Apply chooses and Escape discards. A press on the box's
# chevron opens it as the trigger does. A host's choose event commits and
# closes; with close: false it commits and the panel stays open. A
# disabled selector opens nothing and says why on focus.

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

trigger = ->(id) { %(document.getElementById(#{id.to_json})) }
panel = ->(id) { %(document.getElementById(#{trigger.call(id)}.getAttribute("aria-controls"))) }
box = ->(id) { %(#{trigger.call(id)}.parentElement) }
open = ->(id) { js(%(#{trigger.call(id)}.getAttribute("aria-expanded") === "true" && !#{panel.call(id)}.hidden)) }
closed = ->(id) { js(%(#{trigger.call(id)}.getAttribute("aria-expanded") === "false" && #{panel.call(id)}.hidden)) }
focused = ->(id) { js(%(document.activeElement === #{trigger.call(id)})) }
shown = ->(id) { js(%(#{trigger.call(id)}.textContent.trim())) }
cell = -> { js(%(document.activeElement && document.activeElement.getAttribute("aria-label"))) }
height = ->(id) { js(%(#{box.call(id)}.getBoundingClientRect().height)) }

fruit = "astryx-complex-selector-fruit"
js(%(void (() => { window.astryxChanges = []; document.addEventListener("community--astryx-component-complex-selector:change", (event) => window.astryxChanges.push(event.detail)) })()))

expect("the trigger is a combobox named by the field's label, showing the chosen label, closed") do
  js(%(#{trigger.call(fruit)}.getAttribute("role") === "combobox" && #{trigger.call(fruit)}.labels[0].textContent.includes("Fruit blend"))) &&
    shown.call(fruit) == "Apple · Juicy" && closed.call(fruit)
end
expect("the box is a 32px input: its edge, the element corner, 280px wide") do
  js(%(((style, rect) => style.borderTopWidth === "1px" && parseFloat(style.borderTopLeftRadius) > 0 && rect.height === 32 && rect.width === 280)(getComputedStyle(#{box.call(fruit)}), #{box.call(fruit)}.getBoundingClientRect())))
end
expect("the sizes are 28 and 36px") do
  height.call("astryx-complex-selector-size-sm") == 28 && height.call("astryx-complex-selector-size-lg") == 36
end
expect("the secondary trigger has the neutral fill and no edge; the ghost none") do
  js(%(((secondary, ghost) => secondary.borderTopWidth === "0px" && secondary.backgroundColor !== "rgba(0, 0, 0, 0)" && ghost.backgroundColor === "rgba(0, 0, 0, 0)" && ghost.fontWeight === "500")(getComputedStyle(#{box.call("astryx-complex-selector-team")}), getComputedStyle(#{box.call("astryx-complex-selector-owner")}))))
end

js(%(void #{trigger.call(fruit)}.scrollIntoView({ block: "center" })))
click "##{fruit}"
expect("a click opens the panel") { soon.call { open.call(fruit) } }
expect("focus moves to the chosen cell") { soon.call { cell.call == "Apple, Juicy: Full juice" } }
expect("the panel sits 4px under the box, at its start, at least as wide") do
  soon.call do
    js(%(((b, p) => Math.abs(p.left - b.left) < 1 && Math.abs(p.top - b.bottom - 4) < 1 && p.width >= b.width)(#{box.call(fruit)}.getBoundingClientRect(), #{panel.call(fruit)}.getBoundingClientRect())))
  end
end
expect("the panel is the popover surface named by the label") do
  js(%(((p) => p.getAttribute("role") === "dialog" && p.getAttribute("aria-label") === "Fruit blend" && getComputedStyle(p).paddingTop === "12px")(#{panel.call(fruit)})))
end
expect("the chevron turns up while open") do
  soon.call { js(%(getComputedStyle(#{box.call(fruit)}.querySelector('[data-slot="astryx-component-complex-selector-chevron"]')).transform)) == "matrix(-1, 0, 0, -1, 0, 0)" }
end
shot "open"

press "ArrowRight"
expect("ArrowRight moves to the next cell") { soon.call { cell.call == "Apple, Peak: Most intense" } }
press "ArrowDown"
expect("ArrowDown moves one row down") { soon.call { cell.call == "Pear, Peak: Most intense" } }
press "Home"
expect("Home moves to the row's first cell") { soon.call { cell.call == "Pear, Crisp: Snappy bite" } }
press "ArrowRight"
press "ArrowRight"
press "ArrowRight"
press "Enter"
expect("Enter on a cell chooses it: the trigger shows its label") { soon.call { shown.call(fruit) == "Pear · Peak" } }
expect("the hidden field takes its value") { soon.call { value('input[name="fruit_blend"]') == "Pear|Peak" } }
expect("the panel closes and focus is back on the trigger") { soon.call { closed.call(fruit) && focused.call(fruit) } }
expect("the chosen cell is marked selected, the only tab stop") do
  js(%((() => { const cells = [...#{panel.call(fruit)}.querySelectorAll('[role="gridcell"]')]; const on = cells.filter((c) => c.getAttribute("aria-selected") === "true");
    return on.length === 1 && on[0].getAttribute("aria-label") === "Pear, Peak: Most intense" && cells.filter((c) => c.tabIndex === 0).length === 1 && on[0].tabIndex === 0 })()))
end
expect("a change event carried the value and the label") do
  soon.call { js(%(JSON.stringify(window.astryxChanges.at(-1)))) == %({"value":"Pear|Peak","label":"Pear · Peak"}) }
end

press "ArrowDown"
expect("ArrowDown on the focused trigger opens the panel") { soon.call { open.call(fruit) } }
expect("focus moves to the newly chosen cell") { soon.call { cell.call == "Pear, Peak: Most intense" } }
press "Escape"
expect("Escape closes the panel") { soon.call { closed.call(fruit) } }
expect("focus returns to the trigger") { soon.call { focused.call(fruit) } }
expect("Escape chose nothing") { shown.call(fruit) == "Pear · Peak" }

press "Enter"
expect("Enter on the focused trigger opens the panel") { soon.call { open.call(fruit) } }
click 'button[aria-label="Plum, Crisp: Snappy bite"]'
expect("a click on a cell chooses it and closes the panel") { soon.call { shown.call(fruit) == "Plum · Crisp" && closed.call(fruit) } }
expect("focus is back on the trigger") { soon.call { focused.call(fruit) } }

deadline = "astryx-complex-selector-deadline"
draft = ->(value) { %(#{panel.call(deadline)}.querySelector('[role="radio"][data-astryx-component-complex-selector-value="#{value}"]')) }
checked = ->(value) { js(%(#{draft.call(value)}.getAttribute("aria-checked") === "true")) }
js(%(void #{trigger.call(deadline)}.scrollIntoView({ block: "center" })))
click "##{deadline}"
expect("the deadline opens on its presets") { soon.call { open.call(deadline) && checked.call("today") } }
click '[role="radio"][data-astryx-component-complex-selector-value="next-week"]'
expect("picking a preset checks it and keeps the panel open") { soon.call { checked.call("next-week") } && stays.call { open.call(deadline) } }
expect("the trigger still shows the chosen value") { shown.call(deadline) == "Today" }
press "Escape"
expect("Escape closes the panel and focus returns") { soon.call { closed.call(deadline) && focused.call(deadline) } }
expect("closing without Apply puts the draft back") { soon.call { checked.call("today") } }
click "##{deadline}"
expect("it opens again on the chosen preset") { soon.call { open.call(deadline) && checked.call("today") } }
click '[role="radio"][data-astryx-component-complex-selector-value="end-of-month"]'
expect("the new preset is checked") { soon.call { checked.call("end-of-month") } }
click text: "Apply"
expect("Apply chooses the checked preset and closes") do
  soon.call { shown.call(deadline) == "End of month" && value('input[name="deadline"]') == "end-of-month" && closed.call(deadline) }
end
expect("focus is back on the deadline's trigger") { soon.call { focused.call(deadline) } }

destination = "astryx-complex-selector-destination"
js(%(void #{trigger.call(destination)}.scrollIntoView({ block: "center" })))
chevron = js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(#{box.call(destination)}.querySelector('[data-slot="astryx-component-complex-selector-chevron"]').getBoundingClientRect())))
@page.mouse.move(x: chevron[0], y: chevron[1])
sleep 0.15
@page.mouse.click(x: chevron[0], y: chevron[1])
expect("a press on the box's chevron opens the panel") { soon.call { open.call(destination) } }
expect("the chosen leaf is the current one") do
  js(%(#{panel.call(destination)}.querySelector('[aria-current="true"]').textContent.trim())) == "Accessibility"
end
click text: "Roadmap"
expect("a leaf chooses its path") do
  soon.call { shown.call(destination) == "/Workspace/Roadmap" && value('input[name="destination"]') == "roadmap" && closed.call(destination) }
end
expect("the chosen leaf moved") do
  js(%(#{panel.call(destination)}.querySelector('[aria-current="true"]').textContent.trim())) == "Roadmap"
end

team = "astryx-complex-selector-team"
expect("an empty selector shows its placeholder") { shown.call(team) == "Choose a team" && attr("[data-slot='astryx-component-complex-selector']:has(##{team})", "data-placeholder") }
js(%(void #{trigger.call(team)}.scrollIntoView({ block: "center" })))
click "##{team}"
expect("the secondary selector opens") { soon.call { open.call(team) } }
click text: "Engineering"
expect("choosing drops the placeholder") do
  soon.call { shown.call(team) == "Engineering" && attr("[data-slot='astryx-component-complex-selector']:has(##{team})", "data-placeholder").nil? }
end

# A host's script chooses through the choose event, from inside the panel.
owner = "astryx-complex-selector-owner"
choose = lambda do |id, detail|
  js(%(void #{panel.call(id)}.querySelector("button").dispatchEvent(new CustomEvent("community--astryx-component-complex-selector:choose", { bubbles: true, detail: #{detail.to_json} }))))
end
last_change = -> { js(%(JSON.stringify(window.astryxChanges.at(-1)))) }
current = ->(id) { js(%(#{panel.call(id)}.querySelector('[aria-current="true"]')?.textContent.trim() ?? null)) }
js(%(void #{trigger.call(owner)}.scrollIntoView({ block: "center" })))
click "##{owner}"
expect("the owner selector opens") { soon.call { open.call(owner) } }
choose.call(owner, { value: "grace", label: "Grace Hopper", close: false })
expect("a choose with close: false shows its label in the trigger") { soon.call { shown.call(owner) == "Grace Hopper" } }
expect("and writes the hidden field") { soon.call { value('input[name="owner"]') == "grace" } }
expect("and dispatches change with the value and the label") do
  soon.call { last_change.call == %({"value":"grace","label":"Grace Hopper"}) }
end
expect("and marks the choice it names") { soon.call { current.call(owner) == "Grace Hopper" } }
expect("while the panel stays open") { stays.call { open.call(owner) } }
choose.call(owner, { value: "alan", label: "Alan Turing" })
expect("a choose without close: false commits and closes") do
  soon.call { shown.call(owner) == "Alan Turing" && value('input[name="owner"]') == "alan" && closed.call(owner) }
end
expect("with its change event") { soon.call { last_change.call == %({"value":"alan","label":"Alan Turing"}) } }
expect("and focus back on the owner's trigger") { soon.call { focused.call(owner) } }

region = "astryx-complex-selector-region"
expect("the disabled trigger keeps its tab stop and has no panel") do
  attr("##{region}", "aria-disabled") == "true" && attr("##{region}", "aria-controls").nil? && js(%(#{trigger.call(region)}.tabIndex)) == 0
end
expect("its hidden field is disabled") { js(%(document.querySelector('input[name="region"]').disabled)) }
js(%(void #{trigger.call(region)}.scrollIntoView({ block: "center" })))
sleep 0.2
click "##{region}"
expect("a click on a disabled selector opens nothing") { stays.call { attr("##{region}", "aria-expanded") == "false" } }
@page.mouse.move(x: 4, y: 4)
js(%(void #{trigger.call(region)}.blur()))
js(%(void #{trigger.call(region)}.scrollIntoView({ block: "center" })))
sleep 0.2
focus "##{region}"
reason_open = lambda do
  js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => !tip.hidden && tip.textContent.includes("You need the Editor role"))))
end
describes = lambda do
  js(%((#{trigger.call(region)}.getAttribute("aria-describedby") || "").split(" ").some((id) => (document.getElementById(id)?.textContent ?? "").includes("You need the Editor role"))))
end
expect("the reason shows while the trigger has focus") { soon.call { reason_open.call } }
expect("the box is the tooltip's trigger, above which the reason sits") do
  js(%(((b, tip) => tip.bottom <= b.top + 1)(#{box.call(region)}.getBoundingClientRect(), Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).find((t) => !t.hidden).getBoundingClientRect()))) &&
    attr("[data-slot='tooltip-trigger']:has(> ##{region})", "class").to_s.include?("astryx-component-complex-selector-box")
end
expect("the reason describes the trigger") { describes.call }
press "ArrowDown"
press "Enter"
expect("neither does the keyboard") { stays.call { attr("##{region}", "aria-expanded") == "false" } }
js(%(void #{trigger.call(region)}.blur()))
expect("the reason closes with focus gone") { soon.call { !reason_open.call } }
expect("the trigger is still described by the reason") { describes.call }

# value_content: the trigger reads the clause a choice carries, from a click,
# from Apply and from a choose event; the change event keeps the label.
js(%(void (() => { window.astryxComplexClause = []; document.addEventListener("community--astryx-component-complex-selector:change", (event) => { window.astryxComplexClause.push(event.detail); }); })()))
clause_changes = -> { js("window.astryxComplexClause") }
priority = "astryx-complex-selector-priority"
js(%(void #{trigger.call(priority)}.scrollIntoView({ block: "center" })))
wait 0.2
expect("the server draws the clause") { shown.call(priority) == "Priority is Urgent" }
click "##{priority}"
expect("the panel opens") { soon.call { open.call(priority) } }
js(%(void #{panel.call(priority)}.querySelector('[data-astryx-component-complex-selector-value="low"]').click()))
expect("a click shows the clause, not the label") { soon.call { shown.call(priority) == "Priority is Low" && closed.call(priority) } }
expect("the hidden field posts the value, the change event carries the choice's own label") do
  value('input[name="priority"]') == "low" && clause_changes.call.last == { "value" => "low", "label" => "Low" }
end
due = "astryx-complex-selector-due"
js(%(void #{trigger.call(due)}.scrollIntoView({ block: "center" })))
wait 0.2
expect("a draft's clause waits for Apply: the trigger reads Due today") { shown.call(due) == "Due today" }
click "##{due}"
expect("the draft panel opens") { soon.call { open.call(due) } }
js(%(void #{panel.call(due)}.querySelector('[role="radio"][data-astryx-component-complex-selector-value="next-week"]').click()))
expect("picking a preset does not change the trigger") { stays.call { shown.call(due) == "Due today" } }
click text: "Apply"
expect("Apply shows the clause of the checked preset") { soon.call { shown.call(due) == "Due next week" && closed.call(due) } }
expect("and posts its value, the change event keeping the label") do
  value('input[name="due"]') == "next-week" && clause_changes.call.last == { "value" => "next-week", "label" => "Next week" }
end
click "##{due}"
expect("the panel opens again") { soon.call { open.call(due) } }
choose.call(due, { value: "end-of-month", label: "End of month", value_content: "Due Dec 31", close: false })
expect("a choose event's value_content shows in the trigger, the panel staying open") { soon.call { shown.call(due) == "Due Dec 31" && open.call(due) } }
press "Escape"
shot "value-content"
