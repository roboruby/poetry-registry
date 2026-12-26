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

# Polls until the block holds or about three seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

# Rows that open. The folders table renders Documents open; a chevron
# shows or hides the rows under its row, by pointer and by keyboard. The
# tree column keeps the original's measures: a chevron 8px in, 16px wide
# with a 3px stroke, the words 20px on, 16px more a level, and a row with
# no chevron keeps the room of one. The stripes and the last row's missing
# rule follow the rows that show, never the hidden ones.
folders = "#react-aria-css-table-folders"
shown = lambda do
  js(%(Array.from(document.querySelectorAll("#{folders} tbody tr")).filter((row) => !row.hidden).map((row) => row.dataset.value).join(" ")))
end
tree = lambda do |value|
  js(<<~JS)
    (() => {
      const row = document.querySelector('#{folders} tr[data-value="#{value}"]');
      const edge = row.querySelector('[data-slot="data-table-tree-cell"]').closest("td").getBoundingClientRect().left;
      const toggle = row.querySelector('[data-slot="data-table-toggle"]');
      const glyph = toggle && toggle.querySelector("svg");
      return { words: row.querySelector('[data-slot="data-table-tree-label"]').getBoundingClientRect().left - edge,
               chevron: toggle && toggle.getBoundingClientRect().left - edge,
               size: glyph && glyph.getBoundingClientRect().width, stroke: glyph && getComputedStyle(glyph).strokeWidth,
               turn: glyph && getComputedStyle(glyph).rotate, expanded: toggle && toggle.getAttribute("aria-expanded"),
               own: toggle && getComputedStyle(toggle).color === getComputedStyle(row).color,
               striped: getComputedStyle(row).backgroundColor !== "rgba(0, 0, 0, 0)",
               ruled: getComputedStyle(row.lastElementChild).borderBottomWidth !== "0px",
               ring: getComputedStyle(row).outlineStyle };
    })()
  JS
end

expect("the folders table renders Documents open, the rows under Project and Photos hidden") { shown.call == "documents project photos" }
expect("a parent's chevron sits 8px into the tree column, 16px wide with a 3px stroke, its words 20px on") do
  state = tree.call("documents")
  state["chevron"] == 8 && state["size"] == 16 && state["stroke"] == "3px" && state["words"] == 28
end
expect("an open row's chevron is a quarter turn, a closed row's is not") do
  tree.call("documents")["turn"] == "90deg" && tree.call("photos")["turn"] == "none"
end
expect("one level down, Project sits 16px further in") { tree.call("project")["chevron"] == 24 && tree.call("project")["words"] == 44 }
expect("the stripes count the rows that show: Project is the second, Photos the third") do
  tree.call("project")["striped"] && !tree.call("photos")["striped"] && !tree.call("documents")["striped"]
end
expect("Photos is the last row that shows and draws no rule under it, though hidden rows follow it") do
  !tree.call("photos")["ruled"] && tree.call("project")["ruled"]
end
click %(#{folders} tr[data-value="project"] [data-slot="data-table-toggle"])
expect("a press on Project's chevron shows the two rows under it and turns the chevron") do
  soon.call { shown.call == "documents project weekly-report budget photos" && tree.call("project")["turn"] == "90deg" }
end
expect("a row with no chevron keeps the room of one: Budget's words start 60px in") do
  state = tree.call("budget")
  state["chevron"].nil? && state["words"] == 60
end
focus %(#{folders} tr[data-value="documents"] [data-slot="data-table-toggle"])
press "Enter"
expect("Enter on Documents' chevron closes it and hides every row under it, however deep") do
  soon.call { shown.call == "documents photos" && tree.call("documents")["expanded"] == "false" && tree.call("documents")["turn"] == "none" }
end
expect("the stripes follow: Photos is now the second row that shows") { tree.call("photos")["striped"] }
expect("the row whose chevron holds keyboard focus wears the row ring") { tree.call("documents")["ring"] == "solid" }
press " "
expect("Space opens it again, with Project still open under it") do
  soon.call { shown.call == "documents project weekly-report budget photos" && tree.call("documents")["expanded"] == "true" }
end
click %(#{folders} tr[data-value="photos"] [data-slot="data-table-toggle"])
expect("a press on Photos' chevron opens it, and Image 2, now the last row that shows, takes the missing rule") do
  soon.call { shown.call.end_with?("photos image-1 image-2") && tree.call("photos")["ruled"] && !tree.call("image-2")["ruled"] }
end
click text: "Photos"
wait 0.3
expect("a press on the Photos row selects it, and its chevron takes the selected row's own colour") do
  box.call("Photos")["selected"] && tree.call("photos")["own"]
end

# Columns a person sizes: the documents table. Each handle draws the
# original's hairline, 1px by 32px in a grey of its own, the same under
# the pointer. A drag with the real mouse sizes the column and the hairline
# is 2px of the primary while held; the arrow keys step 10px, Home and End
# go to the bounds, Enter and a double click put the page's width back.
handle = ->(column) { %([data-slot="table-resizer"][data-column="#{column}"]) }
token = lambda do |name|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("i");
      swatch.style.backgroundColor = "var(#{name})";
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).backgroundColor;
      swatch.remove();
      return colour;
    })()
  JS
end
sized = lambda do |column|
  js(<<~JS)
    (() => {
      const handle = document.querySelector(#{handle.call(column).to_json});
      const strip = getComputedStyle(handle);
      const line = getComputedStyle(handle, "::after");
      return { width: handle.closest("th").getBoundingClientRect().width, held: handle.hasAttribute("data-resizing"),
               cursor: strip.cursor, line: line.width, tall: line.height, colour: line.backgroundColor,
               ring: [strip.outlineStyle, strip.outlineWidth, strip.outlineOffset, strip.outlineColor].join(" "),
               keyboard: handle.matches(":focus-visible") };
    })()
  JS
end
spot = lambda do |column|
  js(<<~JS)
    (() => {
      const handle = document.querySelector(#{handle.call(column).to_json});
      handle.scrollIntoView({ block: "center" });
      const box = handle.getBoundingClientRect();
      return [box.x + box.width / 2, box.y + box.height / 2];
    })()
  JS
end
js(%(void (() => { window.tableResizes = []; document.addEventListener("poetry:table:resize", (event) => window.tableResizes.push(event.detail)); })()))

primary = token.call("--primary")
ring = token.call("--ring")
rest = sized.call("file")
expect("a handle draws a hairline 1px by 32px in a grey of its own, under an ew-resize cursor") do
  rest["line"] == "1px" && rest["tall"] == "32px" && rest["cursor"] == "ew-resize" &&
    ![ ring, primary, token.call("--border") ].include?(rest["colour"])
end
expect("Date Modified, kept out of the sizing, has no handle") { count('[data-slot="table-resizer"]') == 2 }
x, y = spot.call("file")
@page.mouse.move(x: x, y: y)
sleep 0.2
expect("the hairline keeps its colour under the pointer, as the original's does") { sized.call("file")["colour"] == rest["colour"] }
@page.mouse.down
expect("a press holds the handle, and its hairline is 2px of the primary") do
  soon.call do
    state = sized.call("file")
    state["held"] && state["line"] == "2px" && state["colour"] == primary
  end
end
@page.mouse.move(x: x - (rest["width"] - 200), y: y, steps: 8)
expect("a drag with the mouse toward the start narrows File Name to 200px") { soon.call { (sized.call("file")["width"] - 200).abs <= 1 } }
@page.mouse.up
expect("letting go ends the hold and the hairline is 1px again") do
  soon.call { !sized.call("file")["held"] && sized.call("file")["line"] == "1px" }
end
expect("the resize event names the column and every sized column's width") do
  detail = js("window.tableResizes.at(-1)")
  detail && detail["column"] == "file" && (detail["width"] - 200).abs <= 1 && detail["widths"].keys.sort == %w[file size]
end
expect("the long name no longer fits: it stays on one line and is cut with an ellipsis") do
  js(<<~JS)
    (() => {
      const cell = Array.from(document.querySelectorAll('[data-slot="table-cell"]')).find((each) => each.textContent.includes("2022 Roadmap"));
      const style = getComputedStyle(cell);
      return style.whiteSpace === "nowrap" && style.textOverflow === "ellipsis" && cell.scrollWidth > cell.clientWidth &&
        cell.getBoundingClientRect().height < 40;
    })()
  JS
end
size = sized.call("size")["width"]
focus handle.call("size")
press "ArrowRight"
expect("ArrowRight on the Size handle widens its column 10px") { soon.call { (sized.call("size")["width"] - (size + 10)).abs <= 1 } }
expect("the handle that holds keyboard focus shows it: the hairline in the ring colour, a 2px ring drawn inside the strip") do
  state = sized.call("size")
  state["keyboard"] && state["colour"] == ring && state["ring"] == "solid 2px -2px #{ring}"
end
press "ArrowLeft"
expect("ArrowLeft narrows it back") { soon.call { (sized.call("size")["width"] - size).abs <= 1 } }
focus handle.call("file")
press "End"
expect("End takes File Name to its widest, the 500px its column names") { soon.call { (sized.call("file")["width"] - 500).abs <= 1 } }
press "Home"
expect("Home takes it to the narrowest, 48px") { soon.call { (sized.call("file")["width"] - 48).abs <= 1 } }
press "Enter"
expect("Enter puts back the width the page gave it") { soon.call { (sized.call("file")["width"] - rest["width"]).abs <= 1 } }
press "Home"
x, y = spot.call("file")
@page.mouse.click(x: x, y: y)
@page.mouse.click(x: x, y: y, count: 2)
expect("a double click on the handle puts the page's width back too") { soon.call { (sized.call("file")["width"] - rest["width"]).abs <= 1 } }
