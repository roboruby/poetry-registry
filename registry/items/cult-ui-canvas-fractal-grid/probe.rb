# frozen_string_literal: true

# The grid draws the original demo's light blue dots on its canvas, with
# the gradient layer off as in the original; a step of the Dot Size slider
# reaches the dots and draws them larger; a step of the Gradient Animation
# Duration slider reaches the gradients; in the Gradients tab, Add Gradient
# adds a card and a gradient and Remove Gradient takes them away; turned
# on, the gradient layer shows, painted, under the dots; and Copy Config
# copies this helper's call with the changed values, reads Copied! and
# raises the toast. The machine may be loaded: every state is waited for
# with a deadline.
grid = "#canvas-fractal-grid"
dots = "#canvas-fractal-grid-dots"
gradient = "#canvas-fractal-grid-gradient"
layer = '[data-slot="cult-ui-canvas-fractal-grid-gradient"]'
cards = '[data-cult-ui-bg-animated-gradient-gradient="canvas-fractal-grid-gradient"]'
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# The canvas's pixels in a region of its box (CSS pixels from its top
# left): the summed alpha, the count of painted pixels and the most opaque
# pixel's colour.
reader = <<~JS
  ((x, y, width, height) => {
    const canvas = document.querySelector("#{dots} canvas");
    const scale = canvas.width / canvas.clientWidth;
    const data = canvas.getContext("2d").getImageData(Math.round(x * scale), Math.round(y * scale),
                                                      Math.round(width * scale), Math.round(height * scale)).data;
    let alpha = 0, painted = 0, best = [0, 0, 0, 0];
    for (let i = 0; i < data.length; i += 4) {
      alpha += data[i + 3];
      if (data[i + 3] > 0) painted++;
      if (data[i + 3] > best[3]) best = [data[i], data[i + 1], data[i + 2], data[i + 3]];
    }
    return { alpha, painted, best, width: canvas.width, box: canvas.clientWidth };
  })
JS
region = ->(x, y, width, height) { js("#{reader}(#{x}, #{y}, #{width}, #{height})") }
corner = lambda do
  width = js(%(document.querySelector("#{grid}").getBoundingClientRect().width))
  region.call(width - 130, 10, 120, 120)
end
values = ->(selector, name) { attr(selector, name) }

expect("the dots fill the grid's whole box") do
  js(%(((a, b) => a.width === b.width && a.height === b.height)(document.querySelector("#{grid}").getBoundingClientRect(), document.querySelector("#{dots}").getBoundingClientRect())))
end
expect("the canvas is sized to its box") { settle.call { region.call(0, 0, 1, 1)["width"] == region.call(0, 0, 1, 1)["box"] } }
expect("the canvas draws the dots") { settle.call { corner.call["painted"] > 300 } }
drawn = corner.call
note "the top-right corner", drawn
expect("its dots are the demo's light blue, rgba(100, 200, 255, 0.2) at an opacity of 0.8") do
  red, green, blue, alpha = drawn["best"]
  blue > 230 && red.between?(80, 120) && green.between?(180, 220) && alpha.between?(30, 50)
end
expect("the gradient layer is off, as in the original") { !visible?(layer) }

click text: "Dots"
focus '[data-cult-ui-bg-animated-fractal-dot-grid-option="dot_size"] [role="slider"]'
press "ArrowRight"
expect("a step of the Dot Size slider reaches the dots as 6") do
  settle.call { values.call(dots, "data-community--cult-ui-bg-animated-fractal-dot-grid-dot-size-value").to_f == 6 }
end
expect("and the dots are drawn larger") { settle.call { corner.call["alpha"] > drawn["alpha"] * 1.1 } }

click text: "Effects"
focus '[data-cult-ui-bg-animated-gradient-option="animation_duration"] [role="slider"]'
press "ArrowRight"
expect("a step of the Gradient Animation Duration slider reaches the gradients as 6") do
  settle.call { values.call(gradient, "data-community--cult-ui-bg-animated-gradient-animation-duration-value").to_f == 6 }
end

click text: "Gradients"
expect("the Gradients tab shows a card for each of the demo's two gradients") { settle.call { count(cards) == 2 } }
listed = -> { JSON.parse(values.call(gradient, "data-community--cult-ui-bg-animated-gradient-gradients-value")).size }
click text: "Add Gradient"
expect("Add Gradient adds a third card, titled Gradient 3") do
  settle.call { count(cards) == 3 && text("#{cards}:nth-of-type(3) [data-slot=\"card-title\"]").to_s.include?("Gradient 3") }
end
expect("and a third gradient") { settle.call { listed.call == 3 } }
click text: "Remove Gradient", nth: 2
expect("Remove Gradient on the third card takes the card away") { settle.call { count(cards) == 2 } }
expect("and its gradient") { settle.call { listed.call == 2 } }

js(%(document.querySelector("#{grid}").setAttribute("data-community--cult-ui-canvas-fractal-grid-enable-gradient-value", "true")))
expect("turned on, the gradient layer shows") { settle.call { visible?(layer) } }
expect("painted with the demo's first gradient") do
  settle.call do
    js(%(getComputedStyle(document.querySelector('#{gradient} [data-slot="cult-ui-bg-animated-gradient-layer"]')).backgroundImage)).to_s.include?("circle at 30% 70%")
  end
end
expect("with the white light over it in overlay blend") do
  js(%(getComputedStyle(document.querySelector('[data-slot="cult-ui-canvas-fractal-grid-overlay"]')).mixBlendMode)) == "overlay"
end
js(%(void document.querySelector("#{grid}").scrollIntoView({ block: "center" })))
wait 0.3
shot "with-gradient"

js(<<~JS)
  (() => {
    window.fractalGridCopied = null;
    document.addEventListener("community--cult-ui-canvas-fractal-grid:copy", (event) => { window.fractalGridCopied = event.detail.text; });
  })()
JS
js("void window.scrollTo(0, 0)")
click text: "Copy Config"
expect("Copy Config reads Copied!") { settle.call { visible?(text: "Copied!") && !visible?(text: "Copy Config") } }
expect("and raises the toast") { settle.call { visible?(text: "Configuration Copied") } }
expect("and copies this helper's call with the changed values") do
  settle.call do
    js("window.fractalGridCopied").to_s.match?(
      /cult_ui_canvas_fractal_grid\(.*dot_size: 6,.*performance: :high,.*enable_gradient: true,.*gradient_animation_duration: 6,.*center_x: 70, center_y: 30,/m
    )
  end
end
note "copied", js("window.fractalGridCopied")
expect("two seconds later it reads Copy Config again") { settle.call(5) { visible?(text: "Copy Config") && !visible?(text: "Copied!") } }

fade = lambda do |slot|
  js(%(getComputedStyle(document.querySelector('#{grid} [data-slot="#{slot}"]')).animationName))
end
expect("motion reduced, the background shows at once") { fade.call("cult-ui-canvas-fractal-grid-layer") == "none" }
js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the gradients and the dots fade in as one layer") do
  settle.call { fade.call("cult-ui-canvas-fractal-grid-layer") == "community-cult-ui-canvas-fractal-grid-fade-in" }
end
expect("and the dots' own fade is off inside it") { fade.call("cult-ui-bg-animated-fractal-dot-grid-layer") == "none" }
js("delete document.documentElement.dataset.motion")
