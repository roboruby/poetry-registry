# frozen_string_literal: true

# The tree is a <ul role=tree> of nested treeitems, every row rendered on
# the server and a shut group hidden. It is one Tab stop. Up and Down move
# over the rows that show and skip a disabled one; Right opens a shut row,
# then steps to its first child; Left shuts an open row, then walks to its
# parent; Home and End go to the ends; a letter jumps by label. Enter and
# Space press a button row and follow a link row, and open or shut any
# other row with children. The chevron opens and shuts its row; a press
# on a link row's surface follows the link. Rows line up past the
# chevrons, and the guides sit under each open row's chevron.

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

files = "#astryx-component-tree-list-files"
# The <li> in a tree whose label is the text, as JavaScript.
row = lambda do |tree, label|
  %([...document.querySelectorAll(#{"#{tree} [role='treeitem']".to_json})].find((li) => document.getElementById(li.getAttribute("aria-labelledby"))?.textContent.trim() === #{label.to_json}))
end
# The label of the row that holds focus, or nil.
focused = -> { js(%((() => { const li = document.activeElement?.closest("[role='treeitem']"); return li ? document.getElementById(li.getAttribute("aria-labelledby")).textContent.trim() : null })())) }
expanded = ->(tree, label) { js(%((#{row.(tree, label)}).getAttribute("aria-expanded"))) }
part = ->(tree, id, slot) { "#{tree} li[data-tree-id='#{id}'] > [data-slot='astryx-component-tree-list-row-wrapper'] [data-slot='astryx-component-tree-list-#{slot}']" }
left = ->(selector) { js(%(Math.round(document.querySelector(#{selector.to_json}).getBoundingClientRect().left * 2) / 2)) }

expect("a tree named by its label, its rows treeitems with level, position and size") do
  js(%((() => { const tree = document.querySelector(#{"#{files} [role='tree']".to_json}); const app = #{row.(files, "App.tsx")};
    return [tree.tagName, tree.getAttribute("aria-label"), app.tagName, app.getAttribute("aria-level"), app.getAttribute("aria-posinset"),
      app.getAttribute("aria-setsize"), app.parentElement.getAttribute("role")].join("|") })())) == "UL|Files|LI|2|2|3|group"
end
expect("a shut row's children are rendered, their group hidden") do
  js(%((() => { const group = (#{row.(files, "components")}).querySelector(":scope > [role='group']");
    return group.hidden && group.querySelectorAll("[role='treeitem']").length === 3 })()))
end
expect("one Tab stop, on the first row") do
  js(%([...document.querySelectorAll(#{"#{files} [role='treeitem'][tabindex='0']".to_json})].map((li) => li.dataset.treeId).join())) == "src"
end
expect("the selected row is the Tab stop of its tree, aria-selected") do
  js(%((() => { const about = #{row.("#astryx-component-tree-list-nav", "About")}; return about.getAttribute("tabindex") + about.getAttribute("aria-selected") })())) == "0true"
end
expect("a header names its tree") do
  js(%((() => { const tree = document.querySelector("#astryx-component-tree-list-docs [role='tree']"); return document.getElementById(tree.getAttribute("aria-labelledby"))?.textContent.trim() })())) == "Workspace"
end

# Rows line up: a row without children keeps the chevron's column.
expect("a leaf's label lines up with a sibling parent's label") do
  left.(part.(files, "app", "label")) == left.(part.(files, "components", "label")) &&
    left.(part.(files, "package", "label")) == left.(part.(files, "public", "label"))
end
expect("a child's label sits 16px past its parent's") { left.(part.(files, "components", "label")) - left.(part.(files, "src", "label")) == 16 }
expect("a balanced row is 36px tall, a compact one 28px") do
  js(%(Math.round(document.querySelector(#{part.(files, "src", "row").to_json}).getBoundingClientRect().height))) == 36 &&
    js(%(Math.round(document.querySelector(#{part.("#astryx-component-tree-list-docs", "changelog", "row").to_json}).getBoundingClientRect().height))) == 28
end
# The guides: under each open row's chevron, at every level.
guide = lambda do |tree, id|
  js(%((() => { const li = document.querySelector(#{"#{tree} li[data-tree-id='#{id}']".to_json});
    const owner = li.nextElementSibling ? li : li.querySelector(":scope > [data-slot='astryx-component-tree-list-row-wrapper']");
    const line = getComputedStyle(owner, "::before"); if (line.content === "none") return null;
    return Math.round((owner.getBoundingClientRect().left + parseFloat(line.left) + 0.5) * 2) / 2 })()))
end
chevron_middle = lambda do |tree, id|
  js(%((() => { const box = document.querySelector(#{part.(tree, id, "chevron").to_json}).getBoundingClientRect(); return Math.round((box.left + box.width / 2) * 2) / 2 })()))
end
lines = "#astryx-component-tree-list-guides"
expect("a guide runs under src's chevron beside its children") do
  guide.(lines, "components") == chevron_middle.(lines, "src") && guide.(lines, "app") == chevron_middle.(lines, "src")
end
expect("and one level deeper under components' chevron") do
  guide.(lines, "button") == chevron_middle.(lines, "components") && guide.(lines, "card") == chevron_middle.(lines, "components")
end
expect("no_guides draws none") { guide.("#astryx-component-tree-list-no-guides", "components").nil? }

# Every toggle and activate the trees dispatch, counted on the document.
js(%(void (() => { window.astryxTreeEvents = []; for (const name of ["toggle", "activate"])
  document.addEventListener(`community--astryx-component-tree-list:${name}`, (event) =>
    window.astryxTreeEvents.push([name, event.detail.id, event.detail.expanded ?? null].join(":"))) })()))
events = -> { js("window.astryxTreeEvents.join(' ')") }
clear = -> { js("void (window.astryxTreeEvents = [])") }

# Tab reaches the tree once.
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-tree-list-probe-before"; before.textContent = "Before";
  const tree = document.querySelector(#{files.to_json}); tree.parentElement.insertBefore(before, tree); before.scrollIntoView({ block: "center" }); before.focus(); })()))
press "Tab"
expect("Tab lands on the first row") { soon.call { focused.call == "src" } }
expect("its ring shows: 2px of the ring colour, 3px out") do
  soon.call do
    js(%((() => { const style = getComputedStyle(document.querySelector(#{part.(files, "src", "row").to_json})); return [style.outlineWidth, style.outlineStyle, style.outlineOffset].join(" ") })())) == "2px solid 3px"
  end
end
press "Tab"
expect("the next Tab leaves the tree") { soon.call { js("!document.querySelector(#{files.to_json}).contains(document.activeElement)") } }
@page.keyboard.hold(:Shift) { @page.keyboard.type(:Tab) }
wait 0.2
expect("Shift+Tab comes back to the row") { soon.call { focused.call == "src" } }
js(%(void document.getElementById("astryx-component-tree-list-probe-before").remove()))

press "ArrowDown"
expect("Down moves to the next row") { soon.call { focused.call == "components" } }
press "ArrowRight"
expect("Right opens a shut row and stays on it") { soon.call { expanded.(files, "components") == "true" && focused.call == "components" } }
expect("its children show and the toggle is announced") do
  soon.call { count(part.(files, "button", "row")) == 1 && events.call == "toggle:components:true" }
end
press "ArrowRight"
expect("Right again steps to its first child") { soon.call { focused.call == "Button.tsx" } }
press "ArrowLeft"
expect("Left on a child walks to its parent") { soon.call { focused.call == "components" } }
press "ArrowLeft"
expect("Left on an open row shuts it") { soon.call { expanded.(files, "components") == "false" && focused.call == "components" } }
press "ArrowLeft"
expect("Left on a shut child walks to its parent") { soon.call { focused.call == "src" } }
press "End"
expect("End goes to the last row that shows") { soon.call { focused.call == "README.md" } }
press "Home"
expect("Home goes to the first") { soon.call { focused.call == "src" } }
press "p"
expect("a letter jumps to the next row it starts") { soon.call { focused.call == "public" } }
press "p"
expect("the same letter again goes on to the next") { soon.call { focused.call == "package.json" } }
wait 0.6
press "Home"
clear.call
press "Enter"
expect("Enter on a row with children and no button shuts it") { soon.call { expanded.(files, "src") == "false" && events.call == "toggle:src:false" } }
press " "
expect("Space opens it again") { soon.call { expanded.(files, "src") == "true" } }
expect("the Tab stop follows the focus") { js(%((#{row.(files, "src")}).getAttribute("tabindex"))) == "0" }

clear.call
press "ArrowDown"
press "ArrowDown"
expect("Down passes over the shut group to App.tsx") { soon.call { focused.call == "App.tsx" } }
press "Enter"
expect("Enter on a button row dispatches activate with its id") { soon.call { events.call == "activate:app:" } }
clear.call
click part.(files, "readme", "label")
expect("a press on a button row dispatches activate") { soon.call { events.call == "activate:readme:" } }
clear.call
click part.(files, "public", "chevron")
expect("the chevron opens its row") { soon.call { expanded.(files, "public") == "true" && events.call == "toggle:public:true" } }
expect("and says so on itself") { attr(part.(files, "public", "chevron"), "aria-expanded") == "true" }
click part.(files, "public", "chevron")
expect("and shuts it") { soon.call { expanded.(files, "public") == "false" } }

# Focus inside a group that shuts moves to its row.
click part.(files, "components", "chevron")
focus "#{files} li[data-tree-id='card']"
expect("a child row can hold focus") { soon.call { focused.call == "Card.tsx" } }
click part.(files, "components", "chevron")
expect("shutting its parent moves focus to the parent") { soon.call { focused.call == "components" && expanded.(files, "components") == "false" } }

# A morph puts the server's markup back; what a person opened stays open.
click part.(files, "public", "chevron")
js(%(void (() => { const li = #{row.(files, "public")}; li.setAttribute("aria-expanded", "false"); li.querySelector(":scope > [role='group']").hidden = true;
  li.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true })) })()))
expect("after a morph the row a person opened is open again") do
  soon.call { expanded.(files, "public") == "true" && !js(%((#{row.(files, "public")}).querySelector(":scope > [role='group']").hidden)) }
end

# A link row: Enter and a press on its surface follow the link. The
# visit is counted and cancelled, so the page stays as it is.
settings = "#astryx-component-tree-list-settings"
js(%(void (() => { window.astryxTreeVisits = []; document.addEventListener("turbo:before-visit", (event) => {
  window.astryxTreeVisits.push(new URL(event.detail.url).hash); event.preventDefault() }) })()))
visits = -> { js("window.astryxTreeVisits.join(' ')") }
focus "#{settings} li[data-tree-id='docs']"
press "Enter"
expect("Enter on a link row follows its link") { soon.call { visits.call == "#astryx-component-tree-list-settings-panel" } }
js("void (window.astryxTreeVisits = [])")
click part.(settings, "docs", "end")
expect("a press on the row outside its link follows it too") { soon.call { visits.call == "#astryx-component-tree-list-settings-panel" } }
expect("once, not twice") { stays.call { visits.call == "#astryx-component-tree-list-settings-panel" } }

# A disabled row: skipped by the arrows, and a press does nothing.
docs = "#astryx-component-tree-list-docs"
focus "#{docs} li[data-tree-id='reference']"
press "ArrowDown"
expect("Down passes over a disabled row") { soon.call { focused.call == "Changelog" } }
expect("the disabled row is aria-disabled with no Tab stop") do
  js(%((() => { const li = #{row.(docs, "Drafts")}; return li.getAttribute("aria-disabled") + li.getAttribute("tabindex") })())) == "true-1"
end
clear.call
js(%(void document.querySelector(#{part.(docs, "drafts", "action").to_json}).click()))
focus "#{docs} li[data-tree-id='drafts']"
press "Enter"
expect("its button and Enter do nothing") { stays.call { events.call == "" } }
