# frozen_string_literal: true

# The full player's seek slider keeps its thumb inside the track, as the
# original's does: at 0:00 the thumb's start edge meets the track's start,
# where a centred thumb would overhang it by half its width.
inside = <<~JS
  (() => {
    const seek = document.querySelector('[data-slot="tool-ui-audio-seek"] [data-slot="slider"]');
    const thumb = seek.querySelector('[role="slider"]').getBoundingClientRect();
    const track = seek.querySelector('[data-slot="slider-track"]').getBoundingClientRect();
    return Math.abs(thumb.left - track.left) <= 1;
  })()
JS

expect("the slider is the full player's, at 0:00") { attr('[data-slot="tool-ui-audio-seek"] [role="slider"]', "aria-valuenow") == "0" }
expect("its thumb starts where the track does") { js(inside) }
