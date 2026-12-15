# frozen_string_literal: true

# The page at rest lists sixteen members sorted by name, nothing
# selected, the member count under the heading. A press on a heading's
# Sort button sorts ascending, descending and back, aria-sort and the
# button's description following. A row's box selects it: the toolbar
# replaces the count with "N selected", the heading's box goes mixed,
# then checked when every row is; Unselect All clears it. Change role
# writes a role into the selected rows; a member's menu suspends and
# reactivates, keeps Resend invite for an invited member, copies and
# toasts; Remove member and the toolbar's Remove ask first and then take
# the rows out. The More bulk actions button names itself in a tooltip
# on keyboard focus. Everything stays inside the frame at a phone's width.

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

block = "[data-slot='astryx-template-table']"
data = "data-astryx-template-table"
row = ->(member) { "#{block} tr[data-key='#{member}']" }
box = ->(member) { "#{row.(member)} [data-astryx-component-table-select]" }
all_box = "#{block} [data-astryx-component-table-select-all]"
sort_button = ->(column) { "#{block} th[data-sort-key='#{column}'] [data-astryx-component-table-sort-button]" }
heading = ->(column) { "#{block} th[data-column-key='#{column}']" }
trigger = ->(name) { "#{block} button[aria-label='Actions for #{name}']" }
bar = "#{block} [data-slot='astryx-component-table-selection-toolbar-bar']"
toolbar = "#{bar} [role='toolbar']"
selected_count = "#{block} [data-slot='astryx-component-table-selection-toolbar-count']"
count_line = "#{block} [#{data}-count]"
dialog = "#{block} [#{data}-dialog] dialog"
amelia = "15"
ava = "9"
charlotte = "13"
henry = "16"
william = "4"

# The members' names in the order their rows stand.
names = -> { js("Array.from(document.querySelectorAll(#{"#{block} tbody > tr[#{data}-row]".to_json})).map((row) => JSON.parse(row.getAttribute('#{data}-row')).name)") }
# What a sortable heading says: its aria-sort and its button's description.
sorted = lambda do |column|
  js(<<~JS)
    (() => {
      const cell = document.querySelector(#{heading.(column).to_json});
      const button = cell.querySelector('[data-astryx-component-table-sort-button]');
      const next = document.getElementById(button.getAttribute('aria-describedby'));
      return [cell.getAttribute('aria-sort'), next.textContent.trim()];
    })()
  JS
end
checked = ->(selector) { attr(selector, "aria-checked") }
shown = ->(selector) { js("(() => { const node = document.querySelector(#{selector.to_json}); return !!node && node.getClientRects().length > 0; })()") }
# The words of every toast on the page.
toasts = -> { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).filter((t) => !t.hasAttribute('data-closed')).map((t) => t.innerText.trim())") }
toasts_saying = ->(words) { toasts.().count { _1.include?(words) } }
menu_open = -> { js("!!document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open]')") }
close_menu = lambda do
  press "Escape"
  soon.call { !menu_open.() }
end

# --- at rest ---------------------------------------------------------------

expect("the heading, Invite member and the member count; the toolbar is hidden") do
  text("#{block} h1") == "Members" && visible?(text: "Invite member") && text(count_line) == "16 members" &&
    shown.(count_line) && !shown.(bar)
end
expect("sixteen members sorted by name, nobody selected") do
  names.().first(3) == [ "Amelia Novak", "Ava Taylor", "Charlotte Chen" ] && names.().size == 16 &&
    js("document.querySelectorAll(#{"#{block} tr[data-selected]".to_json}).length").zero? && checked.(all_box) == "false"
end
expect("Name is sorted ascending at load, its button says it sorts descending next") do
  soon.call { sorted.("name") == [ "ascending", "Sort descending" ] && sorted.("email") == [ nil, "Sort ascending" ] }
end
expect("each box is named for its member, the heading's for every row") do
  js("document.querySelector(#{box.(amelia).to_json}).labels?.[0]?.textContent.trim() ?? document.getElementById(document.querySelector(#{box.(amelia).to_json}).getAttribute('aria-labelledby'))?.textContent") == "Select Amelia Novak" &&
    js("document.querySelector(#{all_box.to_json}).labels?.[0]?.textContent.trim()") == "Select all rows"
end
expect("each row's menu is a ghost icon button named for its member, with no tooltip") do
  attr(trigger.("Amelia Novak"), "data-variant") == "ghost" &&
    js("document.querySelector(#{trigger.("Amelia Novak").to_json}).closest('[data-slot=\"tooltip\"]')").nil?
end

# --- sorting -----------------------------------------------------------------

click(sort_button.("role"))
expect("Role sorts by rank: the owner, the admins, the editors, the viewers, ties in their own order") do
  soon.call do
    names.() == [ "Olivia Martin", "Jackson Lee", "Mia Wilson", "Liam Patel", "Isabella Nguyen", "William Kim", "Lucas Brown",
                  "Ethan Jones", "Noah Garcia", "Charlotte Chen", "Amelia Novak", "Sofia Davis", "Ava Taylor", "Emma Rodriguez",
                  "James Okafor", "Henry Silva" ] && sorted.("role") == [ "ascending", "Sort descending" ] && sorted.("name") == [ nil, "Sort ascending" ]
  end
end
click(sort_button.("role"))
expect("a second press reverses it, the button now clearing the sort") do
  soon.call { names.().first(2) == [ "Sofia Davis", "Ava Taylor" ] && names.().last == "Olivia Martin" && sorted.("role") == [ "descending", "Clear sort" ] }
end
click(sort_button.("role"))
expect("a third press clears it: the members' own order") do
  soon.call { names.().first(3) == [ "Olivia Martin", "Jackson Lee", "Isabella Nguyen" ] && sorted.("role") == [ nil, "Sort ascending" ] }
end
click(sort_button.("lastActive"))
expect("Last active sorts by its date, never first") do
  soon.call { names.().first(3) == [ "Sofia Davis", "Emma Rodriguez", "James Okafor" ] && names.().last == "Noah Garcia" }
end
click("#{block} th[data-sort-key='name'] [data-slot='astryx-component-table-sort-label']")
expect("a press on a heading's label sorts too: back to names ascending") do
  soon.call { names.().first(2) == [ "Amelia Novak", "Ava Taylor" ] && sorted.("name") == [ "ascending", "Sort descending" ] }
end

# --- selection -----------------------------------------------------------------

click(box.(amelia))
click(box.(ava))
expect("two rows selected: the toolbar replaces the count, reading 2 selected") do
  soon.call { shown.(bar) && !shown.(count_line) && text(selected_count) == "2 selected" }
end
expect("the selected rows wear the wash and aria-selected; the heading's box is mixed") do
  attr(row.(amelia), "data-selected") == "true" && attr(row.(ava), "aria-selected") == "true" &&
    attr(row.(charlotte), "data-selected").nil? && checked.(all_box) == "mixed"
end
expect("the count is spoken politely") do
  soon.call { text("#{block} [data-slot='astryx-component-table-selection-toolbar-status']") == "2 selected" }
end
expect("the bar meets the header's sides and its rule, 16px under the heading's row") do
  js(<<~JS)
    (() => {
      const header = document.querySelector(#{"#{block} [data-slot='astryx-component-layout-header']".to_json}).getBoundingClientRect();
      const heading = document.querySelector(#{"#{block} h1".to_json}).closest('[data-slot="astryx-component-stack-item"]').parentElement.getBoundingClientRect();
      const box = document.querySelector(#{"#{bar} [data-slot='astryx-component-section']".to_json}).getBoundingClientRect();
      const near = (a, b) => Math.abs(a - b) <= 1.5;
      return near(box.left, header.left) && near(box.right, header.right) && near(box.bottom, header.bottom - 1) && near(box.top, heading.bottom + 16);
    })()
  JS
end
expect("the toolbar is named Bulk actions and holds Remove, More bulk actions and Unselect All") do
  attr(toolbar, "aria-label") == "Bulk actions" && visible?("#{toolbar} button[aria-label='More bulk actions']") &&
    js("Array.from(document.querySelectorAll(#{"#{toolbar} button".to_json})).map((b) => b.innerText.trim()).filter(Boolean)") == [ "Remove", "Unselect All" ]
end
shot("selected")
click(all_box)
expect("the heading's box selects every row") do
  soon.call { checked.(all_box) == "true" && text(selected_count) == "16 selected" && js("document.querySelectorAll(#{"#{block} tr[data-selected]".to_json}).length") == 16 }
end
click(box.(charlotte))
expect("unchecking one turns the heading's box mixed again") do
  soon.call { checked.(all_box) == "mixed" && text(selected_count) == "15 selected" }
end
click(text: "Unselect All")
expect("Unselect All clears the selection and brings the count back") do
  soon.call { !shown.(bar) && shown.(count_line) && checked.(all_box) == "false" && js("document.querySelectorAll(#{"#{block} tr[data-selected]".to_json}).length").zero? }
end
focus(box.(charlotte))
press " "
expect("Space on a focused box selects its row") do
  soon.call { attr(row.(charlotte), "data-selected") == "true" && text(selected_count) == "1 selected" }
end
press " "
expect("and again clears it") { soon.call { attr(row.(charlotte), "data-selected").nil? && !shown.(bar) } }

# --- the bulk menu -----------------------------------------------------------------

click(box.(amelia))
click(box.(ava))
soon.call { shown.(bar) }
click(sort_button.("role"))
soon.call { sorted.("role") == [ "ascending", "Sort descending" ] }
click("#{toolbar} button[aria-label='More bulk actions']")
expect("More bulk actions opens with Change role and Export") do
  soon.call { menu_open.() && visible?(text: "Change role") && visible?(text: "Export") }
end
click(text: "Change role")
expect("Change role opens its roles") do
  soon.call { visible?(text: "Owner") && visible?(text: "Admin") && visible?(text: "Editor") && visible?(text: "Viewer") }
end
shot("bulk-menu")
click("[data-astryx-template-table-role='admin']")
expect("Admin is written into both selected rows") do
  soon.call { text("#{row.(amelia)} [#{data}-role]") == "Admin" && text("#{row.(ava)} [#{data}-role]") == "Admin" && text("#{row.(charlotte)} [#{data}-role]") == "Editor" }
end
expect("a table sorted by role sorts again: both join the admins, in the members' own order") do
  soon.call { names.().first(6) == [ "Olivia Martin", "Jackson Lee", "Mia Wilson", "Ava Taylor", "Liam Patel", "Amelia Novak" ] }
end
soon.call { !menu_open.() }
click(sort_button.("name"))
soon.call { sorted.("name") == [ "ascending", "Sort descending" ] }
click("#{toolbar} button[aria-label='More bulk actions']")
soon.call { visible?(text: "Export") }
click(text: "Export")
expect("Export toasts the selection's count") do
  soon.call { toasts_saying.("Demo: 2 members would be exported here") == 1 }
end

# --- the More bulk actions tooltip -----------------------------------------------------

tip = "More bulk actions"
tip_open = -> { js("Array.from(document.querySelectorAll('[data-slot=\"tooltip-content\"]')).some((t) => t.getClientRects().length > 0 && !t.hasAttribute('data-closed') && t.innerText.trim() === #{tip.to_json})") }
3.times do |round|
  js("void document.querySelector(#{"#{toolbar} button[aria-label='More bulk actions']".to_json}).scrollIntoView({ block: 'center' })")
  wait(0.3)
  focus("#{toolbar} button")
  press "ArrowRight"
  expect("keyboard focus on More bulk actions shows its name (#{round + 1})") { soon.call { tip_open.() } }
  press "ArrowLeft"
  expect("leaving it hides the name (#{round + 1})") { soon.call { !tip_open.() } }
end
click(text: "Unselect All")
soon.call { !shown.(bar) }

# --- a member's menu ----------------------------------------------------------------

click(trigger.("Amelia Novak"))
expect("a member's menu: Edit, Copy email, Resend invite, Suspend member, a rule, Remove member") do
  soon.call do
    js("Array.from(document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open]')?.querySelectorAll('[role=\"menuitem\"]') ?? []).map((i) => i.innerText.trim())") ==
      [ "Edit member", "Copy email", "Resend invite", "Suspend member", "Remove member" ]
  end
end
expect("the row holding the open menu takes no wash") do
  js("getComputedStyle(document.querySelector(#{row.(amelia).to_json})).backgroundColor") == "rgba(0, 0, 0, 0)" ||
    js("document.querySelector(#{row.(amelia).to_json}).matches(':hover')")
end
expect("Resend invite is disabled for an active member") do
  js("document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open] [#{data}-act=\"resend\"]').getAttribute('aria-disabled')") == "true"
end
shot("row-menu")
click(text: "Resend invite")
expect("and choosing it does nothing") { stays.call { toasts_saying.("would be resent").zero? } }
close_menu.()

click(sort_button.("status"))
soon.call { sorted.("status") == [ "ascending", "Sort descending" ] }
click(trigger.("Amelia Novak"))
soon.call { visible?(text: "Suspend member") }
click(text: "Suspend member")
expect("Suspend member suspends: the dot, its label and the row's status") do
  soon.call do
    text("#{row.(amelia)} [#{data}-status-label]") == "Suspended" &&
      attr("#{row.(amelia)} [#{data}-status] .astryx-component-status-dot", "data-variant") == "neutral" &&
      attr("#{row.(amelia)} [#{data}-status] .astryx-component-status-dot", "aria-label") == "Suspended"
  end
end
expect("a table sorted by status sorts again: she joins the suspended at the end") do
  soon.call { names.().last(3) == [ "Lucas Brown", "James Okafor", "Amelia Novak" ] }
end
soon.call { !menu_open.() }
click(trigger.("Amelia Novak"))
expect("the menu now offers Reactivate member") { soon.call { visible?(text: "Reactivate member") } }
click(text: "Reactivate member")
expect("Reactivate member makes the member active again, back among the active") do
  soon.call do
    text("#{row.(amelia)} [#{data}-status-label]") == "Active" && attr("#{row.(amelia)} [#{data}-status] .astryx-component-status-dot", "data-variant") == "success" &&
      names.().last(2) == [ "Lucas Brown", "James Okafor" ]
  end
end
soon.call { !menu_open.() }
click(sort_button.("name"))
soon.call { sorted.("name") == [ "ascending", "Sort descending" ] }

click(trigger.("Emma Rodriguez"))
expect("an invited member can be sent the invite again, never suspended") do
  soon.call do
    item = ->(act) { js("document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open] [#{data}-act=\"#{act}\"]')?.getAttribute('aria-disabled')") }
    item.("resend").nil? && item.("suspend") == "true"
  end
end
shot("row-menu-invited")
click(text: "Resend invite")
expect("Resend invite toasts the address") { soon.call { toasts_saying.("Demo: the invite would be resent to emma.rodriguez@example.com here") == 1 } }
soon.call { !menu_open.() }

click(trigger.("Amelia Novak"))
soon.call { visible?(text: "Edit member") }
click(text: "Edit member")
expect("Edit member toasts") { soon.call { toasts_saying.("Demo: editing Amelia Novak would open here") == 1 } }
soon.call { !menu_open.() }
click(trigger.("Amelia Novak"))
soon.call { visible?(text: "Edit member") }
click(text: "Edit member")
expect("a second Edit member replaces the first toast") do
  wait(0.6)
  soon.call { toasts_saying.("Demo: editing Amelia Novak would open here") == 1 }
end
soon.call { !menu_open.() }
click(trigger.("Amelia Novak"))
soon.call { visible?(text: "Copy email") }
click(text: "Copy email")
expect("Copy email says whether the address was copied") do
  soon.call { toasts_saying.("Copied amelia.novak@example.com") + toasts_saying.("Could not copy amelia.novak@example.com") == 1 }
end
soon.call { !menu_open.() }
click(text: "Invite member")
expect("Invite member toasts") { soon.call { toasts_saying.("Demo: the invite form would open here") == 1 } }

# --- removal --------------------------------------------------------------------------

click(trigger.("Henry Silva"))
soon.call { visible?(text: "Remove member") }
click(text: "Remove member")
expect("Remove member asks first, naming the member, Cancel focused") do
  soon.call do
    js("document.querySelector(#{dialog.to_json}).open") && text("#{dialog} [data-slot='alert-dialog-title']") == "Remove Henry Silva?" &&
      text("#{dialog} [data-slot='alert-dialog-description']") == "They lose access to this workspace right away. You can invite them again later." &&
      js("document.activeElement?.getAttribute('data-slot')") == "alert-dialog-cancel"
  end
end
shot("confirm-one")
click("#{dialog} [data-slot='alert-dialog-action']")
expect("confirming takes the row out, and the count drops to 15") do
  soon.call { !js("document.querySelector(#{dialog.to_json}).open") && js("document.querySelector(#{row.(henry).to_json})").nil? && text(count_line) == "15 members" }
end

click(box.(amelia))
click(box.(ava))
soon.call { shown.(bar) }
click(text: "Remove")
expect("the toolbar's Remove asks about the selection by its count") do
  soon.call { js("document.querySelector(#{dialog.to_json}).open") && text("#{dialog} [data-slot='alert-dialog-title']") == "Remove 2 members?" }
end
shot("confirm-many")
click("#{dialog} [data-slot='alert-dialog-cancel']")
expect("Cancel keeps both rows and the selection") do
  soon.call { !js("document.querySelector(#{dialog.to_json}).open") && text(selected_count) == "2 selected" && names.().size == 15 }
end
click(text: "Remove")
soon.call { js("document.querySelector(#{dialog.to_json}).open") }
click("#{dialog} [data-slot='alert-dialog-action']")
expect("confirming removes both: 13 members, nothing selected, the toolbar gone") do
  soon.call do
    names.().size == 13 && !names.().include?("Amelia Novak") && !names.().include?("Ava Taylor") && text(count_line) == "13 members" &&
      !shown.(bar) && checked.(all_box) == "false"
  end
end

click(all_box)
soon.call { text(selected_count) == "13 selected" }
click(box.(charlotte))
soon.call { checked.(all_box) == "mixed" && text(selected_count) == "12 selected" }
click(trigger.("Charlotte Chen"))
soon.call { visible?(text: "Remove member") }
click(text: "Remove member")
soon.call { js("document.querySelector(#{dialog.to_json}).open") }
click("#{dialog} [data-slot='alert-dialog-action']")
expect("removing the one member left out leaves every row selected: the heading's box checks") do
  soon.call { names.().size == 12 && checked.(all_box) == "true" && text(selected_count) == "12 selected" && text(count_line) == "12 members" }
end
click(text: "Unselect All")
soon.call { !shown.(bar) }

# --- the frame ------------------------------------------------------------------------

click(box.(william))
soon.call { shown.(bar) }
expect("the header, the toolbar and the table's region stay inside the frame") do
  js(<<~JS)
    (() => {
      const frame = document.querySelector(#{block.to_json}).getBoundingClientRect();
      const inside = (selector) => { const box = document.querySelector(selector).getBoundingClientRect(); return box.left >= frame.left - 1 && box.right <= frame.right + 1; };
      return inside(#{"#{block} [data-slot='astryx-component-layout-header']".to_json}) &&
        inside(#{"#{block} [role='toolbar']".to_json}) && inside(#{"#{block} [data-slot='astryx-component-table']".to_json}) &&
        document.querySelector(#{block.to_json}).scrollWidth <= document.querySelector(#{block.to_json}).clientWidth + 1;
    })()
  JS
end
shot("frame")
