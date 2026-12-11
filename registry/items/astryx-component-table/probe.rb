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
