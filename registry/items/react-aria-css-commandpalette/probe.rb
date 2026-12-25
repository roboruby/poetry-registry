# frozen_string_literal: true

# What a palette shows as highlighted and the row its field names to a
# screen reader, each by the row's value: the two travel together.
lit = lambda do |scope|
  rows = %(#{scope} [data-slot="command-item"][data-highlighted]:not([hidden]))
  js(%(Array.from(document.querySelectorAll(#{rows.to_json})).map((row) => row.dataset.value)))
end
named = lambda do |scope|
  field = %(#{scope} [data-slot="command-input"])
  js(<<~JS.tr("\n", " "))
    (() => {
      const id = document.querySelector(#{field.to_json}).getAttribute("aria-activedescendant");
      return id ? document.getElementById(id).dataset.value : null;
    })()
  JS
end

# The search field's clear button, as the original's: none while the field
# is empty, a cross at the pill's end once text is typed, and a press on it
# empties the field, brings every command back and leaves focus in the field.
palette = "#react-aria-commandpalette-preview"
input = %(#{palette} [data-slot="command-input"])
clear = %(#{palette} [data-slot="command-clear"])
rows = %(#{palette} [data-slot="command-item"])

expect("the panel shown in place seats its highlight on Assign to…") { lit.(palette) == [ "assign" ] && named.(palette) == "assign" }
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
expect("with no row highlighted, the seated one neither") { lit.(palette).empty? && named.(palette).nil? }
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

# The highlight, as the original's: no row at rest, one once a query is
# typed, none again when the query is emptied, and the first or the last
# row after an arrow key from rest. The pointer moves it too.
expect("it opens with no row highlighted and the field naming none") { lit.(dialog).empty? && named.(dialog).nil? }
press "Enter"
expect("Enter with no row highlighted leaves it open") { shown.call }
type "a"
wait 0.3
note "the row a typed a highlights", lit.(dialog)
expect("a typed letter highlights one row, and the field names it") { lit.(dialog).size == 1 && named.(dialog) == lit.(dialog).first }
click %(#{dialog} [data-slot="command-clear"])
wait 0.3
expect("the clear button leaves no row highlighted") { value(%(#{dialog} [data-slot="command-input"])) == "" && lit.(dialog).empty? && named.(dialog).nil? }
press "ArrowDown"
expect("ArrowDown from rest highlights the first row") { lit.(dialog) == [ "new-file" ] && named.(dialog) == "new-file" }
type "a"
press "Backspace"
wait 0.3
expect("a query emptied by Backspace leaves none again") { lit.(dialog).empty? && named.(dialog).nil? }
press "ArrowUp"
expect("ArrowUp from rest highlights the last row") { lit.(dialog) == [ "label-remove" ] && named.(dialog) == "label-remove" }
hover %(#{dialog} [data-slot="command-item"][data-value="status"])
expect("the pointer moves the highlight to the row under it") { lit.(dialog) == [ "status" ] && named.(dialog) == "status" }

press "Escape"
wait 0.4
expect("Escape closes it") { !shown.call }
expect("and focus returns to where it was, the search field it was pressed in") { js(%(document.activeElement === document.querySelector(#{input.to_json}))) }
