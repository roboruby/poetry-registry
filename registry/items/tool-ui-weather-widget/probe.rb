# frozen_string_literal: true

# The sky is an island running the original's WebGL2 scene over a still sky
# drawn in CSS, its shell.
#
# With motion reduced, as the page loads here, every island paints the still
# sky and loads nothing more. The first card's glass strip refracts the sky
# through a displacement filter drawn for its size, red, green and blue
# pulled apart by different amounts.
#
# With motion on, each island loads the scene: a WebGL2 canvas whose pixels
# are not the still sky's and change from moment to moment. Going away and
# back many times (a visit, then back) logs no "too many active WebGL
# contexts" warning, since each island gives its context back when it
# unmounts. Motion reduced again, the scene goes, its context is given back,
# and the still sky returns. The strip's filter is redrawn when the card
# narrows. Last, without WebGL2 the islands paint the still sky with motion
# on, and with JavaScript off the shell itself shows it.
widget = '[data-controller~="community--tool-ui-weather-widget"]'
glass = "#{widget} [data-community--tool-ui-weather-widget-target~=\"glass\"]"
roots = '[data-slot="tool-ui-weather-widget-card"] [data-island-root]'
filter = -> { js(%(decodeURIComponent(getComputedStyle(document.querySelector(#{glass.to_json})).backdropFilter))) }
size = -> { js(%((() => { const box = document.querySelector(#{glass.to_json}).getBoundingClientRect(); return `${Math.round(box.width)}x${Math.round(box.height)}` })())) }
drawn = -> { filter.call[/<svg height="(\d+)" width="(\d+)"/] && "#{Regexp.last_match(2)}x#{Regexp.last_match(1)}" }
motion = lambda do |value|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                          { name: "prefers-reduced-motion", value: value } ])
end
# What each island shows (data-tool-ui-weather-widget-sky) and how many canvases it holds.
skies = -> { js(%(Array.from(document.querySelectorAll(#{roots.to_json})).map((root) => `${root.dataset.toolUiWeatherWidgetSky}:${root.querySelectorAll("canvas").length}`).join(" "))) }
within = lambda do |seconds, &block|
  (seconds * 10).to_i.times.any? { block.call || (sleep(0.1) && false) }
end
# The scene has drawn in the first two cards (the third may sit below the
# window, where the scene waits until it is in view): each holds a canvas
# the scene has sized to its box.
drawing = %((() => { const found = Array.from(document.querySelectorAll(#{roots.to_json})); return found.length === 3 && found.slice(0, 2).every((root) =>
  root.dataset.toolUiWeatherWidgetSky === "scene" && Array.from(root.querySelectorAll("canvas")).some((canvas) => canvas.width !== 300 || canvas.height !== 150)) })())
# A picture of a card, as the page shows it.
picture = lambda do |index|
  js(%((() => { document.querySelectorAll('[data-slot="tool-ui-weather-widget-card"]')[#{index}].scrollIntoView({ block: "center" }); return true })()))
  sleep 0.3
  x, y, width, height = js(%((() => { const box = document.querySelectorAll('[data-slot="tool-ui-weather-widget-card"]')[#{index}].getBoundingClientRect();
    return [box.x + scrollX, box.y + scrollY, box.width, box.height].map(Math.round) })()))
  @page.command("Page.captureScreenshot", format: "png", clip: { x: x, y: y, width: width, height: height, scale: 1 })["data"]
end
# The share of two pictures' pixels whose red, green and blue differ by more than +over+ in all.
apart = lambda do |one, other, over = 48|
  answer = @page.command("Runtime.evaluate", awaitPromise: true, returnByValue: true, expression: <<~JS)
    (async () => {
      const pixels = async (data) => {
        const image = new Image();
        image.src = `data:image/png;base64,${data}`;
        await image.decode();
        const canvas = document.createElement("canvas");
        canvas.width = image.naturalWidth;
        canvas.height = image.naturalHeight;
        const context = canvas.getContext("2d", { willReadFrequently: true });
        context.drawImage(image, 0, 0);
        return context.getImageData(0, 0, canvas.width, canvas.height).data;
      };
      const [a, b] = await Promise.all([pixels(#{one.to_json}), pixels(#{other.to_json})]);
      const count = Math.min(a.length, b.length) / 4;
      let differ = 0;
      for (let i = 0; i < count; i++) {
        const at = i * 4;
        if (Math.abs(a[at] - b[at]) + Math.abs(a[at + 1] - b[at + 1]) + Math.abs(a[at + 2] - b[at + 2]) > #{over}) differ++;
      }
      return Math.round((differ / count) * 1000) / 1000;
    })()
  JS
  answer.dig("result", "value")
end
# Warnings Chrome logs when a page holds more WebGL contexts than it allows.
crowded = []
@page.on("Log.entryAdded") { |params| crowded << params.dig("entry", "text") if params.dig("entry", "text").to_s.match?(/too many active webgl contexts/i) }
@page.on("Runtime.consoleAPICalled") do |params|
  words = params["args"].to_a.map { _1["value"] || _1["description"] }.join(" ")
  crowded << words if words.match?(/too many active webgl contexts/i)
end

# Motion reduced: the still sky, nothing more loaded.
expect("motion reduced, each of the three islands paints the still sky and holds no canvas") { skies.call == "still:0 still:0 still:0" }
expect("the still sky is a copy of the shell inside the island") do
  js(%(Array.from(document.querySelectorAll(#{roots.to_json})).every((root) => root.querySelector('[data-slot="tool-ui-weather-widget-scene"] .community-tool-ui-weather-widget-sky'))))
end
expect("nothing is loaded from esm.sh") { js(%(performance.getEntriesByType("resource").filter((entry) => entry.name.includes("esm.sh")).length)).zero? }
still = picture.call(0)

expect("the glass is in view") { count(glass).positive? }
expect("its backdrop runs through a displacement filter") { filter.call.include?("url(") && filter.call.include?("feDisplacementMap") }
expect("red, green and blue displaced by 87, 81 and 75") { filter.call.scan(/feDisplacementMap[^>]*scale="(\d+)"/).flatten == %w[87 81 75] }
expect("screened back together, then blurred and tinted as the original") do
  filter.call.include?('feBlend in2="displacedB" mode="screen"') && filter.call.include?("brightness(0.8) saturate(1.3)")
end
expect("the filter is drawn at the strip's size") { drawn.call == size.call }

# Motion on: the scene.
motion.call("no-preference")
expect("motion on, the first two islands run the scene, each on a canvas it has sized") { within.call(30) { js(drawing) } }
note("islands", skies.call)
js(%((() => { window.toolUiWeatherWidgetCanvas = document.querySelector(#{roots.to_json}).querySelector("canvas"); return true })()))
expect("the first card's canvas holds a live WebGL2 context") do
  js(%((() => { const gl = window.toolUiWeatherWidgetCanvas.getContext("webgl2"); return gl instanceof WebGL2RenderingContext && !gl.isContextLost() })()))
end
note("renderer", js(%((() => { const gl = window.toolUiWeatherWidgetCanvas.getContext("webgl2"); const info = gl.getExtension("WEBGL_debug_renderer_info");
  return gl.getParameter(info ? info.UNMASKED_RENDERER_WEBGL : gl.RENDERER) })())))
wait 1
shot "scene"
scene = picture.call(0)
moved = picture.call(0).then { wait 0.6; [ _1, picture.call(0) ] }
difference = apart.call(still, scene)
note("share of the first card's pixels apart from the still sky", difference)
expect("the scene's pixels are not the still sky's") { difference > 0.2 }
change = apart.call(*moved, 12)
note("share of its pixels that changed in 0.6 s", change)
expect("the scene moves") { change > 0.002 }
third = js(%(document.querySelectorAll(#{roots.to_json})[2].dataset.toolUiWeatherWidgetSky))
expect("the third card, scrolled to, runs the scene too") do
  picture.call(2)
  third == "scene" && within.call(10) { js(%(Array.from(document.querySelectorAll(#{roots.to_json})[2].querySelectorAll("canvas")).some((canvas) => canvas.width !== 300))) }
end

# Away and back: a visit to the page again under another address, then back
# and forward through Turbo's snapshot cache. Each time every island unmounts,
# giving its context back, and mounts again.
js(%((() => { window.scrollTo(0, 0); window.toolUiWeatherWidgetLoads = 0; document.addEventListener("turbo:load", () => window.toolUiWeatherWidgetLoads++); return true })()))
cycles = 24
away = "#{js("location.pathname")}?away"
arrive = ->(loads, search) { within.call(20) { js(%(window.toolUiWeatherWidgetLoads >= #{loads} && location.search === #{search.to_json} && #{drawing})) } }
started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
completed = cycles.times.take_while do |cycle|
  js(cycle.zero? ? %(void Turbo.visit(#{away.to_json})) : "void history.forward()")
  next false unless arrive.call((2 * cycle) + 1, "?away")

  js("void history.back()")
  arrive.call((2 * cycle) + 2, "")
end.size
note("seconds away and back", (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round(1))
expect("#{cycles} visits away and back, each drawing the scene again") { completed == cycles }
wait 1
note("warnings", crowded.uniq)
expect("#{cycles * 2} mounts of three scenes logged no \"too many active WebGL contexts\" warning") { crowded.empty? }

# Motion reduced again: the scene goes and gives its context back.
js(%((() => { window.toolUiWeatherWidgetCanvas = document.querySelector(#{roots.to_json}).querySelector("canvas"); return true })()))
motion.call("reduce")
expect("motion reduced again, every island is back on the still sky with no canvas") { within.call(5) { skies.call == "still:0 still:0 still:0" } }
expect("the scene's canvas gave its WebGL context back") { js(%(window.toolUiWeatherWidgetCanvas.getContext("webgl2").isContextLost())) }
back = apart.call(still, picture.call(0))
note("share of the first card's pixels apart from the first still sky", back)
expect("the still sky is the one the page loaded with") { back < 0.01 }

before = size.call
js(%((() => { window.scrollTo(0, 0); document.querySelector(#{widget.to_json}).style.width = "360px"; return true })()))
wait 0.5
expect("a narrower card redraws the strip's filter at the new size") { size.call != before && drawn.call == size.call }

# No WebGL2, motion on: the still sky, as it moves in CSS, and nothing loaded.
motion.call("no-preference")
without = @page.command("Page.addScriptToEvaluateOnNewDocument", source: <<~JS)["identifier"]
  (() => { const get = HTMLCanvasElement.prototype.getContext;
    HTMLCanvasElement.prototype.getContext = function (type, ...rest) { return type === "webgl2" ? null : get.call(this, type, ...rest) } })()
JS
@page.refresh
expect("without WebGL2, motion on, every island paints the still sky") { within.call(15) { skies.call == "still:0 still:0 still:0" } }
expect("its clouds drift as the CSS sky's do") { js(%(document.querySelector(#{roots.to_json}).getAnimations({ subtree: true }).some((animation) => animation.playState === "running"))) }
expect("and nothing is loaded from esm.sh") { js(%(performance.getEntriesByType("resource").filter((entry) => entry.name.includes("esm.sh")).length)).zero? }

# The strip's glow follows the pointer where motion is allowed: data-motion
# on <html> says so first, then the visitor's setting. Read on this page,
# where no scene starts with it.
glow = lambda do |visitor, page|
  motion.call(visitor)
  js(%((() => { const html = document.documentElement; html.removeAttribute("data-motion"); if (#{page.to_json}) html.dataset.motion = #{page.to_json}; return true })()))
  @page.mouse.move(x: 2, y: 2)
  hover glass
  within.call(1) { js(%(Number(document.querySelector('[data-community--tool-ui-weather-widget-target~="strip"]').style.getPropertyValue("--community-tool-ui-weather-widget-glow")) > 0)) }
end
expect("motion on, the strip glows under the pointer") { glow.call("no-preference", nil) }
expect("a page that says data-motion=\"reduce\" has no glow, whatever the visitor's setting") { !glow.call("no-preference", "reduce") }
expect("the visitor's setting alone takes it away") { !glow.call("reduce", nil) }
expect("and a page that says data-motion=\"full\" keeps it") { glow.call("reduce", "full") }
motion.call("no-preference")
js(%((() => { document.documentElement.removeAttribute("data-motion"); return true })()))
@page.command("Page.removeScriptToEvaluateOnNewDocument", identifier: without)

# JavaScript off: the shell itself.
@page.command("Emulation.setScriptExecutionDisabled", value: true)
@page.refresh
wait 1
expect("JavaScript off, no island mounts and the shell shows the still sky") do
  js(%(document.querySelectorAll("[data-island-root]").length)).zero? && visible?('[data-slot="island-shell"] [data-slot="tool-ui-weather-widget-scene"]')
end
@page.command("Emulation.setScriptExecutionDisabled", value: false)
