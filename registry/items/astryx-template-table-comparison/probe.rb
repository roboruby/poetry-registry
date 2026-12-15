# frozen_string_literal: true

# The comparison at rest: three models, every group open, Highlight best
# on and each ranked row's best figure marked over the models shown; the
# five other models wait in columns the table hides. The switch takes the
# marks off and puts them back. Add model appends the first catalog model
# not shown and the marks follow it, the table's floor and the group
# rows' span following the columns shown; a heading's clear control drops
# its column, never below two. Choosing a model in a column's selector
# moves its cells in and every mark is worked out again, the models of the
# other columns disabled in each list. The table's group header rows fold
# and unfold the rows under them. With every model shown the models scroll
# sideways under the table's pinned label column. A strip reads the day
# under the pointer, and the modality rail's tooltip opens on focus.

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

block = '[data-slot="astryx-template-table-comparison"]'
data = "data-astryx-template-table-comparison"
table = "#table-comparison-table"
heading = ->(slot) { "#{table} th[data-column-key='slot-#{slot}']" }
trigger = ->(slot) { "#table-comparison-model-#{slot + 1}" }
clear = ->(slot) { "#{heading.(slot)} button[data-slot='astryx-component-selector-clear']" }
cell = ->(row, slot) { "#{table} tr[#{data}-row='#{row}'] > td[data-column-key='slot-#{slot}']" }
switch = "[#{data}-highlight]"
add = "[#{data}-add]"
column_count = -> { JSON.parse(attr(block, "data-community--astryx-template-table-comparison-slots-value")).size }
shows = ->(selector) { js("(() => { const node = document.querySelector(#{selector.to_json}); return !!node && node.getClientRects().length > 0 })()") }
# The model each shown column holds, by its selector's value.
columns = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{table} th[data-column-key^='slot-']".to_json}))
      .filter((th) => th.getClientRects().length > 0)
      .map((th) => th.querySelector("[data-controller~='community--astryx-component-selector']").getAttribute("data-community--astryx-component-selector-value-value"))
  JS
end
# The shown columns whose cell in a row is marked best.
marked = lambda do |row|
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{table} tr[#{data}-row='#{row}'] > td[data-column-key^='slot-']".to_json}))
      .filter((td) => td.getClientRects().length > 0 && td.querySelector(":scope > [#{data}-best]"))
      .map((td) => td.dataset.columnKey)
  JS
end
words = ->(row, slot) { js("document.querySelector(#{cell.(row, slot).to_json}).textContent.replace(/\\s+/g, ' ').trim()") }
fill = ->(row, slot) { js("getComputedStyle(document.querySelector(#{cell.(row, slot).to_json})).backgroundColor") }
weight = ->(row, slot) { js("getComputedStyle(document.querySelector(#{"#{cell.(row, slot)} .astryx-template-table-comparison-figure".to_json})).fontWeight") }
clear_shows = ->(slot) { js("getComputedStyle(document.querySelector(#{clear.(slot).to_json})).display") != "none" }
option = ->(slot, index) { "#table-comparison-model-#{slot + 1}-option-#{index}" }
blank = "rgba(0, 0, 0, 0)"
# How many of a model's cells wait in a column the table hides.
stored = ->(model) { js("document.querySelectorAll(#{"#{table} td[hidden] > [#{data}-model='#{model}']".to_json}).length") }
# The table's floor, and the span of its group header rows' cells.
floor = -> { js("getComputedStyle(document.querySelector(#{"#{table} table".to_json})).minWidth") }
spans = -> { js("Array.from(document.querySelectorAll(#{"#{table} tr[data-group-header] > td".to_json})).map((td) => td.colSpan).join(',')") }
width = ->(selector) { js("Math.round(document.querySelector(#{selector.to_json}).getBoundingClientRect().width)") }

# --- at rest ---

expect("three models open the page, the other five columns undrawn") do
  columns.() == %w[atlas-4-flash meridian-2-5-flash kestrel-v4-turbo] && column_count.() == 3 && !shows.(heading.(3))
end
expect("the table hides the five other models' columns, each model's cells drawn once") do
  js("Array.from(document.querySelectorAll(#{"#{table} th[hidden]".to_json})).map((th) => th.dataset.columnKey).join(',')") ==
    "slot-3,slot-4,slot-5,slot-6,slot-7" && attr(table, "data-columns") == "" &&
    js("document.querySelectorAll(#{"#{table} [#{data}-cell]".to_json}).length") == 8 * 21 && stored.("atlas-4-pro") == 21
end
expect("the table's floor is the label column and three model columns; each group row spans the four") do
  floor.() == "928px" && spans.() == "4,4,4,4,4,4"
end
expect("the label column is the table's pinned start column, on the card's fill") do
  attr("#{table} th[data-column-key='spec']", "data-pinned") == "start" && attr(cell.("provider", 0).sub("slot-0", "spec"), "data-pinned") == "start" &&
    js("getComputedStyle(document.querySelector(#{cell.('provider', 0).sub('slot-0', 'spec').to_json})).backgroundColor") != blank &&
    width.("#{table} th[data-column-key='spec']") == 220
end
expect("each score bar is sized by its own class, 56px beside its figure") do
  js("Array.from(document.querySelectorAll(#{"#{table} td:not([hidden]) .astryx-component-progress-bar".to_json})).map((bar) => Math.round(bar.getBoundingClientRect().width)).join(',')") ==
    ([ 56 ] * 9).join(",")
end
expect("the cells derive from the specs: compact counts, prices with their units, a blended price") do
  words.("context", 1) == "1.05M tokens" && words.("max-output", 0) == "65.54K tokens" &&
    words.("input-price", 1) == "$0.075 /1M" && words.("blended-price", 0) == "$0.175 /1M" && words.("latency", 0) == "0.3 sec"
end
expect("each ranked row marks its best over the models shown; unranked rows never") do
  marked.("context") == %w[slot-1] && marked.("max-output") == %w[slot-0] && marked.("latency") == %w[slot-1] &&
    marked.("mmlu") == %w[slot-2] && marked.("rate-limit") == %w[slot-0] && marked.("provider").empty? && marked.("open-weights").empty?
end
expect("a best cell is washed and its figure semibold; the others are not") do
  fill.("context", 1) != blank && weight.("context", 1) == "600" && fill.("context", 0) == blank && weight.("context", 0) == "400"
end
expect("the uptime line reads the month's average, with the month told in words") do
  text("#{cell.('usage', 0)} [#{data}-reading]") == "99.69% average" &&
    js("document.querySelector(#{cell.('usage', 0).to_json}).textContent").include?("Last 30 days: 23 operational, 4 degraded, 3 outage.")
end

# --- Highlight best ---

click switch
expect("Highlight best off takes the wash and the weight away, and the marks stay") do
  soon.() { attr(switch, "aria-checked") == "false" && fill.("context", 1) == blank && weight.("context", 1) == "400" } && marked.("context") == %w[slot-1]
end
click switch
expect("on again, the best cells are washed and semibold") do
  soon.() { fill.("context", 1) != blank && weight.("context", 1) == "600" }
end

# --- the groups ---

overview = "#{table} tr[data-group-header][data-group='Overview']"
chevron = "#{overview} [data-slot='astryx-component-table-group-toggle']"
expect("the six groups are the table's header rows, in the original's order") do
  js("Array.from(document.querySelectorAll(#{"#{table} tr[data-group-header]".to_json})).map((row) => row.dataset.group).join(',')") ==
    "Overview,Pricing,Performance,Availability,Benchmarks,Limits" && attr(table, "data-grouped") == ""
end
click chevron
expect("Overview's chevron folds its seven rows, named for what it does next") do
  soon.() { !shows.("#{table} tr[#{data}-row='provider']") && !shows.("#{table} tr[#{data}-row='open-weights']") } &&
    attr(chevron, "aria-expanded") == "false" && attr(chevron, "aria-label") == "Expand group Overview" && shows.("#{table} tr[#{data}-row='input-price']") &&
    attr(overview, "data-collapsed") == ""
end
click "#{overview} h3"
expect("a press anywhere on the group's row unfolds it") do
  soon.() { shows.("#{table} tr[#{data}-row='provider']") } && attr(chevron, "aria-expanded") == "true" && attr(chevron, "aria-label") == "Collapse group Overview" &&
    attr(overview, "data-collapsed").nil?
end
expect("the group headings are h3, read as level 2 under the page's h1") do
  attr("#{overview} h3", "aria-level") == "2" && count("#{block} h1") == 1
end

# --- Add model, and the marks it moves ---

js(<<~JS)
  (() => {
    window.astryxTemplateTableComparisonHidden = []
    document.querySelector(#{table.to_json}).addEventListener("community--astryx-component-table:columns-change",
      (event) => window.astryxTemplateTableComparisonHidden.push(event.detail.hidden.join(",")))
    return true
  })()
JS
click add
expect("Add model appends the first catalog model not shown, and the marks move to it") do
  soon.() { columns.() == %w[atlas-4-flash meridian-2-5-flash kestrel-v4-turbo atlas-4-pro] } && column_count.() == 4 &&
    words.("context", 3) == "2M tokens" && marked.("context") == %w[slot-3] && marked.("max-output") == %w[slot-3] && marked.("mmlu") == %w[slot-3]
end
expect("the table shows the fourth column: its floor, the group rows' span and columns-change follow") do
  floor.() == "1164px" && spans.() == "5,5,5,5,5,5" &&
    js("window.astryxTemplateTableComparisonHidden.join('|')") == "slot-4,slot-5,slot-6,slot-7"
end
expect("a model shown in another column is disabled in a list; the column's own is not") do
  attr(option.(0, 1), "aria-disabled") == "true" && attr(option.(0, 0), "aria-disabled").nil? && attr(option.(3, 0), "aria-disabled") == "true" &&
    attr(option.(3, 1), "aria-disabled").nil? && attr(option.(0, 3), "aria-disabled").nil?
end

# --- a swap ---

click trigger.(0)
expect("the column's selector opens its list") { soon.() { attr(trigger.(0), "aria-expanded") == "true" } }
click option.(0, 1)
expect("a disabled model cannot be chosen: the list stays and the column keeps its model") do
  stays.() { columns.().first == "atlas-4-flash" }
end
click option.(0, 3)
expect("choosing Meridian 2.5 Pro rewrites its column and moves every mark it wins") do
  soon.() { columns.() == %w[meridian-2-5-pro meridian-2-5-flash kestrel-v4-turbo atlas-4-pro] } &&
    words.("context", 0) == "2.1M tokens" && marked.("context") == %w[slot-0] && marked.("math") == %w[slot-0] && marked.("mmlu") == %w[slot-0] &&
    marked.("input-price") == %w[slot-1] && words.("provider", 0) == "Calder Labs"
end
expect("Atlas 4 Flash, swapped out, waits in a hidden column and is free again in every list") do
  stored.("atlas-4-flash") == 21 && attr(option.(1, 0), "aria-disabled").nil? && attr(option.(2, 3), "aria-disabled") == "true"
end

# --- removing columns ---

expect("a heading's clear control hides at rest") { !clear_shows.(3) }
focus trigger.(2)
press "Tab"
expect("focus in a heading shows its clear control, the next Tab stop after the selector") do
  soon.() { clear_shows.(2) && js("document.activeElement.matches(#{clear.(2).to_json})") } && attr(clear.(2), "aria-label") == "Clear Model 3"
end
hover heading.(3)
expect("pointing at a heading shows its clear control") { soon.() { clear_shows.(3) } }
click clear.(3)
expect("the clear control drops the column, and the marks are worked out again") do
  soon.() { columns.() == %w[meridian-2-5-pro meridian-2-5-flash kestrel-v4-turbo] } && column_count.() == 3 && !shows.(heading.(3)) &&
    marked.("max-output") == %w[slot-0] && stored.("atlas-4-pro") == 21 && floor.() == "928px" && spans.() == "4,4,4,4,4,4"
end
hover heading.(0)
click clear.(0)
expect("dropping the first column moves the others along") do
  soon.() { columns.() == %w[meridian-2-5-flash kestrel-v4-turbo] } && words.("provider", 0) == "Calder Labs" && words.("provider", 1) == "Sable AI" &&
    marked.("context") == %w[slot-0]
end
hover heading.(1)
expect("with two columns left, no heading offers its clear control") { stays.() { !clear_shows.(1) && !clear_shows.(0) } }
focus trigger.(1)
press "Delete"
expect("Delete on the shut selector keeps the last two columns too") do
  stays.() { columns.() == %w[meridian-2-5-flash kestrel-v4-turbo] }
end
press "Escape"
click trigger.(1)
click option.(1, 7)
expect("ties are all marked: Kestrel V4 Lite's 8.19K max output ties Meridian 2.5 Flash's") do
  soon.() { columns.() == %w[meridian-2-5-flash kestrel-v4-lite] } && marked.("max-output") == %w[slot-0 slot-1] &&
    marked.("context") == %w[slot-0] && marked.("input-price") == %w[slot-1]
end

# --- every model, scrolled sideways ---

6.times { click add }
expect("Add model fills every column, then is disabled") do
  soon.() { column_count.() == 8 } && js("document.querySelector(#{add.to_json}).disabled") &&
    columns.() == %w[meridian-2-5-flash kestrel-v4-lite atlas-4-flash atlas-4-pro meridian-2-5-pro orion-mini-3 orion-3-ultra kestrel-v4-turbo]
end
expect("past the columns' floors the models scroll in the table's region, the page does not") do
  js("(() => { const region = document.querySelector(#{table.to_json}); return region.scrollWidth > region.clientWidth + 100 })()") &&
    js("document.documentElement.scrollWidth <= window.innerWidth")
end
spec = "#{table} tr[#{data}-row='provider'] > td[data-column-key='spec']"
left = ->(selector) { js("Math.round(document.querySelector(#{selector.to_json}).getBoundingClientRect().left)") }
before = [ left.(spec), left.(cell.("provider", 0)) ]
js("document.querySelector(#{table.to_json}).scrollLeft = 300")
expect("scrolled sideways, the label column stays put while the models move under it") do
  soon.() { left.(cell.("provider", 0)) == before[1] - 300 } && left.(spec) == before[0] && left.("#{table} th[data-column-key='spec']") == before[0]
end
expect("the pinned column's edge casts its shadow once the models have scrolled") do
  soon.() { js("getComputedStyle(document.querySelector(#{spec.to_json}), '::after').opacity") == "1" }
end
expect("the group headings stay pinned beside the table's chevrons") do
  left.("#{overview} .astryx-template-table-comparison-group-heading") - left.(table) == 24 && left.(chevron) - left.(table) == 4
end
js("document.querySelector(#{table.to_json}).scrollLeft = 0")

# --- the uptime strip and the modality rail ---

day = "#{cell.('usage', 2)} [#{data}-day]:nth-child(4)"
js("void document.querySelector(#{day.to_json}).scrollIntoView({ block: 'center' })")
wait 0.3
hover day
expect("the strip's line reads the day under the pointer") do
  soon.() { text("#{cell.('usage', 2)} [#{data}-reading]") == "Aug 12 · 98.66% · Outage" }
end
hover "#{overview} h3"
expect("and the month's average once the pointer leaves") do
  soon.() { text("#{cell.('usage', 2)} [#{data}-reading]") == "99.69% average" }
end
rail = "#{cell.('input-modalities', 0)} .astryx-template-table-comparison-rail"
js("void document.querySelector(#{rail.to_json}).scrollIntoView({ block: 'center' })")
wait 0.3
focus rail
expect("focus on a modality rail opens its tooltip, spelling out each slot") do
  soon.() do
    js("Array.from(document.querySelectorAll('[data-slot=\"tooltip-content\"][data-open]')).map((node) => node.textContent.trim()).join('|')") ==
      "Text: supported; Image: supported; Audio: not supported; Video: supported; Document: not supported"
  end
end
expect("the rail is a group named Model modalities") { attr(rail, "role") == "group" && attr(rail, "aria-label") == "Model modalities" }
