# frozen_string_literal: true

# The demo's comboboxes, driven the way a person would. First a query the
# create-new combobox matches nothing of: the list offers to create it, a
# click creates and picks it (create, then change), and Enter creates the
# next. Then the default combobox: a query that matches nothing says so,
# a click picks Astro (one change, the list closes), the keyboard opens it
# and Escape closes it back on the trigger, each open and close a toggle.
# The controlled combobox follows its select on the page and writes it; a
# script's write to the value moves the default one with no event. Every
# state that follows an event is polled until it holds.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Brings a trigger to the middle of the window before it is pressed.
centre = ->(selector) { js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }))) && wait(0.2) }
open_list = ->(id) { "##{id}-content[data-open]" }
shown = ->(id) { js(%(Array.from(document.querySelectorAll('##{id}-list [data-slot="combobox-item"]:not([hidden])')).map((item) => item.textContent.trim()))) }
label = ->(id) { text(%(##{id} [data-slot="combobox-value"])) }
root = ->(id) { %(document.getElementById("#{id}").closest('[data-slot="kibo-ui-combobox"]')) }
focused = -> { js("document.activeElement?.id") }

js(<<~JS)
  (() => {
    window.kiboUiCombobox = [];
    for (const name of ["change", "create", "toggle"]) {
      document.addEventListener(`community--kibo-ui-combobox:${name}`, (event) =>
        window.kiboUiCombobox.push([event.target.querySelector('[data-slot="combobox-trigger"]').id, name, event.detail.value ?? event.detail.open]));
    }
    return true;
  })()
JS
events = -> { js("window.kiboUiCombobox") }
since = ->(mark) { events.call.drop(mark) }

create = "kibo-ui-combobox-create"
centre.call("##{create}")
click "##{create}"
expect("the create-new list opens with its six frameworks and the search box takes focus") do
  soon.call { visible?(open_list.call(create)) && shown.call(create).size == 6 && focused.call == "#{create}-input" }
end
expect("the search box and the trigger read the original's words") do
  attr("##{create}-input", "placeholder") == "Search framework..." && label.call(create) == "Select framework..."
end
type "Solid"
expect("a query that matches nothing offers to create it, the list's one option, highlighted") do
  soon.call { shown.call(create) == [ "Create new framework: \"Solid\"" ] }
end
expect("in place of the empty words") { !visible?(text: "No framework found.") }
expect("and the create row is the highlighted option the search box points at") do
  attr("##{create}-input", "aria-activedescendant") == "#{create}-create" && attr("##{create}-create", "data-highlighted") == ""
end
mark = events.call.size
click text: "Create new framework: \"Solid\""
expect("a click creates Solid: the trigger reads it and the list closes") do
  soon.call { label.call(create) == "Solid" && !visible?(open_list.call(create)) }
end
expect("it dispatched create, then change, with Solid") do
  soon.call { since.call(mark).reject { it[1] == "toggle" } == [ [ create, "create", "Solid" ], [ create, "change", "Solid" ] ] }
end
expect("focus is back on the trigger") { soon.call { focused.call == create } }
expect("the form's select holds Solid") { value("##{create}-native") == "Solid" }

click "##{create}"
expect("Solid has joined the list, chosen, and no create row shows") do
  soon.call { shown.call(create) == %w[Next.js SvelteKit Nuxt.js Remix Astro Vite Solid] } &&
    attr(%(##{create}-list [data-value="Solid"]), "aria-selected") == "true"
end
type "sol"
expect("a query an entry matches shows that entry and no create row") { soon.call { shown.call(create) == %w[Solid] } }
3.times { press "Backspace" }
type "Qwik"
expect("Qwik matches nothing and is offered") { soon.call { shown.call(create) == [ "Create new framework: \"Qwik\"" ] } }
mark = events.call.size
press "Enter"
expect("Enter creates Qwik and picks it") do
  soon.call { label.call(create) == "Qwik" && !visible?(open_list.call(create)) } &&
    soon.call { since.call(mark).reject { it[1] == "toggle" } == [ [ create, "create", "Qwik" ], [ create, "change", "Qwik" ] ] }
end

default = "kibo-ui-combobox-default"
centre.call("##{default}")
mark = events.call.size
click "##{default}"
expect("the default list opens with the first framework highlighted") do
  soon.call { visible?(open_list.call(default)) && attr("##{default}-input", "aria-activedescendant") == attr(%(##{default}-list [data-value="next.js"]), "id") }
end
expect("as wide as its trigger") do
  js(%((() => [document.getElementById("#{default}").getBoundingClientRect().width, document.getElementById("#{default}-content").getBoundingClientRect().width])())).then { (it[0] - it[1]).abs < 1 }
end
expect("its entries carry no check") do
  js(%(Array.from(document.querySelectorAll('##{default}-list [data-slot="combobox-item-indicator"]')).every((check) => getComputedStyle(check).display === "none")))
end
type "zzz"
expect("a query that matches nothing says No framework found.") do
  soon.call { visible?(text: "No framework found.") && shown.call(default).empty? }
end
3.times { press "Backspace" }
expect("clearing it brings the six back") { soon.call { shown.call(default).size == 6 } }
type "astr"
expect("a query finds Astro by its label") { soon.call { shown.call(default) == %w[Astro] } }
click text: "Astro"
expect("a click on Astro picks it and closes the list") do
  soon.call { label.call(default) == "Astro" && !visible?(open_list.call(default)) }
end
expect("change fired once, with astro, between an open and a close toggle") do
  soon.call { since.call(mark) == [ [ default, "toggle", true ], [ default, "change", "astro" ], [ default, "toggle", false ] ] }
end

mark = events.call.size
focus "##{default}"
press "ArrowDown"
expect("ArrowDown on the trigger opens the list with Astro highlighted") do
  soon.call { visible?(open_list.call(default)) && attr("##{default}-input", "aria-activedescendant") == attr(%(##{default}-list [data-value="astro"]), "id") }
end
press "ArrowDown"
press "Escape"
expect("Escape closes it, back on the trigger, Astro still chosen") do
  soon.call { !visible?(open_list.call(default)) && focused.call == default } && label.call(default) == "Astro"
end
expect("and no change: an open and a close toggle only") do
  soon.call { since.call(mark) == [ [ default, "toggle", true ], [ default, "toggle", false ] ] }
end

controlled = "kibo-ui-combobox-controlled"
field = '[data-kibo-ui-combobox-for="kibo-ui-combobox-controlled"] select'
expect("the controlled combobox opens on its first plant") { label.call(controlled) == "Monstera Deliciosa (Swiss Cheese Plant)" }
mark = events.call.size
js(%((() => { const select = document.querySelector('#{field}'); select.value = "ficus-lyrata"; select.dispatchEvent(new Event("input", { bubbles: true })); select.dispatchEvent(new Event("change", { bubbles: true })); return true; })()))
expect("choosing Ficus in the page's select moves the combobox to it") do
  soon.call { label.call(controlled) == "Ficus Lyrata (Fiddle Leaf Fig)" && js(%(#{root.call(controlled)}.getAttribute("data-community--kibo-ui-combobox-value-value"))) == "ficus-lyrata" }
end
expect("with no change event") do
  sleep 0.3
  since.call(mark).empty?
end
centre.call("##{controlled}")
click "##{controlled}"
soon.call { visible?(open_list.call(controlled)) }
click text: "Calathea Orbifolia (Prayer Plant)"
expect("a pick in the combobox writes the page's select") { soon.call { value(field) == "calathea-orbifolia" } }
expect("and dispatches change with it") do
  soon.call { since.call(mark).reject { it[1] == "toggle" } == [ [ controlled, "change", "calathea-orbifolia" ] ] }
end

mark = events.call.size
js(%((() => { #{root.call(default)}.setAttribute("data-community--kibo-ui-combobox-value-value", "vite"); return true; })()))
expect("a script's write to the value moves the default combobox to Vite") { soon.call { label.call(default) == "Vite" } }
expect("with no event") do
  sleep 0.3
  since.call(mark).empty?
end
