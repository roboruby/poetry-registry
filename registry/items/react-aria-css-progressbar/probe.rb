# frozen_string_literal: true

# The bar whose amount is not known has no aria-valuenow and no readout,
# and its fill spans the track in diagonal stripes, as the original's
# does, where Poetry slides a segment. The bar given value_text: reads its
# words and says them as aria-valuetext; aria-valuenow stays the number.
unknown = %([data-slot="progress"][data-indeterminate])
words = %([data-slot="progress"][aria-valuetext])
fill = js(<<~JS)
  (() => {
    const bar = document.querySelector(#{unknown.to_json});
    const track = bar.querySelector('[data-slot="progress-track"]').getBoundingClientRect();
    const fill = bar.querySelector('[data-slot="progress-indicator"]');
    const box = fill.getBoundingClientRect();
    return [track.width - box.width, box.left - track.left, getComputedStyle(fill).backgroundImage];
  })()
JS

expect("one bar does not know its amount") { count(unknown) == 1 }
expect("it has no aria-valuenow") { attr(unknown, "aria-valuenow").nil? }
expect("and no readout") { count(%(#{unknown} [data-slot="progress-value"])) == 0 }
expect("its fill spans the track inside the 1px inset") { (fill[0] - 2).abs < 0.5 && (fill[1] - 1).abs < 0.5 }
expect("in diagonal stripes") { fill[2].start_with?("linear-gradient(45deg") }
expect("the uploading bar reads its words") { text(%(#{words} [data-slot="progress-value"])) == "3 of 8 files" }
expect("and says them as aria-valuetext") { attr(words, "aria-valuetext") == "3 of 8 files" }
expect("while aria-valuenow stays the number") { attr(words, "aria-valuenow") == "3" }
