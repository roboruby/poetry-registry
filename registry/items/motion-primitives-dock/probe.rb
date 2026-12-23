# frozen_string_literal: true

# With motion on, the item under the pointer grows from 40 to 80 pixels and
# pushes its neighbours aside, the dock springs from its panel's 64 pixels
# to 128, and the item's name shows 12px above it, centred and inside the
# dock's box. The panel keeps its height. The pointer gone, everything is
# back at rest; the keyboard's focus raises the dock the same way.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%(document.documentElement.dataset.motion = "full"))
# The dock reads the preference as it connects: a fresh copy connects with motion on.
js(%{(() => { const old = document.querySelector('[data-slot="motion-primitives-dock"]'); old.replaceWith(old.cloneNode(true)); return true; })()})
wait 0.3
root = '[data-slot="motion-primitives-dock"]'
panel = "#{root} > [data-slot=\"dock\"]"
read = lambda do
  js(%{(() => {
    const box = (element) => { const r = element.getBoundingClientRect(); return { left: r.left, right: r.right, top: r.top, bottom: r.bottom, width: r.width, height: r.height }; };
    const root = document.querySelector('#{root}');
    const panel = document.querySelector('#{panel}');
    return { root: box(root), panel: box(panel), items: [...panel.children].map(box),
             label: box(panel.children[3].querySelector('[data-slot="motion-primitives-dock-label"]')), style: root.getAttribute("style") };
  })()})
end
rest = read.call
expect("at rest the dock is as tall as its panel, 64px, and items are 40px") do
  [ rest["root"]["height"], rest["panel"]["height"] ] == [ 64, 64 ] && rest["items"].all? { _1["width"] == 40 }
end
js(%{(() => {
  window.dockHeights = [];
  const root = document.querySelector('#{root}');
  const until = performance.now() + 900;
  const read = () => { window.dockHeights.push(root.getBoundingClientRect().height); if (performance.now() < until) requestAnimationFrame(read); };
  requestAnimationFrame(read);
  return true;
})()})
hover "#{panel} > :nth-child(4)"
wait 1.2
heights = js("window.dockHeights").map { _1.round(1) }.uniq
now = read.call
item = now["items"][3]
gaps = ->(state) { state["items"].each_cons(2).map { |a, b| (b["left"] - a["right"]).round(1) } }
note("the dock's heights on the way", heights.first(12))
note("the item and its label", [ item, now["label"] ].map { |box| box.transform_values { _1.round(1) } })
expect("the item under the pointer grows to about 80px") { item.values_at("width", "height").all? { _1.between?(74, 80.5) } }
expect("its neighbours keep their gap and the panel widens") { gaps.call(now).uniq.all? { |gap| (gap - gaps.call(rest).first).abs < 0.6 } && now["panel"]["width"] > rest["panel"]["width"] + 50 }
expect("the panel keeps its height") { (now["panel"]["height"] - 64).abs < 0.5 }
expect("the dock springs to 128px over several frames") { (now["root"]["height"] - 128).abs < 0.5 && heights.size > 5 }
expect("the label sits 12px above the item, centred on it") do
  (item["top"] - now["label"]["bottom"] - 12).abs < 1 && ((now["label"]["left"] + now["label"]["right"] - item["left"] - item["right"]) / 2).abs < 1
end
expect("and inside the dock's box, where it is not cut off") { now["label"]["top"] >= now["root"]["top"] }
shot "hover"
@page.mouse.move(x: 2, y: 2)
wait 1.2
after = read.call
expect("the pointer gone, the dock and its items are back at rest") do
  after["root"]["height"] == 64 && after["items"].all? { (_1["width"] - 40).abs < 0.1 } && !after["style"].include?("dock-height")
end
press "Tab"
wait 1
note("what has focus after Tab", active)
expect("the keyboard's focus raises it too") { active.include?("motion-primitives-dock-item") && (read.call["root"]["height"] - 128).abs < 0.5 }
js(%(document.activeElement.blur()))
wait 1
expect("and lets it down as it leaves") { read.call["root"]["height"] == 64 }
js(%(delete document.documentElement.dataset.motion))
