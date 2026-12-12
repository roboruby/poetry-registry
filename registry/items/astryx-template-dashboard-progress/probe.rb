# frozen_string_literal: true

# The dashboard at rest shows every phase: seven milestones on the
# timeline with the day axis and the dashed Today line at day 58, the
# donut and the burndown, three risks and the eight workstreams ("8 of
# 8"). Beta narrows the milestones, the risks and the workstreams to its
# own; GA has no risks, so their empty state shows; All brings everything
# back. The donut and the burndown never follow the phase. A bar's
# tooltip names its milestone's dates and phase, a slice's its share,
# points and tasks; a risk row opens its detail on keyboard focus; Export
# status shows its demo toast, one at a time.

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

block = "[data-slot='astryx-template-dashboard-progress']"
data = "data-astryx-template-dashboard-progress"
milestones = "#{block} .astryx-template-dashboard-progress-timeline-chart [data-slot='chart-y-axis'] text"
risks = "#{block} [#{data}-item='risks'] [data-slot='astryx-component-item-label']"
workstreams = "#{block} [#{data}-item='workstreams']"
hint = "#{block} [#{data}-count='workstreams']"
risks_empty = "#{block} [#{data}-empty='risks']"

# The words of the elements a selector finds that are drawn on the page.
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((node) => node.getClientRects().length > 0).map((node) => node.textContent.trim())")
end
# The workstream names of the table's drawn rows.
rows = lambda do
  js("Array.from(document.querySelectorAll(#{workstreams.to_json})).filter((row) => row.getClientRects().length > 0)" \
     ".map((row) => row.querySelector('td .astryx-component-text').textContent.trim())")
end
# What the donut and the burndown draw: every slice's and line's path.
drawn = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} :is([data-slot='chart-pie-sector'], .astryx-template-dashboard-progress-burndown [data-slot='chart-line'])".to_json}))" \
     ".map((mark) => mark.getAttribute('d')).join('|')")
end
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The visible text of the open tooltip inside a selector.
tip = lambda do |scope|
  js("(() => { const tip = document.querySelector(#{"#{scope} [data-slot='chart-tooltip-content']".to_json}); return tip && tip.offsetParent ? tip.innerText : '' })()").to_s
end
# Chooses a phase by its segment's words, as a click does.
pick = lambda do |label|
  js(<<~JS)
    (() => {
      const item = Array.from(document.querySelectorAll(#{"#{block} [role='radiogroup'] [role='radio']".to_json})).find((radio) => radio.textContent.trim() === #{label.to_json});
      item.scrollIntoView({ block: "center" });
      item.click();
    })()
  JS
end

# --- at rest ---------------------------------------------------------------------

expect("the header reads the program, its GA date and its Blocked badge") do
  text("#{block} h1") == "Aurora Launch" &&
    js("document.querySelector(#{"#{block} [data-slot='astryx-component-layout-header']".to_json}).innerText").to_s.gsub(/\s+/, " ").include?("Target GA · Jun 30, 2026 Blocked")
end
expect("the timeline draws all seven milestones") do
  shown.(milestones) == [ "Kickoff & scoping", "Architecture sign-off", "Feature complete", "Private beta", "Bug bash & hardening", "GA readiness review", "Public launch" ]
end
expect("it has been laid out at its measured size") do
  soon.call { attr("#{block} [#{data}-timeline='all'] [data-slot='chart-svg']", "data-fit") == "fitted" }
end
expect("its day axis runs D0 to D90 in steps of 15, with Today over it") do
  shown.("#{block} [#{data}-timeline='all'] .astryx-template-dashboard-progress-timeline-under text") == %w[D0 D15 D30 D45 D60 D75 D90] &&
    shown.("#{block} [#{data}-timeline='all'] .astryx-template-dashboard-progress-today-label") == [ "Today" ]
end
expect("the dashed Today line meets the start of the milestone that begins on day 58") do
  soon.call do
    js(<<~JS)
      (() => {
        const scope = document.querySelector(#{"#{block} [#{data}-timeline='all']".to_json});
        const line = scope.querySelector(".astryx-template-dashboard-progress-today").getBoundingClientRect();
        const bar = scope.querySelector("[data-slot='chart-bar'][data-key='m5']").getBoundingClientRect();
        const end = scope.querySelector("[data-slot='chart-bar'][data-key='m7']").getBoundingClientRect();
        const last = scope.querySelectorAll(".astryx-template-dashboard-progress-timeline-under line")[6].getBoundingClientRect();
        return Math.abs(line.left - bar.left) < 1.5 && Math.abs(end.right - last.left) < 1.5;
      })()
    JS
  end
end
expect("each bar wears its status's colour") do
  soon.call do
    js(<<~JS) == [ "rgb(11, 153, 31)", "rgb(235, 110, 0)", "rgb(245, 57, 79)" ]
      ["m1", "m3", "m5"].map((key) => {
        const bar = document.querySelector(#{"#{block} [#{data}-timeline='all']".to_json} + ` [data-slot="chart-bar"][data-key="${key}"]`);
        return bar ? getComputedStyle(bar).fill : null;
      })
    JS
  end
end
expect("the donut draws five arcs and the burndown two lines") do
  count("#{block} [data-slot='chart-pie-sector']") == 5 && count("#{block} .astryx-template-dashboard-progress-burndown [data-slot='chart-line']") == 2
end
expect("three risks, and the eight workstreams counted 8 of 8") do
  shown.(risks).size == 3 && rows.call.size == 8 && js("document.querySelector(#{hint.to_json}).parentElement.textContent.trim()") == "8 of 8"
end
at_rest = drawn.call

# --- tooltips and the risk detail ------------------------------------------------------

js("void document.querySelector(#{"#{block} [#{data}-timeline='all']".to_json}).scrollIntoView({ block: 'center' })")
wait(0.3)
hover("#{block} [#{data}-timeline='all'] [data-slot='chart-bar'][data-key='m5']")
expect("hovering a bar names its milestone, its dates and its phase") do
  soon.call do
    words = tip.("#{block} [#{data}-timeline='all']")
    words.include?("Bug bash & hardening") && words.include?("May 29 – Jun 12 · Beta") && !words.include?("Start")
  end
end
shot("timeline-tooltip")

js("void document.querySelector(#{"#{block} [#{data}-donut]".to_json}).scrollIntoView({ block: 'center' })")
wait(0.3)
hover("#{block} [data-slot='chart-pie-sector'][data-index='3']")
expect("hovering an arc gives its status's share, points and tasks") do
  soon.call { tip.("#{block} [#{data}-donut]").gsub(/\s+/, " ").strip == "Blocked 7% · 22 pts · 5 tasks" }
end
expect("beside its arc, which the turned ring draws at the upper left, between Planned at noon and In review") do
  js(<<~JS)
    (() => {
      const donut = document.querySelector(#{"#{block} [#{data}-donut]".to_json}).getBoundingClientRect();
      const arc = document.querySelector(#{"#{block} [data-slot='chart-pie-sector'][data-index='3']".to_json}).getBoundingClientRect();
      const tip = document.querySelector(#{"#{block} [#{data}-donut] [data-slot='chart-tooltip-content']".to_json}).getBoundingClientRect();
      const middle = donut.top + donut.height / 2;
      return arc.bottom < middle && arc.right < donut.left + donut.width / 2 && tip.top < middle;
    })()
  JS
end
shot("donut-tooltip")
hover("#{block} .astryx-template-dashboard-progress-burndown [data-slot='chart-svg']")
expect("hovering the burndown gives a week's ideal and actual points") do
  soon.call do
    words = tip.("#{block} .astryx-template-dashboard-progress-burndown")
    words.match?(/W\d+/) && words.match?(/Ideal\s*\d+/) && words.match?(/Actual\s*\d+/)
  end
end
expect("its value axis writes points, its week axis five weeks ending on W13 inside the chart") do
  soon.call do
    js(<<~JS)
      (() => {
        const chart = document.querySelector(#{"#{block} .astryx-template-dashboard-progress-burndown".to_json});
        const svg = chart.querySelector("[data-slot='chart-svg']").getBoundingClientRect();
        const weeks = Array.from(chart.querySelectorAll("[data-slot='chart-x-axis'] text")).filter((text) => text.textContent);
        const values = Array.from(chart.querySelectorAll("[data-slot='chart-y-axis'] text")).map((text) => text.textContent);
        return weeks.map((text) => text.textContent).join(" ") === "W1 W4 W7 W10 W13" &&
          weeks[weeks.length - 1].getBoundingClientRect().right <= svg.right + 0.5 && values.join(" ") === "0 pts 80 pts 160 pts 240 pts 320 pts";
      })()
    JS
  end
end

trigger = "#{block} [#{data}-item='risks'] .astryx-template-dashboard-progress-risk-trigger"
js("void document.querySelector(#{trigger.to_json}).scrollIntoView({ block: 'center' })")
wait(0.3)
focus(trigger)
expect("focusing a risk row opens its detail, which describes the row") do
  soon.call do
    js(<<~JS)
      (() => {
        const trigger = document.querySelector(#{trigger.to_json});
        const card = document.getElementById(trigger.getAttribute("aria-describedby"));
        return !!card && card.getClientRects().length > 0 && card.innerText.includes("connection-pool saturation") && card.innerText.includes("Dana Whitfield");
      })()
    JS
  end
end
shot("risk-detail")
js("document.activeElement.blur()")

# --- the phase ---------------------------------------------------------------------------

pick.("Beta")
expect("Beta narrows the timeline to its two milestones") { soon.call { shown.(milestones) == [ "Private beta", "Bug bash & hardening" ] } }
expect("and lays the beta chart out once it shows") do
  soon.call { attr("#{block} [#{data}-timeline='beta'] [data-slot='chart-svg']", "data-fit") == "fitted" }
end
expect("Beta leaves its two risks") do
  shown.(risks) == [ "Load tests failing at 3x target concurrency", "Beta onboarding email deliverability" ]
end
expect("and its two workstreams, the hint reading 2 of 8") do
  rows.call == [ "Beta onboarding", "Load & reliability" ] && js("document.querySelector(#{hint.to_json}).parentElement.textContent.trim()") == "2 of 8"
end
expect("the last shown workstream draws no rule under it") do
  js(<<~JS) == [ "1px", "0px" ]
    (() => {
      const shown = Array.from(document.querySelectorAll(#{workstreams.to_json})).filter((row) => row.getClientRects().length > 0);
      return shown.map((row) => getComputedStyle(row.querySelector("td")).borderBottomWidth);
    })()
  JS
end
expect("the donut and the burndown do not follow the phase") { stays.call { drawn.call == at_rest } }

pick.("Build")
expect("Build's one risk draws no rule under it") do
  soon.call do
    shown.(risks) == [ "Data pipeline backfill slower than planned" ] &&
      js("getComputedStyle(document.querySelector(#{"#{block} [#{data}-item='risks']:not([hidden])".to_json})).borderBottomWidth") == "0px"
  end
end

pick.("GA")
expect("GA has no risks: the list goes and its empty state shows") do
  soon.call { shown.(risks).empty? && shown.("#{risks_empty} [data-slot='empty-title']") == [ "No open blockers or risks" ] }
end
expect("right under the panel's heading, its check in the success colour") do
  js(<<~JS)
    (() => {
      const empty = document.querySelector(#{risks_empty.to_json});
      const hint = empty.parentElement.firstElementChild.getBoundingClientRect();
      const icon = empty.querySelector("svg");
      return empty.getBoundingClientRect().top - hint.bottom < 20 && getComputedStyle(icon).color !== getComputedStyle(empty.querySelector("[data-slot='empty-title']")).color;
    })()
  JS
end
expect("GA keeps its two milestones and three workstreams") do
  shown.(milestones) == [ "GA readiness review", "Public launch" ] && rows.call == [ "Docs & enablement", "Launch marketing", "Go-to-market ops" ] &&
    js("document.querySelector(#{hint.to_json}).parentElement.textContent.trim()") == "3 of 8"
end

pick.("All")
expect("All brings back every milestone, risk and workstream") do
  soon.call { shown.(milestones).size == 7 && shown.(risks).size == 3 && rows.call.size == 8 && shown.(risks_empty).empty? }
end
expect("with the hint at 8 of 8 and the donut and burndown as they were") do
  js("document.querySelector(#{hint.to_json}).parentElement.textContent.trim()") == "8 of 8" && drawn.call == at_rest
end

# --- the demo toast --------------------------------------------------------------------------

words = "Demo: the program status would export here"
click(text: "Export status")
expect("Export status shows its demo toast") { soon.call { toasts.call.include?(words) } }
click(text: "Export status")
expect("a second press replaces the first") { soon.call { toasts.call.count(words) == 1 } && stays.call { toasts.call.count(words) == 1 } }
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-dashboard-progress") }
