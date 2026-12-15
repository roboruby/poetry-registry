# frozen_string_literal: true

# The page at rest shows four groups open, every row closed, the YTD
# range: each table's Change tokens read the original's figures. A press
# on a heading's Sort button or its label sorts ascending, descending and
# back to the rows' own order, aria-sort and the button's description
# following; the time range swaps every change figure and sorts again a
# table sorted by its change. A row's toggle opens its panel, whose chart
# is laid out over its skeleton with the window's five dates, its tone and
# a tooltip in whole dollars; the charts of one group share the hover. A
# group's trigger closes it; Expand all opens everything and then reads
# Collapse all. Below 720px of content every table shows its compact
# columns.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-table-collapsible']"
data = "data-astryx-template-table-collapsible"
table = ->(group) { "#{block} [#{data}-table='#{group}']" }
bank = table.("bank")
cards = table.("cards")
sort_button = ->(group, column) { "#{table.(group)} th[data-column-key='#{column}'] [data-astryx-component-table-sort-button]" }
heading = ->(group, column) { "#{table.(group)} th[data-column-key='#{column}']" }

# The names of a table's accounts, in the order its rows stand.
names = lambda do |group|
  js("Array.from(document.querySelectorAll(#{"#{table.(group)} tbody > tr[data-key] > td[data-column-key='name']".to_json})).map((cell) => cell.innerText.trim().split('\\n')[0].trim())")
end
# The words of the elements a selector finds that are drawn on the page.
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((node) => node.getClientRects().length > 0).map((node) => (node.innerText ?? node.textContent).trim())")
end
# What a sortable heading says: its aria-sort and its button's description.
sorted = lambda do |group, column|
  js(<<~JS)
    (() => {
      const cell = document.querySelector(#{heading.(group, column).to_json});
      const button = cell.querySelector('[data-astryx-component-table-sort-button]');
      const next = document.getElementById(button.getAttribute('aria-describedby'));
      return [cell.getAttribute('aria-sort'), next.textContent.trim()];
    })()
  JS
end
row = ->(id) { "#{block} tr[data-key='#{id}']" }
toggle = ->(id) { "#{row.(id)} [data-astryx-component-table-toggle]" }
# A row's detail panel: the row the chevron controls.
panel_id = ->(id) { js("document.querySelector(#{toggle.(id).to_json}).getAttribute('aria-controls')") }
panel = ->(id) { "##{panel_id.(id)}" }
plot = ->(id) { "#{block} [#{data}-plot='#{id}']" }
# Whether a row's chart is laid out and drawn, its skeleton gone.
drawn = lambda do |id|
  js(<<~JS)
    (() => {
      const plot = document.querySelector(#{plot.(id).to_json});
      const svg = plot.querySelector('[data-slot="chart-svg"]');
      const skeleton = plot.querySelector('[data-slot="skeleton"]');
      return svg.getAttribute('data-fit') === 'fitted' && getComputedStyle(svg.closest('.astryx-template-table-collapsible-plot')).visibility === 'visible' &&
        skeleton.getClientRects().length === 0 && svg.getBoundingClientRect().height === 132;
    })()
  JS
end
ticks = ->(id) { shown.("#{plot.(id)} [data-slot='chart-x-axis'] text") }
# A table's region against its card: never wider.
fits = lambda do |group|
  js(<<~JS)
    (() => {
      const region = document.querySelector(#{"#{table.(group)} [data-slot='astryx-component-table']".to_json});
      const card = region.closest('[data-slot="card"]').getBoundingClientRect();
      const box = region.getBoundingClientRect();
      return region.scrollWidth <= region.clientWidth + 1 && box.left >= card.left - 1 && box.right <= card.right + 1;
    })()
  JS
end

# --- at rest -------------------------------------------------------------------

expect("the header reads the title, the net position and Expand all") do
  text("#{block} h1") == "Connected accounts" && text("#{block} [#{data}-expand-all]") == "Expand all" &&
    js("document.querySelector(#{block.to_json}).innerText.includes('Net position $7,056,452.50 across 13 accounts')")
end
expect("four groups are open at load, with their counts and totals") do
  count("#{block} [#{data}-group] [data-slot='collapsible'][data-open]") == 4 &&
    shown.("#{block} [#{data}-group] [data-slot='collapsible-trigger'] [data-slot='badge']") == %w[4 3 3 3] &&
    js("document.querySelector(#{"#{block} [#{data}-group='cards'] [data-slot='collapsible-trigger']".to_json}).innerText").to_s.include?("$150,278.00")
end
expect("every row is closed, its panel hidden") do
  count("#{block} [data-astryx-component-table-toggle][aria-expanded='false']") == 13 && count("#{block} tr[data-expansion-panel]:not([hidden])").zero?
end
expect("the YTD change tokens read as the original's, the cards' rises red") do
  shown.("#{bank} [data-slot='astryx-component-token']") == [ "+13.4%", "−3.7%", "+7.9%", "−2.3%" ] &&
    js("Array.from(document.querySelectorAll(#{"#{cards} [data-slot='astryx-component-token']".to_json})).filter((t) => t.getClientRects().length).map((t) => t.dataset.color)") == %w[red red red]
end
expect("no column is sorted, and each Sort button says it sorts ascending") do
  count("#{block} th[aria-sort]").zero? && sorted.("bank", "change") == [ nil, "Sort ascending" ]
end
expect("a Sort button and its heading are named by the column's label") do
  label = js("document.querySelector(#{sort_button.("bank", "available").to_json}).getAttribute('aria-labelledby')")
  js("document.getElementById(#{label.to_json})?.textContent.trim()") == "Available" &&
    attr(heading.("bank", "available"), "aria-labelledby") == label
end
expect("below 720px only: the compact column is not drawn on a wide page") do
  shown.("#{bank} thead th").size == 5 && shown.("#{bank} thead th").last.include?("Change")
end

# --- sorting -------------------------------------------------------------------

click(sort_button.("bank", "change"))
expect("Change sorts ascending: aria-sort and the order follow, the button now says descending") do
  soon.call { sorted.("bank", "change") == [ "ascending", "Sort descending" ] && names.("bank") == [ "Payroll", "Treasury sweep", "Tax reserve", "Operating" ] }
end
expect("the sorted column's glyph is the up arrow") do
  shown.("#{bank} th[data-column-key='change'] [data-slot='astryx-component-table-sort'][data-direction='ascending']").size == 1 &&
    js("getComputedStyle(document.querySelector(#{"#{bank} th[data-column-key='change'] .astryx-component-table-sort-ascending".to_json})).display") != "none"
end
click(sort_button.("bank", "change"))
expect("a second press sorts descending") do
  soon.call { sorted.("bank", "change") == [ "descending", "Clear sort" ] && names.("bank") == [ "Operating", "Tax reserve", "Treasury sweep", "Payroll" ] }
end
click(sort_button.("bank", "change"))
expect("a third returns the rows to their own order, with no aria-sort") do
  soon.call { sorted.("bank", "change") == [ nil, "Sort ascending" ] && names.("bank") == [ "Operating", "Payroll", "Tax reserve", "Treasury sweep" ] }
end
click("#{bank} th[data-column-key='kind'] [data-slot='astryx-component-table-sort-label']")
expect("a press on a heading's label sorts too: Type ascending") do
  soon.call { sorted.("bank", "kind") == [ "ascending", "Sort descending" ] && names.("bank") == [ "Operating", "Payroll", "Treasury sweep", "Tax reserve" ] }
end
js("void document.querySelector(#{sort_button.("cards", "utilization").to_json}).scrollIntoView({ block: 'center' })")
focus(sort_button.("cards", "utilization"))
press("Enter")
expect("Enter on a Sort button sorts: utilization by each card's share of its limit") do
  soon.call { names.("cards") == [ "Vendor payments", "Corporate — Engineering", "Corporate — Travel" ] && sorted.("cards", "utilization").first == "ascending" }
end
expect("sorting one table leaves the others alone") { sorted.("bank", "kind").first == "ascending" && names.("bank").first == "Operating" }

# --- the time range ------------------------------------------------------------

click(sort_button.("bank", "change"))
click("#{block} [#{data}-range-control] [data-value='1W']")
expect("1W swaps the change tokens to the week's figures, the cards still in utilization order") do
  soon.call { shown.("#{cards} [data-slot='astryx-component-token']") == [ "+1.1%", "+3.5%", "−0.2%" ] }
end
expect("and sorts again the table sorted by its change") do
  soon.call { names.("bank") == [ "Treasury sweep", "Operating", "Payroll", "Tax reserve" ] && shown.("#{bank} [data-slot='astryx-component-token']") == [ "−1.7%", "−0.1%", "+0.8%", "+1.1%" ] }
end

# --- a row's detail panel ------------------------------------------------------

expect("a closed panel holds a skeleton of the chart's height") do
  js("document.querySelectorAll(#{"#{panel.("bank-1")}[hidden] [data-slot='skeleton'][aria-hidden='true']".to_json}).length") == 1
end
js("void document.querySelector(#{toggle.("bank-1").to_json}).scrollIntoView({ block: 'center' })")
click(toggle.("bank-1"))
expect("the toggle opens the row: its panel shows and the toggle says Collapse row") do
  soon.call { attr(toggle.("bank-1"), "aria-expanded") == "true" && attr(toggle.("bank-1"), "aria-label") == "Collapse row" && visible?(panel.("bank-1")) }
end
expect("the chart is laid out over its skeleton, which then goes") { soon.call { drawn.("bank-1") } }
expect("the week's chart writes its dates, first and last inside the chart") do
  soon.call { ticks.("bank-1").first == "Sep 24" && ticks.("bank-1").last == "Sep 30" && ticks.("bank-1").size.between?(3, 5) }
end
expect("the open row takes no wash: its fill is the card's, as the closed rows'") do
  js("getComputedStyle(document.querySelector(#{row.("bank-1").to_json})).backgroundColor") ==
    js("getComputedStyle(document.querySelector(#{row.("bank-3").to_json})).backgroundColor")
end
expect("the open row gives its rule to its panel") do
  js("getComputedStyle(document.querySelector(#{"#{row.("bank-1")} > td".to_json})).borderBottomWidth") == "0px" &&
    js("getComputedStyle(document.querySelector(#{"#{panel.("bank-1")} > td".to_json})).borderBottomWidth") == "1px"
end
click("#{block} [#{data}-range-control] [data-value='YTD']")
expect("YTD sends the chart its 273 days and the original's five dates") do
  soon.call do
    ticks.("bank-1") == [ "Jan 1", "Mar 10", "May 17", "Jul 24", "Sep 30" ] &&
      js("document.querySelectorAll(#{"#{plot.("bank-1")} [data-slot='chart-active-dot'][data-key='value']".to_json}).length") == 273
  end
end
expect("the dashed reference line sits where the window opened") do
  soon.call do
    js(<<~JS)
      (() => {
        const plot = document.querySelector(#{plot.("bank-1").to_json});
        const svg = plot.querySelector('[data-slot="chart-svg"]').getBoundingClientRect();
        const first = Number(plot.querySelector('[data-slot="chart-area-stroke"]').getAttribute('d').match(/^M[\\d.-]+,([\\d.-]+)/)[1]);
        const line = plot.querySelector('.astryx-template-table-collapsible-baseline line').getBoundingClientRect();
        return Math.abs(svg.top + first - (line.top + line.height / 2)) < 1.5 && Math.abs(line.left - svg.left) < 1 && line.width > svg.width - 6;
      })()
    JS
  end
end
expect("Operating rose over the year: its line is the data green") do
  js("getComputedStyle(document.querySelector(#{"#{plot.("bank-1")} [data-slot='chart-area-stroke'][data-key='value']".to_json})).stroke") == "rgb(11, 153, 31)"
end
click(toggle.("bank-2"))
expect("Payroll fell over the year: its chart is the data red") do
  soon.call { drawn.("bank-2") && js("getComputedStyle(document.querySelector(#{"#{plot.("bank-2")} [data-slot='chart-area-stroke'][data-key='value']".to_json})).stroke") == "rgb(245, 57, 79)" }
end
js("void document.querySelector(#{"#{plot.("bank-1")} [data-slot='chart-svg']".to_json}).scrollIntoView({ block: 'center' })")
wait(0.3)
hover("#{plot.("bank-1")} [data-slot='chart-svg']")
tip = ->(id) { js("(() => { const tip = document.querySelector(#{"#{plot.(id)} [data-slot='chart-tooltip-content']".to_json}); return tip && tip.getClientRects().length ? tip.innerText : '' })()").to_s }
expect("hovering a chart shows the day and its amount in whole dollars") do
  soon.call { tip.("bank-1").match?(/\A[A-Z][a-z]{2} \d{1,2}\s+\$\d{1,3}(,\d{3})*\z/) }
end
expect("the group's other open chart follows the hover") do
  soon.call { tip.("bank-2").match?(/\$\d/) && tip.("bank-2").split.first(2) == tip.("bank-1").split.first(2) }
end
shot("tooltip")
hover("#{block} h1")

click(sort_button.("bank", "available"))
click(sort_button.("bank", "available"))
expect("a sort carries each open panel with its row") do
  soon.call do
    names.("bank") == [ "Treasury sweep", "Operating", "Tax reserve", "Payroll" ] &&
      js("document.querySelector(#{row.("bank-1").to_json}).nextElementSibling.id") == panel_id.("bank-1")
  end
end
click(toggle.("bank-4"))
expect("a row the sort moved opens onto a laid-out chart") { soon.call { drawn.("bank-4") } }

# --- groups and Expand all ------------------------------------------------------

trigger = ->(group) { "#{block} [#{data}-group='#{group}'] [data-slot='collapsible-trigger']" }
click(trigger.("cards"))
expect("a group's trigger closes it: its table hides") do
  soon.call { attr(trigger.("cards"), "aria-expanded") == "false" && !visible?(cards) }
end
click("#{block} [#{data}-expand-all]")
expect("Expand all opens every group and every row, then reads Collapse all") do
  soon.call do
    count("#{block} [#{data}-group] [data-slot='collapsible'][data-open]") == 4 && count("#{block} [data-astryx-component-table-toggle][aria-expanded='true']") == 13 &&
      count("#{block} tr[data-expansion-panel]:not([hidden])") == 13 && text("#{block} [#{data}-expand-all]") == "Collapse all"
  end
end
expect("every chart is laid out") { soon.call { %w[bank-1 card-2 proc-3 inv-3].all? { |id| drawn.(id) } } }
click(toggle.("inv-2"))
expect("closing one row brings Expand all back") { soon.call { text("#{block} [#{data}-expand-all]") == "Expand all" } }
click("#{block} [#{data}-expand-all]")
click("#{block} [#{data}-expand-all]")
expect("Collapse all closes every group and every row") do
  soon.call do
    count("#{block} [#{data}-group] [data-slot='collapsible'][data-closed]") == 4 && count("#{block} [data-astryx-component-table-toggle][aria-expanded='true']").zero? &&
      text("#{block} [#{data}-expand-all]") == "Expand all"
  end
end
click("#{block} [#{data}-expand-all]")
expect("and Expand all opens them again") { soon.call { count("#{block} [#{data}-group] [data-slot='collapsible'][data-open]") == 4 } }

# --- the compact columns -----------------------------------------------------------

js("document.querySelector(#{block.to_json}).parentElement.style.width = '600px'")
expect("below 720px of content each table keeps the toggle, the name and its headline") do
  soon.call do
    shown.("#{bank} thead th").size == 3 && shown.("#{cards} thead th")[2].start_with?("Balance") &&
      shown.("#{table.("processors")} thead th")[2].start_with?("Pending payout")
  end
end
expect("the compact cell holds the figure over the change, a card's rise in the error colour") do
  cell = "#{row.("card-1")} > td:last-child"
  js("document.querySelector(#{cell.to_json}).innerText").to_s.split == [ "$41,823.00", "19.8%" ] && count("#{cell} .text-destructive:not([hidden])") == 1
end
expect("no table runs wider than its card") { %w[bank cards processors investments].all? { |group| fits.(group) } }
expect("an open chart is laid out again at the narrower width") do
  soon.call { drawn.("bank-1") && js("document.querySelector(#{"#{plot.("bank-1")} [data-slot='chart-svg']".to_json}).viewBox.baseVal.width") <= 520 }
end
shot("compact")
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
expect("and the wide columns come back on a wide page") { soon.call { shown.("#{bank} thead th").size == 5 } }
