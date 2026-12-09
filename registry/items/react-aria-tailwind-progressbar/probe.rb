# frozen_string_literal: true

# The bar whose amount is not known has no aria-valuenow and no readout,
# and its segment, two fifths of the track, is not held at the track's
# start the way a known amount's fill is. The bar given value_text: reads
# its words and says them as aria-valuetext; aria-valuenow stays the number.
unknown = %([data-slot="progress"][data-indeterminate])
words = %([data-slot="progress"][aria-valuetext])
segment = js(<<~JS)
  (() => {
    const bar = document.querySelector(#{unknown.to_json});
    const track = bar.querySelector('[data-slot="progress-track"]').getBoundingClientRect();
    const fill = bar.querySelector('[data-slot="progress-indicator"]');
    return [fill.getBoundingClientRect().width / track.width, getComputedStyle(fill).left];
  })()
JS

expect("one bar does not know its amount") { count(unknown) == 1 }
expect("it has no aria-valuenow") { attr(unknown, "aria-valuenow").nil? }
expect("and no readout") { count(%(#{unknown} [data-slot="progress-value"])) == 0 }
expect("its segment is two fifths of the track") { (segment[0] - 0.4).abs < 0.01 }
expect("and is not held at the track's start") { segment[1] != "0px" }
expect("a known amount still fills from the start") do
  js(%(getComputedStyle(document.querySelector('[data-slot="progress"][aria-valuenow="40"] [data-slot="progress-indicator"]')).left)) == "0px"
end
expect("the downloading bar reads its words") { text(%(#{words} [data-slot="progress-value"])) == "45 MB of 100 MB" }
expect("and says them as aria-valuetext") { attr(words, "aria-valuetext") == "45 MB of 100 MB" }
expect("while aria-valuenow stays the number") { attr(words, "aria-valuenow") == "45" }
