# frozen_string_literal: true

# A table sits in a scroll region named as a group. Its columns take their
# widths from the definitions; a hover table washes the body row under the
# pointer and never its heading row; stripes paint the even rows; grid
# dividers rule the columns. While the table is wider than its region the
# region becomes a keyboard stop with its ring inside its edge, marks the
# edges that hide columns, and drops both when it fits again. A cut cell
# shows its full text in a tooltip on hover; a cell that fits shows none.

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
style = ->(selector, property) { js("getComputedStyle(document.querySelector(#{selector.to_json})).#{property}") }
fill = ->(selector) { style.(selector, "backgroundColor") }
clear = ->(colour) { colour == "rgba(0, 0, 0, 0)" || colour == "transparent" }
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width") }

default = "#astryx-component-table-default"
expect("the region is a group called Table, around a real table") do
  js(%((() => { const region = document.querySelector(#{default.to_json});
    return [region.getAttribute("role"), region.getAttribute("aria-label"), region.querySelector("table") !== null,
      region.querySelectorAll("thead th[scope=col]").length].join("|") })())) == "group|Table|true|4"
end
expect("a table that fits is not a tab stop") { stays.call { attr(default, "tabindex").nil? } }
expect("the email column takes two shares to the name's one, the age 80px") do
  name = width.("#{default} thead th:nth-child(1)")
  email = width.("#{default} thead th:nth-child(2)")
  age = width.("#{default} thead th:nth-child(4)")
  (email / name - 2).abs < 0.05 && (age - 80).abs < 0.5
end
expect("headings are semibold in the muted colour, ruled below; cells 14/20") do
  [ style.("#{default} thead th", "fontWeight"), style.("#{default} thead th", "borderBottomWidth"),
    style.("#{default} tbody td", "fontSize"), style.("#{default} tbody td", "lineHeight") ] == %w[600 1px 14px 20px] &&
    style.("#{default} thead th", "color") != style.("#{default} tbody td", "color")
end
expect("the last body row has no rule below it") do
  style.("#{default} tbody tr:last-child td", "borderBottomWidth") == "0px" && style.("#{default} tbody tr:first-child td", "borderBottomWidth") == "1px"
end
expect("in the card the region reaches both of the card's sides") do
  js(%((() => { const region = document.querySelector(#{default.to_json}).getBoundingClientRect();
    const card = document.querySelector(#{default.to_json}).closest("[data-slot=card]").getBoundingClientRect();
    return Math.abs(region.left - card.left) <= 1.5 && Math.abs(region.right - card.right) <= 1.5 })()))
end

second = "#{default} tbody tr:nth-child(2)"
hover "#{second} td:nth-child(3)"
expect("hovering a body row washes it") { soon.call { !clear.(fill.(second)) } }
expect("and leaves the rows beside it clear") { clear.(fill.("#{default} tbody tr:nth-child(1)")) }
hover "#{default} thead th:nth-child(2)"
expect("the pointer on the heading row washes nothing") { soon.call { clear.(fill.(second)) } && stays.call { clear.(fill.("#{default} thead tr")) } }

striped = "#astryx-component-table-striped"
expect("striped rows paint the even rows in the muted colour") do
  muted = js(%((() => { const probe = document.createElement("div"); probe.style.background = "var(--muted)"; document.body.append(probe);
    const colour = getComputedStyle(probe).backgroundColor; probe.remove(); return colour })()))
  fill.("#{striped} tbody tr:nth-child(2)") == muted && fill.("#{striped} tbody tr:nth-child(4)") == muted &&
    clear.(fill.("#{striped} tbody tr:nth-child(1)")) && clear.(fill.("#{striped} tbody tr:nth-child(3)"))
end

grid = "#astryx-component-table-grid"
expect("grid dividers rule every column but the last, heading row too") do
  [ style.("#{grid} thead th:nth-child(1)", "borderRightWidth"), style.("#{grid} tbody td:nth-child(2)", "borderRightWidth"),
    style.("#{grid} tbody td:last-child", "borderRightWidth"), style.("#{grid} tbody tr:first-child td", "borderBottomWidth") ] == %w[1px 1px 0px 1px]
end
expect("compact cells pad 4px, and the quarters sit at the end") do
  style.("#{grid} tbody td:nth-child(2)", "paddingTop") == "4px" && style.("#{grid} tbody td:nth-child(2)", "textAlign") == "end"
end

custom = "#astryx-component-table-custom"
expect("the cancelled order is one cell across all four columns") do
  js(%((() => { const row = document.querySelector(#{"#{custom} tbody tr[data-key='1043']".to_json});
    return row.cells.length === 1 && row.cells[0].colSpan === 4 && row.textContent.includes("Refund sent to Bruno Silva") })()))
end
expect("an empty table shows No data across its columns") do
  js(%((() => { const cell = document.querySelector("#astryx-component-table-empty [data-slot=astryx-component-table-empty] td");
    return cell && cell.colSpan === 2 && cell.textContent.trim() === "No data" })()))
end

# Narrowed, the showcase no longer fits its region.
js(%(void (document.querySelector(#{default.to_json}).closest("[data-slot=card]").style.width = "320px")))
expect("a table wider than its region makes the region a tab stop") { soon.call { attr(default, "tabindex") == "0" } }
expect("and marks its end edge as hiding columns, not its start") do
  soon.call { !attr(default, "data-scroll-end").nil? && attr(default, "data-scroll-start").nil? }
end
expect("the table keeps its floors and scrolls inside the region, not the page") do
  js(%((() => { const region = document.querySelector(#{default.to_json});
    return region.scrollWidth > region.clientWidth && document.documentElement.scrollWidth <= window.innerWidth })()))
end
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-table-probe-before"; before.textContent = "Before";
  const region = document.querySelector(#{default.to_json}); region.parentElement.parentElement.insertBefore(before, region.parentElement);
  region.scrollIntoView({ block: "center" }); before.focus(); })()))
wait 0.2
press "Tab"
expect("Tab reaches the region") { soon.call { js("document.activeElement.matches(#{default.to_json})") } }
expect("its ring is 2px inside its edge") do
  [ style.(default, "outlineStyle"), style.(default, "outlineWidth"), style.(default, "outlineOffset") ] == %w[solid 2px -3px]
end
js(%(void (() => { const region = document.querySelector(#{default.to_json}); region.scrollLeft = region.scrollWidth; })()))
expect("scrolled to the end, it marks the start edge and not the end") do
  soon.call { !attr(default, "data-scroll-start").nil? && attr(default, "data-scroll-end").nil? }
end
js(%(void (() => { document.getElementById("astryx-component-table-probe-before").remove();
  document.querySelector(#{default.to_json}).closest("[data-slot=card]").style.width = ""; })()))
expect("widened again, it fits and drops the tab stop and the marks") do
  soon.call { attr(default, "tabindex").nil? && attr(default, "data-scroll-start").nil? && attr(default, "data-scroll-end").nil? }
end

truncated = "#astryx-component-table-truncated"
cut = "#{truncated} tbody tr:nth-child(3) td:nth-child(1) .astryx-component-text[data-max-lines]"
whole = "#{truncated} tbody tr:nth-child(2) td:nth-child(1) .astryx-component-text[data-max-lines]"
bubble = lambda do |selector|
  js(%(((t) => { const b = t && document.getElementById(t.id.replace(/-trigger$/, "-content")); return b && b.hasAttribute("data-open") ? b.textContent.trim() : null })(document.querySelector(#{selector.to_json}))))
end
expect("a truncated cell keeps one line with an ellipsis") do
  style.(cut, "whiteSpace") == "nowrap" && style.(cut, "textOverflow") == "ellipsis" && style.("#{truncated} thead th", "whiteSpace") == "nowrap"
end
js(%(void document.querySelector(#{truncated.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
hover cut
expect("hovering a cut cell shows its full text") { soon.call { bubble.(cut) == "design-system-migration-plan-for-the-second-half.docx" } }
hover whole
expect("a cell that fits shows nothing") { soon.call { bubble.(cut).nil? } && stays.call { bubble.(whole).nil? } }

composed = "#astryx-component-table-composed"
expect("composed sections lay out by their content, footer and all") do
  js(%((() => { const region = document.querySelector(#{composed.to_json}); const table = region.querySelector("table");
    return region.dataset.layout === "auto" && getComputedStyle(table).tableLayout === "auto" &&
      table.tFoot !== null && table.tFoot.rows[0].cells[2].textContent.trim() === "$10,500" })()))
end

# --- the plugins ----------------------------------------------------------------
#
# Sort: a heading cycles ascending, descending and the rows' own order,
# writing aria-sort on its <th> and showing the direction's glyph; numbers
# sort by size and a sort_value: by what it answers. Selection: select-all
# then one row unselected is mixed; rows carry data-selected and
# aria-selected; buttons outside clear and select through commands.
# Expansion: a chevron opens and closes its panel with aria-expanded; the
# open row keeps the table's fill. Each is reached by Tab and acts on
# Enter and Space.

# The events each table dispatched, as their details.
js(%(void (() => { window.astryxTableEvents = [];
  for (const name of ["sort-change", "selection-change", "expansion-change"]) {
    document.addEventListener(`community--astryx-component-table:${name}`, (event) => window.astryxTableEvents.push({ name, target: event.target.id, detail: event.detail }));
  } })()))
events = ->(name) { js(%(window.astryxTableEvents.filter((entry) => entry.name === #{name.to_json}))) }
column = ->(table, key) { js(%([...document.querySelectorAll(#{"#{table} tbody > tr[data-slot=table-row]".to_json})].map((row) => row.querySelector(#{"td[data-column-key=#{key}]".to_json})?.textContent.trim()).join("|"))) }
heading = ->(table, key) { "#{table} thead th[data-column-key=#{key}]" }
shown_glyph = lambda do |table, key|
  js(%([...document.querySelectorAll(#{"#{heading.(table, key)} svg".to_json})].filter((glyph) => getComputedStyle(glyph).display !== "none").map((glyph) => [...glyph.classList].find((name) => name.startsWith("astryx-component-table-sort-"))).join(",")))
end
# A button placed before an element, focused, so Tab reaches the element's first stop.
before = lambda do |selector|
  js(%(void (() => { document.getElementById("astryx-component-table-probe-before")?.remove();
    const button = document.createElement("button"); button.id = "astryx-component-table-probe-before"; button.textContent = "Before";
    const target = document.querySelector(#{selector.to_json}); target.parentElement.insertBefore(button, target);
    target.scrollIntoView({ block: "center" }); button.focus(); })()))
  wait 0.2
end

sortable = "#astryx-component-table-sortable"
expect("sorted by name at load: aria-sort on its heading, the up glyph, the others unsorted") do
  attr(heading.(sortable, "name"), "aria-sort") == "ascending" && attr(heading.(sortable, "email"), "aria-sort").nil? &&
    shown_glyph.(sortable, "name") == "astryx-component-table-sort-ascending" &&
    shown_glyph.(sortable, "email") == "astryx-component-table-sort-none" &&
    column.(sortable, "name") == "Alice|Bob|Charlie|Diana|Eve"
end
expect("the heading and its Sort button are named by the label, described by the next press") do
  js(%((() => { const th = document.querySelector(#{heading.(sortable, "name").to_json}); const button = th.querySelector("[data-astryx-component-table-sort-button]");
    const label = document.getElementById(th.getAttribute("aria-labelledby"));
    return label.textContent === "Name" && button.getAttribute("aria-labelledby") === label.id &&
      document.getElementById(button.getAttribute("aria-describedby")).textContent === "Sort descending" })()))
end
expect("an unsorted Sort button rests at 35%, a sorted one at full strength") do
  style.("#{heading.(sortable, "email")} [data-astryx-component-table-sort-button]", "opacity") == "0.35" &&
    style.("#{heading.(sortable, "name")} [data-astryx-component-table-sort-button]", "opacity") == "1"
end
js(%(void document.querySelector(#{sortable.to_json}).scrollIntoView({ block: "center" })))
click "#{heading.(sortable, "age")} [data-astryx-component-table-sort-button]"
expect("Age's Sort button sorts the ages by size, going up") do
  soon.call { column.(sortable, "age") == "28|29|32|37|45" && attr(heading.(sortable, "age"), "aria-sort") == "ascending" }
end
expect("the name heading lets its sort go") { attr(heading.(sortable, "name"), "aria-sort").nil? && shown_glyph.(sortable, "name") == "astryx-component-table-sort-none" }
expect("sort-change carries the new sort") do
  soon.call { events.("sort-change").last&.dig("detail", "sort") == [ { "sortKey" => "age", "direction" => "ascending" } ] }
end
click "#{heading.(sortable, "age")} [data-slot=astryx-component-table-sort-label]"
expect("a press on the label sorts too, going down, with the down glyph") do
  soon.call { column.(sortable, "age") == "45|37|32|29|28" && attr(heading.(sortable, "age"), "aria-sort") == "descending" } &&
    shown_glyph.(sortable, "age") == "astryx-component-table-sort-descending"
end
click "#{heading.(sortable, "age")} [data-astryx-component-table-sort-button]"
expect("a third press puts the rows back in their own order, unsorted") do
  soon.call { column.(sortable, "name") == "Alice|Bob|Charlie|Diana|Eve" && attr(heading.(sortable, "age"), "aria-sort").nil? } &&
    events.("sort-change").last&.dig("detail", "sort") == []
end
click "#{heading.(sortable, "role")} [data-astryx-component-table-sort-button]"
expect("the role sorts by its sort_value (seniority), ties in their own order") do
  soon.call { column.(sortable, "name") == "Eve|Charlie|Alice|Diana|Bob" }
end
js(%(void (() => { const cell = document.querySelector(#{"#{sortable} tbody td[data-column-key=role]".to_json});
  const table = document.querySelector(#{sortable.to_json}); const bob = [...table.querySelectorAll("tbody > tr")].find((row) => row.dataset.key === "2");
  bob.querySelector("td[data-column-key=role]").dataset.sortValue = "-1";
  table.dispatchEvent(new CustomEvent("command", { detail: { command: "--resort" } })); })()))
expect("--resort sorts again after a host changed a sort value") { soon.call { column.(sortable, "name") == "Bob|Eve|Charlie|Alice|Diana" } }

before.("#{sortable}")
press "Tab"
expect("Tab reaches the first Sort button") { soon.call { js("document.activeElement.matches(#{"#{heading.(sortable, "name")} [data-astryx-component-table-sort-button]".to_json})") } }
press "Enter"
expect("Enter sorts its column") { soon.call { attr(heading.(sortable, "name"), "aria-sort") == "ascending" && column.(sortable, "name") == "Alice|Bob|Charlie|Diana|Eve" } }
press " "
expect("Space sorts it the other way") { soon.call { attr(heading.(sortable, "name"), "aria-sort") == "descending" && column.(sortable, "name") == "Eve|Diana|Charlie|Bob|Alice" } }

multi = "#astryx-component-table-multi-sort"
rank_of = ->(key) { text("#{heading.(multi, key)} [data-slot=astryx-component-table-sort-rank]") }
expect("multi-sort at load: customer first, the largest total breaking ties, each heading ranked") do
  column.(multi, "id") == "1043|1048|1045|1047|1044|1042|1046" && rank_of.("customer") == "1" && rank_of.("total") == "2" &&
    attr(heading.(multi, "total"), "aria-sort") == "descending"
end
expect("a ranked Sort button is described by its priority too") do
  js(%((() => { const button = document.querySelector(#{"#{heading.(multi, "total")} [data-astryx-component-table-sort-button]".to_json});
    return button.getAttribute("aria-describedby").split(" ").map((id) => document.getElementById(id).textContent).join("|") })())) == "Clear sort|Priority 2 of 2"
end
js(%(void document.querySelector(#{multi.to_json}).scrollIntoView({ block: "center" })))
total_button = "#{heading.(multi, "total")} [data-astryx-component-table-sort-button]"
# A Shift-click: the probe's keys cannot hold Shift, so the click carries it.
shift_click = -> { js(%(void document.querySelector(#{total_button.to_json}).dispatchEvent(new MouseEvent("click", { bubbles: true, cancelable: true, shiftKey: true })))) }
shift_click.()
expect("Shift and a press moves the tie-breaker on: past descending it leaves the sort") do
  soon.call { column.(multi, "id") == "1043|1045|1048|1044|1047|1042|1046" && attr(heading.(multi, "total"), "aria-sort").nil? } &&
    rank_of.("customer") == "" && events.("sort-change").last&.dig("detail", "sort") == [ { "sortKey" => "customer", "direction" => "ascending" } ]
end
shift_click.()
expect("Shift and a press on an unsorted column adds it at the end") do
  soon.call { column.(multi, "id") == "1045|1048|1043|1044|1047|1046|1042" && rank_of.("total") == "2" && rank_of.("customer") == "1" }
end
focus total_button
press "Enter"
expect("a press alone sorts by that column only") do
  soon.call { attr(heading.(multi, "customer"), "aria-sort").nil? && attr(heading.(multi, "total"), "aria-sort") == "descending" && rank_of.("total") == "" } &&
    column.(multi, "id") == "1047|1043|1042|1048|1044|1045|1046"
end

selection = "#astryx-component-table-selection"
all_box = "#{selection} thead [data-astryx-component-table-select-all]"
row_of = ->(key) { "#{selection} tbody > tr[data-key='#{key}']" }
box_of = ->(key) { "#{row_of.(key)} [data-astryx-component-table-select]" }
count = -> { attr(selection, "data-selected-count") }
expect("Bob is selected at load: his row's attributes, select-all mixed, the count 1") do
  attr(row_of.("2"), "data-selected") == "true" && attr(row_of.("2"), "aria-selected") == "true" &&
    attr(row_of.("1"), "aria-selected").nil? && attr(all_box, "aria-checked") == "mixed" && count.() == "1"
end
expect("each box is named for its row, the heading's for all rows") do
  js(%((() => { const box = document.querySelector(#{box_of.("3").to_json}); const all = document.querySelector(#{all_box.to_json});
    return box.labels?.[0]?.textContent.trim() === "Select Charlie" && all.labels?.[0]?.textContent.trim() === "Select all rows" })()))
end
expect("a selected row wears the selection wash") { !clear.(fill.(row_of.("2"))) && clear.(fill.(row_of.("1"))) }
js(%(void document.querySelector(#{selection.to_json}).scrollIntoView({ block: "center" })))
click all_box
expect("select-all selects every row") do
  soon.call { count.() == "5" && attr(all_box, "aria-checked") == "true" && attr(row_of.("5"), "aria-selected") == "true" }
end
expect("selection-change carries every key and the count") do
  soon.call { (detail = events.("selection-change").last&.fetch("detail")) && detail["count"] == 5 && detail["selected"] == %w[1 2 3 4 5] }
end
click box_of.("1")
expect("one row unselected leaves select-all mixed and the row plain") do
  soon.call { count.() == "4" && attr(all_box, "aria-checked") == "mixed" && attr(row_of.("1"), "data-selected").nil? && attr(row_of.("1"), "aria-selected").nil? }
end
click text: "Unselect All"
expect("a button outside clears the selection with --clear-selection") do
  soon.call { count.() == "0" && attr(all_box, "aria-checked") == "false" && attr(row_of.("2"), "data-selected").nil? } &&
    events.("selection-change").last&.dig("detail", "count") == 0
end
click text: "Select all"
expect("and selects every row with --select-all") { soon.call { count.() == "5" && attr(all_box, "aria-checked") == "true" } }
click text: "Unselect All"
expect("cleared again") { soon.call { count.() == "0" } }
focus box_of.("3")
press " "
expect("Space on a row's box selects its row") { soon.call { attr(row_of.("3"), "aria-selected") == "true" && count.() == "1" } }

expansion = "#astryx-component-table-expansion"
toggle_of = ->(key) { "#{expansion} tbody [data-astryx-component-table-toggle='#{key}']" }
panel_of = ->(key) { js(%(document.querySelector(#{toggle_of.(key).to_json}).getAttribute("aria-controls"))) }
open_panel = ->(key) { js(%((() => { const panel = document.getElementById(#{panel_of.(key).to_json}); return !!panel && !panel.hidden && panel.getBoundingClientRect().height > 0 })())) }
hover "#{expansion} thead th[data-column-key=status]"
expect("Ada's order is open at load: aria-expanded, its name, its panel across every column") do
  attr(toggle_of.("ord-1001"), "aria-expanded") == "true" && attr(toggle_of.("ord-1001"), "aria-label") == "Collapse Ada Lovelace" &&
    open_panel.("ord-1001") &&
    js(%(document.getElementById(#{panel_of.("ord-1001").to_json}).cells[0].colSpan)) == 4 &&
    js(%(document.getElementById(#{panel_of.("ord-1001").to_json}).textContent.includes("Mechanical keyboard")))
end
expect("the others are closed, their panels hidden") do
  attr(toggle_of.("ord-1002"), "aria-expanded") == "false" && attr(toggle_of.("ord-1002"), "aria-label") == "Expand Alan Turing" && !open_panel.("ord-1002")
end
expect("the open row keeps the table's clear fill, not Poetry's tint") { stays.call { clear.(fill.("#{expansion} tbody > tr[data-key='ord-1001']")) } }
expect("the open row gives its rule to its panel") do
  style.("#{expansion} tbody > tr[data-key='ord-1001'] > td:nth-child(2)", "borderBottomWidth") == "0px" &&
    js(%(getComputedStyle(document.getElementById(#{panel_of.("ord-1001").to_json}).cells[0]).borderBottomWidth)) == "1px"
end
click toggle_of.("ord-1002")
expect("a chevron opens its panel") do
  soon.call { attr(toggle_of.("ord-1002"), "aria-expanded") == "true" && open_panel.("ord-1002") && attr(toggle_of.("ord-1002"), "aria-label") == "Collapse Alan Turing" }
end
expect("expansion-change carries the open keys") do
  soon.call { events.("expansion-change").last&.dig("detail", "expanded") == %w[ord-1001 ord-1002] }
end
click toggle_of.("ord-1002")
expect("a second press closes it") { soon.call { attr(toggle_of.("ord-1002"), "aria-expanded") == "false" && !open_panel.("ord-1002") } }
click text: "Collapse all rows"
expect("--collapse-all closes every row") { soon.call { %w[ord-1001 ord-1002 ord-1003].none? { open_panel.(_1) } } }
click text: "Expand all rows"
expect("--expand-all opens every row") { soon.call { %w[ord-1001 ord-1002 ord-1003].all? { open_panel.(_1) } } }
click text: "Collapse all rows"
before.(expansion)
press "Tab"
expect("Tab reaches the first chevron") { soon.call { js("document.activeElement.matches(#{toggle_of.("ord-1001").to_json})") } }
press "Enter"
expect("Enter opens its panel") { soon.call { attr(toggle_of.("ord-1001"), "aria-expanded") == "true" && open_panel.("ord-1001") } }
press " "
expect("Space closes it") { soon.call { attr(toggle_of.("ord-1001"), "aria-expanded") == "false" && !open_panel.("ord-1001") } }
js(%(void document.getElementById("astryx-component-table-probe-before")?.remove()))
