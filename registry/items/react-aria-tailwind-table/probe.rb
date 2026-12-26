# frozen_string_literal: true

# A press anywhere on a row toggles its selection, as the original's does:
# the data table's rows through select_on_row_click:, the Files table's
# through the port's controller. A disabled row stays as it is.
box = lambda do |name|
  js(<<~JS)
    (() => {
      const row = Array.from(document.querySelectorAll('[data-slot="table-body"] > [data-slot="table-row"]'))
        .find((each) => each.textContent.includes(#{name.to_json}));
      const check = row.querySelector('[role="checkbox"]');
      return { checked: check.getAttribute("aria-checked"), selected: row.hasAttribute("data-selected") };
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
click text: "Charizard"
wait 0.3
expect("a second press clears it") { box.call("Charizard")["checked"] == "false" && !box.call("Charizard")["selected"] }
expect("Games starts unselected") { box.call("Games")["checked"] == "false" }
click text: "Games"
wait 0.3
expect("a press on the Games row checks its box") { box.call("Games")["checked"] == "true" }
click text: "pagefile.sys"
wait 0.3
expect("a press on the disabled pagefile.sys row leaves it unchecked") { box.call("pagefile.sys")["checked"] == "false" }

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
# tree column keeps the original's measures: it starts 4px in, a chevron
# is 18px in the muted text colour with 4px beside it, a level is 16px,
# and a row with no chevron keeps 20px for one. The last row that shows
# draws no rule under it, whatever hidden rows follow.
folders = "#react-aria-tailwind-table-folders"
shown = lambda do
  js(%(Array.from(document.querySelectorAll("#{folders} tbody tr")).filter((row) => !row.hidden).map((row) => row.dataset.value).join(" ")))
end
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
tree = lambda do |value|
  js(<<~JS)
    (() => {
      const row = document.querySelector('#{folders} tr[data-value="#{value}"]');
      const edge = row.querySelector('[data-slot="data-table-tree-cell"]').closest("td").getBoundingClientRect().left;
      const toggle = row.querySelector('[data-slot="data-table-toggle"]');
      const glyph = toggle && toggle.querySelector("svg");
      return { words: row.querySelector('[data-slot="data-table-tree-label"]').getBoundingClientRect().left - edge,
               chevron: toggle && toggle.getBoundingClientRect().left - edge,
               size: glyph && glyph.getBoundingClientRect().width, colour: toggle && getComputedStyle(toggle).color,
               turn: glyph && getComputedStyle(glyph).rotate, expanded: toggle && toggle.getAttribute("aria-expanded"),
               ruled: getComputedStyle(row.lastElementChild).borderBottomWidth !== "0px",
               ring: toggle && [getComputedStyle(toggle).outlineStyle, getComputedStyle(toggle).outlineWidth, getComputedStyle(toggle).outlineOffset].join(" ") };
    })()
  JS
end

expect("the folders table renders Documents open, the rows under Project and Photos hidden") { shown.call == "documents project photos" }
expect("a parent's chevron sits 4px into the tree column, 18px wide in the muted text colour, its words 22px on") do
  state = tree.call("documents")
  state["chevron"] == 4 && state["size"] == 18 && state["colour"] == token.call("--muted-foreground") && state["words"] == 26
end
expect("an open row's chevron is a quarter turn, a closed row's is not") do
  tree.call("documents")["turn"] == "90deg" && tree.call("photos")["turn"] == "none"
end
expect("one level down, Project sits 16px further in") { tree.call("project")["chevron"] == 20 && tree.call("project")["words"] == 42 }
expect("Photos is the last row that shows and draws no rule under it, though hidden rows follow it") do
  !tree.call("photos")["ruled"] && tree.call("project")["ruled"]
end
click %(#{folders} tr[data-value="project"] [data-slot="data-table-toggle"])
expect("a press on Project's chevron shows the two rows under it and turns the chevron") do
  soon.call { shown.call == "documents project weekly-report budget photos" && tree.call("project")["turn"] == "90deg" }
end
expect("a row with no chevron keeps 20px for one: Budget's words start 56px in") do
  state = tree.call("budget")
  state["chevron"].nil? && state["words"] == 56
end
focus %(#{folders} tr[data-value="documents"] [data-slot="data-table-toggle"])
press "Enter"
expect("Enter on Documents' chevron closes it and hides every row under it, however deep") do
  soon.call { shown.call == "documents photos" && tree.call("documents")["expanded"] == "false" && tree.call("documents")["turn"] == "none" }
end
expect("the chevron that holds keyboard focus is ringed, 2px round it") { tree.call("documents")["ring"] == "solid 2px 2px" }
press " "
expect("Space opens it again, with Project still open under it") do
  soon.call { shown.call == "documents project weekly-report budget photos" && tree.call("documents")["expanded"] == "true" }
end
click %(#{folders} tr[data-value="photos"] [data-slot="data-table-toggle"])
expect("a press on Photos' chevron opens it, and Image 2, now the last row that shows, takes the missing rule") do
  soon.call { shown.call.end_with?("photos image-1 image-2") && tree.call("photos")["ruled"] && !tree.call("image-2")["ruled"] }
end

# Columns a person sizes: every column of the three tables ends in a real
# handle. Its bar is the original's, 1px by 20px in the ring colour, the
# same under the pointer. A drag with the real mouse sizes the column and
# the bar is 2px of the primary while held; the arrow keys step 10px, Home
# goes to the narrowest, Enter and a double click put the page's width
# back. The Files table's handles sit in its pinned header.
handle = ->(column) { %([data-slot="table-resizer"][data-column="#{column}"]) }
sized = lambda do |column|
  js(<<~JS)
    (() => {
      const handle = document.querySelector(#{handle.call(column).to_json});
      const head = handle.closest("th");
      const strip = getComputedStyle(handle);
      const line = getComputedStyle(handle, "::after");
      return { width: head.getBoundingClientRect().width, held: handle.hasAttribute("data-resizing"),
               cursor: strip.cursor, line: line.width, tall: line.height, colour: line.backgroundColor,
               drawn: getComputedStyle(head, "::after").content,
               ring: [strip.outlineStyle, strip.outlineWidth, strip.outlineOffset, strip.outlineColor].join(" "),
               shadow: strip.boxShadow, keyboard: handle.matches(":focus-visible") };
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
rest = sized.call("type")
expect("every column of the three tables ends in a handle") { count('[data-slot="table-resizer"]') == 9 }
expect("a handle draws the original's bar, 1px by 20px in the ring colour, under a col-resize cursor") do
  rest["line"] == "1px" && rest["tall"] == "20px" && rest["colour"] == ring && rest["cursor"] == "col-resize"
end
expect("a header that holds a handle draws no bar of its own") { rest["drawn"] == "none" }
x, y = spot.call("type")
@page.mouse.move(x: x, y: y)
sleep 0.2
expect("the bar keeps its colour under the pointer, as the original's does") { sized.call("type")["colour"] == ring }
@page.mouse.down
expect("a press holds the handle, and its bar is 2px of the primary") do
  soon.call do
    state = sized.call("type")
    state["held"] && state["line"] == "2px" && state["colour"] == primary
  end
end
@page.mouse.move(x: x + 80, y: y, steps: 8)
expect("a drag with the mouse toward the end widens Type by 80px") { soon.call { (sized.call("type")["width"] - (rest["width"] + 80)).abs <= 1 } }
@page.mouse.up
expect("letting go ends the hold and the bar is 1px again") do
  soon.call { !sized.call("type")["held"] && sized.call("type")["line"] == "1px" }
end
expect("the resize event names the column and every sized column's width") do
  detail = js("window.tableResizes.at(-1)")
  detail && detail["column"] == "type" && (detail["width"] - (rest["width"] + 80)).abs <= 1 && detail["widths"].keys.sort == %w[date name type]
end
name = sized.call("name")["width"]
focus handle.call("name")
press "ArrowLeft"
expect("ArrowLeft on the Name handle narrows its column 10px") { soon.call { (sized.call("name")["width"] - (name - 10)).abs <= 1 } }
expect("the handle that holds keyboard focus wears the port's 2px ring, drawn inside the strip, and no second one") do
  state = sized.call("name")
  state["keyboard"] && state["ring"] == "solid 2px -2px #{ring}" && state["shadow"] == "none"
end
press "ArrowRight"
expect("ArrowRight widens it back") { soon.call { (sized.call("name")["width"] - name).abs <= 1 } }
press "Home"
expect("Home takes it to the narrowest, 48px, and a name that no longer fits is cut with an ellipsis") do
  soon.call { (sized.call("name")["width"] - 48).abs <= 1 } && js(<<~JS)
    (() => {
      const cell = Array.from(document.querySelectorAll('[data-slot="table-cell"]')).find((each) => each.textContent.trim() === "Program Files");
      return getComputedStyle(cell).textOverflow === "ellipsis" && cell.scrollWidth > cell.clientWidth;
    })()
  JS
end
press "Enter"
expect("Enter puts back the width the page gave it") { soon.call { (sized.call("name")["width"] - name).abs <= 1 } }
x, y = spot.call("type")
@page.mouse.click(x: x, y: y)
@page.mouse.click(x: x, y: y, count: 2)
expect("a double click on the Type handle puts the page's width back too") { soon.call { (sized.call("type")["width"] - rest["width"]).abs <= 1 } }
