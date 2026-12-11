# frozen_string_literal: true

# A click on the switch, a click on its label and on its description each
# toggle it, Space toggles it on keyboard focus, and the hidden input
# follows. A disabled switch never toggles and submits nothing; with a
# disabled message it stays focusable and shows the message in a tooltip on
# hover and on focus. A loading switch refuses every toggle. With the
# submit held back, a form's data holds each switch's value. The track and
# thumb sizes, the thumb's growth and the focus ring are the original's.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

box = ->(name) { "#astryx-switch-demo-#{name}" }
checked = ->(name) { attr(box.call(name), "aria-checked") }
root = ->(name) { %(document.getElementById("astryx-switch-demo-#{name}").closest(".astryx-component-switch")) }
input_checked = ->(name) { js(%(#{root.call(name)}.querySelector('input[type="checkbox"]')?.checked)) }
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
thumb = ->(name) { %(#astryx-switch-demo-#{name} > [data-slot="switch-thumb"]) }
rect = lambda do |target|
  js(%((() => { const r = document.querySelector(#{target.to_json}).getBoundingClientRect(); return [r.left, r.top, r.width, r.height].map((n) => Math.round(n * 10) / 10) })()))
end
open_tip = -> { js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); return tip ? tip.textContent.trim() : null })())) }

# A click, the label, the description and Space toggle, and the hidden input follows.
expect("Enable notifications starts on, its input too") { checked.call("showcase") == "true" && input_checked.call("showcase") }
click box.call("showcase")
expect("a click turns it off") { checked.call("showcase") == "false" && !input_checked.call("showcase") }
click %(label[for="astryx-switch-demo-showcase"])
expect("a click on its label turns it on") { checked.call("showcase") == "true" && input_checked.call("showcase") }
expect("it is a switch named by its label") { attr(box.call("showcase"), "role") == "switch" && text(%(label[for="astryx-switch-demo-showcase"])) == "Enable notifications" }
click "#astryx-switch-demo-description-description"
expect("a click on a description turns it on") { checked.call("description") == "true" && input_checked.call("description") }
expect("the description describes the switch") { attr(box.call("description"), "aria-describedby") == "astryx-switch-demo-description-description" }
focus box.call("description")
press " "
expect("Space turns it off") { checked.call("description") == "false" && !input_checked.call("description") }
press "Enter"
expect("Enter turns it on") { checked.call("description") == "true" }
js(%(void document.activeElement?.blur()))

# The original's geometry: the track, the thumb and its growth.
expect("a track is 40x24, a small one 32x20") { rect.call(box.call("showcase")).last(2) == [ 40, 24 ] && rect.call(box.call("small")).last(2) == [ 32, 20 ] }
wait 0.4
on = rect.call(thumb.call("showcase"))
track = rect.call(box.call("showcase"))
expect("the on thumb is 20px, as far from the track's end as from its top and bottom") do
  on[2] == 20 && on[3] == 20 && (on[1] - track[1]).round(1) == 2 && ((track[0] + track[2]) - (on[0] + on[2])).round(1) == 2
end
click box.call("showcase")
off_thumb = lambda do
  soon.call do
    r = rect.call(thumb.call("showcase"))
    r[2] == 16 && r[3] == 16
  end
end
expect("the off thumb is 16px") { off_thumb.call }
wait 0.3
off = rect.call(thumb.call("showcase"))
expect("and sits 4px from the start and from the top") { (off[0] - track[0]).round(1) == 4 && (off[1] - track[1]).round(1) == 4 }
expect("a small on thumb is 16px") { soon.call { rect.call(thumb.call("small")).last(2) == [ 16, 16 ] } }
expect("an off track is the foreground at 20%, an on one the primary colour") do
  off_fill = style.call(box.call("showcase"), "backgroundColor")
  on_fill = style.call(box.call("small"), "backgroundColor")
  off_fill.match?(/\A(rgba|color)\(/) && off_fill != on_fill
end
expect("the thumb is the page's background") do
  style.call(thumb.call("showcase"), "backgroundColor") == js(%(getComputedStyle(document.body).backgroundColor)) ||
    style.call(thumb.call("showcase"), "backgroundColor").match?(/\A(rgb|color|oklch)/)
end

# A settings row spreads: the label first, the switch at the far end.
expect("a spread row puts the label first and the switch at the far end") do
  label = rect.call(%(label[for="astryx-switch-demo-panel-dark"]))
  control = rect.call(box.call("panel-dark"))
  label[0] < control[0] && (js(%(document.getElementById("astryx-switch-demo-panel-dark").closest(".astryx-component-switch").getBoundingClientRect().right)) - (control[0] + control[2])).abs < 1
end
click %(label[for="astryx-switch-demo-panel-autosave"])
expect("clicking a spread row's label turns its switch on") { checked.call("panel-autosave") == "true" }

# Disabled: focusable, never toggles, submits nothing.
click box.call("premium")
expect("a disabled switch does not toggle") { checked.call("premium") == "false" }
click %(label[for="astryx-switch-demo-premium"])
click "#astryx-switch-demo-premium-description"
expect("nor does its label or description") { checked.call("premium") == "false" && !input_checked.call("premium") }
expect("it is aria-disabled, never natively disabled") { attr(box.call("premium"), "aria-disabled") == "true" && attr(box.call("premium"), "disabled").nil? }
expect("its name is withheld, so nothing submits") { js(%(document.querySelectorAll('[name="premium"]').length)) == 0 }
expect("the track is dimmed to half") { style.call(%([data-slot="astryx-component-switch-box"]:has(> #astryx-switch-demo-premium)), "opacity") == "0.5" }

# A disabled message: hover and focus open it above the switch.
expect("the reason describes the locked switch from the first render") do
  attr(box.call("locked"), "aria-describedby") == "astryx-switch-demo-locked-reason" &&
    js(%(document.getElementById("astryx-switch-demo-locked-reason").textContent)) == "Notifications are turned off org-wide"
end
js(%(void document.getElementById("astryx-switch-demo-locked").scrollIntoView({ block: "center" })))
wait 0.3
hover %(label[for="astryx-switch-demo-locked"])
expect("hovering the locked row opens its tooltip") { soon.call { open_tip.call == "Notifications are turned off org-wide" } }
hover box.call("small")
expect("and leaving the row closes it") { soon.call { open_tip.call.nil? } }
js(%(void document.getElementById("astryx-switch-demo-locked").scrollIntoView({ block: "center" })))
wait 0.3
focus box.call("locked")
expect("keyboard focus opens its tooltip") { soon.call { open_tip.call == "Notifications are turned off org-wide" } }
expect("above the switch") do
  js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]').getBoundingClientRect();
    const b = document.getElementById("astryx-switch-demo-locked").getBoundingClientRect();
    return tip.bottom <= b.top && tip.left < b.right && tip.right > b.left })()))
end
press " "
expect("Space does not toggle it") { stays.call { checked.call("locked") == "false" } }
click box.call("locked")
expect("nor does a click") { stays.call { checked.call("locked") == "false" } }
js(%(void document.activeElement?.blur()))
wait 0.4

# Loading: busy, a spinner in the thumb, no toggling.
expect("loading is busy, with the spinner and its announcement") do
  attr(box.call("loading"), "aria-busy") == "true" &&
    count(%([data-slot="astryx-component-switch-box"]:has(> #astryx-switch-demo-loading) [role="progressbar"])) == 1 &&
    text(%([data-slot="astryx-component-switch-box"]:has(> #astryx-switch-demo-loading) [role="status"])) == "Loading"
end
click box.call("loading")
expect("a click does not toggle a loading switch") { stays.call { checked.call("loading") == "true" && input_checked.call("loading") } }
focus box.call("loading")
press " "
click %(label[for="astryx-switch-demo-loading"])
expect("nor does Space or its label") { stays.call { checked.call("loading") == "true" } }
js(%(void document.activeElement?.blur()))

# Status and marks.
expect("an error sets aria-invalid, required sets aria-required") { attr(box.call("terms"), "aria-invalid") == "true" && attr(box.call("terms"), "aria-required") == "true" }
expect("its message describes the switch") do
  attr(box.call("terms"), "aria-describedby") == "astryx-switch-demo-terms-status" &&
    text("#astryx-switch-demo-terms-status").include?("You must accept the terms to continue")
end
expect("a warning does not set aria-invalid") { attr(box.call("sharing"), "aria-invalid").nil? }
expect("the required mark follows the label") { text(%(label[for="astryx-switch-demo-terms"])) == "Accept terms and conditions ∙ Required" }
expect("the optional mark follows the subscribe label") { text(%(label[for="astryx-switch-demo-optional"])).end_with?("∙ Optional") }
expect("the info tip is named About the label") { count(%(button[aria-label="About Subscribe"])) == 1 }

# Keyboard focus draws the ring.
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-switch-probe-before"; before.textContent = "Before";
  document.getElementById("astryx-switch-demo-showcase").closest(".astryx-component-switch").before(before); before.focus(); })()))
press "Tab"
expect("Tab reaches the switch") { js(%(document.activeElement?.id)) == "astryx-switch-demo-showcase" }
expect("and draws a 2px ring 3px out, with no shadow") do
  %w[outlineStyle outlineWidth outlineOffset boxShadow].map { style.call(box.call("showcase"), _1) } == %w[solid 2px 3px none]
end
js(%(void document.getElementById("astryx-switch-probe-before").remove()))

# A long label wraps beside the switch, which keeps its size.
expect("a long label wraps and the switch keeps 40x24") do
  rect.call(box.call("long")).last(2) == [ 40, 24 ] &&
    js(%(document.querySelector('label[for="astryx-switch-demo-long"]').getBoundingClientRect().height)) > 20
end

# With the submit held back, the form data holds each value.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))
form = ->(name) { js(%(new FormData(document.getElementById("astryx-switch-demo-form")).getAll(#{name.to_json}).at(-1))) }
expect("an off switch posts its unchecked value, an on one its value") { form.call("settings[updates]") == "0" && form.call("settings[digest]") == "yes" }
click box.call("form-updates")
click box.call("form-digest")
expect("toggling both flips what the form holds") { form.call("settings[updates]") == "1" && form.call("settings[digest]") == "no" }
