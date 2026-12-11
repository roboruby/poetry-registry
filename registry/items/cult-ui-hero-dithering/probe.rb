# frozen_string_literal: true

require "json"

# Each hero draws on the visual the breakpoint shows, and only there: from
# lg: up the desktop pill, whose canvas is the shader's box (as wide as the
# pill, 720 px tall, centred on it) and holds the controller's WebGL2
# context with its program in use, sized at twice its CSS box; below it
# the phone's visual (script/probe --width 390). The other canvas was never
# given a context. Drawing the program once more (the controller's own
# uniforms and clock) paints only two colours, the front and the back: the
# swirl's middle is the back, and along a row the colour changes only at
# the edge of a 2 px cell (4 device pixels), often after a single cell,
# which is the ordered dither showing. The visual wears data-drawn from
# its first frame. Motion is reduced here, so the clock holds at the still
# frame; data-motion="full" on <html> starts it, each hero at its own
# speed. The second hero's desktop_shader: reaches only its pill, its
# mobile_shader: only its phone's visual. Hiding the pill and showing the
# phone's visual moves the drawing across: the pill lets its context go
# and the phone's visual takes one.
reader = <<~JS
  ((selector, part, full = true) => {
    const visual = document.querySelector(selector + ' [data-slot="cult-ui-hero-dithering-' + part + '"]');
    const canvas = visual.querySelector('[data-slot="cult-ui-hero-dithering-canvas"]');
    const drawn = visual.hasAttribute("data-drawn");
    // A canvas the controller never sized never had a context; asking it
    // for one would make one.
    if (!canvas.hasAttribute("width")) return { mounted: false, drawn };
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { mounted: false, drawn };
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const uniform = (name) => gl.getUniform(program, gl.getUniformLocation(program, name));
    const below = visual.getBoundingClientRect().top > window.innerHeight;
    if (!full) return { mounted: true, drawn, time: uniform("u_time"), now: performance.now(), below };
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const pixels = new Uint8Array(width * height * 4);
    gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
    // The two colours the shader may paint, premultiplied as the canvas
    // keeps them.
    const premultiplied = (color) => [color[0] * color[3], color[1] * color[3], color[2] * color[3], color[3]].map((channel) => Math.round(channel * 255));
    const front = premultiplied(Array.from(uniform("u_colorFront")));
    const back = premultiplied(Array.from(uniform("u_colorBack")));
    const near = (index, color) => color.every((channel, offset) => Math.abs(pixels[index + offset] - channel) <= 2);
    const kinds = new Uint8Array(width * height);
    let fronts = 0, backs = 0, others = 0;
    for (let i = 0; i < width * height; i++) {
      if (near(i * 4, front)) { kinds[i] = 1; fronts++; } else if (near(i * 4, back)) { kinds[i] = 2; backs++; } else { others++; }
    }
    // Runs of one colour along every eighth row, those that touch neither
    // end of the row: their lengths in device pixels.
    const cell = Math.round(uniform("u_pxSize") * uniform("u_pixelRatio"));
    let runs = 0, offGrid = 0, single = 0;
    for (let y = 0; y < height; y += 8) {
      let start = 0;
      for (let x = 1; x <= width; x++) {
        if (x < width && kinds[y * width + x] === kinds[y * width + start]) continue;
        if (start > 0 && x < width) {
          const length = x - start;
          runs++;
          if (length % cell !== 0) offGrid++;
          if (length === cell) single++;
        }
        start = x;
      }
    }
    // The middle of the canvas, where the swirl closes to nothing.
    const middle = (((height >> 1) * width) + (width >> 1)) * 4;
    const box = visual.getBoundingClientRect(), own = canvas.getBoundingClientRect();
    return { mounted: true, drawn, width, box: canvas.clientWidth, boxHeight: canvas.clientHeight,
             visualWidth: visual.clientWidth,
             centred: Math.abs((own.left + own.right) - (box.left + box.right)) < 2 &&
                      Math.abs((own.top + own.bottom) - (box.top + box.bottom)) < 2,
             fronts: fronts / (width * height), backs: backs / (width * height), others, cell, runs, offGrid, single,
             middleIsBack: near(middle, back) && !near(middle, front),
             time: uniform("u_time"), shape: uniform("u_shape"), type: uniform("u_type"), size: uniform("u_pxSize"),
             scale: uniform("u_scale"), fit: uniform("u_fit"), worldWidth: uniform("u_worldWidth"),
             originX: uniform("u_originX"), front: Array.from(uniform("u_colorFront")), back: Array.from(uniform("u_colorBack")),
             now: performance.now(), below };
  })
JS
read = ->(selector, part, full = true) { js("#{reader}(#{selector.to_json}, #{part.to_json}, #{full})") }
clock = ->(selector, part) { read.call(selector, part, false) }
value = ->(selector, part, name) { attr("#{selector} [data-slot=\"cult-ui-hero-dithering-#{part}\"]", "data-community--cult-ui-hero-dithering-#{name}-value") }
deadline = lambda do |seconds = 8, &check|
  stop = Time.now + seconds
  until (result = check.call) || Time.now > stop
    sleep 0.2
  end
  result
end
colour = ->(rgba, hex) { hex.scan(/\h\h/).map { _1.to_i(16) / 255.0 }.zip(rgba).all? { |want, got| (want - got).abs < 0.002 } }

heroes = { "Default" => "#hero-dithering-default", "Configured" => "#hero-dithering-configured" }
default, configured = heroes.values
phone = !js("window.matchMedia('(min-width: 64rem)').matches")
shown, hidden = phone ? %w[mobile desktop] : %w[desktop mobile]
fronts = { "Default" => "00b3ff", "Configured" => "8b5cf6" }

heroes.each do |name, hero|
  expect("#{name}: the #{shown} visual draws (data-drawn)") { deadline.call { read.call(hero, shown)["drawn"] } }
  drawn = read.call(hero, shown)
  note "#{name}'s #{shown} canvas", drawn.except("now")
  expect("#{name}: its canvas holds the shader's program") { drawn["mounted"] }
  expect("#{name}: its drawing buffer is twice its CSS box") { drawn["box"].positive? && drawn["width"] == drawn["box"] * 2 }
  expect("#{name}: the front is ##{fronts[name]}") { colour.call(drawn["front"], fronts[name]) }
  expect("#{name}: every pixel is the front or the back colour") { drawn["others"].zero? }
  expect("#{name}: both show, the front over a tenth to nine tenths") { drawn["fronts"].between?(0.1, 0.9) && drawn["backs"].positive? }
  expect("#{name}: the swirl's middle is the back colour") { drawn["middleIsBack"] }
  expect("#{name}: a cell is 2 CSS pixels, 4 device pixels") { drawn["cell"] == 4 && drawn["size"] == 2 }
  expect("#{name}: along a row the colour changes only at a cell's edge") { drawn["runs"] > 100 && drawn["offGrid"].zero? }
  expect("#{name}: the dither alternates single cells") { drawn["single"] > 50 }
  expect("#{name}: Paper's swirl (6) in a 4x4 ordered dither (3), at the pattern's sizing defaults") do
    drawn["shape"] == 6 && drawn["type"] == 3 && drawn["fit"].zero? && drawn["worldWidth"].zero? && drawn["originX"] == 0.5
  end
  expect("#{name}: the fallback is hidden once drawn") do
    js(%(getComputedStyle(document.querySelector(#{"#{hero} [data-slot=\"cult-ui-hero-dithering-#{shown}\"] [data-slot=\"cult-ui-hero-dithering-fallback\"]".to_json})).opacity)) == "0"
  end
  expect("#{name}: the #{hidden} visual has no context and no drawing") { read.call(hero, hidden) == { "mounted" => false, "drawn" => false } }
end

if shown == "desktop"
  pill = read.call(default, "desktop")
  expect("Default: the pill's canvas is the 1280 by 720 box, as wide as the pill and centred on it") do
    pill["box"] == [ 1280, pill["visualWidth"] ].min && pill["boxHeight"] == 720 && pill["centred"]
  end
  expect("Default: the pill draws on black") { pill["back"] == [ 0, 0, 0, 1 ] }
else
  band = read.call(default, "mobile")
  expect("Default: the phone's canvas is its visual, on nothing") do
    band["box"] == band["visualWidth"] && band["boxHeight"] == 360 && band["back"][3].zero?
  end
end

expect("the default hero carries no style attribute on its visuals") do
  attr("#{default} [data-slot=\"cult-ui-hero-dithering-desktop\"]", "style").nil? &&
    attr("#{default} [data-slot=\"cult-ui-hero-dithering-mobile\"]", "style").nil?
end
expect("Configured: its visuals carry only the front colour for the fallback") do
  %w[desktop mobile].all? do |part|
    attr("#{configured} [data-slot=\"cult-ui-hero-dithering-#{part}\"]", "style") == "--community-cult-ui-hero-dithering-front: #8b5cf6"
  end
end
shot shown

expect("Configured: desktop_shader: scale 0.8 and speed 0.7 reach the pill only") do
  JSON.parse(value.call(configured, "desktop", "params"))["scale"] == 0.8 && value.call(configured, "desktop", "speed").to_f == 0.7 &&
    JSON.parse(value.call(configured, "mobile", "params"))["scale"] == 0.52 && value.call(configured, "mobile", "speed").to_f == 0.65
end
expect("Configured: the #{shown} visual's scale reaches u_scale") do
  (read.call(configured, shown)["scale"] - (shown == "desktop" ? 0.8 : 0.52)).abs < 1e-6
end
expect("Default: the box value is 1280 by 720 on the pill and empty on the phone") do
  JSON.parse(value.call(default, "desktop", "box")) == [ 1280, 720 ] && value.call(default, "mobile", "box").nil?
end

expect("motion reduced, the clock holds at the still frame") { clock.call(default, shown)["time"].zero? }
wait 0.5
expect("and still holds") { clock.call(default, shown)["time"].zero? }

js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the clock runs") { deadline.call { clock.call(default, shown)["time"] > 0.3 } }
# A clock's rate against the page's own, over most of a second.
rate = lambda do |hero|
  before = clock.call(hero, shown)
  wait 0.8
  after = clock.call(hero, shown)
  (after["time"] - before["time"]) / ((after["now"] - before["now"]) / 1000)
end
speeds = shown == "desktop" ? [ 1, 0.7 ] : [ 0.85, 0.65 ]
note "Default's clock rate", (default_rate = rate.call(default))
expect("Default's clock runs at its speed, #{speeds[0]}") { (default_rate - speeds[0]).abs < 0.1 }
if clock.call(configured, shown)["below"]
  expect("Configured, below the window, holds its clock") { clock.call(configured, shown)["time"].zero? }
end
js(%(void document.querySelector(#{configured.to_json}).scrollIntoView({ block: "center" })))
expect("scrolled to, Configured's clock runs") { deadline.call { clock.call(configured, shown)["time"] > 0.2 } }
note "Configured's clock rate", (configured_rate = rate.call(configured))
expect("at its own speed, #{speeds[1]}") { (configured_rate - speeds[1]).abs < 0.1 }
js("void window.scrollTo(0, 0)")
js("delete document.documentElement.dataset.motion")
held = deadline.call { clock.call(default, shown)["time"].then { |time| sleep 0.3; time == clock.call(default, shown)["time"] && time } }
expect("motion reduced again, the clock stops where it was") { held && held.positive? }

# The breakpoint turned over by hand: the shown visual's column hidden,
# the other shown.
column = shown == "desktop" ? '[data-slot="cult-ui-hero-dithering-visual"]' : '[data-slot="cult-ui-hero-dithering-mobile"]'
other = hidden == "desktop" ? '[data-slot="cult-ui-hero-dithering-visual"]' : '[data-slot="cult-ui-hero-dithering-mobile"]'
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.display = "none";
  hero.querySelector(#{other.to_json}).style.display = "block"; })()))
expect("hidden, the #{shown} visual lets its context go") { deadline.call { read.call(default, shown) == { "mounted" => false, "drawn" => false } } }
expect("shown, the #{hidden} visual takes one and draws") { deadline.call { read.call(default, hidden)["drawn"] } }
expect("in its two colours, its middle the back") do
  read.call(default, hidden).then { _1["others"].zero? && _1["fronts"].between?(0.1, 0.9) && _1["middleIsBack"] }
end
js(%((() => { const hero = document.querySelector(#{default.to_json});
  hero.querySelector(#{column.to_json}).style.removeProperty("display");
  hero.querySelector(#{other.to_json}).style.removeProperty("display"); })()))
expect("put back, the #{shown} visual draws again") { deadline.call { read.call(default, shown)["drawn"] } }
expect("and the #{hidden} visual has let its context go") { deadline.call { read.call(default, hidden) == { "mounted" => false, "drawn" => false } } }

js(<<~JS)
  (() => {
    const visual = document.querySelector('#{default} [data-slot="cult-ui-hero-dithering-#{shown}"]');
    const canvas = visual.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    canvas.removeAttribute("style");
    visual.removeAttribute("data-drawn");
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is given its box, sized and drawn again, data-drawn back") do
  deadline.call do
    read.call(default, shown).then do
      _1["drawn"] && _1["width"] == _1["box"] * 2 && _1["boxHeight"] == (shown == "desktop" ? 720 : 360) && _1["others"].zero?
    end
  end
end
