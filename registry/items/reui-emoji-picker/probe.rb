# frozen_string_literal: true

# The pickers draw their grid once emojibase's data arrives. The inline
# picker searches (a word, then one that matches nothing: the empty
# state), picks by click and by keyboard (the value, the hidden field and
# one change event each), changes the skin tone (stored, and the grid's
# hands follow) and jumps to a category. The composer's popover opens
# from its trigger with focus in its search, inserts a pick into its
# field and closes; Escape closes the page icon's and returns focus to
# its trigger, whose Remove and Random buttons command it. The team
# picker shows its custom emoji in their own category first. Every state
# that follows an event is polled until it holds.

# Polls until the block holds or the deadline passes.
soon = lambda do |seconds = 4, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

inline = "#reui-emoji-picker-inline"
cells = ->(scope) { js(%(document.querySelectorAll(#{"#{scope} [data-slot='reui-emoji-picker-emoji']".to_json}).length)).to_i }
# The panel a popover picker opens: found through its trigger, since the
# popover moves to the end of the page while open.
panel_of = ->(id) { %(document.getElementById(document.querySelector("##{id} [data-reui-emoji-picker-trigger]").getAttribute("aria-controls"))) }
open_of = ->(id) { js(%(#{panel_of.(id)}.hasAttribute("data-open"))) }
# Closed and done closing: the panel is hidden again.
shut_of = ->(id) { js(%(#{panel_of.(id)}.hidden)) }
reveal = ->(selector) { js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }))) }
# Clicks a trigger once it is on screen and has held still between two
# looks. A popover that finishes closing hands focus back to its trigger,
# and that focus can scroll the page; under load it lands late.
steady_click = lambda do |selector|
  last = nil
  soon.call do
    now = js(%((() => { const t = document.querySelector(#{selector.to_json}); const b = t.getBoundingClientRect();
      const at = document.elementFromPoint(b.left + b.width / 2, b.top + b.height / 2);
      return [ Math.round(b.left), Math.round(b.top), Math.round(scrollY), !!at && t.contains(at) ].join(","); })()))
    held = now == last && now.end_with?("true")
    last = now
    held
  end
  click selector
end

js(%(void (() => { window.reuiEmojiChanges = [];
  document.addEventListener("community--reui-emoji-picker:change", (event) =>
    window.reuiEmojiChanges.push([ event.target.id, event.detail.value, event.detail.emoji ? event.detail.emoji.label : "", event.detail.skinTone ].join("|"))); })()))
changes = -> { js("window.reuiEmojiChanges.join(',')") }

expect("the inline grid fills once the data arrives") { soon.call(20) { cells.(inline) > 1000 } }
expect("its skeleton rows are gone and the list is no longer busy") do
  soon.call { js(%(document.querySelector("#{inline} [data-slot='reui-emoji-picker-loading']").hidden)) && attr("#{inline}-list", "aria-busy").nil? }
end
expect("the first section is Smileys & emotion, its tab current") do
  text("#{inline} [data-slot='reui-emoji-picker-section-header']") == "Smileys & emotion" &&
    attr("#{inline} [data-slot='tabs-trigger'][data-value='smileys']", "aria-selected") == "true"
end

search = "#{inline} [data-reui-emoji-picker-search]"
reveal.(search)
focus search
type "cat"
expect("a search shows one section of results, the best match highlighted") do
  soon.call do
    text("#{inline} [data-slot='reui-emoji-picker-section-header']") == "Search results" &&
      js(%(document.querySelector(#{search.to_json}).getAttribute("aria-activedescendant") === "reui-emoji-picker-inline-list-0-0"))
  end
end
expect("the clear button shows while there is a query") { !js(%(document.querySelector("#{inline} [data-reui-emoji-picker-clear]").hidden)) }
type "zzqx"
expect("a query that matches nothing shows the empty state") do
  soon.call { cells.(inline).zero? && !js(%(document.querySelector("#{inline} [data-slot='reui-emoji-picker-empty']").hidden)) }
end
click "#{inline} [data-reui-emoji-picker-clear] button"
expect("clearing the search brings the sections back") do
  soon.call { text("#{inline} [data-slot='reui-emoji-picker-section-header']") == "Smileys & emotion" && cells.(inline) > 1000 }
end

first = "#{inline}-list-0-0"
click first
expect("a click picks the emoji: the value and the hidden field") do
  soon.call { attr(inline, "data-community--reui-emoji-picker-value-value") == "😀" && value("#{inline} [data-slot='reui-emoji-picker-field']") == "😀" }
end
expect("the pick dispatched one change with the value and the emoji") { soon.call { changes.() == "reui-emoji-picker-inline|😀|grinning face|0" } }
expect("the picked cell is marked selected") { soon.call { attr(first, "aria-selected") == "true" && attr(first, "data-selected") == "true" } }

focus search
press "ArrowDown"
press "ArrowRight"
# The pointer still rests on the picked cell, so the arrows move on from it.
expect("the arrows move the highlight through the grid, the search keeping focus") do
  soon.call do
    js(%(document.querySelector(#{search.to_json}).getAttribute("aria-activedescendant"))) == "reui-emoji-picker-inline-list-1-1" &&
      js("document.activeElement.hasAttribute('data-reui-emoji-picker-search')") &&
      attr("#{inline}-list-1-1", "data-keyboard") == ""
  end
end
press "Enter"
expect("Enter picks the highlighted emoji") { soon.call { attr(inline, "data-community--reui-emoji-picker-value-value") == "🙃" } }

tone_button = "#{inline} [data-reui-emoji-picker-tone-button]"
reveal.(tone_button)
click tone_button
tone_menu = %(document.getElementById(document.querySelector(#{tone_button.to_json}).getAttribute("aria-controls")))
expect("the skin tone menu opens with its six tones") { soon.call { js(%(#{tone_menu}.querySelectorAll('[role="menuitemradio"]').length)) == 6 && js(%(#{tone_menu}.hasAttribute("data-open"))) } }
js(%(void #{tone_menu}.querySelector('[role="menuitemradio"][data-value="3"]').click()))
expect("a tone is stored and the button names it") do
  soon.call { js("localStorage.getItem('reui-emoji-picker-skin-tone')") == "3" && attr(tone_button, "aria-label") == "Skin tone: Medium" }
end
reveal.(search)
focus search
type "thumbs up"
expect("emoji that take a tone are drawn in it") do
  soon.call { text("#{inline}-list-0-0") == "👍🏽" }
end
click "#{inline} [data-reui-emoji-picker-clear] button"

nature = "#{inline} [data-slot='tabs-trigger'][data-value='nature']"
expect("the category tabs are enabled once the data is in") { !js(%(document.querySelector(#{nature.to_json}).disabled)) }
click nature
expect("a tab jumps the grid to its section and becomes current") do
  soon.call do
    js(%((() => { const list = document.getElementById("reui-emoji-picker-inline-list");
      const section = list.querySelector('[data-section="nature"]'); return Math.abs(list.scrollTop - section.offsetTop) <= 1; })())) &&
      attr(nature, "aria-selected") == "true"
  end
end

composer = "reui-emoji-picker-composer"
trigger = "##{composer} [data-reui-emoji-picker-trigger]"
reveal.(trigger)
wait 0.2
click trigger
expect("the composer's popover opens from its trigger") { soon.call { open_of.(composer) } }
expect("focus moves to the popover's search") { soon.call { js("document.activeElement.hasAttribute('data-reui-emoji-picker-search')") && js(%(#{panel_of.(composer)}.contains(document.activeElement))) } }
expect("its grid fills from the data the page already has") { soon.call { js(%(#{panel_of.(composer)}.querySelectorAll("[data-slot='reui-emoji-picker-emoji']").length)) > 1000 } }
type "rocket"
expect("the best match is highlighted") { soon.call { js(%(#{panel_of.(composer)}.querySelector("[data-slot='reui-emoji-picker-emoji'][data-active]")?.textContent)) == "🚀" } }
press "Enter"
expect("Enter inserts the pick into the composer's field and closes the popover") do
  soon.call { value("#reui-emoji-picker-composer-field") == "🚀" && !open_of.(composer) }
end
expect("focus returns to the field") { soon.call { js("document.activeElement.id") == "reui-emoji-picker-composer-field" } }
expect("a controlled picker keeps no value of its own") { attr("##{composer}", "data-community--reui-emoji-picker-value-value") == "" }

icon = "reui-emoji-picker-page-icon"
icon_trigger = "##{icon} [data-reui-emoji-picker-trigger]"
expect("the page icon's trigger draws its value and, once the page has the data, is named by its emoji") do
  soon.call { attr(icon_trigger, "aria-label") == "Page icon: Bullseye" && text("#{icon_trigger} [data-slot='reui-emoji-picker-glyph']") == "🎯" }
end
reveal.(icon_trigger)
wait 0.2
click icon_trigger
expect("its popover opens") { soon.call { open_of.(icon) } }
expect("its Random button is enabled once the data is in") { soon.call { !js(%(document.querySelector('[commandfor="#{icon}"][command="--random"]').disabled)) } }
press "Escape"
expect("Escape closes the popover") { soon.call { !open_of.(icon) } }
expect("focus returns to the trigger") { soon.call { js("document.activeElement.hasAttribute('data-reui-emoji-picker-trigger')") && js("document.activeElement.closest('##{icon}') !== null") } }
expect("the popover finishes closing") { soon.call { shut_of.(icon) } }
steady_click.(icon_trigger)
expect("it opens again") { soon.call { open_of.(icon) } }
js(%(void document.querySelector('[commandfor="#{icon}"][command="--clear"]').click()))
expect("Remove empties the value and closes the popover") do
  soon.call { attr("##{icon}", "data-community--reui-emoji-picker-value-value") == "" && !open_of.(icon) && attr(icon_trigger, "data-placeholder") == "" }
end
expect("the trigger reads Add icon") { soon.call { attr(icon_trigger, "aria-label") == "Add icon" } }
expect("the popover has finished closing") { soon.call { shut_of.(icon) } }
steady_click.(icon_trigger)
expect("it opens once more") { soon.call { open_of.(icon) } }
js(%(void document.querySelector('[commandfor="#{icon}"][command="--random"]').click()))
expect("Random picks an emoji and closes the popover") do
  soon.call { attr("##{icon}", "data-community--reui-emoji-picker-value-value") != "" && !open_of.(icon) }
end
# Done closing, with focus back on its trigger, before the page moves on.
expect("the popover finishes closing and focus is back on its trigger") do
  soon.call { shut_of.(icon) && js("document.activeElement.closest('##{icon}') !== null") }
end

team = "reui-emoji-picker-team"
team_trigger = "##{team} [data-reui-emoji-picker-trigger]"
reveal.(team_trigger)
steady_click.(team_trigger)
expect("the team picker opens") { soon.call { open_of.(team) } }
expect("its custom emoji come first, in their own category, as images") do
  soon.call do
    js(%(#{panel_of.(team)}.querySelector("[data-slot='reui-emoji-picker-section']")?.dataset.section)) == "northwind" &&
      js(%(#{panel_of.(team)}.querySelectorAll("[data-section='northwind'] img").length)) == 16 &&
      js(%(#{panel_of.(team)}.querySelector("[data-section='northwind'] [data-slot='reui-emoji-picker-section-header']").textContent)) == "Northwind Labs"
  end
end
click "##{team}-list-0-0"
expect("a custom emoji's pick is its :shortcode:, inserted with a space") do
  soon.call { value("#reui-emoji-picker-team-field") == ":lgtm: " && !open_of.(team) }
end
note("changes", changes.())
