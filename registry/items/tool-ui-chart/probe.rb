# frozen_string_literal: true

# The tooltip rides beside the pointer, as the original's does: 10 px below
# and to the right of it, or on its other side by the chart's edge, so it
# moves when the pointer moves within one month. The line's dots are hollow
# rings in the series' colour, and the one under the pointer grows to the
# original's active dot: solid, radius 6, with no ring (Recharts strokes it
# white and the original's chart container makes that stroke transparent).
# The line chart's last x label, W8, is drawn whole inside the chart, with
# no drawing past the chart's edge.
revenue = '[data-tool-ui-id="chart-revenue"]'
users = '[data-tool-ui-id="chart-sessions"]'
april = ->(key) { %(#{revenue} [data-slot="chart-bar"][data-key="#{key}"][data-index="3"]) }
w5 = %(#{users} [data-slot="chart-dot"]:nth-child(5))

# Whether the chart's tooltip shows 10 px off the middle of the mark the
# pointer rests on (hover rests it there), on either side of it, within
# the 2 px a whole-pixel pointer and a rounded placement can take.
tooltip = ->(chart) { %(#{chart} [data-slot="chart-tooltip"]) }
beside = lambda do |chart, mark|
  js(<<~JS)
    (() => {
      const tip = document.querySelector(#{tooltip.call(chart).to_json});
      if (tip.hidden) return false;
      const spot = document.querySelector(#{mark.to_json}).getBoundingClientRect();
      const box = tip.getBoundingClientRect();
      const x = spot.x + spot.width / 2;
      const y = spot.y + spot.height / 2;
      const across = Math.min(Math.abs(box.left - (x + 10)), Math.abs(box.right - (x - 10)));
      const down = Math.min(Math.abs(box.top - (y + 10)), Math.abs(box.bottom - (y - 10)));
      return across <= 2 && down <= 2;
    })()
  JS
end
place = ->(chart) { js(%((() => { const box = document.querySelector(#{tooltip.call(chart).to_json}).getBoundingClientRect(); return [box.left, box.top]; })())) }

hover april.call("revenue")
expect("over April's revenue the tooltip names April") { text(%(#{revenue} [data-slot="chart-tooltip-label"])) == "Apr" }
expect("and shows beside the pointer") { beside.call(revenue, april.call("revenue")) }
first = place.call(revenue)
hover april.call("expenses")
expect("over April's expenses, the same month, it moves with the pointer") do
  beside.call(revenue, april.call("expenses")) && place.call(revenue) != first
end

expect("the line's dots are hollow rings in its colour, as wide as the line") do
  attr(w5, "fill") == "var(--background)" && attr(w5, "stroke") == "var(--color-users)" && attr(w5, "stroke-width") == "2"
end
# Whether the one point shown as active on the line chart is the row at
# +index+, drawn as the original's active dot: radius 6 (12 px across), the
# line's colour all through, no stroke.
grown = lambda do |index|
  js(<<~JS)
    (() => {
      const shown = Array.from(document.querySelectorAll('#{users} [data-slot="chart-active-dot"]'))
        .filter((dot) => getComputedStyle(dot).display !== "none");
      if (shown.length !== 1 || shown[0].dataset.index !== #{index.to_s.to_json}) return false;
      const style = getComputedStyle(shown[0]);
      const box = shown[0].getBoundingClientRect();
      const line = getComputedStyle(document.querySelector('#{users} [data-slot="chart-dot"]')).stroke;
      return style.r === "6px" && Math.abs(box.width - 12) <= 0.5 && Math.abs(box.height - 12) <= 0.5 &&
        style.fill === line && style.stroke === "none";
    })()
  JS
end
hover w5
expect("over the W5 dot the line chart's tooltip shows beside the pointer") { beside.call(users, w5) }
expect("and W5's point alone is shown grown: a solid dot of radius 6 in the line's colour, 12 px across, no ring") { grown.call(4) }
# The chart is a tab stop, and an arrow key walks its points: the next one
# is shown grown the same way.
focus %(#{users} [data-slot="chart-svg"])
press "ArrowRight"
expect("from the keyboard, ArrowRight moves to W6, shown grown the same") do
  grown.call(5) && text(%(#{users} [data-slot="chart-tooltip-label"])) == "W6"
end

expect("the last x label, W8, is drawn whole inside the chart") do
  js(<<~JS)
    (() => {
      const svg = document.querySelector('#{users} [data-slot="chart-svg"]');
      const labels = svg.querySelectorAll('[data-slot="chart-x-axis"] text');
      const last = labels[labels.length - 1];
      return last.textContent.trim() === "W8" && getComputedStyle(svg).overflow !== "visible" &&
        last.getBoundingClientRect().right <= svg.getBoundingClientRect().right + 1;
    })()
  JS
end
