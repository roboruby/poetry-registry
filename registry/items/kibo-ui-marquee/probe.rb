# frozen_string_literal: true

# The loop is held by what the browser computes: the first marquee moves, a
# hover holds it still (and does not on the second, which turns that off),
# the copies after the first are hidden from readers, and the fades are there
# or not as asked. Delayed states are polled.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 4
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
roots = '[data-slot="kibo-ui-marquee"]'
first = "#{roots}:nth-of-type(1)"
shift = lambda do |index|
  js(<<~JS)
    (() => {
      const track = document.querySelectorAll('#{roots} [data-slot="marquee-track"]:first-child')[#{index}];
      return track.getBoundingClientRect().left;
    })()
  JS
end

expect("the first marquee has ten items in its readable copy, 128px each, 16px apart") do
  js(<<~JS)
    (() => {
      const items = document.querySelectorAll('#{roots}')[0].querySelectorAll('[data-slot="marquee-track"]:first-child [data-slot="kibo-ui-marquee-item"]');
      const a = items[0].getBoundingClientRect(), b = items[1].getBoundingClientRect();
      return items.length === 10 && Math.round(a.width) === 128 && Math.round(b.left - a.right) === 16;
    })()
  JS
end
expect("the copies after the first are aria-hidden and inert") do
  js(%(Array.from(document.querySelectorAll('#{roots}')).every((root) => Array.from(root.querySelectorAll('[data-slot="marquee-track"]')).slice(1).every((track) => track.getAttribute("aria-hidden") === "true" && track.inert))))
end
expect("the first marquee has two fades of 96px, the second none") do
  js(<<~JS)
    (() => {
      const marquees = document.querySelectorAll('#{roots}');
      const fades = Array.from(marquees[0].querySelectorAll('[data-slot="kibo-ui-marquee-fade"]'));
      return fades.length === 2 && fades.every((fade) => Math.round(fade.getBoundingClientRect().width) === 96 && fade.getAttribute("aria-hidden") === "true") &&
        marquees[1].querySelectorAll('[data-slot="kibo-ui-marquee-fade"]').length === 0;
    })()
  JS
end
expect("the left fade runs from the background to clear, the right the other way") do
  js(<<~JS)
    (() => {
      const left = getComputedStyle(document.querySelector('[data-side="left"]')).backgroundImage;
      const right = getComputedStyle(document.querySelector('[data-side="right"]')).backgroundImage;
      return left.includes("to right") && right.includes("to left");
    })()
  JS
end
expect("only the first marquee pauses on hover") do
  attr(roots, "data-pause-on-hover") == "" && js(%(document.querySelectorAll('#{roots}')[1].hasAttribute("data-pause-on-hover") === false))
end

# Motion is reduced in the probe: turn it on for the page to see the loop run.
js(%((document.documentElement.setAttribute("data-motion", "full"), true)))
js(%(document.querySelector('#{roots}').scrollIntoView({ block: "center" })))
wait 0.3
expect("the loop moves") do
  start = shift.call(0)
  poll.call { (shift.call(0) - start).abs > 5 }
end
expect("the second marquee, running right, moves the other way") do
  start = shift.call(1)
  poll.call { shift.call(1) - start > 5 }
end
hover "#{roots} [data-slot=\"kibo-ui-marquee-item\"]"
expect("hovering the first holds it still") do
  wait 0.3
  held = shift.call(0)
  wait 0.4
  shift.call(0) == held
end
js(%((document.documentElement.removeAttribute("data-motion"), true)))
