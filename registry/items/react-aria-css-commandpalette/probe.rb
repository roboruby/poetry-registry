# frozen_string_literal: true

# The search field's clear button, as the original's: none while the field
# is empty, a cross at the pill's end once text is typed, and a press on it
# empties the field, brings every command back and leaves focus in the field.
palette = "#react-aria-commandpalette-preview"
input = %(#{palette} [data-slot="command-input"])
clear = %(#{palette} [data-slot="command-clear"])
rows = %(#{palette} [data-slot="command-item"])

expect("no clear button while the field is empty") { !visible?(clear) }
focus input
type "assign"
wait 0.3
expect("typing assign leaves its two commands") { count(rows) == 2 }
expect("and shows the clear button, named Clear search") { visible?(clear) && attr(clear, "aria-label") == "Clear search" }
click clear
wait 0.3
expect("a press on it empties the field") { value(input) == "" }
expect("and brings all eight commands back") { count(rows) == 8 }
expect("focus stays in the field") { js(%(document.activeElement === document.querySelector(#{input.to_json}))) }
expect("the clear button hides again") { !visible?(clear) }

# Cmd+J (Ctrl+J elsewhere) only opens the palette, as the original's does:
# pressed again while it is open, it leaves it open. It works from inside
# a text field too, and Escape gives focus back to where it was. The
# chord is typed with Meta held down.
dialog = %(dialog[data-slot="dialog-content"])
shown = -> { js(%(document.querySelector(#{dialog.to_json}).open)) }
cmd_j = lambda do
  @page.keyboard.type([ :meta, "j" ])
  sleep 0.4
end

expect("the palette starts closed") { !shown.call }
cmd_j.call
expect("Cmd+J opens it") { shown.call }
expect("with focus in its search field") { active.include?("command-input") }
cmd_j.call
expect("Cmd+J again leaves it open") { shown.call }
press "Escape"
wait 0.4
expect("Escape closes it") { !shown.call }
expect("and focus returns to where it was, the search field it was pressed in") { js(%(document.activeElement === document.querySelector(#{input.to_json}))) }
