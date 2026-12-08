# frozen_string_literal: true

# The original's accordion keys and its CollapseButton. ArrowDown and
# ArrowUp move focus between the folder rows of one level, round from the
# last to the first, and Home and End go to its ends; a folder that cannot
# be selected is passed over. The collapse button in the second tree closes
# every open folder, and opens the ones that can open when none is open,
# without moving the selection.
focused = -> { js("document.activeElement.textContent.trim()") }
trees = %(document.querySelectorAll('[data-slot="magicui-file-tree"]'))
open_in = lambda do |tree|
  js(%(Array.from(#{trees}[#{tree}].querySelectorAll('[data-slot="magicui-file-tree-folder"][data-open]')).map((folder) => folder.querySelector('[data-slot="collapsible-trigger"]').textContent.trim())))
end

focus '[data-value="2"]'
press "ArrowDown"
expect("ArrowDown on app moves to components, the next folder of its level") { focused.call == "components" }
press "ArrowDown"
expect("then to lib") { focused.call == "lib" }
press "ArrowDown"
expect("and from the last round to the first") { focused.call == "app" }
press "ArrowUp"
expect("ArrowUp from the first goes round to the last") { focused.call == "lib" }
press "Home"
expect("Home goes to the level's first folder") { focused.call == "app" }
press "End"
expect("End to its last") { focused.call == "lib" }
expect("the keys moved focus without opening or closing a folder") { open_in.call(0) == %w[src app components ui lib] }

focus '[data-value="g1"]'
press "ArrowDown"
expect("in the second tree the folder that cannot be selected is passed over") { focused.call == "lib" }

focus '[data-value="6"]'
press "ArrowDown"
expect("a file row takes no arrow") { focused.call == "header.tsx" }

expect("the second tree opens with lib and tasks") { open_in.call(1) == %w[lib tasks] }
expect("its collapse button is named Toggle") { text('[data-slot="magicui-file-tree-collapse-button"]') == "Toggle" }
click '[data-slot="magicui-file-tree-collapse-button"]'
wait 0.5
expect("a click on the collapse button closes every open folder") { open_in.call(1).empty? }
click '[data-slot="magicui-file-tree-collapse-button"]'
wait 0.5
expect("a second click opens the folders that can open") { open_in.call(1) == %w[lib tasks] }
expect("and the selection stays on release10.rake") do
  js(%(#{trees}[1].querySelector('[aria-current="true"]')?.textContent.trim())) == "release10.rake"
end
expect("the first tree is untouched") { open_in.call(0) == %w[src app components ui lib] }
