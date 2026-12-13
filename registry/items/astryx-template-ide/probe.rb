# frozen_string_literal: true

# The block at rest shows the file explorer (256px), the code over the
# terminal drawer (300px) and the inspector (320px) naming Counter.tsx.
# A file row of the tree makes that file the active one: the inspector's
# heading, the path under it and the heading's tooltip name it. The three
# file actions stamp their demo toasts, Format Document's naming the
# active file, one of each at a time. The segmented control switches the
# inspector between Properties and History, by pointer and by arrow. Each
# handle sizes its region by keyboard and collapses and restores it with
# Enter. The drawer's arrows move focus over its tabs and Enter selects
# one, the terminal staying. When the block is 768px wide or less, the
# explorer, the inspector and their handles are gone.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-ide']"
files = "#ide-files"
files_handle = "#ide-files-handle"
inspector = "#ide-inspector"
inspector_handle = "#ide-inspector-handle"
drawer = "#ide-drawer"
drawer_handle = "#ide-drawer-handle"
file_name = "#{block} [data-community--astryx-template-ide-target='fileName']"
file_path = "#{block} [data-community--astryx-template-ide-target='filePath']"
box = ->(selector, side) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().#{side}").to_f }
near = ->(a, b) { (a - b).abs < 0.6 }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The whole text the heading's tooltip holds, paired with it by id.
tip_text = lambda do
  js(<<~JS)
    (() => {
      const heading = document.querySelector(#{file_name.to_json});
      const tip = document.getElementById(heading.id.replace(/-trigger$/, "-content"));
      return tip ? tip.textContent.trim() : null;
    })()
  JS
end
section = ->(value) { "#{inspector} [data-value='#{value}']" }
tab = ->(value) { "#ide-drawer-tabs [data-slot='astryx-component-tab-list-tab'][data-value='#{value}']" }
selected_tab = -> { js("Array.from(document.querySelectorAll(\"#ide-drawer-tabs [data-slot='astryx-component-tab-list-tab'][data-selected]\")).map((tab) => tab.dataset.value).join(',')") }
focused = -> { js("document.activeElement && (document.activeElement.dataset.value || document.activeElement.id)") }
# Focuses a handle or a tab with it scrolled into view first.
focus_on = lambda do |selector|
  js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  sleep 0.2
  focus selector
end

# --- at rest ---------------------------------------------------------------

expect("the explorer opens 256px wide, the inspector 320px, the drawer 300px tall") do
  soon.call { near.(box.(files, "width"), 256) && near.(box.(inspector, "width"), 320) && near.(box.(drawer, "height"), 300) }
end
expect("the inspector names Counter.tsx and its path") do
  text(file_name) == "Counter.tsx" && text(file_path) == "src/components/Counter.tsx"
end
expect("the code is numbered, its line 21 highlighted, with no copy button") do
  count("#{block} [data-slot='code-block-content'][data-numbered]") == 1 &&
    js("document.querySelectorAll(#{"#{block} [data-slot='code-block-line']".to_json})[20].dataset.variant") == "highlighted" &&
    js("document.querySelectorAll(#{"#{block} [data-slot='code-block-copy-button']".to_json}).length").zero?
end

# --- the active file -------------------------------------------------------

click(text: "Header.tsx")
expect("a file row makes it the active file: the heading names it") { soon.call { text(file_name) == "Header.tsx" } }
expect("and the path under it") { text(file_path) == "src/components/Header.tsx" }
expect("and the heading's tooltip, which holds its whole text") { tip_text.call == "Header.tsx" }
expect("the block says which file is active") { attr(block, "data-active-file") == "Header.tsx" }
click(text: "components")
expect("a folder row shuts its group and leaves the active file") { soon.call { !visible?(text: "Counter.tsx") } && text(file_name) == "Header.tsx" }
click(text: "components")
expect("pressed again it opens") { soon.call { visible?(text: "Counter.tsx") } }

# --- the file actions ------------------------------------------------------

click(text: "Format Document")
expect("Format Document toasts with the active file's name") { soon.call { toasts.call.include?("Demo: Header.tsx would be formatted here") } }
click(text: "Format Document")
expect("a second press replaces the first toast") { soon.call { toasts.call.count { _1.include?("would be formatted here") } == 1 } }
click(text: "Go to Definition")
expect("Go to Definition shows its demo toast") { soon.call { toasts.call.include?("Demo: the definition would open here") } }
click(text: "Find References")
expect("Find References shows its demo toast") { soon.call { toasts.call.include?("Demo: references would be listed here") } }
click(text: "next.config.mjs")
soon.call { text(file_name) == "next.config.mjs" }
click(text: "Format Document")
expect("after another file is chosen, the format toast names it") do
  soon.call { toasts.call.include?("Demo: next.config.mjs would be formatted here") && toasts.call.none?("Demo: Header.tsx would be formatted here") }
end

# --- properties and history ------------------------------------------------

expect("Properties shows at rest and History is hidden") { visible?(text: "Format Document") && !visible?(text: "Opened Layout.tsx") }
click(section.("history"))
expect("History lists the recent files and hides the properties") do
  soon.call { visible?(text: "Opened Layout.tsx") && visible?(text: "11 min ago") && !visible?(text: "Format Document") && !visible?(file_name) }
end
click(section.("properties"))
expect("Properties brings them back") { soon.call { visible?(text: "Format Document") && !visible?(text: "Opened Layout.tsx") } }
focus_on.(section.("properties"))
press "ArrowRight"
expect("ArrowRight on the switch chooses History") { soon.call { attr(section.("history"), "aria-checked") == "true" && visible?(text: "Opened Counter.tsx") } }
press "ArrowLeft"
expect("ArrowLeft chooses Properties again") { soon.call { attr(section.("properties"), "aria-checked") == "true" && visible?(text: "Format Document") } }

# --- the handles -----------------------------------------------------------

focus_on.(files_handle)
press "ArrowRight"
expect("ArrowRight on the explorer's handle widens it by 10px") { soon.call { near.(box.(files, "width"), 266) } }
press "Enter"
expect("Enter collapses the explorer, inert") { soon.call { near.(box.(files, "width"), 0) && attr(files_handle, "data-collapsed") == "" && !attr(files, "inert").nil? } }
press "Enter"
expect("Enter again restores its 266px") { soon.call { near.(box.(files, "width"), 266) && attr(files, "inert").nil? } }
press "Home"
expect("Home takes it to its 160px minimum, the search inside it and every name on one line") do
  soon.call { near.(box.(files, "width"), 160) } && box.("#ide-search", "right") <= box.(files, "right") &&
    js("Array.from(document.querySelectorAll(#{"#{files} [data-slot='astryx-component-tree-list-label']".to_json})).every((label) => label.getBoundingClientRect().height <= 20)")
end
press "End"
expect("End takes it to its 400px maximum") { soon.call { near.(box.(files, "width"), 400) } }

focus_on.(inspector_handle)
press "ArrowLeft"
expect("ArrowLeft on the inspector's handle widens it by 10px") { soon.call { near.(box.(inspector, "width"), 330) } }
press "Enter"
expect("Enter collapses the inspector") { soon.call { near.(box.(inspector, "width"), 0) && attr(inspector_handle, "data-collapsed") == "" } }
press "Enter"
expect("Enter again restores its 330px") { soon.call { near.(box.(inspector, "width"), 330) } }

focus_on.(drawer_handle)
press "ArrowUp"
expect("ArrowUp on the drawer's handle makes it 10px taller") { soon.call { near.(box.(drawer, "height"), 310) } }
press "Enter"
expect("Enter collapses the drawer and the code takes its room") do
  soon.call { near.(box.(drawer, "height"), 0) && attr(drawer_handle, "data-collapsed") == "" && box.("#{block} .astryx-template-ide-editor", "height") > 500 }
end
press "Enter"
expect("Enter again restores its 310px") { soon.call { near.(box.(drawer, "height"), 310) } }

# --- the drawer's tabs -----------------------------------------------------

expect("Terminal is the selected tab at rest") { selected_tab.call == "terminal" && attr(tab.("terminal"), "aria-current") == "true" }
focus_on.(tab.("terminal"))
press "ArrowRight"
expect("ArrowRight moves focus to Problems without selecting it") { soon.call { focused.call == "problems" && selected_tab.call == "terminal" } }
press "Enter"
expect("Enter selects Problems") { soon.call { selected_tab.call == "problems" && attr(tab.("problems"), "aria-current") == "true" } }
expect("and the terminal's output stays") { visible?(text: "GET /counter 200 in 1340ms") }
click(tab.("debug"))
expect("a click selects Debug") { soon.call { selected_tab.call == "debug" } }

# --- a narrow block --------------------------------------------------------

js("document.querySelector(#{block.to_json}).parentElement.style.width = '390px'")
expect("at 390px the explorer, the inspector and their handles are gone") do
  soon.call { !visible?(files) && !visible?(files_handle) && !visible?(inspector) && !visible?(inspector_handle) }
end
expect("the code and the drawer stay") { visible?(drawer) && visible?(drawer_handle) && box.("#{block} .astryx-template-ide-editor", "height") > 100 }
expect("and the code meets the block's end edge") do
  js("getComputedStyle(document.querySelector(#{"#{block} .astryx-template-ide-editor".to_json})).paddingInlineEnd") == "0px"
end
js("document.querySelector(#{block.to_json}).parentElement.style.width = '771px'")
expect("at 769px, inside the frame's border, they are back") do
  soon.call { near.(box.(block, "width"), 769) && visible?(files) && visible?(inspector) }
end
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
