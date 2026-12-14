# frozen_string_literal: true

# The grids are drawn on the server; their sorts, pages and page sizes are
# links, held here by their addresses. In the browser: a column menu opens
# from the keyboard and Escape gives the focus back; Move to right moves a
# column's every cell; Pin to left sticks a column to the start and its
# unpin button puts it back; a row's box and the select-all box agree,
# mixed between; a tree row closes and opens the rows under it; a resize
# handle widens its column by key; the rows-per-page pick names its link.
# Each event the controller dispatches is recorded and checked. Every state
# that follows an event is polled until it holds.

# Polls until the block holds or about three seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

center = ->(selector) { js(%(void document.querySelector(#{selector.to_json})?.scrollIntoView({ block: "center" })))
                        wait(0.3) }
heads = ->(grid) { js(%(Array.from(document.querySelectorAll("##{grid} thead th[data-column-id]")).map((th) => th.dataset.columnId).join(","))) }
first_row = lambda do |grid|
  js(%(Array.from(document.querySelectorAll("##{grid} tbody tr[data-row-id]")[0].querySelectorAll("td[data-column-id]")).map((td) => td.dataset.columnId).join(",")))
end
# The open menu of a column's header: its trigger names it with aria-controls.
trigger = ->(grid, column) { %(##{grid} th[data-column-id="#{column}"] [data-slot="dropdown-menu-trigger"]) }
menu_open = lambda do |grid, column|
  js(%((() => { const trigger = document.querySelector(#{trigger.(grid, column).to_json});
    const menu = trigger && document.getElementById(trigger.getAttribute("aria-controls"));
    return !!menu && !menu.hidden && menu.checkVisibility(); })()))
end
menu_item = lambda do |grid, column, words|
  js(%((() => { document.querySelectorAll("[data-probe-item]").forEach((item) => item.removeAttribute("data-probe-item"));
    const trigger = document.querySelector(#{trigger.(grid, column).to_json});
    const menu = document.getElementById(trigger.getAttribute("aria-controls"));
    const item = Array.from(menu.querySelectorAll('[role="menuitem"]')).find((each) => each.textContent.trim() === #{words.to_json});
    if (!item) return null; item.setAttribute("data-probe-item", ""); return item.getAttribute("href") || "item"; })()))
end
focused = -> { js("document.activeElement?.closest('th')?.dataset.columnId || document.activeElement?.dataset.slot || ''") }

js(%(void (() => { window.gridEvents = [];
  for (const name of ["selection-change", "expanded-change", "column-order-change", "column-pin-change", "column-resize", "page-size-change"]) {
    document.addEventListener(`community--reui-data-grid:${name}`, (event) => {
      if (name === "page-size-change") event.preventDefault();
      window.gridEvents.push(`${event.target.id} ${name} ${JSON.stringify(event.detail)}`);
    });
  } })()))
events = -> { js("window.gridEvents.join('\\n')") }

# --- links ---

expect("the Top grid sorts by name, last first: Sarah Chen leads") do
  text("#data-grid-top tbody tr[data-row-id] td[data-column-id='name']") == "Sarah Chen"
end
expect("its page 2 links to the next page, the sort and the page size riding along") do
  attr("#data-grid-top [aria-label='Go to page 2']", "href") == "?dir=desc&page=2&per_page=5&sort=name"
end
expect("on page 1 the previous button is disabled and the current page is marked") do
  js(%(document.querySelector("#data-grid-top [data-slot='reui-data-grid-pages'] button[aria-label='Go to previous page']")?.disabled === true)) &&
    attr("#data-grid-top [aria-label='Go to page 1']", "aria-current") == "page"
end
expect("487 rows at 5 a page show pages 1 to 5, an ellipsis to page 6, and 98") do
  js(%(Array.from(document.querySelectorAll("#data-grid-server [data-slot='reui-data-grid-pages'] a")).map((a) => a.textContent.trim()).join(","))) == "1,2,3,4,5,...,98,"
end
expect("the server grid's User header is a sort link to ascending, its aria-sort none") do
  attr("#data-grid-server th[data-column-id='name'] a[data-slot='button']", "href") == "?dir=asc&per_page=5&sort=name" &&
    attr("#data-grid-server th[data-column-id='name']", "aria-sort") == "none"
end

expect("the German grid's built-in words come from labels:, the range in its own order") do
  js(%(document.querySelector("#data-grid-orders-de [data-slot='reui-data-grid-page-info']").textContent.trim())) == "1-5 von 7" &&
    js(%(document.querySelector("#data-grid-orders-de [data-slot='reui-data-grid-page-size']").textContent.includes("Zeilen pro Seite"))) &&
    js(%(document.querySelector("#data-grid-orders-ja [data-slot='reui-data-grid-page-info']").textContent.trim())) == "7件中 1-5件"
end

# --- the column menu by keyboard ---

center.(trigger.("data-grid-tree", "name"))
focus trigger.("data-grid-tree", "name")
press "Enter"
expect("Enter opens the Name column's menu") { soon.call { menu_open.("data-grid-tree", "name") } }
expect("its Asc item links to the ascending sort") { menu_item.("data-grid-tree", "name", "Asc") == "?dir=asc&per_page=4&sort=name" }
expect("Move to left is disabled on the first column") do
  menu_item.("data-grid-tree", "name", "Move to left")
  attr("[data-probe-item]", "aria-disabled") == "true"
end
press "Escape"
expect("Escape closes it and gives the focus back to its button") do
  soon.call { !menu_open.("data-grid-tree", "name") && focused.call == "name" }
end

click trigger.("data-grid-tree", "name")
expect("a click opens it again") { soon.call { menu_open.("data-grid-tree", "name") } }
menu_item.("data-grid-tree", "name", "Move to right")
click "[data-probe-item]"
expect("Move to right puts Name after Role, in the header and in every row") do
  soon.call { heads.("data-grid-tree") == "role,name,location,status" && first_row.("data-grid-tree") == "role,name,location,status" }
end
expect("column-order-change carries the new order") { events.call.include?(%(data-grid-tree column-order-change {"order":["role","name","location","status"]})) }
js(%(void document.querySelectorAll("[data-probe-item]").forEach((item) => item.removeAttribute("data-probe-item"))))

# --- pinning ---

grid = "data-grid-orders-en"
center.(trigger.(grid, "customer"))
click trigger.(grid, "customer")
expect("the Customer menu opens") { soon.call { menu_open.(grid, "customer") } }
menu_item.(grid, "customer", "Pin to left")
click "[data-probe-item]"
expect("Pin to left moves Customer first and pins its cells to the start") do
  soon.call do
    heads.(grid).start_with?("customer,") &&
      attr("##{grid} th[data-column-id='customer']", "data-pinned") == "start" &&
      js(%(getComputedStyle(document.querySelector("##{grid} tbody td[data-column-id='customer']")).position)) == "sticky"
  end
end
expect("its unpin button shows, and column-pin-change says start") do
  visible?("##{grid} th[data-column-id='customer'] [data-slot='reui-data-grid-unpin-button']") &&
    events.call.include?(%(#{grid} column-pin-change {"column":"customer","pinned":"start"}))
end
js(%(void document.querySelectorAll("[data-probe-item]").forEach((item) => item.removeAttribute("data-probe-item"))))
click "##{grid} th[data-column-id='customer'] [data-slot='reui-data-grid-unpin-button']"
expect("the unpin button puts it back, unpinned, and focuses its menu button") do
  soon.call do
    heads.(grid) == "select,reference,customer,city,status,total" &&
      attr("##{grid} th[data-column-id='customer']", "data-pinned").nil? && focused.call == "customer"
  end
end

# --- selection ---

grid = "data-grid-selection"
boxes = "##{grid} tbody [data-slot='reui-data-grid-row-select']"
all = "##{grid} thead [data-slot='reui-data-grid-select-all']"
center.(all)
click "#{boxes}"
expect("a row's box checks it, and the select-all box goes mixed") do
  soon.call { attr(boxes, "aria-checked") == "true" && attr(all, "aria-checked") == "mixed" }
end
expect("selection-change counts one row, by its id") { events.call.include?(%(#{grid} selection-change {"count":1,"ids":["2"]})) }
click all
expect("the select-all box checks every row") do
  soon.call { js(%(Array.from(document.querySelectorAll(#{boxes.to_json})).every((box) => box.getAttribute("aria-checked") === "true"))) && attr(all, "aria-checked") == "true" }
end
click all
expect("and clears them again") do
  soon.call { js(%(Array.from(document.querySelectorAll(#{boxes.to_json})).every((box) => box.getAttribute("aria-checked") === "false"))) }
end

# --- tree rows ---

grid = "data-grid-tree"
shown = ->(id) { js(%((() => { const row = document.querySelector("##{grid} tr[data-row-id='#{id}']"); return !!row && !row.hidden; })())) }
toggle = ->(id) { "##{grid} tr[data-row-id='#{id}'] [data-slot='reui-data-grid-row-expand-button']" }
center.(toggle.("eng"))
expect("Engineering and Platform open at load, their rows shown, Mobile's hidden") do
  shown.("eng-platform-1") && shown.("eng-mobile") && !shown.("eng-mobile-1")
end
click toggle.("eng-platform")
expect("closing Platform hides its members") { soon.call { !shown.("eng-platform-1") && attr(toggle.("eng-platform"), "aria-expanded") == "false" } }
click toggle.("eng")
expect("closing Engineering hides its teams") { soon.call { !shown.("eng-platform") && !shown.("eng-mobile") } }
click toggle.("eng")
expect("opening it shows the teams again, Platform's members still closed") do
  soon.call { shown.("eng-platform") && shown.("eng-mobile") && !shown.("eng-platform-1") }
end
expect("expanded-change names the row and the open rows") { events.call.include?(%(#{grid} expanded-change {"row":"eng","expanded":true,"rows":["eng"]})) }
expect("the toggle's name follows its state") { attr(toggle.("eng"), "aria-label") == "Collapse row" && attr(toggle.("eng-platform"), "aria-label") == "Expand row" }

# --- resizing ---

handle = "##{grid} th[data-column-id='role'] [data-slot='reui-data-grid-resize-handle']"
center.(handle)
focus handle
press "ArrowRight"
expect("ArrowRight on a resize handle widens its column by 10px") do
  soon.call { attr("##{grid} col[data-column-id='role']", "width") == "190" && attr(handle, "aria-valuenow") == "190" }
end
expect("column-resize says so") { events.call.include?(%(#{grid} column-resize {"column":"role","size":190})) }

# --- the page size ---

trigger_size = "#data-grid-top [data-slot='reui-data-grid-page-size'] [data-slot='select-trigger']"
center.(trigger_size)
click trigger_size
expect("the rows-per-page select opens") do
  soon.call { js(%((() => { const list = document.getElementById(document.querySelector(#{trigger_size.to_json}).getAttribute("aria-controls")); return !!list && list.checkVisibility(); })())) }
end
js(%(void (() => { const list = document.getElementById(document.querySelector(#{trigger_size.to_json}).getAttribute("aria-controls"));
  list.closest("[data-slot='select-content']") ;
  Array.from(document.querySelectorAll("[data-slot='select-item']")).find((item) => item.checkVisibility() && item.dataset.value === "10")?.setAttribute("data-probe-item", ""); })()))
click "[data-probe-item]"
expect("picking 10 names the link to 10 rows a page") do
  soon.call { events.call.include?(%(data-grid-top page-size-change {"pageSize":10,"url":"?dir=desc&per_page=10&sort=name"})) }
end
