# frozen_string_literal: true

# The search field draws its glass, and Poetry's command controller rides
# beside the item's own on its wrapper, with the input a combobox over the
# list. With motion on: focused and left empty, the four layers bud off the
# field's end as droplets (the core's droplet value apart, the text's room
# narrowed, the droplets in the tab order). A query that matches nothing
# melts them back in and opens the field on its no-results message. Emptied,
# the glass shuts and the droplets come out again. "n" completes to Notes
# (its layer named after it), lists the three best rows, the first
# highlighted, with every layer that answered as a chip, and the field
# grows down into them. ArrowDown moves the highlight, Enter chooses (the
# action event names the row and its layer) and the field empties, the last
# rows staying in the glass as a picture until it has shut. Tab takes the
# completion; Escape empties the field and keeps the focus in it. A chip
# looks in its layer alone (its chip in the field, rows without their layer),
# Backspace in the empty field lets it go, and a droplet does the same as a
# chip.
root = "#glass-search"
input = %(#glass-search [data-slot="command-input"])
field = %(document.querySelector('#glass-search [data-slot="liquid-glass-search-field"]'))
list = %(document.querySelector('#glass-search [data-slot="liquid-glass-search-list"]'))
rows = -> { js(%{Array.from(#{list}.querySelectorAll('[data-slot="command-item"]')).map((row) => row.querySelector('[data-slot="command-item-text"]').textContent)}) }
lit = -> { js(%{(() => { const row = #{list}.querySelector('[data-highlighted]'); return row ? row.querySelector('[data-slot="command-item-text"]').textContent : null; })()}) }
chips = lambda do
  js(%{(() => { const box = document.querySelector('#glass-search [data-slot="liquid-glass-search-chips"]'); return box.hidden ? [] : Array.from(box.querySelectorAll('[data-slot="liquid-glass-search-chip"]:not([hidden])')).map((chip) => chip.textContent.trim()); })()})
end
drops = -> { js(%{Array.from(document.querySelectorAll('#glass-search [data-slot="liquid-glass-search-drop"]:not([hidden])')).map((drop) => [drop.getAttribute("aria-label"), drop.tabIndex])}) }
apart = -> { js(%{[document.querySelector("#{root}").hasAttribute("data-apart"), #{field}.getAttribute("data-community--liquid-glass-liquid-glass-droplet-value")]}) }
height = -> { js("#{field}.offsetHeight") }
state = -> { attr(root, "data-state") }
focused = -> { js(%{document.activeElement === document.querySelector('#{input}')}) }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# Empties the field from the keyboard.
empty = lambda do
  js(%{document.querySelector('#{input}').select()})
  press "Backspace"
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%{void document.querySelector("#{root}").scrollIntoView({ block: "center" })})
wait 0.3
# The action event, kept for the checks below.
js(%{(() => { window.searched = []; document.querySelector("#{root}").addEventListener("community--liquid-glass-search:action", (event) => window.searched.push(event.detail)); return true; })()})

expect("the wrapper carries Poetry's command controller (filter off) and the item's own") do
  attr(root, "data-controller").split == %w[poetry--core--command community--liquid-glass-search] &&
    attr(root, "data-poetry--core--command-filter-value") == "false"
end
expect("the input is a combobox named Search that controls the list, a listbox") do
  attr(input, "role") == "combobox" && attr(input, "aria-label") == "Search" &&
    js(%{document.getElementById(document.querySelector('#{input}').getAttribute("aria-controls")).getAttribute("role")}) == "listbox"
end
expect("the field draws its glass: marked ready, its canvas first and holding pixels") do
  within.call(8) { js("#{field}.hasAttribute('data-liquid-glass-ready')") } &&
    js(%{#{field}.firstElementChild.dataset.slot === "liquid-glass-liquid-glass-canvas"}) &&
    within.call(3) do
      js(%{(() => { const canvas = #{field}.firstElementChild; const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data; let count = 0; for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++; return count > 2000; })()})
    end
end
expect("at rest the field is closed, 48 px tall, its four droplets in and out of the tab order") do
  state.call == "closed" && height.call == 48 && apart.call == [ false, "merged" ] &&
    drops.call == [ [ "Apps", -1 ], [ "Files", -1 ], [ "People", -1 ], [ "Actions", -1 ] ]
end

focus input
expect("focused and left empty, the layers bud off its end as droplets") do
  within.call(5) { apart.call == [ true, "apart" ] } && drops.call.all? { |_, tab| tab.zero? }
end
expect("the droplets land: each fully out, and the text's room narrowed for them") do
  within.call(3) do
    js(%{Array.from(document.querySelectorAll('#glass-search [data-slot="liquid-glass-search-drop"]')).every((drop) => parseFloat(drop.style.getPropertyValue("--liquid-glass-drop-out")) > 0.95)}) &&
      js(%{getComputedStyle(document.querySelector('#glass-search [data-slot="liquid-glass-search-row"]')).paddingRight}) == "232px"
  end
end
shot "droplets"

type "zq"
expect("a query that matches nothing melts the droplets back in") { apart.call == [ false, "merged" ] }
expect("and the field opens on its no-results message, with no rows") do
  within.call(3) { state.call == "open" && visible?(%(#glass-search [data-slot="liquid-glass-search-empty"])) } &&
    rows.call.empty? && attr(input, "aria-expanded") == "true" && text(%(#glass-search [data-slot="liquid-glass-search-empty"])) == "No results"
end
expect("the field grows down to hold it") { within.call(3) { height.call > 90 } }
note("height with no results", height.call)

empty.call
expect("emptied, the field shuts and the droplets come out again") do
  within.call(3) { state.call == "closed" && height.call == 48 } && within.call(5) { apart.call == [ true, "apart" ] }
end

type "n"
expect("n completes to Notes: the rest of the word over the text, and its layer") do
  text(%(#glass-search [data-slot="liquid-glass-search-rest"])) == "otes" &&
    js(%{document.querySelector('#glass-search [data-slot="liquid-glass-search-origin"]').textContent}) == " — Apps"
end
expect("the three best rows are listed, the first highlighted and the input's active descendant") do
  rows.call == [ "Notes", "Nawawi forty hadith.pdf", "New note" ] && lit.call == "Notes" &&
    attr(input, "aria-activedescendant") == js(%{#{list}.querySelector('[data-highlighted]').id})
end
expect("every layer that answered lines up as a chip") { chips.call == %w[Apps Files People Actions] }
expect("the best match's icon sits at the field's end") { visible?(%(#glass-search [data-slot="liquid-glass-search-best"] svg)) }
expect("the field grows down into the rows") do
  within.call(4) { height.call == 48 + js(%{document.querySelector('#glass-search [data-slot="liquid-glass-search-body"]').offsetHeight}) && height.call > 200 }
end
note("height with three rows", height.call)
shot "results"

press "ArrowDown"
expect("ArrowDown moves the highlight to the second row") { lit.call == "Nawawi forty hadith.pdf" }
press "Enter"
expect("Enter chooses it: the action names the row and its layer") do
  within.call(1) { js("window.searched.length") == 1 } &&
    js("window.searched[0]").values_at("value", "layer", "layerLabel") == [ "Nawawi forty hadith.pdf", "files", "Files" ]
end
expect("and the field empties, the last rows staying in the glass as a picture as it shuts") do
  value(input) == "" && state.call == "closed" &&
    js(%{document.querySelector("#{root}").hasAttribute("data-leaving") && document.querySelectorAll('#glass-search [data-slot="liquid-glass-search-picture"]').length === 3})
end
expect("once shut, the picture goes") do
  within.call(4) { height.call == 48 && !js(%{document.querySelector("#{root}").hasAttribute("data-leaving")}) }
end

type "n"
press "Tab"
expect("Tab takes the completion, and the rows follow the whole word") do
  value(input) == "Notes" && within.call(1) { rows.call == [ "Notes", "Friday khutbah notes.md" ] } && chips.call == %w[Apps Files]
end
expect("and the focus stays in the field") { focused.call }
press "Escape"
expect("Escape empties the field and keeps the focus in it") do
  value(input) == "" && within.call(1) { state.call == "closed" } && focused.call
end

type "m"
click %(#glass-search [data-slot="liquid-glass-search-chip"][data-layer="apps"])
expect("the Apps chip looks in Apps alone: its chip in the field, its rows without their layer") do
  attr(root, "data-chosen") == "" && visible?(%(#glass-search [data-slot="liquid-glass-search-chosen"][data-layer="apps"])) &&
    within.call(1) { rows.call == [ "Maps", "Prayer times", "Qibla" ] } && chips.call.empty? &&
    !visible?(%(#glass-search [data-slot="command-item"] [data-slot="liquid-glass-search-source"]))
end
expect("the focus went back to the text") { focused.call }
press "Backspace"
press "Backspace"
expect("Backspace in the empty field lets the layer go") do
  attr(root, "data-chosen").nil? && !visible?(%(#glass-search [data-slot="liquid-glass-search-chosen"][data-layer="apps"])) &&
    within.call(1) { state.call == "closed" }
end

expect("the droplets come out again") { within.call(5) { apart.call == [ true, "apart" ] } }
wait 0.6
click %(#glass-search [data-slot="liquid-glass-search-drop"][data-layer="people"])
expect("the People droplet looks in People alone and lists what it has") do
  attr(root, "data-chosen") == "" && visible?(%(#glass-search [data-slot="liquid-glass-search-chosen"][data-layer="people"])) &&
    within.call(1) { rows.call == [ "Bilal ibn Rabah", "Muadh ibn Jabal", "Musab ibn Umayr" ] } && lit.call == "Bilal ibn Rabah"
end
expect("the droplets melt back in, and the text keeps the focus") { apart.call == [ false, "merged" ] && focused.call }
expect("the field grows down into People's rows") { within.call(4) { height.call > 150 } }
expect("the highlight never scrolls the field's own line out of the glass") do
  js(%{document.querySelector('#glass-search [data-slot="liquid-glass-search-clip"]').scrollTop}).zero? &&
    js(%{Math.round(document.querySelector('#glass-search [data-slot="liquid-glass-search-row"]').getBoundingClientRect().top - document.querySelector('#glass-search [data-slot="liquid-glass-search-clip"]').getBoundingClientRect().top)}).zero?
end
shot "people"
press "Escape"
expect("Escape lets the layer go and the field shuts") do
  attr(root, "data-chosen").nil? && within.call(4) { state.call == "closed" && height.call == 48 } && focused.call
end
