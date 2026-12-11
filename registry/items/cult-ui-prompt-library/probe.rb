# frozen_string_literal: true

# The demo's library, driven the way a person would: open it, search,
# choose rows by click and by Enter, preview a row's prompt, make a custom
# prompt in the dialog and close it all with Escape.
trigger = "[data-cult-ui-prompt-library-trigger]"
panel = '[data-slot="popover-content"]'
row = ->(id) { %([data-cult-ui-prompt-library-item][data-value="#{id}"]) }
shown_rows = -> { count("[data-cult-ui-prompt-library-item]") }
open_preview = -> { js(%(Array.from(document.querySelectorAll('[data-slot="hover-card-content"][data-open]')).map((card) => card.innerText).join(" | "))) }
input = '[data-slot="command-input"]'

js(<<~JS.tr("\n", " "))
  (() => {
    window.probeCopied = [];
    window.probeSelected = [];
    window.probeCreated = [];
    Object.defineProperty(navigator, "clipboard", { configurable: true, value: { writeText: (text) => { window.probeCopied.push(text); return Promise.resolve(); } } });
    document.addEventListener("community--cult-ui-prompt-library:select", (event) => window.probeSelected.push(event.detail));
    document.addEventListener("community--cult-ui-prompt-library:create", (event) => window.probeCreated.push(event.detail.prompt));
    return true;
  })()
JS

# Room above the trigger, so the list opens upward as it does with space.
js(%(document.body.style.paddingTop = "420px"))
click trigger
expect("the trigger opens the list") { visible?(panel) && attr(trigger, "aria-expanded") == "true" }
expect("the list opens above the trigger") do
  js(%((() => { const panel = document.querySelector('#{panel}').getBoundingClientRect(); const trigger = document.querySelector('#{trigger}').getBoundingClientRect(); return panel.bottom <= trigger.top + 1 && Math.abs(panel.left - trigger.left) < 2; })()))
end
expect("focus lands in the search box") { js("document.activeElement.matches('#{input}')") }
expect("the Custom group is hidden until a prompt is made") { !visible?(text: "Custom") }

type "zzz"
expect("a query that matches nothing says so") { visible?(text: "No prompts found.") && shown_rows.call.zero? }
3.times { press "Backspace" }
expect("clearing it brings the five rows back") { shown_rows.call == 5 }
type "tests"
expect("a query filters to the one row") { shown_rows.call == 1 && visible?(row.call("write-tests")) }
10.times { press "Backspace" }

click text: "Explain Code"
expect("a click copies the row's prompt") { js("window.probeCopied.length") == 1 && js("window.probeCopied[0]").start_with?("Please explain this code in detail:\n- What does each part do?") }
expect("and dispatches the choice") { js("window.probeSelected.map((p) => [p.id, p.title, p.category].join('|'))") == [ "explain-code|Explain Code|Development" ] }
expect("and closes the list") { !visible?(panel) }
expect("with focus back on the trigger") { js("document.activeElement.matches('#{trigger}')") }

click trigger
expect("the row last chosen wears the selected state") { attr(row.call("explain-code"), "data-state") == "selected" && attr(row.call("code-review"), "data-state") == "idle" }
press "ArrowDown"
expect("the arrow moves the highlight and opens that row's preview") do
  attr(row.call("explain-code"), "data-highlighted") && open_preview.call.include?("key concepts being used")
end
press "ArrowDown"
press "Enter"
expect("Enter on the highlighted row copies it and closes") do
  js("window.probeSelected.map((p) => p.id)") == [ "explain-code", "refactor" ] && js("window.probeCopied[1]").include?("Reduce complexity and duplication") && !visible?(panel)
end
click trigger
expect("only the row chosen last is marked") do
  attr(row.call("refactor"), "data-state") == "selected" && attr(row.call("explain-code"), "data-state") == "idle"
end

hover text: "Write Tests"
wait 0.6
expect("resting on a row previews its prompt") { open_preview.call.include?("Cover all public methods and functions") }
expect("the preview shows the category") { open_preview.call.include?("Category: Testing") }
expect("the preview opens to the list's right") do
  js(%((() => { const card = Array.from(document.querySelectorAll('[data-slot="hover-card-content"][data-open]')).pop().getBoundingClientRect(); return card.left >= document.querySelector('#{panel}').getBoundingClientRect().right; })()))
end
shot "open-with-preview"
hover "p"
wait 0.4
expect("leaving the row closes the preview") { open_preview.call.empty? }

click text: "New Prompt"
expect("New Prompt closes the list and opens the dialog") { !visible?(panel) && js("document.querySelector('dialog').open") }
expect("focus is in the Title field") { js("document.activeElement.name") == "prompt[title]" }
shot "dialog"
click text: "Create"
expect("Create with empty fields adds nothing") { js("document.querySelector('dialog').open") && js("window.probeCreated.length").zero? }
focus '[name="prompt[title]"]'
type "Release Notes"
focus '[name="prompt[description]"]'
type "Draft notes for a release"
click text: "Create"
expect("Create without the prompt text adds nothing") { js("document.querySelector('dialog').open") && js("window.probeCreated.length").zero? }
focus '[name="prompt[prompt]"]'
type "Write release notes for this change."
focus '[name="prompt[category]"]'
type "Writing"
click text: "Create"
expect("Create closes the dialog and dispatches the new prompt") do
  !js("document.querySelector('dialog').open") && js("window.probeCreated.map((p) => [p.title, p.category, p.isCustom].join('|'))") == [ "Release Notes|Writing|true" ]
end
expect("focus returns to the trigger") { js("document.activeElement.matches('#{trigger}')") }

click trigger
made = %([data-cult-ui-prompt-library-item][data-value^="custom-"])
expect("the new row is in the list under Custom") { visible?(made) && visible?(text: "Custom") && attr(made, "data-state") == "idle" }
hover text: "Release Notes"
wait 0.6
expect("its preview carries the prompt and marks it as custom") do
  open_preview.call.include?("Write release notes for this change.") && open_preview.call.include?("Custom prompt") && open_preview.call.include?("Category: Writing")
end
hover "p"
wait 0.4
click made
expect("choosing the new row copies its prompt") { js("window.probeCopied.slice(-1)[0]") == "Write release notes for this change." }

click trigger
focus input
press "Escape"
expect("Escape closes the list and returns focus to the trigger") { !visible?(panel) && js("document.activeElement.matches('#{trigger}')") }

click trigger
click text: "New Prompt"
focus '[name="prompt[title]"]'
type "Draft"
press "Escape"
expect("Escape closes the dialog") { !js("document.querySelector('dialog').open") }
expect("and empties its form") { js("document.querySelector('[name=\"prompt[title]\"]').value") == "" }
