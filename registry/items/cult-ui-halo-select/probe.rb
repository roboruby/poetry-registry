# frozen_string_literal: true

# A query that matches nothing commits nothing; the list opens by click
# and by keyboard over its trigger, as wide as it; Preview cannot be
# picked; a pick sets the value, spells its label in and shows the check,
# then the chevron; Simulate load disables the trigger behind a spinner
# for two seconds; Clear selection brings the placeholder back; the empty
# select's list says so. Under the probe's reduced motion the blobs hold
# still; motion is switched on for the pick, the turn and the entrance.
root = '[data-slot="cult-ui-halo-select"]:has(#halo-select-demo)'
trigger = "#halo-select-demo"
list = "#halo-select-demo-content"
shown = "#{trigger} [data-slot='select-value']"
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.03
  end
  true
end
open = -> { attr(trigger, "aria-expanded") == "true" }
trailing = -> { attr(root, "data-trailing") }
rect = ->(selector) { js(%{(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.top, r.width, r.height]; })()}) }

js(%{void document.querySelector("#{trigger}").scrollIntoView({ block: "center" })})
wait 0.2

expect("under reduced motion the blobs have no animation") do
  js(%{Array.from(document.querySelectorAll('[data-slot^="cult-ui-halo-select-blob-"]')).every((el) => getComputedStyle(el).animationName === "none")})
end
note("the trigger's box (left, top, width, height)", rect.call(trigger))
expect("the trigger is Poetry's combobox, its placeholder shown and the chevron in the thumb") do
  attr(trigger, "role") == "combobox" && text(shown) == "Choose environment" && trailing.call == "chevron"
end
expect("Poetry's own chevron gives way to the thumb's") do
  js(%{getComputedStyle(document.querySelector("#{trigger} > svg")).display}) == "none"
end

focus trigger
type("zqx")
expect("a query that matches nothing commits nothing and opens nothing") do
  within.call(1) { text(shown) == "Choose environment" } && !open.call
end
rest_glow = js(%{parseFloat(getComputedStyle(document.querySelector('#{root} [data-slot="cult-ui-halo-select-glow"]')).opacity)})
note("the rim with the trigger focused", rest_glow)
expect("focus lights the rim (0.92 of 0.72 while translucent)") { within.call(1) { (js(%{parseFloat(getComputedStyle(document.querySelector('#{root} [data-slot="cult-ui-halo-select-glow"]')).opacity)}) - 0.6624).abs < 0.02 } }

js(%{document.documentElement.dataset.motion = "full"})
click trigger
expect("a click opens the list") { within.call(2) { open.call } }
expect("five options, Preview disabled") do
  count("#{list} [role='option']") == 5 && attr("#{list} [data-value='preview']", "aria-disabled") == "true"
end
expect("the chevron turns while the list is open") do
  within.call(1) { js(%{getComputedStyle(document.querySelector('#{root} [data-slot="cult-ui-halo-select-chevron-turn"]')).rotate}) == "180deg" }
end
expect("the options blur in one after another, the fifth 220ms after the first") do
  js(%{Array.from(document.querySelectorAll('#{list} [data-slot="cult-ui-halo-select-item-label"]')).map((el) => getComputedStyle(el).animationDelay).join(" ")}) ==
    "0s 0.055s 0.11s 0.165s 0.22s"
end
wait 0.6
expect("with no value the list opens over the trigger, its first option at the trigger's top") do
  t = rect.call(trigger)
  first = rect.call("#{list} [data-slot='select-item']")
  (first[1] - t[1]).abs <= 4 && (first[0] - t[0]).abs <= 8
end
expect("the list is as wide as the trigger, each option 44px tall") do
  (rect.call(list)[2] - rect.call(trigger)[2]).abs <= 2 && rect.call("#{list} [data-value='staging']")[3].round == 44
end

click "#{list} [data-value='preview']"
expect("Preview cannot be picked: the list stays open on the placeholder") { open.call && text(shown) == "Choose environment" }

# What the thumb shows and how many glyphs are spelled, at every change.
js(%{(() => { window.haloSelectSeen = []; const root = document.querySelector('#{root}'); new MutationObserver(() => window.haloSelectSeen.push(root.dataset.trailing + ":" + root.querySelectorAll('[data-slot="cult-ui-halo-select-glyph"]').length)).observe(root, { attributes: true, subtree: true, childList: true }); return true; })()})
seen = -> { js("window.haloSelectSeen.join(' ')") }
click "#{list} [data-value='staging']"
expect("a pick closes the list and sets the value") { within.call(2) { !open.call && text(shown) == "Staging" } }
expect("the check gives way to the chevron") { within.call(1.5) { trailing.call == "chevron" } }
note("the thumb and the glyphs through the pick", seen.call)
expect("the label was spelled in glyph by glyph while the check showed") { seen.call.split.include?("check:7") }
expect("the spelling ends and the value shows again") do
  within.call(1) { count("#{root} [data-slot='cult-ui-halo-select-glyph']").zero? && !js(%{document.querySelector('#{root}').hasAttribute("data-staggering")}) }
end
expect("focus returns to the trigger") { within.call(1) { js("document.activeElement?.id") == "halo-select-demo" } }

# The pointer leaves the list's place, or the option it rests on takes focus when the list reopens.
hover "#halo-select-demo-heading"
press "Enter"
expect("Enter opens the list") { within.call(2) { open.call } }
expect("reopened, Staging sits over the trigger's text") do
  within.call(1) do
    value_box = rect.call(shown)
    item_box = rect.call("#{list} [data-value='staging'] [data-slot='select-item-text']")
    ((item_box[1] + (item_box[3] / 2)) - (value_box[1] + (value_box[3] / 2))).abs <= 2
  end
end
expect("focus sits on Staging") { js("document.activeElement?.dataset?.value") == "staging" }
press "ArrowDown"
press "Enter"
expect("the arrow and Enter pick Development") { within.call(2) { !open.call && text(shown) == "Development" } }
type(" ")
expect("Space opens it again") { within.call(2) { open.call } }
press "Escape"
expect("Escape closes it and focus is back on the trigger") do
  within.call(2) { !open.call && js("document.activeElement?.id") == "halo-select-demo" }
end

js(%{void document.querySelector("#{trigger}").scrollIntoView({ block: "center" })})
click text: "Simulate load"
expect("Simulate load disables the trigger, marks it busy and shows the spinner") do
  within.call(1) do
    js(%{document.querySelector("#{trigger}").disabled}) && attr(trigger, "aria-busy") == "true" && trailing.call == "spinner"
  end
end
expect("the button that started it is disabled while it runs") { js(%{Array.from(document.querySelectorAll("button")).find((b) => b.textContent.trim() === "Simulate load").disabled}) }
click trigger
expect("a busy trigger does not open") { !open.call }
expect("the load ends after two seconds") do
  within.call(3.5) do
    !js(%{document.querySelector("#{trigger}").disabled}) && attr(trigger, "aria-busy").nil? && trailing.call == "chevron"
  end
end
expect("and the button is enabled again") { !js(%{Array.from(document.querySelectorAll("button")).find((b) => b.textContent.trim() === "Simulate load").disabled}) }

click text: "Clear selection"
expect("Clear selection brings the placeholder back") do
  within.call(1) { text(shown) == "Choose environment" && !attr(trigger, "data-placeholder").nil? && js(%{document.querySelector("#halo-select-demo-native").value}) == "" }
end

js(%{void document.querySelector("#halo-select-empty").scrollIntoView({ block: "center" })})
wait 0.2
click "#halo-select-empty"
expect("the empty select opens a list that says it has no options") do
  within.call(2) do
    attr("#halo-select-empty", "aria-expanded") == "true" && text("#halo-select-empty-content [role='option']") == "No options."
  end
end
expect("its message cannot be chosen") { attr("#halo-select-empty-content [role='option']", "aria-disabled") == "true" }
press "Escape"
expect("Escape closes it") { within.call(2) { attr("#halo-select-empty", "aria-expanded") == "false" } }
