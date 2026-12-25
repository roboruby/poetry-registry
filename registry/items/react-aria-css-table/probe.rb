# frozen_string_literal: true

# A press anywhere on a row toggles its selection, as the original's does:
# the data table's rows through select_on_row_click:, the Files table's
# through the port's controller. A selected data table row turns solid, its
# box inverted.
box = lambda do |name|
  js(<<~JS)
    (() => {
      const row = Array.from(document.querySelectorAll('[data-slot="table-body"] > [data-slot="table-row"]'))
        .find((each) => each.textContent.includes(#{name.to_json}));
      const check = row.querySelector('[role="checkbox"]');
      return { checked: check.getAttribute("aria-checked"), selected: row.hasAttribute("data-selected"),
               row: getComputedStyle(row).backgroundColor, box: getComputedStyle(check).backgroundColor };
    })()
  JS
end

expect("Charizard starts unselected") { box.call("Charizard")["checked"] == "false" }
click text: "Charizard"
wait 0.3
expect("a press on its row checks its box and selects the row") do
  state = box.call("Charizard")
  state["checked"] == "true" && state["selected"]
end
expect("the selected row's box inverts against the row") do
  state = box.call("Charizard")
  state["row"] != state["box"]
end
click text: "Charizard"
wait 0.3
expect("a second press clears it") { box.call("Charizard")["checked"] == "false" && !box.call("Charizard")["selected"] }
expect("Games starts unselected") { box.call("Games")["checked"] == "false" }
click text: "Games"
wait 0.3
expect("a press on the Games row checks its box") { box.call("Games")["checked"] == "true" }

# Keyboard focus. A row is no focus stop, so it wears the original's row
# ring (2px, drawn inside the row) while a control in it holds keyboard
# focus; a selected row's ring takes the row's text colour, 4px in.
ring = lambda do |name|
  js(<<~JS)
    (() => {
      const row = Array.from(document.querySelectorAll('[data-slot="table-body"] > [data-slot="table-row"]'))
        .find((each) => each.textContent.includes(#{name.to_json}));
      const style = getComputedStyle(row);
      const focused = document.activeElement;
      return { held: row.contains(focused), keyboard: row.contains(focused) && focused.matches(":focus-visible"),
               style: style.outlineStyle, width: style.outlineWidth, offset: style.outlineOffset,
               color: style.outlineColor, text: style.color };
    })()
  JS
end

focus '[data-slot="data-table-sort"]', nth: 2
press "Tab"
expect("Tab from the last sort link reaches the box in Bulbasaur's row") { ring.call("Bulbasaur")["keyboard"] }
expect("the row that holds keyboard focus wears a 2px ring drawn inside it") do
  state = ring.call("Bulbasaur")
  state["style"] == "solid" && state["width"] == "2px" && state["offset"] == "-2px"
end
expect("no other row wears the ring") { %w[Charizard Pikachu Squirtle Games].all? { ring.call(_1)["style"] == "none" } }
press "Tab"
expect("the ring follows focus to the next row") do
  ring.call("Bulbasaur")["style"] == "none" && ring.call("Charizard")["style"] == "solid"
end
press " "
wait 0.3
expect("Space on the box selects the row, and its ring takes the row's text colour, 4px in") do
  state = ring.call("Charizard")
  box.call("Charizard")["selected"] && state["style"] == "solid" && state["offset"] == "-4px" && state["color"] == state["text"]
end
press " "
wait 0.3
expect("Space again clears the row and the ring steps back out") do
  state = ring.call("Charizard")
  !box.call("Charizard")["selected"] && state["offset"] == "-2px"
end
click '[data-slot="data-table-select-row"]', nth: 2
wait 0.3
expect("a pointer press on a row's box focuses it and rings no row") do
  state = ring.call("Pikachu")
  state["held"] && !state["keyboard"] && state["style"] == "none"
end

# The empty state: poetry_data_table's empty row is the original's centred
# italic line, in a table that keeps the original's 100px floor.
empty = js(<<~JS)
  (() => {
    const cell = Array.from(document.querySelectorAll('[data-slot="table-cell"]'))
      .find((each) => each.textContent.trim() === "No results found.");
    const style = getComputedStyle(cell);
    return { style: style.fontStyle, align: style.textAlign, columns: cell.colSpan,
             height: cell.closest("table").getBoundingClientRect().height };
  })()
JS
expect("the empty state is one centred italic line across the columns") do
  empty["style"] == "italic" && empty["align"] == "center" && empty["columns"] == 3
end
expect("an empty table keeps the original's 100px floor") { empty["height"].round == 100 }
