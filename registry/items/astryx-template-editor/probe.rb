# frozen_string_literal: true

# The block at rest shows the page's three blocks on the canvas and in
# Layers, nothing selected, the Blocks tab. Add Block's Hero adds a hero
# last, selected, with Properties showing its fields; typing in Heading
# rewrites the card at once. Move up and Move down reorder the canvas,
# Delete removes the block and clears the selection. A card's press
# selects its block and a second press clears it. The viewport control
# sets the canvas's width. The title turns into a field and back; Publish
# names the new title in its toast. At 390px the panel is a header whose
# Edit opens the tabs in the Customize dialog, closed by its close button
# or Escape with focus back on Edit; a card's press opens it on
# Properties.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "#editor"
cards = -> { js("Array.from(document.querySelectorAll('#editor [data-astryx-template-editor-card]')).map((card) => card.getAttribute('data-astryx-template-editor-card'))") }
rows = -> { js("Array.from(document.querySelectorAll('#editor [data-astryx-template-editor-layer]')).map((row) => row.getAttribute('data-astryx-template-editor-layer'))") }
selected = -> { js("Array.from(document.querySelectorAll('#editor [data-astryx-template-editor-card][data-selected]')).map((card) => card.getAttribute('data-astryx-template-editor-card'))") }
card = ->(key) { "#{block} [data-astryx-template-editor-card='#{key}']" }
row = ->(key) { "#{block} [data-astryx-template-editor-layer='#{key}']" }
pane = ->(tab) { "#{block} [data-astryx-template-editor-tab='#{tab}']" }
form = ->(kind) { "#{block} [data-astryx-template-editor-form='#{kind}']" }
toolbar = "#{block} .astryx-template-editor-toolbar"
publish = "#{toolbar} [data-astryx-template-editor-command='publish']"
edit = "#{block} [data-astryx-template-editor-command='customize']"
dialog = "#editor-customize-content"
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
focused = ->(selector) { js("document.activeElement === document.querySelector(#{selector.to_json})") }
# A press on a layer row's button, scrolled into view first.
press_in = lambda do |selector|
  js("document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  wait(0.2)
  click(selector)
end

# --- at rest ----------------------------------------------------------------

expect("the canvas holds the three blocks in the source's order") { soon.call { cards.call == %w[2 3 4] } }
expect("Layers lists them in the same order") { rows.call == %w[2 3 4] }
expect("nothing is selected and the Blocks tab shows") { selected.call.empty? && visible?(pane.("blocks")) && !visible?(pane.("properties")) }
expect("the first card is Recent Transactions with its five rows") do
  text("#{card.('2')} h3").include?("Recent Transactions") && count("#{card.('2')} tbody tr") == 5
end

# --- adding a block -------------------------------------------------------

press_in.("#{block} button[data-astryx-template-editor-add='hero']")
expect("Add Block's Hero adds a hero card last") { soon.call { cards.call == %w[2 3 4 5] && attr(card.("5"), "data-astryx-template-editor-type") == "hero" } }
expect("and its row last in Layers") { rows.call == %w[2 3 4 5] }
expect("the new block is selected") { selected.call == %w[5] && attr(row.("5"), "data-selected") == "true" }
expect("Properties shows the hero's fields with its first values") do
  soon.call { visible?(pane.("properties")) && visible?(form.("hero")) && value("#editor-hero-heading") == "New Hero" }
end
expect("the new card reads New Hero over its subtitle and Click Me") do
  text(card.("5")).include?("New Hero") && text(card.("5")).include?("Subtitle goes here") && text(card.("5")).include?("Click Me")
end
expect("the copied card and row have ids of their own") do
  js("(() => { const ids = Array.from(document.querySelectorAll('#editor [id]')).map((node) => node.id); return ids.length === new Set(ids).size; })()")
end

# --- editing a property ---------------------------------------------------

focus("#editor-hero-heading")
js("document.getElementById('editor-hero-heading').select()")
type("Spring launch")
expect("typing in Heading rewrites the card's heading at once") { soon.call { text("#{card.('5')} h2") == "Spring launch" } }
focus("#editor-hero-button-label")
js("document.getElementById('editor-hero-button-label').select()")
press("Backspace")
expect("an empty Button Label takes the hero's button away") { soon.call { !visible?("#{card.('5')} button") } }

# --- reordering and deleting ----------------------------------------------

click("#{block} [data-slot='astryx-component-tab-list-tab'][data-value='blocks']")
expect("the Blocks tab shows again") { soon.call { visible?(pane.("blocks")) } }
press_in.("#{row.('5')} [data-astryx-template-editor-command='up']")
expect("Move up moves the hero above the notice, on the canvas and in Layers") { soon.call { cards.call == %w[2 3 5 4] && rows.call == %w[2 3 5 4] } }
expect("and focus stays on the pressed button") { focused.("#{row.('5')} [data-astryx-template-editor-command='up']") }
press_in.("#{row.('5')} [data-astryx-template-editor-command='down']")
expect("Move down moves it back") { soon.call { cards.call == %w[2 3 4 5] } }
press_in.("#{row.('2')} [data-astryx-template-editor-command='up']")
expect("Move up on the first block does nothing") { cards.call == %w[2 3 4 5] }
press_in.("#{row.('5')} [data-astryx-template-editor-command='delete']")
expect("Delete removes the selected hero from the canvas and Layers") { soon.call { cards.call == %w[2 3 4] && rows.call == %w[2 3 4] } }
expect("and clears the selection") { selected.call.empty? }

# --- the button and text blocks -------------------------------------------

# The look of a button card's one shown button: its variant, size and words.
look = lambda do |key|
  js(<<~JS)
    (() => {
      const shown = Array.from(document.querySelectorAll('#editor [data-astryx-template-editor-card="#{key}"] [data-astryx-template-editor-look]')).filter((button) => !button.hidden);
      return shown.length === 1 ? [shown[0].dataset.variant, shown[0].dataset.size, shown[0].innerText.trim()] : shown.length;
    })()
  JS
end
press_in.("#{block} button[data-astryx-template-editor-add='button']")
expect("Add Block's Button adds a card with a primary, medium Button") { soon.call { cards.call.last == "6" && look.("6") == %w[default default Button] } }
click("#editor-button-variant")
soon.call { visible?(text: "Ghost") }
click(text: "Ghost")
click("#editor-button-size")
soon.call { visible?(text: "Large") }
click(text: "Large")
focus("#editor-button-label")
js("document.getElementById('editor-button-label').select()")
type("Get started")
expect("Variant, Size and Label give the card a large ghost Get started") { soon.call { look.("6") == [ "ghost", "lg", "Get started" ] } }

click("#{block} [data-slot='astryx-component-tab-list-tab'][data-value='blocks']")
soon.call { visible?(pane.("blocks")) }
press_in.("#{block} button[data-astryx-template-editor-add='text']")
expect("a new Text block is a plain text card") do
  soon.call { cards.call.last == "7" && text(card.("7")).include?("Enter your text here.") && !visible?("#{card.('7')} [data-slot='empty']") }
end
focus("#editor-text-heading")
type("Loading")
expect("a heading turns it into the spinner's empty state, padded 24px") do
  soon.call do
    visible?("#{card.('7')} [data-slot='empty']") && text("#{card.('7')} [data-slot='empty-title']") == "Loading" &&
      !visible?("#{card.('7')} [data-astryx-template-editor-unless]") && attr(card.("7"), "class").include?("astryx-component-card-padding-6")
  end
end

# --- selecting on the canvas ----------------------------------------------

js("document.querySelector(#{card.('4').to_json}).scrollIntoView({ block: 'center' })")
click("#{card.('4')} [data-slot='astryx-component-text'][data-type='supporting']")
expect("a press on a card selects its block and rings it") do
  soon.call { selected.call == %w[4] && js("getComputedStyle(document.querySelector(#{card.('4').to_json})).outlineWidth") == "2px" }
end
expect("Properties shows the notice's Heading and Description") do
  soon.call { visible?(form.("copy")) && value("#editor-copy-heading") == "Adding devices from people you trust" }
end
expect("its row in Layers is marked") { attr("#{row.('4')} [data-slot='astryx-component-item-action']", "aria-current") == "true" }
click("#{card.('4')} [data-slot='astryx-component-text'][data-type='supporting']")
expect("a second press clears the selection") { soon.call { selected.call.empty? && visible?(form.("unselected")) } }
expect("and Properties says no block is selected") { text(form.("unselected")).include?("No block selected") }

# --- the viewport ---------------------------------------------------------

canvas_width = -> { js("getComputedStyle(document.querySelector('#editor .astryx-template-editor-canvas')).maxWidth") }
expect("the canvas opens at the desktop width") { canvas_width.call == "960px" }
click("#editor-viewport [data-value='tablet']")
expect("Tablet holds it to 768px") { soon.call { canvas_width.call == "768px" } }
click("#editor-viewport [data-value='phone']")
expect("Phone to 375px") { soon.call { canvas_width.call == "375px" && js("document.querySelector('#editor .astryx-template-editor-canvas').getBoundingClientRect().width").to_f <= 375.5 } }
click("#editor-viewport [data-value='desktop']")
expect("Desktop back to 960px") { soon.call { canvas_width.call == "960px" } }

# --- the title ------------------------------------------------------------

click("#{block} [data-astryx-template-editor-command='rename']")
expect("a press on the title turns it into a focused field") { soon.call { visible?("#editor-title") && focused.("#editor-title") } }
js("document.getElementById('editor-title').select()")
type("Launch page")
press("Enter")
expect("Enter keeps the new title") { soon.call { text("#{block} [data-astryx-template-editor-command='rename']") == "Launch page" && !visible?("#editor-title") } }
expect("and focus returns to it") { focused.("#{block} [data-astryx-template-editor-command='rename']") }
click(publish)
expect("Publish's toast names the new title") { soon.call { toasts.call.include?("Demo: Launch page would be published here") } }
click(publish)
expect("a second Publish replaces the first toast") { soon.call { toasts.call.count("Demo: Launch page would be published here") == 1 } }
click("#{block} [data-astryx-template-editor-command='rename']")
soon.call { focused.("#editor-title") }
js("document.getElementById('editor-title').select()")
type("Home")
focus("#editor-viewport [data-value='desktop']")
expect("leaving the field keeps the title too") { soon.call { text("#{block} [data-astryx-template-editor-command='rename']") == "Home" } }

# --- a narrow block -------------------------------------------------------

js("document.getElementById('editor-frame').style.width = '390px'")
expect("at 390px the panel is a header of the title, Edit and Publish") do
  soon.call { visible?(edit) && !visible?(toolbar) && !visible?("#{block} .astryx-template-editor-home") }
end
js("document.querySelector(#{edit.to_json}).scrollIntoView({ block: 'center' })")
wait(0.2)
focus(edit)
press("Enter")
expect("Edit opens the Customize dialog, holding the tabs") do
  soon.call { !attr(dialog, "open").nil? && js("Boolean(document.querySelector('#{dialog} [data-community--astryx-template-editor-target=\"editing\"]'))") }
end
expect("with focus on its close button") { soon.call { focused.("#{dialog} [data-slot='dialog-close']") } }
press("Escape")
expect("Escape closes it, and the tabs go back to the panel") do
  soon.call { attr(dialog, "open").nil? && js("Boolean(document.querySelector('#editor .astryx-template-editor-home [data-community--astryx-template-editor-target=\"editing\"]'))") }
end
expect("focus returns to Edit") { soon.call { focused.(edit) } }
click(edit)
soon.call { !attr(dialog, "open").nil? }
click("#{dialog} [data-slot='dialog-close']")
expect("its close button closes it and returns focus to Edit") { soon.call { attr(dialog, "open").nil? && focused.(edit) } }

js("document.querySelector(#{card.('3').to_json}).scrollIntoView({ block: 'center' })")
click("#{card.('3')} [data-slot='empty-title']")
expect("a press on a card at 390px opens the dialog on Properties") do
  soon.call { !attr(dialog, "open").nil? && visible?("#{dialog} [data-astryx-template-editor-form='text']") }
end
expect("with the card's fields") { value("#editor-text-heading") == "Syncing your accounts" }
press("Escape")
expect("and Escape closes it") { soon.call { attr(dialog, "open").nil? } }
js("document.getElementById('editor-frame').style.width = ''")
expect("widened again, the panel is back beside the canvas with its tabs") { soon.call { visible?(toolbar) && visible?(pane.("properties")) } }
