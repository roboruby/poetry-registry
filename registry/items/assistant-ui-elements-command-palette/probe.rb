# frozen_string_literal: true

# The filter reads a row's label and never its key chips: a letter that
# appears only on a chip matches nothing.
palette = '[data-slot="assistant-ui-elements-command-palette"]'
rows = "#{palette} [data-slot=\"command-item\"]"

note "rows at rest", count(rows)
focus "#{palette} [data-slot=\"command-input\"]"
type "th"
wait 0.5
expect("typing th leaves the four rows whose labels hold it") { count(rows) == 4 }
2.times { press "Backspace" }
type "k"
wait 0.5
expect("typing k, a letter only the key chips carry, leaves no row") { count(rows).zero? }
