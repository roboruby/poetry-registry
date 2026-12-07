# frozen_string_literal: true

# The loop keeps moving under the pointer, as the original does, with or
# without hover_duration; the Pause control holds it still and plays it on.
# Motion is turned on for the page, since the probe runs with it reduced.
js(%(document.documentElement.dataset.motion = "full"))
viewport = '[data-slot="motion-primitives-infinite-slider"] [data-slot="marquee-viewport"]'
pause = '[data-slot="motion-primitives-infinite-slider"] [data-slot="marquee-pause"]'
# Whether the nth slider's first copy moved over a short wait.
moving = lambda do |nth = 0|
  read = -> { js(%(getComputedStyle(document.querySelectorAll('#{viewport} > [data-slot="marquee-track"]:first-child')[#{nth}]).translate)) }
  first = read.call
  wait 0.4
  read.call != first
end

expect("the loop moves") { moving.call }
hover viewport
expect("and keeps moving under the pointer") { moving.call }
hover viewport, nth: 1
expect("as does the one with a hover pace") { moving.call(1) }
click pause
expect("Pause holds it still") { !moving.call }
click pause
expect("and pressed again it moves on") { moving.call }
js(%(delete document.documentElement.dataset.motion))
