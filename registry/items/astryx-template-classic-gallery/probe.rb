# frozen_string_literal: true

# The gallery at rest shows every tile under "All", each a rounded 3:2 box
# its image covers. A press on a tab shows only its category's tiles, the
# grid closing up round the hidden ones, and marks that tab current; "All"
# brings every tile back. The tab strip is one Tab stop: the arrow keys
# move focus along it without choosing, and Enter or Space chooses.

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

grid = "#gallery-grid"
tiles = "#{grid} > [data-slot='aspect-ratio']"
tab = ->(value) { "#gallery-filters [data-slot='astryx-component-tab-list-tab'][data-value='#{value}']" }
# The categories of the tiles that show, in the grid's order.
shown = lambda do
  js(%(Array.from(document.querySelectorAll(#{tiles.to_json})).filter((tile) => tile.getBoundingClientRect().width > 0)
    .map((tile) => tile.dataset.astryxTemplateClassicGalleryCategory).join(" ")))
end
# The tiles that show fill the grid's cells in order: the first sits in
# the first cell, every row but the last is full, there are only as many
# rows as they need and the last ends the grid. No cell is left empty
# where a tile was hidden.
closed_up = lambda do
  js(%((() => { const element = document.querySelector(#{grid.to_json}); const grid = element.getBoundingClientRect();
    const tracks = getComputedStyle(element).gridTemplateColumns.split(" ").filter((track) => parseFloat(track) > 0).length;
    const boxes = Array.from(document.querySelectorAll(#{tiles.to_json})).filter((tile) => getComputedStyle(tile).visibility !== "hidden")
      .map((tile) => tile.getBoundingClientRect()).filter((box) => box.width > 0);
    const tops = [...new Set(boxes.map((box) => Math.round(box.top)))];
    const first = boxes.filter((box) => Math.round(box.top) === tops[0]).length;
    const near = (a, b) => Math.abs(a - b) < 1;
    return boxes.length > 0 && tops.length === Math.ceil(boxes.length / tracks) && first === Math.min(boxes.length, tracks) &&
      near(boxes[0].left, grid.left) && near(boxes[0].top, grid.top) && near(Math.max(...boxes.map((box) => box.bottom)), grid.bottom) })()))
end
current = -> { js(%(Array.from(document.querySelectorAll("#gallery-filters [aria-current='true']")).map((tab) => tab.dataset.value).join(" "))) }
focused = -> { js("document.activeElement ? document.activeElement.dataset.value || '' : ''") }

every = "scene lifestyle home scene lifestyle lifestyle scene home home scene"

# --- at rest ---------------------------------------------------------------

expect("at rest All is current and every tile shows, in the source's order") { current.call == "all" && shown.call == every }
expect("each tile is a rounded 3:2 box its image covers") do
  js(%((() => { const tile = document.querySelector(#{tiles.to_json}); const box = tile.getBoundingClientRect(); const image = tile.querySelector("img");
    return Math.abs(box.width / box.height - 1.5) < 0.01 && parseFloat(getComputedStyle(tile).borderTopLeftRadius) > 0 &&
      getComputedStyle(image).objectFit === "cover" && Math.abs(image.getBoundingClientRect().height - box.height) < 1 })()))
end
expect("the tiles are at least 260px wide and share one width") do
  js(%((() => { const widths = Array.from(document.querySelectorAll(#{tiles.to_json})).map((tile) => Math.round(tile.getBoundingClientRect().width));
    return widths.every((width) => width >= 260 && width === widths[0]) })()))
end

# --- the tabs by pointer ---------------------------------------------------

click(tab.("scene"))
expect("Scenery shows only the four scene tiles") { soon.call { shown.call == "scene scene scene scene" } }
expect("Scenery is current") { current.call == "scene" }
expect("the grid closes up round the hidden tiles") { closed_up.call }

click(tab.("home"))
expect("Home shows only the three home tiles") { soon.call { shown.call == "home home home" } }
expect("the grid closes up again") { closed_up.call }

click(tab.("all"))
expect("All brings every tile back, in order") { soon.call { shown.call == every } }
expect("All is current again") { current.call == "all" }

click(tab.("lifestyle"))
expect("Lifestyle shows only the three lifestyle tiles") { soon.call { shown.call == "lifestyle lifestyle lifestyle" } }
click(tab.("lifestyle"))
expect("a second press on the current tab changes nothing") { stays.call { shown.call == "lifestyle lifestyle lifestyle" && current.call == "lifestyle" } }

# --- the tabs by keyboard --------------------------------------------------

focus(tab.("lifestyle"))
press("ArrowRight")
expect("ArrowRight moves focus to Scenery") { soon.call { focused.call == "scene" } }
expect("moving focus chooses nothing") { stays.call { shown.call == "lifestyle lifestyle lifestyle" } }
press("Enter")
expect("Enter chooses Scenery") { soon.call { shown.call == "scene scene scene scene" && current.call == "scene" } }

press("End")
expect("End moves focus to Home") { soon.call { focused.call == "home" } }
press(" ")
expect("Space chooses Home") { soon.call { shown.call == "home home home" && current.call == "home" } }

press("ArrowRight")
expect("ArrowRight wraps from Home to All") { soon.call { focused.call == "all" } }
press("ArrowLeft")
expect("ArrowLeft wraps back to Home") { soon.call { focused.call == "home" } }
press("Home")
expect("Home moves focus to All") { soon.call { focused.call == "all" } }
press("Enter")
expect("Enter on All brings every tile back") { soon.call { shown.call == every && current.call == "all" } }
