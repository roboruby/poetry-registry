# frozen_string_literal: true

# A checkbox list is a role=group named by its label. A click on a row's
# label or description toggles its checkbox and its tint, Space on a
# focused checkbox toggles it, and the form posts the checked values as
# name[]. A disabled row, a disabled group and a read-only group never
# toggle; the disabled group says why in a tooltip on focus. A required
# group blocks the submit while nothing is checked and focuses its first
# box. Keyboard focus rings the row.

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

list = "#astryx-checkbox-list-demo-notifications"
row = ->(id, n) { "##{id} > ul > li:nth-child(#{n})" }
box = ->(id, n) { "#{row.(id, n)} [role='checkbox']" }
checked = ->(id, n) { attr(box.(id, n), "aria-checked") }
tint = ->(id, n) { js(%(getComputedStyle(document.querySelector(#{row.(id, n).to_json})).backgroundColor)) }
clear = ->(color) { color == "rgba(0, 0, 0, 0)" || color.end_with?(", 0)") }
posted = lambda do |form, key|
  js(%((() => new FormData(document.getElementById(#{form.to_json})).getAll(#{key.to_json}).join(","))()))
end
open_tip = -> { js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); return tip ? tip.textContent.trim() : null })())) }

# The group and its rows.
expect("the list is a role=group named by its label and described by its description") do
  js(%((() => { const group = document.querySelector(#{list.to_json});
    const name = document.getElementById(group.getAttribute("aria-labelledby"));
    const description = document.getElementById(group.getAttribute("aria-describedby"));
    return [group.getAttribute("role"), name && name.textContent.trim(), description && description.textContent.trim()].join("|") })())) ==
    "group|Notification preferences|Choose how you would like to be notified"
end
expect("each checkbox is named by its row's label and described by its description") do
  js(%((() => { const box = document.querySelector(#{box.("astryx-checkbox-list-demo-notifications", 2).to_json});
    const name = document.getElementById(box.getAttribute("aria-labelledby"));
    const description = document.getElementById(box.getAttribute("aria-describedby"));
    return [name && name.textContent.trim(), description && description.textContent.trim()].join("|") })())) ==
    "Push notification|Instant alerts on your device"
end
expect("Email starts checked and tinted, Push unchecked and clear") do
  checked.("astryx-checkbox-list-demo-notifications", 1) == "true" && !clear.(tint.("astryx-checkbox-list-demo-notifications", 1)) &&
    checked.("astryx-checkbox-list-demo-notifications", 2) == "false" && clear.(tint.("astryx-checkbox-list-demo-notifications", 2))
end
expect("the form posts the checked value after Rails' blank") { posted.("astryx-checkbox-list-demo-form", "notifications[]") == ",email" }

# A click on the label, then on the description, toggles the row.
click "#{row.("astryx-checkbox-list-demo-notifications", 2)} [data-slot='astryx-component-checkbox-list-label']"
expect("a click on Push's label checks it") { soon.call { checked.("astryx-checkbox-list-demo-notifications", 2) == "true" } }
expect("and tints its row") { soon.call { !clear.(tint.("astryx-checkbox-list-demo-notifications", 2)) } }
expect("and the form posts it") { posted.("astryx-checkbox-list-demo-form", "notifications[]") == ",email,push" }
click "#{row.("astryx-checkbox-list-demo-notifications", 1)} [data-slot='astryx-component-item-description']"
expect("a click on Email's description unchecks it") { soon.call { checked.("astryx-checkbox-list-demo-notifications", 1) == "false" } }
hover "#astryx-checkbox-list-demo-notifications-label"
expect("and clears its tint once the pointer leaves") { soon.call { clear.(tint.("astryx-checkbox-list-demo-notifications", 1)) } }
expect("and the form no longer posts it") { posted.("astryx-checkbox-list-demo-form", "notifications[]") == ",push" }

# Space on the focused checkbox, and the ring on its row.
sms = box.("astryx-checkbox-list-demo-notifications", 3)
js(%(void document.querySelector(#{sms.to_json}).scrollIntoView({ block: "center" })))
focus box.("astryx-checkbox-list-demo-notifications", 2)
press "Tab"
expect("Tab moves to the next row's checkbox, the row's one tab stop") { soon.call { js("document.activeElement.matches(#{sms.to_json})") } }
press " "
expect("Space checks SMS") { soon.call { checked.("astryx-checkbox-list-demo-notifications", 3) == "true" } }
expect("and the form posts it") { posted.("astryx-checkbox-list-demo-form", "notifications[]") == ",push,sms" }
expect("keyboard focus rings the row") do
  js(%(getComputedStyle(document.querySelector(#{row.("astryx-checkbox-list-demo-notifications", 3).to_json})).outlineStyle)) == "solid"
end
press " "
expect("Space again unchecks it") { soon.call { checked.("astryx-checkbox-list-demo-notifications", 3) == "false" } }

# A disabled row.
beta = box.("astryx-checkbox-list-demo-email", 4)
expect("a disabled row's checkbox stays focusable, marked disabled, and posts nothing") do
  attr(beta, "aria-disabled") == "true" && attr(beta, "disabled").nil? && js(%(document.querySelector(#{beta.to_json}).parentElement.querySelector("input") === null))
end
click "#{row.("astryx-checkbox-list-demo-email", 4)} [data-slot='astryx-component-item-description']"
js(%(void document.querySelector(#{"#{row.("astryx-checkbox-list-demo-email", 4)} label".to_json}).click()))
expect("clicking a disabled row does not toggle it") { stays.call { attr(beta, "aria-checked") == "false" } }
expect("its neighbour still toggles") do
  click "#{row.("astryx-checkbox-list-demo-email", 3)} [data-slot='astryx-component-checkbox-list-label']"
  soon.call { checked.("astryx-checkbox-list-demo-email", 3) == "true" }
end

# End content: a press on the badge is the row's.
click "#{row.("astryx-checkbox-list-demo-packages", 2)} [data-slot='badge']"
expect("a click on a row's badge toggles the row") { soon.call { checked.("astryx-checkbox-list-demo-packages", 2) == "true" } }

# The indeterminate row.
expect("a select-all row shows the mixed state") { checked.("astryx-checkbox-list-demo-export", 1) == "mixed" }

# A required group.
js(%(void (() => { window.astryxCheckboxListSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.astryxCheckboxListSubmits += 1; }, true); })()))
first = box.("astryx-checkbox-list-demo-topics", 1)
expect("an empty required group puts required on its first box") do
  soon.call do
    js(%((() => { const boxes = [...document.querySelectorAll('#astryx-checkbox-list-demo-topics [role="checkbox"]')];
      return boxes.map((b) => [b.getAttribute("aria-required"), b.parentElement.querySelector("input").required].join(":")).join(",") })())) ==
      "true:true,:false,:false"
  end
end
expect("and an error status marks every checkbox invalid") { attr(first, "aria-invalid") == "true" && attr(box.("astryx-checkbox-list-demo-topics", 3), "aria-invalid") == "true" }
js(%(void document.querySelector("#astryx-checkbox-list-demo-topics-form button[type=submit]").scrollIntoView({ block: "center" })))
click "#astryx-checkbox-list-demo-topics-form button[type=submit]"
expect("a submit with nothing checked is blocked") { stays.call { js("window.astryxCheckboxListSubmits").zero? } }
expect("and focus moves to the first box") { soon.call { js("document.activeElement.matches(#{first.to_json})") } }
click "#{row.("astryx-checkbox-list-demo-topics", 2)} [data-slot='astryx-component-checkbox-list-label']"
expect("checking a box lifts required from every box") do
  soon.call do
    js(%([...document.querySelectorAll('#astryx-checkbox-list-demo-topics input[type="checkbox"]')].every((input) => !input.required)))
  end
end
click "#astryx-checkbox-list-demo-topics-form button[type=submit]"
expect("and the submit goes ahead with the checked value") do
  soon.call { js("window.astryxCheckboxListSubmits") == 1 } && posted.("astryx-checkbox-list-demo-topics-form", "topics[]") == ",engineering"
end

# A disabled group that says why.
sync = box.("astryx-checkbox-list-demo-sync", 1)
expect("a disabled group is aria-disabled and posts nothing") do
  attr("#astryx-checkbox-list-demo-sync", "aria-disabled") == "true" && count("#astryx-checkbox-list-demo-sync input") == 0
end
expect("the reason describes the group and its checkboxes") do
  attr(sync, "aria-describedby").to_s.split.include?("astryx-checkbox-list-demo-sync-reason") &&
    attr("#astryx-checkbox-list-demo-sync", "aria-describedby").to_s.split.include?("astryx-checkbox-list-demo-sync-reason")
end
click "#{row.("astryx-checkbox-list-demo-sync", 2)} [data-slot='astryx-component-checkbox-list-label']"
expect("clicking a disabled group's row does not toggle it") { stays.call { checked.("astryx-checkbox-list-demo-sync", 2) == "false" } }
js(%(void document.querySelector(#{sync.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus sync
expect("focus on its checkbox opens the reason above the group") do
  soon.call do
    open_tip.call == "Sync is managed by your administrator" &&
      js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]').getBoundingClientRect();
        const group = document.getElementById("astryx-checkbox-list-demo-sync").getBoundingClientRect();
        return tip.bottom <= group.top + 1 })()))
  end
end
press " "
expect("Space does not toggle it") { stays.call { checked.("astryx-checkbox-list-demo-sync", 1) == "true" } }
js(%(void document.activeElement?.blur()))

# A read-only group.
team = box.("astryx-checkbox-list-demo-calendars", 1)
click "#{row.("astryx-checkbox-list-demo-calendars", 2)} [data-slot='astryx-component-checkbox-list-label']"
click team
expect("a read-only group refuses every click") do
  stays.call { checked.("astryx-checkbox-list-demo-calendars", 1) == "true" && checked.("astryx-checkbox-list-demo-calendars", 2) == "false" }
end
expect("and its checked row is not tinted") { clear.(tint.("astryx-checkbox-list-demo-calendars", 1)) }

# A loading row in a compact list.
feature = box.("astryx-checkbox-list-demo-labels", 2)
expect("a compact list draws 20px boxes") { js(%(document.querySelector(#{feature.to_json}).getBoundingClientRect().width)).round == 20 }
expect("a loading row shows the spinner and is busy") do
  count("#{row.("astryx-checkbox-list-demo-labels", 2)} [data-slot='astryx-component-checkbox-input-spinner']") == 1 &&
    attr(row.("astryx-checkbox-list-demo-labels", 2), "aria-busy") == "true"
end
click "#{row.("astryx-checkbox-list-demo-labels", 2)} [data-slot='astryx-component-checkbox-list-label']"
expect("and refuses a click") { stays.call { checked.("astryx-checkbox-list-demo-labels", 2) == "false" } }

# The box carries no label of its own: its one name is the row's label.
expect("each checkbox has the row's label as its only name, and no label of its own") do
  js(%((() => { const box = document.querySelector(#{box.("astryx-checkbox-list-demo-notifications", 2).to_json});
    return [box.getAttribute("aria-labelledby"), box.labels.length].join("|") })())) ==
    "astryx-checkbox-list-demo-notifications-option-2-label|1"
end

# The status a host's script sets (live_status: true): the message under
# the group, every checkbox's aria-invalid and the group's
# aria-describedby follow the field's status and message values.
topics = "astryx-checkbox-list-demo-topics"
live = lambda do |status, message = ""|
  js(<<~JS)
    (() => {
      const root = document.getElementById(#{topics.to_json}).closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json});
      return true;
    })()
  JS
end
message = "##{topics}-status"
boxes = -> { js(%(document.querySelectorAll(#{message.to_json}).length)) }
invalid = -> { (1..3).map { |n| attr(box.(topics, n), "aria-invalid") } }
js(%(void document.getElementById(#{topics.to_json}).scrollIntoView({ block: "center" })))
expect("the live group starts on the server's error, described by it") do
  boxes.call == 1 && text(message) == "Choose at least one topic" && attr("##{topics}", "aria-describedby") == "#{topics}-status" &&
    invalid.call == %w[true true true]
end
live.call("", "")
expect("clearing the status takes the message and every invalid mark away") do
  soon.call { boxes.call.zero? } && invalid.call == [ nil, nil, nil ] && attr("##{topics}", "aria-describedby").nil? &&
    js(%(document.getElementById(#{topics.to_json}).closest('[data-slot="field"]').dataset.invalid)) == "false" &&
    count("##{topics} [data-slot='astryx-component-field-status-icon']").zero?
end
live.call("warning", "Two topics are paused")
expect("a warning written in shows under the group with its glyph and marks nothing invalid") do
  soon.call { boxes.call == 1 && attr(message, "data-type") == "warning" && text(message) == "Two topics are paused" } &&
    attr(message, "data-variant") == "detached" && count("#{message} [data-slot='astryx-component-field-status-icon']") == 1 &&
    invalid.call == [ nil, nil, nil ] && attr("##{topics}", "aria-describedby") == "#{topics}-status"
end
live.call("error", "Choose a topic to continue")
expect("an error written in swaps the message and marks every checkbox invalid") do
  soon.call { attr(message, "data-type") == "error" && text(message) == "Choose a topic to continue" } && invalid.call == %w[true true true] &&
    boxes.call == 1
end
shot("live-error")
live.call("error")
expect("an error with no message shows no box, and the group is described by nothing") do
  soon.call { boxes.call.zero? } && invalid.call == %w[true true true] && attr("##{topics}", "aria-describedby").nil?
end
live.call("", "")
expect("clearing again leaves nothing behind") do
  soon.call { invalid.call == [ nil, nil, nil ] } && boxes.call.zero? && attr("##{topics}", "aria-describedby").nil?
end
click "#{row.(topics, 3)} [data-slot='astryx-component-checkbox-list-label']"
expect("the group still toggles with the status gone") { soon.call { checked.(topics, 3) == "true" } }

# The list's line clamps, and a row that overrides them.
lines = "astryx-checkbox-list-demo-lines"
js(%(void document.getElementById(#{lines.to_json}).scrollIntoView({ block: "center" })))
clamp = lambda do |n, slot|
  js(%(((el) => [el.dataset.lines, getComputedStyle(el).webkitLineClamp].join("|"))(document.querySelector(#{"#{row.(lines, n)} [data-slot='astryx-component-item-#{slot}']".to_json}))))
end
expect("the list's label_lines: and description_lines: clamp the first row") do
  clamp.call(1, "label") == "2|2" && clamp.call(1, "description") == "3|3"
end
expect("a row's own label_lines: and description_lines: win over the list's") do
  clamp.call(2, "label").start_with?("1|") && js(%(getComputedStyle(document.querySelector(#{"#{row.(lines, 2)} [data-slot='astryx-component-item-label']".to_json})).whiteSpace)) == "nowrap" && clamp.call(2, "description") == "2|2"
end
expect("a clamped label shows two lines at most, a longer one is cut") do
  js(%(((el) => el.scrollHeight > el.clientHeight && el.clientHeight <= 2 * parseFloat(getComputedStyle(el).lineHeight) + 1)(document.querySelector(#{"#{row.(lines, 1)} [data-slot='astryx-component-item-label']".to_json}))))
end
shot "lines"
