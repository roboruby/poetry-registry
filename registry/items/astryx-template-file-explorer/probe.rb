# frozen_string_literal: true

# The block at rest shows the top's column, the Applications and Chrome
# Apps columns (240px each) and Component Lab.app's details, and the
# toolbar names Chrome Apps. A row sets the path to its own: a folder in
# the first column replaces the later columns and the toolbar's name, a
# file shows its details after the columns, and the last column loses its
# end rule while no file is chosen. Go back drops one entry and is
# disabled at the top; Go forward is always disabled. A view other than
# the column view stamps its toast and the column view stays chosen, by
# pointer and by arrow key; each toolbar action stamps its toast, one of
# each kind at a time. Tab reaches the rows from the toolbar, and Enter
# opens one.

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
  true
end

block = "[data-slot='astryx-template-file-explorer']"
key = "data-astryx-template-file-explorer"
# A row, a column and a file's details, by the path to them.
row = ->(*ids) { "#{block} li[#{key}-path='#{ids.to_json}']" }
button = ->(*ids) { "#{row.(*ids)} [data-slot='astryx-component-item-action']" }
column = ->(*ids) { "#{block} [#{key}-column='#{ids.to_json}']" }
detail = ->(*ids) { "#{block} [#{key}-detail='#{ids.to_json}']" }
back = "#{block} [aria-label='Go back']"
forward = "#{block} [aria-label='Go forward']"
folder = "#{block} [data-community--astryx-template-file-explorer-target='folder']"
segment = ->(value) { "#file-explorer-view [data-value='#{value}']" }
# The paths of the columns shown, in order, and of the rows marked.
shown_columns = -> { js("Array.from(document.querySelectorAll(\"#{block} [#{key}-column]\")).filter((c) => !c.hidden).map((c) => c.getAttribute('#{key}-column')).join(' ')") }
ruled = -> { js("Array.from(document.querySelectorAll(\"#{block} [#{key}-column]\")).filter((c) => !c.hidden).map((c) => c.hasAttribute('#{key}-ruled')).join(' ')") }
selected = -> { js("Array.from(document.querySelectorAll(\"#{block} li[data-selected='true']\")).map((r) => r.textContent.trim()).join(' / ')") }
shown_details = -> { js("Array.from(document.querySelectorAll(\"#{block} [#{key}-detail]\")).filter((d) => !d.hidden).map((d) => JSON.parse(d.getAttribute('#{key}-detail')).pop()).join(' ')") }
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
end_rule = ->(selector) { js("getComputedStyle(document.querySelector(#{"#{selector} [data-slot='astryx-component-section-container']".to_json})).borderInlineEndWidth") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
active = -> { js("document.activeElement && (document.activeElement.getAttribute('aria-label') || document.activeElement.textContent.trim())") }
# Focuses a control with it scrolled into view first.
focus_on = lambda do |selector|
  js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  sleep 0.2
  focus selector
end

# --- at rest ---------------------------------------------------------------

expect("the top's, Applications' and Chrome Apps' columns show") do
  soon.call { shown_columns.call == '[] ["applications"] ["applications","chrome-apps"]' }
end
expect("each column is 240px wide and ruled at its end") do
  [ column.(), column.("applications"), column.("applications", "chrome-apps") ].all? { (width.(_1) - 240).abs < 0.6 && end_rule.(_1) == "1px" }
end
expect("the path's rows are selected, their buttons aria-current") do
  selected.call == "Applications / Chrome Apps / Component Lab.app" &&
    attr(button.("applications", "chrome-apps", "component-lab"), "aria-current") == "true"
end
expect("Component Lab.app's details show alone, at least 320px wide") do
  shown_details.call == "component-lab" && width.(detail.("applications", "chrome-apps", "component-lab")) >= 320
end
expect("they name its kind and dates") do
  visible?(text: "APP Document") && visible?(text: "March 28, 2026 at 2:15 PM") && visible?(text: "Yesterday, 10:27 PM")
end
expect("the toolbar names Chrome Apps; Go back is enabled, Go forward disabled") do
  text(folder) == "Chrome Apps" && attr(back, "aria-disabled").nil? && attr(forward, "aria-disabled") == "true"
end

# --- the path ----------------------------------------------------------------

click button.("desktop")
expect("a folder in the first column replaces the later columns") { soon.call { shown_columns.call == '[] ["desktop"]' } }
expect("the toolbar names it, the file's details go, and its column, the last, loses its end rule") do
  text(folder) == "Desktop" && shown_details.call.empty? && ruled.call == "true false" && end_rule.(column.("desktop")) == "0px"
end
expect("only Desktop is selected") { selected.call == "Desktop" && attr(button.("applications"), "aria-current").nil? }
click button.("desktop", "projects")
expect("a folder in the second column opens a third") { soon.call { shown_columns.call == '[] ["desktop"] ["desktop","projects"]' && text(folder) == "Projects" } }
click button.("desktop", "projects", "readme-proj")
expect("a file shows its details after the columns, and the last column is ruled again") do
  soon.call { shown_details.call == "readme-proj" && ruled.call == "true true true" && visible?(text: "MD Document") }
end
expect("the toolbar names the file's folder") { text(folder) == "Projects" }
click button.("desktop", "screenshot1")
expect("a file in an earlier column drops the later columns and shows its own details") do
  soon.call { shown_columns.call == '[] ["desktop"]' && shown_details.call == "screenshot1" && text(folder) == "Desktop" }
end
click button.("public")
soon.call { shown_columns.call == '[] ["public"]' }
click button.("public", "drop-box")
expect("an empty folder opens no column, and the toolbar names it") do
  soon.call { text(folder) == "Drop Box" } && shown_columns.call == '[] ["public"]' && shown_details.call.empty?
end
click button.("login-screenshot")
expect("a file at the top shows its details, and the toolbar says Home") do
  soon.call { shown_details.call == "login-screenshot" } && text(folder) == "Home" && shown_columns.call == "[]" && ruled.call == "true"
end

# --- back and forward ----------------------------------------------------

click button.("applications")
soon.call { shown_columns.call == '[] ["applications"]' }
click button.("applications", "chrome-apps")
soon.call { shown_columns.call == '[] ["applications"] ["applications","chrome-apps"]' }
click button.("applications", "chrome-apps", "workchat")
soon.call { shown_details.call == "workchat" }
click back
expect("Go back drops the file: its column stays, unruled, and its folder is named") do
  soon.call { shown_details.call.empty? && shown_columns.call == '[] ["applications"] ["applications","chrome-apps"]' } &&
    ruled.call == "true true false" && text(folder) == "Chrome Apps" && selected.call == "Applications / Chrome Apps"
end
click back
expect("again: Chrome Apps' column goes") { soon.call { shown_columns.call == '[] ["applications"]' && text(folder) == "Applications" } }
click back
expect("at the top the toolbar says Home, nothing is selected, and Go back is disabled") do
  soon.call { text(folder) == "Home" && shown_columns.call == "[]" && selected.call.empty? && attr(back, "aria-disabled") == "true" }
end
js("void document.querySelector(#{back.to_json}).click()")
expect("a disabled Go back does nothing") { stays.call { text(folder) == "Home" && shown_columns.call == "[]" } }
js("void document.querySelector(#{forward.to_json}).click()")
expect("Go forward is disabled and does nothing") { attr(forward, "aria-disabled") == "true" && stays.call { text(folder) == "Home" } }

# --- the view switch -------------------------------------------------------

click segment.("grid")
expect("Grid stamps its demo toast") { soon.call { toasts.call.include?("Demo: the grid view would show here") } }
expect("and the column view stays chosen") { attr(segment.("column"), "aria-checked") == "true" && attr(segment.("grid"), "aria-checked") == "false" }
click segment.("grid")
expect("a second press replaces the toast") { soon.call { toasts.call.count("Demo: the grid view would show here") == 1 } }
click segment.("column")
expect("the column view, pressed again, stays chosen and says nothing") do
  stays.call { attr(segment.("column"), "aria-checked") == "true" && toasts.call.none? { _1.include?("column view") } }
end
focus_on.(segment.("column"))
press "ArrowLeft"
expect("ArrowLeft moves to List and stamps its toast, the column view still chosen") do
  soon.call { toasts.call.include?("Demo: the list view would show here") && active.call == "List" } &&
    attr(segment.("column"), "aria-checked") == "true" && attr(segment.("list"), "aria-checked") == "false"
end

# --- the toolbar's actions ---------------------------------------------------

{
  "Group" => "Demo: grouping options would open here",
  "Share" => "Demo: sharing would start here",
  "Tags" => "Demo: tags for the selection would open here",
  "More" => "Demo: more actions would open here",
  "Search" => "Demo: search in this folder would open here"
}.each do |label, words|
  click "#{block} [aria-label='#{label}']"
  expect("#{label} stamps its demo toast") { soon.call { toasts.call.include?(words) } }
end

# --- the keyboard ------------------------------------------------------------

focus_on.("#{block} [aria-label='Search']")
press "Tab"
expect("Tab from the toolbar reaches the first row") { soon.call { active.call == "Applications" } }
3.times { press "Tab" }
expect("Tab moves down the rows") { soon.call { active.call == "Documents" } }
press "Enter"
expect("Enter opens the folder") { soon.call { shown_columns.call == '[] ["documents"]' && text(folder) == "Documents" } }
15.times do
  break if active.call == "design-spec.pdf"

  press "Tab"
end
expect("Tab reaches the new column's rows") { soon.call { active.call == "design-spec.pdf" } }
press "Enter"
expect("and Enter chooses a file there") { soon.call { shown_details.call == "design-spec" && visible?(text: "PDF Document") } }
