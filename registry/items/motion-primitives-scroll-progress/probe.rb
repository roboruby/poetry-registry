# frozen_string_literal: true

# The second bar follows the box, the original's containerRef: with motion
# on, a jump to the middle of the box's scroll moves it there on the spring,
# over several frames, while the page's own bar stays where it was.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%(document.documentElement.dataset.motion = "full"))
bars = '[data-slot="motion-primitives-scroll-progress"]'
fill = ->(nth) { js(%{parseFloat(getComputedStyle(document.querySelectorAll('#{bars}')[#{nth}]).scale.split(" ")[0])}) }
box = js(%{(() => { const all = [...document.querySelectorAll('#{bars}')]; const at = all.findIndex((bar) => getComputedStyle(bar).position === "absolute"); return at; })()})
page = 1 - box
expect("the bar over the box takes the caller's class, which places it") { box >= 0 }
expect("the box's bar starts empty") { fill.call(box) < 0.01 }
before = fill.call(page)
js(%{(() => {
  const bar = document.querySelectorAll('#{bars}')[#{box}];
  const pane = document.getElementById("scroll-progress-box");
  window.fills = [];
  pane.scrollTop = (pane.scrollHeight - pane.clientHeight) / 2;
  const until = performance.now() + 1200;
  const read = () => { window.fills.push(parseFloat(getComputedStyle(bar).scale.split(" ")[0])); if (performance.now() < until) requestAnimationFrame(read); };
  requestAnimationFrame(read);
  return true;
})()})
wait 1.5
fills = js("window.fills").map { _1.round(3) }.uniq
note("the bar's fill on the way", fills.first(14))
expect("it rests at the middle, where the box was scrolled to") { (fill.call(box) - 0.5).abs < 0.01 }
expect("getting there over several frames") { fills.count { _1.between?(0.01, 0.49) } > 3 }
expect("the page's bar did not move") { (fill.call(page) - before).abs < 0.001 }
js(%(delete document.documentElement.dataset.motion))
