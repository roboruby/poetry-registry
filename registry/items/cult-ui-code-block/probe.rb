# frozen_string_literal: true

# The install block: a click on pnpm shows its code with the line under
# it, the arrow keys move along the tabs, and Copy writes the shown
# block's code and reads Copied for two seconds before it reads Copy
# again. The single block has no tab bar.
install = "#demo section:nth-of-type(1) .cult-ui-code-block"
shown = "#{install} [data-slot=\"tabs-content\"]:not([hidden])"
code = "#{shown} [data-slot=\"code-block-code\"]"
tab = ->(label) { %(Array.from(document.querySelectorAll('#{install} [data-slot="tabs-trigger"]')).find((tab) => tab.textContent.trim() === #{label.to_json})) }
line = lambda do |label|
  js(<<~JS)
    (() => {
      const tab = #{tab.call(label)};
      const after = getComputedStyle(tab, "::after");
      return { selected: tab.getAttribute("aria-selected"), opacity: after.opacity, width: Math.round(parseFloat(after.width)),
        left: Math.round(parseFloat(after.left)), tab: Math.round(tab.getBoundingClientRect().width) };
    })()
  JS
end

expect("the install block opens on npm, its line under it") { line.call("npm").values_at("selected", "opacity") == [ "true", "1" ] }
click text: "pnpm"
pnpm = line.call("pnpm")
note("pnpm after the click", pnpm)
expect("a click on pnpm shows its code") { text(code) == "pnpm add @acme/ui" }
expect("and draws the line under pnpm, its left and width the tab's") do
  pnpm["selected"] == "true" && pnpm["opacity"] == "1" && pnpm["left"].zero? && pnpm["width"] == pnpm["tab"]
end
expect("npm's line is gone") { line.call("npm")["opacity"] == "0" }

focus "#{install} [data-slot=\"tabs-trigger\"][aria-selected=\"true\"]"
press "ArrowRight"
expect("ArrowRight moves to yarn and shows its code") { line.call("yarn")["selected"] == "true" && text(code) == "yarn add @acme/ui" }
expect("and yarn has the focus") { active.include?("yarn") }
press "ArrowLeft"
expect("ArrowLeft goes back to pnpm") { line.call("pnpm")["selected"] == "true" && text(code) == "pnpm add @acme/ui" }

js(<<~JS)
  (() => {
    window.cultUiCodeBlockCopied = [];
    navigator.clipboard.writeText = (text) => { window.cultUiCodeBlockCopied.push(text); return Promise.resolve(); };
    return true;
  })()
JS
copy = "#{shown} [data-slot=\"cult-ui-code-block-copy\"]"
expect("the Copy button reads Copy") { text(copy) == "Copy" }
click copy
expect("Copy writes the shown block's code") { js("window.cultUiCodeBlockCopied") == [ "pnpm add @acme/ui" ] }
expect("and reads Copied") { text(copy) == "Copied" && attr(install, "data-copied") == "" }
wait 1.6
expect("still Copied past a second and a half") { text(copy) == "Copied" }
wait 0.6
expect("and Copy again after two seconds") { text(copy) == "Copy" && attr(install, "data-copied").nil? }

single = "#demo section:nth-of-type(2) .cult-ui-code-block"
expect("the single block has no tab bar") { js(%(document.querySelectorAll('#{single} [role="tablist"]').length)).zero? }
click "#{single} [data-slot=\"cult-ui-code-block-copy\"]"
expect("its Copy writes its code") { js("window.cultUiCodeBlockCopied.at(-1)").start_with?("import { CodeBlock }") }
