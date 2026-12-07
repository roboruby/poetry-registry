# frozen_string_literal: true

# The tooltip rides beside the pointer, as the original's does: 10 px below
# and to the right of it, or on its other side by the chart's edge, so it
# moves when the pointer moves within one month. The line's dots are hollow
# rings in the series' colour, and the line chart's last x label, W8, is
# drawn whole inside the chart, with no drawing past the chart's edge.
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
hover w5
expect("over the W5 dot the line chart's tooltip shows beside the pointer") { beside.call(users, w5) }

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
