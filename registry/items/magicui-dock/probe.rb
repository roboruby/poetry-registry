# frozen_string_literal: true

# With motion on, the icon under the pointer grows from 40 to 60 pixels in
# width and height, on a spring over several frames; its neighbours keep
# their 8px gap, so the row widens, and the bar keeps its height. The
# separator keeps its own width. When the pointer leaves, every icon is back
# at its size and nothing is left written on it.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%(document.documentElement.dataset.motion = "full"))
# The dock reads the preference as it connects: a fresh copy connects with motion on.
js(%{(() => { const old = document.querySelector('[data-slot="magicui-dock"]'); old.replaceWith(old.cloneNode(true)); return true; })()})
wait 0.3
dock = '[data-slot="dock"]'
row = lambda do
  js(%{(() => {
    const bar = document.querySelector('#{dock}');
    const box = (element) => { const r = element.getBoundingClientRect(); return { left: r.left, right: r.right, width: r.width, height: r.height }; };
    return { bar: box(bar), items: [...bar.children].map(box), styles: [...bar.children].map((item) => item.getAttribute("style") || "") };
  })()})
end
rest = row.call
line = rest["items"].index { _1["width"] < 5 }
icon = 4
expect("every icon rests at 40 by 40") { rest["items"].each_with_index.all? { |item, at| at == line || [ item["width"], item["height"] ] == [ 40, 40 ] } }
js(%{(() => {
  window.dockWidths = [];
  const item = document.querySelector('#{dock}').children[#{icon}];
  const until = performance.now() + 900;
  const read = () => { window.dockWidths.push(item.getBoundingClientRect().width); if (performance.now() < until) requestAnimationFrame(read); };
  requestAnimationFrame(read);
  return true;
})()})
hover "#{dock} > :nth-child(#{icon + 1})"
wait 1
widths = js("window.dockWidths").map { _1.round(1) }.uniq
grown = row.call
gaps = grown["items"].each_cons(2).map { |a, b| (b["left"] - a["right"]).round(1) }
note("the icon's widths on the way", widths.first(12))
note("the row under the pointer", { bar: grown["bar"]["width"].round, was: rest["bar"]["width"].round, gaps: gaps })
expect("the icon under the pointer grows to about 60 by 60") { grown["items"][icon].values_at("width", "height").all? { _1.between?(56, 60.5) } }
expect("over several frames, on the spring") { widths.size > 5 }
expect("its neighbours keep their gap") { gaps.all? { |gap| (gap - 8).abs < 0.6 } }
expect("so the row widens") { grown["bar"]["width"] > rest["bar"]["width"] + 30 }
expect("the bar keeps its height") { (grown["bar"]["height"] - rest["bar"]["height"]).abs < 0.5 }
expect("the separator keeps its width") { (grown["items"][line]["width"] - rest["items"][line]["width"]).abs < 0.1 }
shot "hover"
@page.mouse.move(x: 2, y: 2)
wait 1
after = row.call
expect("the pointer gone, every icon is back at 40 by 40") { after["items"].each_with_index.all? { |item, at| at == line || (item["width"] - 40).abs < 0.1 && (item["height"] - 40).abs < 0.1 } }
note("what is written on them", after["styles"].uniq)
expect("and no held size is left on them") { after["styles"].none? { _1.match?(/dock-(width|height)/) } && count("#{dock} [data-swelling]").zero? }
js(%(delete document.documentElement.dataset.motion))
