# frozen_string_literal: true

# The dashboard at rest shows all platforms over 30 days: 128,400
# visitors and 4.9% end-to-end in the header, four tiles, the funnel's
# five bars in their stage colours over a value axis whose ticks sit on
# the chart's rules, its four steps with their drop-off tokens, the
# conversion trend with its six week ticks, and eight retention cohorts
# coloured by band. A bar's hover card reads the stage, its users and
# share of the top, and its share of the step before. A segment swaps
# the tiles, the bars, the steps, the axis, the header and the hint; a
# window changes only the visitor count and the hint, never the bars.
# Export shows its demo toast, one at a time. On a narrow block the
# funnel's value axis drops the ticks that would crowd, keeping the last.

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

block = "[data-slot='astryx-template-dashboard-cohort-funnel']"
data = "data-astryx-template-dashboard-cohort-funnel"
funnel = "#{block} [#{data}-chart='funnel']"
trend = "#{block} .astryx-template-dashboard-cohort-funnel-trend"
header = "#{block} [data-slot='astryx-component-layout-header']"
tiles = "#{block} [#{data}-when-segment] .astryx-component-card-padding-4 h1"
steps = "#{block} .astryx-template-dashboard-cohort-funnel-steps h2"
tokens = "#{block} .astryx-template-dashboard-cohort-funnel-steps .astryx-component-token"
ticks = "#{funnel} .astryx-template-dashboard-cohort-funnel-ticks span"
toast_words = "Demo: this funnel and cohort report would export here"

# The words of the elements a selector finds that are drawn on the page.
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((node) => node.getClientRects().length > 0).map((node) => node.textContent.trim())")
end
# The rendered words of the first element a selector finds, on one line.
words = ->(selector) { js("(document.querySelector(#{selector.to_json}) || {}).innerText || ''").to_s.gsub(/\s+/, " ").strip }
# The summary line under the heading.
summary = -> { words.("#{header} h1 + .astryx-component-text") }
# The funnel card's hint under its heading.
hint = -> { js("Array.from(document.querySelectorAll(#{"#{block} h2".to_json})).find((h) => h.textContent.trim() === 'Conversion funnel').nextElementSibling.innerText.trim()") }
# A bar's path, and the funnel's first row as its live payload holds it.
bar = ->(index) { attr("#{funnel} [data-slot='chart-bar'][data-index='#{index}']", "d") }
first_row = -> { js("JSON.parse(document.querySelector(#{"#{funnel} [data-slot='chart-live-payload']".to_json}).textContent).spec.data[0]") }
# The funnel's hover card, while it shows.
card = lambda do
  js("(() => { const tip = document.querySelector(#{"#{funnel} [data-slot='chart-tooltip-content']".to_json}); " \
     "return tip && tip.getClientRects().length > 0 ? tip.innerText.split('\\n').map((line) => line.trim()).filter(Boolean) : [] })()")
end
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
choose = lambda do |index|
  click("#dashboard-cohort-funnel-segment")
  soon.call { visible?("#dashboard-cohort-funnel-segment-option-#{index}") }
  click("#dashboard-cohort-funnel-segment-option-#{index}")
end
hover_bar = lambda do |index|
  js("void document.querySelector(#{funnel.to_json}).scrollIntoView({ block: 'center' })")
  wait(0.3)
  hover("#{funnel} [data-slot='chart-bar'][data-index='#{index}']")
end

# --- at rest -------------------------------------------------------------------

expect("the header reads its title, the 30-day visitors and the end-to-end conversion") do
  text("#{block} h1") == "Funnel & cohort analytics" && summary.call == "128,400 visitors · 4.9% end-to-end conversion"
end
expect("all platforms' four tiles show their figures") { shown.(tiles) == [ "32.1%", "54.9%", "40.3%", "43.2%" ] }
expect("a rising tile's change is in the success colour, a falling one's in the error colour") do
  js(<<~JS) == [ [ "+1.8 pts vs. prior", "success" ], [ "-1.1 pts vs. prior", "error" ] ]
    (() => {
      const cards = Array.from(document.querySelectorAll(#{"#{block} .astryx-component-card-padding-4".to_json})).filter((card) => card.getClientRects().length > 0);
      return [cards[0], cards[2]].map((card) => {
        const icon = card.querySelector('svg');
        const tone = ['success', 'error'].find((name) => icon.classList.contains(`astryx-component-icon-${name}`)) || '';
        return [card.querySelector('[data-type="supporting"]').textContent.trim(), tone];
      });
    })()
  JS
end
expect("the funnel card's hint reads All platforms · 30d") { hint.call == "All platforms · 30d" }
expect("the funnel draws its five stages, each bar in its own colour") do
  js(<<~JS) == [ 5, 5, [ "Visited site", "Signed up", "Activated", "Subscribed", "Retained 30d" ] ]
    (() => {
      const bars = Array.from(document.querySelectorAll(#{"#{funnel} [data-slot='chart-bar']".to_json}));
      const labels = Array.from(document.querySelectorAll(#{"#{funnel} [data-slot='chart-y-axis'] text".to_json})).map((t) => t.textContent);
      return [bars.length, new Set(bars.map((b) => getComputedStyle(b).fill)).size, labels];
    })()
  JS
end
expect("the funnel has been laid out at its measured size") { soon.call { attr("#{funnel} [data-slot='chart-svg']", "data-fit") == "fitted" } }
expect("its value axis writes 0 to 140000 in steps of 35000") { shown.(ticks) == %w[0 35000 70000 105000 140000] }
expect("each value tick is centred on one of the chart's rules") do
  soon.call do
    js(<<~JS)
      (() => {
        const rules = Array.from(document.querySelectorAll(#{"#{funnel} [data-slot='chart-grid'] line".to_json})).map((line) => { const r = line.getBoundingClientRect(); return r.left + r.width / 2; });
        const marks = Array.from(document.querySelectorAll(#{ticks.to_json})).filter((tick) => tick.getClientRects().length > 0).map((tick) => { const r = tick.getBoundingClientRect(); return r.left + r.width / 2; });
        return rules.length === 5 && marks.length === 5 && marks.every((mark, i) => Math.abs(mark - rules[i]) < 1);
      })()
    JS
  end
end
expect("the steps show each conversion, leaky ones red") do
  shown.(steps) == [ "32.1%", "54.9%", "40.3%", "69.2%" ] && shown.(tokens) == [ "-68%", "-45%", "-60%", "-31%" ] &&
    js("Array.from(document.querySelectorAll(#{tokens.to_json})).filter((t) => t.getClientRects().length > 0).map((t) => t.dataset.color)") == %w[red green red green]
end
expect("the trend draws its three rates over six week ticks, the values in percent") do
  js("Array.from(document.querySelectorAll(#{"#{trend} [data-slot='chart-line']".to_json})).map((line) => line.dataset.key)") == %w[signup activate subscribe] &&
    shown.("#{trend} [data-slot='chart-x-axis'] text").reject(&:empty?) == %w[W1 W6 W11 W16 W21 W26] &&
    shown.("#{trend} [data-slot='chart-y-axis'] text").all? { |tick| tick.end_with?("%") }
end
expect("the cohort table holds eight cohorts, the oldest with eight weeks and the newest with one") do
  rows = "#{block} table[aria-label='Weekly retention cohorts'] tbody tr"
  count(rows) == 8 && count("#{rows}:first-child .astryx-component-token") == 8 && count("#{rows}:last-child .astryx-component-token") == 1 &&
    shown.("#{rows}:last-child td").last == "—"
end
expect("each share takes its band's colour") do
  js(<<~JS) == [ [ "100%", "green" ], [ "62%", "teal" ], [ "48%", "yellow" ], [ "37%", "orange" ], [ "31%", "red" ] ]
    (() => {
      const cells = Array.from(document.querySelectorAll(#{"#{block} table[aria-label='Weekly retention cohorts'] tbody tr:first-child .astryx-component-token".to_json}));
      return [0, 1, 2, 4, 7].map((i) => [cells[i].textContent.trim(), cells[i].dataset.color]);
    })()
  JS
end

# --- the funnel's hover card ----------------------------------------------------------

hover_bar.(0)
expect("hovering the top bar shows its stage, users and share of the top, and no step before") do
  soon.call { card.call == [ "Visited site", "128,400 users · 100.0% of top" ] }
end
hover_bar.(1)
expect("hovering the second bar adds its share of the step before") do
  soon.call { card.call == [ "Signed up", "41,200 users · 32.1% of top", "32.1% from previous step" ] }
end
shot("funnel-card")
hover("#{block} h1")

# --- the segment ---------------------------------------------------------------------------

before = bar.(0)
choose.(2)
expect("iOS swaps the tiles' figures") { soon.call { shown.(tiles) == [ "35.2%", "61.5%", "44.1%", "47.5%" ] } }
expect("and the header's visitors and end-to-end conversion") { summary.call == "27,300 visitors · 6.8% end-to-end conversion" }
expect("and the hint") { hint.call == "iOS · 30d" }
expect("and the funnel's bars") { soon.call { first_row.call == { "label" => "Visited site", "users" => 27_300 } && bar.(1) != before } }
expect("and the value axis") { shown.(ticks) == %w[0 7000 14000 21000 28000] }
expect("and the steps") { shown.(steps) == [ "35.2%", "61.5%", "44.1%", "71.2%" ] && shown.(tokens) == [ "-65%", "-39%", "-56%", "-29%" ] }
hover_bar.(3)
expect("a bar's card reads the new segment's figures") do
  soon.call { card.call == [ "Subscribed", "2,600 users · 9.5% of top", "44.1% from previous step" ] }
end
hover("#{block} h1")

# --- the funnel window -----------------------------------------------------------------------

bars = (0..4).map { |index| bar.(index) }
click(text: "7d")
expect("7d scales the header's visitors to the week") { soon.call { summary.call == "6,552 visitors · 6.8% end-to-end conversion" } }
expect("and names the week in the hint") { hint.call == "iOS · 7d" }
expect("but leaves the funnel's bars, steps and axis as they were") do
  stays.call { (0..4).map { |index| bar.(index) } == bars && first_row.call["users"] == 27_300 } &&
    shown.(steps).first == "35.2%" && shown.(ticks).last == "28000"
end
click(text: "90d")
expect("90d scales it to the quarter") { soon.call { summary.call == "84,630 visitors · 6.8% end-to-end conversion" && hint.call == "iOS · 90d" } }
choose.(0)
expect("All platforms over 90 days") { soon.call { summary.call == "398,040 visitors · 4.9% end-to-end conversion" && shown.(tiles).first == "32.1%" } }

# --- Export ----------------------------------------------------------------------------------------

click(text: "Export")
expect("Export shows its demo toast") { soon.call { toasts.call.include?(toast_words) } }
click(text: "Export")
expect("a second Export replaces the first") { soon.call { toasts.call.count(toast_words) == 1 } && stays.call { toasts.call.count(toast_words) == 1 } }
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-dashboard-cohort-funnel") }

# --- a narrow block ------------------------------------------------------------------------------

# The value ticks drawn and not dropped as crowded, with the room between each two.
axis = lambda do
  js(<<~JS)
    (() => {
      const kept = Array.from(document.querySelectorAll(#{ticks.to_json})).filter((tick) => tick.getClientRects().length > 0 && !tick.hasAttribute(#{"#{data}-crowded".to_json}));
      const boxes = kept.map((tick) => { const range = document.createRange(); range.selectNodeContents(tick); return range.getBoundingClientRect(); });
      return { words: kept.map((tick) => tick.textContent), gaps: boxes.slice(1).map((box, i) => box.left - boxes[i].right) };
    })()
  JS
end
expect("on a wide block the value axis keeps all five ticks") { axis.call["words"] == %w[0 35000 70000 105000 140000] }
js("document.querySelector(#{block.to_json}).parentElement.style.width = '330px'")
expect("on a block 330px wide it drops the ticks that would crowd, keeping the last, each 5px apart") do
  soon.call do
    held = axis.call
    held["words"].size.between?(1, 4) && held["words"].last == "140000" && held["gaps"].all? { |gap| gap >= 4.5 }
  end
end
note("the value axis at 330px", axis.call["words"].join(" "))
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
expect("and writes all five again when the block widens") { soon.call { axis.call["words"] == %w[0 35000 70000 105000 140000] } }
