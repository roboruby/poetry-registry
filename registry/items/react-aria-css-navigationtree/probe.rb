# frozen_string_literal: true

# Rails is the page being shown: its label says so and keeps the pill in
# the ring colour, and Tab lands on its row. Collapsing Installation hides
# it, and Installation then shows a 4px dot where the pill would be, which
# a hover leaves a dot; opening Installation again takes the dot away.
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

expect("Rails' label says it is the page being shown") { attr(label.("rails"), "aria-current") == "page" }
expect("and keeps a 2px pill in the ring colour") do
  pill = mark.("rails")
  pill["display"] == "block" && pill["width"] == "2px" && pill["colour"] == paint.("--ring")
end
expect("its row takes neither Poetry's tint nor a heavier weight") { looks.("rails") == [ "rgba(0, 0, 0, 0)", "400" ] }
expect("no other row is marked") { mark.("introduction")["display"] == "none" && mark.("theming")["display"] == "none" }

js("document.activeElement?.blur(), true")
press "Tab"
expect("Tab lands on Rails' row") { js("document.activeElement.dataset.value") == "rails" }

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
