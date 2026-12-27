# Channel mode: one channel of the colour edited as a number.
field = ->(label) { %(Array.from(document.querySelectorAll('.react-aria-css-form')).find((f) => f.querySelector('label') && f.querySelector('label').textContent.trim() === #{label.to_json})) }
input = ->(label) { js(%(#{field.(label)}.querySelector('input:not([type="hidden"])').value)) }
held = ->(label) { js(%(#{field.(label)}.querySelector('input[type="hidden"]').value)) }
focus_on = ->(label) { js(%((() => { #{field.(label)}.querySelector('input:not([type="hidden"])').focus(); return true })())) }
retype = ->(label, text) { js(%((() => { const i = #{field.(label)}.querySelector('input:not([type="hidden"])'); i.focus(); i.select(); return true })())); type text }
js(%((() => { window.__changes = []; document.addEventListener("community--react-aria-css-colorfield:change", (e) => window.__changes.push(e.detail)); return true })()))

expect("the hue field shows the colour's hue in degrees") { input.("Hue") == "300°" && held.("Hue") == "#7F007F" }
expect("the hidden field carries the name, the visible input none") { js(%(#{field.("Hue")}.querySelector('input[type="hidden"]').name)) == "hue_color" && js(%(#{field.("Hue")}.querySelector('input:not([type="hidden"])').name)) == "" }
focus_on.("Hue")
press "ArrowUp"
expect("ArrowUp steps the hue by one degree and keeps the rest of the colour") { input.("Hue") == "301°" && held.("Hue") == "#7F007D" && js("window.__changes.at(-1)") == { "value" => "#7F007D", "channel" => 301 } }
retype.("Hue", "120")
press "Enter"
expect("a typed hue commits on Enter") { input.("Hue") == "120°" && held.("Hue") == "#007F00" }
retype.("Hue", "400°")
press "Tab"
expect("blur clamps it to the range") { input.("Hue") == "360°" && held.("Hue") == "#7F0000" }
retype.("Hue", "x")
expect("letters are not taken") { input.("Hue") == "" || input.("Hue") == "360°" }
focus_on.("Hue")
press "Home"
expect("Home goes to 0°") { input.("Hue") == "0°" }
press "End"
expect("End goes to 360°") { input.("Hue") == "360°" }

expect("the opacity field shows the alpha as a percentage") { input.("Opacity") == "50%" && held.("Opacity") == "#7F007F80" }
focus_on.("Opacity")
press "ArrowDown"
expect("ArrowDown takes a percent off") { input.("Opacity") == "49%" && held.("Opacity") == "#7F007F7D" }
press "End"
expect("End makes it opaque, and the colour drops its alpha pair") { input.("Opacity") == "100%" && held.("Opacity") == "#7F007F" }

focus_on.("Color")
press "ArrowUp"
expect("a hex field still steps the hex number") { input.("Color") == "#7F0080" }
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.community-react-aria-css-colorfield [data-slot="input"]' ]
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
expect("with motion reduced a field's edge changes at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.2s" ]
end
