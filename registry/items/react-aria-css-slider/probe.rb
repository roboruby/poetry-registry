# frozen_string_literal: true

# Each slider shows its value at the end of the label's row, as the
# original's output does, and the readout follows the thumb: two steps
# right from 40 read 42. A vertical slider hides it, and a disabled
# slider's thumb says it is disabled.
volume = '#prefs_volume [data-slot="slider-value"]'
thumb = '#prefs_volume [role="slider"]'
on_label_row = <<~JS
  (() => {
    const slider = document.querySelector("#prefs_volume");
    const out = slider.querySelector('[data-slot="slider-value"]').getBoundingClientRect();
    const label = slider.parentElement.querySelector('[data-slot="field-label"]').getBoundingClientRect();
    const track = slider.querySelector('[data-slot="slider-track"]').getBoundingClientRect();
    return Math.abs(out.bottom - label.bottom) <= 1 && Math.abs(out.right - track.right) <= 1;
  })()
JS

expect("the volume reads 40") { text(volume) == "40" }
expect("at the end of the label's row") { js(on_label_row) }
expect("the range reads 20–70") { text('#prefs_range [data-slot="slider-value"]') == "20–70" }
expect("the disabled slider reads 30") { text('#prefs_off [data-slot="slider-value"]') == "30" }
expect("and its thumb says it is disabled") { attr('#prefs_off [role="slider"]', "aria-disabled") == "true" }
expect("the vertical slider shows no readout") { !visible?('[data-slot="slider-value"][data-orientation="vertical"]') }
focus thumb
2.times { press "ArrowRight" }
expect("two steps right read 42") { text(volume) == "42" }
expect("as the thumb says") { attr(thumb, "aria-valuenow") == "42" }
