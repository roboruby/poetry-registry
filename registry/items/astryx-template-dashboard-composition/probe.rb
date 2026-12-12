# frozen_string_literal: true

# The dashboard at rest reads "My Portfolio" over a menu button labelled
# "1 year", four tiles, the portfolio's value as an area chart over the
# original's axes ($200k to $320k, Oct to Oct), five top assets, eight
# market cards with a sparkline each and a table of ten trending stocks.
# Choosing a row of the time-range menu relabels the menu's button and
# changes nothing else (the chart's drawing is held). Hovering the chart
# shows a day's value in dollars. View more shows its demo toast, one at a
# time.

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

block = "[data-slot='astryx-template-dashboard-composition']"
chart = "#{block} .astryx-template-dashboard-composition-portfolio"
texts = ->(selector) { js("Array.from(document.querySelectorAll(#{selector.to_json})).map((node) => node.textContent.trim())") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
trigger = "#{block} [data-slot='dropdown-menu-trigger']"
label = -> { text("#{trigger} span") }
panel = %(document.getElementById(document.querySelector(#{trigger.to_json}).getAttribute("aria-controls")))
drawing = -> { js("Array.from(document.querySelectorAll(#{"#{chart} [data-slot='chart-area'], #{chart} [data-slot='chart-area-stroke'][data-key='value']".to_json})).map((path) => path.getAttribute('d')).join('|')") }
more = "Demo: the full market overview would open here"

# --- the page at rest --------------------------------------------------------------

expect("the visible heading is My Portfolio, an h1") { texts.("#{block} h1").first == "My Portfolio" }
expect("the menu button reads 1 year") { label.call == "1 year" }
expect("four tiles hold the original's figures") do
  texts.("#{block} .astryx-component-text[data-type='display-3']").first(4) == %w[$294,200 14.8% 2.8% 23]
end
expect("the chart draws one green area and stroke, in the original's green") do
  js(<<~JS) == [ 1, "rgb(11, 153, 31)" ]
    (() => {
      const lines = document.querySelectorAll(#{"#{chart} [data-slot='chart-area-stroke'][data-key='value']".to_json});
      return [lines.length, getComputedStyle(lines[0]).stroke];
    })()
  JS
end
expect("its axes run $200k to $320k and Oct, Jan, Apr, Jul, Oct") do
  texts.("#{chart} [data-slot='chart-y-axis'] text") == %w[$200k $240k $280k $320k] &&
    texts.("#{chart} [data-slot='chart-x-axis'] text").reject(&:empty?) == %w[Oct Jan Apr Jul Oct]
end
expect("the chart has been laid out at its measured size") { soon.call { attr("#{chart} [data-slot='chart-svg']", "data-fit") == "fitted" } }
expect("five top assets, AAPL first, each with its avatar") do
  texts.("#{block} [data-slot='astryx-component-list'] [data-slot='item-title']").first(5) == %w[AAPL MSFT NVDA VTI BND] &&
    count("#{block} [data-slot='astryx-component-list'] [data-slot='astryx-component-avatar']") == 5
end
expect("eight market cards, each with a sparkline") { count("#{block} [data-slot='sparkline'][class*='astryx-template-dashboard-composition-spark']") == 8 }
expect("a falling card's line is the original's red and a rising one's green") do
  js(<<~JS) == [ "rgb(245, 57, 79)", "rgb(11, 153, 31)" ]
    (() => {
      const lines = Array.from(document.querySelectorAll(#{"#{block} [class*='astryx-template-dashboard-composition-spark'] [data-slot='sparkline-line']".to_json}));
      return [getComputedStyle(lines[1]).stroke, getComputedStyle(lines[0]).stroke];
    })()
  JS
end
expect("the trending table holds ten rows and a trend sparkline in each") do
  count("#{block} table[aria-label='Trending stocks'] tbody tr") == 10 &&
    count("#{block} table[aria-label='Trending stocks'] [data-slot='sparkline']") == 10
end
expect("a falling row's changes are red pills and a rising row's green") do
  js(<<~JS) == [ [ "-20.67", "-5.42%", "-8.3%" ], 3, 3 ]
    (() => {
      const rows = Array.from(document.querySelectorAll(#{"#{block} table[aria-label='Trending stocks'] tbody tr".to_json}));
      const tesla = rows[6];
      const pills = Array.from(tesla.querySelectorAll("[data-slot='badge']"));
      const first = Array.from(rows[0].querySelectorAll("[data-slot='badge']"));
      return [pills.map((pill) => pill.textContent.trim()), pills.filter((pill) => pill.className.includes('badge-red')).length, first.filter((pill) => pill.className.includes('badge-green')).length];
    })()
  JS
end

# --- the time-range menu -------------------------------------------------------------

before = drawing.call
tiles = texts.("#{block} .astryx-component-text[data-type='display-3']")
click(trigger)
expect("the menu lists the six ranges") do
  soon.call do
    js(%(Array.from(#{panel}.querySelectorAll('[role^="menuitem"]')).map((row) => row.textContent.trim()))) ==
      [ "1 month", "3 months", "6 months", "1 year", "5 years", "All time" ]
  end
end
click(text: "5 years")
expect("choosing 5 years relabels the menu's button") { soon.call { label.call == "5 years" } }
expect("and nothing else changes: the chart, the tiles and the heading hold") do
  stays.call { drawing.call == before && texts.("#{block} .astryx-component-text[data-type='display-3']") == tiles && texts.("#{block} h1").first == "My Portfolio" }
end
click(trigger)
click(text: "All time")
expect("another choice relabels it again") { soon.call { label.call == "All time" } }

# --- the chart's hover card ----------------------------------------------------------

js(%(void document.querySelector(#{chart.to_json}).scrollIntoView({ block: "center" })))
wait 0.4
hover("#{chart} [data-slot='chart-svg']")
tip = "#{chart} [data-slot='chart-tooltip-content']"
expect("hovering the chart shows a day's value in dollars, and no other row") do
  soon.call do
    words = js("(() => { const tip = document.querySelector(#{tip.to_json}); return tip && tip.offsetParent ? tip.innerText.trim() : '' })()").to_s
    words.match?(/\A\$\d{3},\d{3}\z/)
  end
end
expect("the value sits in the chart's own range") do
  words = js("document.querySelector(#{tip.to_json}).innerText.trim()").to_s.delete("$,").to_i
  words.between?(200_000, 320_000)
end

# --- View more -----------------------------------------------------------------------

click(text: "View more")
expect("View more shows its demo toast") { soon.call { toasts.call.include?(more) } }
click(text: "View more")
expect("a second press replaces the first") { soon.call { toasts.call.count(more) == 1 } && stays.call { toasts.call.count(more) == 1 } }
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-dashboard-composition") }
