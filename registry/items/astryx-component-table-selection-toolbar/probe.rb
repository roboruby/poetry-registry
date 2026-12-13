# frozen_string_literal: true

# The bar shows while rows of its table are selected: hidden with none,
# "1 selected" with one, "5 selected" after select-all. Its polite status
# speaks the new count but not on load, and nothing when the selection
# clears. Unselect All and a Delete that commands the table clear every box
# and hide the bar; Export shows its toast; Tab reaches the buttons and the
# arrows move across them. The floating bar sticks to the top of its
# scrolling region.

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

prefix = "astryx-component-table-selection-toolbar"
table = "##{prefix}-bulk"
root = "##{prefix}-bulk-bar"
bar = "#{root} [data-slot='#{prefix}-bar']"
count = "#{root} [data-slot='#{prefix}-count']"
status = "#{root} [data-slot='#{prefix}-status']"
all_box = "#{table} thead [data-astryx-component-table-select-all]"
row_of = ->(key) { "#{table} tbody > tr[data-key='#{key}']" }
box_of = ->(key) { "#{row_of.(key)} [data-astryx-component-table-select]" }
shown = ->(selector) { js("(() => { const e = document.querySelector(#{selector.to_json}); return !!e && !e.hidden && e.getClientRects().length > 0; })()") }
spoken = -> { js("document.querySelector(#{status.to_json}).textContent.trim()") }
focused = -> { js("(document.activeElement.getAttribute('aria-label') || document.activeElement.innerText || '').trim()") }
js(%(void document.querySelector(#{table.to_json}).scrollIntoView({ block: "center" })))
wait 0.3

expect("one row selected at load shows the bar with its count") do
  shown.(bar) && text(count) == "1 selected" && attr(root, "data-selected-count") == "1"
end
expect("the toolbar is named Bulk actions and holds Export, Delete, the count and Unselect All") do
  js(%((() => { const t = document.querySelector(#{"#{root} [role='toolbar']".to_json});
    return t.getAttribute("aria-label") === "Bulk actions" && [...t.querySelectorAll("button")].map((b) => b.textContent.trim()).join("|") === "Export|Delete|Unselect All"; })()))
end
expect("the count is not spoken on load") { stays.call { spoken.call == "" } }

click box_of.("1")
expect("unselecting the only row hides the bar") { soon.call { !shown.(bar) } }
expect("nothing is spoken when the selection clears") { spoken.call == "" }

click box_of.("2")
expect("selecting a row shows the bar with 1 selected") { soon.call { shown.(bar) && text(count) == "1 selected" } }
expect("the status speaks 1 selected") { soon.call { spoken.call == "1 selected" } }

click all_box
expect("select-all gives 5 selected") { soon.call { text(count) == "5 selected" && attr(root, "data-selected-count") == "5" } }
expect("the status speaks the latest count, 5 selected") { soon.call { spoken.call == "5 selected" } }

js(%(void [...document.querySelectorAll(#{"#{root} button".to_json})].find((b) => b.textContent.trim() === "Unselect All").click()))
expect("Unselect All clears every box, the heading's too, and hides the bar") do
  soon.call do
    !shown.(bar) && attr(all_box, "aria-checked") == "false" && (1..5).all? { |key| attr(row_of.(key.to_s), "aria-selected").nil? }
  end
end
expect("clearing speaks nothing") { spoken.call == "" }

click all_box
expect("select-all shows the bar again") { soon.call { shown.(bar) && text(count) == "5 selected" } }
js(%(void [...document.querySelectorAll(#{"#{root} button".to_json})].find((b) => b.textContent.trim() === "Delete").click()))
expect("Delete in the start content clears the selection and hides the bar") do
  soon.call { !shown.(bar) && attr(all_box, "aria-checked") == "false" && attr(table, "data-selected-count") == "0" }
end

click box_of.("3")
expect("a row selected again shows the bar") { soon.call { shown.(bar) && text(count) == "1 selected" } }
js(%(void [...document.querySelectorAll(#{"#{root} button".to_json})].find((b) => b.textContent.trim() === "Export").click()))
expect("Export shows its demo toast") do
  soon.call { js(%(!!Array.from(document.querySelectorAll('[data-slot="toaster"] [data-slot="toast"]')).find((t) => t.textContent.includes("Demo: the selected rows would be exported here")))) }
end
expect("Export leaves the selection as it was") { text(count) == "1 selected" }

# Tab from a button placed before the bar reaches its first button; the arrows cross the rest.
js(%(void (() => { document.getElementById("#{prefix}-probe-before")?.remove();
  const button = document.createElement("button"); button.id = "#{prefix}-probe-before"; button.textContent = "Before";
  const holder = document.querySelector(#{root.to_json}); holder.parentElement.insertBefore(button, holder);
  button.scrollIntoView({ block: "center" }); button.focus(); })()))
wait 0.3
press "Tab"
expect("Tab reaches Export") { soon.call { focused.call == "Export" } }
press "ArrowRight"
expect("ArrowRight moves to Delete") { soon.call { focused.call == "Delete" } }
press "ArrowRight"
expect("then to Unselect All") { soon.call { focused.call == "Unselect All" } }
press "Enter"
expect("Enter on Unselect All clears the selection") { soon.call { !shown.(bar) && attr(table, "data-selected-count") == "0" } }

floating = "##{prefix}-floating"
float_root = "##{prefix}-floating-bar"
region = "[aria-label='Floating bulk actions example']"
expect("the floating bar starts shown with 1 selected") { shown.("#{float_root} [data-slot='#{prefix}-bar']") && text("#{float_root} [data-slot='#{prefix}-count']") == "1 selected" }
js(%(void document.querySelector(#{region.to_json}).scrollIntoView({ block: "center" })))
js(%(void (document.querySelector(#{region.to_json}).scrollTop = 220)))
wait 0.3
expect("the floating bar sticks to the top of its scrolling region") do
  js(%((() => { const box = document.querySelector(#{region.to_json}).getBoundingClientRect(); const bar = document.querySelector(#{float_root.to_json}).getBoundingClientRect();
    return bar.top >= box.top && bar.top - box.top < 40 && bar.bottom > bar.top; })()))
end
js(%(void [...document.querySelectorAll(#{"#{float_root} button".to_json})].find((b) => b.textContent.trim() === "Unselect All").click()))
expect("its Unselect All clears the long table and hides the bar") do
  soon.call { !shown.("#{float_root} [data-slot='#{prefix}-bar']") && attr(floating, "data-selected-count") == "0" }
end
shot "selected"
