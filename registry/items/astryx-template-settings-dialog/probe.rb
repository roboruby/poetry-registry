# frozen_string_literal: true

# The block at rest shows the Profile panel, its row marked in the side
# navigation. Wider than 640px: a navigation row shows its panel; the
# search finds "theme" in one result, ArrowDown wraps on it and Enter opens
# Appearance and empties the box; "se" finds five, ArrowDown and ArrowUp
# move and wrap, the pointer highlights the row it rests on, and a click
# opens its panel; a query that finds nothing says so, and Escape empties
# it. A shortcut's keys record a new chord (a modifier alone waits, Escape
# cancels), which shows in its keys with a reset button and Reset all; its
# switch turns it off ("No shortcut", held, the tooltip "Enable"), Reset
# and Reset all bring the bindings back. Delete my account asks first, and
# its action shows the toast; a demo button's toast is replaced by a second
# press. The interface font sets the preview's face, API access frees the
# webhook field. At a phone's width the strip replaces the side
# navigation, a strip button shows its panel, the search's results replace
# the strip and the panel, and nothing is wider than the dialog.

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

block = "[data-slot='astryx-template-settings-dialog']"
mark = ->(name, value = "") { "#{block} [data-astryx-template-settings-dialog-#{name}='#{value}']" }
shown = -> { js("Array.from(document.querySelectorAll('[data-astryx-template-settings-dialog-panel]')).filter((page) => !page.hidden).map((page) => page.getAttribute('data-astryx-template-settings-dialog-panel'))") }
on_panel = ->(panel) { shown.call == [ panel ] && visible?(mark.("panel", panel)) }
results = lambda do |list|
  js("Array.from(document.querySelectorAll('##{list} [data-astryx-template-settings-dialog-result]')).filter((row) => row.checkVisibility())" \
     ".map((row) => row.querySelector('[data-slot=\"item-title\"], [data-slot$=\"title\"]')?.innerText.trim() || row.innerText.split('\\n')[0].trim())")
end
highlighted = ->(list) { js("document.querySelector('##{list} [data-astryx-template-settings-dialog-result][aria-selected=\"true\"]')?.id ?? null") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
tip = ->(id) { js("document.getElementById('#{id}-content')?.innerText.trim() ?? null") }
key = lambda do |target, name, mods = {}|
  js("document.querySelector(#{target.to_json}).dispatchEvent(new KeyboardEvent('keydown', { key: #{name.to_json}, bubbles: true, cancelable: true, " \
     "ctrlKey: #{mods[:ctrl] ? true : false}, shiftKey: #{mods[:shift] ? true : false}, altKey: #{mods[:alt] ? true : false} }))")
end
narrow = js("document.querySelector(#{block.to_json}).getBoundingClientRect().width") <= 640

expect("at rest the Profile panel shows, alone") { soon.call { on_panel.("profile") } }
expect("the panel is 1120px wide, or its box less 16px a side") do
  js("(() => { const panel = document.querySelector('.astryx-template-settings-dialog-panel').getBoundingClientRect(); " \
     "const room = document.querySelector(#{block.to_json}).getBoundingClientRect(); " \
     "return Math.abs(panel.width - Math.min(1120, room.width - 32, innerWidth - 32)) < 1 && panel.height <= room.height - 31 })()")
end
expect("both search boxes are their own list's combobox, closed at rest") do
  { "settings-search" => "settings-results", "settings-narrow-search" => "settings-narrow-results" }.all? do |box, list|
    attr("##{box}", "role") == "combobox" && attr("##{box}", "aria-autocomplete") == "list" &&
      attr("##{box}", "aria-controls") == list && attr("##{box}", "aria-expanded") == "false" && attr("##{box}", "aria-activedescendant").nil?
  end
end

if narrow
  # --- the phone's form -------------------------------------------------------

  expect("the strip and the title row show, the side navigation does not") do
    visible?("#{block} .astryx-template-settings-dialog-strip") && visible?("#settings-narrow-title") &&
      !visible?("#{block} .astryx-template-settings-dialog-nav") && !visible?("#{block} .astryx-template-settings-dialog-close")
  end
  expect("the strip marks Profile, secondary, the others ghost") do
    attr(mark.("tab", "profile"), "data-variant") == "secondary" && attr(mark.("tab", "billing"), "data-variant") == "ghost"
  end
  shot("phone")
  expect("nothing is wider than the dialog") do
    js("(() => { const panel = document.querySelector('.astryx-template-settings-dialog-panel'); const edge = panel.getBoundingClientRect(); " \
       "return panel.scrollWidth <= panel.clientWidth && Array.from(panel.querySelectorAll('*')).every((element) => { " \
       "if (element.closest('.astryx-template-settings-dialog-strip')) return true; const box = element.getBoundingClientRect(); " \
       "return box.width <= 1 || box.height <= 1 || (box.left >= edge.left - 0.5 && box.right <= edge.right + 0.5); }); })()")
  end
  js("document.querySelector(#{mark.('tab', 'billing').to_json}).scrollIntoView({ block: 'center', inline: 'center' })")
  click(mark.("tab", "billing"))
  expect("a strip button shows its panel and takes the secondary look") do
    soon.call { on_panel.("billing") && attr(mark.("tab", "billing"), "data-variant") == "secondary" && attr(mark.("tab", "profile"), "data-variant") == "ghost" }
  end
  focus("#settings-narrow-search")
  type("se")
  expect("a query's results replace the strip and the panel") do
    soon.call do
      results.("settings-narrow-results").size == 5 && !visible?("#{block} .astryx-template-settings-dialog-strip") &&
        !visible?(mark.("panel", "billing"))
    end
  end
  shot("phone-search")
  press("Enter")
  expect("Enter opens the first result's panel and empties the box") do
    soon.call { on_panel.("security") && value("#settings-narrow-search") == "" && visible?("#{block} .astryx-template-settings-dialog-strip") }
  end
else
  # --- the side navigation ----------------------------------------------------

  expect("the side navigation shows and marks Profile; the strip does not show") do
    visible?("#{block} .astryx-template-settings-dialog-nav") && !visible?("#{block} .astryx-template-settings-dialog-strip") &&
      attr(mark.("link", "profile"), "aria-current") == "page"
  end
  expect("the dialog's heading is Settings, at outline level 1") { text("#settings-title") == "Settings" && attr("#settings-title", "aria-level") == "1" }
  expect("the pane's close button is named Close") { attr(mark.("close"), "aria-label") == "Close" }

  # Search: one result, the wrap on it, Enter.
  focus("#settings-search")
  type("theme")
  expect("theme finds Color theme alone, the box its combobox") do
    soon.call do
      results.("settings-results") == [ "Color theme" ] && attr("#settings-search", "role") == "combobox" &&
        attr("#settings-search", "aria-controls") == "settings-results" && attr("#settings-search", "aria-expanded") == "true" &&
        attr("#settings-search", "aria-activedescendant") == "settings-result-4"
    end
  end
  expect("the results replace the sections") { !visible?("#{block} .astryx-template-settings-dialog-section") }
  press("ArrowDown")
  expect("ArrowDown wraps on the one result") { soon.call { highlighted.("settings-results") == "settings-result-4" } }
  press("Enter")
  expect("Enter opens Appearance and empties the box") do
    soon.call do
      on_panel.("appearance") && value("#settings-search") == "" && attr(mark.("link", "appearance"), "aria-current") == "page" &&
        attr(mark.("link", "profile"), "aria-current").nil? && visible?("#{block} .astryx-template-settings-dialog-section")
    end
  end

  # Search: five results, the arrows, the pointer, a click.
  type("se")
  expect("se finds five settings, the first highlighted") do
    soon.call do
      results.("settings-results") == [ "Two-factor authentication", "Active sessions", "Plan", "Time zone", "Read receipts" ] &&
        highlighted.("settings-results") == "settings-result-1"
    end
  end
  shot("search")
  press("ArrowDown")
  expect("ArrowDown highlights the second") { soon.call { highlighted.("settings-results") == "settings-result-2" && attr("#settings-search", "aria-activedescendant") == "settings-result-2" } }
  press("ArrowUp")
  press("ArrowUp")
  expect("ArrowUp wraps to the last") { soon.call { highlighted.("settings-results") == "settings-result-10" } }
  hover("#settings-result-3")
  expect("the pointer highlights the row it rests on") { soon.call { highlighted.("settings-results") == "settings-result-3" } }
  click("#settings-result-9")
  expect("a click opens its panel and empties the box") { soon.call { on_panel.("language") && value("#settings-search") == "" } }

  # A query that finds nothing; Escape.
  focus("#settings-search")
  type("zzzz")
  expect("a query that finds nothing says so") do
    soon.call do
      text("#{block} .astryx-template-settings-dialog-nav .astryx-template-settings-dialog-empty") ==
        "No settings found Try theme, notifications, or sessions." && attr("#settings-search", "aria-expanded") == "false" &&
        !visible?("#settings-results")
    end
  end
  press("Escape")
  expect("Escape empties the box first, and the sections come back") do
    soon.call { value("#settings-search") == "" && visible?("#{block} .astryx-template-settings-dialog-section") && on_panel.("language") }
  end

  # --- keyboard shortcuts -----------------------------------------------------

  click(mark.("link", "shortcuts"))
  expect("Keyboard shortcuts shows its keys") { soon.call { on_panel.("shortcuts") && attr(mark.("chord", "search"), "aria-label") == "Mod + K" } }
  hover(mark.("chord", "new"))
  expect("a chord's tooltip says Click to change") { soon.call { tip.("settings-shortcut-new-chord") == "Click to change" && visible?("#settings-shortcut-new-chord-content") } }
  click(mark.("chord", "search"))
  expect("its keys give way to the recorder, which takes focus") do
    soon.call do
      visible?(mark.("recorder", "search")) && !visible?(mark.("chord", "search")) &&
        js("document.activeElement?.id") == "settings-shortcut-search-recorder"
    end
  end
  key.("#settings-shortcut-search-recorder", "Shift", shift: true)
  expect("a modifier alone waits") { stays.call { visible?(mark.("recorder", "search")) } }
  key.("#settings-shortcut-search-recorder", "j", ctrl: true)
  expect("Ctrl+J is recorded into the keys") do
    soon.call do
      !visible?(mark.("recorder", "search")) && visible?(mark.("chord", "search")) && attr(mark.("chord", "search"), "aria-label") == "Mod + J" &&
        text(mark.("keys", "search")).end_with?("J") && !text(mark.("keys", "search")).include?("K")
    end
  end
  expect("the shortcut gains its reset button, and Reset all shows") do
    visible?(mark.("reset", "search")) && visible?(mark.("reset-all")) &&
      attr(mark.("reset", "search"), "aria-label") == "Reset Search everything to its default"
  end
  shot("shortcuts")
  click(mark.("chord", "new"))
  expect("another recorder opens") { soon.call { visible?(mark.("recorder", "new")) } }
  press("Escape")
  expect("Escape cancels: the keys come back unchanged, focus on them") do
    soon.call do
      !visible?(mark.("recorder", "new")) && attr(mark.("chord", "new"), "aria-label") == "Mod + N" &&
        js("document.activeElement?.getAttribute('data-astryx-template-settings-dialog-chord')") == "new"
    end
  end
  click("#{mark.('switch', 'save')} [role='switch']")
  expect("a switch turned off reads No shortcut, held, and its tooltip offers Enable") do
    soon.call do
      attr(mark.("chord", "save"), "aria-label") == "No shortcut" && attr(mark.("chord", "save"), "aria-disabled") == "true" &&
        text(mark.("keys", "save")) == "No shortcut" && tip.("settings-shortcut-save-toggle") == "Enable" &&
        tip.("settings-shortcut-save-chord") == "Switch it on to rebind it"
    end
  end
  click(mark.("chord", "save"))
  expect("a press on its held keys records nothing") { stays.call { !visible?(mark.("recorder", "save")) } }
  click(mark.("reset", "search"))
  expect("Reset brings the binding back and goes") { soon.call { attr(mark.("chord", "search"), "aria-label") == "Mod + K" && !visible?(mark.("reset", "search")) } }
  click(mark.("reset-all"))
  expect("Reset all switches every shortcut back on at its binding, and goes") do
    soon.call do
      attr("#settings-shortcut-save-switch", "aria-checked") == "true" && attr(mark.("chord", "save"), "aria-label") == "Mod + S" &&
        attr(mark.("chord", "save"), "aria-disabled").nil? && !visible?(mark.("reset-all"))
    end
  end

  # --- appearance, developer --------------------------------------------------

  click(mark.("link", "appearance"))
  expect("Appearance's System card is chosen") { soon.call { js("document.querySelector('input[name=\"settings-theme\"]:checked')?.value") == "system" } }
  click(text: "Dark")
  expect("a theme card chooses its theme") { soon.call { js("document.querySelector('input[name=\"settings-theme\"]:checked')?.value") == "dark" } }
  click("#settings-font")
  click(text: "Serif")
  expect("the interface font sets the preview's face") do
    soon.call { attr("#{block} .astryx-template-settings-dialog-font", "data-astryx-template-settings-dialog-font") == "serif" }
  end
  click(mark.("link", "developer"))
  expect("the webhook field waits on API access") { soon.call { on_panel.("developer") && attr("#settings-webhook-url", "aria-disabled") == "true" } }
  click("#settings-api-access")
  expect("API access frees the webhook field") { soon.call { attr("#settings-webhook-url", "aria-disabled").nil? } }

  # --- privacy and the toasts -------------------------------------------------

  click(mark.("link", "privacy"))
  click(text: "Request export")
  click(text: "Request export")
  expect("a demo button's toast shows once, a second press replacing it") do
    soon.call { toasts.call.count("Demo: a data export request would be sent here") == 1 }
  end
  click(text: "Delete")
  expect("Delete my account asks first") do
    soon.call { js("Array.from(document.querySelectorAll('dialog[open]')).some((dialog) => dialog.innerText.includes('Delete your account?'))") }
  end
  click(text: "Delete account")
  expect("its action closes the question and shows the toast") do
    soon.call do
      js("document.querySelectorAll('dialog[open]').length") == 0 && toasts.call.include?("Demo: your account would be deleted here")
    end
  end
end
