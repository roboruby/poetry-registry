# frozen_string_literal: true

# The grid draws periwinkle dots on its canvas; a step of the Dot Size
# slider draws them larger; the noise switch shows and hides the grain
# (and the Noise Opacity slider with it); the mouse over the frame moves
# the wave there; motion on runs the clock; a theme token as the dot
# colour paints in it; and Copy Config copies the helper call with the
# current values, reads Copied! for two seconds and raises the toast.
# The machine may be loaded: every state is waited for with a deadline.
grid = "#fractal-dot-grid"
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# The canvas's pixels in a region of its box (CSS pixels from its top
# left): the summed alpha, the count of painted pixels, the most opaque
# pixel's colour, and a fingerprint to tell two drawings apart.
reader = <<~JS
  ((x, y, width, height) => {
    const canvas = document.querySelector("#{grid} canvas");
    const scale = canvas.width / canvas.clientWidth;
    const context = canvas.getContext("2d");
    const data = context.getImageData(Math.round(x * scale), Math.round(y * scale),
                                      Math.round(width * scale), Math.round(height * scale)).data;
    let alpha = 0, painted = 0, best = [0, 0, 0, 0], print = 0;
    for (let i = 0; i < data.length; i += 4) {
      alpha += data[i + 3];
      if (data[i + 3] > 0) painted++;
      if (data[i + 3] > best[3]) best = [data[i], data[i + 1], data[i + 2], data[i + 3]];
      print = (print * 31 + data[i + 3] + data[i]) % 1000000007;
    }
    return { alpha, painted, best, print, width: canvas.width, box: canvas.clientWidth };
  })
JS
region = ->(x, y, width, height) { js("#{reader}(#{x}, #{y}, #{width}, #{height})") }
box = -> { js(%(((box) => [box.width, box.height])(document.querySelector("#{grid}").getBoundingClientRect()))) }
corner = lambda do
  width, = box.call
  region.call(width - 130, 10, 120, 120)
end

expect("the canvas is sized to its box") { settle.call { region.call(0, 0, 1, 1)["width"] == region.call(0, 0, 1, 1)["box"] } }
expect("the canvas draws the grid") { settle.call { corner.call["painted"] > 500 } }
drawn = corner.call
note "the top-right corner", drawn
expect("its dots are the original's periwinkle at 0.7") do
  red, green, blue, alpha = drawn["best"]
  blue > 230 && red.between?(80, 120) && green.between?(80, 120) && alpha.between?(160, 190)
end

click text: "Dots"
focus '[data-cult-ui-bg-animated-fractal-dot-grid-option="dot_size"] [role="slider"]'
press "ArrowRight"
expect("a step of the Dot Size slider reaches the grid as 6") do
  settle.call { attr(grid, "data-community--cult-ui-bg-animated-fractal-dot-grid-dot-size-value").to_f == 6 }
end
expect("and the dots are drawn larger") { settle.call { corner.call["alpha"] > drawn["alpha"] * 1.1 } }
note "the corner at 6", corner.call.slice("alpha", "painted")

click text: "Effects"
noise = '[data-slot="cult-ui-bg-animated-fractal-dot-grid-noise"]'
expect("the grain is off, as the demo starts") { !visible?(noise) && !visible?(text: "Noise Opacity") }
click "#fractal-noise"
expect("Enable Noise shows the grain") { settle.call { visible?(noise) } }
expect("and the Noise Opacity slider") { settle.call { visible?(text: "Noise Opacity") } }
click "#fractal-noise"
expect("and turned off again hides both") { settle.call { !visible?(noise) && !visible?(text: "Noise Opacity") } }

width, height = box.call
before = region.call(width / 2 - 80, height / 2 - 80, 160, 160)["print"]
hover grid
expect("the mouse over the frame moves the wave there and the dots near it change") do
  settle.call { region.call(width / 2 - 80, height / 2 - 80, 160, 160)["print"] != before }
end
expect("the glow follows the mouse to the middle") do
  settle.call { js(%(document.querySelector("#{grid}").style.getPropertyValue("--community-cult-ui-bg-animated-fractal-dot-grid-x"))).to_f.between?(45, 55) }
end

still = region.call(width / 2 - 80, height / 2 - 80, 160, 160)["print"]
wait 0.3
expect("motion reduced, the frame holds still") { region.call(width / 2 - 80, height / 2 - 80, 160, 160)["print"] == still }
js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the wave runs on its own") do
  settle.call { region.call(width / 2 - 80, height / 2 - 80, 160, 160)["print"] != still }
end
js("delete document.documentElement.dataset.motion")

js(%(document.querySelector("#{grid}").setAttribute("data-community--cult-ui-bg-animated-fractal-dot-grid-dot-color-value", "var(--destructive)")))
expect("a theme token as the dot colour paints in it: var(--destructive) is red") do
  settle.call do
    red, _green, blue, = corner.call["best"]
    red > 150 && red > blue * 2
  end
end

full = corner.call["painted"]
click text: "Performance"
click "#fractal-performance"
click '[data-slot="select-item"][data-value="low"]'
expect("Low in the select puts the grid at every third dot at once") do
  settle.call do
    attr(grid, "data-community--cult-ui-bg-animated-fractal-dot-grid-performance-value") == "low" &&
      corner.call["painted"] < full * 0.2
  end
end

js(<<~JS)
  (() => {
    const root = document.querySelector("#{grid}");
    const canvas = root.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    root.removeAttribute("style");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is sized and drawn again, and the glow's place is put back") do
  settle.call do
    sized = region.call(0, 0, 1, 1)
    sized["width"] == sized["box"] && corner.call["painted"] > 100 && attr(grid, "style").to_s.include?("grid-x:")
  end
end

js(<<~JS)
  (() => {
    window.fractalCopied = null;
    document.addEventListener("community--cult-ui-bg-animated-fractal-dot-grid:copy", (event) => { window.fractalCopied = event.detail.text; });
  })()
JS
click text: "Copy Config"
expect("Copy Config reads Copied!") { settle.call { visible?(text: "Copied!") && !visible?(text: "Copy Config") } }
expect("and raises the toast") { settle.call { visible?(text: "Configuration Copied") } }
expect("and copies the helper call with the current values") do
  settle.call { js("window.fractalCopied").to_s.match?(/cult_ui_bg_animated_fractal_dot_grid\(.*dot_size: 6,.*dot_color: "var\(--destructive\)".*performance: :low/m) }
end
note "copied", js("window.fractalCopied")
expect("two seconds later it reads Copy Config again") { settle.call(5) { visible?(text: "Copy Config") && !visible?(text: "Copied!") } }
