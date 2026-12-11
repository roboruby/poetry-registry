# frozen_string_literal: true

# The determinate bar is a progressbar named Uploading at 64 of 100 with its
# percent above it; setting the fill's width animates it with motion and
# jumps under reduced motion; the indeterminate bar has no value and its
# strip runs the item's keyframes with motion.
bar = '#halo-progress-demo [role="progressbar"]'
fill = "#{bar} [data-slot='progress-indicator']"
strip = '#halo-progress-indeterminate [data-slot="progress-indicator"]'

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
moving = lambda do |selector, property|
  js(%{document.querySelector(#{selector.to_json}).getAnimations().some((a) => a.transitionProperty === #{property.to_json})})
end
animation_name = lambda do |selector|
  js(%{getComputedStyle(document.querySelector(#{selector.to_json})).animationName})
end
motion = js(%{matchMedia("(prefers-reduced-motion: reduce)").matches}) == false

expect("the bar is a progressbar named Uploading at 64 of 100") do
  attr(bar, "aria-label") == "Uploading" && attr(bar, "aria-valuenow") == "64" &&
    attr(bar, "aria-valuemin") == "0" && attr(bar, "aria-valuemax") == "100"
end
expect("the caption row shows the label and 64%") do
  text('#halo-progress-demo [data-slot="cult-ui-halo-progress-label"]') == "Uploading" &&
    text('#halo-progress-demo [data-slot="cult-ui-halo-progress-value"]') == "64%"
end
expect("the fill is 64% of the track wide") do
  (js(%{document.querySelector(#{fill.to_json}).getBoundingClientRect().width / document.querySelector(#{bar.to_json} + " [data-slot=progress-track]").clientWidth}) - 0.64).abs < 0.02
end

js(%{document.querySelector(#{fill.to_json}).style.width = "20%"})
if motion
  expect("with motion a changed width runs a transition") { moving.call(fill, "width") }
  expect("and settles on the new width") do
    soon.call { (js(%{document.querySelector(#{fill.to_json}).getBoundingClientRect().width / document.querySelector(#{bar.to_json} + " [data-slot=progress-track]").clientWidth}) - 0.2).abs < 0.02 }
  end
else
  expect("under reduced motion a changed width runs no transition") { !moving.call(fill, "width") }
  expect("and is at the new width at once") do
    (js(%{document.querySelector(#{fill.to_json}).getBoundingClientRect().width / document.querySelector(#{bar.to_json} + " [data-slot=progress-track]").clientWidth}) - 0.2).abs < 0.02
  end
end

expect("the indeterminate bar has no value and no readout") do
  attr('#halo-progress-indeterminate [role="progressbar"]', "aria-valuenow").nil? &&
    count('#halo-progress-indeterminate [data-slot="cult-ui-halo-progress-row"]').zero?
end
expect("its name is Progress") { attr('#halo-progress-indeterminate [role="progressbar"]', "aria-label") == "Progress" }
if motion
  expect("with motion its strip runs the item's keyframes") { animation_name.call(strip) == "community-cult-ui-halo-progress-slide" }
  expect("and the rim's blob travels") do
    animation_name.call('#halo-progress-demo [data-slot="cult-ui-halo-progress-blob"]') == "community-cult-ui-halo-progress-blob"
  end
else
  expect("under reduced motion the strip rests at the start") { animation_name.call(strip) == "none" }
  expect("and the blob holds still") { animation_name.call('#halo-progress-demo [data-slot="cult-ui-halo-progress-blob"]') == "none" }
end
