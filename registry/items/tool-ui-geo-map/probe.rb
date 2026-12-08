# frozen_string_literal: true

# The coast map's route is the original's: a tooltip at the middle of the
# line while the pointer is over it, a popup where it is clicked and a
# route-click event. The coffee map clusters: zoomed out, two roasters a
# few streets apart become one numbered cluster, and a click on it zooms
# back in until they part.
coffee = '[data-slot="tool-ui-geo-map"]:nth-of-type(1)'
coast = '[data-slot="tool-ui-geo-map"]:nth-of-type(2)'
route = "#{coast} [data-slot=\"tool-ui-geo-map-route\"]"
present = ->(selector) { js(%(document.querySelectorAll(#{selector.to_json}).length)) }
settle = lambda do |seconds = 8, &check|
  (seconds * 4).times do
    break if check.call

    wait 0.25
  end
end

settle.call { present.call(route).positive? && present.call("#{coffee} [data-slot=\"tool-ui-geo-map-marker\"]:not([hidden])") == 4 }
js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeRoutes = []
  document.addEventListener("community--tool-ui-geo-map:route-click", (event) => window.probeRoutes.push(event.detail.id + ":" + event.detail.index))
JS

expect("the route's tooltip waits for the pointer") { js(%(getComputedStyle(document.querySelector(#{"#{route} [data-slot=\"tool-ui-geo-map-tooltip\"]".to_json})).opacity)) == "0" }
hover route
settle.call(2) { !attr(route, "data-hover").nil? }
expect("over the line it shows, at the line's middle") { !attr(route, "data-hover").nil? }
click route
expect("a click on the line opens the route's popup") { visible?("#{route} [data-slot=\"tool-ui-geo-map-popup\"]") }
expect("with its description") { text("#{route} [data-slot=\"tool-ui-geo-map-popup\"]").include?("Two nights on the coast") }
expect("and tells the page") { js("window.probeRoutes.join(',')") == "pch:0" }
press "Escape"
expect("Escape closes it") { !visible?("#{route} [data-slot=\"tool-ui-geo-map-popup\"]") }

expect("the roasters stand apart at first") { present.call("#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"]").zero? }
click "#{coffee} [data-slot=\"tool-ui-geo-map-zoom\"] button:last-child"
settle.call(4) { present.call("#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"]").positive? }
expect("zoomed out, two of them become a cluster of two") { text("#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"]") == "2" }
expect("named for what it holds") { attr("#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"] button", "aria-label") == "Cluster containing 2 locations" }
expect("with their markers away") { present.call("#{coffee} [data-slot=\"tool-ui-geo-map-marker\"]:not([hidden])") == 2 }
click "#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"] button"
settle.call(4) { present.call("#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"]").zero? }
expect("a click on it zooms in until they part") do
  present.call("#{coffee} [data-slot=\"tool-ui-geo-map-cluster\"]").zero? &&
    present.call("#{coffee} [data-slot=\"tool-ui-geo-map-marker\"]:not([hidden])") == 4
end
