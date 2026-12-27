# frozen_string_literal: true

# The demo's picker driven the way a person would: a press on the plane
# and a drag that leaves it, the bound field typed in, the hue and alpha
# sliders by keyboard, the plane by keyboard, the format Select opened,
# closed and then used, the value and the format written from outside,
# and the eye dropper. The change event fires once per change a person
# makes and never on load or on a write from outside. Every state that
# follows an event is polled until it holds.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

root = "#kibo-ui-color-picker-demo"
plane = %(#{root} [data-slot="kibo-ui-color-picker-selection"])
shown_field = ->(key) { %(#{root} [data-slot="kibo-ui-color-picker-format"]:not([hidden]) [data-kibo-ui-color-picker-field="#{key}"]) }
thumb = ->(channel) { %(#{root} [data-kibo-ui-color-picker-channel="#{channel}"] [role="slider"]) }
trigger = %(#{root} [data-slot="select-trigger"])
open_list = '[data-slot="select-content"][data-open]'
hidden = %(#{root} input[name="color"])
bound = "#kibo-ui-color-picker-field"
value_attribute = "data-community--kibo-ui-color-picker-value-value"
changes = -> { js("window.kiboColorChanges.length") }
last_change = -> { js("window.kiboColorChanges[window.kiboColorChanges.length - 1]") }
# The marker's place on the plane, as percents of its box.
marker = lambda do
  js(<<~JS)
    (() => {
      const box = document.querySelector('#{plane}').getBoundingClientRect();
      const ring = document.querySelector('#{root} [data-slot="kibo-ui-color-picker-marker"]').getBoundingClientRect();
      return [(ring.left + ring.width / 2 - box.left) / box.width * 100, (ring.top + ring.height / 2 - box.top) / box.height * 100];
    })()
  JS
end
near = ->(place, x, y) { place && (place[0] - x).abs < 1.5 && (place[1] - y).abs < 1.5 }
# A point on the plane (fractions of its box, past it outside) in the window's pixels.
point = lambda do |x, y|
  js(%((() => { const box = document.querySelector('#{plane}').getBoundingClientRect(); return [box.left + box.width * #{x}, box.top + box.height * #{y}]; })()))
end
shifted = lambda do |key|
  @page.keyboard.hold(:shift) { @page.keyboard.type(key) }
  sleep 0.2
end

js(<<~JS)
  (() => {
    window.kiboColorChanges = [];
    document.addEventListener("community--kibo-ui-color-picker:change", (event) => window.kiboColorChanges.push(event.detail));
    document.querySelector('#{root}').scrollIntoView({ block: "start" });
    return true;
  })()
JS

expect("the picker opens on red: #FF0000 at 100%") { value(shown_field.("hex")) == "#FF0000" && value(shown_field.("alpha")) == "100" }
expect("its marker sits where red is, the plane's top right") { near.(marker.call, 100, 0) }
expect("the hidden input carries #FF0000 for a form") { value(hidden) == "#FF0000" }
expect("the plane is a named slider with its words") do
  attr(plane, "role") == "slider" && attr(plane, "aria-valuetext") == "Saturation 100%, lightness 50%"
end
expect("nothing is dispatched on load") do
  sleep 0.3
  changes.call.zero?
end

# A press, a drag, a drag out of the plane, a release.
start = point.call(0.2, 0.5)
@page.mouse.move(x: start[0], y: start[1])
@page.mouse.down
expect("a press on the plane changes the hex field") { soon.call { value(shown_field.("hex")) != "#FF0000" } }
expect("and moves the marker under the pointer") { soon.call { near.(marker.call, 20, 50) } }
expect("and dispatches change") { soon.call { changes.call == 1 } }
pressed = value(shown_field.("hex"))
middle = point.call(0.6, 0.3)
@page.mouse.move(x: middle[0], y: middle[1], steps: 4)
expect("the drag moves the marker with the pointer") { soon.call { near.(marker.call, 60, 30) } }
expect("and the colour") { soon.call { value(shown_field.("hex")) != pressed } }
outside = point.call(-0.3, 1.4)
@page.mouse.move(x: outside[0], y: outside[1], steps: 4)
expect("past the plane's bottom left the drag still follows: black") { soon.call { value(shown_field.("hex")) == "#000000" } }
expect("with the marker held at the corner") { soon.call { near.(marker.call, 0, 100) } }
@page.mouse.up
dragged = changes.call
expect("the drag dispatched one change per step that changed the colour") do
  hexes = js("window.kiboColorChanges.map((change) => change.hex)")
  dragged >= 3 && hexes.last == "#000000"
end
expect("the last change carries [0, 0, 0, 1]") { last_change.call["value"] == [ 0, 0, 0, 1 ] }
back = point.call(0.5, 0.5)
@page.mouse.move(x: back[0], y: back[1], steps: 3)
expect("after the release the pointer moves nothing") do
  sleep 0.3
  value(shown_field.("hex")) == "#000000" && changes.call == dragged
end
expect("a pick writes the bound field") { soon.call { value(bound) == "#000000" } }

# The bound field moves the picker and says nothing.
focus bound
js(%(document.querySelector('#{bound}').select()))
type "#336699"
expect("typing #336699 in the field shows it in the picker") { soon.call { value(shown_field.("hex")) == "#336699" } }
expect("its marker moves to it (saturation 50%, lightness 40%)") { soon.call { near.(marker.call, 50, 46.67) } }
expect("the hue slider moves to 210") { soon.call { attr(thumb.("hue"), "aria-valuenow") == "210" } }
expect("and the field dispatches no change") { changes.call == dragged }

# The hue by keyboard.
focus thumb.("hue")
press "ArrowRight"
expect("ArrowRight on the hue slider moves it to 211") { soon.call { attr(thumb.("hue"), "aria-valuenow") == "211" } }
expect("and changes the hex field") { soon.call { value(shown_field.("hex")) == "#336499" } }
expect("and the plane's hue") { soon.call { js(%(document.querySelector('#{root}').style.getPropertyValue("--kibo-ui-color-picker-hue"))) == "211" } }
expect("one key, one change") { soon.call { changes.call == dragged + 1 } }
expect("the bound field follows the person's change") { soon.call { value(bound) == "#336499" } }
shifted.call(:right)
expect("Shift+ArrowRight moves it by ten, to 221") { soon.call { attr(thumb.("hue"), "aria-valuenow") == "221" && changes.call == dragged + 2 } }

# The alpha by keyboard.
focus thumb.("alpha")
press "ArrowLeft"
expect("ArrowLeft on the alpha slider shows 99 in the % field") { soon.call { value(shown_field.("alpha")) == "99" } }
expect("the alpha thumb says 99%") { attr(thumb.("alpha"), "aria-valuetext") == "99%" }
expect("the hidden input carries the alpha: #RRGGBBFC") { soon.call { value(hidden).match?(/\A#\h{6}FC\z/) } }
expect("the change carries alpha 0.99") { soon.call { changes.call == dragged + 3 && last_change.call["value"][3] == 0.99 } }

# The plane by keyboard.
before = value(shown_field.("hex"))
focus plane
press "ArrowRight"
expect("ArrowRight on the plane moves the marker right by 1%") { soon.call { near.(marker.call, 51, 46.67) } }
expect("and changes the colour, once") { soon.call { value(shown_field.("hex")) != before && changes.call == dragged + 4 } }
expect("the plane's words follow") { soon.call { attr(plane, "aria-valuetext") == "Saturation 51%, lightness 40%" } }

# The format Select: opened and closed once, then RGB.
click trigger
expect("the format Select opens") { soon.call { visible?(open_list) } }
press "Escape"
expect("Escape closes it") { soon.call { !visible?(open_list) } }
click trigger
expect("it opens again") { soon.call { visible?(open_list) } }
click %(#{open_list} [data-value="rgb"])
expect("picking RGB shows three fields and the alpha") do
  soon.call { count(%(#{root} [data-slot="kibo-ui-color-picker-format"]:not([hidden]) input)) == 4 }
end
expect("the RGB fields read the colour") do
  rgb = %w[r g b].map { |key| value(shown_field.(key)) }
  rgb.all? { |part| part.match?(/\A\d{1,3}\z/) } && value(shown_field.("alpha")) == "99"
end
expect("the root's mode follows and the Select reads RGB") do
  soon.call { attr(root, "data-community--kibo-ui-color-picker-mode-value") == "rgb" && text(%(#{root} [data-slot="select-value"])) == "RGB" }
end
expect("a format is no change of colour") { changes.call == dragged + 4 }

# The format and the colour written from outside.
js(%(document.querySelector('#{root}').setAttribute("data-community--kibo-ui-color-picker-mode-value", "css")))
expect("writing mode css shows the one CSS field") { soon.call { visible?(shown_field.("css")) && count(%(#{root} [data-slot="kibo-ui-color-picker-format"]:not([hidden]) input)) == 1 } }
expect("and moves the Select to CSS") { soon.call { text(%(#{root} [data-slot="select-value"])) == "CSS" } }
js(%(document.querySelector('#{root}').setAttribute("#{value_attribute}", "#00FF0080")))
expect("writing #00FF0080 shows rgba(0, 255, 0, 50%)") { soon.call { value(shown_field.("css")) == "rgba(0, 255, 0, 50%)" } }
expect("the alpha slider moves to 50 and the hue to 120") do
  soon.call { attr(thumb.("alpha"), "aria-valuenow") == "50" && attr(thumb.("hue"), "aria-valuenow") == "120" }
end
expect("the marker moves to green (top right)") { soon.call { near.(marker.call, 100, 0) } }
expect("a write from outside dispatches nothing") do
  sleep 0.3
  changes.call == dragged + 4
end

# The eye dropper, with the browser's picker answering a colour.
js(%((() => { window.EyeDropper = class { open() { return Promise.resolve({ sRGBHex: "#12ab34" }); } }; return true; })()))
click %(#{root} [data-slot="kibo-ui-color-picker-eye-dropper"])
expect("the eye dropper takes the colour, opaque") { soon.call { value(shown_field.("css")) == "rgba(18, 171, 52, 100%)" } }
expect("and dispatches change with its hex") { soon.call { changes.call == dragged + 5 && last_change.call["hex"] == "#12AB34" } }
expect("the alpha slider is back at 100") { soon.call { attr(thumb.("alpha"), "aria-valuenow") == "100" } }
js(%((() => { window.EyeDropper = class { open() { return Promise.reject(new DOMException("The user canceled the selection.", "AbortError")); } }; return true; })()))
click %(#{root} [data-slot="kibo-ui-color-picker-eye-dropper"])
expect("a cancelled eye dropper changes nothing") do
  sleep 0.3
  value(shown_field.("css")) == "rgba(18, 171, 52, 100%)" && changes.call == dragged + 5
end
note("changes dispatched", changes.call)
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.kibo-ui-color-picker [data-slot="slider-thumb"]' ]
lengths = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const read = #{parts_that_move.to_json}.map((part) => getComputedStyle(document.querySelector(part)).transitionDuration);
      delete root.dataset.motion;
      return read;
    })()
  JS
end
expect("with motion reduced a slider's thumb changes colour at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.15s, 0.15s, 0.15s" ]
end
