# frozen_string_literal: true

# The dragged frame, the hover frame and the events frame: a drag moves the
# handle and the clips, a move without a press moves nothing in drag mode and
# does in hover mode, the keys move it, and the drag events fire once each.
# Every state that follows an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
frames = '[data-slot="kibo-ui-comparison"]'
box = lambda do |index|
  js(%((() => { const frame = document.querySelectorAll('#{frames}')[#{index}]; frame.scrollIntoView({ block: "center" }); const r = frame.getBoundingClientRect(); return [r.left, r.top, r.width, r.height]; })()))
end
now = ->(index) { js(%(document.querySelectorAll('#{frames}')[#{index}].getAttribute("aria-valuenow"))).to_i }
clip = lambda do |index, side|
  js(%(getComputedStyle(document.querySelectorAll('#{frames}')[#{index}].querySelector('[data-slot="kibo-ui-comparison-#{side}"]')).clipPath))
end
handle_left = ->(index) { js(%(document.querySelectorAll('#{frames}')[#{index}].querySelector('[data-slot="kibo-ui-comparison-handle"]').getBoundingClientRect().left + 20)) }

expect("the frames are sliders with a name and the start value") do
  count(frames) == 3 && now.(0) == 50 && now.(1) == 30 &&
    js(%(document.querySelector('#{frames}').getAttribute("aria-label"))) == "Comparison slider" &&
    js(%(document.querySelector('#{frames}').getAttribute("role"))) == "slider"
end
expect("the drag frame's handle holds a grip, the hover frame's does not") do
count("#{frames} svg") == 2 && js(%(document.querySelectorAll('#{frames}')[1].querySelectorAll("svg").length)) == 0
end

js(%((() => { window.kiboComparison = []; document.addEventListener("community--kibo-ui-comparison:drag-start", () => window.kiboComparison.push("start")); document.addEventListener("community--kibo-ui-comparison:drag-end", () => window.kiboComparison.push("end")); document.addEventListener("community--kibo-ui-comparison:change", (e) => window.kiboComparison.push("change:" + Math.round(e.detail.value))); return true; })()))
left, top, width, height = box.(2)
y = top + (height / 2)
expect("the frame renders the first 50 percent split") { now.(2) == 50 && soon.call { clip.(2, "left").include?("inset(0px 0px 0px") } }

@page.mouse.move(x: left + (width * 0.8), y: y)
sleep 0.3
expect("a move without a press does not move the handle in drag mode") { now.(2) == 50 }
@page.mouse.move(x: left + (width * 0.5), y: y)
@page.mouse.down
sleep 0.1
expect("pressing alone does not move it") { now.(2) == 50 }
expect("the frame shows it is dragging") { soon.call { js(%(document.querySelectorAll('#{frames}')[2].hasAttribute("data-dragging"))) } }
@page.mouse.move(x: left + (width * 0.25), y: y, steps: 6)
expect("dragging moves aria-valuenow to 25") { soon.call { now.(2) == 25 } }
expect("and the handle sits at the pointer") { soon.call { (handle_left.(2) - (left + (width * 0.25))).abs < 2 } }
expect("and the left item is clipped from 25 percent") { soon.call { clip.(2, "left") == "inset(0px 0px 0px 25%)" } }
expect("and the right item is clipped to the same 25 percent") { soon.call { clip.(2, "right") == "inset(0px 75% 0px 0px)" } }
@page.mouse.up
expect("releasing ends the drag") { soon.call { !js(%(document.querySelectorAll('#{frames}')[2].hasAttribute("data-dragging"))) } }
expect("the drag started once, changed, and ended once") do
  soon.call do
    log = js("window.kiboComparison")
    log.count("start") == 1 && log.count("end") == 1 && log.first == "start" && log.last == "end" &&
      log.include?("change:25")
  end
end
@page.mouse.move(x: left + (width * 0.6), y: y)
sleep 0.3
expect("a move after the release changes nothing") { now.(2) == 25 }

# Leaving the frame ends a drag.
js("(() => { window.kiboComparison.length = 0; return true; })()")
@page.mouse.move(x: left + (width * 0.5), y: y)
@page.mouse.down
@page.mouse.move(x: left + (width * 0.7), y: y, steps: 4)
@page.mouse.move(x: left + (width * 0.7), y: top - 40, steps: 4)
# The pointer leaves upward into the hover frame, which follows it: its change events are not the drag's.
expect("leaving the frame ends the drag") { soon.call { js("window.kiboComparison").include?("end") } }
@page.mouse.up
expect("one end for the one start") { js("window.kiboComparison").count("end") == 1 && js("window.kiboComparison").count("start") == 1 }

# Hover mode follows the mouse with no press.
hleft, htop, hwidth, hheight = box.(1)
hy = htop + (hheight / 2)
@page.mouse.move(x: hleft + (hwidth * 0.7), y: hy, steps: 5)
expect("the hover frame follows the mouse with no press") { soon.call { (now.(1) - 70).abs <= 1 } }
expect("and its handle sits at the mouse") { soon.call { (handle_left.(1) - (hleft + (hwidth * 0.7))).abs < 2 } }
expect("and it dispatched no drag event") { js("window.kiboComparison").count("start") == 1 }

# Keyboard on the first frame.
js(%(document.querySelectorAll('#{frames}')[0].focus(); true))
press "ArrowRight"
expect("ArrowRight moves it one step") { soon.call { now.(0) == 51 } }
press "ArrowLeft"
press "ArrowLeft"
expect("ArrowLeft moves it back") { soon.call { now.(0) == 49 } }
press "PageUp"
expect("Page Up moves it ten") { soon.call { now.(0) == 59 } }
press "Home"
expect("Home goes to 0") { soon.call { now.(0) == 0 } }
press "End"
expect("End goes to 100") { soon.call { now.(0) == 100 } }
expect("the drag events did not fire for the keys") { js("window.kiboComparison").count("start") == 1 }
shot("done")
