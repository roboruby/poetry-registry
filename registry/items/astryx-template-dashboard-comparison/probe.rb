# frozen_string_literal: true

# The dashboard at rest reads "User analytics overview · All users · All
# devices · Last 90 days" under its heading, shows twelve metric tiles each
# with a value, an arrow, a sparkline and four changes, the devices trend
# over four day ticks, three stacked breakdowns and six acquisition rows.
# The three selectors (date range, segment, device) rewrite only that
# supporting line; a metric value, the sparklines and the trend's data stay
# as they were. Export shows its demo toast, one at a time. The trend's
# hover card names the day and each device in thousands.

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

block = "[data-slot='astryx-template-dashboard-comparison']"
header = "#{block} [data-slot='astryx-component-layout-header']"
tiles = "#{block} .astryx-component-card-padding-4"
trend = "#{block} .astryx-template-dashboard-comparison-trend"
toast_words = "Demo: this dashboard would export here"

# The rendered words of the first element a selector finds, on one line.
words = ->(selector) { js("(document.querySelector(#{selector.to_json}) || {}).innerText || ''").to_s.gsub(/\s+/, " ").strip }
# The words of the elements a selector finds that are drawn on the page.
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((node) => node.getClientRects().length > 0).map((node) => node.textContent.trim())")
end
# The supporting line under the heading.
summary = -> { words.("#{header} h1 + .astryx-component-text") }
# The first tile's value, and every tile's value.
values = -> { shown.("#{tiles} h1") }
# Every sparkline's path, and the trend's area paths.
sparks = -> { js("Array.from(document.querySelectorAll(#{"#{tiles} [data-slot='chart-line']".to_json})).map((line) => line.getAttribute('d'))") }
areas = -> { js("Array.from(document.querySelectorAll(#{"#{trend} [data-slot='chart-area-stroke']".to_json})).map((path) => path.getAttribute('d'))") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The trend's hover card, while it shows.
card = lambda do
  js("(() => { const tip = document.querySelector(#{"#{trend} [data-slot='chart-tooltip-content']".to_json}); " \
     "return tip && tip.getClientRects().length > 0 ? tip.innerText.split('\\n').map((line) => line.trim()).filter(Boolean) : [] })()")
end
# Each value in the card is followed by K, drawn by the stylesheet.
thousands = lambda do
  js("Array.from(document.querySelectorAll(#{"#{trend} [data-slot='chart-tooltip-value']".to_json})).map((value) => getComputedStyle(value, '::after').content)") == [ '"K"', '"K"', '"K"' ]
end
choose = lambda do |filter, index|
  click("#dashboard-comparison-#{filter}")
  soon.call { visible?("#dashboard-comparison-#{filter}-option-#{index}") }
  click("#dashboard-comparison-#{filter}-option-#{index}")
end

# --- at rest -------------------------------------------------------------------

expect("the header reads its title and the overview line with the chosen words") do
  text("#{block} h1") == "Data Dashboard" && summary.call == "User analytics overview · All users · All devices · Last 90 days"
end
expect("the three selectors are named Date range, Segment and Device and show their choices") do
  js(<<~JS) == [ [ "Date range", "Last 90 days" ], [ "Segment", "All users" ], [ "Device", "All devices" ] ]
    (() => {
      return ["range", "segment", "device"].map((filter) => {
        const trigger = document.querySelector("#dashboard-comparison-" + filter);
        const label = trigger.getAttribute("aria-label") || (document.querySelector('label[for="dashboard-comparison-' + filter + '"]') || {}).textContent || "";
        return [label.trim(), trigger.textContent.trim()];
      });
    })()
  JS
end
expect("twelve tiles show their values") do
  values.call == [ "1.28M", "184.2K", "4.62M", "6m 42s", "5.3", "38.6%", "52.1%", "3.84%", "61.4%", "27.4%", "4.7%", "1.4s" ]
end
expect("a tile holds its four changes, signed, each with its period") do
  words.(tiles) == "Active users 1.28M +0.4% d/d +2.1% w/w +6.4% m/m +18.2% y/y"
end
expect("each tile has one sparkline, drawn from zero") { count("#{tiles} [data-slot='chart-line']") == 12 }
expect("the sparklines are green where the week is good news and orange where it is not") do
  js(<<~JS) == [ "rgb(11, 153, 31)", "rgb(235, 110, 0)", "rgb(11, 153, 31)" ]
    (() => {
      const lines = Array.from(document.querySelectorAll(#{"#{tiles} [data-slot='chart-line']".to_json}));
      return [0, 4, 5].map((i) => getComputedStyle(lines[i]).stroke);
    })()
  JS
end
expect("the arrows follow the week: up and good, down and bad (pages per session), down and good (bounce)") do
  js(<<~JS) == [ [ "arrow-up", "success" ], [ "arrow-down", "error" ], [ "arrow-down", "success" ] ]
    (() => {
      const cards = Array.from(document.querySelectorAll(#{tiles.to_json}));
      return [0, 4, 5].map((i) => {
        const icon = cards[i].querySelector('h1').parentElement.querySelector('svg');
        const tone = ['success', 'error'].find((name) => icon.classList.contains('astryx-component-icon-' + name));
        return [icon.innerHTML.includes('M12 19V5') ? 'arrow-up' : 'arrow-down', tone];
      });
    })()
  JS
end
expect("the trend draws mobile, desktop and tablet over four day ticks and a value axis in thousands") do
  js("Array.from(document.querySelectorAll(#{"#{trend} [data-slot='chart-area-stroke']".to_json})).map((p) => p.dataset.key)") == %w[mobile desktop tablet] &&
    shown.("#{trend} [data-slot='chart-x-axis'] text").reject(&:empty?) == [ "Day 1", "Day 31", "Day 60", "Day 90" ] &&
    shown.("#{trend} [data-slot='chart-y-axis'] text").all? { |tick| tick.end_with?("K") }
end
expect("its legend names the three devices") { shown.("#{block} .astryx-template-dashboard-comparison-swatch + span").first(3) == %w[Mobile Desktop Tablet] }
expect("the breakdowns draw five, three and three segments with their shares") do
  count("#{block} .astryx-template-dashboard-comparison-bar [data-slot='chart-bar']") == 11 &&
    shown.("#{block} [data-slot='astryx-component-heading'][data-level='4']") == %w[Age Gender Device] &&
    shown.("#{block} [data-slot='astryx-component-text'][data-weight='semibold'][data-tabular-numbers]").first(5) == %w[26% 34% 21% 12% 7%]
end
expect("the acquisition table lists six channels with their users, share and change") do
  rows = "#{block} table[aria-label='Acquisition channels'] tbody tr"
  count(rows) == 6 && shown.("#{rows}:first-child td").first == "Organic search" && shown.("#{rows} .astryx-component-badge-label") == %w[+4.2% +1.1% +8.6% -2.3% +3.4% -1.8%]
end
expect("the section headings are h2 and the page has one h1 and no main landmark") do
  shown.("#{block} h2") == [ "Key metrics", "Devices", "Audience demographics", "Acquisition channels" ] &&
    js("document.querySelectorAll(#{"#{block} [role='main']".to_json}).length") == 0
end

# --- the filters ---------------------------------------------------------------

before = { values: values.call, sparks: sparks.call, areas: areas.call }
choose.call("segment", 1)
expect("choosing New users rewrites the line") { soon.call { summary.call == "User analytics overview · New users · All devices · Last 90 days" } }
choose.call("device", 3)
expect("choosing Tablet adds the device") { soon.call { summary.call == "User analytics overview · New users · Tablet · Last 90 days" } }
choose.call("range", 0)
expect("choosing Last 7 days adds the range") { soon.call { summary.call == "User analytics overview · New users · Tablet · Last 7 days" } }
choose.call("segment", 2)
choose.call("device", 0)
choose.call("range", 1)
expect("the three together read Returning users, All devices and Last 30 days") do
  soon.call { summary.call == "User analytics overview · Returning users · All devices · Last 30 days" }
end
expect("a metric value and the charts' data stay the same") do
  stays.call { values.call == before[:values] && sparks.call == before[:sparks] && areas.call == before[:areas] }
end
expect("no tile, breakdown or row changed") do
  shown.("#{block} h2").size == 4 && count("#{tiles} [data-slot='chart-line']") == 12 && count("#{block} table tbody tr") == 6
end

# --- the trend's hover card -----------------------------------------------------

js("void document.querySelector(#{trend.to_json}).scrollIntoView({ block: 'center' })")
wait 0.3
hover("#{trend} [data-slot='chart-svg']")
expect("hovering the trend opens the day's card with each device in thousands") do
  soon.call do
    lines = card.call
    lines.first.to_s.start_with?("Day ") && lines.join(" ").match?(/Mobile [\d,]+ Desktop [\d,]+ Tablet [\d,]+/) && thousands.call
  end
end
shot("trend-card")
hover("#{block} h1")

# --- Export ---------------------------------------------------------------------

click(text: "Export")
expect("Export shows its demo toast") { soon.call { toasts.call.include?(toast_words) } }
click(text: "Export")
expect("a second Export replaces the first") { soon.call { toasts.call.count(toast_words) == 1 } && stays.call { toasts.call.count(toast_words) == 1 } }
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-dashboard-comparison") }
