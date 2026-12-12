# frozen_string_literal: true

# The dashboard at rest shows production over the last day: four tiles
# with a 90-sample sparkline each, the latency and traffic charts with the
# day's six time ticks, the 90-day roster of six services, and the rail of
# six alerts over the ten production hosts, worst first. The Live dot's
# tooltip opens on hover and the chart's on hover. 7d swaps both charts'
# series and lengthens the sparklines; Staging swaps the tiles, scales the
# charts and leaves two hosts; eu-west-1 filters the hosts, the roster and
# the context line; a region with no hosts shows both empty states. On a
# block wider than 1024px the rail sits beside the content, its headers
# pinned while it scrolls; on a narrower one it folds under the roster as
# two cards.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-dashboard-alert-rail']"
data = "data-astryx-template-dashboard-alert-rail"
latency = "#{block} [#{data}-chart='latency']"
traffic = "#{block} [#{data}-chart='traffic']"
panel = "#{block} [data-slot='astryx-component-layout-panel']"
content = "#{block} [data-slot='astryx-component-layout-content']"
tiles = "#{block} [#{data}-when-environment] h2"
breakdown = "#{block} [#{data}-item='hosts'] [data-slot='astryx-component-item-label']"
roster = "#{block} [#{data}-item='services'] h4"

# The words of the elements a selector finds that are drawn on the page.
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((node) => node.getClientRects().length > 0).map((node) => node.textContent.trim())")
end
# The rendered words of the n-th element a selector finds.
words = ->(selector, nth = 0) { js("(document.querySelectorAll(#{selector.to_json})[#{nth}] || {}).innerText || ''").to_s.gsub(/\s+/, " ").strip }
# The points of each sparkline drawn.
sparks = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} [data-slot='sparkline-line']".to_json})).filter((line) => line.getClientRects().length > 0)" \
     ".map((line) => line.getAttribute('points').trim().split(/\\s+/).length)")
end
# A chart's first row, as its live payload holds it.
first_row = ->(chart) { js("JSON.parse(document.querySelector(#{"#{chart} [data-slot='chart-live-payload']".to_json}).textContent).spec.data[0]") }
# How many elements a selector finds, drawn or not (a chart's hover markers wait hidden).
markers = ->(selector) { js("document.querySelectorAll(#{selector.to_json}).length") }
# Where the layout's parts are.
box = lambda do |selector|
  js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return { left: r.left, right: r.right, top: r.top, bottom: r.bottom, width: r.width }; })()").transform_keys(&:to_sym)
end
choose = lambda do |filter, index|
  click("#dashboard-alert-rail-#{filter}")
  soon.call { visible?("#dashboard-alert-rail-#{filter}-option-#{index}") }
  click("#dashboard-alert-rail-#{filter}-option-#{index}")
end

# --- at rest -------------------------------------------------------------------

expect("the header reads its title and when it was updated") do
  text("#{block} h1") == "Service Health Monitor" && words.("#{block} [data-slot='astryx-component-layout-header'] time") == "5 months ago"
end
expect("the production tiles show their four figures") { shown.(tiles) == [ "98.6%", "1.84%", "512 ms", "99.98%" ] }
expect("each tile draws the day's 90-sample sparkline") { sparks.call == [ 90, 90, 90, 90 ] }
expect("the latency chart draws p50, p95 and p99, each in its own colour") do
  js(<<~JS) == [ %w[p50 p95 p99], 3 ]
    (() => {
      const lines = Array.from(document.querySelectorAll(#{"#{latency} [data-slot='chart-line']".to_json}));
      return [lines.map((line) => line.dataset.key), new Set(lines.map((line) => getComputedStyle(line).stroke)).size];
    })()
  JS
end
expect("the traffic chart draws a line a region") do
  js("Array.from(document.querySelectorAll(#{"#{traffic} [data-slot='chart-line']".to_json})).map((line) => line.dataset.key)") == %w[useast uswest euwest]
end
expect("the charts have been laid out at their measured size") do
  soon.call { attr("#{latency} [data-slot='chart-svg']", "data-fit") == "fitted" && attr("#{traffic} [data-slot='chart-svg']", "data-fit") == "fitted" }
end
expect("the time axis writes the day's six ticks and nothing between") do
  soon.call { shown.("#{latency} [data-slot='chart-x-axis'] text") == %w[00:00 04:50 09:30 14:20 19:00 23:50] }
end
expect("the latency axis writes its figures in ms, the traffic axis bare") do
  ticks = shown.("#{latency} [data-slot='chart-y-axis'] text")
  ticks.size > 2 && ticks.all? { |tick| tick.end_with?(" ms") } && shown.("#{traffic} [data-slot='chart-y-axis'] text").none? { |tick| tick.include?("rpm") }
end
expect("the rail lists the six alerts, firing first") do
  shown.("#{block} .astryx-template-dashboard-alert-rail-section:first-child [data-slot='astryx-component-item-label']").first(3) ==
    [ "search-indexer 5xx rate above 5%", "checkout-api p99 latency above 500ms", "notifications queue depth climbing" ] &&
    count("#{block} .astryx-template-dashboard-alert-rail-section:first-child [data-slot='astryx-component-item']") == 6
end
expect("the breakdown lists the ten production hosts worst first, its badge counting them") do
  hosts = shown.(breakdown)
  hosts.size == 10 && hosts.first(2) == %w[search-indexer checkout-api] && text("#{block} [#{data}-count='hosts']") == "10"
end
expect("the roster draws one strip a service, alphabetical") do
  shown.(roster) == %w[auth checkout-api edge-cdn notifications payments search-indexer]
end
expect("checkout-api's strip is at its worst status, one image of 90 days") do
  js(<<~JS) == [ "Degraded", "90-day uptime for checkout-api: 10 degraded days, 1 with downtime.", 90, "Today — Partial degradation", "99.55% uptime" ]
    (() => {
      const row = Array.from(document.querySelectorAll(#{"#{block} [#{data}-item='services']".to_json})).find((node) => !node.hidden && node.querySelector('h4').textContent.trim() === 'checkout-api');
      const strip = row.querySelector('[role="img"][aria-label]:not(.astryx-component-status-dot)');
      const days = strip.children;
      return [row.querySelector('.astryx-component-status-dot').getAttribute('aria-label'), strip.getAttribute('aria-label'), days.length,
              days[days.length - 1].getAttribute('title'), Array.from(row.querySelectorAll('.astryx-component-text')).pop().textContent.trim()];
    })()
  JS
end
expect("the breakdown and the roster restate Production · All regions") do
  words.("#{block} .astryx-template-dashboard-alert-rail-section-header", 1).end_with?("Production · All regions") &&
    js("Array.from(document.querySelectorAll(#{"#{block} .astryx-component-text".to_json})).map((node) => node.innerText.trim()).includes('Daily uptime over the last 90 days · Production · All regions')")
end

# --- tooltips -------------------------------------------------------------------

live = "#{block} [data-slot='astryx-component-layout-header'] .astryx-component-status-dot"
js("void document.querySelector(#{live.to_json}).scrollIntoView({ block: 'center' })")
wait(0.3)
hover(live)
expect("the Live dot's tooltip opens on hover") do
  soon.call do
    js("Array.from(document.querySelectorAll('[data-slot=\"tooltip-content\"]')).some((tip) => tip.getClientRects().length > 0 && tip.textContent.trim() === 'Auto-refreshing every 30s')")
  end
end
hover("#{latency} [data-slot='chart-svg']")
expect("hovering the latency chart shows a time and its three percentiles") do
  soon.call do
    tip = js("(() => { const tip = document.querySelector(#{"#{latency} [data-slot='chart-tooltip-content']".to_json}); return tip && tip.offsetParent ? tip.innerText : '' })()").to_s
    tip.match?(/\d\d:\d\d/) && %w[p50 p95 p99].all? { |name| tip.include?(name) }
  end
end
shot("tooltip")

# --- the time window --------------------------------------------------------------

click(text: "7d")
expect("7d writes the week's days on the time axis") do
  soon.call { shown.("#{latency} [data-slot='chart-x-axis'] text") == %w[Mon Tue Wed Thu Fri Sat Sun] }
end
expect("and swaps both charts to its 168 hourly samples") do
  markers.("#{latency} [data-slot='chart-active-dot'][data-key='p50']") == 168 && markers.("#{traffic} [data-slot='chart-active-dot'][data-key='useast']") == 168
end
expect("7d lengthens every sparkline to 120 samples") { soon.call { sparks.call == [ 120, 120, 120, 120 ] } }
expect("the latency axis keeps its unit after the swap") { shown.("#{latency} [data-slot='chart-y-axis'] text").all? { |tick| tick.end_with?(" ms") } }

# --- the environment ----------------------------------------------------------------

choose.("environment", 1)
expect("Staging swaps the tiles' figures") { soon.call { shown.(tiles) == [ "99.4%", "0.42%", "338 ms", "99.95%" ] } }
expect("Staging leaves its two hosts, worst first, and the badge counts them") do
  soon.call { shown.(breakdown) == %w[search-indexer checkout-api] && text("#{block} [#{data}-count='hosts']") == "2" }
end
expect("and its two services in the roster") { shown.(roster) == %w[checkout-api search-indexer] }
expect("Staging scales the charts to its share of production") do
  soon.call { first_row.(latency)["p50"] == 40 && first_row.(traffic)["useast"] == 1419 }
end
expect("the context line reads Staging · All regions") do
  words.("#{block} .astryx-template-dashboard-alert-rail-section-header", 1).end_with?("Staging · All regions")
end

# --- the region ------------------------------------------------------------------------

choose.("environment", 0)
choose.("region", 3)
expect("eu-west-1 filters production's hosts to its three, worst first") do
  soon.call { shown.(breakdown) == %w[edge-cdn checkout-api payments] && text("#{block} [#{data}-count='hosts']") == "3" }
end
expect("the roster keeps the services there, checkout-api now healthy") do
  shown.(roster) == %w[checkout-api edge-cdn payments] &&
    js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-item='services']".to_json})).find((node) => !node.hidden && node.querySelector('h4').textContent.trim() === 'checkout-api')" \
       ".querySelector('.astryx-component-status-dot').getAttribute('aria-label')") == "Healthy"
end
expect("the context lines read Production · eu-west-1") do
  words.("#{block} .astryx-template-dashboard-alert-rail-section-header", 1).end_with?("Production · eu-west-1") &&
    js("Array.from(document.querySelectorAll(#{"#{block} .astryx-component-text".to_json})).map((node) => node.innerText.trim()).includes('Daily uptime over the last 90 days · Production · eu-west-1')")
end
choose.("environment", 1)
expect("Staging in eu-west-1 has no hosts: both lists show their empty state and the badge 0") do
  soon.call do
    shown.(breakdown).empty? && shown.(roster).empty? && text("#{block} [#{data}-count='hosts']") == "0" &&
      shown.("#{block} [#{data}-empty] [data-slot='empty-title']") == [ "No services in this view" ] * 2
  end
end
choose.("region", 0)
expect("All regions brings staging's hosts back") { soon.call { shown.(breakdown) == %w[search-indexer checkout-api] && shown.("#{block} [#{data}-empty]").empty? } }

click(text: "1d")
expect("1d brings back the day's ticks and 90-sample sparklines") do
  soon.call { shown.("#{latency} [data-slot='chart-x-axis'] text") == %w[00:00 04:50 09:30 14:20 19:00 23:50] && sparks.call == [ 90, 90, 90, 90 ] }
end

# --- the rail ------------------------------------------------------------------------------

expect("on a block wider than 1024px the rail is a 400px column beside the content") do
  rail = box.(panel)
  main = box.(content)
  rail[:width].round == 400 && rail[:left] >= main[:right] - 1 && (rail[:top] - main[:top]).abs < 1
end
expect("its section headers pin while the rail scrolls") do
  js("document.querySelector(#{panel.to_json}).scrollTop = 160")
  soon.call do
    js("getComputedStyle(document.querySelector('.astryx-template-dashboard-alert-rail-section-header')).position") == "sticky" &&
      (box.("#{block} .astryx-template-dashboard-alert-rail-section-header")[:top] - box.(panel)[:top]).abs < 1
  end
end
js("document.querySelector(#{panel.to_json}).scrollTop = 0")
js("document.querySelector(#{block.to_json}).parentElement.style.width = '900px'")
expect("on a block 900px wide the rail folds under the content, full width") do
  soon.call do
    rail = box.(panel)
    main = box.(content)
    rail[:top] >= main[:bottom] - 1 && (rail[:width] - main[:width]).abs < 1
  end
end
expect("as two cards whose headers no longer pin") do
  js(<<~JS) == [ "static", "1px", "1px" ]
    (() => {
      const sections = document.querySelectorAll('.astryx-template-dashboard-alert-rail-section');
      return [getComputedStyle(sections[0].querySelector('.astryx-template-dashboard-alert-rail-section-header')).position,
              getComputedStyle(sections[0]).borderTopWidth, getComputedStyle(sections[1]).borderTopWidth];
    })()
  JS
end
js("document.querySelector(#{block.to_json}).parentElement.style.width = '330px'")
expect("on a block 330px wide the time axis drops the labels that would crowd, keeping the last 5px apart") do
  soon.call do
    axis = js(<<~JS)
      (() => {
        const ticks = Array.from(document.querySelectorAll(#{"#{latency} [data-slot='chart-x-axis'] text".to_json})).filter((tick) => tick.getClientRects().length > 0);
        const boxes = ticks.map((tick) => tick.getBoundingClientRect());
        return { words: ticks.map((tick) => tick.textContent), gaps: boxes.slice(1).map((box, i) => box.left - boxes[i].right) };
      })()
    JS
    axis["words"].size.between?(2, 5) && axis["words"].last == "23:50" && axis["gaps"].all? { |gap| gap >= 4.5 }
  end
end
note("the time axis at 330px", shown.("#{latency} [data-slot='chart-x-axis'] text").join(" "))
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
expect("and returns beside the content when the block widens again") { soon.call { box.(panel)[:left] >= box.(content)[:right] - 1 } }
expect("with the six labels of the day back on its time axis") do
  soon.call { shown.("#{latency} [data-slot='chart-x-axis'] text") == %w[00:00 04:50 09:30 14:20 19:00 23:50] }
end
