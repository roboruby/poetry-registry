# frozen_string_literal: true

# The loop keeps moving under the pointer, as the original does; speed: is
# pixels per second; a hover pace changes the speed where the items are,
# with no jump, and leaving puts the speed back; the Pause control holds it
# still and plays it on. Motion is turned on for the page, since the probe
# runs with it reduced.
js(%(document.documentElement.dataset.motion = "full"))
viewport = '[data-slot="motion-primitives-infinite-slider"] [data-slot="marquee-viewport"]'
pause = '[data-slot="motion-primitives-infinite-slider"] [data-slot="marquee-pause"]'
# Where the nth slider's first copy is, and when.
at = lambda do |nth|
  js(%{[performance.now(), document.querySelectorAll('#{viewport} > [data-slot="marquee-track"]:first-child')[#{nth}].getBoundingClientRect().left]})
end
# Pixels a second the nth slider's first copy moves over a wait.
speed = lambda do |nth, seconds = 0.8|
  first = at.(nth)
  wait seconds
  last = at.(nth)
  ((last[1] - first[1]).abs / ((last[0] - first[0]) / 1000.0)).round(1)
end
moving = ->(nth = 0) { speed.(nth, 0.4) > 1 }

wait 0.3
expect("the loop moves") { moving.call }
first_pace = speed.(0)
note("speed: 100 moves the first slider, pixels a second", first_pace)
expect("speed: 100 moves it about 100 pixels a second") { first_pace.between?(80, 120) }
hover viewport
expect("and keeps moving under the pointer") { moving.call }

before = at.(1)
hover viewport, nth: 1
after = at.(1)
step = (after[1] - before[1]).abs
note("the second slider's travel across the hover, pixels in its milliseconds", [ step.round(1), (after[0] - before[0]).round ])
expect("the hover pace takes over where the items are, with no jump") { step <= 100 * (after[0] - before[0]) / 1000.0 + 4 }
hover_pace = speed.(1)
note("speed_on_hover: 20 under the pointer, pixels a second", hover_pace)
expect("under the pointer it moves about 20 pixels a second") { hover_pace.between?(14, 26) }
@page.mouse.move(x: 4, y: 4)
wait 0.2
back = speed.(1)
note("after the pointer leaves, pixels a second", back)
expect("off it, back to about 100") { back.between?(80, 120) }

click pause
expect("Pause holds it still") { !moving.call }
click pause
expect("and pressed again it moves on") { moving.call }
js(%(delete document.documentElement.dataset.motion))
