plain = "#kibo-ui-avatar-stack-default"
spread = "#kibo-ui-avatar-stack-animate"
items = ' [data-slot="kibo-ui-avatar-stack-item"]'
width = ->(sel) { js(%(document.querySelector(#{sel.to_json}).getBoundingClientRect().width)).to_f }
mask = ->(sel, nth) { js(%(getComputedStyle(document.querySelectorAll(#{(sel + items).to_json})[#{nth}]).maskImage)).to_s }

expect("the first avatar has no mask") { mask.(plain, 0) == "none" }
expect("each later avatar has the crescent mask") { (1..3).all? { |n| mask.(plain, n).include?("radial-gradient") } }
expect("every avatar is a 40px box") { js(%(Array.from(document.querySelectorAll(#{(plain + items).to_json})).every((e) => e.getBoundingClientRect().width === 40 && e.getBoundingClientRect().height === 40))) }
expect("the avatar fills its box") { js(%(Array.from(document.querySelectorAll(#{(plain + items + ' [data-slot="avatar"]').to_json})).every((e) => e.getBoundingClientRect().width === 40))) }

resting_plain = width.(plain)
resting_spread = width.(spread)
hover plain
wait 0.8
expect("the plain stack does not move on hover") { width.(plain) == resting_plain }
hover spread
deadline = Time.now + 5
wait 0.2 until width.(spread) > resting_spread + 2 || Time.now > deadline
expect("hovering the animate stack widens the row") { width.(spread) > resting_spread + 2 }
