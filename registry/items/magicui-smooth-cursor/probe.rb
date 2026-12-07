# frozen_string_literal: true

# The cursor turns on the original's spring (stiffness 300, damping 60),
# slower than it moves: half a second into a turn it has made about 93% of
# it (91 to 94 a frame or two early or late), where poetry-motion's gentle
# preset, which the port used before, has made 97% and snappy all of it.
# While it moves it squeezes to about 0.95 from its rest at 1, never from
# 0. The proof runs with motion reduced, where the cursor follows the mouse
# without turning, so the steps turn motion on for the page
# (data-motion="full", the switch poetry-motion reads; the controller asks
# at every move), rest the pointer on the card's title, move it down to the
# dashed box, and read the cursor's turn and scale every frame.
cursor = '[data-slot="magicui-smooth-cursor"]'

js(%(document.documentElement.dataset.motion = "full"))
hover '#demo [data-slot="card-title"]'
wait 0.3
expect("the cursor shows once the pointer moves") { attr(cursor, "data-active") == "" }

js(<<~JS)
  (() => {
    const cursor = document.querySelector('#{cursor}');
    const read = (name) => { const value = cursor.style.getPropertyValue(name); return value === "" ? null : parseFloat(value); };
    const started = performance.now();
    window.cursorReadings = [];
    const frame = () => {
      const now = performance.now() - started;
      window.cursorReadings.push([now, read("--cursor-rotate"), read("--cursor-scale")]);
      if (now < 1800) requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
    return true;
  })()
JS
hover text: "Move your mouse around"
wait 1.9
readings = js("window.cursorReadings")
turning = readings.select { |_, turn, _| turn }
start = turning.first&.first
target = turning.last&.[](1)
share = lambda do |seconds|
  reading = turning.min_by { |time, _| (time - start - (seconds * 1000)).abs }
  reading[1] / target if reading && target&.nonzero?
end
scales = readings.filter_map(&:last)

note("the turn's target, its share at 0.25, 0.5 and 1 s, and the smallest scale",
     [ target, *[ 0.25, 0.5, 1 ].map { share.call(_1)&.round(3) }, scales.min ])
expect("the move turns the cursor toward where it heads") { target.to_f.abs >= 20 }
expect("half a second into the turn it has made about 93% of it") { share.call(0.5)&.between?(0.9, 0.955) }
expect("by 1 s the turn has all but settled") { share.call(1).to_f >= 0.985 }
expect("it squeezes to about 0.95 from its rest at 1, never from 0") { scales.any? && scales.min.between?(0.93, 0.97) && scales.first.to_f >= 0.99 }
