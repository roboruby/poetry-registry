# frozen_string_literal: true

# A click flips the switch and its hidden input, the thumb travels 18px (14px
# for the small one) and Space toggles; the hit area is 44px tall.
big = "#halo-switch-default"
small = "#halo-switch-small"
big_thumb = "#{big} [data-slot='switch-thumb']"
small_thumb = "#{small} [data-slot='switch-thumb']"

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
travel = lambda do |selector|
  js(%{parseFloat(getComputedStyle(document.querySelector(#{selector.to_json})).translate.split(" ")[0]) || 0})
end
input_on = lambda do |name|
  js(%{document.querySelector('input[type=checkbox][name=#{name}]').checked})
end
hit_height = lambda do |selector|
  js(%{parseFloat(getComputedStyle(document.querySelector(#{selector.to_json}), "::after").height)})
end

expect("the default switch starts on, with its input checked and the thumb at the far end") do
  attr(big, "aria-checked") == "true" && input_on.call("notifications") && soon.call { (travel.call(big_thumb) - 18).abs < 0.5 }
end
expect("the small switch starts off") { attr(small, "aria-checked") == "false" && !input_on.call("compact") }

click big
expect("a click turns the default switch off, input and all") do
  attr(big, "aria-checked") == "false" && !input_on.call("notifications")
end
expect("and the thumb returns to the start") { soon.call { travel.call(big_thumb).abs < 0.5 } }
click big
expect("a second click turns it on and the thumb travels 18px") do
  attr(big, "aria-checked") == "true" && input_on.call("notifications") && soon.call { (travel.call(big_thumb) - 18).abs < 0.5 }
end

click small
expect("a click turns the small switch on and its thumb travels 14px") do
  attr(small, "aria-checked") == "true" && input_on.call("compact") && soon.call { (travel.call(small_thumb) - 14).abs < 0.5 }
end

focus small
press "Space"
expect("Space turns the focused small switch off") do
  attr(small, "aria-checked") == "false" && !input_on.call("compact") && soon.call { travel.call(small_thumb).abs < 0.5 }
end

expect("the default switch's hit area is 44px tall") { (hit_height.call(big) - 44).abs < 0.5 }
expect("and the small switch's too") { (hit_height.call(small) - 44).abs < 0.5 }
expect("the default track is 40 by 22 and the small one 34 by 18") do
  js(%{[...document.querySelectorAll("#halo-switch-default, #halo-switch-small")].map((e) => { const r = e.getBoundingClientRect(); return Math.round(r.width) + "x" + Math.round(r.height) }).join()}) == "40x22,34x18"
end
