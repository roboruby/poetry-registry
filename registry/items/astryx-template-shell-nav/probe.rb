# frozen_string_literal: true

# The block at rest: the menu bar named "Astryx Studio menu bar" with its
# five menus, the search field, Run and Share; the file tree with
# AppShell.tsx selected and public shut, in a 240px side navigation. File
# opens its rows with their key caps, each 28px tall (a small trigger's
# menu), and Escape closes it back to its trigger. A click in the search
# field opens the command palette by sending its --open command to the
# palette's root, the field as the source, and Escape gives focus back to
# the field; typing filters it and choosing a command closes it; Ctrl+K
# and Cmd+K open it
# from inside the field. The search field takes no text. Run and Share
# toast, one of each at a time. A folder shuts and opens. The handle's
# keys size the side navigation. Run's tooltip opens on hover and on
# keyboard focus.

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

block = "[data-slot='astryx-template-shell-nav']"
bar = "#{block} nav[aria-label='Astryx Studio menu bar']"
search = "#shell-nav-search"
palette_root = "#shell-nav-palette"
palette = "#{block} [data-slot='astryx-component-command-palette'] dialog"
palette_input = "#{palette} [data-slot='command-input']"
run = "#{bar} button[aria-label='Run project']"
share = "#{bar} button[data-astryx-template-shell-nav-toast='share']"
handle = "#shell-nav-nav-handle"
side_nav = "#shell-nav-nav"
row = ->(id) { "#shell-nav-tree [role='treeitem'][data-tree-id='#{id}']" }
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The bar's menu triggers, File to Help, in order.
triggers = "#{bar} [data-slot='dropdown-menu-trigger']"
menu_index = { "File" => 0, "Edit" => 1, "View" => 2, "Window" => 3, "Help" => 4 }
# The open menu's rows, as [words, key cap's name].
open_rows = lambda do
  js(<<~JS)
    (() => {
      const panel = Array.from(document.querySelectorAll('[data-slot="dropdown-menu-content"]')).find((element) => element.hasAttribute("data-open"));
      if (!panel) return null;
      return Array.from(panel.querySelectorAll('[data-slot="dropdown-menu-item"]')).map((item) => {
        const keys = item.querySelector('[data-slot="astryx-component-kbd"]');
        return [item.innerText.replace(/\\s+/g, " ").trim(), keys ? keys.getAttribute("aria-label") : null, Math.round(item.getBoundingClientRect().height)];
      });
    })()
  JS
end
open_panel_width = lambda do
  js("(() => { const panel = Array.from(document.querySelectorAll('[data-slot=\"dropdown-menu-content\"]')).find((element) => element.hasAttribute('data-open')); return panel ? Math.round(panel.getBoundingClientRect().width) : 0; })()")
end
# The palette's commands that show, by their words.
shown_commands = lambda do
  js("Array.from(document.querySelectorAll(#{"#{palette} [data-slot='command-item']".to_json})).filter((item) => !item.hidden && item.getBoundingClientRect().height > 0).map((item) => item.innerText.trim())")
end
palette_open = -> { js("Boolean(document.querySelector(#{palette.to_json})?.open)") }
# The tooltip that shows, by its words.
tip_shown = lambda do |words|
  js(<<~JS)
    Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => {
      const box = tip.getBoundingClientRect();
      return box.width > 0 && box.height > 0 && getComputedStyle(tip).visibility !== "hidden" && tip.textContent.trim() === #{words.to_json};
    })
  JS
end
# A keydown of K with a modifier, from the element that has focus, as a
# person's chord arrives at the page.
chord = lambda do |modifier|
  js("document.activeElement.dispatchEvent(new KeyboardEvent('keydown', { key: 'k', code: 'KeyK', #{modifier}: true, bubbles: true, cancelable: true }))")
end

# --- at rest --------------------------------------------------------------

expect("the bar holds the five menus, the search field, Run and Share") do
  js("Array.from(document.querySelectorAll(#{"#{bar} [data-slot='dropdown-menu-trigger']".to_json})).map((button) => button.textContent.trim())") ==
    %w[File Edit View Window Help] && visible?(search) && visible?(run) && text(share) == "Share"
end
expect("the search field is named and hinted as the original's") do
  attr(search, "placeholder") == "Search files and commands…" &&
    js("document.querySelector('label[for=\"shell-nav-search\"]')?.textContent.trim()") == "Search files and commands"
end
expect("the side navigation is 240px wide") { (width.(side_nav) - 240).abs < 1 }
expect("AppShell.tsx is the selected row, src and components open, public shut") do
  attr(row.("AppShell.tsx"), "aria-selected") == "true" && attr(row.("src"), "aria-expanded") == "true" &&
    attr(row.("components"), "aria-expanded") == "true" && attr(row.("public"), "aria-expanded") == "false"
end
expect("the editor shows three tab cards and fourteen line marks") do
  count("#{block} [data-slot='astryx-component-layout-header'] [data-slot='card']") == 3 &&
    js("document.querySelectorAll(#{"#{block} [data-slot='astryx-component-layout-content'] [data-slot='astryx-component-stack'][data-direction='vertical'] > *".to_json}).length") == 14
end

# --- a menu -----------------------------------------------------------------

click triggers, nth: menu_index["File"]
expect("File opens its rows, New File with ⌘N at its end") do
  soon.call { (rows = open_rows.call) && rows.first == [ "New File ⌘N", "⌘N", 28 ] && rows.size == 6 }
end
expect("the rows are New Window, Open..., Save, Save As... and Close Editor with their keys") do
  open_rows.call.map { _1[1] } == %w[⌘N ⇧⌘N ⌘O ⌘S ⇧⌘S ⌘W]
end
expect("its panel is 280px wide") { open_panel_width.call == 280 }
expect("every File row is 28px tall, a small trigger's menu") { open_rows.call.map(&:last) == [ 28 ] * 6 }
press "Escape"
expect("Escape closes it") { soon.call { open_rows.call.nil? } }
expect("and focus is back on File") { soon.call { active.include?("File") && attr(triggers, "aria-expanded", nth: menu_index["File"]) == "false" } }

click triggers, nth: menu_index["Help"]
expect("Help's rows carry no keys") { soon.call { (rows = open_rows.call) && rows.map(&:first) == [ "Documentation", "Release Notes", "Report Issue", "About" ] && rows.all? { _1[1].nil? } } }
press "Escape"
expect("Escape closes Help") { soon.call { open_rows.call.nil? } }

# --- the command palette ---------------------------------------------------

# The commands the palette's root receives, as [command, source's id].
js(<<~JS)
  (() => {
    const root = document.querySelector(#{palette_root.to_json});
    window.shellNavCommands = [];
    root.addEventListener("command", (event) => window.shellNavCommands.push([event.command, event.source?.id ?? null]));
  })()
JS
received = -> { js("window.shellNavCommands") }
click search
expect("a click in the search field sends the palette's root its --open command, the field as the source") do
  soon.call { received.call == [ [ "--open", "shell-nav-search" ] ] }
end
expect("which opens the palette with focus in its search") { soon.call { palette_open.call && active.include?("command-input") } }
press "Escape"
expect("Escape closes it and gives focus back to the search field") do
  soon.call { !palette_open.call && js("document.activeElement.id") == "shell-nav-search" }
end
click search
expect("a click in the search field opens the palette, named Search files and commands") do
  soon.call do
    palette_open.call &&
      js("(() => { const dialog = document.querySelector(#{palette.to_json}); const title = document.getElementById(dialog.getAttribute('aria-labelledby')); return title && title.textContent.trim(); })()") == "Search files and commands"
  end
end
expect("with focus in its search and the eleven commands") { soon.call { active.include?("command-input") } && shown_commands.call.size == 11 }
type "to"
expect("typing filters it") { soon.call { shown_commands.call == [ "Toggle Terminal", "Go to Symbol…", "TopNav.tsx" ] } }
type "zzz"
expect("a query that matches nothing leaves no command") { soon.call { shown_commands.call.empty? } }
6.times { press "Backspace" }
expect("an empty query shows them all") { soon.call { shown_commands.call.size == 11 } }
type "nav"
click "#{palette} [data-slot='command-item'][data-value='topnav']"
expect("choosing a command closes the palette") { soon.call { !palette_open.call } }
expect("and puts focus back in the search field") { soon.call { js("document.activeElement.id") == "shell-nav-search" } }

focus search
chord.("ctrlKey")
expect("Ctrl+K opens it from inside the search field") { soon.call { palette_open.call && active.include?("command-input") } }
chord.("ctrlKey")
expect("Ctrl+K again keeps it open") { stays.call { palette_open.call } }
press "Escape"
expect("Escape closes it") { soon.call { !palette_open.call } }
focus run
chord.("metaKey")
expect("Cmd+K opens it too") { soon.call { palette_open.call } }
press "Escape"
expect("Escape closes it again") { soon.call { !palette_open.call } }

focus search
type "abc"
expect("the search field holds no text of its own") { stays.call { value(search) == "" } }

# --- the demo toasts --------------------------------------------------------

click run
expect("Run shows its toast") { soon.call { toasts.call.include?("Demo: the project would run here") } }
click run
expect("a second Run replaces the first toast") { soon.call { toasts.call.count("Demo: the project would run here") == 1 } }
click share
expect("Share shows its toast") { soon.call { toasts.call.include?("Demo: sharing would start here") } }

# --- the tree ---------------------------------------------------------------

click "#{row.('src')} [data-slot='astryx-component-tree-list-chevron']"
expect("src's chevron shuts it, its rows gone") do
  soon.call { attr(row.("src"), "aria-expanded") == "false" && !visible?(row.("components")) && visible?(row.("public")) }
end
click "#{row.('src')} [data-slot='astryx-component-tree-list-chevron']"
expect("and opens it again") { soon.call { attr(row.("src"), "aria-expanded") == "true" && visible?(row.("AppShell.tsx")) } }
click "#{row.('public')} [data-slot='astryx-component-tree-list-chevron']"
expect("public opens to favicon.ico and robots.txt") do
  soon.call { attr(row.("public"), "aria-expanded") == "true" && visible?(row.("favicon.ico")) && visible?(row.("robots.txt")) }
end

# --- the side navigation's handle -----------------------------------------

focus handle
press "ArrowRight"
expect("ArrowRight on the handle widens the side navigation by 10px") { soon.call { (width.(side_nav) - 250).abs < 1 } }
press "End"
expect("End takes it to its 400px maximum") { soon.call { (width.(side_nav) - 400).abs < 1 } }
press "Home"
expect("Home to its 180px minimum") { soon.call { (width.(side_nav) - 180).abs < 1 } }
6.times { press "ArrowRight" }
expect("and back to 240px") { soon.call { (width.(side_nav) - 240).abs < 1 && attr(handle, "aria-valuenow").to_f.round == 240 } }

# --- Run's tooltip ----------------------------------------------------------

hover run
expect("Run's tooltip opens on hover") { soon.call { tip_shown.("Run") } }
hover "#{block} [data-slot='astryx-component-layout-content']"
expect("and shuts when the pointer leaves") { soon.call { !tip_shown.("Run") } }
3.times do |round|
  js("void document.querySelector(#{run.to_json}).scrollIntoView({ block: 'center' })")
  wait 0.3
  focus search
  press "Tab"
  expect("Tab from the search field reaches Run (round #{round + 1})") { soon.call { active.include?("Run project") } }
  expect("its tooltip opens on that focus (round #{round + 1})") { soon.call { tip_shown.("Run") } }
  focus search
  expect("and shuts when focus leaves (round #{round + 1})") { soon.call { !tip_shown.("Run") } }
end
