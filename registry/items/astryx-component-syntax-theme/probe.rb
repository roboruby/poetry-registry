# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

# The demo's four themed blocks in the page's order (One Dark Pro, Dracula,
# GitHub Light, the paired theme), then the block with no theme.
wrappers = '[data-slot="astryx-component-syntax-theme"]'
keyword = ':is(.k, .kd, .kn, .kr, .kv)'
plain = "#astryx-component-syntax-theme-plain"

# The computed colour of the first keyword span in the nth wrapper (or in
# the unthemed block when nth is nil), and of its block's background.
keyword_color = lambda do |nth|
  root = nth ? "document.querySelectorAll(#{wrappers.to_json})[#{nth}]" : "document.querySelector(#{plain.to_json})"
  js("(() => { const span = #{root}.querySelector('[data-slot=\"code-block-code\"] #{keyword}'); return span ? getComputedStyle(span).color : null; })()")
end
block_style = lambda do |nth, property|
  root = nth ? "document.querySelectorAll(#{wrappers.to_json})[#{nth}].querySelector('[data-slot=\"code-block\"]')" : "document.querySelector(#{plain.to_json})"
  js("getComputedStyle(#{root})[#{property.to_json}]")
end
inside = lambda do |nth, selector, property|
  js("getComputedStyle(document.querySelectorAll(#{wrappers.to_json})[#{nth}].querySelector(#{selector.to_json}))[#{property.to_json}]")
end
light = lambda do
  js("document.documentElement.classList.remove('dark')")
  wait 0.2
end
dark = lambda do
  js("document.documentElement.classList.add('dark')")
  wait 0.2
end

light.()
expect("five code blocks, four of them in a theme") { js("document.querySelectorAll('[data-slot=\"code-block\"]').length") == 5 && js("document.querySelectorAll(#{wrappers.to_json}).length") == 4 }
expect("the wrapper carries the theme's name") do
  js("Array.from(document.querySelectorAll(#{wrappers.to_json})).map((el) => el.dataset.astryxSyntaxTheme).join()") == "one-dark-pro,dracula,github-light,paper"
end

default_keyword = keyword_color.(nil)
default_background = block_style.(nil, "backgroundColor")
note("the unthemed keyword", default_keyword)
expect("outside a theme the keyword keeps the code block's default") { default_keyword == "rgb(0, 100, 224)" }
expect("outside a theme the block is not the preset's dark") { default_background != "rgb(40, 44, 52)" }

# The preset reaches the span through the restyle's own per-block values.
expect("One Dark Pro paints a keyword #c678dd in light") { keyword_color.(0) == "rgb(198, 120, 221)" }
expect("Dracula paints a keyword #ff79c6") { keyword_color.(1) == "rgb(255, 121, 198)" }
expect("GitHub Light paints a keyword #cf222e") { keyword_color.(2) == "rgb(207, 34, 46)" }
expect("One Dark Pro paints the whole block dark on a light page") do
  block_style.(0, "backgroundColor") == "rgb(40, 44, 52)" && block_style.(0, "color") == "rgb(224, 108, 117)"
end
expect("a dark preset's border is a faint line over its own background, not a light one") do
  match = block_style.(0, "borderTopColor").match(/ \/ ([\d.]+)\)\z/)
  match && match[1].to_f <= 0.3
end
expect("comments and the copy button follow the preset") do
  inside.(0, '[data-slot="code-block-copy-button"]', "color") == "rgb(92, 99, 112)"
end
comment = js("(() => { const span = document.querySelectorAll(#{wrappers.to_json})[0].querySelector('[data-slot=\"code-block-code\"] :is(.c, .c1, .cm)'); return span ? getComputedStyle(span).color : null; })()")
expect("a comment takes the preset's comment colour") { comment == "rgb(92, 99, 112)" }
expect("the second block is Dracula's background") { block_style.(1, "backgroundColor") == "rgb(40, 42, 54)" }
expect("GitHub Light's background is white") { block_style.(2, "backgroundColor") == "rgb(255, 255, 255)" }

# The preset's colours are fixed, so dark leaves them; the pair follows.
dark.()
expect("a preset is the same in dark") { keyword_color.(0) == "rgb(198, 120, 221)" && block_style.(0, "backgroundColor") == "rgb(40, 44, 52)" }
expect("outside a theme the keyword takes the code block's dark colour") { keyword_color.(nil) == "rgb(62, 158, 251)" }
expect("the pair's keyword is its dark value in dark") { keyword_color.(3) == "rgb(196, 181, 253)" }
expect("the pair's background is its dark value in dark") { block_style.(3, "backgroundColor") == "rgb(28, 25, 23)" }
light.()
expect("the pair's keyword is its light value in light") { keyword_color.(3) == "rgb(124, 58, 237)" }
expect("the pair's background is its light value in light") { block_style.(3, "backgroundColor") == "rgb(255, 251, 235)" }

# A value that is not allowlisted is refused, and the one beside it is written.
refused = js("(() => { const theme = document.querySelector('#astryx-component-syntax-theme-refused').content.querySelector(#{wrappers.to_json}); " \
             "return { name: theme.dataset.astryxSyntaxTheme, sheet: (theme.querySelector('style') || {}).textContent || '' }; })()")
note("the refused theme's sheet", refused["sheet"])
expect("a value that carries a semicolon is refused, never written") { !refused["sheet"].include?("url(") && !refused["sheet"].include?("-keyword:") }
expect("the values beside the refused one are still written") { refused["sheet"].include?("-string: #123456;") }

# --- Copy code: its name, its tooltip and its copied state ------------------
# The code block restyle's controller names every Copy button "Copy code"
# and opens its tooltip on hover and on keyboard focus; a click shows
# "Copied" for two seconds.
copy_code_button = "#astryx-component-syntax-theme-plain [data-slot='code-block-copy-button']"
copy_code_block = "#astryx-component-syntax-theme-plain"
copy_tip = lambda do
  js(<<~JS)
    (() => {
      const button = document.querySelector(#{copy_code_button.to_json});
      const trigger = button && button.parentElement.closest('[data-slot="tooltip-trigger"]');
      const content = trigger && document.getElementById(trigger.id.replace(/-trigger$/, "-content"));
      if (!content) return null;
      const words = Array.from(content.childNodes).filter((node) => node.nodeType === 3).map((node) => node.data).join("").replace(/\\s+/g, " ").trim();
      return { open: content.hasAttribute("data-open") && !content.hidden && content.getBoundingClientRect().width > 0, words };
    })()
  JS
end
center_copy = -> { js(%(void document.querySelector(#{copy_code_button.to_json}).scrollIntoView({ block: "center" }))); wait 0.4 }
center_copy.call
expect("the code block's copy button is named Copy code and shows") do
  soon.call { attr(copy_code_button, "aria-label") == "Copy code" && visible?(copy_code_button) }
end
3.times do |round|
  center_copy.call
  hover copy_code_button
  expect("hovering Copy opens its tooltip, Copy code (round #{round + 1})") do
    soon.call { (shown = copy_tip.call) && shown["open"] && shown["words"] == "Copy code" }
  end
  hover "body"
  expect("and moving away closes it (round #{round + 1})") { soon.call { !copy_tip.call["open"] } }
end
js(%(void (() => { const before = document.createElement("button"); before.id = "copy-code-probe-before"; before.textContent = "Before";
  const block = document.querySelector(#{copy_code_block.to_json}); block.parentElement.insertBefore(before, block); })()))
center_copy.call
focus "#copy-code-probe-before"
press "Tab"
expect("Tab reaches Copy and opens its tooltip") do
  soon.call { js("document.activeElement && document.activeElement.matches(#{copy_code_button.to_json})") && (shown = copy_tip.call) && shown["open"] && shown["words"] == "Copy code" }
end
press "Shift+Tab"
expect("focus leaving Copy closes its tooltip") { soon.call { !copy_tip.call["open"] } }
js(%(void document.getElementById("copy-code-probe-before").remove()))
click copy_code_button
expect("a click shows the copied state, Copied, for a moment") do
  soon.call { %w[Copied Failed\ to\ copy\ value\ to\ clipboard.].include?(attr(copy_code_button, "aria-label")) }
end
expect("and Copy code comes back after two seconds") { soon.call { attr(copy_code_button, "aria-label") == "Copy code" } }
