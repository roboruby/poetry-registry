# frozen_string_literal: true

# The demo starts square at rest with hover set to triangle: hovering swaps
# to triangle (the label reads TRIANGLE), leaving returns to square. "cycle
# all" makes hovering step through the faces on the timer (motion on) and
# leaving stop it where it is, and Enter steps once. The Initial Font
# buttons change the resting face, the Text field the words, Heading Level
# the element, Show Label the label. Every timed state is waited for with a
# deadline.
root = "#pixel-heading-word"
heading = %(#{root} [data-slot="cult-ui-pixel-heading-word-heading"])
label = %(#{root} [data-slot="cult-ui-pixel-heading-word-label"])
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
words = ->(target) { js(%(document.querySelector(#{target.to_json}).textContent)) }
opacity = -> { js(%(getComputedStyle(document.querySelector(#{label.to_json})).opacity)).to_f }
face = -> { attr(heading, "data-face") }
initial = ->(name) { click %([command="--initial"][value="#{name}"]) }
behavior = ->(name) { click %([command="--hover"][value="#{name}"]) }
pressed = ->(command, name) { attr(%([command="#{command}"][value="#{name}"]), "aria-pressed") }

js("document.documentElement.dataset.motion = 'full'")
expect("the heading is an h1 in the square face, idle, with its label hidden by opacity") do
  js(%(document.querySelector(#{heading.to_json}).localName)) == "h1" && face.call == "square" &&
    attr(heading, "data-state") == "idle" && opacity.call < 0.01
end
expect("the buttons show square as the resting face and triangle as the hover") do
  pressed.call("--initial", "square") == "true" && pressed.call("--hover", "triangle") == "true" && pressed.call("--hover", "cycle") == "false"
end

hover heading
expect("hovering swaps to triangle, active, the label showing TRIANGLE") do
  settle.call { face.call == "triangle" && attr(heading, "data-state") == "active" && words.call(label) == "Triangle" && opacity.call > 0.99 }
end
hover "#pixel-heading-word-text"
expect("leaving returns to square, idle, the label fading out") do
  settle.call { face.call == "square" && attr(heading, "data-state") == "idle" && opacity.call < 0.01 }
end

behavior.call("cycle")
expect("cycle all is pressed, triangle no longer") { pressed.call("--hover", "cycle") == "true" && pressed.call("--hover", "triangle") == "false" }
hover heading
expect("hovering in cycle mode steps to the next face, grid, within an interval or two") do
  settle.call { face.call != "square" && attr(heading, "data-state") == "active" }
end
expect("and keeps stepping") do
  seen = face.call
  settle.call { face.call != seen }
end
hover "#pixel-heading-word-text"
expect("leaving stops the timer, idle") { settle.call { attr(heading, "data-state") == "idle" } }
stopped = face.call
wait 0.8
expect("and the face stays where it stopped") { face.call == stopped }
note "stopped on", stopped

behavior.call("circle")
initial.call("line")
expect("the Initial Font buttons change the resting face, line, and the pressed one") do
  settle.call { face.call == "line" && pressed.call("--initial", "line") == "true" && pressed.call("--initial", "square") == "false" }
end
hover heading
expect("swap to circle again on hover") { settle.call { face.call == "circle" } }
hover "#pixel-heading-word-text"
expect("and leaving goes back to line") { settle.call { face.call == "line" } }

behavior.call("cycle")
initial.call("square")
expect("back to cycle from square") { settle.call { face.call == "square" } }
js("document.documentElement.dataset.motion = 'reduce'")
js(%(document.querySelector(#{heading.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
focus heading
expect("focus marks it active without moving the face, motion reduced") { settle.call { attr(heading, "data-state") == "active" } && face.call == "square" }
press "Enter"
expect("Enter steps it once, to grid") { settle.call { face.call == "grid" } }
press " "
expect("Space steps once more, to circle") { settle.call { face.call == "circle" } }
wait 0.5
expect("and motion reduced, the face holds there") { face.call == "circle" }

focus "#pixel-heading-word-text"
js("document.querySelector('#pixel-heading-word-text').select()")
type "Hello"
expect("the Text field changes the words at once") { settle.call { words.call(heading) == "Hello" } }

click "#pixel-heading-word-heading_level"
click '[data-slot="select-item"][data-value="h2"]'
expect("Heading Level h2 makes the heading an h2 with the same words") do
  settle.call { js(%(document.querySelector(#{heading.to_json}).localName)) == "h2" && words.call(heading) == "Hello" }
end
behavior.call("triangle")
hover heading
expect("and the h2 still answers the pointer") { settle.call { face.call == "triangle" } }
hover "#pixel-heading-word-text"

click "#pixel-heading-word-show_label"
expect("Show Label off hides the label") { settle.call { !visible?(label) && attr(label, "hidden") } }
js("delete document.documentElement.dataset.motion")
