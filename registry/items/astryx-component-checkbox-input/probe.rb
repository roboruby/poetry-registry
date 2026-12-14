# frozen_string_literal: true

# A click, Space, the label and the description each toggle a checkbox,
# and its hidden input follows. A disabled checkbox never toggles and
# submits nothing; with a disabled message it stays focusable and shows
# the message in a tooltip on focus. Read-only and loading refuse every
# toggle. Indeterminate reports "mixed" and its first toggle shows the
# check; the select-all box fans out and re-derives. An error sets
# aria-invalid and its message describes the checkbox. Keyboard focus
# draws the ring, and the boxes are 24px, 20px small.
box = ->(name) { "#astryx-checkbox-input-demo-#{name}" }
checked = ->(name) { attr(box.call(name), "aria-checked") }
input_checked = ->(name) { js(%(document.getElementById(#{"astryx-checkbox-input-demo-#{name}-input".to_json}).checked)) }
shown = lambda do |name, part|
  js(%(getComputedStyle(document.querySelector(#{box.call(name).to_json}).parentElement.querySelector('[data-slot="astryx-component-checkbox-input-marks"] > #{part}')).display))
end
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }

# A click and Space toggle, and the hidden input follows.
expect("Unchecked starts unchecked, its input too") { checked.call("marketing") == "false" && !input_checked.call("marketing") }
click box.call("marketing")
expect("a click checks it") { checked.call("marketing") == "true" }
expect("and its hidden input follows") { input_checked.call("marketing") }
expect("the check shows, the bar does not") { shown.call("marketing", "svg") == "block" && shown.call("marketing", "span") == "none" }
focus box.call("marketing")
press " "
expect("Space unchecks it") { checked.call("marketing") == "false" && !input_checked.call("marketing") }
expect("and the check goes") { shown.call("marketing", "svg") == "none" }

# The label and the description are click targets.
click %(label[for="astryx-checkbox-input-demo-unchecked"])
expect("a click on the label checks its box") { checked.call("unchecked") == "true" }
click "#astryx-checkbox-input-demo-unchecked-description"
expect("a click on the description unchecks it") { checked.call("unchecked") == "false" }
expect("the description describes the checkbox") { attr(box.call("unchecked"), "aria-describedby") == "astryx-checkbox-input-demo-unchecked-description" }

# Disabled: focusable, never toggles, submits nothing.
click box.call("disabled")
expect("a disabled checkbox does not toggle") { checked.call("disabled") == "false" }
click %(label[for="astryx-checkbox-input-demo-disabled"])
expect("nor does its label") { checked.call("disabled") == "false" }
expect("it is aria-disabled, never natively disabled") { attr(box.call("disabled"), "aria-disabled") == "true" && attr(box.call("disabled"), "disabled").nil? }
expect("and its name is withheld, so nothing submits") { js(%(document.querySelectorAll('[name="disabled_setting"]').length)) == 0 }

# A disabled message: focusable, its tooltip opens on focus.
expect("the reason describes the locked checkbox from the first render") do
  attr(box.call("locked"), "aria-describedby") == "astryx-checkbox-input-demo-locked-reason" &&
    js(%(document.getElementById("astryx-checkbox-input-demo-locked-reason").textContent)) == "Terms are managed by your administrator"
end
open_tip = -> { js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); return tip ? tip.textContent.trim() : null })())) }
hover %(label[for="astryx-checkbox-input-demo-locked"])
wait 0.6
expect("hovering the locked row's label opens its tooltip") { open_tip.call == "Terms are managed by your administrator" }
hover box.call("small")
wait 0.7
expect("and leaving the row closes it") { open_tip.call.nil? }
# Poetry's tooltip closes on any scroll, and a focus below the fold
# scrolls the page: bring the row into view first.
js(%(void document.getElementById("astryx-checkbox-input-demo-locked").scrollIntoView({ block: "center" })))
wait 0.3
focus box.call("locked")
wait 0.3
expect("the locked checkbox takes focus") { js(%(document.activeElement?.id)) == "astryx-checkbox-input-demo-locked" }
expect("and its tooltip shows the reason") do
  js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); return tip ? tip.textContent.trim() : null })())) ==
    "Terms are managed by your administrator"
end
expect("above the box") do
  js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]').getBoundingClientRect();
    const b = document.getElementById("astryx-checkbox-input-demo-locked").getBoundingClientRect();
    return tip.bottom <= b.top && tip.left < b.right && tip.right > b.left })()))
end
press " "
expect("Space does not toggle it") { checked.call("locked") == "true" }
click box.call("locked")
expect("nor does a click") { checked.call("locked") == "true" }
js(%(void document.activeElement?.blur()))
wait 0.4

# Read-only and loading refuse every toggle.
expect("read-only says so") { attr(box.call("read-only"), "aria-readonly") == "true" }
click box.call("read-only")
expect("a click does not toggle a read-only checkbox") { checked.call("read-only") == "true" && input_checked.call("read-only") }
focus box.call("read-only")
press " "
expect("nor does Space") { checked.call("read-only") == "true" }
click %(label[for="astryx-checkbox-input-demo-read-only"])
click "#astryx-checkbox-input-demo-read-only-description"
expect("nor its label or description") { checked.call("read-only") == "true" }
expect("and it keeps full strength") { style.(%([data-slot="astryx-component-checkbox-input-box"]:has(> #astryx-checkbox-input-demo-read-only)), "opacity") == "1" }
expect("width: 288 sizes the whole field") { js(%(document.getElementById("astryx-checkbox-input-demo-read-only").closest(".astryx-component-checkbox-input").getBoundingClientRect().width)) == 288 }

expect("loading is busy, with the spinner over the box") do
  attr(box.call("loading"), "aria-busy") == "true" &&
    count(%([data-slot="astryx-component-checkbox-input-box"]:has(> #astryx-checkbox-input-demo-loading) [role="progressbar"])) == 1
end
click box.call("loading")
expect("a click does not toggle a loading checkbox") { checked.call("loading") == "true" }

# Indeterminate, and the select-all box.
expect("indeterminate reports mixed") { checked.call("indeterminate") == "mixed" }
expect("with the bar, not the check") { shown.call("indeterminate", "span") == "block" && shown.call("indeterminate", "svg") == "none" }
click box.call("indeterminate")
expect("its first toggle checks it") { checked.call("indeterminate") == "true" }
expect("and the check replaces the bar") { shown.call("indeterminate", "svg") == "block" && shown.call("indeterminate", "span") == "none" }

rest = style.(box.call("push"), "backgroundColor")
hover %(label[for="astryx-checkbox-input-demo-push"])
expect("hovering a row's label tints its box") { style.(box.call("push"), "backgroundColor") != rest }
expect("under a fine pointer the hit area is the box itself") do
  js(%(((s) => [s.top, s.right, s.bottom, s.left].join(" "))(getComputedStyle(document.querySelector(#{box.call("push").to_json}), "::after")))) == "0px 0px 0px 0px"
end
expect("select all starts mixed over two of four") { checked.call("all") == "mixed" }
click box.call("all")
expect("checking it checks every channel") { checked.call("all") == "true" && %w[email push sms slack].all? { checked.call(_1) == "true" } }
expect("and their inputs") { %w[email push sms slack].all? { input_checked.call(_1) } }
click box.call("push")
expect("unchecking one makes select all mixed again") { checked.call("all") == "mixed" }

# Status.
expect("an error sets aria-invalid") { attr(box.call("error"), "aria-invalid") == "true" }
expect("and its message describes the checkbox after the description") do
  attr(box.call("error"), "aria-describedby") == "astryx-checkbox-input-demo-error-description astryx-checkbox-input-demo-error-status" &&
    text("#astryx-checkbox-input-demo-error-status").include?("You must accept the terms to continue")
end
expect("a warning does not") { attr(box.call("warning"), "aria-invalid").nil? }

# The marks, the sizes and the ring.
expect("the required mark follows the label") { text(%(label[for="astryx-checkbox-input-demo-privacy"])) == "I agree to the privacy policy ∙ Required" }
expect("and sets aria-required") { attr(box.call("privacy"), "aria-required") == "true" }
expect("the optional mark follows the subscribe label") { text(%(label[for="astryx-checkbox-input-demo-subscribe"])).end_with?("∙ Optional") }
expect("a box is 24px, a small one 20px") { [ style.(box.call("notifications"), "width"), style.(box.call("small"), "width") ] == %w[24px 20px] }
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-checkbox-input-probe-before"; before.textContent = "Before";
  const target = document.getElementById("astryx-checkbox-input-demo-notifications"); target.closest(".astryx-component-checkbox-input").before(before); before.focus(); })()))
press "Tab"
expect("Tab reaches the checkbox") { js(%(document.activeElement?.id)) == "astryx-checkbox-input-demo-notifications" }
expect("and draws a 2px ring 3px out, with no shadow") do
  %w[outlineStyle outlineWidth outlineOffset boxShadow].map { style.(box.call("notifications"), _1) } == %w[solid 2px 3px none]
end
js(%(void document.getElementById("astryx-checkbox-input-probe-before").remove()))

# A group sharing name: "topics[]" posts topics[]=value for each checked box and nothing for an unchecked one.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))
topics = -> { js(%(new FormData(document.getElementById("astryx-checkbox-input-demo-topics-form")).getAll("topics[]").join(","))) }
expect("a group posts topics[]=value for each checked box and nothing for the unchecked one") { topics.call == "design,research" }
click box.call("topic-engineering")
expect("checking another adds its value") { topics.call == "design,engineering,research" }
click box.call("topic-design")
expect("unchecking one drops it, with no 0 posted") { topics.call == "engineering,research" }

# A status a host's script sets: writing the root's two values shows the
# message box, marks the checkbox invalid and describes it by the message;
# writing "" takes all of it away. (The original's checkbox draws no edge of
# its own for an error: its signal is aria-invalid and the message.)
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  loop do
    return true if check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
end
live = "#astryx-checkbox-input-demo-live"
root = %(document.querySelector(#{live.to_json}).closest(".astryx-component-checkbox-input"))
write = ->(status, message) { js(%(void (() => { const r = #{root}; r.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json}); r.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json}) })())) }
status_box = %(#{root}.querySelector(":scope > [data-slot='astryx-component-field-status']"))
js(%(void document.querySelector(#{live.to_json}).scrollIntoView({ block: "center" })))
expect("a live checkbox starts valid, with no message box") do
  attr(live, "aria-invalid").nil? && attr(live, "aria-describedby").nil? && js(%(#{status_box} === null))
end
write.call("error", "You must accept the terms to continue")
expect("an error written on the root shows its message box") do
  soon.call { js(%(#{status_box}?.textContent.includes("You must accept the terms to continue") === true)) }
end
expect("the checkbox is aria-invalid") { soon.call { attr(live, "aria-invalid") == "true" } }
expect("and its aria-describedby names the message box") do
  soon.call { attr(live, "aria-describedby") == "astryx-checkbox-input-demo-live-status" && js(%(!!document.getElementById("astryx-checkbox-input-demo-live-status"))) }
end
write.call("", "")
expect("writing nothing takes the message box away") { soon.call { js(%(#{status_box} === null)) } }
expect("and the invalid mark and the description") { soon.call { attr(live, "aria-invalid").nil? && attr(live, "aria-describedby").nil? } }
write.call("warning", "Heads up")
expect("a warning shows its message and does not mark the checkbox invalid") do
  soon.call { js(%(#{status_box}?.textContent.includes("Heads up") === true)) } && attr(live, "aria-invalid").nil? &&
    attr(live, "aria-describedby") == "astryx-checkbox-input-demo-live-status"
end
write.call("error", "You must accept the terms to continue")
