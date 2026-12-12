# frozen_string_literal: true

# The review at rest shows the week-over-week comparison: the subtitle
# "Week of Jun 23 – Jun 29, 2026 vs. prior week", six tiles with their
# changes, four goal bars ("2 of 4 on track"), four trend charts and the
# commentary's three callouts. MoM and QoQ change the subtitle, every
# tile's change and the callouts, and nothing else: the trend charts, the
# goals and the hint stay. Export shows its demo toast, one at a time. A
# trend chart's tooltip opens on hover. On a block wider than 1024px the
# commentary is the 400px panel beside the content; on a narrower one it
# is at the top of the content, above the scorecards, and exactly one copy
# is drawn each time.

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

block = "[data-slot='astryx-template-dashboard-scorecard']"
panel = "#{block} [data-slot='astryx-component-layout-panel']"
content = "#{block} [data-slot='astryx-component-layout-content']"
fold = "#{block} .astryx-template-dashboard-scorecard-fold"
subtitle = "#{block} [data-slot='astryx-component-layout-header'] [data-astryx-template-dashboard-scorecard-when-period]"
tiles = "#{block} .astryx-template-dashboard-scorecard-tiles"
callout_titles = "#{block} [data-astryx-template-dashboard-scorecard-when-period] h4"
trends = "#{block} .astryx-template-dashboard-scorecard-chart"

# The words of the elements a selector finds that are drawn on the page.
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((node) => node.getClientRects().length > 0).map((node) => node.textContent.replace(/\\s+/g, ' ').trim())")
end
# Where an element is.
box = lambda do |selector|
  js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return { left: r.left, right: r.right, top: r.top, bottom: r.bottom, width: r.width }; })()").transform_keys(&:to_sym)
end
# The drawn changes of the six tiles, with the colour class of each arrow.
changes = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{tiles} [data-astryx-template-dashboard-scorecard-when-period]".to_json}))
      .filter((node) => node.getClientRects().length > 0)
      .map((node) => node.textContent.trim() + ' ' + (node.querySelector('svg').getAttribute('class').match(/astryx-component-icon-(success|warning|error)/) || [])[1])
  JS
end
# The paths of every trend chart's marks: what the data draws.
marks = lambda do
  js("Array.from(document.querySelectorAll(#{"#{trends} [data-slot='chart-area-stroke'], #{trends} [data-slot='chart-line']".to_json})).map((node) => node.getAttribute('d')).join('|')")
end
# The drawn callout titles, three at a time (the visible copy's).
callouts = -> { shown.(callout_titles) }

# --- at rest ---------------------------------------------------------------------

expect("the header reads its title, the week's subtitle and when it was generated") do
  text("#{block} h1") == "Weekly Business Review" &&
    shown.(subtitle) == [ "Week of Jun 23 – Jun 29, 2026 vs. prior week" ] &&
    shown.("#{block} [data-slot='astryx-component-layout-header'] time") == [ "Jun 30, 2026" ]
end
expect("the six tiles show their figures and week-over-week changes, each arrow in its status colour") do
  shown.("#{tiles} h2") == [ "$4.82M", "$58.1M", "112%", "1.9%", "14.2 mo", "48" ] &&
    changes.call == [ "+2.4% success", "+1.1% success", "+0.3% warning", "+0.4% warning", "-0.2% warning", "+1.0% success" ]
end
expect("the goals read 2 of 4 on track, each with a bar named by its objective") do
  shown.("#{block} h2").include?("2 of 4 on track") == false &&
    shown.("#{block} [data-slot='astryx-component-text']").include?("2 of 4 on track") &&
    count("#{block} [role='progressbar']") == 4 &&
    js("Array.from(document.querySelectorAll(#{"#{block} [role='progressbar']".to_json})).map((bar) => bar.getAttribute('aria-label') || bar.getAttribute('aria-labelledby'))").none?(&:nil?)
end
expect("the goal percentages are 97, 67, 82 and 97") do
  %w[97% 67% 82% 97%].all? { |percent| shown.("#{block} [data-slot='astryx-component-text']").include?(percent) }
end
expect("four trend charts draw their current and prior series") do
  count("#{trends} [data-slot='chart-svg']") == 4 &&
    js("document.querySelectorAll(#{"#{trends} [data-slot='chart-area-stroke'][data-key='prior']".to_json}).length") == 2 &&
    js("document.querySelectorAll(#{"#{trends} [data-slot='chart-line'][data-key='current']".to_json}).length") == 2
end
expect("the charts name the first, fourth, eighth and last weeks on the time axis") do
  soon.call { shown.("#{trends} [data-slot='chart-x-axis'] text").reject(&:empty?).first(4) == %w[W1 W4 W8 W12] }
end
expect("the commentary is one panel beside the content: 400px, to the right, three callouts") do
  rail = box.(panel)
  main = box.(content)
  rail[:width].round == 400 && rail[:left] >= main[:right] - 1 && callouts.call == [ "Net revenue up 2.4% week-over-week", "Gross churn ticked up 0.4 points", "CAC payback holding at 14.2 months" ]
end
expect("and the folded copy is out of the page") { !visible?(fold) }
note("the time axis", shown.("#{trends} [data-slot='chart-x-axis'] text").reject(&:empty?).first(12).join(" "))
note("the block's width", box.(block)[:width].round)
fresh_marks = marks.call

# --- tooltips ----------------------------------------------------------------------

first_chart = "#{trends} [data-slot='chart-svg']"
js("void document.querySelector(#{first_chart.to_json}).scrollIntoView({ block: 'center' })")
wait(0.3)
hover(first_chart)
expect("hovering a trend chart shows a week and its prior and current figures") do
  soon.call do
    tip = js("(() => { const tip = document.querySelector(#{"#{trends} [data-slot='chart-tooltip-content']".to_json}); return tip && tip.offsetParent ? tip.innerText : '' })()").to_s
    tip.match?(/W\d+/) && tip.include?("Prior") && tip.include?("Current")
  end
end
shot("tooltip")
js("void (document.querySelector(#{content.to_json}).scrollTop = 0)")

# --- the period --------------------------------------------------------------------

click(text: "MoM")
expect("MoM changes the subtitle") { soon.call { shown.(subtitle) == [ "June 2026 vs. May 2026" ] } }
expect("and each tile's change and the colour of its arrow") do
  soon.call { changes.call == [ "+6.1% success", "+3.8% success", "-0.8% warning", "+1.6% warning", "-3.4% success", "+4.0% success" ] }
end
expect("and the first callout, the other two with it") do
  soon.call { callouts.call == [ "Revenue accelerating: +6.1% month-over-month", "NRR dipped 0.8 points to 112%", "CAC payback improved 3.4 points" ] }
end
expect("with one copy of the commentary drawn, not three") { shown.(callout_titles).size == 3 }

click(text: "QoQ")
expect("QoQ changes them again") do
  soon.call do
    shown.(subtitle) == [ "Q2 2026 vs. Q1 2026" ] &&
      changes.call == [ "+14.3% success", "+11.2% success", "+2.1% success", "-0.7% warning", "-8.1% success", "+6.0% success" ] &&
      callouts.call.first == "Strong quarter: revenue +14.3%, ARR +11.2%"
  end
end
expect("the trend charts' data does not change with the period") { stays.call { marks.call == fresh_marks } }
expect("nor does the goals' hint") { shown.("#{block} [data-slot='astryx-component-text']").include?("2 of 4 on track") }

click(text: "WoW")
expect("WoW brings the week back") do
  soon.call { shown.(subtitle) == [ "Week of Jun 23 – Jun 29, 2026 vs. prior week" ] && changes.call.first == "+2.4% success" && callouts.call.first == "Net revenue up 2.4% week-over-week" }
end

# --- Export -------------------------------------------------------------------------

toast_words = "Demo: this review would export here"
toasts = -> { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).filter((node) => node.getClientRects().length > 0 && node.textContent.includes(#{toast_words.to_json})).length") }
click(text: "Export")
expect("Export shows its demo toast") { soon.call { toasts.call == 1 } }
click(text: "Export")
expect("and a second press replaces it, never two") { stays.call { toasts.call == 1 } }

# --- the commentary's fold ----------------------------------------------------------

js("document.querySelector(#{block.to_json}).parentElement.style.width = '900px'")
expect("on a block 900px wide the panel is gone and the commentary is the first thing in the content, above Scorecards") do
  soon.call do
    !visible?(panel) && visible?(fold) &&
      box.(fold)[:top] < box.("#{block} .astryx-template-dashboard-scorecard-tiles")[:top] &&
      shown.("#{content} h2").first(2) == [ "What changed & why", "Scorecards" ]
  end
end
expect("exactly one copy of each callout is drawn") do
  callouts.call == [ "Net revenue up 2.4% week-over-week", "Gross churn ticked up 0.4 points", "CAC payback holding at 14.2 months" ]
end
click(text: "MoM")
expect("the folded copy follows the period too") { soon.call { callouts.call.first == "Revenue accelerating: +6.1% month-over-month" && callouts.call.size == 3 } }
expect("the tiles are two columns at 900px") { soon.call { js("getComputedStyle(document.querySelector(#{tiles.to_json})).gridTemplateColumns.split(' ').length") == 2 } }
js("document.querySelector(#{block.to_json}).parentElement.style.width = '1250px'")
expect("on a block 1250px wide the tiles are three columns and the panel is back, the fold gone") do
  soon.call do
    js("getComputedStyle(document.querySelector(#{tiles.to_json})).gridTemplateColumns.split(' ').length") == 3 && visible?(panel) && !visible?(fold)
  end
end
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
