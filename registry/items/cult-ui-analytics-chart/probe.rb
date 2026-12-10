# frozen_string_literal: true

# The Clicks chart: its third and last cards are pinned open at load,
# pointing near the first point shows that card and hides its dot under
# the ring, leaving the chart hides it while the pinned stay, Tab reaches
# the first point and the arrow keys move along, and the Signups tab shows
# its own chart with its unit in the pinned cards.
point = ->(chart, index) { %(#analytics-chart-#{chart} [data-slot="cult-ui-analytics-chart-point"][data-index="#{index}"]) }
dot = ->(index) { %(#analytics-chart-clicks [data-slot="cult-ui-analytics-chart-dot"][data-index="#{index}"]) }
shown = ->(index, chart = "clicks") { visible?(point.(chart, index)) }
amount = ->(chart, index) { text(%(#{point.(chart, index)} [data-slot="cult-ui-analytics-chart-amount"])) }
faded = ->(index) { js(%(getComputedStyle(document.querySelector(#{dot.(index).to_json})).opacity)) == "0" }

expect("at load the third and last cards show") { shown.(2) && shown.(6) }
expect("and the other five do not") { [ 0, 1, 3, 4, 5 ].none? { shown.(_1) } }
expect("the third card's date reads Sun, Dec 10, 2023") do
  text(%(#{point.("clicks", 2)} [data-slot="cult-ui-analytics-chart-date"])) == "Sun, Dec 10, 2023"
end
expect("and its value 21,291 clicks") { amount.("clicks", 2) == "21,291 clicks" }
expect("the last card sits below its point, the third above") do
  attr(%(#{point.("clicks", 6)} [data-slot="cult-ui-analytics-chart-card"]), "data-side") == "bottom" &&
    attr(%(#{point.("clicks", 2)} [data-slot="cult-ui-analytics-chart-card"]), "data-side") == "top"
end

hover point.("clicks", 0)
wait 0.4
expect("pointing near the first point shows its card") { shown.(0) }
expect("over the pinned cards") { !attr(point.("clicks", 0), "data-raised").nil? }
expect("and hides its dot under the ring") { faded.(0) }
expect("the second point's dot still shows") { !faded.(1) }
hover text: "Component API"
wait 0.4
expect("leaving the chart hides it again") { !shown.(0) && !faded.(0) }
expect("and the pinned cards stay") { shown.(2) && shown.(6) }

focus '[data-slot="tabs-trigger"][data-value="clicks"]'
press "Tab"
press "Tab"
wait 0.3
expect("Tab reaches the first point") { active.include?("cult-ui-analytics-chart-point") && active.include?("Sun, Sep 10, 2023") }
expect("and focus shows its card") { shown.(0) }
press "ArrowRight"
wait 0.3
expect("ArrowRight moves to the second point and shows its card instead") { shown.(1) && !shown.(0) }
press "Escape"
wait 0.3
expect("Escape hides it, the pinned stay") { !shown.(1) && shown.(2) && shown.(6) }

click text: "Signups"
wait 0.3
expect("the Signups tab shows its chart with its pinned cards") { shown.(2, "signups") && shown.(5, "signups") }
expect("in signups: 480 and 1,250") { amount.("signups", 2) == "480 signups" && amount.("signups", 5) == "1,250 signups" }
