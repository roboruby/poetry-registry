# frozen_string_literal: true

# The block at rest shows Personal info, its row marked in the side
# navigation. Wider than 768px: a navigation row shows its section and
# moves the mark; the Login & security tabs show their panels; a switch
# toggles; a row without a section shows its demo toast, and a second
# press replaces it; Edit opens one row at a time with its field focused,
# Save shows the new value and Cancel keeps what was typed, focus back on
# Edit; a selector's choice becomes its row's value. At a phone's width
# the list shows alone with chevrons and no mark, a row drills into its
# section with the back button focused and the subheadings at level 2,
# nothing is wider than the block, and Back returns to the list with
# focus on that row.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-settings-sidebar']"
mark = ->(name, value = "") { "#{block} [data-astryx-template-settings-sidebar-#{name}='#{value}']" }
shown = lambda do
  js("Array.from(document.querySelectorAll('[data-astryx-template-settings-sidebar-section]')).filter((section) => !section.hidden)" \
     ".map((section) => section.getAttribute('data-astryx-template-settings-sidebar-section'))")
end
on_section = ->(section) { shown.call == [ section ] && visible?(mark.("section", section)) }
current = -> { js("Array.from(document.querySelectorAll(#{"#{block} [aria-current=\"page\"]".to_json})).map((row) => row.getAttribute('data-astryx-template-settings-sidebar-nav'))") }
focused = ->(name) { js("document.activeElement?.getAttribute('data-astryx-template-settings-sidebar-#{name}') ?? null") }
value_of = ->(row) { js("document.querySelector(#{mark.('row', row).to_json} + ' [data-astryx-template-settings-sidebar-value]').innerText.trim()") }
open_rows = -> { js("Array.from(document.querySelectorAll('[data-astryx-template-settings-sidebar-open]')).filter((part) => !part.hidden).map((part) => part.closest('[data-astryx-template-settings-sidebar-row]').getAttribute('data-astryx-template-settings-sidebar-row'))") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# Every box inside the block sits inside its edges (1px boxes are visually hidden labels).
inside = lambda do
  js("(() => { const root = document.querySelector(#{block.to_json}); const edge = root.getBoundingClientRect(); " \
     "return Array.from(root.querySelectorAll('*')).filter((element) => element.checkVisibility()).every((element) => { const box = element.getBoundingClientRect(); " \
     "return box.width <= 1 || box.height <= 1 || (box.left >= edge.left - 0.5 && box.right <= edge.right + 0.5); }); })()")
end
narrow = js("document.querySelector(#{block.to_json}).getBoundingClientRect().width") <= 768

if narrow
  # --- the phone's form -------------------------------------------------------

  expect("at rest the list shows alone, its rows ending in chevrons, none marked") do
    soon.call do
      visible?(mark.("nav", "personal")) && !visible?(mark.("section", "personal")) && current.call.empty? &&
        js("document.querySelector(#{mark.('nav', 'personal').to_json}).closest('[data-slot=\"astryx-component-item\"]').hasAttribute('data-selected')") == false &&
        js("Array.from(document.querySelectorAll(#{"#{block} .astryx-template-settings-sidebar-nav [data-slot=\"item-actions\"]".to_json})).filter((part) => part.checkVisibility()).length") == 8
    end
  end
  expect("the list fills the block's width") do
    js("Math.abs(document.querySelector(#{"#{block} .astryx-template-settings-sidebar-panel".to_json}).getBoundingClientRect().width - document.querySelector(#{block.to_json}).getBoundingClientRect().width) < 1")
  end
  expect("nothing in the list is wider than the block") { inside.call }
  shot("phone-list")

  js("void document.querySelector(#{mark.('nav', 'privacy').to_json}).scrollIntoView({ block: 'center' })")
  click(mark.("nav", "privacy"))
  expect("a row drills into its section alone, the back button focused, the list gone") do
    soon.call { on_section.("privacy") && !visible?(mark.("nav", "privacy")) && focused.("back") == "" && visible?("#{mark.('section', 'privacy')} [role='toolbar']") }
  end
  expect("the toolbar is named for the way back, the title is the page's heading and the section's own h2 gives way") do
    attr("#{mark.('section', 'privacy')} [role='toolbar']", "aria-label") == "Back to Account settings — Privacy" &&
      js("Array.from(document.querySelectorAll(#{mark.('section', 'privacy').to_json} + ' h2')).filter((heading) => heading.checkVisibility()).map((heading) => [heading.innerText.trim(), heading.getAttribute('aria-level')])") == [ [ "Privacy", "1" ] ]
  end
  expect("the section's subheadings read as level 2") do
    js("Array.from(document.querySelectorAll(#{mark.('section', 'privacy').to_json} + ' h3')).map((heading) => heading.getAttribute('aria-level'))") == %w[2 2 2 2]
  end
  expect("nothing in the section is wider than the block") { inside.call }
  shot("phone-section")

  click("#{mark.('section', 'privacy')} [data-astryx-template-settings-sidebar-back]")
  expect("Back returns to the list, focus on the section's row") do
    soon.call { visible?(mark.("nav", "privacy")) && !visible?(mark.("section", "privacy")) && focused.("nav") == "privacy" }
  end
  click(mark.("nav", "security"))
  expect("another row drills into its section") { soon.call { on_section.("security") && focused.("back") == "" } }
  shot("phone-security")
else
  # --- the wide form ----------------------------------------------------------

  expect("at rest Personal info shows alone, its row marked as the page") do
    soon.call { on_section.("personal") && current.call == [ "personal" ] && visible?(mark.("nav", "personal")) }
  end
  expect("the rows' chevrons and the back toolbar do not show") do
    js("Array.from(document.querySelectorAll(#{"#{block} [data-slot=\"item-actions\"]".to_json})).every((part) => !part.checkVisibility())") &&
      !visible?("#{mark.('section', 'personal')} [role='toolbar']")
  end
  expect("the subheadings carry no level of their own") do
    js("Array.from(document.querySelectorAll(#{"#{block} [data-astryx-template-settings-sidebar-subheading]".to_json})).every((heading) => !heading.hasAttribute('aria-level'))")
  end

  # Edit in place.
  click(mark.("edit", "legal-name"))
  expect("Edit opens its row with the field focused") do
    soon.call { open_rows.call == [ "legal-name" ] && js("document.activeElement?.id") == "settings-sidebar-legal-name" }
  end
  shot("edit")
  js("document.getElementById('settings-sidebar-legal-name').select()")
  type("Alex J. Smith")
  click(mark.("edit", "email"))
  expect("another row's Edit closes the first and opens its own") do
    soon.call { open_rows.call == [ "email" ] && js("document.activeElement?.id") == "settings-sidebar-email" }
  end
  expect("the closed row shows what was typed") { value_of.("legal-name") == "Alex J. Smith" }
  js("document.getElementById('settings-sidebar-email').select()")
  type("sam@example.com")
  click(text: "Cancel")
  expect("Cancel closes the row, keeps the typed value and focuses Edit") do
    soon.call { open_rows.call.empty? && value_of.("email") == "sam@example.com" && focused.("edit") == "email" }
  end
  click(mark.("edit", "preferred-name"))
  type("Sam")
  click(text: "Save")
  expect("Save shows the new value in place of Not provided") do
    soon.call { open_rows.call.empty? && value_of.("preferred-name") == "Sam" && focused.("edit") == "preferred-name" }
  end
  click(mark.("edit", "preferred-name"))
  js("document.getElementById('settings-sidebar-preferred-name').select()")
  press("Backspace")
  click(text: "Save")
  expect("an emptied row reads Not provided") { soon.call { value_of.("preferred-name") == "Not provided" } }
  shot("edited")

  # Login & security and its tabs.
  click(mark.("nav", "security"))
  expect("a navigation row shows its section and moves the mark") do
    soon.call { on_section.("security") && current.call == [ "security" ] }
  end
  expect("the Login tab's panel shows, Shared access's does not") do
    visible?("#settings-sidebar-login-panel") && !visible?("#settings-sidebar-shared-panel")
  end
  shot("security")
  click("#settings-sidebar-shared-tab")
  expect("Shared access shows its panel") do
    soon.call { visible?("#settings-sidebar-shared-panel") && !visible?("#settings-sidebar-login-panel") && attr("#settings-sidebar-shared-tab", "aria-selected") == "true" }
  end
  shot("shared")
  click("#settings-sidebar-login-tab")
  expect("Login shows its panel again") { soon.call { visible?("#settings-sidebar-login-panel") && !visible?("#settings-sidebar-shared-panel") } }

  # Privacy's switches.
  click(mark.("nav", "privacy"))
  expect("Privacy shows") { soon.call { on_section.("privacy") && current.call == [ "privacy" ] } }
  switch = "#settings-sidebar-read-receipts"
  expect("its switches start on") { attr(switch, "aria-checked") == "true" }
  click(switch)
  expect("a switch toggles off") { soon.call { attr(switch, "aria-checked") == "false" } }
  click(switch)
  expect("and on again") { soon.call { attr(switch, "aria-checked") == "true" } }
  shot("privacy")

  # Languages & currency: a selector row.
  click(mark.("nav", "languages"))
  expect("Languages & currency shows") { soon.call { on_section.("languages") && value_of.("language") == "English (Canada)" } }
  click(mark.("edit", "language"))
  expect("Edit opens the language row with its selector focused") do
    soon.call { open_rows.call == [ "language" ] && js("document.activeElement?.id") == "settings-sidebar-language" }
  end
  shot("language-edit")
  click("#settings-sidebar-language")
  expect("the selector opens its list") { soon.call { visible?("[role='option']") } }
  click(text: "French")
  click(text: "Save")
  expect("the chosen language becomes the row's value") { soon.call { open_rows.call.empty? && value_of.("language") == "French" } }

  # Rows without a section show their demo toast.
  click(mark.("toast", "nav-notifications"))
  expect("Notifications shows its demo toast") { soon.call { toasts.call == [ "Demo: Notifications settings would open here" ] } }
  expect("the section and its mark stay") { on_section.("languages") && current.call == [ "languages" ] }
  click(mark.("toast", "nav-notifications"))
  expect("a second press replaces the toast") { soon.call { toasts.call.count("Demo: Notifications settings would open here") == 1 } }
  click(mark.("toast", "hosting-tools"))
  expect("Professional hosting tools shows its own toast") do
    soon.call { toasts.call.include?("Demo: professional hosting tools would open here") }
  end
end
