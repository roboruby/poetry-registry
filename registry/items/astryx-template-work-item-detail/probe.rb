# frozen_string_literal: true

# The work item page at rest shows PLT-247's title as the page's h1 over
# Status In Progress, Priority High, Assignee Priya Shah and the three
# labels, beside the details panel, which shows the same values. Choosing
# a value in a header control shows it in the panel, and removing a label
# takes it off. The details button hides the panel (named "Show details"
# then) and shows it again. A subtask's box moves the count and the
# progress bar. Comment waits for text, shows its demo toast and empties
# the box; Cancel empties it. A header button, an attachment's Edit and
# its confirmed Delete show their demo toasts, one of each kind at a time.
# On a block 1024px wide or less the header's buttons go and the details
# follow the main column under their heading, even when the panel was
# hidden; at 640px or less a subtask's due date sits under its title.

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

block = "[data-slot='astryx-template-work-item-detail']"
data = "data-astryx-template-work-item-detail"
toggle = "#work-item-details-toggle"
panel = "#work-item-panel"
comment_box = "#work-item-comment"
post = "#{block} [data-community--astryx-template-work-item-detail-target='post']"
post_held = -> { js("document.querySelector(#{post.to_json}).disabled") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
box = ->(selector) { js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom]; })()") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
frame_width = ->(width) { js("void (document.querySelector(#{block.to_json}).parentElement.style.width = #{width.to_json})") }
# What the details panel shows for a field: the copy that is not hidden.
shown = lambda do |field|
  js("Array.from(document.querySelectorAll(#{"#{panel} [#{data}-when-#{field}]:not([hidden])".to_json})).map((node) => node.innerText.replace(/\\s+/g, ' ').trim()).join('|')")
end
labels_shown = -> { js("Array.from(document.querySelectorAll(#{"#{panel} [#{data}-label]:not([hidden])".to_json})).map((node) => node.innerText.trim()).join('|')") }
trigger_text = ->(id) { text("##{id} [data-slot='astryx-component-selector-value-text']") }
choose = lambda do |id, value|
  into_view.("##{id}")
  click("##{id}")
  soon.call { attr("##{id}", "aria-expanded") == "true" }
  click("##{id}-listbox [data-value='#{value}']")
  soon.call { attr("##{id}", "aria-expanded") == "false" }
end
count_words = -> { text("#{block} [#{data}-count]") }
bar_shown = -> { js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-bar]:not([hidden])".to_json})).map((node) => node.getAttribute('#{data}-bar')).join()") }
subtask_box = ->(id) { "#{block} [#{data}-subtask='#{id}'] [role='checkbox']" }

# --- at rest -------------------------------------------------------------------

expect("the title is the page's h1") { text("#{block} h1") == "Refresh onboarding flow for workspaces" }
expect("the header's controls read In Progress, High, Priya Shah and three labels") do
  trigger_text.("work-item-status") == "In Progress" && trigger_text.("work-item-priority") == "High" && trigger_text.("work-item-assignee") == "Priya Shah" &&
    js("document.querySelectorAll('#work-item-labels-box [data-slot=\"astryx-component-token\"], [data-slot=\"astryx-component-tokenizer-box\"] [data-slot=\"astryx-component-token\"]').length") == 3
end
expect("the panel is a complementary landmark named Task details, beside the content, 340px wide") do
  panel_box = box.(panel)
  attr(panel, "role") == "complementary" && text("#work-item-details-heading") == "Task details" && (panel_box[2] - panel_box[0]).round == 340 &&
    panel_box[0] >= box.("#{block} h2")[2]
end
expect("beside the content the panel's heading is visually hidden") { box.("#work-item-details-heading")[2] - box.("#work-item-details-heading")[0] <= 1 }
expect("the panel shows the same values") do
  shown.(:status) == "In Progress" && shown.(:priority) == "High" && shown.(:assignee).end_with?("Priya Shah") && labels_shown.() == "Onboarding|Q1 goal|Growth"
end
expect("the details button is named Hide details") { text(toggle) == "Hide details" }
expect("the count reads 2 of 5 complete over the second bar") { count_words.() == "2 of 5 complete" && bar_shown.() == "2" }
expect("Comment waits for text") { post_held.() }
expect("the activity's times are fixed") { text("#{block} [data-slot='astryx-component-timestamp'] time[datetime^='2026-03-04T16:48']").match?(/day|hour/) }

# The header's marks are the components themselves, drawn by the server:
# a status dot and an avatar in the selectors' icon seats, Priority's badge
# as its rows and value, and each label's token in its own colour.
value_icon = ->(id, part) { "##{id} [data-slot='astryx-component-selector-value-icon'] [data-slot='#{part}']" }
row_parts = lambda do |id, part|
  js("Array.from(document.querySelectorAll(#{"##{id}-listbox [data-slot='astryx-component-selector-option']".to_json})).map((row) => !!row.querySelector(#{"[data-slot='#{part}']".to_json}))")
end
label_colors = -> { js("Array.from(document.querySelectorAll('#work-item-labels-box > [data-slot=\"astryx-component-token\"], [data-slot=\"astryx-component-tokenizer-box\"]:has(#work-item-labels) > [data-slot=\"astryx-component-token\"]')).map((token) => token.dataset.color)") }
token_fill = ->(value) { js("getComputedStyle(document.querySelector(#{"#{block} [#{data}-field='labels'] [data-slot='astryx-component-token'][data-value='#{value}']".to_json})).backgroundColor") }
expect("Status's trigger shows In Progress's accent dot, 8px, and every row its dot") do
  attr(value_icon.("work-item-status", "astryx-component-status-dot"), "data-variant") == "accent" &&
    box.(value_icon.("work-item-status", "astryx-component-status-dot")).then { (_1[2] - _1[0]).round == 8 } &&
    row_parts.("work-item-status", "astryx-component-status-dot") == [ true, true, true, true ]
end
expect("Assignee's trigger shows Priya's avatar with her initials, and every row its avatar") do
  text(value_icon.("work-item-assignee", "astryx-component-avatar")) == "PS" && row_parts.("work-item-assignee", "astryx-component-avatar") == [ true, true, true ]
end
expect("Priority's value and rows are its badges, High in red") do
  js("!!document.querySelector('#work-item-priority [data-slot=\"astryx-component-selector-value-content\"] [data-slot=\"badge\"].astryx-component-badge-red')") &&
    row_parts.("work-item-priority", "badge") == [ true, true, true, true ]
end
expect("the label tokens are purple, blue and green") do
  label_colors.() == %w[purple blue green] && token_fill.("onboarding") == "rgba(121, 82, 255, 0.2)"
end
expect("no stand-in draws over the selectors' icon seats") do
  js("getComputedStyle(document.querySelector(#{"##{"work-item-status"} [data-slot='astryx-component-selector-value-icon']".to_json}), '::before').content") == "none"
end

# --- the header's controls -----------------------------------------------------

choose.("work-item-status", "done")
expect("Status Done shows in the panel") { soon.call { shown.(:status) == "Done" && trigger_text.("work-item-status") == "Done" } }
choose.("work-item-priority", "low")
expect("Priority Low shows in the panel") { soon.call { shown.(:priority) == "Low" } }
choose.("work-item-assignee", "marcus-chen")
expect("Assignee Marcus Chen shows in the panel") { soon.call { shown.(:assignee).end_with?("Marcus Chen") } }
click("#{block} [data-slot='astryx-component-token'][data-value='growth'] [data-slot='astryx-component-token-remove']")
expect("removing the Growth label takes it off the panel") { soon.call { labels_shown.() == "Onboarding|Q1 goal" } }
expect("the status trigger shows Done's success dot") { attr(value_icon.("work-item-status", "astryx-component-status-dot"), "data-variant") == "success" }
expect("the assignee trigger shows Marcus's initials") { text(value_icon.("work-item-assignee", "astryx-component-avatar")) == "MC" }
expect("Priority's value is the yellow Low badge") do
  js("document.querySelector('#work-item-priority [data-slot=\"astryx-component-selector-value-content\"] [data-slot=\"badge\"].astryx-component-badge-yellow')?.innerText.trim()") == "Low"
end
into_view.("#work-item-labels")
click("#work-item-labels")
type("Gro")
expect("typing Gro offers Growth again") do
  soon.call { js("Array.from(document.querySelectorAll('#work-item-labels-listbox [data-slot=\"astryx-component-tokenizer-option\"]:not([hidden])')).map((row) => row.innerText.trim()).join()") == "Growth" }
end
press("Enter")
expect("Enter adds Growth back in its green, and the panel shows it") do
  soon.call { label_colors.() == %w[purple blue green] && labels_shown.() == "Onboarding|Q1 goal|Growth" } && token_fill.("growth") == "rgba(36, 187, 94, 0.2)"
end
press("Escape")
choose.("work-item-status", "todo")
expect("a status chosen again follows") { soon.call { shown.(:status) == "To Do" } }

# --- the details panel ---------------------------------------------------------

into_view.(toggle)
click(toggle)
expect("the details button hides the panel and is named Show details") do
  soon.call { !visible?(panel) && text(toggle) == "Show details" && attr(block, "data-details") == "closed" }
end
click(toggle)
expect("a second press shows it again, named Hide details") { soon.call { visible?(panel) && text(toggle) == "Hide details" } }
focus(toggle)
press("Enter")
expect("Enter on the button hides it too") { soon.call { !visible?(panel) } }
press("Space")
expect("and Space shows it") { soon.call { visible?(panel) } }

# --- the subtasks --------------------------------------------------------------

into_view.(subtask_box.(3))
click(subtask_box.(3))
expect("checking the third subtask makes it 3 of 5 and shows the third bar") { soon.call { count_words.() == "3 of 5 complete" && bar_shown.() == "3" } }
click(subtask_box.(1))
expect("clearing the first makes it 2 of 5") { soon.call { count_words.() == "2 of 5 complete" && bar_shown.() == "2" } }
click(subtask_box.(1))
click(subtask_box.(3))
expect("and back to where it began") { soon.call { count_words.() == "2 of 5 complete" } }

# --- the comment ---------------------------------------------------------------

into_view.(comment_box)
click(comment_box)
type("Looks good to me")
expect("typing enables Comment") { soon.call { !post_held.() } }
click(post)
expect("Comment shows its demo toast") { soon.call { toasts.call.include?("Demo: the comment would be posted here") } }
expect("and empties the box and holds Comment again") { soon.call { value("#{block} textarea") == "" && post_held.() } }
click(comment_box)
type("A draft")
click(text: "Cancel")
expect("Cancel empties the box") { soon.call { value("#{block} textarea") == "" && post_held.() } }
click(text: "Add comment")
expect("Add comment takes focus to the box") { soon.call { js("document.activeElement === document.querySelector(#{comment_box.to_json})") } }
# How Add comment asks for its scroll, under what data-motion on the page says.
asked = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      const box = document.querySelector(#{comment_box.to_json});
      let behavior = null;
      box.scrollIntoView = (options) => { behavior = options.behavior; };
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      Array.from(document.querySelectorAll(#{"#{block} button".to_json})).find((button) => button.innerText.trim() === "Add comment").click();
      delete root.dataset.motion;
      delete box.scrollIntoView;
      return behavior;
    })()
  JS
end
expect("with motion reduced it is there at once, and it scrolls under data-motion=\"full\"") { asked.call(nil) == "auto" && asked.call("full") == "smooth" }

# --- the demo toasts -----------------------------------------------------------

into_view.("#{block} h1")
click("#{block} [#{data}-toast='header-watch']")
expect("Watch shows its demo toast") { soon.call { toasts.call.include?("Demo: Watch would happen here") } }
click("#{block} [#{data}-toast='header-watch']")
expect("a second Watch replaces the first") { soon.call { toasts.call.count("Demo: Watch would happen here") == 1 } && stays.call { toasts.call.count("Demo: Watch would happen here") == 1 } }
into_view.("#{block} [#{data}-toast='add-subtask']")
click("#{block} [#{data}-toast='add-subtask']")
expect("Add subtask shows its demo toast") { soon.call { toasts.call.include?("Demo: a new subtask would be added here") } }
into_view.("#{block} [#{data}-toast='add-attachment']")
click("#{block} [#{data}-toast='add-attachment']")
expect("Add attachment shows its demo toast") { soon.call { toasts.call.include?("Demo: a file picker would open here") } }

# --- an attachment's menu ------------------------------------------------------

menu = "#{block} button[aria-label='Actions for Onboarding audit notes']"
into_view.(menu)
click(menu)
expect("the menu offers Edit and Delete") do
  soon.call { js("Array.from(document.querySelectorAll('[data-slot=\"dropdown-menu-content\"][data-open] [role=\"menuitem\"]')).map((i) => i.innerText.trim()).join()") == "Edit,Delete" }
end
click(text: "Edit")
expect("Edit shows its demo toast") { soon.call { toasts.call.include?("Demo: Onboarding audit notes would open for editing here") } }
expect("and the card's link was not followed") { js("location.pathname").end_with?("/items/astryx-template-work-item-detail") }
soon.call { !js("!!document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open]')") }
into_view.(menu)
click(menu)
soon.call { visible?(text: "Delete") }
click(text: "Delete")
expect("Delete asks first, naming the attachment") do
  soon.call { js("document.querySelector('#work-item-delete-content').open") && text("#work-item-delete-title") == "Delete Onboarding audit notes?" }
end
click("#work-item-delete [data-slot='alert-dialog-cancel']")
expect("Cancel closes the question with no toast") { soon.call { !js("document.querySelector('#work-item-delete-content').open") } && stays.call { !toasts.call.include?("Demo: Onboarding audit notes would be deleted here") } }
expect("and focus returns to the menu's button") { soon.call { js("document.activeElement === document.querySelector(#{menu.to_json})") } }
click(menu)
soon.call { visible?(text: "Delete") }
click(text: "Delete")
soon.call { js("document.querySelector('#work-item-delete-content').open") }
click("#work-item-delete [data-slot='alert-dialog-action']")
expect("its Delete closes the question and shows the demo toast") do
  soon.call { !js("document.querySelector('#work-item-delete-content').open") && toasts.call.include?("Demo: Onboarding audit notes would be deleted here") }
end

# --- a narrow block ------------------------------------------------------------

into_view.(toggle)
click(toggle)
expect("the panel is hidden before the block narrows") { soon.call { !visible?(panel) } }
frame_width.("700px")
expect("at 700px the header's buttons go") { soon.call { !visible?(toggle) && !visible?("#{block} [#{data}-toast='header-watch']") } }
expect("the details follow the main column, under their heading, though the panel was hidden") do
  soon.call do
    visible?(panel) && box.("#work-item-details-heading")[2] - box.("#work-item-details-heading")[0] > 100 &&
      box.("#work-item-details-heading")[1] >= box.("#{block} .astryx-template-work-item-detail-content")[3] - 1
  end
end
expect("at the content's inset") do
  (box.("#work-item-details-heading")[0] - box.("#{block} h1")[0]).abs <= 1
end
expect("no part of the page runs past the frame") do
  js("document.querySelector(#{block.to_json}).scrollWidth <= document.querySelector(#{block.to_json}).clientWidth + 1")
end
frame_width.("")
expect("wide again, the panel is hidden as it was and the button is back") { soon.call { !visible?(panel) && visible?(toggle) && text(toggle) == "Show details" } }
click(toggle)
expect("and the button shows the panel") { soon.call { visible?(panel) } }
frame_width.("500px")
expect("at 500px a subtask's due date sits under its title") do
  soon.call do
    row = "#{block} [#{data}-subtask='3']"
    box.("#{row} [data-slot='item-actions']")[1] >= box.("#{row} [data-slot='item-title']")[3] - 1
  end
end
expect("the page stays") { js("location.pathname").end_with?("/items/astryx-template-work-item-detail") }
