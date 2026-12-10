# frozen_string_literal: true

# The demo's first picker (background), driven the way a person would:
# open it, type a colour that is not one yet and then a full hex, click
# the plane, move the hue with the keyboard, choose a preset, close it
# with Escape, and reset the form.
trigger = "[data-cult-ui-color-picker-trigger]"
label = '[data-slot="cult-ui-color-picker-text"]'
field = 'input[name="scheme[background]"]'
panel = '[data-slot="popover-content"][data-open]'
input = "#{panel} [data-cult-ui-color-picker-input]"
hue = "#{panel} [data-slot=\"cult-ui-color-picker-hue\"]"
plane = "#{panel} [data-slot=\"cult-ui-color-picker-plane\"]"
handle = "#{panel} [data-slot=\"cult-ui-color-picker-handle\"]"
preset = ->(hex) { %(#{panel} [data-cult-ui-color-picker-preset="#{hex}"]) }
swatch = %([data-slot="cult-ui-color-picker"] [data-slot="cult-ui-color-picker-swatch"])
painted = ->(selector) { js(%(getComputedStyle(document.querySelector('#{selector}')).backgroundColor)) }
changes = -> { js("window.probeChanges") }
replace = lambda do |words|
  js(%(document.querySelector('#{input}').select()))
  type(words)
end

js(<<~JS.tr("\n", " "))
  (() => {
    window.probeChanges = [];
    document.addEventListener("community--cult-ui-color-picker:change", (event) => window.probeChanges.push(event.detail));
    return true;
  })()
JS

expect("the trigger shows the scheme's colour as rounded hsl") { text(label) == "hsl(0, 0%, 100%)" }
expect("the hidden input carries it with one decimal") { value(field) == "hsl(0.0, 0.0%, 100.0%)" }
expect("the trigger's swatch is painted white") { painted.call(swatch) == "rgb(255, 255, 255)" }
expect("nineteen pickers, each with its hidden input") { js("document.querySelectorAll('input[name^=\"scheme[\"]').length") == 19 }

click trigger
expect("the trigger opens the panel") { visible?(panel) && attr(trigger, "aria-expanded") == "true" }
expect("focus moves into the panel, onto the hue slider") { js(%(document.activeElement.matches('[data-slot="cult-ui-color-picker-hue"]'))) }
expect("the panel is 240 px wide and opens under the trigger") do
  js(%((() => { const box = document.querySelector('#{panel}').getBoundingClientRect(); const anchor = document.querySelector('#{trigger}').getBoundingClientRect(); return Math.round(box.width) === 240 && box.top >= anchor.bottom; })()))
end
expect("the handle sits at the plane's top left (s 0%, l 100%)") do
  js(%((() => { const plane = document.querySelector('#{plane}').getBoundingClientRect(); const knob = document.querySelector('#{handle}').getBoundingClientRect(); return Math.abs(knob.left - plane.left) < 1 && Math.abs(knob.top - plane.top) < 1; })()))
end
shot "open"

replace.call("#12")
expect("text that is no colour yet shows in the trigger") { text(label) == "#12" }
expect("and changes nothing else") { changes.call.empty? && value(field) == "hsl(0.0, 0.0%, 100.0%)" && painted.call(swatch) == "rgb(255, 255, 255)" }

replace.call("#ff9500")
expect("a full hex applies, upper-cased, in the trigger and the field") { text(label) == "#FF9500" && value(input) == "#FF9500" }
expect("the swatch follows") { painted.call(swatch) == "rgb(255, 149, 0)" }
expect("the change event carries hsl and hex") do
  last = changes.call.last
  last && last["value"] == "hsl(35.0, 100.0%, 50.0%)" && last["hex"] == "#ff9500"
end
expect("the hidden input follows") { value(field) == "hsl(35.0, 100.0%, 50.0%)" }
expect("the orange preset shows its check, and only it") do
  attr(preset.call("#FF9500"), "aria-pressed") == "true" && visible?("#{preset.call("#FF9500")} svg") &&
    js(%(document.querySelectorAll('#{panel} [aria-pressed="true"]').length)) == 1
end
expect("the slider and the plane move to the hue") { value(hue) == "35" && painted.call(plane).include?("rgb(255, 149, 0)") }
shot "orange"

replace.call("hsl(200, 50%, 40%)")
expect("an hsl text applies too") { text(label) == "hsl(200, 50%, 40%)" && value(field) == "hsl(200.0, 50.0%, 40.0%)" && value(hue) == "200" }
expect("the check leaves the preset") { js(%(document.querySelectorAll('#{panel} [aria-pressed="true"]').length)).zero? }

click plane
expect("a click in the plane's middle sets s 50% and l 50%") { text(label) == "hsl(200, 50%, 50%)" && value(field) == "hsl(200.0, 50.0%, 50.0%)" }
expect("the handle moves to the click") do
  js(%((() => { const plane = document.querySelector('#{plane}').getBoundingClientRect(); const knob = document.querySelector('#{handle}').getBoundingClientRect(); return Math.abs(knob.left - (plane.left + plane.width / 2)) < 2 && Math.abs(knob.top - (plane.top + plane.height / 2)) < 2; })()))
end
expect("the field shows the new colour") { value(input) == "hsl(200, 50%, 50%)" }

focus hue
press "ArrowRight"
press "ArrowRight"
expect("the arrow keys move the hue") { value(hue) == "202" && text(label) == "hsl(202, 50%, 50%)" && value(field) == "hsl(202.0, 50.0%, 50.0%)" }

click preset.call("#5856D6")
expect("a preset applies itself and shows its check") { text(label) == "#5856D6" && attr(preset.call("#5856D6"), "aria-pressed") == "true" }
expect("a preset is a named button") { attr(preset.call("#5856D6"), "aria-label") == "#5856D6" }

press "Escape"
expect("Escape closes the panel and returns focus to the trigger") do
  !visible?(panel) && js(%(document.activeElement.matches('#{trigger}')))
end
expect("the closed trigger keeps the colour") { text(label) == "#5856D6" }

click text: "Reset Colors"
wait 0.3
expect("resetting the form returns the picker to its first colour") { text(label) == "hsl(0, 0%, 100%)" && value(field) == "hsl(0.0, 0.0%, 100.0%)" }
note("every change the picker dispatched", changes.call.map { _1["value"] })
