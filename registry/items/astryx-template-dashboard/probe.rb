# frozen_string_literal: true

# The dashboard at rest draws the active users as three lines over the
# original's axes, with its legend under the chart; four headline tiles
# with a sparkline each; the regions and roles as stacked bars whose
# legends give each share of the total to two places; and the top pages
# and top events as ten rows each. Hovering the chart shows a point's
# date and its three values. Reload and each View more show their demo
# toast, one of each kind at a time. On a block 400px wide or less the
# axis drops the date before the last, which would touch it.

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

block = "[data-slot='astryx-template-dashboard']"
chart = "#{block} .astryx-template-dashboard-active-users"
texts = ->(selector) { js("Array.from(document.querySelectorAll(#{selector.to_json})).map((node) => node.textContent.trim())") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
reload = "Demo: the active-users data would reload here"

# --- the active users --------------------------------------------------------

expect("the chart draws its three series, each in its own colour") do
  js(<<~JS) == [ %w[all_users desktop mobile], 3 ]
    (() => {
      const lines = Array.from(document.querySelectorAll(#{"#{chart} [data-slot='chart-line']".to_json}));
      const strokes = new Set(lines.map((line) => getComputedStyle(line).stroke));
      return [lines.map((line) => line.dataset.key), strokes.size];
    })()
  JS
end
expect("its axis writes the original's four dates and nothing between") do
  texts.("#{chart} [data-slot='chart-x-axis'] text").reject(&:empty?) == [ "Apr 1 14:00", "Apr 1 22:00", "Apr 2 06:00", "Apr 2 14:00" ]
end
expect("its values run 0 to 120 in steps of 20") { texts.("#{chart} [data-slot='chart-y-axis'] text") == %w[0 20 40 60 80 100 120] }
expect("the legend under it names All Users, Desktop and Mobile") do
  texts.("#{block} [data-slot='astryx-template-dashboard-legend'] .astryx-component-text") == [ "All Users", "Desktop", "Mobile" ]
end
expect("the chart has been laid out at its measured size") { soon.call { attr("#{chart} [data-slot='chart-svg']", "data-fit") == "fitted" } }

hover("#{chart} [data-slot='chart-svg']")
expect("hovering the chart shows a point's date and its three values") do
  soon.call do
    words = js("(() => { const tip = document.querySelector(#{"#{chart} [data-slot='chart-tooltip-content']".to_json}); return tip && tip.offsetParent ? tip.innerText : '' })()").to_s
    words.match?(/Apr \d \d\d:\d\d/) && %w[All\ Users Desktop Mobile].all? { |name| words.include?(name) }
  end
end
shot("tooltip")
note("the tooltip", js("(() => { const tip = document.querySelector(#{"#{chart} [data-slot='chart-tooltip-content']".to_json}); return tip && tip.innerText })()"))

# --- the headline tiles ------------------------------------------------------

expect("four tiles, each with its sparkline") { count("#{block} [data-chart^='chart-dashboard-trend-'] [data-slot='chart-line']") == 4 }

# --- demographics ------------------------------------------------------------

expect("each demographics bar stacks five segments") do
  count("#{block} [data-chart='chart-dashboard-region'] [data-slot='chart-bar']") == 5 &&
    count("#{block} [data-chart='chart-dashboard-role'] [data-slot='chart-bar']") == 5
end
expect("the region legend gives each share of the total to two places") do
  texts.("#{block} [data-astryx-template-dashboard-share]").first(5) == [ "38 - 38.00%", "28 - 28.00%", "22 - 22.00%", "8 - 8.00%", "4 - 4.00%" ]
end
expect("and the role legend, Data Scientist at 12.00%") { text("#{block} [data-astryx-template-dashboard-share='data_scientist']") == "12 - 12.00%" }

# --- engagement --------------------------------------------------------------

expect("the top pages and top events tables hold ten rows each") do
  count("#{block} table[aria-label='Top pages'] tbody tr") == 10 && count("#{block} table[aria-label='Top events'] tbody tr") == 10
end
expect("a page's bar is its share of the most viewed page") do
  attr("#{block} table[aria-label='Top pages'] [role='progressbar'][aria-label='/careers views']", "aria-valuemax") == "8420"
end
expect("an event's count is written with its thousands") { texts.("#{block} table[aria-label='Top events'] tbody tr:first-child td").include?("12,300") }

# --- the demo toasts ---------------------------------------------------------

click(text: "Reload")
expect("Reload shows its demo toast") { soon.call { toasts.call.include?(reload) } }
click(text: "Reload")
expect("a second Reload replaces the first") { soon.call { toasts.call.count(reload) == 1 } && stays.call { toasts.call.count(reload) == 1 } }

click("#{block} button[data-astryx-template-dashboard-toast='demographics']")
expect("View more under Demographics shows its demo toast") do
  soon.call { toasts.call.include?("Demo: the full demographics breakdown would open here") }
end
click("#{block} button[data-astryx-template-dashboard-toast='engagement']")
expect("View more under Engagement shows its demo toast") do
  soon.call { toasts.call.include?("Demo: the full engagement report would open here") }
end
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-dashboard") }

# --- a narrow block ----------------------------------------------------------

shown = lambda do
  js("Array.from(document.querySelectorAll(#{"#{chart} [data-slot='chart-x-axis'] text".to_json}))" \
     ".filter((tick) => tick.textContent && getComputedStyle(tick).display !== 'none').map((tick) => tick.textContent)")
end
expect("on a wide block the axis shows all four dates") { shown.call.size == 4 }
js("document.querySelector(#{block.to_json}).parentElement.style.width = '390px'")
expect("on a block 390px wide the date before the last drops, as the original's axis drops one that would touch it") do
  soon.call { shown.call == [ "Apr 1 14:00", "Apr 1 22:00", "Apr 2 14:00" ] }
end
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
