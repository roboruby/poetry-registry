# frozen_string_literal: true

# The background is painted with the original's first gradient and holds
# still while motion is reduced; with motion on it moves, mixing the two
# gradients in place; the duration slider reaches the controller; a stop's
# colour, position and a centre reach the painted background; Add Stop
# gives a gradient of another shape, which is taken at once, and a stop's
# remove button takes it back; Add Gradient adds a card and a gradient,
# Remove Gradient takes one away and the cards are numbered again; Copy
# Config copies the helper call with the current values; a theme token
# paints in its colour; and a morph's reset layer is painted again. The
# machine may be loaded: every state is waited for with a deadline.
root = "#animated-gradient"
layer = %(#{root} [data-slot="cult-ui-bg-animated-gradient-layer"])
cards = '[data-cult-ui-bg-animated-gradient-gradient="animated-gradient"]'
titles = %(#{cards} [data-slot="card-title"])
values = "data-community--cult-ui-bg-animated-gradient"
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
painted = -> { js(%(getComputedStyle(document.querySelector(#{layer.to_json})).backgroundImage)) }
written = lambda do
  js(%(document.querySelector(#{layer.to_json}).style.getPropertyValue("--community-cult-ui-bg-animated-gradient-image")))
end
gradients = -> { JSON.parse(attr(root, "#{values}-gradients-value")) }
rows = ->(nth) { js(%(document.querySelectorAll(#{cards.to_json})[#{nth}].querySelectorAll("[data-cult-ui-bg-animated-gradient-stop]").length)) }
center = ->(image) { image.to_s[/circle at ([\d.]+)% ([\d.]+)%/, 1].to_f }

expect("the controller paints the first gradient") { settle.call { written.call.to_s.start_with?("radial-gradient") } }
first = painted.call
note "the first gradient, painted", first
expect("it is the original's first: blue, deeper blue and teal round 30% 70%, transparent from 75%") do
  first.include?("circle at 30% 70%") && first.include?("rgb(52, 152, 219) 0%") &&
    first.include?("rgb(41, 128, 185) 25%") && first.include?("rgb(26, 188, 156) 50%") && first.include?("75%")
end
wait 0.4
expect("motion reduced, it holds still") { painted.call == first }

js("document.documentElement.dataset.motion = 'full'")
moved = nil
expect("motion on, the background moves between two reads") do
  settle.call do
    before = painted.call
    sleep 0.15
    moved = painted.call
    moved != before
  end
end
note "a moment of the motion", moved
expect("and mixes the two in place: the centre is between 30% and 70%") { center.call(moved).between?(30.01, 69.99) }
js("delete document.documentElement.dataset.motion")
expect("reduced again, it shows the first gradient, still") { settle.call { painted.call == first } }

click text: "Animation"
focus '[data-cult-ui-bg-animated-gradient-option="animation_duration"] [role="slider"]'
press "ArrowRight"
expect("a step of the Animation Duration slider reaches the controller as 6 seconds") do
  settle.call { attr(root, "#{values}-animation-duration-value").to_f == 6 }
end

click text: "Gradients"
expect("the Gradients tab shows a card per gradient, four rows each") { settle.call { count(cards) == 2 && rows.(0) == 4 && rows.(1) == 4 } }

js(<<~JS)
  (() => {
    const input = document.querySelectorAll('#{cards} input[type="color"]')[0];
    input.value = "#ff0000";
    input.dispatchEvent(new Event("input", { bubbles: true }));
  })()
JS
expect("the first stop's colour reaches the painted background: red at 0%") { settle.call { painted.call.include?("rgb(255, 0, 0) 0%") } }
expect("and the gradients value") { gradients.call[0]["stops"][0]["color"] == "#ff0000" }

focus %(#{cards} [data-cult-ui-bg-animated-gradient-option="position"] [role="slider"]), nth: 1
press "ArrowRight"
expect("a step of the second stop's Position slider puts it at 26%") do
  settle.call { gradients.call[0]["stops"][1]["position"] == 26 && painted.call.include?("26%") }
end
focus %(#{cards} [data-cult-ui-bg-animated-gradient-option="center_x"] [role="slider"])
press "ArrowRight"
expect("a step of Center X moves the first gradient's centre to 31%") do
  settle.call { gradients.call[0]["centerX"] == 31 && painted.call.include?("circle at 31% 70%") }
end

click text: "Add Stop"
expect("Add Stop gives the first gradient a black stop at 100% and a row for it") do
  settle.call { rows.(0) == 5 && gradients.call[0]["stops"].last == { "color" => "#000000", "position" => 100 } }
end
expect("the new row's controls connect: its Position thumb reads 100") do
  settle.call { attr(%(#{cards} [data-cult-ui-bg-animated-gradient-option="position"] [role="slider"]), "aria-valuenow", nth: 4) == "100" }
end
expect("and the painted first gradient holds the new stop") { settle.call { painted.call.include?("rgb(0, 0, 0) 100%") } }
# Off screen, the motion holds even with motion on; brought up, it runs.
js("void window.scrollTo(0, document.documentElement.scrollHeight)")
held = painted.call
js("document.documentElement.dataset.motion = 'full'")
wait 0.4
expect("off screen, the motion holds even with motion on") do
  js(%(document.querySelector(#{root.to_json}).getBoundingClientRect().bottom < 0)) && painted.call == held
end
js(%(void document.querySelector(#{root.to_json}).scrollIntoView({ block: "center" })))
expect("motion on, a gradient of another shape is taken at once: the second shows whole") do
  settle.call { painted.call.include?("circle at 70% 30%") }
end
js("delete document.documentElement.dataset.motion")

click %(#{cards} [command="--remove-stop"]), nth: 4
expect("the new stop's remove button takes it away again") { settle.call { rows.(0) == 4 && gradients.call[0]["stops"].size == 4 } }
expect("and focus moves to the row above's remove button") { settle.call { active.include?("Remove stop") } }

click text: "Add Gradient"
expect("Add Gradient adds a card and the original's black-to-white gradient round the middle") do
  settle.call do
    list = gradients.call
    count(cards) == 3 && list.size == 3 && list.last["centerX"] == 50 && list.last["stops"].map { _1["color"] } == %w[#000000 #FFFFFF]
  end
end
expect("the new card is Gradient 3") { settle.call { text(titles, nth: 2) == "Gradient 3" } }
expect("its ids are its own: Center X names its slider") do
  js(<<~JS)
    (() => {
      const card = document.querySelectorAll(#{cards.to_json})[2];
      const thumb = card.querySelector('[data-cult-ui-bg-animated-gradient-option="center_x"] [role="slider"]');
      const label = document.getElementById(thumb.getAttribute("aria-labelledby"));
      return Boolean(label) && card.contains(label) && label.textContent.trim() === "Center X" &&
        document.querySelectorAll("#" + CSS.escape(label.id)).length === 1;
    })()
  JS
end

click %(#{cards} [command="--remove-gradient"]), nth: 1
expect("Remove Gradient takes the second away: the first and the new one are left") do
  settle.call { count(cards) == 2 && gradients.call.size == 2 && gradients.call[1]["centerX"] == 50 }
end
expect("the cards are numbered again: Gradient 1, Gradient 2") { settle.call { text(titles, nth: 0) == "Gradient 1" && text(titles, nth: 1) == "Gradient 2" } }
expect("and focus moves to the next card's Remove Gradient") { settle.call { active.include?("Remove Gradient") } }

js(<<~JS)
  (() => {
    window.gradientCopied = null;
    document.addEventListener("community--cult-ui-bg-animated-gradient:copy", (event) => { window.gradientCopied = event.detail.text; });
  })()
JS
click text: "Copy Config"
expect("Copy Config reads Copied!") { settle.call { visible?(text: "Copied!") && !visible?(text: "Copy Config") } }
expect("and raises the toast") { settle.call { visible?(text: "Configuration Copied") } }
expect("and copies the helper call with the current values") do
  settle.call do
    js("window.gradientCopied").to_s.match?(
      /cult_ui_bg_animated_gradient\(\s*animation_duration: 6,.*center_x: 31, center_y: 70.*color: "#ff0000", position: 0.*position: 26.*center_x: 50, center_y: 50.*color: "#FFFFFF", position: 100.*class: "h-screen w-screen"/m
    )
  end
end
note "copied", js("window.gradientCopied")
expect("two seconds later it reads Copy Config again") { settle.call(5) { visible?(text: "Copy Config") && !visible?(text: "Copied!") } }

js(<<~JS)
  (() => {
    const root = document.querySelector(#{root.to_json});
    const list = JSON.parse(root.getAttribute("#{values}-gradients-value"));
    list[0].stops[0].color = "var(--destructive)";
    root.setAttribute("#{values}-gradients-value", JSON.stringify(list));
  })()
JS
expect("a theme token as a stop's colour paints in it: var(--destructive) is red") do
  settle.call do
    found = painted.call.to_s.match(/rgb\((\d+), (\d+), (\d+)\) 0%/)
    found && found[1].to_i > 150 && found[1].to_i > found[3].to_i * 2
  end
end

js(<<~JS)
  (() => {
    const layer = document.querySelector(#{layer.to_json});
    layer.removeAttribute("style");
    layer.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset layer is painted again") { settle.call { written.call.to_s.start_with?("radial-gradient") } }
