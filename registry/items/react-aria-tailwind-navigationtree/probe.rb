# frozen_string_literal: true

# Two navigations, each one tree and its own panel. In the first, Tailwind
# CSS is the page being shown: its label says so and keeps the pill in the
# ring colour, a hover included, and Tab lands on its row. Each collapsed
# row above it shows a 4px dot where the pill would be, and the dot follows
# the rows as they open and close.
#
# The second holds its two sections as groups under their headings, and
# useTree, under Hooks in Reference, is the page being shown: Hooks is
# collapsed, so it shows the dot and is the tree's one Tab stop. The arrow
# keys cross from Guides into Reference and back, never stopping on a
# heading, opening Hooks shows the pill on useTree, and Enter on a row
# follows its link. In both, each row's label is written before its chevron,
# which sits at the row's end.
tree = ->(name) { %([data-slot="tree"][aria-label="#{name}"]) }
row = ->(value) { %([data-slot="tree-item"][data-value="#{value}"]) }
label = ->(value) { %(#{row.(value)} [data-slot="tree-item-label"]) }
toggle = ->(value) { %(#{row.(value)} [data-slot="tree-item-toggle"]) }
mark = lambda do |value|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{label.(value).to_json}), "::before");
      return { display: style.display, width: style.width, height: style.height, colour: style.backgroundColor };
    })()
  JS
end
paint = lambda do |token|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("span");
      swatch.style.backgroundColor = "var(#{token})";
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).backgroundColor;
      swatch.remove();
      return colour;
    })()
  JS
end
dot = ->(value) { mark.(value).values_at("display", "width", "height") == %w[block 4px 4px] }
shown = ->(value) { mark.(value)["display"] != "none" }
looks = ->(value) { js(%((() => { const style = getComputedStyle(document.querySelector(#{row.(value).to_json})); return [style.backgroundColor, style.fontWeight]; })())) }
focused = -> { js("document.activeElement.dataset.value") }
# Polls until the block holds or about ten seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 10
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# What Tab can land on inside a tree: anything showing that takes Tab.
stops = lambda do |name|
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{tree.(name)} *".to_json}))
      .filter((element) => element.tabIndex >= 0 && !element.closest("[hidden]"))
      .map((element) => element.dataset.value)
  JS
end
# A row's label and its chevron, or a leaf's spacer: which comes first in
# the document, where each sits, and whether CSS reorders either.
order = lambda do |value|
  js(<<~JS)
    (() => {
      const cell = document.querySelector(#{"#{row.(value)} [role=\"gridcell\"]".to_json});
      const [first, last] = [cell.firstElementChild, cell.lastElementChild];
      return {
        first: first.dataset.slot || null, last: last.dataset.slot || last.getAttribute("aria-hidden"),
        orders: [getComputedStyle(first).order, getComputedStyle(last).order],
        trails: last.getBoundingClientRect().left >= first.getBoundingClientRect().right - 0.5,
        width: last.getBoundingClientRect().width
      };
    })()
  JS
end

panels = js(<<~JS)
  Array.from(document.querySelectorAll('[data-slot="tree"]')).map((panel) => {
    const style = getComputedStyle(panel);
    return [style.width, style.borderTopWidth, style.overflowY, style.maxHeight];
  })
JS
expect("each navigation is one tree, a 224px panel that scrolls past 288px") { panels == [ %w[224px 1px auto 288px] ] * 2 }
{ "styling" => "Styling", "collections" => "Collections" }.each do |value, name|
  expect("#{name}'s label is written before its chevron, which trails it with no reordering") do
    parts = order.(value)
    parts.values_at("first", "last") == %w[tree-item-label tree-item-toggle] && parts["orders"] == %w[0 0] && parts["trails"]
  end
end
{ "introduction" => "Introduction", "forms" => "Forms" }.each do |value, name|
  expect("#{name}'s label is written before the 24px space a leaf keeps for a chevron") do
    parts = order.(value)
    parts.values_at("first", "last") == %w[tree-item-label true] && parts["trails"] && parts["width"] == 24
  end
end

expect("Tailwind CSS's label says it is the page being shown") { attr(label.("tailwind"), "aria-current") == "page" }
expect("and keeps a 2px pill in the ring colour") do
  pill = mark.("tailwind")
  pill["display"] == "block" && pill["width"] == "2px" && pill["colour"] == paint.("--ring")
end
expect("its row takes neither Poetry's tint nor a heavier weight") { looks.("tailwind") == [ "rgba(0, 0, 0, 0)", "400" ] }
expect("no row above it shows a dot while they are open") { !shown.("getting-started") && !shown.("styling") }
hover label.("tailwind")
expect("a hover keeps the pill in the ring colour") { mark.("tailwind")["colour"] == paint.("--ring") }

js("document.activeElement?.blur(), true")
press "Tab"
expect("Tab lands on Tailwind CSS's row") { focused.() == "tailwind" }

click toggle.("styling")
expect("collapsing Styling shows a 4px dot on it in the hover pill's colour") do
  dot.("styling") && mark.("styling")["colour"] == paint.("--muted-foreground")
end
expect("in the row's own weight") { looks.("styling").last == "400" }
expect("an open row above it shows none") { !shown.("getting-started") }
expect("a collapsed row that holds no current page shows none") { !shown.("components") }
hover label.("styling")
expect("a hover leaves the dot a dot") { dot.("styling") }

click toggle.("getting-started")
expect("collapsing Getting started moves the dot to it") { dot.("getting-started") }
click toggle.("getting-started")
expect("opening it again takes its dot away and Styling, still collapsed, keeps its own") do
  !shown.("getting-started") && dot.("styling")
end
click toggle.("styling")
expect("opening Styling shows the pill on Tailwind CSS again") { !shown.("styling") && mark.("tailwind")["width"] == "2px" }

sections = js(<<~JS)
  Array.from(document.querySelectorAll('[data-slot="tree-group"]')).map((group) => {
    const heading = group.firstElementChild;
    const style = getComputedStyle(heading);
    return {
      tree: group.parentElement.getAttribute("aria-label"), role: group.getAttribute("role"), slot: heading.dataset.slot,
      name: document.getElementById(group.getAttribute("aria-labelledby"))?.textContent.trim(),
      look: [style.fontSize, style.fontWeight, style.paddingTop, style.paddingLeft],
      above: getComputedStyle(group).marginTop
    };
  })
JS
expect("the second navigation's sections are two groups of rows named by their headings") do
  sections.map { _1.values_at("tree", "name") } == [ %w[Sections Guides], %w[Sections Reference] ] &&
    sections.all? { _1["role"] == "rowgroup" && _1["slot"] == "tree-group-heading" }
end
expect("each heading is 14px semibold with 4px 8px round it") { sections.all? { _1["look"] == %w[14px 600 4px 8px] } }
expect("and Reference stands 16px below Guides, past the tree's own 2px") do
  sections.map { _1["above"] } == %w[0px 16px] && js(%(getComputedStyle(document.querySelector(#{tree.("Sections").to_json})).rowGap)) == "2px"
end

expect("useTree, hidden under Hooks, is the page being shown there") { attr(label.("use-tree"), "aria-current") == "page" && js(%(document.querySelector(#{row.("use-tree").to_json}).hidden)) }
expect("so Hooks, collapsed in Reference, shows the 4px dot") { dot.("hooks") && mark.("hooks")["colour"] == paint.("--muted-foreground") }
expect("and is the one Tab stop of its tree") { stops.("Sections") == [ "hooks" ] }
press "Tab"
expect("Tab from the first navigation lands on Hooks") { focused.() == "hooks" }
press "ArrowUp"
expect("Up crosses the heading into Guides, onto Drag and drop") { focused.() == "dnd" }
expect("which is now the one Tab stop") { stops.("Sections") == [ "dnd" ] }
press "ArrowDown"
expect("and Down crosses back into Reference, onto Hooks") { focused.() == "hooks" }
press "ArrowRight"
expect("opening Hooks takes its dot away and shows the pill on useTree in the ring colour") do
  pill = mark.("use-tree")
  !shown.("hooks") && pill.values_at("display", "width") == %w[block 2px] && pill["colour"] == paint.("--ring")
end
expect("useTree's row takes neither Poetry's tint nor a heavier weight") { looks.("use-tree") == [ "rgba(0, 0, 0, 0)", "400" ] }
click toggle.("hooks")
expect("and collapsing Hooks again brings its dot back") { dot.("hooks") }

# Last: the pilot host's Turbo answers a followed link by drawing the page
# again, a moment later.
focus row.("dnd")
press "Enter"
expect("Enter on Drag and drop follows its link") { soon.call { js("location.hash") == "#dnd" } }
