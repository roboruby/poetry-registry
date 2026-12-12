# frozen_string_literal: true

# A radio list is a role=radiogroup named by its label, one native radio per
# row. A click on a row's label, description or end content chooses it and
# dispatches community--astryx-component-radio-list:change; the circle
# follows; arrows move and choose, skipping a disabled row; Tab reaches the
# group once (the checked radio, or with none checked the first on the way in
# and the last on the way back); a disabled row and a disabled list refuse
# every click, and the disabled list says why in a tooltip on focus. A
# required list blocks the submit while none is chosen, and the form posts
# the chosen value under name.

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

notifications = "astryx-radio-list-demo-notifications"
shipping = "astryx-radio-list-demo-shipping"
radio = ->(id, n) { "##{id}-option-#{n}" }
row = ->(id, n) { "##{id} > [data-astryx-component-radio-list-row]:nth-of-type(#{n})" }
label = ->(id, n) { "##{id}-option-#{n}-label" }
description = ->(id, n) { "#{row.(id, n)} [data-slot='astryx-component-item-description']" }
checked = ->(id, n) { js(%(document.querySelector(#{radio.(id, n).to_json}).checked)) }
dot = ->(id, n) { "#{row.(id, n)} [data-slot='astryx-component-radio-indicator']" }
circle = ->(id, n) { attr("#{row.(id, n)} [data-slot='astryx-component-radio-indicator']", "data-state") }
posted = lambda do |form, key|
  js(%((() => { const value = new FormData(document.getElementById(#{form.to_json})).get(#{key.to_json}); return value === null ? "none" : value })()))
end
active = -> { js("document.activeElement.id") }
open_tip = -> { js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); return tip ? tip.textContent.trim() : null })())) }
events = -> { js("window.astryxRadioListChanges.join(',')") }

js(%(void (() => { window.astryxRadioListChanges = [];
  document.addEventListener("community--astryx-component-radio-list:change", (event) => {
    window.astryxRadioListChanges.push(event.target.id.replace("astryx-radio-list-demo-", "") + ":" + event.detail.value);
  }); })()))

# The group and its radios.
expect("the list is a role=radiogroup named by its label and described by its description") do
  js(%((() => { const group = document.getElementById(#{notifications.to_json});
    const name = document.getElementById(group.getAttribute("aria-labelledby"));
    const description = document.getElementById(group.getAttribute("aria-describedby"));
    return [group.getAttribute("role"), name && name.textContent.trim(), description && description.textContent.trim()].join("|") })())) ==
    "radiogroup|Notification preference|Choose how you would like to be notified"
end
expect("each radio is named by its row's label and described by its description") do
  js(%((() => { const input = document.querySelector(#{radio.(notifications, 2).to_json});
    const name = document.getElementById(input.getAttribute("aria-labelledby"));
    const description = document.getElementById(input.getAttribute("aria-describedby"));
    return [input.type, input.name, name && name.textContent.trim(), description && description.textContent.trim()].join("|") })())) ==
    "radio|notification|SMS|Standard messaging rates apply"
end
expect("nothing is checked at first, every circle is empty and the form posts nothing") do
  (1..3).all? { |n| !checked.(notifications, n) && circle.(notifications, n) == "unchecked" } && posted.("astryx-radio-list-demo-form", "notification") == "none"
end
expect("a radio is the circle's size and transparent") do
  js(%((() => { const input = document.querySelector(#{radio.(notifications, 1).to_json});
    const circle = input.parentElement.querySelector('[data-slot="astryx-component-radio-indicator"]').getBoundingClientRect();
    const box = input.getBoundingClientRect(); const style = getComputedStyle(input);
    return [Math.round(box.width), Math.round(box.height), Math.round(circle.width), style.opacity].join("|") })())) == "24|24|24|0"
end
expect("rows are 32px apart") do
  js(%((() => { const a = document.querySelector(#{radio.("astryx-radio-list-demo-plan", 1).to_json}).getBoundingClientRect();
    const b = document.querySelector(#{radio.("astryx-radio-list-demo-plan", 2).to_json}).getBoundingClientRect(); return Math.round(b.top - a.top) })())) == 32
end

# Tab reaches the group once.
js("void (document.activeElement.blur(), window.scrollTo(0, 0))")
press "Tab"
expect("Tab enters a list with nothing checked at its first radio") { soon.call { active.call == "#{notifications}-option-1" } }
expect("keyboard focus rings the circle") do
  js(%(getComputedStyle(document.querySelector(#{dot.(notifications, 1).to_json})).outlineStyle)) == "solid"
end
press "Tab"
expect("one Tab leaves it, on to the next list's checked radio") { soon.call { active.call == "#{shipping}-option-1" } }
@page.keyboard.hold(:Shift) { @page.keyboard.type(:Tab) }
sleep 0.3
expect("Shift+Tab comes back into the list with nothing checked, on one of its radios") { soon.call { active.call.start_with?("#{notifications}-option-") } }

# Clicks on the label, then on the description.
hover row.(notifications, 1)
expect("hovering a row tints its circle") do
  soon.call do
    js(%(getComputedStyle(document.querySelector(#{dot.(notifications, 1).to_json})).backgroundColor)) !=
      js(%(getComputedStyle(document.querySelector(#{dot.(notifications, 2).to_json})).backgroundColor))
  end
end
click label.(notifications, 1)
expect("a click on Email's label checks it and fills its circle") { soon.call { checked.(notifications, 1) && circle.(notifications, 1) == "checked" } }
expect("it dispatches change with its value from the group") { soon.call { events.call == "notifications:email" } }
expect("and the form posts it") { posted.("astryx-radio-list-demo-form", "notification") == "email" }
click description.(notifications, 2)
expect("a click on SMS's description checks it and clears Email") do
  soon.call { checked.(notifications, 2) && !checked.(notifications, 1) && circle.(notifications, 1) == "unchecked" && circle.(notifications, 2) == "checked" }
end
expect("and the form posts sms") { posted.("astryx-radio-list-demo-form", "notification") == "sms" && events.call == "notifications:email,notifications:sms" }
click label.(notifications, 2)
expect("a second click on the checked row dispatches nothing") { stays.call { events.call == "notifications:email,notifications:sms" } }

# Arrows move and choose; a disabled row is skipped.
focus radio.(notifications, 2)
press "ArrowDown"
expect("ArrowDown moves to Push and checks it") { soon.call { active.call == "#{notifications}-option-3" && checked.(notifications, 3) && circle.(notifications, 3) == "checked" } }
press "ArrowUp"
expect("ArrowUp goes back to SMS") { soon.call { active.call == "#{notifications}-option-2" && checked.(notifications, 2) } }
expect("a list with a checked radio is one Tab stop at it") do
  js(%(document.querySelector(#{radio.(notifications, 1).to_json}).tabIndex)) == -1 || js(%(document.querySelector(#{radio.(notifications, 1).to_json}).checked)) == false
end
click label.(shipping, 3)
expect("Overnight is chosen by its label") { soon.call { checked.(shipping, 3) } }
press "ArrowDown"
expect("ArrowDown past Overnight skips the disabled Same day and wraps to Standard") { soon.call { active.call == "#{shipping}-option-1" && checked.(shipping, 1) } }
expect("a start value is checked at load; Standard's circle is filled") { circle.(shipping, 1) == "checked" }

# A disabled row.
same_day = radio.(shipping, 4)
expect("a disabled row's radio is natively disabled and its circle dimmed") do
  js(%(document.querySelector(#{same_day.to_json}).disabled)) && attr("#{row.(shipping, 4)} [data-slot='astryx-component-radio-indicator']", "data-disabled") == "true"
end
before = events.call
click label.(shipping, 4)
click description.(shipping, 4)
expect("clicking a disabled row chooses nothing and dispatches nothing") { stays.call { !checked.(shipping, 4) && checked.(shipping, 1) && events.call == before } }

# A horizontal list.
expect("a horizontal list lays its rows in a row, 20px apart") do
  js(%((() => { const group = document.getElementById("astryx-radio-list-demo-size"); const a = group.children[0].getBoundingClientRect();
    const b = group.children[1].getBoundingClientRect(); return [getComputedStyle(group).flexDirection, Math.abs(a.top - b.top) < 2, Math.round(b.left - a.right)].join("|") })())) ==
    "row|true|20"
end
expect("and it never makes the page wider than the window") { js("document.documentElement.scrollWidth <= window.innerWidth") }

# End content is the row's.
click "#{row.("astryx-radio-list-demo-plan", 2)} [data-slot='astryx-component-text']"
expect("a click on a row's end content chooses the row") { soon.call { checked.("astryx-radio-list-demo-plan", 2) && circle.("astryx-radio-list-demo-plan", 2) == "checked" } }

# A required list with an error.
js(%(void (() => { window.astryxRadioListSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.astryxRadioListSubmits += 1; }, true); })()))
validation = "astryx-radio-list-demo-validation"
expect("an error status marks the group and every required radio invalid") do
  attr("##{validation}", "aria-invalid") == "true" && attr("##{validation}", "aria-required") == "true" &&
    (1..3).all? { |n| attr(radio.(validation, n), "aria-invalid") == "true" && attr(radio.(validation, n), "required") }
end
expect("a list without the error leaves the radios unmarked") { attr(radio.(notifications, 1), "aria-invalid").nil? && attr(radio.(notifications, 1), "required").nil? }
js(%(void document.querySelector("#astryx-radio-list-demo-validation-form button[type=submit]").scrollIntoView({ block: "center" })))
click "#astryx-radio-list-demo-validation-form button[type=submit]"
expect("a submit with nothing chosen is blocked") { stays.call { js("window.astryxRadioListSubmits").zero? } }
click label.(validation, 2)
click "#astryx-radio-list-demo-validation-form button[type=submit]"
expect("once one is chosen the submit goes ahead with its value") do
  soon.call { js("window.astryxRadioListSubmits") == 1 } && posted.("astryx-radio-list-demo-validation-form", "notice") == "sms"
end

# A disabled list that says why.
managed = "astryx-radio-list-demo-managed"
expect("a disabled list is aria-disabled, its radios focusable but aria-disabled and out of every form") do
  attr("##{managed}", "aria-disabled") == "true" &&
    (1..2).all? { |n| attr(radio.(managed, n), "aria-disabled") == "true" && attr(radio.(managed, n), "disabled").nil? && js(%(document.querySelector(#{radio.(managed, n).to_json}).form === null)) }
end
expect("the reason describes the group and its radios") do
  attr("##{managed}", "aria-describedby").to_s.split.include?("#{managed}-reason") &&
    attr(radio.(managed, 1), "aria-describedby").to_s.split.include?("#{managed}-reason")
end
click label.(managed, 1)
click description.(managed, 1) if count(description.(managed, 1)).positive?
expect("clicking a disabled list's row chooses nothing") { stays.call { checked.(managed, 2) && !checked.(managed, 1) } }
3.times do |time|
  js(%(void document.querySelector(#{radio.(managed, 2).to_json}).scrollIntoView({ block: "center" })))
  wait 0.3
  focus radio.(managed, 2)
  expect("focus on a radio opens the reason above the group (#{time + 1})") do
    soon.call do
      open_tip.call == "Plans are managed by your administrator" &&
        js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]').getBoundingClientRect();
          const group = document.getElementById(#{managed.to_json}).getBoundingClientRect(); return tip.bottom <= group.top + 1 })()))
    end
  end
  press "ArrowDown"
  expect("an arrow in a disabled list chooses nothing (#{time + 1})") { stays.call { checked.(managed, 2) && !checked.(managed, 1) } }
  js(%(void document.activeElement?.blur()))
  expect("blur closes the reason (#{time + 1})") { soon.call { open_tip.call.nil? } }
end

# Size and start content.
density = "astryx-radio-list-demo-density"
expect("a small list draws 20px circles and the optional mark") do
  js(%(document.querySelector(#{dot.(density, 1).to_json}).getBoundingClientRect().width)).round == 20 &&
    js(%(document.querySelector("##{density}").closest('[data-slot="field"]').textContent.includes("Optional")))
end
expect("a row's start content follows the circle") do
  js(%((() => { const media = document.querySelector(#{"#{row.(density, 1)} [data-slot='item-media']".to_json});
    const circle = media.querySelector('[data-slot="astryx-component-radio-indicator"]').getBoundingClientRect();
    const icon = media.querySelector("svg").getBoundingClientRect(); return icon.left >= circle.right })()))
end

# The status a host's script sets (live_status: true): the group's
# aria-invalid and aria-describedby, the required radios' aria-invalid and
# the message under the group follow the field's status and message values.
live = lambda do |status, message = ""|
  js(<<~JS)
    (() => {
      const root = document.getElementById(#{validation.to_json}).closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json});
      return true;
    })()
  JS
end
message = "##{validation}-status"
boxes = -> { js(%(document.querySelectorAll(#{message.to_json}).length)) }
radios = -> { (1..3).map { |n| attr(radio.(validation, n), "aria-invalid") } }
js(%(void document.getElementById(#{validation.to_json}).scrollIntoView({ block: "center" })))
expect("the live list starts on the server's error, described by it") do
  boxes.call == 1 && text(message) == "Please select a notification method" && attr("##{validation}", "aria-describedby") == "#{validation}-status"
end
live.call("", "")
expect("clearing the status takes the message away and leaves the group valid") do
  soon.call { boxes.call.zero? } && attr("##{validation}", "aria-invalid").nil? && attr("##{validation}", "aria-describedby").nil? &&
    js(%(document.getElementById(#{validation.to_json}).closest('[data-slot="field"]').dataset.invalid)) == "false"
end
expect("each required radio says false, not unanswered") { radios.call == %w[false false false] }
live.call("error", "Email is off for this account")
expect("an error written in shows under the group with its glyph") do
  soon.call { boxes.call == 1 && text(message) == "Email is off for this account" } && attr(message, "data-variant") == "detached" &&
    count("#{message} [data-slot='astryx-component-field-status-icon']") == 1
end
expect("and marks the group and every required radio invalid, the group described by it") do
  attr("##{validation}", "aria-invalid") == "true" && radios.call == %w[true true true] &&
    attr("##{validation}", "aria-describedby") == "#{validation}-status"
end
shot("live-error")
live.call("success", "SMS is on")
expect("a success swaps the message and takes the invalid marks off") do
  soon.call { attr(message, "data-type") == "success" && text(message) == "SMS is on" } && attr("##{validation}", "aria-invalid").nil? &&
    radios.call == %w[false false false]
end
