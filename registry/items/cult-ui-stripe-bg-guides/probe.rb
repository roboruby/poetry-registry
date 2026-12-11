# frozen_string_literal: true

# Six guides stand in the box, the first on its left edge and the last on
# its right; the lines are the original's dashed 1 px; under reduced motion
# every column stays on, its glow at rest, and no timer deals them, even
# past the interval; with motion on the glow runs, and every 3 seconds the
# next three columns in order take it (0-2, 3-5, 0-2 again) while the
# others slide theirs out; a column's turn on starts its glow from the
# first frame. The machine may be loaded: every state waits with a deadline.
guides = "#stripe-guides"
column = "[data-slot='cult-ui-stripe-bg-guides-column']"
glow = "[data-slot='cult-ui-stripe-bg-guides-glow']"
line = "[data-slot='cult-ui-stripe-bg-guides-line']"
settle = lambda do |limit = 6, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
active = -> { js(%(Array.from(document.querySelectorAll("#{guides} #{column}"), (c) => c.dataset.active === "true" ? 1 : 0).join(""))) }
running = -> { js(%(document.querySelector("#{guides} #{column}:first-child #{glow}").getAnimations().length)) }

expect("six columns stand in the box") { count("#{guides} #{column}") == 6 }
expect("the first line sits on the left edge, the last on the right, the rest in the middle") do
    js(%(Array.from(document.querySelectorAll("#{guides} #{line}"), (l) => l.dataset.edge).join(","))) == "start,middle,middle,middle,middle,end"
end
expect("a line is 1 px wide and dashed 1 px by 8 px") do
  js(%(((l) => { const s = getComputedStyle(l); return s.width === "1px" && s.backgroundSize === "1px 8px" && s.backgroundImage.includes("linear-gradient") })(document.querySelector("#{guides} #{line}"))))
end
expect("the controller put the options on the root") do
  settle.call { js(%(document.querySelector("#{guides}").style.getPropertyValue("--community-cult-ui-stripe-bg-guides-duration"))) == "8s" }
end
expect("motion reduced, every column is on and no glow runs") { settle.call { active.call == "111111" && running.call.zero? } }
wait 3.6
expect("and a little past the interval nothing has been dealt") { active.call == "111111" && running.call.zero? }
note "a glow at rest", js(%(getComputedStyle(document.querySelector("#{guides} #{column}:nth-child(3) #{glow}")).top))

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the glow runs on its keyframes") { settle.call { running.call.positive? } }
first = js(%(parseFloat(getComputedStyle(document.querySelector("#{guides} #{column}:first-child #{glow}")).top)))
expect("and it moves") do
  settle.call(5) { js(%(parseFloat(getComputedStyle(document.querySelector("#{guides} #{column}:first-child #{glow}")).top))) != first }
end
expect("the first dealing leaves the next three columns glowing") { settle.call(6) { active.call == "000111" } }
expect("the second brings the first three back") { settle.call(6) { active.call == "111000" } }
expect("a column that is on again plays its glow from the start") { settle.call { running.call.positive? } }
expect("a column that is off holds no animation") do
  js(%(document.querySelector("#{guides} #{column}:last-child #{glow}").getAnimations().filter((a) => a.animationName).length)).zero?
end

js("document.documentElement.dataset.motion = 'reduce'")
expect("motion reduced again, every column is back on and the glows stop") { settle.call { active.call == "111111" && running.call.zero? } }
js("delete document.documentElement.dataset.motion")
