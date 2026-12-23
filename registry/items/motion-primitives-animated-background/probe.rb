# frozen_string_literal: true

# With motion on, a press on another tab slides the background there on the
# original demo's spring, over several frames, and the corners keep their
# radius while it stretches to the other tab's width.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%(document.documentElement.dataset.motion = "full"))
group = '[data-slot="layout-group"]'
# Every tab holds a background; the one that shows has a box.
shown = %{[...document.querySelector('#{group}').querySelectorAll("[data-layout-id]")].find((pill) => pill.offsetWidth > 0)}
expect("the tabs' background slides on the spring of 899 and 48") { attr(group, "data-poetry--motion--layout-group-spring-value").to_s.start_with?("899 48") }
js(%{(() => {
  window.slide = [];
  const until = performance.now() + 1500;
  const read = () => {
    const pill = #{shown};
    if (pill) {
      const box = pill.getBoundingClientRect();
      const style = getComputedStyle(pill);
      const scale = box.width / pill.offsetWidth;
      window.slide.push([box.left, box.width, parseFloat(style.borderTopLeftRadius) * scale]);
    }
    if (performance.now() < until) requestAnimationFrame(read);
  };
  requestAnimationFrame(read);
  return true;
})()})
click text: "Services"
wait 1.4
slide = js("window.slide")
target = js(%{(() => { const pill = #{shown}.getBoundingClientRect(); const tab = #{shown}.parentElement.getBoundingClientRect(); return [pill.left, tab.left, pill.width, tab.width]; })()})
note("where the background was, how wide and its corner, on the way", slide.map { |frame| frame.map { _1.round(1) } }.uniq.first(14))
expect("the background rests on the pressed tab") { (target[0] - target[1]).abs < 0.6 && (target[2] - target[3]).abs < 0.6 }
expect("after several frames on the way") { slide.map { _1.first.round }.uniq.size > 4 }
expect("its corners keep their radius throughout") { slide.map(&:last).all? { |corner| (corner - slide.first.last).abs < 0.6 } }
js(%(delete document.documentElement.dataset.motion))
