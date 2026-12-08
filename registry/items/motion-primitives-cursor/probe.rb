# frozen_string_literal: true

# The original's demos, with its variants, transitions and springConfig.
# Over the third demo the picture grows from nothing to its own height on
# the spring of 0.3 s and 0.1 bounce, and shrinks away when the mouse
# leaves, hidden once its exit has run. Over the first, the bubble trails
# the mouse on the springConfig of bounce 0.001 (0.8 s), and opens into
# its "More" label over the picture. The steps turn the reduced-motion
# preference off for the page.
cursors = '[data-slot="motion-primitives-cursor"]'
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
# The centre of the nth cursor's parent, in the viewport, after scrolling it into view.
centre = lambda do |nth|
  js(%{(() => { const p = document.querySelectorAll('#{cursors}')[#{nth}].parentElement; p.scrollIntoView({ block: "center" }); const b = p.getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()})
end
# Records the nth cursor content's height and opacity every frame for a while.
watch = lambda do |nth|
  js(<<~JS)
    (() => {
      const content = document.querySelectorAll('#{cursors}')[#{nth}].firstElementChild;
      window.frames = [];
      const start = performance.now();
      const frame = () => {
        const now = performance.now() - start;
        window.frames.push([Math.round(now), content.getBoundingClientRect().height, getComputedStyle(content).opacity]);
        if (now < 1500) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
gone = ->(nth) { js(%{document.querySelectorAll('#{cursors}')[#{nth}].hasAttribute("data-gone")}) }

@page.mouse.move(x: 2, y: 2)
expect("attached, the third cursor starts gone") { gone.(2) }
x, y = centre.(2)
watch.(2)
@page.mouse.move(x: x, y: y)
wait 1.7
heights = js("window.frames").map { _1[1].round(1) }
note("the picture's height as the mouse comes in, every third frame", heights.each_slice(3).map(&:first))
expect("over the third demo the picture grows from nothing to its own 160px") do
  heights.first < 20 && heights.any? { _1 > 20 && _1 < 150 } && (heights.last - 160).abs < 1
end
expect("and shows") { !gone.(2) && js("window.frames").last[2] == "1" }
watch.(2)
@page.mouse.move(x: 2, y: 2)
wait 1.7
heights = js("window.frames").map { _1[1].round(1) }
expect("when the mouse leaves it shrinks away") { heights.any? { _1 > 5 && _1 < 150 } && heights.last < 1 }
expect("and is hidden once its exit has run") { gone.(2) }

spring = js(%{document.querySelectorAll('#{cursors}')[0].getAttribute("data-community--motion-primitives-cursor-spring-value")})
note("the first cursor's spring from springConfig { bounce: 0.001 }", spring)
expect("springConfig becomes the original's spring for 0.8 s and that bounce") do
  stiffness, damping, = spring.to_s.split.map(&:to_f)
  stiffness.between?(150, 165) && damping.between?(24, 26)
end
x, y = centre.(0)
@page.mouse.move(x: x - 200, y: y)
wait 1.2
js(<<~JS)
  (() => {
    const cursor = document.querySelectorAll('#{cursors}')[0];
    window.trail = [];
    const start = performance.now();
    const frame = () => {
      const now = performance.now() - start;
      window.trail.push([Math.round(now), parseFloat(cursor.style.getPropertyValue("--cursor-x"))]);
      if (now < 1000) requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
    return true;
  })()
JS
@page.mouse.move(x: x - 40, y: y)
wait 1.2
trail = js("window.trail").map(&:last)
note("the bubble's x as the mouse jumps 160px, every fifth frame", trail.each_slice(5).map(&:first))
expect("the bubble trails the mouse on the spring and arrives") do
  trail.any? { _1 > x - 190 && _1 < x - 50 } && (trail.last - (x - 40)).abs < 1
end
img = js(%{(() => { const b = document.querySelector('img[alt="Olympic logo Paris 2024"]').getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()})
@page.mouse.move(x: img[0], y: img[1])
wait 0.6
size = js(%{(() => { const b = document.querySelectorAll('#{cursors}')[0].firstElementChild.firstElementChild.getBoundingClientRect(); return [b.width, b.height]; })()})
note("the bubble's size over the picture", size)
expect("over the picture it opens to the 80 by 32 \"More\" label") { size.map(&:round) == [ 80, 32 ] }
@page.mouse.move(x: 2, y: 2)
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "reduce" } ])
