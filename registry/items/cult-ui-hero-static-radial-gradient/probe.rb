# frozen_string_literal: true

require "json"

# Each hero draws on the visual the breakpoint shows, and only there: from
# lg: up the desktop pill, whose canvas holds the controller's WebGL2
# context with its program in use, sized at twice its CSS box; below it
# the phone's band (script/probe --width 390). The other canvas was never
# given a context. Drawing the program once more (the controller's own
# uniforms) paints the blob in colour over the canvas's middle and leaves
# its corner clear of the blob; the visual wears data-drawn from its first
# draw. The shader reads no clock, so nothing draws after the first frame
# while nothing changes: a counter on drawArrays holds still, and a resize
# of the visual draws again. The second hero's desktop_shader: gives the
# pill its 1280 by 720 box, which the phone's band never takes. Hiding the
# pill and showing the phone's band moves the drawing across: the pill lets
# its context go and the band takes one.
reader = <<~JS
  ((selector, part) => {
    const visual = document.querySelector(selector + ' [data-slot="cult-ui-hero-static-radial-gradient-' + part + '"]');
    const canvas = visual.querySelector('[data-slot="cult-ui-hero-static-radial-gradient-canvas"]');
    const drawn = visual.hasAttribute("data-drawn");
    // A canvas the controller never sized never had a context; asking it
    // for one would make one.
    if (!canvas.hasAttribute("width")) return { mounted: false, drawn };
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { mounted: false, drawn };
    window.__probeReading = true;
    gl.clear(gl.COLOR_BUFFER_BIT);
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const pixels = new Uint8Array(width * height * 4);
    gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
    window.__probeReading = false;
    const at = (x, y) => Array.from(pixels.subarray((y * width + x) * 4, (y * width + x) * 4 + 4));
    // The middle tenth of the canvas: how much of it is in colour, and
    // whether mint shows there.
    let colourful = 0, count = 0, mint = 0;
    for (let y = Math.round(height * .45); y < Math.round(height * .55); y++) {
      for (let x = Math.round(width * .45); x < Math.round(width * .55); x++) {
        const [r, g, b, a] = at(x, y);
        if (a > 200 && Math.max(r, g, b) - Math.min(r, g, b) > 40) colourful++;
        if (a > 200 && g > r + 20 && b > r + 20) mint++;
        count++;
      }
    }
    // A corner of the canvas, far outside the blob: its mean colour (only
    // the grain's specks).
    const corner = () => {
      const sum = [0, 0, 0, 0];
      for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) at(x, y).forEach((channel, index) => { sum[index] += channel; });
      return sum.map((channel) => Math.round(channel / 256));
    };
    const uniform = (name) => gl.getUniform(program, gl.getUniformLocation(program, name));
    return { mounted: true, drawn, width, box: canvas.clientWidth, middle: colourful / count, mint: mint / count,
             corner: corner(), radius: uniform("u_radius"), falloff: uniform("u_falloff"), mixing: uniform("u_mixing"),
             grainMixer: uniform("u_grainMixer"), grainOverlay: uniform("u_grainOverlay"),
             distortionFreq: uniform("u_distortionFreq"), count: uniform("u_colorsCount"),
             back: Array.from(uniform("u_colorBack")), boxUniform: Array.from(uniform("u_box")) };
  })
JS
read = ->(selector, part) { js("#{reader}(#{selector.to_json}, #{part.to_json})") }
slot = ->(selector, part) { "#{selector} [data-slot=\"cult-ui-hero-static-radial-gradient-#{part}\"]" }
value = ->(selector, part, name) { attr(slot.call(selector, part), "data-community--cult-ui-hero-static-radial-gradient-#{name}-value") }
deadline = lambda do |seconds = 8, &check|
  stop = Time.now + seconds
  until (result = check.call) || Time.now > stop
    sleep 0.2
  end
  result
end

heroes = { "Default" => "#hero-static-radial-gradient-default", "Configured" => "#hero-static-radial-gradient-configured" }
default, configured = heroes.values
phone = !js("window.matchMedia('(min-width: 64rem)').matches")
shown, hidden = phone ? %w[mobile desktop] : %w[desktop mobile]

heroes.each do |name, hero|
  expect("#{name}: the #{shown} visual draws (data-drawn)") { deadline.call { read.call(hero, shown)["drawn"] } }
  drawn = read.call(hero, shown)
  note "#{name}'s #{shown} canvas", drawn
  expect("#{name}: its canvas holds the shader's program") { drawn["mounted"] }
  expect("#{name}: its drawing buffer is twice its CSS box") { drawn["box"].positive? && drawn["width"] == drawn["box"] * 2 }
  expect("#{name}: the blob's colour covers the canvas's middle") { drawn["middle"] > 0.5 }
  expect("#{name}: mint shows at its centre") { drawn["mint"] > 0.3 }
  expect("#{name}: the canvas's corner is clear of the blob (grain only)") { drawn["corner"][3] < 90 }
  expect("#{name}: three colours, radius 0.98, falloff 0.9, mixing 0.7, grain 1 and 0.5, freq 12") do
    drawn["count"] == 3 && (drawn["radius"] - 0.98).abs < 1e-5 && (drawn["falloff"] - 0.9).abs < 1e-5 &&
      (drawn["mixing"] - 0.7).abs < 1e-5 && drawn["grainMixer"] == 1 && drawn["grainOverlay"] == 0.5 &&
      drawn["distortionFreq"] == 12
  end
  expect("#{name}: the #{hidden} visual has no context and no drawing") { read.call(hero, hidden) == { "mounted" => false, "drawn" => false } }
end

expect("the default hero carries no style attribute on its visuals") do
  attr(slot.call(default, "desktop"), "style").nil? && attr(slot.call(default, "mobile"), "style").nil?
end
fallback = "#{slot.call(default, shown)} [data-slot=\"cult-ui-hero-static-radial-gradient-fallback\"]"
expect("the fallback hides once the shader has drawn") do
  js("getComputedStyle(document.querySelector(#{fallback.to_json})).opacity") == "0"
end
shot shown

expect("Configured: desktop_shader:'s 1280 by 720 box reaches the pill only") do
  JSON.parse(value.call(configured, "desktop", "box")) == [ 1280, 720 ] && value.call(configured, "mobile", "box").nil?
end
expect("Configured: both visuals take the original's settings") do
  %w[desktop mobile].all? do |part|
    params = JSON.parse(value.call(configured, part, "params"))
    params["radius"] == 0.98 && params["grainOverlay"] == 0.5 && params["falloff"] == 0.9
  end
end
expect("Default: the pill's box is 1280 by 720, never wider than the pill") do
  shown != "desktop" || read.call(default, "desktop").then { _1["boxUniform"] == [ _1["box"], 720 ] }
end

# No frame loop: count the draws the controllers make, not the probe's own.
js(<<~JS)
  (() => {
    window.__draws = 0;
    const draw = WebGL2RenderingContext.prototype.drawArrays;
    WebGL2RenderingContext.prototype.drawArrays = function (...args) {
      if (!window.__probeReading) window.__draws++;
      return draw.apply(this, args);
    };
  })()
JS
wait 1.0
before = js("window.__draws")
wait 1.0
expect("nothing changing, no frame is drawn (no loop)") { js("window.__draws") == before }
js("document.documentElement.dataset.motion = 'full'")
wait 0.6
expect("motion on changes nothing: still no frames") { js("window.__draws") == before }
js("delete document.documentElement.dataset.motion")

# A resize of the shown visual draws again.
visual = slot.call(default, shown)
js(%(document.querySelector(#{visual.to_json}).style.width = "90%"))
expect("a resize of the visual draws again") { deadline.call { js("window.__draws") > before } }
js(%(document.querySelector(#{visual.to_json}).style.removeProperty("width")))
expect("and the blob still colours the middle") { deadline.call { read.call(default, shown)["middle"] > 0.5 } }

# The breakpoint turned over by hand: the shown visual's column hidden,
# the other shown.
column = shown == "desktop" ? '[data-slot="cult-ui-hero-static-radial-gradient-visual"]' : '[data-slot="cult-ui-hero-static-radial-gradient-mobile"]'
other = hidden == "desktop" ? '[data-slot="cult-ui-hero-static-radial-gradient-visual"]' : '[data-slot="cult-ui-hero-static-radial-gradient-mobile"]'
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.display = "none";
  hero.querySelector(#{other.to_json}).style.display = "block"; })()))
expect("hidden, the #{shown} visual lets its context go") { deadline.call { read.call(default, shown) == { "mounted" => false, "drawn" => false } } }
expect("shown, the #{hidden} visual takes one and draws") { deadline.call { read.call(default, hidden)["drawn"] } }
expect("and its blob colours its middle") { read.call(default, hidden)["middle"] > 0.3 }
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.removeProperty("display");
  hero.querySelector(#{other.to_json}).style.removeProperty("display"); })()))
expect("put back, the #{shown} visual draws again") { deadline.call { read.call(default, shown)["drawn"] } }
expect("and the #{hidden} visual has let its context go") { deadline.call { read.call(default, hidden) == { "mounted" => false, "drawn" => false } } }

js(<<~JS)
  (() => {
    const visual = document.querySelector('#{default} [data-slot="cult-ui-hero-static-radial-gradient-#{shown}"]');
    const canvas = visual.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    visual.removeAttribute("data-drawn");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is sized and drawn again, data-drawn back") do
  deadline.call { read.call(default, shown).then { _1["drawn"] && _1["width"] == _1["box"] * 2 && _1["middle"] > 0.3 } }
end
