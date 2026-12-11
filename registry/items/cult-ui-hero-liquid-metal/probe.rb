# frozen_string_literal: true

require "json"

# Each hero draws on the visual the breakpoint shows, and only there: from
# lg: up the desktop column, whose canvas holds the controller's WebGL2
# context with its program in use, sized at twice its CSS box; below it
# the phone's visual (script/probe --width 390). The other canvas was never
# given a context. Drawing the program once more (the controller's own
# uniforms, texture and clock) paints the image's shapes as opaque chrome
# with coloured fringes, and leaves the box's corner clear (the back
# colour); the visual wears data-drawn once the prepared image is in.
# Motion is reduced here, so the clock holds at the still frame;
# data-motion="full" on <html> starts it, each hero at its own speed. The
# second hero's settings, given at the root, reach both of its visuals;
# the third's desktop_shader: reaches only its desktop column and its
# mobile_shader: only its phone's visual. Hiding the shown visual and
# showing the other moves the drawing across: the hidden one lets its
# context go and the shown one takes one.
reader = <<~JS
  ((selector, part) => {
    const visual = document.querySelector(selector + ' [data-slot="cult-ui-hero-liquid-metal-' + part + '"]');
    const canvas = visual.querySelector('[data-slot="cult-ui-hero-liquid-metal-canvas"]');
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
    // The whole buffer: how much of it is opaque (the image's shapes), how
    // much of that is dark chrome, and how much is a bright coloured
    // fringe (one channel far above another).
    let opaque = 0, dark = 0, fringe = 0;
    for (let index = 0; index < pixels.length; index += 4) {
      const r = pixels[index], g = pixels[index + 1], b = pixels[index + 2], a = pixels[index + 3];
      if (a < 250) continue;
      opaque++;
      const high = Math.max(r, g, b), low = Math.min(r, g, b);
      if (high < 90) dark++;
      if (high > 150 && high - low > 100) fringe++;
    }
    // A corner of the canvas, far outside the image: its mean colour.
    const corner = () => {
      const sum = [0, 0, 0, 0];
      for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) at(x, y).forEach((channel, index) => { sum[index] += channel; });
      return sum.map((channel) => Math.round(channel / 256));
    };
    const uniform = (name) => gl.getUniform(program, gl.getUniformLocation(program, name));
    return { mounted: true, drawn, width, box: canvas.clientWidth, opaque: opaque / (width * height),
             dark: opaque ? dark / opaque : 0, fringe: opaque ? fringe / opaque : 0, corner: corner(),
             texture: gl.getParameter(gl.TEXTURE_BINDING_2D) !== null, isImage: uniform("u_isImage"),
             time: uniform("u_time"), angle: uniform("u_angle"), contour: uniform("u_contour"),
             repetition: uniform("u_repetition"), softness: uniform("u_softness"), distortion: uniform("u_distortion"),
             shiftRed: uniform("u_shiftRed"), shiftBlue: uniform("u_shiftBlue"), scale: uniform("u_scale"),
             tint: Array.from(uniform("u_colorTint")), back: Array.from(uniform("u_colorBack")),
             boxUniform: Array.from(uniform("u_box")),
             now: performance.now(), below: visual.getBoundingClientRect().top > window.innerHeight };
  })
JS
read = ->(selector, part) { js("#{reader}(#{selector.to_json}, #{part.to_json})") }
value = ->(selector, part, name) { attr("#{selector} [data-slot=\"cult-ui-hero-liquid-metal-#{part}\"]", "data-community--cult-ui-hero-liquid-metal-#{name}-value") }
deadline = lambda do |seconds = 15, &check|
  stop = Time.now + seconds
  until (result = check.call) || Time.now > stop
    sleep 0.2
  end
  result
end
near = ->(got, want) { (got - want).abs < 1e-6 }
# A hex colour as the shader's RGBA, 0 to 1.
hex = ->(color) { color.delete("#").scan(/../).map { _1.to_i(16) / 255.0 }.then { _1.size == 3 ? _1 + [ 1.0 ] : _1 } }
same_colour = ->(got, want) { got.first(3).zip(want.first(3)).all? { |a, b| (a - b).abs < 0.003 } }
# Drawn as metal: some of the buffer opaque, much of that dark chrome,
# and some of it the coloured fringes.
metal = ->(drawn) { drawn["opaque"] > 0.005 && drawn["dark"] > 0.2 && drawn["fringe"] > 0.01 }

heroes = { "Default" => "#hero-liquid-metal-default", "Root-level" => "#hero-liquid-metal-root",
           "Configured" => "#hero-liquid-metal-configured" }
default, root, configured = heroes.values
phone = !js("window.matchMedia('(min-width: 64rem)').matches")
shown, hidden = phone ? %w[mobile desktop] : %w[desktop mobile]

heroes.each do |name, hero|
  expect("#{name}: the #{shown} visual draws the prepared image (data-drawn)") { deadline.call { read.call(hero, shown)["drawn"] } }
  drawn = read.call(hero, shown)
  note "#{name}'s #{shown} canvas", drawn.except("now", "below")
  expect("#{name}: its canvas holds the shader's program and the image's texture, as an image") do
    drawn["mounted"] && drawn["texture"] && drawn["isImage"] == true
  end
  expect("#{name}: its drawing buffer is twice its CSS box") { drawn["box"].positive? && drawn["width"] == drawn["box"] * 2 }
  expect("#{name}: the image's shapes are dark chrome with coloured fringes") { metal.call(drawn) }
  expect("#{name}: the box's corner is clear, the back colour") { drawn["corner"] == [ 0, 0, 0, 0 ] }
  expect("#{name}: the #{hidden} visual has no context and no drawing") { read.call(hero, hidden) == { "mounted" => false, "drawn" => false } }
end

expect("the default hero carries no style attribute on its visuals") do
  attr("#{default} [data-slot=\"cult-ui-hero-liquid-metal-desktop\"]", "style").nil? &&
    attr("#{default} [data-slot=\"cult-ui-hero-liquid-metal-mobile\"]", "style").nil?
end
expect("Default: the tint #2c5d72 and the original's settings reach their uniforms") do
  read.call(default, shown).then do |d|
    same_colour.call(d["tint"], hex.call("#2c5d72")) && d["back"][3].zero? && d["repetition"] == 6 &&
      near.call(d["softness"], 0.8) && d["shiftRed"] == 1 && d["shiftBlue"] == -1 && near.call(d["distortion"], 0.4) &&
      near.call(d["contour"], 0.4) && d["angle"].zero? && near.call(d["scale"], shown == "desktop" ? 0.6 : 0.68)
  end
end
shot shown

settings = read.call(root, shown)
expect("Root-level: scale 0.6 at the root reaches u_scale") { near.call(settings["scale"], 0.6) }
expect("Root-level: the root's scale reaches the phone's visual too, over its own 0.68") do
  JSON.parse(value.call(root, "mobile", "params"))["scale"] == 0.6 && JSON.parse(value.call(root, "desktop", "params"))["scale"] == 0.6
end
expect("Root-level: color_tint, repetition and shift_blue at the root reach the shown visual's uniforms") do
  same_colour.call(settings["tint"], hex.call("#2c5d72")) && settings["repetition"] == 6 && settings["shiftBlue"] == -1
end
expect("Root-level: the phone's visual, at a scale not its own, carries it for its fallback") do
  attr("#{root} [data-slot=\"cult-ui-hero-liquid-metal-mobile\"]", "style").to_s.include?("scale: 0.6")
end

configured_settings = read.call(configured, shown)
if shown == "desktop"
  expect("Configured: desktop_shader:'s tint #4f46e5, repetition 7, softness 0.9 and distortion 0.3 reach the column") do
    same_colour.call(configured_settings["tint"], hex.call("#4f46e5")) && configured_settings["repetition"] == 7 &&
      near.call(configured_settings["softness"], 0.9) && near.call(configured_settings["distortion"], 0.3) &&
      near.call(configured_settings["scale"], 0.8)
  end
else
  expect("Configured: mobile_shader:'s tint #0ea5e9 and scale 0.78 reach the phone's visual") do
    same_colour.call(configured_settings["tint"], hex.call("#0ea5e9")) && near.call(configured_settings["scale"], 0.78) &&
      configured_settings["repetition"] == 6
  end
end
expect("Configured: each visual's hash reaches only that visual") do
  desktop_params = JSON.parse(value.call(configured, "desktop", "params"))
  mobile_params = JSON.parse(value.call(configured, "mobile", "params"))
  desktop_params["scale"] == 0.8 && desktop_params["repetition"] == 7 && value.call(configured, "desktop", "speed").to_f == 0.7 &&
    value.call(configured, "desktop", "tint") == "#4f46e5" &&
    mobile_params["scale"] == 0.78 && mobile_params["repetition"] == 6 && value.call(configured, "mobile", "speed").to_f == 0.65 &&
    value.call(configured, "mobile", "tint") == "#0ea5e9"
end
expect("Default: the column's box is 1280 by 720, never wider than the column") do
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
speeds = shown == "desktop" ? [ 1, 0.7 ] : [ 1, 0.65 ]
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
column = shown == "desktop" ? '[data-slot="cult-ui-hero-liquid-metal-visual"]' : '[data-slot="cult-ui-hero-liquid-metal-mobile"]'
other = hidden == "desktop" ? '[data-slot="cult-ui-hero-liquid-metal-visual"]' : '[data-slot="cult-ui-hero-liquid-metal-mobile"]'
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.display = "none";
  hero.querySelector(#{other.to_json}).style.display = "block"; })()))
expect("hidden, the #{shown} visual lets its context go") { deadline.call { read.call(default, shown) == { "mounted" => false, "drawn" => false } } }
expect("shown, the #{hidden} visual takes one and draws") { deadline.call { read.call(default, hidden)["drawn"] } }
expect("and its shapes are metal") { metal.call(read.call(default, hidden)) }
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.removeProperty("display");
  hero.querySelector(#{other.to_json}).style.removeProperty("display"); })()))
expect("put back, the #{shown} visual draws again") { deadline.call { read.call(default, shown)["drawn"] } }
expect("and the #{hidden} visual has let its context go") { deadline.call { read.call(default, hidden) == { "mounted" => false, "drawn" => false } } }

js(<<~JS)
  (() => {
    const visual = document.querySelector('#{default} [data-slot="cult-ui-hero-liquid-metal-#{shown}"]');
    const canvas = visual.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    visual.removeAttribute("data-drawn");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is sized and drawn again, data-drawn back") do
  deadline.call { read.call(default, shown).then { _1["drawn"] && _1["width"] == _1["box"] * 2 && metal.call(_1) } }
end
