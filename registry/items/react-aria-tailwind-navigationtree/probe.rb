# frozen_string_literal: true

# Tailwind CSS is the page being shown: its label says so and keeps the pill
# in the ring colour, a hover included, and Tab lands on its row. Each
# collapsed row above it shows a 4px dot where the pill would be, and the
# dot follows the rows as they open and close.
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
expect("Tab lands on Tailwind CSS's row") { js("document.activeElement.dataset.value") == "tailwind" }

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
