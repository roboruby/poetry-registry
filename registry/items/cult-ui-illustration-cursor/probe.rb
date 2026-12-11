# frozen_string_literal: true

# The six cursors: two show at load, four fade in after their wait, and
# the float drifts when motion is on and rests when it is reduced.
float = '[data-slot="cult-ui-illustration-cursor-float"]'
opacity = ->(index) { js(%(parseFloat(getComputedStyle(document.querySelectorAll('#{float}')[#{index}]).opacity))) }
moved = -> { js(%(Array.from(document.querySelectorAll('#{float}')).map((el) => getComputedStyle(el).transform).join("|"))) }
reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches || document.documentElement.dataset.motion === "reduce"))

expect("six cursors are drawn") { count('[data-slot="cult-ui-illustration-cursor"]') == 6 }
expect("each is named by its text") { text('[data-slot="cult-ui-illustration-cursor-label"]').include?("John") }
expect("the arrows are hidden from assistive technology") { js(%(document.querySelectorAll('[data-slot="cult-ui-illustration-cursor-glyph"][aria-hidden="true"]').length)) == 6 }
expect("the first two are visible at load") { opacity.call(0) == 1 && opacity.call(1) == 1 }

deadline = Time.now + 3
wait(0.1) until Time.now > deadline || (2..5).all? { |index| opacity.call(index) == 1 }
expect("the four late cursors reach full opacity") { (2..5).all? { |index| opacity.call(index) == 1 } }

first = moved.call
if reduced
  wait(1.3)
  expect("under reduced motion every cursor rests at translate(0, 0)") do
    moved.call == first && first.split("|").all? { |value| value == "none" || value == "matrix(1, 0, 0, 1, 0, 0)" }
  end
else
  deadline = Time.now + 3
  wait(0.1) until Time.now > deadline || moved.call != first
  expect("with motion on the cursors drift") { moved.call != first }
end
