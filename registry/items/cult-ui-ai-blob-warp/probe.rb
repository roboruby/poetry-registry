# frozen_string_literal: true

# Both avatars draw: each canvas holds the controller's WebGL2 context with
# its program in use, sized at twice its CSS box, and drawing that program
# once more (the controller's own uniforms and clock) paints opaque colour,
# cool in Default and warm in Warm. Motion is reduced here, so the clock
# holds at the still frame; data-motion="full" on <html> starts it, a
# speed of 0 holds it, a speed of 3.45 runs it 3.45 times as fast as Warm's,
# a morph's reset canvas is sized and drawn again, and a theme token
# given as a colour resolves where the avatar sits.
reader = <<~JS
  ((selector) => {
    const canvas = document.querySelector(selector + " canvas");
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { program: false };
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const pixels = new Uint8Array(width * height * 4);
    gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
    let opaque = 0, colourful = 0, red = 0, blue = 0;
    for (let i = 0; i < pixels.length; i += 4) {
      const [r, g, b, a] = pixels.subarray(i, i + 4);
      if (a === 255) opaque++;
      if (Math.max(r, g, b) - Math.min(r, g, b) > 60) colourful++;
      red += r;
      blue += b;
    }
    const count = width * height;
    return { program: true, width, box: canvas.clientWidth, opaque: opaque / count, colourful: colourful / count,
             red: red / count, blue: blue / count,
             time: gl.getUniform(program, gl.getUniformLocation(program, "u_time")) };
  })
JS
read = ->(selector) { js("#{reader}(#{selector.to_json})") }
time = ->(selector) { read.call(selector)["time"] }
speed = lambda do |selector, value|
  js("document.querySelector(#{selector.to_json}).setAttribute('data-community--cult-ui-ai-blob-warp-speed-value', '#{value}')")
end

default = "#ai-blob-warp-default"
warm = "#ai-blob-warp-warm"
wait 0.5
{ "Default" => default, "Warm" => warm }.each do |name, selector|
  drawn = read.call(selector)
  note "#{name}'s canvas", drawn
  expect("#{name}'s canvas holds the shader's program") { drawn["program"] }
  expect("#{name}'s drawing buffer is twice its CSS box") { drawn["box"].positive? && drawn["width"] == drawn["box"] * 2 }
  expect("#{name} paints every pixel opaque") { drawn["opaque"] > 0.99 }
  expect("#{name} paints in colour, not grey") { drawn["colourful"] > 0.5 }
end
expect("Default's palette is cool, blue over red") { read.call(default).then { _1["blue"] > _1["red"] } }
expect("Warm's palette is warm, red over blue") { read.call(warm).then { _1["red"] > _1["blue"] } }

expect("motion reduced, the clock holds at the still frame") { time.call(default).zero? }
wait 0.4
expect("and still holds") { time.call(default).zero? }

js("document.documentElement.dataset.motion = 'full'")
wait 0.6
expect("motion on, the clock runs") { time.call(default) > 0.2 && time.call(warm) > 0.2 }

speed.call(default, 0)
wait 0.2
held = time.call(default)
wait 0.4
expect("a speed of 0 holds the clock") { time.call(default) == held }

speed.call(default, 3.45)
wait 0.2
fast, slow = time.call(default), time.call(warm)
wait 0.6
ratio = (time.call(default) - fast) / (time.call(warm) - slow)
note "speed ratio", ratio
expect("a speed of 3.45 runs the clock 3.45 times as fast as Warm's") { ratio.between?(3.3, 3.6) }

js(<<~JS)
  (() => {
    const canvas = document.querySelector("#{default} canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
wait 0.2
expect("a morph's reset canvas is sized again") { read.call(default)["width"] == read.call(default)["box"] * 2 }
expect("and drawn in colour") { read.call(default)["colourful"] > 0.5 }

js("delete document.documentElement.dataset.motion")
wait 0.2
held = time.call(warm)
wait 0.4
expect("motion reduced again, the clock stops where it was") { time.call(warm) == held && held.positive? }

js(%(document.querySelector("#{default}").setAttribute("data-community--cult-ui-ai-blob-warp-colors-value", '["var(--destructive)"]')))
wait 0.2
expect("a theme token for a colour resolves where the avatar sits: var(--destructive) paints red") do
  read.call(default).then { _1["red"] > 150 && _1["red"] > _1["blue"] * 2 }
end
expect("the default avatar carries no style attribute") { attr(default, "style").nil? }
