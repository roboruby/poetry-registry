# frozen_string_literal: true

# The demo's manager, driven the way a person would: open it, search,
# toggle rows by click and by Enter, preview a row's full text, make a
# custom instruction in the dialog and close it all with Escape.
trigger = "[data-cult-ui-ai-instructions-trigger]"
panel = '[data-slot="popover-content"]'
disc = '[data-slot="cult-ui-ai-instructions-count"]'
row = ->(id) { %([data-cult-ui-ai-instructions-item][data-value="#{id}"]) }
shown_rows = -> { count("[data-cult-ui-ai-instructions-item]") }
open_preview = -> { js(%(Array.from(document.querySelectorAll('[data-slot="hover-card-content"][data-open]')).map((card) => card.innerText).join(" | "))) }
input = '[data-slot="command-input"]'

js(<<~JS.tr("\n", " "))
  (() => {
    window.probeChanges = [];
    window.probeCreated = [];
    document.addEventListener("community--cult-ui-ai-instructions:change", (event) => window.probeChanges.push(event.detail.value.join(",")));
    document.addEventListener("community--cult-ui-ai-instructions:create", (event) => window.probeCreated.push(event.detail.instruction));
    return true;
  })()
JS

expect("the disc counts the one active instruction") { text(disc) == "1" }
note("the trigger's name from its words", text(trigger))

click trigger
expect("the trigger opens the list") { visible?(panel) && attr(trigger, "aria-expanded") == "true" }
expect("the list opens above the trigger") do
  js(%((() => { const panel = document.querySelector('#{panel}').getBoundingClientRect(); const trigger = document.querySelector('#{trigger}').getBoundingClientRect(); return panel.bottom <= trigger.top + 1 && Math.abs(panel.left - trigger.left) < 2; })()))
end
expect("focus lands in the search box") { js("document.activeElement.matches('#{input}')") }

type "zzz"
expect("a query that matches nothing says so") { visible?(text: "No instructions found.") && shown_rows.call.zero? }
3.times { press "Backspace" }
expect("clearing it brings the five rows back") { shown_rows.call == 5 }
type "typescript"
expect("a query filters to the one row") { shown_rows.call == 1 && visible?(row.call("typescript")) }
10.times { press "Backspace" }

click text: "Include Code Examples"
expect("a click turns the row on") { attr(row.call("code-examples"), "data-state") == "active" && attr(row.call("code-examples"), "aria-checked") == "true" }
expect("the disc reads 2 and the list stays open") { text(disc) == "2" && visible?(panel) }
expect("the row's square fills") do
  js(%(getComputedStyle(document.querySelector('#{row.call("code-examples")} [data-slot="cult-ui-ai-instructions-checkbox"]')).backgroundColor !== "rgba(0, 0, 0, 0)"))
end
click text: "Include Code Examples"
expect("a second click turns it off") { attr(row.call("code-examples"), "data-state") == "inactive" && text(disc) == "1" }

press "ArrowDown"
expect("the arrow moves the highlight and opens that row's preview") do
  attr(row.call("explain-reasoning"), "data-highlighted") && open_preview.call.include?("Before providing a solution")
end
press "Enter"
expect("Enter turns the highlighted row on") { attr(row.call("explain-reasoning"), "data-state") == "active" && text(disc) == "2" }
press "Enter"
expect("and off again") { attr(row.call("explain-reasoning"), "data-state") == "inactive" && text(disc) == "1" }
expect("each toggle dispatched the active ids") { js("window.probeChanges") == [ "concise,code-examples", "concise", "concise,explain-reasoning", "concise" ] }

hover text: "Prefer TypeScript"
note("the preview open 0.2 s after the pointer rests", open_preview.call)
wait 0.6
expect("resting on a row previews its full text") { open_preview.call.include?("Write all code examples in TypeScript") }
expect("the preview opens to the list's right") do
  js(%((() => { const card = Array.from(document.querySelectorAll('[data-slot="hover-card-content"][data-open]')).pop().getBoundingClientRect(); return card.left >= document.querySelector('#{panel}').getBoundingClientRect().right; })()))
end
shot "open-with-preview"
hover "p"
wait 0.4
expect("leaving the row closes the preview") { open_preview.call.empty? }

click text: "New Instruction"
expect("New Instruction closes the list and opens the dialog") { !visible?(panel) && js("document.querySelector('dialog').open") }
expect("focus is in the Title field") { js("document.activeElement.name") == "instruction[title]" }
shot "dialog"
click text: "Create"
expect("Create with empty fields adds nothing") { js("document.querySelector('dialog').open") && js("window.probeCreated.length").zero? }
focus '[name="instruction[title]"]'
type "Use Metric Units"
focus '[name="instruction[description]"]'
type "Give measurements in SI units"
focus '[name="instruction[content]"]'
type "Use meters, kilograms and liters."
click text: "Create"
expect("Create closes the dialog and dispatches the new instruction") do
  !js("document.querySelector('dialog').open") && js("window.probeCreated.map((instruction) => instruction.title)") == [ "Use Metric Units" ]
end
expect("focus returns to the trigger") { js("document.activeElement.matches('#{trigger}')") }

click trigger
made = %([data-cult-ui-ai-instructions-item][data-value^="custom-"])
expect("the new row is in the list, not active") { visible?(made) && attr(made, "data-state") == "inactive" && text(disc) == "1" }
hover text: "Use Metric Units"
wait 0.6
expect("its preview marks it as custom") { open_preview.call.include?("Custom instruction") && open_preview.call.include?("Use meters, kilograms and liters.") }
hover "p"
wait 0.4

focus input
press "Escape"
expect("Escape closes the list and returns focus to the trigger") { !visible?(panel) && js("document.activeElement.matches('#{trigger}')") }

click trigger
click text: "New Instruction"
focus '[name="instruction[title]"]'
type "Draft"
press "Escape"
expect("Escape closes the dialog") { !js("document.querySelector('dialog').open") }
expect("and empties its form") { js("document.querySelector('[name=\"instruction[title]\"]').value") == "" }
