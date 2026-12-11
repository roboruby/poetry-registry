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
