# frozen_string_literal: true

# The page at rest groups the thirty issues by status (In Progress 6, Todo
# 12, Backlog 7, Done 5) under their group rows, counted "30 issues" in the
# filter bar, with no details panel. A group row folds its issues (the
# chevron's aria-expanded and name following, the rows hidden) and opens
# again; View Options regroups by priority, then none, then back, every
# group open. Adding a filter token leaves the rows, the group counts
# and the bar's count as they are, as in the original. A row (a click, or Enter on it) opens its issue in the panel
# at the end, whose handle moves with the keys; Close shuts it and returns
# focus to the row. A row's menu toasts its demo actions, and Delete issue
# asks first, naming the issue, returning focus to the menu's button on
# Cancel and toasting on confirm. Create issue opens its dialog. Everything
# stays inside the frame at a phone's width.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds while the block keeps holding for about a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-table-grouped']"
data = "data-astryx-template-table-grouped"
search = "#table-grouped-search"
result_count = "#{block} [data-slot='astryx-component-power-search-count']"
panel = "#table-grouped-details"
handle = "#table-grouped-details-handle"
dialog = "#{block} [#{data}-dialog] dialog"
trigger = ->(task) { "#{block} tr:not([hidden]) button[aria-label='Actions for #{task}']" }
cell = ->(id) { "#{block} tr[#{data}-row='#{id}']:not([hidden]) td[data-column-key='created']" }
issue_row = ->(id) { "#{block} tr[#{data}-row='#{id}']:not([hidden])" }
chevron = ->(group) { "#{block} tr:not([hidden]) button[#{data}-chevron][aria-label$='group #{group}']" }

# The groups shown, each with its count, and the ids of the issues shown.
groups = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{block} tbody > tr[#{data}-heading]".to_json})).filter((row) => !row.hidden)
      .map((row) => [row.getAttribute(#{"#{data}-heading".to_json}), row.querySelector(#{"[#{data}-count]".to_json}).textContent.trim()])
  JS
end
ids = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} tbody > tr[#{data}-row]".to_json})).filter((row) => !row.hidden).map((row) => row.getAttribute(#{"#{data}-row".to_json}))")
end
toasts = -> { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).filter((t) => !t.hasAttribute('data-closed')).map((t) => t.innerText.trim())") }
toasts_saying = ->(words) { toasts.().count { _1.include?(words) } }
open_dialog = -> { js("document.querySelector(#{dialog.to_json}).open") }
menu_open = -> { js("!!document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open]')") }
# The panel's details: its title and the id it shows, or nil with none.
pane = lambda do
  js(<<~JS)
    (() => {
      const pane = Array.from(document.querySelectorAll(#{"#{block} [#{data}-pane-for]".to_json})).find((each) => !each.hidden);
      return pane ? [pane.getAttribute(#{"#{data}-pane-for".to_json}), pane.querySelector('h3')?.textContent.trim()] : null;
    })()
  JS
end
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
# Brings an element to the middle of the window before a key reaches it.
reach = lambda do |selector|
  js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  sleep 0.2
end
query = lambda do |words|
  reach.(search)
  focus(search)
  type(words)
  soon.call { js(%(document.querySelector(#{"#{search}-menu [data-highlighted] [data-slot='astryx-component-power-search-item-label']".to_json})?.textContent)) == words.sub(/(\S+)\z/, '"\1"') }
  press("Enter")
end
view_options = lambda do |value|
  click(text: "View Options") unless visible?(text: "Group by")
  soon.call { visible?(text: "Group by") }
  click("input[name='table-grouped-group-by'][value='#{value}']")
end

everything = [ [ "In Progress", "6" ], [ "Todo", "12" ], [ "Backlog", "7" ], [ "Done", "5" ] ]

# --- at rest ---------------------------------------------------------------------

expect("the heading reads All Issues and the bar counts 30 issues") { text("#{block} h1") == "All Issues" && text(result_count) == "30 issues" }
expect("the issues stand in four status groups, counted 6, 12, 7 and 5") { groups.call == everything && ids.call.size == 30 }
expect("no details panel shows") { !visible?(panel) && !js("document.querySelector(#{handle.to_json}).getClientRects().length > 0") }
expect("the first row reads its glyph, id, title and subtitle") do
  text(issue_row.("1")).include?("TASK-1001") && text(issue_row.("1")).include?("Update user interface") &&
    text(issue_row.("1")).include?("› Update payment gateway integration")
end
expect("a group's chevron is named for its group and expanded") do
  attr(chevron.("In Progress"), "aria-label") == "Collapse group In Progress" && attr(chevron.("In Progress"), "aria-expanded") == "true"
end

# --- folding a group -----------------------------------------------------------------

click(chevron.("In Progress"))
expect("the chevron folds In Progress: its six rows hide, the chevron says Expand") do
  soon.call do
    attr(chevron.("In Progress"), "aria-expanded") == "false" && attr(chevron.("In Progress"), "aria-label") == "Expand group In Progress" &&
      ids.call.size == 24 && (ids.call & %w[1 2 3 16 17 18]).empty? && groups.call == everything
  end
end
click("#{block} tr[#{data}-heading='In Progress']:not([hidden]) .astryx-template-table-grouped-group > span")
expect("a press on the group's name opens it again") do
  soon.call { attr(chevron.("In Progress"), "aria-expanded") == "true" && ids.call.size == 30 }
end
focus(chevron.("Todo"))
press "Enter"
expect("Enter on a chevron folds its group too, once") do
  soon.call { attr(chevron.("Todo"), "aria-expanded") == "false" && ids.call.size == 18 }
end
press "Enter"
expect("and again opens it") { soon.call { attr(chevron.("Todo"), "aria-expanded") == "true" && ids.call.size == 30 } }

# --- grouping ----------------------------------------------------------------------------

click(chevron.("Done"))
soon.call { ids.call.size == 25 }
view_options.("priority")
expect("Priority regroups in the order the priorities first appear, every group open") do
  soon.call do
    groups.call == [ [ "Medium", "13" ], [ "High", "5" ], [ "Low", "4" ], [ "No priority", "7" ], [ "Urgent", "1" ] ] && ids.call.size == 30
  end
end
shot("priority")
view_options.("none")
expect("None shows the thirty issues with no group rows") { soon.call { groups.call.empty? && ids.call.size == 30 && ids.call.first == "1" } }
view_options.("assignee")
expect("Assignee groups by name: Olivia Martin first, three issues") do
  soon.call { groups.call.first == [ "Olivia Martin", "3" ] && groups.call.size == 10 }
end
view_options.("project")
expect("Project groups the eight issues of the payment project and the 22 without one under a dash") do
  soon.call { groups.call == [ [ "Payment gateway integration 2.0", "8" ], [ "—", "22" ] ] }
end
view_options.("status")
expect("Status brings the status groups back") { soon.call { groups.call == everything && ids.call.size == 30 } }
press "Escape"
soon.call { !visible?(text: "Group by") }

# --- the filter bar --------------------------------------------------------------------

query.("Title contains checkout")
expect("adding a filter token leaves the thirty rows, their groups and 30 issues as they are") do
  soon.call { js("document.querySelectorAll(#{"#{block} [data-slot='astryx-component-token']".to_json}).length") >= 1 } &&
    stays.call { ids.call.size == 30 && groups.call == everything && text(result_count) == "30 issues" }
end
click("#{block} [data-slot='astryx-component-power-search-clear']")
expect("Clear all removes the token and still leaves the thirty rows") do
  soon.call { js("document.querySelectorAll(#{"#{block} [data-slot='astryx-component-token']".to_json}).length").zero? && ids.call.size == 30 }
end

# --- the details panel ---------------------------------------------------------------------

click(cell.("4"))
expect("a row opens TASK-1004 in the panel, 360px wide, its row marked") do
  soon.call do
    pane.call == [ "4", "Testing code" ] && (width.(panel) - 360).abs < 1 && attr(handle, "aria-valuenow") == "360" && attr(issue_row.("4"), "aria-current") == "true"
  end
end
expect("the panel is a complementary landmark named Task details, with its metadata") do
  attr(panel, "role") == "complementary" && attr(panel, "aria-label") == "Task details" &&
    text("#{panel} [#{data}-pane-for='4']").include?("Todo") && text("#{panel} [#{data}-pane-for='4']").include?("William Kim") &&
    text("#{panel} [#{data}-pane-for='4']").include?("Payment gateway integration 2.0")
end
shot("details")
before = width.(panel)
reach.(handle)
focus(handle)
press "ArrowLeft"
expect("the handle's arrow keys resize the panel") { soon.call { (width.(panel) - before).abs >= 9 } }
click(cell.("7"))
expect("another row moves the panel to TASK-1007, which has labels") do
  soon.call { pane.call == [ "7", "Update payment gateway integration" ] && text("#{panel} [#{data}-pane-for='7']").include?("3rd Party") }
end
click("#{panel} [#{data}-pane-for='7'] button[aria-label='Close panel']")
expect("Close shuts the panel and hands focus back to the row") do
  soon.call { !visible?(panel) && pane.call.nil? && js("document.activeElement?.getAttribute('#{data}-row')") == "7" }
end
focus(issue_row.("5"))
press "Enter"
expect("Enter on a focused row opens its details") { soon.call { pane.call == [ "5", "Update backend code" ] } }
click("#{panel} [#{data}-pane-for='5'] button[aria-label='Close panel']")
soon.call { !visible?(panel) }

# --- a row's menu -------------------------------------------------------------------------------

click(trigger.("TASK-1001"))
soon.call { menu_open.() && visible?(text: "Edit issue") }
expect("the menu lists its six actions and a rule before Delete issue") do
  %w[Edit\ issue Assign\ to... Add\ label Duplicate Move\ to\ project Delete\ issue].all? { visible?(text: _1) }
end
click(text: "Edit issue")
expect("Edit issue toasts what it would do") { soon.call { toasts_saying.("Demo: editing TASK-1001 would open here") == 1 } }
expect("a menu choice opens no panel") { pane.call.nil? }
soon.call { !menu_open.() }
click(trigger.("TASK-1001"))
soon.call { menu_open.() && visible?(text: "Assign to...") }
click(text: "Assign to...")
expect("Assign to... toasts its own words") { soon.call { toasts_saying.("Demo: assigning TASK-1001 would happen here") == 1 } }
soon.call { !menu_open.() }

click(trigger.("TASK-1002"))
soon.call { menu_open.() && visible?(text: "Delete issue") }
click(text: "Delete issue")
expect("Delete issue asks first, naming TASK-1002, with Cancel focused") do
  soon.call do
    open_dialog.call && text("#{dialog} [data-slot='alert-dialog-title']") == "Delete TASK-1002?" &&
      text("#{dialog} [data-slot='alert-dialog-description']") == "This demo won't delete anything." &&
      js("document.activeElement?.getAttribute('data-slot')") == "alert-dialog-cancel"
  end
end
shot("confirm")
click("#{dialog} [data-slot='alert-dialog-cancel']")
expect("Cancel shuts it with focus back on the menu's button, the row still there") do
  soon.call do
    !open_dialog.call && js("document.activeElement?.getAttribute('aria-label')") == "Actions for TASK-1002" && ids.call.include?("2")
  end
end
click(trigger.("TASK-1003"))
soon.call { menu_open.() && visible?(text: "Delete issue") }
click(text: "Delete issue")
expect("a second Delete names its own issue") { soon.call { open_dialog.call && text("#{dialog} [data-slot='alert-dialog-title']") == "Delete TASK-1003?" } }
click("#{dialog} [data-slot='alert-dialog-action']")
expect("confirming toasts what would happen, once, and deletes nothing") do
  soon.call { !open_dialog.call && toasts_saying.("Demo: TASK-1003 would be deleted here") == 1 && ids.call.size == 30 }
end

# --- Create issue --------------------------------------------------------------------------------

click(text: "Create issue")
expect("Create issue opens its dialog with its four fields") do
  soon.call do
    visible?(text: "Create Issue") && visible?("#table-grouped-create-title") && visible?("#table-grouped-create-status") &&
      visible?("#table-grouped-create-priority") && visible?("#table-grouped-create-project")
  end
end
click("#table-grouped-create-status")
expect("a selector opens its list in the dialog") do
  soon.call { visible?(text: "In Progress") && js("document.querySelectorAll('[role=\"option\"]').length") >= 3 }
end
press "Escape"
shot("create")
soon.call { visible?(text: "Cancel") }
click(text: "Cancel")
expect("Cancel closes the dialog") { soon.call { !visible?(text: "Create Issue") } }

# --- the frame ---------------------------------------------------------------------------------------

click(cell.("4"))
soon.call { pane.call == [ "4", "Testing code" ] }
expect("the header, the table's region and the panel stay inside the frame") do
  js(<<~JS)
    (() => {
      const frame = document.querySelector(#{block.to_json}).getBoundingClientRect();
      const inside = (selector) => { const box = document.querySelector(selector).getBoundingClientRect(); return box.left >= frame.left - 1 && box.right <= frame.right + 1; };
      return inside(#{"#{block} [data-slot='astryx-component-layout-header']".to_json}) &&
        inside(#{"#{block} [data-slot='astryx-component-table']".to_json}) && inside(#{panel.to_json}) &&
        document.querySelector(#{block.to_json}).scrollWidth <= document.querySelector(#{block.to_json}).clientWidth + 1;
    })()
  JS
end
shot("frame")
