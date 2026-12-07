# frozen_string_literal: true

# The search field's clear button, as the original's: none while the field
# is empty, a cross at the field's end once text is typed, and a press on it
# empties the field, brings every command back and leaves focus in the field.
palette = "#react-aria-tailwind-commandpalette-preview"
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
