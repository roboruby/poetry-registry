# frozen_string_literal: true

# The frame draws: its canvas holds the controller's WebGL2 context with a
# program in use, sized at the screen's pixel ratio, and drawing it once
# more (the controller's own uniforms) paints the triangle's middle opaque
# and grey-green, the original's still picture, and leaves the corner
# transparent over the black. Solid Circle in the select draws a disc
# where the triangle was not. The pointer over the frame moves the lens
# there; with Enable Hover off the strength is 0, the lens stays until the
# pointer is pressed, and the line says so; Invert Mouse flips the lens.
# A colour from the first picker reaches u_color1 in linear light. Motion
# is reduced here, so the clock holds at the still frame and the fade-in
# is off; data-motion="full" runs the clock. The dark scheme reaches the
# shader, a morph's reset canvas is sized and drawn again, and the Width
# and Height sliders resize the frame and its readouts. The machine may be
# loaded: every state is waited for with a deadline.
lens = "#lens-blur"
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# Draws the controller's program once more and reads pixels in the same
# task. A point is [x, y] in the shader's units (the height is 1, x from
# the middle, y from the bottom); :corner is the top-left pixel.
reader = <<~JS
  ((points) => {
    const canvas = document.querySelector("#{lens} canvas");
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { program: false };
    gl.clear(gl.COLOR_BUFFER_BIT);
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const result = { program: true, width, height, box: canvas.clientWidth,
                     ratio: Math.min(window.devicePixelRatio || 1, 2) };
    for (const [name, point] of Object.entries(points)) {
      const [x, y] = point === "corner" ? [1, height - 2]
        : [Math.floor(width / 2 + point[0] * height), Math.floor(point[1] * height)];
      const pixel = new Uint8Array(4);
      gl.readPixels(x, y, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, pixel);
      result[name] = Array.from(pixel);
    }
    return result;
  })
JS
read = ->(points = {}) { js("#{reader}(#{points.to_json})") }
uniform_reader = <<~JS
  ((name) => {
    const gl = document.querySelector("#{lens} canvas").getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return null;
    const value = gl.getUniform(program, gl.getUniformLocation(program, name));
    return value !== null && typeof value === "object" ? Array.from(value) : value;
  })
JS
uniform = ->(name) { js("#{uniform_reader}(#{name.to_json})") }
label = '[data-slot="cult-ui-shader-lens-blur-label"]'
box = -> { js(%(((rect) => [rect.left, rect.top, rect.width, rect.height])(document.querySelector("#{lens}").getBoundingClientRect()))) }
pointer = lambda do |type, x, y|
  js(%(document.querySelector("#{lens}").dispatchEvent(new PointerEvent("#{type}", { bubbles: true, clientX: #{x}, clientY: #{y} }))))
end
points = { middle: [ 0, 0.45 ], beside: [ 0.25, 0.5 ], corner: "corner" }

expect("the canvas holds the shader's program") { settle.call { read.call["program"] } }
drawn = read.call(points)
note "the canvas", drawn
expect("its drawing buffer is the frame at the screen's pixel ratio") do
  drawn["width"] == (drawn["box"] * drawn["ratio"]).floor && drawn["height"] == (400 * drawn["ratio"]).floor
end
expect("the triangle's middle is opaque and grey-green, the original's still picture") do
  red, green, blue, alpha = drawn["middle"]
  alpha == 255 && green > red + 15 && green > blue && red.between?(110, 150)
end
expect("the corner is transparent, so the frame's black shows") { drawn["corner"][3].zero? }
expect("beside the triangle's middle is transparent") { drawn["beside"][3].zero? }
expect("the frame's fade-in is off under reduced motion") do
  js(%(getComputedStyle(document.querySelector("#{lens}")).animationName)) == "none"
end

# Which of the trigger's four shape icons show: square, solid circle,
# hollow circle, triangle.
icons = lambda do
  js(%([...document.querySelectorAll('#lens-blur-variation svg[data-slot="icon"]')].slice(0, 4).map((icon) => icon.checkVisibility())))
end
expect("the trigger shows the triangle's icon") { icons.call == [ false, false, false, true ] }
click "#lens-blur-variation"
click text: "- Solid Circle"
expect("Solid Circle reaches the shader as variation 1") do
  settle.call { attr(lens, "data-community--cult-ui-shader-lens-blur-variation-value") == "1" }
end
expect("and draws a disc, opaque beside the middle where the triangle was not") do
  settle.call { read.call(points).then { _1["beside"][3] == 255 && _1["middle"][3] == 255 && _1["corner"][3].zero? } }
end
expect("the trigger shows the circle's words and icon") do
  settle.call { text("#lens-blur-variation").include?("- Solid Circle") && icons.call == [ false, true, false, false ] }
end

expect("the lens starts at the frame's bottom left") { uniform.call("u_mouse") == [ 0, 0 ] }
hover lens
expect("the pointer over the frame moves the lens to it, from the left and the bottom") do
  settle.call do
    _left, _top, width, height = box.call
    x, y = uniform.call("u_mouse")
    (x - (width / 2)).abs < 2 && (y - (height / 2)).abs < 2
  end
end
expect("hover on, the lens turns the colours by 0.3") { (uniform.call("u_hoverStrength") - 0.3).abs < 1e-6 }

click "#lens-blur-enable_hover"
expect("Enable Hover off sets the strength to 0") { settle.call { uniform.call("u_hoverStrength").zero? } }
expect("and the line says to interact") do
  settle.call { text(label) == "Interact with the animation using mouse or touch" }
end
left, top, = box.call
at_rest = uniform.call("u_mouse")
pointer.call("pointermove", left + 20, top + 20)
wait 0.2
expect("with hover off, a move without a press leaves the lens") { uniform.call("u_mouse") == at_rest }
pointer.call("pointerdown", left + 20, top + 20)
pointer.call("pointermove", left + 20, top + 20)
expect("a pressed pointer moves it, and the strength is 0.3 while pressed") do
  settle.call do
    x, = uniform.call("u_mouse")
    (x - 20).abs < 1 && (uniform.call("u_hoverStrength") - 0.3).abs < 1e-6
  end
end
pointer.call("pointerup", left + 20, top + 20)
expect("let go, the strength is 0 again") { settle.call { uniform.call("u_hoverStrength").zero? } }

expect("the lens starts inverted") { uniform.call("u_invertMouse") == true }
click "#lens-blur-invert_mouse"
expect("Invert Mouse off reaches the shader") { settle.call { uniform.call("u_invertMouse") == false } }
click "#lens-blur-enable_hover"
expect("hover on again, the line names normal mouse interaction") do
  settle.call { text(label) == "Normal mouse interaction using mouse or touch" }
end
click "#lens-blur-invert_mouse"
expect("and inverted again, inverted mouse interaction") do
  settle.call { text(label) == "Inverted mouse interaction using mouse or touch" }
end

click '[data-cult-ui-shader-lens-blur-option="color1"] [data-cult-ui-color-picker-trigger]'
expect("the first colour's picker opens") do
  settle.call { js(%([...document.querySelectorAll('[data-cult-ui-color-picker-preset="#FF3B30"]')].some((b) => b.checkVisibility()))) }
end
js(%([...document.querySelectorAll('[data-cult-ui-color-picker-preset="#FF3B30"]')].find((b) => b.checkVisibility()).click()))
expect("its red preset reaches u_color1 in linear light") do
  settle.call do
    red, green, blue = uniform.call("u_color1")
    red > 0.98 && green.between?(0.03, 0.06) && blue.between?(0.02, 0.04)
  end
end
note "u_color1", uniform.call("u_color1")
expect("the other colours stay the original's") do
  attr(lens, "data-community--cult-ui-shader-lens-blur-colors-value").then { JSON.parse(_1)[1..] } == %w[#A1BBE7 #F2BAE2 #68E8FA]
end
press "Escape"

# The clock runs only while the frame is on screen.
js(%(void document.querySelector("#{lens}").scrollIntoView({ block: "center" })))
wait 0.2
held = uniform.call("u_time")
note "the still frame's clock", held
expect("motion reduced, the clock holds at the original's still moment") { (held - 4.437).abs < 1e-3 }
wait 0.4
expect("and still holds") { uniform.call("u_time") == held }
js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the clock runs") { settle.call { uniform.call("u_time") > held + 0.2 } }
js("delete document.documentElement.dataset.motion")
wait 0.2
stopped = uniform.call("u_time")
wait 0.4
expect("motion reduced again, the clock stops where it was") { uniform.call("u_time") == stopped && stopped > held }

js(%(document.documentElement.classList.add("dark")))
expect("the dark scheme reaches the shader") { settle.call { uniform.call("u_isDarkMode") == true } }
expect("and the line takes the original's lighter grey for it") do
  js(%(getComputedStyle(document.querySelector('#{label}')).color)).include?("0.87")
end
js(%(document.documentElement.classList.remove("dark")))
expect("and the light scheme again") { settle.call { uniform.call("u_isDarkMode") == false } }

js(<<~JS)
  (() => {
    const canvas = document.querySelector("#{lens} canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is sized again and drawn") do
  settle.call { read.call(points).then { _1["width"] == (_1["box"] * _1["ratio"]).floor && _1["middle"][3] == 255 } }
end

focus '[data-cult-ui-shader-lens-blur-option="width"] [role="slider"]'
press "ArrowRight"
expect("a step of the Width slider makes the frame 110px wide") do
  settle.call { box.call[2] == 110 && attr(lens, "data-community--cult-ui-shader-lens-blur-width-value") == "110px" }
end
expect("and its readout says 110px") { settle.call { text('[data-cult-ui-shader-lens-blur-readout="width"]') == "110px" } }
expect("and the canvas follows it") { settle.call { read.call.then { _1["width"] == (110 * _1["ratio"]).floor } } }
focus '[data-cult-ui-shader-lens-blur-option="height"] [role="slider"]'
press "ArrowLeft"
expect("a step down of the Height slider makes it 390px tall, and its readout says so") do
  settle.call { box.call[3] == 390 && text('[data-cult-ui-shader-lens-blur-readout="height"]') == "390px" }
end
