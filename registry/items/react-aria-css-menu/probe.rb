# frozen_string_literal: true

# Three menus render open, none of them modal. Actions holds the original's
# columns: 12px, then an icon's 16px and the 8px after it, kept by the rows
# of a section that have no icon, and a check column in the section that
# selects. Edit holds described rows: the description under the label's
# words, the icon in its column, the key cap at the row's end and centred
# on both lines, a check on the label's line; the arrow keys, typeahead and
# Enter go over them as over any row. More is an empty menu: its one
# disabled row is drawn as the original's italic line, no key selects it
# and no press chooses it, and opened by a press or by a key the menu
# itself takes focus.
trigger = ->(name) { "#react-aria-css-menu-demo-#{name}-trigger" }
panel = ->(name) { "#react-aria-css-menu-demo-#{name}-content" }
open = -> { %w[actions edit empty].select { attr(trigger.(_1), "aria-expanded") == "true" } }
near = ->(one, other, by = 0.6) { (one - other).abs <= by }
paint = lambda do |colour|
  js(%((() => { const swatch = document.createElement("span"); swatch.style.color = #{colour.to_json}; document.body.append(swatch); const painted = getComputedStyle(swatch).color; swatch.remove(); return painted })()))
end
# What has focus: a trigger or a panel by its id, a row by its label.
focused = lambda do
  js(%((() => { const element = document.activeElement; if (!element.matches('[role^="menuitem"]')) return element.id || element.tagName; return (element.querySelector('[data-slot$="-item-text"]') || element).textContent.trim() })()))
end

# One row of a panel, by its label: where its parts stand from the panel's
# inner edge, and how it is drawn.
measure = <<~JS
  ((panel, words) => {
    const content = document.querySelector(panel)
    const edge = content.getBoundingClientRect().left + content.clientLeft
    const label = (row) => {
      const walker = document.createTreeWalker(row, NodeFilter.SHOW_TEXT)
      for (let node = walker.nextNode(); node; node = walker.nextNode()) {
        if (node.textContent.trim() && !node.parentElement.closest('[data-slot$="-description"], [data-slot$="-shortcut"]')) return node
      }
      return null
    }
    const row = Array.from(content.querySelectorAll('[role^="menuitem"]')).find((candidate) => label(candidate)?.textContent.trim() === words)
    if (!row) return null
    const box = (target) => {
      if (!target) return null
      const rect = target.getBoundingClientRect()
      return { left: rect.left - edge, right: rect.right - edge, top: rect.top, bottom: rect.bottom, width: rect.width, height: rect.height, middle: (rect.top + rect.bottom) / 2 }
    }
    const range = document.createRange()
    range.selectNodeContents(label(row))
    const named = (attribute) => (row.getAttribute(attribute) || "").split(" ").filter(Boolean).map((id) => document.getElementById(id)?.textContent.trim())
    const sub = row.matches('[data-slot$="-sub-trigger"]')
    const description = row.querySelector('[data-slot$="-item-description"]')
    const style = getComputedStyle(row)
    return {
      inner: content.clientWidth, only: content.children.length === 1 && content.firstElementChild === row,
      row: box(row), words: box(range), description: box(description), shortcut: box(row.querySelector('[data-slot$="-shortcut"]')),
      icon: box(row.querySelector(sub ? ":scope > svg:not(:last-child)" : ':scope > svg, :scope > [data-slot$="-item-text"] > svg')),
      chevron: sub ? box(row.querySelector(":scope > svg:last-child")) : null,
      check: box(row.querySelector('[data-slot$="-item-indicator"]')),
      fill: style.backgroundColor, text: style.color, slant: style.fontStyle, weight: style.fontWeight,
      small: description ? [getComputedStyle(description).fontSize, getComputedStyle(description).color, getComputedStyle(description).fontWeight] : null,
      named_by: named("aria-labelledby"), described_by: named("aria-describedby"), disabled: row.getAttribute("aria-disabled")
    }
  })
JS
row = ->(name, words, at = panel.(name)) { js("(#{measure})(#{at.to_json}, #{words.to_json})") }
# Brings a row of a panel to the middle of the window and lets the panel
# settle. At a phone's width the page scrolls to reach a row, and a pointer
# sent there at once landed on another row of the panel.
bring = lambda do |selector, nth = 0|
  js(%(void document.querySelectorAll(#{selector.to_json})[#{nth}].scrollIntoView({ block: "center" })))
  wait 0.3
end

primary = paint.("var(--primary)")
on_primary = paint.("var(--primary-foreground)")
words_colour = paint.("var(--popover-foreground)")
js(%((() => { window.chosen = []; document.addEventListener("poetry:menu:select", (event) => window.chosen.push(event.detail.item.querySelector('[data-slot$="-item-text"]')?.textContent.trim() || event.detail.item.textContent.trim())) })()))

expect("the three menus render open, each named by its trigger") do
  open.() == %w[actions edit empty] &&
    %w[actions edit empty].map { js(%(document.getElementById(document.querySelector(#{panel.(_1).to_json}).getAttribute("aria-labelledby"))?.textContent.trim())) } == %w[Actions Edit More]
end

# The icon column.
open_row = row.("actions", "Open")
save = row.("actions", "Save")
share = row.("actions", "Share")
note "Open", open_row.slice("row", "icon", "words", "shortcut")
expect("an icon stands 12px from the panel's edge, 16px square, and the label starts 8px after it") do
  icon = open_row["icon"]
  near.(icon["left"], 12) && near.(icon["width"], 16) && near.(icon["height"], 16) && near.(open_row["words"]["left"] - icon["right"], 8)
end
expect("a row with no shortcut keeps the same 8px, and its chevron stands at the row's end, 12px from the panel's") do
  near.(share["icon"]["left"], 12) && near.(share["words"]["left"], 36) && near.(share["inner"] - share["chevron"]["right"], 12)
end
expect("Save, with no icon, starts its label where the rows with one do") { save["icon"].nil? && near.(save["words"]["left"], 36) }
expect("a key cap ends 12px from the panel's other edge, 16px or more after the label") do
  key = open_row["shortcut"]
  near.(open_row["inner"] - key["right"], 12) && key["left"] - open_row["words"]["right"] >= 15.5
end
sidebar = row.("actions", "Sidebar")
console = row.("actions", "Console")
expect("a check stands 12px in with its label 24px after, and Console, in the same section, keeps the column") do
  near.(sidebar["check"]["left"], 12) && near.(sidebar["words"]["left"], 36) && console["check"].nil? && near.(console["words"]["left"], 36)
end

# Described rows.
copy = row.("edit", "Copy")
all = row.("edit", "Select all")
spelling = row.("edit", "Check spelling")
note "Copy", copy.slice("row", "icon", "words", "description", "shortcut")
expect("Copy's description stands under its label, both starting after the icon's column") do
  near.(copy["icon"]["left"], 12) && near.(copy["words"]["left"], 36) && near.(copy["description"]["left"], 36) &&
    copy["description"]["top"] >= copy["words"]["bottom"] - 0.6
end
expect("the icon stands on the label's line") { near.(copy["icon"]["middle"], copy["words"]["middle"], 1.5) }
expect("the row stands 46px tall, and its key cap is at the row's end, centred on both lines and clear of both") do
  key = copy["shortcut"]
  near.(copy["row"]["height"], 46) && near.(copy["inner"] - key["right"], 12) && near.(key["middle"], copy["row"]["middle"], 1) &&
    key["left"] - [ copy["words"]["right"], copy["description"]["right"] ].max >= 15.5
end
expect("a description is 12px, not bold, in the row's own colour") { copy["small"] == [ "12px", words_colour, "400" ] && copy["text"] == words_colour }
expect("Select all, with no icon, keeps the column for its label and its description") do
  all["icon"].nil? && near.(all["words"]["left"], 36) && near.(all["description"]["left"], 36)
end
expect("a described checkbox keeps its check on the label's line, 12px in") do
  near.(spelling["check"]["left"], 12) && near.(spelling["check"]["middle"], spelling["words"]["middle"], 1.5) &&
    near.(spelling["words"]["left"], 36) && near.(spelling["description"]["left"], 36)
end
expect("a described row is named by its label and described by its description") do
  copy["named_by"] == [ "Copy" ] && copy["described_by"] == [ "Copy the selected text" ]
end

# The empty menu at rest.
none = row.("empty", "No actions available.")
note "the empty row", none.slice("row", "words", "inner", "slant", "weight")
expect("the empty menu holds one disabled row and nothing else") { none["only"] && none["disabled"] == "true" }
expect("drawn as the original's empty state: italic, not bold, in the panel's text colour, with no fill") do
  none["slant"] == "italic" && none["weight"] == "400" && none["text"] == words_colour && none["fill"] == "rgba(0, 0, 0, 0)"
end
expect("32px tall, across the panel, its words in the middle") do
  near.(none["row"]["height"], 32) && near.(none["row"]["left"], 0) && near.(none["row"]["width"], none["inner"]) &&
    near.(none["words"]["left"], none["inner"] - none["words"]["right"], 1)
end

# The pointer over a described row, then the submenu's own icon column.
bring.("#{panel.("edit")} [role=menuitem]", 1)
hover "#{panel.("edit")} [role=menuitem]", nth: 1
cut = row.("edit", "Cut")
expect("the pointer over Cut moves focus there, and the row fills with the primary colour") { focused.() == "Cut" && cut["fill"] == primary }
expect("its label and its description both take the primary foreground") { cut["text"] == on_primary && cut["small"][1] == on_primary && primary != on_primary }
bring.("#{panel.("actions")} [data-slot=dropdown-menu-sub-trigger]")
hover "#{panel.("actions")} [data-slot=dropdown-menu-sub-trigger]"
wait 0.6
shared = "##{attr("#{panel.("actions")} [data-slot=dropdown-menu-sub-trigger]", "aria-controls")}"
email = row.("actions", "Email", shared)
expect("the pointer over Share opens its submenu, and a row there keeps the same column") do
  visible?(shared) && near.(email["icon"]["left"], 12) && near.(email["words"]["left"], 36)
end

# The keyboard over described rows. Escape closes the menu on top, one at a
# time; the pointer rests on the trigger, since a row that opens under it
# would take focus.
hover trigger.("edit")
presses = 0
until open.().empty? || presses == 6
  press "Escape"
  wait 0.4
  presses += 1
end
note "Escape pressed", presses
expect("Escape closes the menus one at a time, until none is open") { open.().empty? }
focus trigger.("edit")
press "ArrowDown"
wait 0.5
expect("ArrowDown on the trigger opens Edit on its first row") { open.() == %w[edit] && focused.() == "Copy" }
press "ArrowDown"
expect("ArrowDown moves to Cut") { focused.() == "Cut" }
press "End"
expect("End moves to the last row") { focused.() == "Check spelling" }
type "p"
expect("typing p moves to Paste") { focused.() == "Paste" }
press "Enter"
wait 0.5
expect("Enter chooses Paste, closes the menu and returns focus to the trigger") do
  js("window.chosen") == [ "Paste" ] && open.().empty? && focused.() == trigger.("edit").delete_prefix("#")
end

# The empty menu, by pointer and by keyboard.
click trigger.("empty")
wait 0.5
expect("a press on More opens the empty menu, and focus goes to the menu, not to its row") do
  open.() == %w[empty] && focused.() == panel.("empty").delete_prefix("#")
end
press "ArrowDown"
press "ArrowUp"
expect("no arrow key selects the row") { focused.() == panel.("empty").delete_prefix("#") }
press "Enter"
bring.("#{panel.("empty")} [role=menuitem]")
click "#{panel.("empty")} [role=menuitem]"
wait 0.3
expect("neither Enter nor a press on the row chooses it or closes the menu") { js("window.chosen") == [ "Paste" ] && open.() == %w[empty] }
press "Escape"
wait 0.5
expect("Escape closes it and returns focus to the trigger") { open.().empty? && focused.() == trigger.("empty").delete_prefix("#") }
press "ArrowDown"
wait 0.5
expect("ArrowDown on the trigger opens the empty menu, and focus goes to the menu as it does on a press, as the original's") do
  open.() == %w[empty] && focused.() == panel.("empty").delete_prefix("#")
end
press "Escape"
wait 0.5
expect("and Escape closes it again and returns focus to the trigger") { open.().empty? && focused.() == trigger.("empty").delete_prefix("#") }
