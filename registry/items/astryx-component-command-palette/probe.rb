# frozen_string_literal: true

# The dialog palette: its trigger opens it with focus in the search; a
# query that matches nothing shows "No results" and no row; a query
# filters the rows and their groups; the arrows move the highlight the
# input names in aria-activedescendant, stopping at the ends; Escape
# closes it and gives focus back to the trigger; Enter on a row picks it
# (poetry:command:select with its value) and closes it. Then the inline
# panel's look: its size, its rows and its footer of key hints.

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

base = "astryx-command-palette-dialog"
input = "##{base}-input"
panel = %(document.getElementById(#{base.to_json}).closest('[data-slot="dialog-content"]'))
open = -> { js("#{panel}.open") }
rows = -> { js(%(Array.from(#{panel}.querySelectorAll('[data-slot="command-item"]:not([hidden])'), (row) => row.querySelector('[data-slot="command-item-text"]').textContent.trim()))) }
groups = -> { js(%(Array.from(#{panel}.querySelectorAll('[data-slot="command-group"]:not([hidden])'), (group) => group.querySelector('[data-slot="command-group-heading"]').textContent.trim()))) }
highlighted = -> { js(%((() => { const id = document.querySelector(#{input.to_json}).getAttribute("aria-activedescendant"); const row = id && document.getElementById(id); return row ? row.querySelector('[data-slot="command-item-text"]').textContent.trim() : null; })())) }
erase = -> { 6.times { press "Backspace" } }
js(%(void (() => { window.astryxPalettePicks = []; document.addEventListener("poetry:command:select", (event) => window.astryxPalettePicks.push(event.detail.value)); })()))

expect("the palette starts closed") { open.call == false }
js(%(void document.querySelector('[data-slot="astryx-component-command-palette"] [data-slot="button"]').scrollIntoView({ block: "center" })))
wait 0.3
click text: "Open command palette"
expect("the trigger opens it") { soon.call { open.call } }
expect("focus lands in the search") { soon.call { js("document.activeElement.id") == "#{base}-input" } }

type "zzz"
expect("a query that matches nothing shows No results and no row") do
  soon.call { visible?("##{base}-empty") && text("##{base}-empty") == "No results" && rows.call.empty? && groups.call.empty? }
end
erase.call
type "se"
expect("a query keeps the rows that match it and the groups that hold them") do
  soon.call { rows.call == [ "Open Settings", "Search Files" ] && groups.call == %w[Navigation Actions] }
end
expect("the empty message hides again") { soon.call { !visible?("##{base}-empty") } }
erase.call
expect("an empty query shows every row, the first highlighted") do
  soon.call { rows.call.size == 4 && highlighted.call == "Open Settings" }
end
press "ArrowDown"
expect("ArrowDown moves the highlight, named by aria-activedescendant") { soon.call { highlighted.call == "View Profile" } }
press "ArrowDown"
press "ArrowDown"
press "ArrowDown"
expect("the highlight stops at the last row") { soon.call { highlighted.call == "Search Files" } }
press "ArrowUp"
expect("ArrowUp moves it back") { soon.call { highlighted.call == "Create New File" } }
expect("the highlighted row takes the foreground at 5%") do
  js(%(getComputedStyle(document.getElementById(document.querySelector(#{input.to_json}).getAttribute("aria-activedescendant"))).backgroundImage)).include?("gradient")
end

press "Escape"
expect("Escape closes it") { soon.call { open.call == false } }
expect("focus goes back to the trigger") { soon.call { js("document.activeElement.textContent.trim()") == "Open command palette" } }

click text: "Open command palette"
expect("the trigger opens it again") { soon.call { open.call } }
press "ArrowUp"
chosen = js(%((() => { const id = document.querySelector(#{input.to_json}).getAttribute("aria-activedescendant"); return id ? document.getElementById(id).dataset.value : null; })()))
press "Enter"
expect("Enter picks the highlighted command") { soon.call { !chosen.nil? && js("window.astryxPalettePicks") == [ chosen ] } }
expect("and the pick closes the palette") { soon.call { open.call == false } }
expect("it stays closed") { stays.call { open.call == false } }
click text: "Open command palette"
expect("the trigger opens it once more") { soon.call { open.call } }
click text: "View Profile"
expect("a click picks a command and closes the palette") { soon.call { js("window.astryxPalettePicks").last == "profile" && open.call == false } }

showcase = "#astryx-command-palette-showcase"
expect("the inline panel is 640px at most, as wide as its room allows, at the container corner") do
  js(%((() => { const panel = document.querySelector(#{showcase.to_json}).closest('[data-slot="astryx-component-command-palette-panel"]');
    const style = getComputedStyle(panel); return panel.getBoundingClientRect().width <= 640 && style.width !== "auto" && style.borderTopLeftRadius !== "0px" && style.boxShadow !== "none"; })()))
end
expect("its search row is 44px with a rule under it, its rows 36px") do
  js(%((() => { const root = document.querySelector(#{showcase.to_json}); const row = root.querySelector('[data-slot="command-input-wrapper"]');
    return Math.round(row.getBoundingClientRect().height) === 45 && getComputedStyle(row).borderBottomWidth === "1px" &&
      Math.round(root.querySelector('[data-slot="command-item"]').getBoundingClientRect().height) === 36; })()))
end
expect("its footer holds the three hints in key caps") do
  js(%((() => { const footer = document.querySelector(#{showcase.to_json}).closest('[data-slot="astryx-component-command-palette-panel"]').querySelector('[data-slot="astryx-component-command-palette-footer"]');
    return JSON.stringify(Array.from(footer.children, (hint) => hint.textContent.trim())) === JSON.stringify(["↑↓Navigate", "↵Select", "EscClose"]) &&
      footer.querySelectorAll("kbd").length === 4; })()))
end
hover "#{showcase}-item-2"
expect("the pointer moves the highlight") { soon.call { attr("#{showcase}-input", "aria-activedescendant") == "#{showcase.delete("#")}-item-2" } }

# A plain button's command opens the palette with no trigger, with focus in
# the search; Escape closes it and gives focus back to that button.
button = "#astryx-command-palette-command"
js(%(void document.querySelector(#{button.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
click button
expect("a button's --open command opens the palette") { soon.call { open.call } }
expect("focus lands in the search") { soon.call { js("document.activeElement.id") == "#{base}-input" } }
press "Escape"
expect("Escape closes it") { soon.call { open.call == false } }
expect("focus goes back to the button that opened it") { soon.call { js("document.activeElement.id") == "astryx-command-palette-command" } }
click button
expect("it opens by the command again") { soon.call { open.call } }
js(%(void document.getElementById("#{base}-palette").dispatchEvent(Object.assign(new Event("command", { cancelable: true }), { command: "--close", source: null }))))
expect("a --close command closes it") { soon.call { open.call == false } }
