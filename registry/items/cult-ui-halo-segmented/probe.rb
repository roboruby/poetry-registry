# frozen_string_literal: true

# Week is chosen on load and the thumb is placed under it. A click on Month
# moves data-pressed and aria-checked there, the thumb lands under it at
# once under the probe's reduced motion, change carries month and the line
# under the control says month. Pressing Month again keeps it. Arrow keys
# move focus without choosing and Space chooses. With motion on
# (data-motion="full") the thumb slides on its transition and arrives. A
# morph-like loss of data-placed shows the look on the chosen segment until
# the thumb is placed again, and inside a scaled section the thumb still
# lands under its option. The solid control skips its disabled option.
demo = "#halo-segmented-demo"
solid = "#halo-segmented-solid"
item = ->(root, value) { %(#{root} [data-slot="toggle-group-item"][data-value="#{value}"]) }
thumb = ->(root) { %(#{root} [data-slot="cult-ui-halo-segmented-thumb"]) }
pressed = lambda do |root|
  js(%([...document.querySelectorAll('#{root} [data-slot="toggle-group-item"]')].filter((b) => b.hasAttribute("data-pressed")).map((b) => b.dataset.value)))
end
checked = lambda do |root|
  js(%([...document.querySelectorAll('#{root} [role="radio"][aria-checked="true"]')].map((b) => b.dataset.value)))
end
# Polls a check until it holds or three seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Whether the thumb is drawn over an option: same left and width, to
# three hundredths of a pixel, and shown.
over = lambda do |root, value|
  js(%((() => {
    const t = document.querySelector('#{thumb.call(root)}'), i = document.querySelector('#{item.call(root, value)}');
    const a = t.getBoundingClientRect(), b = i.getBoundingClientRect();
    return getComputedStyle(t).visibility === "visible" && Math.abs(a.left - b.left) < 0.03 && Math.abs(a.width - b.width) < 0.03;
  })()))
end
sliding = ->(root) { js(%(document.querySelector('#{thumb.call(root)}').getAnimations().some((a) => a.transitionProperty === "translate"))) }

expect("Week is the one chosen on load") { pressed.call(demo) == [ "week" ] && checked.call(demo) == [ "week" ] }
expect("the group is a radiogroup named Time range") do
  attr(%(#{demo} [data-slot="toggle-group"]), "role") == "radiogroup" && attr(%(#{demo} [data-slot="toggle-group"]), "aria-label") == "Time range"
end
expect("the thumb is placed under Week") { soon.call { attr(demo, "data-placed") == "" && over.call(demo, "week") } }
expect("the thumb is hidden from assistive technology") { attr(thumb.call(demo), "aria-hidden") == "true" }
expect("the three segments are the same width") do
  js(%(new Set([...document.querySelectorAll('#{demo} [data-slot="toggle-group-item"]')].map((b) => Math.round(b.getBoundingClientRect().width))).size)) == 1
end
expect("the blobs hold still under reduced motion") do
  js(%([...document.querySelectorAll('#{demo} [data-slot^="cult-ui-halo-segmented-blob"]')].every((b) => getComputedStyle(b).animationName === "none")))
end

js(%((() => {
  window.haloSegmentedChanges = [];
  window.haloSegmentedSlides = [];
  const root = document.querySelector('#{demo}');
  root.addEventListener("community--cult-ui-halo-segmented:change", (event) => {
    window.haloSegmentedChanges.push(event.detail.value);
    requestAnimationFrame(() => window.haloSegmentedSlides.push(root.querySelector('[data-slot="cult-ui-halo-segmented-thumb"]').getAnimations().length));
  });
})()))
click item.call(demo, "month")
expect("a click on Month moves data-pressed and aria-checked to it") { pressed.call(demo) == [ "month" ] && checked.call(demo) == [ "month" ] }
expect("the thumb lands under Month with no slide under reduced motion") do
  soon.call { over.call(demo, "month") } && soon.call { js("window.haloSegmentedSlides") == [ 0 ] }
end
expect("change carried month") { js("window.haloSegmentedChanges") == [ "month" ] }
expect("the line under the control says month") { text("#{demo} + p") == "Selected: month" }

click item.call(demo, "month")
expect("pressing Month again keeps it chosen") { soon.call { pressed.call(demo) == [ "month" ] && checked.call(demo) == [ "month" ] } }
expect("and changes nothing else") do
  js("window.haloSegmentedChanges") == [ "month" ] && over.call(demo, "month") && text("#{demo} + p") == "Selected: month"
end

focus item.call(demo, "month")
press "ArrowLeft"
expect("ArrowLeft moves focus to Week") { js("document.activeElement.dataset.value") == "week" }
expect("without choosing it") { pressed.call(demo) == [ "month" ] }
press " "
expect("Space chooses Week") { pressed.call(demo) == [ "week" ] && checked.call(demo) == [ "week" ] }
expect("and the thumb follows it") { soon.call { over.call(demo, "week") } }

js(%(document.documentElement.dataset.motion = "full"))
click item.call(demo, "day")
expect("with motion on the thumb slides on its transition") { sliding.call(demo) }
expect("and arrives under Day") { soon.call { !sliding.call(demo) && over.call(demo, "day") } }
js(%(delete document.documentElement.dataset.motion))

js(%(document.querySelector('#{demo}').removeAttribute("data-placed")))
expect("unplaced, the thumb is hidden and the chosen segment wears its look") do
  js(%(getComputedStyle(document.querySelector('#{thumb.call(demo)}')).visibility)) == "hidden" &&
    js(%(getComputedStyle(document.querySelector('#{item.call(demo, "day")}'), "::before").content)) != "none" &&
    js(%(getComputedStyle(document.querySelector('#{item.call(demo, "week")}'), "::before").content)) == "none"
end
js(%(document.querySelector('#{demo}').dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))))
expect("after a morph the thumb is placed under Day again") { soon.call { attr(demo, "data-placed") == "" && over.call(demo, "day") } }
expect("and the segment's own look is gone") do
  js(%(getComputedStyle(document.querySelector('#{item.call(demo, "day")}'), "::before").content)) == "none"
end

js(%(document.querySelector('#{demo}').parentElement.style.scale = "0.8"))
click item.call(demo, "week")
expect("inside a scaled section the thumb still lands under Week") { soon.call { pressed.call(demo) == [ "week" ] && over.call(demo, "week") } }
js(%(document.querySelector('#{demo}').parentElement.style.removeProperty("scale")))

expect("the solid control is solid, on Board") do
  attr(solid, "data-translucent") == "false" && pressed.call(solid) == [ "board" ] && soon.call { over.call(solid, "board") }
end
click item.call(solid, "timeline")
expect("a click on the disabled Timeline chooses nothing") { pressed.call(solid) == [ "board" ] }
focus item.call(solid, "board")
press "ArrowRight"
expect("ArrowRight from Board skips Timeline and wraps to List") { js("document.activeElement.dataset.value") == "list" }
press "Enter"
expect("Enter chooses List") { pressed.call(solid) == [ "list" ] && soon.call { over.call(solid, "list") } }
