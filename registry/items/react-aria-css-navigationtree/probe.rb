# frozen_string_literal: true

# The navigation is one tree, the panel, and its two sections are groups
# under their headings. Each row's label is written before its chevron,
# which sits at the row's end. Rails is the page being shown: its label says
# so and keeps the pill in the ring colour, and Tab lands on its row, the
# tree's one Tab stop. The arrow keys cross from Getting started into
# Components and back, never stopping on a heading, and Enter on a row
# follows its link. Collapsing Installation hides Rails, and Installation
# then shows a 4px dot where the pill would be, which a hover leaves a dot;
# opening Installation again takes the dot away.
tree = %([data-slot="tree"])
row = ->(value) { %([data-slot="tree-item"][data-value="#{value}"]) }
label = ->(value) { %(#{row.(value)} [data-slot="tree-item-label"]) }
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
# What Tab can land on inside the tree: anything showing that takes Tab.
stops = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{tree} *".to_json}))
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

panel = js(<<~JS)
  (() => {
    const style = getComputedStyle(document.querySelector(#{tree.to_json}));
    return { width: style.width, border: style.borderTopWidth, overflow: style.overflowY, limit: style.maxHeight };
  })()
JS
expect("the navigation is one tree, the 250px panel that scrolls past 300px") do
  count(tree) == 1 && panel.values_at("width", "overflow", "limit") == %w[250px auto 300px] && panel["border"].to_f.positive?
end
sections = js(<<~JS)
  Array.from(document.querySelectorAll('[data-slot="tree-group"]')).map((group) => {
    const heading = group.firstElementChild;
    const style = getComputedStyle(heading);
    return {
      role: group.getAttribute("role"), slot: heading.dataset.slot,
      name: document.getElementById(group.getAttribute("aria-labelledby"))?.textContent.trim(),
      look: [style.fontSize, style.fontWeight, style.paddingTop, style.paddingLeft],
      above: getComputedStyle(group).marginTop
    };
  })
JS
expect("its sections are two groups of rows named by their headings") do
  sections.map { _1["name"] } == [ "Getting started", "Components" ] &&
    sections.all? { _1["role"] == "rowgroup" && _1["slot"] == "tree-group-heading" }
end
expect("each heading is 12px semibold with 4px 8px round it") { sections.all? { _1["look"] == %w[12px 600 4px 8px] } }
expect("and Components stands 16px below Getting started") { sections.map { _1["above"] } == %w[0px 16px] }

expect("Installation's label is written before its chevron, which trails it with no reordering") do
  parts = order.("installation")
  parts.values_at("first", "last") == %w[tree-item-label tree-item-toggle] && parts["orders"] == %w[0 0] && parts["trails"]
end
expect("and a leaf's label before the 24px space it keeps for one") do
  parts = order.("introduction")
  parts.values_at("first", "last") == %w[tree-item-label true] && parts["trails"] && parts["width"] == 24
end

expect("Rails' label says it is the page being shown") { attr(label.("rails"), "aria-current") == "page" }
expect("and keeps a 2px pill in the ring colour") do
  pill = mark.("rails")
  pill["display"] == "block" && pill["width"] == "2px" && pill["colour"] == paint.("--ring")
end
expect("its row takes neither Poetry's tint nor a heavier weight") { looks.("rails") == [ "rgba(0, 0, 0, 0)", "400" ] }
expect("no other row is marked") { mark.("introduction")["display"] == "none" && mark.("theming")["display"] == "none" }

js("document.activeElement?.blur(), true")
press "Tab"
expect("Tab lands on Rails' row") { focused.() == "rails" }
expect("the tree's one Tab stop") { stops.() == [ "rails" ] }
press "ArrowDown"
press "ArrowDown"
expect("two rows down is Theming, the last row showing in Getting started") { focused.() == "theming" }
press "ArrowDown"
expect("Down crosses the heading into Components, onto Buttons") { focused.() == "buttons" }
expect("which is now the one Tab stop") { stops.() == [ "buttons" ] }
press "ArrowUp"
expect("and Up crosses back onto Theming") { focused.() == "theming" }

click "#{row.("installation")} [data-slot=\"tree-item-toggle\"]"
expect("collapsing Installation hides Rails") { js(%(document.querySelector(#{row.("rails").to_json}).hidden)) }
expect("and Installation shows a 4px dot in the pill's colour") do
  dot = mark.("installation")
  dot["display"] == "block" && dot["width"] == "4px" && dot["height"] == "4px" && dot["colour"] == paint.("--foreground")
end
expect("in the row's own weight") { looks.("installation").last == "400" }
expect("a collapsed row that holds no current page shows none") { mark.("theming")["display"] == "none" }
hover label.("installation")
expect("a hover leaves the dot a dot") { mark.("installation")["width"] == "4px" }

click "#{row.("installation")} [data-slot=\"tree-item-toggle\"]"
expect("opening Installation again takes the dot away") { mark.("installation")["display"] == "none" }
expect("and shows Rails' pill") { mark.("rails")["display"] == "block" && mark.("rails")["width"] == "2px" }

# Last: the pilot host's Turbo answers a followed link by drawing the page
# again, a moment later.
focus row.("buttons")
press "Enter"
expect("Enter on Buttons follows its link") { soon.call { js("location.hash") == "#buttons" } }
