# frozen_string_literal: true

# The demo starts as the original's does: "Pixel Fonts" in wave with auto
# play, 340 ms between faces and 200 ms between characters. Reduced
# motion holds auto play still at the wave's start; motion on runs it.
# Auto Play off starts again at rest, the mode buttons switch the mode
# (multi and random rest on the golden-ratio spread), hovering runs the
# faces and leaving stops them where they are, uniform wears one face on
# the heading and Enter or Space steps it once, and the text, prefix,
# isolate, heading level, slider and label controls reach the heading at
# once. Every timed state is waited for with a deadline.
root = "#pixel-heading"
heading = %(#{root} [data-slot="cult-ui-pixel-heading-character-heading"])
label = %(#{root} [data-slot="cult-ui-pixel-heading-character-label"])
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
faces = lambda do
  js(%(Array.from(document.querySelectorAll(#{"#{heading} [data-slot=\"cult-ui-pixel-heading-character-character\"]".to_json})).map((span) => span.dataset.face || "")))
end
spans = lambda do
  js(%(Array.from(document.querySelectorAll(#{"#{heading} [data-slot=\"cult-ui-pixel-heading-character-character\"]".to_json})).map((span) => [span.textContent, span.dataset.face || ""])))
end
words = ->(target) { js(%(document.querySelector(#{target.to_json}).textContent)) }
opacity = -> { js(%(getComputedStyle(document.querySelector(#{label.to_json})).opacity)).to_f }
wave_rest = %w[square grid circle triangle line] * 2
golden_rest = %w[square triangle grid line circle] * 2
mode = ->(name) { click %([command="--mode"][value="#{name}"]) }

expect("the heading is an h1 named by its whole text") { js(%(document.querySelector(#{heading.to_json}).localName)) == "h1" && attr(heading, "aria-label") == "Pixel Fonts" }
expect("each character but the space is its own span, in the wave's faces at its start") { faces.call == wave_rest }
expect("auto play marks it active and shows WAVE under it") do
  attr(heading, "data-state") == "active" && words.call(label) == "Wave" && settle.call { opacity.call > 0.99 }
end
still = faces.call
wait 0.6
expect("motion reduced, auto play holds still past the interval") { faces.call == still }

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, auto play runs the faces") { settle.call { faces.call != wave_rest } }
first = faces.call
expect("and keeps running") { settle.call { faces.call != first } }
note "two reads", [ first, faces.call ]

click "#pixel-heading-auto_play"
expect("Auto Play off starts again at rest, idle, its label fading out") do
  settle.call { faces.call == wave_rest && attr(heading, "data-state") == "idle" && opacity.call < 0.01 }
end
rest = faces.call
wait 0.5
expect("and at rest nothing moves") { faces.call == rest }

mode.call("multi")
expect("multi spreads the faces by the golden ratio: square, triangle, grid, line, circle") do
  settle.call { attr(heading, "data-mode") == "multi" && faces.call == golden_rest }
end
expect("and the multi button is pressed, wave no longer") do
  attr('[command="--mode"][value="multi"]', "aria-pressed") == "true" && attr('[command="--mode"][value="wave"]', "aria-pressed") == "false"
end

hover heading
expect("hovering runs the faces, active, the label showing MULTI") do
  settle.call { attr(heading, "data-state") == "active" && faces.call != golden_rest && opacity.call > 0.99 }
end
expect("the label names the mode") { words.call(label) == "Multi" }
hover "#pixel-heading-text"
expect("leaving stops the run, idle, the label fading out") { settle.call { attr(heading, "data-state") == "idle" && opacity.call < 0.01 } }
left = faces.call
wait 0.5
expect("and the faces stay where the run stopped, as the original's do") { faces.call == left }
note "where the run stopped", left

mode.call("random")
expect("random rests on the golden-ratio spread too") { settle.call { attr(heading, "data-mode") == "random" && faces.call == golden_rest } }
hover heading
expect("hovering scrambles it") { settle.call { faces.call != golden_rest } }
hover "#pixel-heading-text"

mode.call("uniform")
expect("uniform wears the default font index's face on the heading itself, triangle, with no character spans") do
  settle.call { attr(heading, "data-face") == "triangle" && faces.call.empty? && words.call(heading) == "Pixel Fonts" }
end
js("document.documentElement.dataset.motion = 'reduce'")
js(<<~JS)
  (() => {
    window.pixelHeadingChanges = [];
    document.addEventListener("community--cult-ui-pixel-heading-character:change", (event) => window.pixelHeadingChanges.push(event.detail.face));
    document.querySelector(#{heading.to_json}).scrollIntoView({ block: "center" });
  })()
JS
wait 0.2
focus heading
expect("focus marks it active and names the face, TRIANGLE") { settle.call { attr(heading, "data-state") == "active" && words.call(label) == "Triangle" } }
press "Enter"
expect("Enter steps it once, to line") { settle.call { attr(heading, "data-face") == "line" && words.call(label) == "Line" } }
wait 0.5
expect("and motion reduced, it holds there") { attr(heading, "data-face") == "line" }
press " "
expect("Space steps once more, to square") { settle.call { attr(heading, "data-face") == "square" } }
expect("each new face dispatches change") { js("window.pixelHeadingChanges") == %w[line square] }
click text: "Restart"
expect("Restart starts it again on triangle") { settle.call { attr(heading, "data-face") == "triangle" && attr(heading, "data-state") == "idle" } }

mode.call("wave")
focus "#pixel-heading-text"
js("document.querySelector('#pixel-heading-text').select()")
type "Hello world"
expect("the Text field changes the words and the heading's name at once") do
  settle.call { attr(heading, "aria-label") == "Hello world" && spans.call.map(&:first).join == "Helloworld" }
end
focus "#pixel-heading-prefix"
type "Shadcn,"
prefix = %(#{heading} [data-slot="cult-ui-pixel-heading-character-prefix"])
expect("the Prefix field puts still text before the words, in the heading's own font") do
  settle.call { attr(heading, "aria-label") == "Shadcn, Hello world" && words.call(prefix) == "Shadcn," && attr(prefix, "data-face").nil? }
end
click "#pixel-heading-prefix_font"
click '[data-slot="select-item"][data-value="grid"]'
expect("Prefix Font grid puts the prefix in the grid face") { settle.call { attr(prefix, "data-face") == "grid" } }

expect("the isolate field shows only while Isolate Characters is on") { !visible?("#pixel-heading-isolate_characters") }
click "#pixel-heading-isolate"
expect("Isolate Characters on shows the characters field") { settle.call { visible?("#pixel-heading-isolate_characters") } }
focus "#pixel-heading-isolate_characters"
js("document.querySelector('#pixel-heading-isolate_characters').select()")
type "o"
expect("each o keeps the sans face, the rest keep their pixel faces") do
  settle.call do
    pairs = spans.call
    pairs.select { _1.first == "o" }.map(&:last) == %w[sans sans] && pairs.reject { _1.first == "o" }.all? { %w[square grid circle triangle line].include?(_1.last) }
  end
end
click "#pixel-heading-isolate_font"
click '[data-slot="select-item"][data-value="mono"]'
expect("mono in the select puts them in the mono face") { settle.call { spans.call.select { _1.first == "o" }.map(&:last) == %w[mono mono] } }
click "#pixel-heading-isolate"
expect("and Isolate Characters off gives them their pixel faces again") do
  settle.call { spans.call.select { _1.first == "o" }.none? { %w[sans mono].include?(_1.last) } }
end

click "#pixel-heading-heading_level"
click '[data-slot="select-item"][data-value="h2"]'
expect("Heading Level h2 makes the heading an h2 with the same name") do
  settle.call { js(%(document.querySelector(#{heading.to_json}).localName)) == "h2" && attr(heading, "aria-label") == "Shadcn, Hello world" }
end
hover heading
expect("and the h2 still answers the pointer") { settle.call { attr(heading, "data-state") == "active" } }
hover "#pixel-heading-text"

focus '[data-cult-ui-pixel-heading-character-option="cycle_interval"] [role="slider"]'
press "ArrowRight"
expect("a step of the Cycle Interval slider reads 350 and reaches the heading") do
  settle.call do
    words.call('output[data-cult-ui-pixel-heading-character-option="cycle_interval"]') == "350" &&
      attr(root, "data-community--cult-ui-pixel-heading-character-cycle-interval-value").to_f == 350
  end
end

click "#pixel-heading-show_label"
expect("Show Label off hides the label") { settle.call { !visible?(label) && attr(label, "hidden") } }
js("delete document.documentElement.dataset.motion")
