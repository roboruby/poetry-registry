# frozen_string_literal: true

# The demo's pickers driven the way a person would. The inline picker: a
# press and a drag on the area and on the hue slider (the value moves, change
# fires on each move and commit once at the release), the hue slider by
# arrow keys, a hex typed into its field, the format menu switched to RGB, a
# swatch picked, the copy button. The popover picker opened from its
# trigger, its hidden form field following, and closed with Escape, focus
# back on the trigger. A colour name typed into the input. The
# opacity slider in its popover, and the banner's overlay following it. The
# label swatches by keyboard, and the preview badge following them. The OKLCH
# channel fields typed and stepped, and the "Outside sRGB" warning leaving
# once the colour fits. A value written by a script repaints with no event.
# Every state that follows an event is polled until it holds.

# Polls until the block holds or about three seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Holds only if the block stays true for most of a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 0.8
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

value_of = ->(id) { attr("##{id}", "data-community--reui-color-picker-value-value") }
focused_id = -> { js("document.activeElement ? document.activeElement.id : ''") }
events = ->(kind, id) { js(%(window.reuiColorEvents.filter((entry) => entry[0] === "#{kind}" && entry[1] === "#{id}").map((entry) => entry[2]))) }
# A point inside an element, as fractions of its box, in the window's pixels.
point = lambda do |selector, x, y|
  js(%((() => { const box = document.querySelector('#{selector}').getBoundingClientRect(); return [box.left + box.width * #{x}, box.top + box.height * #{y}]; })()))
end
# Scrolls an element to the middle of the window, then waits for the scroll.
bring = lambda do |selector|
  js(%(void document.querySelector('#{selector}').scrollIntoView({ block: "center" })))
  sleep 0.3
end
# The content of the popover a trigger controls.
panel_of = ->(trigger) { "##{attr(trigger, "aria-controls")}" }
open_panel = ->(panel) { js(%((() => { const element = document.querySelector('#{panel}'); return !!element && !element.hidden && element.hasAttribute("data-open"); })())) }
# A field of the shown format; opacity sits after every format's fields.
field = lambda do |scope, channel|
  return %(#{scope} [data-slot="reui-color-picker-fields"] [data-reui-color-picker-channel="alpha"]) if channel == "alpha"

  %(#{scope} [data-slot="reui-color-picker-fields-format"]:not([hidden]) [data-reui-color-picker-channel="#{channel}"])
end
shifted = lambda do |key|
  @page.keyboard.hold(:shift) { @page.keyboard.type(key) }
  sleep 0.2
end
# Replaces a field's text by typing, as a person would.
retype = lambda do |selector, text|
  focus selector
  js(%(void document.querySelector('#{selector}').select()))
  type text
end

js(<<~JS)
  void (() => {
    window.reuiColorEvents = [];
    for (const kind of ["change", "commit"]) {
      document.addEventListener(`community--reui-color-picker:${kind}`, (event) => window.reuiColorEvents.push([kind, event.target.id, event.detail.value]));
    }
  })()
JS

# --- the inline picker ---------------------------------------------------

fill = "reui-color-picker-fill"
area = %(##{fill} [data-slot="reui-color-picker-area"])
hue = %(##{fill} [data-slot="reui-color-picker-slider"][data-channel="hue"])
alpha = %(##{fill} [data-slot="reui-color-picker-slider"][data-channel="alpha"])
expect("the inline picker shows its value: hex 6366F1 at 100%") do
  value(field.("##{fill}", "hex")) == "6366F1" && value(field.("##{fill}", "alpha")) == "100%"
end
expect("the area is a named slider whose text names both channels and the colour") do
  attr(area, "role") == "slider" && attr(area, "aria-label") == "Color" &&
    attr(area, "aria-valuetext").to_s.start_with?("Saturation 59%, Brightness 95%, ")
end
expect("the hue and opacity sliders are named sliders") do
  attr(hue, "aria-label") == "Hue" && attr(hue, "aria-valuemax") == "360" && attr(alpha, "aria-label") == "Opacity" &&
    attr(alpha, "aria-valuetext") == "100%"
end
expect("the swatches are a listbox of options, none selected") do
  attr(%(##{fill} [data-slot="reui-color-picker-swatches"]), "role") == "listbox" &&
    count(%(##{fill} [role="option"])) == 8 && count(%(##{fill} [role="option"][aria-selected="true"])).zero?
end
expect("the eye dropper shows where the browser has one") do
  js(%("EyeDropper" in window)) == visible?(%(##{fill} [data-slot="reui-color-picker-eye-dropper"]))
end
expect("nothing is dispatched on load") { stays.call { js("window.reuiColorEvents.length").zero? } }

bring.call(area)
start = point.call(area, 0.25, 0.5)
@page.mouse.move(x: start[0], y: start[1])
@page.mouse.down
expect("a press on the area changes the value") { soon.call { value_of.(fill) != "#6366f1" } }
expect("and dispatches change, with no commit yet") { soon.call { events.(:change, fill).length == 1 && events.(:commit, fill).empty? } }
expect("the area's thumb sits under the pointer") do
  soon.call do
    thumb = point.call(%(##{fill} [data-slot="reui-color-picker-area-thumb"] > div), 0.5, 0.5)
    (thumb[0] - start[0]).abs < 2 && (thumb[1] - start[1]).abs < 2
  end
end
pressed = value_of.(fill)
finish = point.call(area, 0.8, 0.2)
@page.mouse.move(x: finish[0], y: finish[1], steps: 4)
expect("the drag carries the value with the pointer") { soon.call { value_of.(fill) != pressed && events.(:change, fill).length > 1 } }
@page.mouse.up
expect("the release commits once, with the dragged value") { soon.call { events.(:commit, fill) == [ value_of.(fill) ] } }
expect("the hex field follows the drag") { soon.call { value(field.("##{fill}", "hex")) == value_of.(fill).delete_prefix("#").upcase } }

before = events.(:change, fill).length
spot = point.call(hue, 0.5, 0.5)
@page.mouse.move(x: spot[0], y: spot[1])
@page.mouse.down
@page.mouse.up
expect("a press in the middle of the hue track sets hue 180") { soon.call { attr(hue, "aria-valuenow") == "180" } }
expect("and changes the value once more") { soon.call { events.(:change, fill).length == before + 1 } }

focus hue
press "ArrowRight"
expect("ArrowRight on the hue slider steps it to 181") { soon.call { attr(hue, "aria-valuenow") == "181" } }
shifted.call(:left)
expect("Shift+ArrowLeft steps it back ten, to 171") { soon.call { attr(hue, "aria-valuenow") == "171" } }
press "End"
expect("End takes it to 360") { soon.call { attr(hue, "aria-valuenow") == "360" } }

hex = field.("##{fill}", "hex")
retype.call(hex, "22c55e")
press "Enter"
expect("a hex typed into the field and Enter set the value") { soon.call { value_of.(fill) == "#22c55e" } }
expect("the field shows it in capitals") { soon.call { value(hex) == "22C55E" } }
expect("the green swatch is the selected option now") do
  soon.call { attr(%(##{fill} [role="option"][data-value="#22c55e"]), "aria-selected") == "true" }
end

format_trigger = %(##{fill} [data-reui-color-picker-format-trigger])
bring.call(format_trigger)
click format_trigger
menu = "##{attr(format_trigger, "aria-controls")}"
expect("the format menu opens with each format and the colour in it") do
  soon.call { visible?(menu) && text(%(#{menu} [data-reui-color-picker-format-text="rgb"])) == "34 197 94" }
end
click %(#{menu} [role="menuitemradio"][data-value="rgb"])
expect("picking RGB shows the red, green and blue fields") do
  soon.call do
    value(field.("##{fill}", "red")) == "34" && value(field.("##{fill}", "green")) == "197" &&
      value(field.("##{fill}", "blue")) == "94" && text(%(#{format_trigger} [data-reui-color-picker-format-label])) == "RGB"
  end
end
expect("the menu button is named by the format") { attr(format_trigger, "aria-label") == "Color format, RGB" }
expect("the menu closed") { soon.call { !visible?(menu) } }
red = field.("##{fill}", "red")
focus red
press "ArrowUp"
expect("ArrowUp in the red field steps it to 35") { soon.call { value(red) == "35" && value_of.(fill) == "#23c55e" } }

click %(##{fill} [role="option"][data-value="#ef4444"])
expect("a click on the red swatch picks it") do
  soon.call { value_of.(fill) == "#ef4444" && attr(%(##{fill} [role="option"][data-value="#ef4444"]), "aria-selected") == "true" }
end

js(%(void document.getElementById("#{fill}").setAttribute("data-community--reui-color-picker-value-value", "#3b82f6")))
settled = js("window.reuiColorEvents.length")
expect("a value written by a script repaints the fields") { soon.call { value(field.("##{fill}", "red")) == "59" } }
expect("and dispatches nothing") { stays.call { js("window.reuiColorEvents.length") == settled } }

copy = %(##{fill} [data-slot="reui-color-picker-copy"])
click copy
expect("the copy button shows its check and is named Copied") { soon.call { !attr(copy, "data-copied").nil? && attr(copy, "aria-label") == "Copied" } }
expect("and the status line says Copied") { soon.call { text(%(##{fill} [data-slot="reui-color-picker-status"])) == "Copied" } }
expect("a moment later it is a copy button again") { soon.call { attr(copy, "data-copied").nil? && attr(copy, "aria-label") == "Copy color" } }

# --- the popover picker ----------------------------------------------------

trigger = "#accent-color-popover-trigger"
expect("the trigger shows the value and its chip") do
  text(%(#{trigger} [data-slot="reui-color-picker-value"])) == "#0EA5E9" &&
    attr(%(#{trigger} [data-slot="reui-color-picker-swatch"] rect), "fill") == "rgb(14 165 233)"
end
expect("the trigger is named by its label and its own text") do
  attr(trigger, "aria-labelledby") == "accent-color-field-label accent-color-popover-trigger"
end
bring.call(trigger)
click trigger
panel = panel_of.(trigger)
expect("a click on the trigger opens the popover") { soon.call { open_panel.(panel) } }
expect("focus moves into it") { soon.call { js(%(document.querySelector('#{panel}').contains(document.activeElement))) } }
accent_area = %(#{panel} [data-slot="reui-color-picker-area"])
focus accent_area
press "ArrowDown"
expect("ArrowDown on the area in the popover darkens the value") { soon.call { value_of.("accent-color") != "#0ea5e9" } }
expect("and the trigger's text follows") { soon.call { text(%(#{trigger} [data-slot="reui-color-picker-value"])) == value_of.("accent-color").upcase } }
expect("and the hidden form field carries it") { soon.call { value('#accent-color input[name="accent_color"]') == value_of.("accent-color") } }
press "Escape"
expect("Escape closes the popover") { soon.call { !open_panel.(panel) } }
expect("and focus returns to the trigger") { soon.call { focused_id.call == trigger.delete_prefix("#") } }

# --- the colour input -----------------------------------------------------

text_field = "#canvas-background-input"
expect("the input shows the value in capitals") { value(text_field) == "#F8FAFC" }
retype.call(text_field, "tomato")
press "Enter"
expect("a colour name typed and Enter set the value") { soon.call { value_of.("canvas-background") == "#ff6347" } }
expect("the input shows it as hex") { soon.call { value(text_field) == "#FF6347" } }
retype.call(text_field, "not a colour")
press "Tab"
expect("text that is no colour is dropped and the value restored") { soon.call { value(text_field) == "#FF6347" && value_of.("canvas-background") == "#ff6347" } }

# --- opacity ----------------------------------------------------------------

overlay_trigger = "#banner-overlay-popover-trigger"
overlay = '[data-reui-color-picker-for="banner-overlay"]'
expect("the opacity picker writes rgb with its alpha") { text(%(#{overlay_trigger} [data-slot="reui-color-picker-value"])) == "rgb(15 23 42 / 0.55)" }
bring.call(overlay_trigger)
click overlay_trigger
overlay_panel = panel_of.(overlay_trigger)
expect("its popover opens with an opacity slider at 55%") do
  soon.call { open_panel.(overlay_panel) && attr(%(#{overlay_panel} [data-channel="alpha"]), "aria-valuetext") == "55%" }
end
opacity = %(#{overlay_panel} [data-slot="reui-color-picker-slider"][data-channel="alpha"])
focus opacity
press "Home"
expect("Home on the opacity slider clears the overlay") { soon.call { value_of.("banner-overlay") == "rgb(15 23 42 / 0)" } }
expect("and the banner's overlay follows") do
  soon.call { js(%(document.querySelector('#{overlay}').style.getPropertyValue("--reui-color-picker-value"))) == "rgb(15 23 42 / 0)" }
end
press "ArrowRight"
press "ArrowRight"
expect("two ArrowRights raise it to 2%") { soon.call { value_of.("banner-overlay") == "rgb(15 23 42 / 0.02)" } }
expect("the opacity field shows 2%") { soon.call { value(field.(overlay_panel, "alpha")) == "2%" } }
press "Escape"
expect("Escape closes it, focus back on its trigger") do
  soon.call { !open_panel.(overlay_panel) && focused_id.call == overlay_trigger.delete_prefix("#") }
end

# --- preset swatches --------------------------------------------------------

label_list = '#label-color-picker [data-slot="reui-color-picker-swatches"]'
badge = '[data-reui-color-picker-for="label-color-picker"]'
expect("violet is the selected swatch, its check showing") do
  attr(%(#{label_list} [data-value="#8b5cf6"]), "aria-selected") == "true" &&
    visible?(%(#{label_list} [data-value="#8b5cf6"] > svg:last-child)) && !visible?(%(#{label_list} [data-value="#ef4444"] > svg:last-child))
end
expect("the trigger shows the plus, not a chip, while a preset is chosen") do
  visible?("#label-color-picker-popover-trigger svg") && !visible?('#label-color-picker-popover-trigger [data-slot="reui-color-picker-swatch"]')
end
bring.call(label_list)
focus label_list
expect("focus on the list puts the keyboard on the selected swatch") do
  soon.call { attr(label_list, "aria-activedescendant") == attr(%(#{label_list} [data-value="#8b5cf6"]), "id") }
end
press "ArrowRight"
expect("ArrowRight moves to pink, choosing nothing") do
  soon.call { attr(label_list, "aria-activedescendant") == attr(%(#{label_list} [data-value="#ec4899"]), "id") } &&
    value_of.("label-color-picker") == "#8b5cf6"
end
press "Enter"
expect("Enter picks pink") { soon.call { value_of.("label-color-picker") == "#ec4899" } }
expect("the preview badge follows, white text on pink") do
  soon.call do
    js(%(document.querySelector('#{badge}').style.getPropertyValue("--reui-color-picker-value"))) == "rgb(236 72 153)" &&
      js(%(document.querySelector('#{badge}').style.getPropertyValue("--reui-color-picker-foreground"))) == "#ffffff"
  end
end
press "Home"
@page.keyboard.type(:space)
expect("Home and Space pick red") { soon.call { value_of.("label-color-picker") == "#ef4444" } }

# --- the OKLCH theme token ---------------------------------------------------

token = "#primary-color"
warning = %([data-reui-color-picker-for="primary-color"] [data-slot="reui-badge"]:last-child)
expect("the OKLCH fields show lightness, chroma and hue") do
  value(%(#{token} [data-reui-color-picker-channel="lightness"])) == "62.3" &&
    value(%(#{token} [data-reui-color-picker-channel="chroma"])) == "0.214" &&
    value(%(#{token} [data-reui-color-picker-channel="hue"])) == "259.8"
end
expect("each number field is a spin button") { attr(%(#{token} [data-reui-color-picker-channel="chroma"]), "role") == "spinbutton" }
expect("the colour is past sRGB, so the warning shows") { visible?(warning) }
expect("the CSS variable reads the value as given") { value(%([data-reui-color-picker-text][data-reui-color-picker-for="primary-color"])) == "--primary: oklch(62.3% 0.214 259.815);" }
chroma = %(#{token} [data-reui-color-picker-channel="chroma"])
bring.call(chroma)
retype.call(chroma, "0.05")
press "Enter"
expect("a chroma of 0.05 typed sets the value in OKLCH") { soon.call { value_of.("primary-color") == "oklch(62.3% 0.05 259.815)" } }
expect("the chroma slider follows") { soon.call { attr(%(#{token} [data-channel="chroma"]), "aria-valuenow") == "0.05" } }
expect("the colour fits sRGB now, so the warning leaves") { soon.call { !visible?(warning) } }
expect("the CSS variable's text follows") { soon.call { value(%([data-reui-color-picker-text][data-reui-color-picker-for="primary-color"])) == "--primary: oklch(62.3% 0.05 259.815);" } }
lightness = %(#{token} [data-reui-color-picker-channel="lightness"])
focus lightness
press "ArrowUp"
expect("ArrowUp in the lightness field steps it a whole unit, to 63, as the original") do
  soon.call { value(lightness) == "63" && value_of.("primary-color").start_with?("oklch(63% ") }
end
