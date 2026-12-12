# frozen_string_literal: true

# The block at rest shows the Headline's inspector beside the 40% artboard.
# A layer row selects its layer: the inspector retargets to its values and
# the menu names it. The tool bar's zoom rescales the artboard and the
# View menu's Zoom rows hold the same value. Tabs switch, close (the
# neighbour takes over) and are added. Layers and Library switch the
# rail's list, a row's lock toggles, a text field restyles the poster's
# copy of its layer, a filter repaints the photo, a demo button toasts,
# and Escape closes a menu with focus back on its trigger. A canvas too
# narrow for 40% opens at 25% when the controller attaches.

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

block = "#canvas-editor"
panel = ->(layer) { "#{block} [data-astryx-template-canvas-editor-layer='#{layer}'][data-community--astryx-template-canvas-editor-target='properties']" }
row = ->(layer) { "#canvas-editor-layers [data-tree-id='#{layer}']" }
artboard = "#{block} .astryx-template-canvas-editor-artboard"
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
tab = ->(document) { "#{block} [data-astryx-template-canvas-editor-document='#{document}']" }
tab_button = ->(document) { "#{tab.(document)} [data-slot='astryx-component-item-action']" }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
style = ->(selector, property) { js("getComputedStyle(document.querySelector(#{selector.to_json})).#{property}") }

# --- the layers ------------------------------------------------------------

expect("at rest the Headline's inspector shows, at X 56 and Y 136") do
  soon.call { visible?(panel.("headline")) && !visible?(panel.("dateline")) && value("#canvas-editor-headline-y") == "136" }
end
expect("the inspector is named for it") { attr("#canvas-editor-inspector", "aria-label") == "Headline properties" }
letter = ->(key) { %([data-slot="astryx-component-number-input"]:has(#canvas-editor-headline-#{key}) [data-slot="astryx-component-number-input-icon"]) }
expect("Position and Size name their fields X, Y, W and H, hidden from assistive technology") do
  %w[x y width height].map { text(letter.(_1)) } == %w[X Y W H] && %w[x y width height].all? { attr(letter.(_1), "aria-hidden") == "true" }
end

click("#{row.('dateline')} [data-slot='astryx-component-tree-list-action']")
expect("the Dateline row retargets the inspector to its own Position") do
  soon.call { visible?(panel.("dateline")) && !visible?(panel.("headline")) && value("#canvas-editor-dateline-y") == "56" }
end
expect("the Dateline row is the selected one") { attr(row.("dateline"), "aria-selected") == "true" && attr(row.("headline"), "aria-selected").nil? }
expect("the inspector and the menu's rows name Dateline") do
  attr("#canvas-editor-inspector", "aria-label") == "Dateline properties" && text("#canvas-editor-delete-name") == "Dateline"
end

before = style.("#canvas-editor-layer-dateline", "fontSize")
focus("#canvas-editor-dateline-size")
press("ArrowUp")
press("Enter")
expect("a step of the Dateline's size grows its copy on the poster") do
  soon.call { style.("#canvas-editor-layer-dateline", "fontSize") == "27px" && before == "26px" }
end

click("#{row.('photo')} [data-slot='astryx-component-tree-list-action']")
expect("the Photo row shows the image inspector with its filters") do
  soon.call { visible?(panel.("photo")) && visible?("#canvas-editor-photo-blur") }
end
focus("#canvas-editor-photo-blur")
js("void document.getElementById('canvas-editor-photo-blur').select()")
type("4")
press("Enter")
expect("a blur of 4 blurs the photo") { soon.call { style.("#canvas-editor-layer-photo", "filter") == "blur(4px)" } }

expect("the Photo layer is locked at rest") { attr("#{block} .astryx-template-canvas-editor-lock[data-astryx-template-canvas-editor-layer='photo']", "aria-label") == "Unlock Photo" }
click("#{block} .astryx-template-canvas-editor-lock[data-astryx-template-canvas-editor-layer='photo']")
expect("its lock unlocks it") do
  soon.call { attr("#{block} .astryx-template-canvas-editor-lock[data-astryx-template-canvas-editor-layer='photo']", "aria-label") == "Lock Photo" }
end
expect("and the menu's lock row follows the selected layer") { attr("#canvas-editor-lock-row", "aria-checked") == "false" }

click("#{row.('headline')} [data-slot='astryx-component-tree-list-action']")
expect("the Headline row brings its inspector back") { soon.call { visible?(panel.("headline")) && value("#canvas-editor-headline-x") == "56" } }

# --- the zoom --------------------------------------------------------------

expect("the artboard opens at 40%, 432px wide") { (width.(artboard) - 432).abs < 1 }
click("#canvas-editor-zoom")
expect("the zoom opens its steps") { soon.call { visible?("#{block} [data-slot='astryx-component-selector-option'][data-value='0.6']") } }
click("#{block} [data-slot='astryx-component-selector-option'][data-value='0.6']")
expect("60% scales the artboard to 648px") { soon.call { (width.(artboard) - 648).abs < 1 } }
expect("and the View menu's Zoom row follows") { attr("#canvas-editor-zoom-radios [data-value='0.6']", "aria-checked") == "true" }

# A zoom chosen outside the list, in the View menu: the selector is set
# from outside, its trigger and chosen row follow with its list shut, and
# it dispatches nothing back.
js(<<~JS)
  (() => {
    window.canvasEditorZoomChanges = 0;
    document.querySelector("#canvas-editor .astryx-template-canvas-editor-zoom").addEventListener("community--astryx-component-selector:change", () => { window.canvasEditorZoomChanges += 1 });
    return true;
  })()
JS
zoom_option = ->(value) { "#{block} .astryx-template-canvas-editor-zoom [data-slot='astryx-component-selector-option'][data-value='#{value}']" }
menu_button = "#{block} .astryx-template-canvas-editor-header button[aria-label='Menu']"
sub_rows = "[data-slot='dropdown-menu-sub-trigger']"
# Which shown sub-menu row reads so, or -1: "Zoom" alone would also find
# the tool bar selector's hidden label.
sub_row = lambda do |words|
  js(<<~JS).to_i
    Array.from(document.querySelectorAll(#{sub_rows.to_json}))
      .filter((row) => { const box = row.getBoundingClientRect(); return box.width > 0 && box.height > 0 })
      .findIndex((row) => row.innerText.trim() === #{words.to_json})
  JS
end
js("void document.querySelector(#{menu_button.to_json}).scrollIntoView({ block: 'center' })")
sleep 0.2
click(menu_button)
expect("the menu opens on View") { soon.call { sub_row.("View") >= 0 } }
click(sub_rows, nth: sub_row.("View"))
expect("View opens on Zoom") { soon.call { sub_row.("Zoom") >= 0 } }
click(sub_rows, nth: sub_row.("Zoom"))
expect("Zoom opens its four rows") { soon.call { visible?("#canvas-editor-zoom-radios [data-value='1']") } }
click("#canvas-editor-zoom-radios [data-value='1']")
expect("100% from the View menu scales the artboard to 1080px") { soon.call { (width.(artboard) - 1080).abs < 1 } }
expect("and the tool bar's selector says 100% with its list shut") do
  soon.call do
    text("#canvas-editor-zoom-value").include?("100%") && attr("#canvas-editor-zoom", "aria-expanded") != "true" && !visible?(zoom_option.("1"))
  end
end
expect("its chosen row is 100%, and its value attribute holds 1") do
  attr(zoom_option.("1"), "aria-selected") == "true" && attr(zoom_option.("0.6"), "aria-selected") == "false" &&
    attr("#{block} .astryx-template-canvas-editor-zoom [data-controller~='community--astryx-component-selector']",
         "data-community--astryx-component-selector-value-value") == "1"
end
expect("the selector set from outside dispatched no change") { stays.call { js("window.canvasEditorZoomChanges") == 0 } }
expect("the menu is shut") { soon.call { !visible?("#canvas-editor-zoom-radios [data-value='1']") } }

# --- the documents ---------------------------------------------------------

click(tab_button.("brand"))
expect("a tab opens its document") do
  soon.call { attr(tab.("brand"), "data-selected") == "true" && attr(tab.("poster"), "data-selected").nil? }
end
expect("its button says it is the current one") { attr(tab_button.("brand"), "aria-current") == "true" }
click("#{tab.('brand')} .astryx-template-canvas-editor-tab-close")
expect("closing the open tab hands the strip to its neighbour") do
  soon.call { count(tab.("brand")).zero? && attr(tab.("draft"), "data-selected") == "true" }
end
click("#{block} button[aria-label='New document']")
expect("the plus adds Untitled 2 and opens it") do
  soon.call { text("#{tab.('untitled-2')} [data-slot='astryx-component-item-label']") == "Untitled 2" && attr(tab.("untitled-2"), "data-selected") == "true" }
end
expect("three tabs stay") { count("#{block} .astryx-template-canvas-editor-tab") == 3 }

# --- the rail --------------------------------------------------------------

click(text: "Library")
expect("Library swaps the tree for the presets") do
  soon.call { visible?(text: "Halftone") && !visible?("#canvas-editor-layers") }
end
click(text: "Layers")
expect("Layers brings the tree back") { soon.call { visible?("#canvas-editor-layers") } }

# --- the menus and the demo toasts -----------------------------------------

export = "#{block} .astryx-template-canvas-editor-header [data-slot='dropdown-menu-trigger']:not([aria-label])"
js("void document.querySelector(#{export.to_json}).scrollIntoView({ block: 'center' })")
sleep 0.2
click(export)
expect("Export opens its three formats") { soon.call { visible?(text: "PDF · print ready") } }
press("Escape")
expect("Escape closes it") { soon.call { !visible?(text: "PDF · print ready") } }
expect("with focus back on its trigger") { soon.call { js("document.activeElement === document.querySelector(#{export.to_json})") } }
expect("and it stays closed") { stays.call { !visible?(text: "PDF · print ready") } }

click("#{block} button[aria-label='Undo']")
expect("Undo shows its demo toast") { soon.call { toasts.call.include?("Demo: the last change would be undone here") } }

# --- a narrow canvas -------------------------------------------------------

js(<<~JS)
  (() => {
    const frame = document.getElementById("canvas-editor-frame");
    frame.style.minWidth = "0px";
    frame.parentElement.style.width = "360px";
    const root = document.getElementById("canvas-editor");
    root.removeAttribute("data-controller");
    setTimeout(() => root.setAttribute("data-controller", "community--astryx-template-canvas-editor"), 50);
    return true;
  })()
JS
expect("on a 360px block only the header and the canvas remain") do
  soon.call { !visible?("#canvas-editor-rail") && !visible?("#canvas-editor-inspector") && visible?(artboard) }
end
expect("and a canvas too narrow for the zoom opens at the largest step that fits, 25%") do
  soon.call { (width.(artboard) - 270).abs < 1 && text("#canvas-editor-zoom-value").include?("25%") }
end
