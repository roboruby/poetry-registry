# frozen_string_literal: true

# The tooltip takes the side of the pointer the original's popup takes:
# above it, 12px off and centred, in the middle of the map; below it where
# the map's top edge leaves no room; to its left near the right edge. The
# steps wait for the first map's countries, rest the pointer on Canada by
# the top edge, on Germany in the middle and on China by the right edge,
# and read where the tooltip sits against the pointer and the map.
tooltip = '#demo [data-slot="mapcn-choropleth-tooltip"]'

# The first map's client point for a longitude and latitude (or, with
# name:, the first point of that country 16 to 40px below the map's top
# edge), once its countries are drawn (null until then), and the map's box.
locate = lambda do |lng, lat, name: nil|
  js(<<~JS)
    (() => {
      const root = document.querySelector('#demo [data-slot="mapcn-map"]');
      const map = window.Stimulus.getControllerForElementAndIdentifier(root, "community--mapcn-map")?.getMap();
      if (!map || !map.loaded()) return null;
      const at = (point) => map.queryRenderedFeatures(point).find((feature) => feature.layer.type === "fill");
      const name = #{name.to_json};
      let point = name ? null : map.project([#{lng}, #{lat}]);
      for (let y = 16; name && !point && y <= 40; y += 4) {
        for (let x = 4; !point && x <= map.getContainer().clientWidth - 4; x += 4) if (at([x, y])?.id === name) point = { x, y };
      }
      if (!point || !at(point)) return null;
      const box = map.getContainer().getBoundingClientRect();
      return { x: box.x + point.x, y: box.y + point.y, map: [box.left, box.top, box.right, box.bottom] };
    })()
  JS
end

placement = lambda do |at|
  @page.mouse.move(x: at["x"], y: at["y"])
  wait 0.3
  js(<<~JS)
    (() => {
      const tooltip = document.querySelector('#{tooltip}');
      const box = tooltip.getBoundingClientRect();
      return { shown: !tooltip.hidden, name: tooltip.querySelector('[data-slot="mapcn-choropleth-tooltip-name"]').textContent,
               anchor: tooltip.dataset.anchor, left: box.left, top: box.top, right: box.right, bottom: box.bottom };
    })()
  JS
end

inside = lambda do |shown, at|
  left, top, right, bottom = at["map"]
  shown["left"] >= left && shown["top"] >= top && shown["right"] <= right && shown["bottom"] <= bottom
end

canada = nil
40.times do
  canada = locate.(0, 0, name: "Canada")
  break if canada

  wait 0.25
end
expect("the first map draws Canada by its top edge") { canada }

if canada
  top_edge = placement.(canada)
  note("Canada, by the top edge", top_edge)
  expect("Canada shows its tooltip") { top_edge["shown"] && top_edge["name"] == "Canada" }
  expect("by the top edge the tooltip turns below the pointer, inside the map") do
    top_edge["top"] >= canada["y"] + 8 && inside.(top_edge, canada)
  end

  germany = locate.(10, 51)
  middle = placement.(germany)
  note("Germany, in the middle", middle)
  expect("Germany shows its tooltip") { middle["shown"] && middle["name"] == "Germany" }
  expect("in the middle the tooltip sits above the pointer, 12px off and centred") do
    (germany["y"] - middle["bottom"] - 12).abs <= 1 && ((middle["left"] + middle["right"]) / 2 - germany["x"]).abs <= 1
  end

  china = locate.(90, 35)
  right_edge = placement.(china)
  note("China, by the right edge", right_edge)
  expect("China shows its tooltip") { right_edge["shown"] && right_edge["name"] == "China" }
  expect("by the right edge the tooltip turns to the pointer's left, 12px off, inside the map") do
    (china["x"] - right_edge["right"] - 12).abs <= 1 && inside.(right_edge, china)
  end

  @page.mouse.move(x: 4, y: 4)
  wait 0.3
  expect("the tooltip hides once the pointer leaves the map") { js("document.querySelector('#{tooltip}').hidden") }
end
