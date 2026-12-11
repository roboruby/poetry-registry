# frozen_string_literal: true

# The section opens on Text, its reply whole under reduced motion (how a
# probe runs), and stays there: the bar does not drain. A press on Image
# shows the globe (paused on its still moment) and opens Image's
# description under its full bar; Video shows the bars and the clock at
# 0:00, holding still; Enter on a button shows its feature. With motion
# on, a press starts the new button's bar full and draining, the globe
# runs from its start, the section moves on by itself within about six
# seconds, the bars change height and the clock runs, and the Text reply
# streams to its end behind a caret. Back under reduced motion nothing
# moves. The machine may be loaded: every delayed state is waited for
# with a deadline.
root = "#tabs-illustration-vercel"
slot = "cult-ui-tabs-illustration-vercel"
tab = ->(id) { %(#{root} [data-slot="#{slot}-tab"][data-id="#{id}"]) }
now = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
settle = lambda do |limit = 5, &check|
  deadline = now.call + limit
  until check.call
    return false if now.call > deadline

    sleep 0.05
  end
  true
end
shown = -> { js(%(Array.from(document.querySelectorAll('#{root} [data-slot="#{slot}-panel"]')).filter((panel) => !panel.hidden).map((panel) => panel.dataset.kind))) }
pressed = -> { js(%(Array.from(document.querySelectorAll('#{root} [data-slot="#{slot}-tab"][aria-expanded="true"]')).map((button) => button.dataset.id))) }
open = -> { js(%(Array.from(document.querySelectorAll('#{root} [data-slot="#{slot}-description"][data-state="open"]')).map((description) => description.querySelector("p").textContent.slice(0, 12)))) }
# The share of its track a button's bar fills.
fill = ->(id) { js(%((() => { const button = document.querySelector('#{tab.(id)}'); return button.querySelector('[data-slot="#{slot}-drain"]').getBoundingClientRect().width / button.querySelector('[data-slot="#{slot}-track"]').getBoundingClientRect().width })())) }
stream = -> { text(%(#{root} [data-slot="#{slot}-stream"])) }
whole = -> { js(%(document.querySelector('#{root} [data-slot="#{slot}-words"]').textContent)) }
caret = -> { js(%(!document.querySelector('#{root} [data-slot="#{slot}-caret"]').hidden)) }
globe = %(#{root} [data-slot="#{slot}-globe"])
paused = -> { js(%(document.querySelector('#{globe}').animationsPaused())) }
moment = -> { js(%(document.querySelector('#{globe}').getCurrentTime())) }
heights = -> { js(%(Array.from(document.querySelectorAll('#{root} [data-slot="#{slot}-bar"]')).map((bar) => bar.getAttribute("height")))) }
clock = -> { text(%(#{root} [data-slot="#{slot}-clock"])) }

expect("the section opens on Text: its button pressed, its description open, its panel shown") do
  pressed.call == %w[text] && open.call == [ "Access the l" ] && shown.call == %w[text]
end
expect("the reply shows whole, with no caret") { stream.call == whole.call && whole.call.start_with?("Vercel is a cloud") && !caret.call }
expect("the Text bar is full and the others empty") do
  (fill.call("text") - 1).abs < 0.01 && fill.call("image").zero? && fill.call("video").zero?
end
expect("the Video button carries its New badge") { text(%(#{tab.("video")} [data-slot="#{slot}-badge"])) == "New" }

js(%((() => { window.tabsChanges = []; document.addEventListener("community--#{slot}:change", (event) => window.tabsChanges.push(event.detail.id)); return true })()))
click tab.("image")
expect("a press on Image shows the globe") { settle.call { shown.call == %w[image] && pressed.call == %w[image] } }
expect("and opens Image's description, closing Text's") { settle.call { open.call == [ "Generate and" ] } }
expect("Image's bar is full and Text's empty") { (fill.call("image") - 1).abs < 0.01 && fill.call("text").zero? }
expect("and dispatches change with its id") { js("window.tabsChanges") == %w[image] }
expect("the globe draws seven trails on its wire") do
  js(%(document.querySelectorAll('#{globe} radialGradient').length)) == 7 &&
    js(%(document.querySelectorAll('#{globe} animate').length)) == 28 &&
    count(%(#{globe} path[stroke*="-trail-"])) == 7
end
expect("reduced motion holds the globe on its still moment, 1 s in") { settle.call { paused.call && (moment.call - 1).abs < 0.01 } }

click tab.("video")
expect("a press on Video shows the bars and the clock") { settle.call { shown.call == %w[video] && pressed.call == %w[video] } }
expect("the clock reads 0:00 and the length 0:12") { clock.call == "0:00" && text(%(#{root} [data-slot="#{slot}-length"])) == "0:12" }
before = heights.call
expect("32 bars, as the original draws them at 0:00") { before.size == 32 && before.first == "10.00" && before[5] == "67.85" }

wait 6.5
expect("under reduced motion the section stays on Video, past its six seconds") { shown.call == %w[video] && pressed.call == %w[video] }
expect("and the bars and the clock hold still") { heights.call == before && clock.call == "0:00" }

focus tab.("text")
press "Enter"
expect("Enter on the Text button shows Text again") { settle.call { shown.call == %w[text] && pressed.call == %w[text] } }
expect("the button keeps the focus") { active.include?("Text") }
click tab.("text")
expect("a press on the shown button changes nothing") { js("window.tabsChanges") == %w[image video text] }

js(%(document.documentElement.dataset.motion = "full"))
click tab.("image")
expect("with motion on, a press on Image starts its bar full") { settle.call { shown.call == %w[image] } && fill.call("image") > 0.9 }
expect("and the globe runs from its start") { settle.call { !paused.call } && moment.call < 1.5 }
expect("the bar drains as the six seconds run") { settle.call(4) { fill.call("image") < 0.6 } }
note "Image's bar after its wait", fill.call("image").round(2)
expect("the section moves on to Video by itself") { settle.call(7) { shown.call == %w[video] && pressed.call == %w[video] } }
expect("and dispatches change for it") { js("window.tabsChanges").last == "video" }
first = heights.call
expect("the bars change height as the video plays") { settle.call(2) { heights.call != first } }
expect("and the clock runs") { settle.call(3) { clock.call == "0:01" } }
expect("its line fills with it") { settle.call(2) { js(%(parseFloat(document.querySelector('#{root} [data-slot="#{slot}-elapsed"]').style.width))) > 5 } }

click tab.("text")
expect("a press on Text starts its reply again behind a caret") do
  settle.call(2) { shown.call == %w[text] && caret.call && stream.call.length < whole.call.length }
end
expect("the reply streams to its end and the caret goes") { settle.call(8) { stream.call == whole.call && !caret.call } }

js(%(document.documentElement.dataset.motion = "reduce"))
click tab.("video")
expect("back under reduced motion, Video shows at 0:00") { settle.call { shown.call == %w[video] && clock.call == "0:00" } }
still = heights.call
wait 0.6
expect("and nothing moves") { heights.call == still && clock.call == "0:00" && pressed.call == %w[video] }
js(%(delete document.documentElement.dataset.motion))
