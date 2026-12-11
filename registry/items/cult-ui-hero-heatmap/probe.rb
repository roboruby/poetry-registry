# frozen_string_literal: true

require "json"

# Each hero draws on the visual the breakpoint shows, and only there: from
# lg: up the desktop pill, whose canvas holds the controller's WebGL2
# context with its program in use, sized at twice its CSS box; below it
# the phone's visual (script/probe --width 390). The other canvas was never
# given a context. Drawing the program once more (the controller's own
# uniforms, texture and clock) paints the back colour at the box's corner
# and colour at the image's middle; the visual wears data-drawn once the
# prepared image is in. Motion is reduced here, so the clock holds at the
# still frame; data-motion="full" on <html> starts it, each hero at its
# own speed. The second hero's settings, given at the root, reach both of
# its visuals; the third's desktop_shader: reaches only its pill. Hiding
# the pill and showing the phone's visual moves the drawing across: the
# pill lets its context go and the phone's visual takes one.
reader = <<~JS
  ((selector, part) => {
    const visual = document.querySelector(selector + ' [data-slot="cult-ui-hero-heatmap-' + part + '"]');
    const canvas = visual.querySelector('[data-slot="cult-ui-hero-heatmap-canvas"]');
    const drawn = visual.hasAttribute("data-drawn");
    // A canvas the controller never sized never had a context; asking it
    // for one would make one.
    if (!canvas.hasAttribute("width")) return { mounted: false, drawn };
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { mounted: false, drawn };
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const pixels = new Uint8Array(width * height * 4);
    gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
    const at = (x, y) => Array.from(pixels.subarray((y * width + x) * 4, (y * width + x) * 4 + 4));
    // The middle tenth of the canvas: how much of it is in colour.
    let colourful = 0, count = 0;
    for (let y = Math.round(height * .45); y < Math.round(height * .55); y++) {
      for (let x = Math.round(width * .45); x < Math.round(width * .55); x++) {
        const [r, g, b] = at(x, y);
        if (Math.max(r, g, b) - Math.min(r, g, b) > 60) colourful++;
        count++;
      }
    }
    // A corner of the canvas, far outside the image: its mean colour.
    const corner = () => {
      const sum = [0, 0, 0, 0];
      for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) at(x, y).forEach((channel, index) => { sum[index] += channel; });
      return sum.map((channel) => Math.round(channel / 256));
    };
    const uniform = (name) => gl.getUniform(program, gl.getUniformLocation(program, name));
    return { mounted: true, drawn, width, box: canvas.clientWidth, middle: colourful / count,
             centre: at(width >> 1, height >> 1), corner: corner(),
             texture: gl.getParameter(gl.TEXTURE_BINDING_2D) !== null,
             time: uniform("u_time"), angle: uniform("u_angle"), contour: uniform("u_contour"),
             noise: uniform("u_noise"), scale: uniform("u_scale"), innerGlow: uniform("u_innerGlow"),
             back: Array.from(uniform("u_colorBack")), boxUniform: Array.from(uniform("u_box")),
             now: performance.now(), below: visual.getBoundingClientRect().top > window.innerHeight };
  })
JS
read = ->(selector, part) { js("#{reader}(#{selector.to_json}, #{part.to_json})") }
value = ->(selector, part, name) { attr("#{selector} [data-slot=\"cult-ui-hero-heatmap-#{part}\"]", "data-community--cult-ui-hero-heatmap-#{name}-value") }
deadline = lambda do |seconds = 8, &check|
  stop = Time.now + seconds
  until (result = check.call) || Time.now > stop
    sleep 0.2
  end
  result
end

heroes = { "Default" => "#hero-heatmap-default", "Root-level" => "#hero-heatmap-root",
           "Configured" => "#hero-heatmap-configured" }
default, root, configured = heroes.values
phone = !js("window.matchMedia('(min-width: 64rem)').matches")
shown, hidden = phone ? %w[mobile desktop] : %w[desktop mobile]

heroes.each do |name, hero|
  expect("#{name}: the #{shown} visual draws the prepared image (data-drawn)") { deadline.call { read.call(hero, shown)["drawn"] } }
  drawn = read.call(hero, shown)
  note "#{name}'s #{shown} canvas", drawn
  expect("#{name}: its canvas holds the shader's program and the image's texture") { drawn["mounted"] && drawn["texture"] }
  expect("#{name}: its drawing buffer is twice its CSS box") { drawn["box"].positive? && drawn["width"] == drawn["box"] * 2 }
  expect("#{name}: the image's middle glows in colour") { drawn["middle"] > 0.3 }
  # The corner, far outside the image, is the visual's back colour: the
  # pill's black, the phone's clear, or whatever color_back: gave.
  expect("#{name}: the box's corner is its back colour, #{drawn["back"][3].zero? ? "clear" : "opaque"}") do
    drawn["corner"].zip(drawn["back"].map { _1 * 255 }).all? { |got, want| (got - want).abs < 16 }
  end
  expect("#{name}: the #{hidden} visual has no context and no drawing") { read.call(hero, hidden) == { "mounted" => false, "drawn" => false } }
end

expect("the default hero carries no style attribute on its visuals") do
  attr("#{default} [data-slot=\"cult-ui-hero-heatmap-desktop\"]", "style").nil? &&
    attr("#{default} [data-slot=\"cult-ui-hero-heatmap-mobile\"]", "style").nil?
end
shot shown

settings = read.call(root, shown)
expect("Root-level: angle: 45 at the root reaches u_angle") { settings["angle"] == 45 }
expect("Root-level: contour: 0.6, noise: 0.1 and scale: 0.8 reach their uniforms") do
  (settings["contour"] - 0.6).abs < 1e-6 && (settings["noise"] - 0.1).abs < 1e-6 && (settings["scale"] - 0.8).abs < 1e-6
end
expect("Root-level: color_back: #0a0a0a reaches u_colorBack") { settings["back"].first(3).all? { (_1 - 10 / 255.0).abs < 0.002 } }
expect("Root-level: the root's settings reach the other visual too") do
  JSON.parse(value.call(root, hidden, "params"))["angle"] == 45 && value.call(root, hidden, "speed").to_f == 1.2
end
expect("Configured: desktop_shader: scale 0.8 and speed 0.7 reach the pill only") do
  JSON.parse(value.call(configured, "desktop", "params"))["scale"] == 0.8 && value.call(configured, "desktop", "speed").to_f == 0.7 &&
    JSON.parse(value.call(configured, "mobile", "params"))["scale"] == 0.68 && value.call(configured, "mobile", "speed").to_f == 0.65
end
expect("Default: the pill's box is 1280 by 720, never wider than the pill") do
  shown != "desktop" || read.call(default, "desktop").then { _1["boxUniform"] == [ _1["box"], 720 ] }
end

expect("motion reduced, the clock holds at the still frame") { read.call(default, shown)["time"].zero? }
wait 0.5
expect("and still holds") { read.call(default, shown)["time"].zero? }

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the clock runs") { deadline.call { read.call(default, shown)["time"] > 0.3 } }
# A clock's rate against the page's own, over most of a second.
rate = lambda do |hero|
  before = read.call(hero, shown)
  wait 0.8
  after = read.call(hero, shown)
  (after["time"] - before["time"]) / ((after["now"] - before["now"]) / 1000)
end
speeds = shown == "desktop" ? [ 1, 0.7 ] : [ 0.85, 0.65 ]
note "Default's clock rate", (default_rate = rate.call(default))
expect("Default's clock runs at its speed, #{speeds[0]}") { (default_rate - speeds[0]).abs < 0.1 }
if read.call(configured, shown)["below"]
  expect("Configured, below the window, holds its clock") { read.call(configured, shown)["time"].zero? }
end
js(%(void document.querySelector(#{configured.to_json}).scrollIntoView({ block: "center" })))
expect("scrolled to, Configured's clock runs") { deadline.call { read.call(configured, shown)["time"] > 0.2 } }
note "Configured's clock rate", (configured_rate = rate.call(configured))
expect("at its own speed, #{speeds[1]}") { (configured_rate - speeds[1]).abs < 0.1 }
js("void window.scrollTo(0, 0)")
js("delete document.documentElement.dataset.motion")
held = deadline.call { read.call(default, shown)["time"].then { |time| sleep 0.3; time == read.call(default, shown)["time"] && time } }
expect("motion reduced again, the clock stops where it was") { held && held.positive? }

# The breakpoint turned over by hand: the shown visual's column hidden,
# the other shown.
column = shown == "desktop" ? '[data-slot="cult-ui-hero-heatmap-visual"]' : '[data-slot="cult-ui-hero-heatmap-mobile"]'
other = hidden == "desktop" ? '[data-slot="cult-ui-hero-heatmap-visual"]' : '[data-slot="cult-ui-hero-heatmap-mobile"]'
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.display = "none";
  hero.querySelector(#{other.to_json}).style.display = "block"; })()))
expect("hidden, the #{shown} visual lets its context go") { deadline.call { read.call(default, shown) == { "mounted" => false, "drawn" => false } } }
expect("shown, the #{hidden} visual takes one and draws") { deadline.call { read.call(default, hidden)["drawn"] } }
expect("and its image's middle glows") { read.call(default, hidden)["middle"] > 0.3 }
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.removeProperty("display");
  hero.querySelector(#{other.to_json}).style.removeProperty("display"); })()))
expect("put back, the #{shown} visual draws again") { deadline.call { read.call(default, shown)["drawn"] } }
expect("and the #{hidden} visual has let its context go") { deadline.call { read.call(default, hidden) == { "mounted" => false, "drawn" => false } } }

js(<<~JS)
  (() => {
    const visual = document.querySelector('#{default} [data-slot="cult-ui-hero-heatmap-#{shown}"]');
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
