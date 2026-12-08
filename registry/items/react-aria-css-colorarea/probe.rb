# Any two channels on the axes: hue against saturation or brightness, red
# against blue, and a translucent colour keeping its alpha.
js(%((() => { window.__changes = []; document.addEventListener("community--react-aria-css-colorarea:change", (e) => window.__changes.push(e.detail)); return true })()))
area = ->(selector) { %(.community-react-aria-css-colorarea#{selector}) }
hue_sat = area.(%([data-x-channel="hue"][data-y-channel="saturation"]))
hue_bright = area.(%([data-x-channel="hue"][data-y-channel="brightness"]))
red_blue = area.(%([data-space="rgb"]))
default = area.(%([data-space="hsb"][data-x-channel="saturation"]))
thumb_at = ->(selector) { js(%((() => { const s = document.querySelector('#{selector}').style; return [parseFloat(s.getPropertyValue("--react-aria-css-colorarea-x")), parseFloat(s.getPropertyValue("--react-aria-css-colorarea-y"))] })())) }
last = -> { js("window.__changes.at(-1)") }
press_at = lambda do |selector, across, up|
  x, y = js(%((() => { const b = document.querySelector('#{selector}').getBoundingClientRect(); return [b.left + b.width * #{across}, b.top + b.height * (1 - #{up})] })()))
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  @page.mouse.up
  sleep 0.2
end
shift_right = -> { @page.keyboard.type([ :shift, :right ]); sleep 0.2 }
focus_x = ->(selector) { js(%((() => { document.querySelector('#{selector} input[type="range"]').focus(); return true })())) }

expect("the default pair keeps the stylesheet's paint") { js(%(document.querySelector('#{default}').style.background)) == "" }
expect("hue against saturation is painted across the hue wheel") do
  js(%(getComputedStyle(document.querySelector('#{hue_sat}')).backgroundImage)).include?("rgb(255, 0, 0), rgb(255, 255, 0)")
end
expect("the thumb sits at hue 30 and full saturation") { thumb_at.(hue_sat) == [ 8.33, 0 ] }
expect("the inputs are named for their channels") { js(%(Array.from(document.querySelectorAll('#{hue_sat} input[type="range"]'), (i) => i.getAttribute("aria-label") + " " + i.max))) == [ "Hue 360", "Saturation 100" ] }
press_at.(hue_sat, 0.5, 0.75)
expect("a press at the middle, three quarters up, picks hue 180 at saturation 75") do
  d = last.()
  d["hue"] == 180 && d["saturation"] == 75 && d["lightness"] == 50 && d["hex"] == "#20dfdf" && d["xChannel"] == "hue"
end
expect("the value text reads both channels") { js(%(document.querySelector('#{hue_sat} input').getAttribute("aria-valuetext"))) == "Hue 180°, Saturation 75%" }
focus_x.(hue_sat)
press "ArrowRight"
expect("ArrowRight steps the hue by one degree") { last.()["hue"] == 181 }
shift_right.()
expect("Shift with an arrow steps it by a page of 15") { last.()["hue"] == 196 }
press "PageDown"
expect("Page Down takes 10 of saturation") { last.()["saturation"] == 65 }

expect("red against blue blends the ramps over the held green") do
  js(%(getComputedStyle(document.querySelector('#{red_blue}')).backgroundBlendMode)).start_with?("screen") && thumb_at.(red_blue) == [ 22.75, 7.06 ]
end
focus_x.(red_blue)
press "ArrowUp"
shift_right.()
expect("blue steps by one, red by a page of 17, green holds") do
  d = last.()
  d["red"] == 75 && d["green"] == 124 && d["blue"] == 238 && d["hex"] == "#4b7cee" && d["value"] == "rgb(75, 124, 238)"
end

focus_x.(hue_bright)
press "ArrowLeft"
expect("a translucent colour keeps its alpha") { d = last.(); d["hue"] == 199 && d["alpha"] == 0.6 && d["hex"].end_with?("99") && d["value"] == "hsba(199, 70%, 80%, 0.6)" }
expect("and the thumb shows it") { js(%(document.querySelector('#{hue_bright} .community-react-aria-css-colorarea-thumb').style.getPropertyValue("--react-aria-css-colorthumb-color"))).end_with?("99") }

press_at.(default, 0.25, 0.5)
expect("the default pair still moves saturation and brightness") { d = last.(); d["saturation"] == 25 && d["brightness"] == 50 && d["hue"] == 219 }
