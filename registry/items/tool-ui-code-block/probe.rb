# frozen_string_literal: true

# A block past max_collapsed_lines: opens collapsed to 200 px with "Show
# all N lines", and with expanded: true opens whole with "Collapse", as
# the original's expanded and defaultExpanded do. Either toggle flips the
# block, its label and aria-expanded at once and dispatches
# community--tool-ui-code-block:toggle with { expanded }.
block = ->(file) { %(Array.from(document.querySelectorAll('[data-slot="tool-ui-code-block"]')).find((root) => root.textContent.includes(#{file.to_json}))) }
state = lambda do |file|
  js(<<~JS)
    (() => {
      const root = #{block.call(file)};
      const toggle = root.querySelector('[data-slot="tool-ui-code-block-toggle"]');
      return { collapsed: root.dataset.collapsed, expanded: toggle.getAttribute("aria-expanded"),
        label: toggle.innerText.replace(/\\s+/g, " ").trim(), height: Math.round(root.querySelector("pre").getBoundingClientRect().height) };
    })()
  JS
end

js(<<~JS)
  (() => {
    window.codeBlockToggles = [];
    document.addEventListener("community--tool-ui-code-block:toggle", (event) => window.codeBlockToggles.push(event.detail.expanded));
    return true;
  })()
JS

fibonacci = state.call("fibonacci.py")
note("fibonacci.py on load", fibonacci)
expect("an 18-line block over max_collapsed_lines: 8 opens collapsed to 200 px") do
  fibonacci.values_at("collapsed", "expanded", "label") == [ "true", "false", "Show all 18 lines" ] && fibonacci["height"] <= 200
end
search = state.call("search_tool.rb")
note("search_tool.rb on load", search)
expect("with expanded: true a 12-line block opens whole, its toggle reading Collapse") do
  search.values_at("collapsed", "expanded", "label") == [ "false", "true", "Collapse" ] && search["height"] > 200
end

click text: "Show all 18 lines"
fibonacci = state.call("fibonacci.py")
expect("Show all opens the collapsed block whole") do
  fibonacci.values_at("collapsed", "expanded", "label") == [ "false", "true", "Collapse" ] && fibonacci["height"] > 200
end
click '[data-slot="tool-ui-code-block-toggle"]', nth: 1
search = state.call("search_tool.rb")
expect("Collapse closes the block that opened whole to 200 px") do
  search.values_at("collapsed", "expanded", "label") == [ "true", "false", "Show all 12 lines" ] && search["height"] <= 200
end
expect("each toggle is dispatched with the block's new state") { js("window.codeBlockToggles") == [ true, false ] }
