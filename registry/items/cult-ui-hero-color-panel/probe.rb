# frozen_string_literal: true

require "json"

# Each hero draws on the visual the breakpoint shows, and only there: from
# lg: up the desktop pill, whose canvas holds the controller's WebGL2
# context with its program in use, sized at twice its CSS box; below it
# the phone's band (script/probe --width 390). The other canvas was never
# given a context. Drawing the program once more (the controller's own
# uniforms and clock) paints panels in colour over the canvas's middle and
# leaves its corner clear; the visual wears data-drawn from its first
# frame. Motion is reduced here, so the clock holds at the still frame;
# data-motion="full" on <html> starts it at speed 4. The second hero's
# desktop_shader: gives the pill its 1280 by 720 box, which the phone's
# band never takes. Hiding the pill and showing the phone's band moves the
# drawing across: the pill lets its context go and the band takes one.
reader = <<~JS
  ((selector, part) => {
    const visual = document.querySelector(selector + ' [data-slot="cult-ui-hero-color-panel-' + part + '"]');
    const canvas = visual.querySelector('[data-slot="cult-ui-hero-color-panel-canvas"]');
    const drawn = visual.hasAttribute("data-drawn");
    // A canvas the controller never sized never had a context; asking it
    // for one would make one.
    if (!canvas.hasAttribute("width")) return { mounted: false, drawn };
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { mounted: false, drawn };
    gl.clear(gl.COLOR_BUFFER_BIT);
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const pixels = new Uint8Array(width * height * 4);
    gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
    const at = (x, y) => Array.from(pixels.subarray((y * width + x) * 4, (y * width + x) * 4 + 4));
    // The middle tenth of the canvas: how much of it is in colour, and
    // how many of the palette's hues show there.
    let colourful = 0, count = 0;
    const hues = new Set();
    for (let y = Math.round(height * .45); y < Math.round(height * .55); y++) {
      for (let x = Math.round(width * .45); x < Math.round(width * .55); x++) {
        const [r, g, b] = at(x, y);
        if (Math.max(r, g, b) - Math.min(r, g, b) > 40) {
          colourful++;
          hues.add(r > g && b > g ? "pink or violet" : g > r && g > b && r < 160 ? "mint" : g > b && r > b ? "lime" : "other");
        }
        count++;
      }
    }
    // A corner of the canvas, far outside the panels: its mean colour.
    const corner = () => {
      const sum = [0, 0, 0, 0];
      for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) at(x, y).forEach((channel, index) => { sum[index] += channel; });
      return sum.map((channel) => Math.round(channel / 256));
    };
    const uniform = (name) => gl.getUniform(program, gl.getUniformLocation(program, name));
    return { mounted: true, drawn, width, box: canvas.clientWidth, middle: colourful / count, hues: [...hues].sort(),
             corner: corner(), time: uniform("u_time"), density: uniform("u_density"), scale: uniform("u_scale"),
             rotation: uniform("u_rotation"), edges: uniform("u_edges"), count: uniform("u_colorsCount"),
             back: Array.from(uniform("u_colorBack")), boxUniform: Array.from(uniform("u_box")),
             now: performance.now(), below: visual.getBoundingClientRect().top > window.innerHeight };
  })
JS
read = ->(selector, part) { js("#{reader}(#{selector.to_json}, #{part.to_json})") }
slot = ->(selector, part) { "#{selector} [data-slot=\"cult-ui-hero-color-panel-#{part}\"]" }
value = ->(selector, part, name) { attr(slot.call(selector, part), "data-community--cult-ui-hero-color-panel-#{name}-value") }
deadline = lambda do |seconds = 8, &check|
  stop = Time.now + seconds
  until (result = check.call) || Time.now > stop
    sleep 0.2
  end
  result
end

heroes = { "Default" => "#hero-color-panel-default", "Configured" => "#hero-color-panel-configured" }
default, configured = heroes.values
phone = !js("window.matchMedia('(min-width: 64rem)').matches")
shown, hidden = phone ? %w[mobile desktop] : %w[desktop mobile]

heroes.each do |name, hero|
  expect("#{name}: the #{shown} visual draws (data-drawn)") { deadline.call { read.call(hero, shown)["drawn"] } }
  drawn = read.call(hero, shown)
  note "#{name}'s #{shown} canvas", drawn
  expect("#{name}: its canvas holds the shader's program") { drawn["mounted"] }
  expect("#{name}: its drawing buffer is twice its CSS box") { drawn["box"].positive? && drawn["width"] == drawn["box"] * 2 }
  expect("#{name}: panels in colour cover the canvas's middle") { drawn["middle"] > 0.5 }
  expect("#{name}: more than one of the palette's hues shows there") { drawn["hues"].size > 1 }
  expect("#{name}: the canvas's corner is clear") { drawn["corner"].all? { _1 < 8 } }
  expect("#{name}: four colours, edges on, density 5.03, scale 0.96, rotated 180 degrees") do
    drawn["count"] == 4 && drawn["edges"] == true && (drawn["density"] - 5.03).abs < 1e-5 &&
      (drawn["scale"] - 0.96).abs < 1e-6 && drawn["rotation"] == 180
  end
  expect("#{name}: the #{hidden} visual has no context and no drawing") { read.call(hero, hidden) == { "mounted" => false, "drawn" => false } }
end

expect("the default hero carries no style attribute on its visuals") do
  attr(slot.call(default, "desktop"), "style").nil? && attr(slot.call(default, "mobile"), "style").nil?
end
fallback = "#{slot.call(default, shown)} [data-slot=\"cult-ui-hero-color-panel-fallback\"]"
expect("the fallback hides once the shader has drawn") do
  js("getComputedStyle(document.querySelector(#{fallback.to_json})).opacity") == "0"
end
shot shown

expect("Configured: desktop_shader:'s 1280 by 720 box reaches the pill only") do
  JSON.parse(value.call(configured, "desktop", "box")) == [ 1280, 720 ] && value.call(configured, "mobile", "box").nil?
end
expect("Configured: both visuals take the original's settings, speed 4") do
  %w[desktop mobile].all? do |part|
    params = JSON.parse(value.call(configured, part, "params"))
    params["density"] == 5.03 && params["edges"] == true && params["rotation"] == 180 &&
      value.call(configured, part, "speed").to_f == 4
  end
end
expect("Default: the pill's box is 1280 by 720, never wider than the pill") do
  shown != "desktop" || read.call(default, "desktop").then { _1["boxUniform"] == [ _1["box"], 720 ] }
end

expect("motion reduced, the clock holds at the still frame") { read.call(default, shown)["time"].zero? }
wait 0.5
expect("and still holds") { read.call(default, shown)["time"].zero? }

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the clock runs") { deadline.call { read.call(default, shown)["time"] > 1 } }
# A clock's rate against the page's own, over most of a second.
rate = lambda do |hero|
  before = read.call(hero, shown)
  wait 0.8
  after = read.call(hero, shown)
  (after["time"] - before["time"]) / ((after["now"] - before["now"]) / 1000)
end
note "Default's clock rate", (default_rate = rate.call(default))
expect("Default's clock runs at its speed, 4") { (default_rate - 4).abs < 0.4 }
if read.call(configured, shown)["below"]
  expect("Configured, below the window, holds its clock") { read.call(configured, shown)["time"].zero? }
end
js(%(void document.querySelector(#{configured.to_json}).scrollIntoView({ block: "center" })))
expect("scrolled to, Configured's clock runs") { deadline.call { read.call(configured, shown)["time"] > 1 } }
note "Configured's clock rate", (configured_rate = rate.call(configured))
expect("at its speed, 4") { (configured_rate - 4).abs < 0.4 }
expect("and its panels still colour the middle as they move") { read.call(configured, shown)["middle"] > 0.2 }
js("void window.scrollTo(0, 0)")
js("delete document.documentElement.dataset.motion")
held = deadline.call { read.call(default, shown)["time"].then { |time| sleep 0.3; time == read.call(default, shown)["time"] && time } }
expect("motion reduced again, the clock stops where it was") { held && held.positive? }

# The breakpoint turned over by hand: the shown visual's column hidden,
# the other shown.
column = shown == "desktop" ? '[data-slot="cult-ui-hero-color-panel-visual"]' : '[data-slot="cult-ui-hero-color-panel-mobile"]'
other = hidden == "desktop" ? '[data-slot="cult-ui-hero-color-panel-visual"]' : '[data-slot="cult-ui-hero-color-panel-mobile"]'
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.display = "none";
  hero.querySelector(#{other.to_json}).style.display = "block"; })()))
expect("hidden, the #{shown} visual lets its context go") { deadline.call { read.call(default, shown) == { "mounted" => false, "drawn" => false } } }
expect("shown, the #{hidden} visual takes one and draws") { deadline.call { read.call(default, hidden)["drawn"] } }
expect("and its panels colour its middle") { read.call(default, hidden)["middle"] > 0.2 }
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.removeProperty("display");
  hero.querySelector(#{other.to_json}).style.removeProperty("display"); })()))
expect("put back, the #{shown} visual draws again") { deadline.call { read.call(default, shown)["drawn"] } }
expect("and the #{hidden} visual has let its context go") { deadline.call { read.call(default, hidden) == { "mounted" => false, "drawn" => false } } }

js(<<~JS)
  (() => {
    const visual = document.querySelector('#{default} [data-slot="cult-ui-hero-color-panel-#{shown}"]');
    const canvas = visual.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    visual.removeAttribute("data-drawn");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is sized and drawn again, data-drawn back") do
  deadline.call { read.call(default, shown).then { _1["drawn"] && _1["width"] == _1["box"] * 2 && _1["middle"] > 0.2 } }
end
