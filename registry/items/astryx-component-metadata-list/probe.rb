# frozen_string_literal: true

# A metadata list is a <dl> of <dt> labels and <dd> values. With labels at
# the start, every label shares one track and each value starts on the same
# line beside it; a label width fixes that track and two columns give two
# label and value pairs a row. With max_items: only that many items show,
# and the Show more button after the list names the list it controls, shows
# the rest on a click or Enter and turns to Show less with focus kept on it,
# then hides them again. A horizontal list is a row of stacked items.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# The lefts of a list's values, and of its labels, relative to the <dl>.
lefts = lambda do |list, part|
  js(%((() => { const dl = document.querySelector(#{"#{list} > dl".to_json}); const left = dl.getBoundingClientRect().left;
    return [...dl.querySelectorAll(#{"[data-slot='metadata-list-#{part}']".to_json})].filter((e) => e.offsetParent !== null)
      .map((e) => Math.round(e.getBoundingClientRect().left - left)).join(",") })()))
end
shown = ->(list) { js("[...document.querySelectorAll(#{"#{list} dt".to_json})].filter((e) => e.offsetParent !== null).map((e) => e.textContent.trim()).join(',')") }

details = "#astryx-component-metadata-list-details"
expect("the list is a <dl> of <dt> and <dd> pairs under its title") do
  js(%((() => { const root = document.querySelector(#{details.to_json});
    return [root.firstElementChild.dataset.slot, root.firstElementChild.textContent.trim(), root.querySelector("dl").children.length,
      root.querySelectorAll("dl > div > dt + dd").length].join("|") })())) == "astryx-component-metadata-list-title|Project Details|6|6"
end
expect("labels at the start share one track: every value starts on the same line, 16px past the widest label") do
  widest = js(%(Math.max(...[...document.querySelectorAll(#{"#{details} dt".to_json})].map((e) => { const range = document.createRange();
    range.selectNodeContents(e); return range.getBoundingClientRect().width; }))))
  values = lefts.(details, "value").split(",").uniq
  note("value lefts", values.join(","))
  values.size == 1 && (values.first.to_i - (widest + 16)).abs <= 1
end
expect("a label is 14px medium in the muted colour, its value 14px regular") do
  js(%((() => { const dt = getComputedStyle(document.querySelector(#{"#{details} dt".to_json})); const dd = getComputedStyle(document.querySelector(#{"#{details} dd".to_json}));
    return [dt.fontSize, dt.fontWeight, dd.fontSize, dd.fontWeight, dt.color !== dd.color].join("|") })())) == "14px|500|14px|400|true"
end

width = "#astryx-component-metadata-list-width"
expect("a 120px label width puts every value 136px in") { lefts.(width, "value") == "136,136,136" }

two = "#astryx-component-metadata-list-two"
expect("two columns at the start lay two label and value pairs in a row") do
  js(%((() => { const tops = [...document.querySelectorAll(#{"#{two} dt".to_json})].map((e) => Math.round(e.getBoundingClientRect().top));
    return tops[0] === tops[1] && tops[2] === tops[3] && tops[2] > tops[0] })()))
end

deployment = "#astryx-component-metadata-list-deployment"
expect("an item's icon is a 16px decorative glyph before its label") do
  js(%((() => { const svg = document.querySelector(#{"#{deployment} dt [data-slot='astryx-component-metadata-list-icon'] svg".to_json});
    const box = svg.getBoundingClientRect(); return [Math.round(box.width), svg.getAttribute("aria-hidden"), svg.closest("dt").textContent.trim()].join("|") })())) == "16|true|Environment"
end

horizontal = "#astryx-component-metadata-list-horizontal"
expect("a horizontal list stacks each label over its value, 16px between items") do
  js(%((() => { const items = [...document.querySelectorAll(#{"#{horizontal} [data-slot='metadata-list-item']".to_json})];
    const a = items[0].getBoundingClientRect(); const b = items[1].getBoundingClientRect();
    const dt = items[0].querySelector("dt").getBoundingClientRect(); const dd = items[0].querySelector("dd").getBoundingClientRect();
    return Math.round(b.left - a.right) === 16 && Math.round(dd.top - dt.bottom) === 2 && Math.round(a.top) === Math.round(b.top) })()))
end

collapsible = "#astryx-component-metadata-list-collapsible"
toggle = "#{collapsible} [data-slot='astryx-component-metadata-list-toggle']"
expect("three of six items show, the rest hidden") { soon.call { shown.(collapsible) == "Name,Status,Owner" } }
expect("the toggle reads Show more, collapsed, and controls the list") do
  dl = attr("#{collapsible} dl", "id")
  text(toggle) == "Show more" && attr(toggle, "aria-expanded") == "false" && attr(toggle, "aria-controls") == dl && !dl.to_s.empty?
end
expect("the toggle is the primary colour in 14px medium") do
  js(%((() => { const s = getComputedStyle(document.querySelector(#{toggle.to_json})); const probe = document.createElement("span");
    probe.style.color = "var(--primary)"; document.body.append(probe); const primary = getComputedStyle(probe).color; probe.remove();
    return [s.color === primary, s.fontSize, s.fontWeight, s.paddingTop, s.backgroundColor].join("|") })())) == "true|14px|500|8px|rgba(0, 0, 0, 0)"
end

js(%(void document.querySelector(#{toggle.to_json}).scrollIntoView({ block: "center" })))
click toggle
expect("a click shows all six items") { soon.call { shown.(collapsible) == "Name,Status,Owner,Created,Updated,Priority" } }
expect("the toggle turns to Show less, expanded") { soon.call { text(toggle) == "Show less" && attr(toggle, "aria-expanded") == "true" } }
expect("focus stays on the toggle") { soon.call { js("document.activeElement === document.querySelector(#{toggle.to_json})") } }
expect("the shown items line up with the first three") { lefts.(collapsible, "value").split(",").uniq.size == 1 }
shot("expanded")

press "Enter"
expect("Enter hides them again") { soon.call { shown.(collapsible) == "Name,Status,Owner" } }
expect("the toggle reads Show more again, collapsed, with focus kept") do
  soon.call { text(toggle) == "Show more" && attr(toggle, "aria-expanded") == "false" && js("document.activeElement === document.querySelector(#{toggle.to_json})") }
end

press " "
expect("Space shows them again") { soon.call { shown.(collapsible).split(",").size == 6 && text(toggle) == "Show less" } }
click toggle
expect("a second click hides them") { soon.call { shown.(collapsible).split(",").size == 3 } }

expect("only the list with more items than max_items: has a toggle") do
  count("[data-slot='astryx-component-metadata-list-toggle']") == 1
end
