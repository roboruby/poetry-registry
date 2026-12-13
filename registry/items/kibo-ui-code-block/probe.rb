# frozen_string_literal: true

# The two-file block: picking tsx in the Select shows MyComponent.tsx and
# its code, the Select reads tsx, the root's value follows and the change
# event carries { value: "tsx" }. Copy writes the shown file's code and
# shows a check for two seconds, then the copy icon again. The Select opens
# by keyboard and Escape closes it on its trigger. A write to the value
# from outside shows that file and moves the Select with no event. The
# highlighted and diff blocks tint the marked lines and copy their code
# without the notation.
block = '#kibo-ui-code-block-files [data-slot="kibo-ui-code-block"]'
trigger = "#{block} [data-slot=\"select-trigger\"]"
copy = "#{block} [data-slot=\"kibo-ui-code-block-copy\"]"
open_list = '[data-slot="select-content"][data-open]'
value_attribute = "data-community--kibo-ui-code-block-value-value"

# Polls until the block holds or the seconds pass.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

# What a block shows: the visible file names, the visible code's first
# line, how many code blocks show, the Select's text, and the copy and
# check icons' display.
state = lambda do |root|
  js(<<~JS)
    (() => {
      const root = document.querySelector(#{root.to_json});
      const shown = (selector) => Array.from(root.querySelectorAll(selector)).filter((element) => element.checkVisibility());
      const code = shown('[data-slot="kibo-ui-code-block-item"]').map((item) => item.querySelector('[data-slot="code-block-code"]').textContent);
      const icons = root.querySelectorAll('[data-slot="kibo-ui-code-block-copy"] svg');
      return {
        names: shown('[data-slot="kibo-ui-code-block-filename"]').map((element) => element.textContent.trim()),
        first: code.map((text) => text.split("\\n")[0]),
        select: root.querySelector('[data-slot="select-value"]')?.textContent.trim(),
        icons: Array.from(icons).map((icon) => getComputedStyle(icon).display !== "none")
      };
    })()
  JS
end

js(<<~JS)
  (() => {
    window.kiboUiCodeBlockChanges = [];
    window.kiboUiCodeBlockCopies = [];
    window.kiboUiCodeBlockCopied = [];
    document.addEventListener("community--kibo-ui-code-block:change", (event) => window.kiboUiCodeBlockChanges.push(event.detail.value));
    document.addEventListener("community--kibo-ui-code-block:copy", (event) => window.kiboUiCodeBlockCopies.push(event.detail.value));
    navigator.clipboard.writeText = (text) => { window.kiboUiCodeBlockCopied.push(text); return Promise.resolve(); };
    return true;
  })()
JS

start = state.call(block)
note("on load", start)
expect("the block opens on MyComponent.jsx, its code and jsx in the Select") do
  start["names"] == [ "MyComponent.jsx" ] && start["first"] == [ "function MyComponent(props) {" ] && start["select"] == "jsx"
end
expect("the file's logo is drawn beside its name") { count("#{block} [data-slot=\"kibo-ui-code-block-filename\"] svg path") == 1 }

click trigger
expect("a click on the Select opens its list of the two languages") do
  soon.call { count("#{open_list} [data-slot=\"select-item\"]") == 2 }
end
click "#{open_list} [data-slot=\"select-item\"][data-value=\"tsx\"]"
picked = nil
expect("picking tsx shows MyComponent.tsx and its code, the Select reading tsx") do
  soon.call do
    picked = state.call(block)
    picked["names"] == [ "MyComponent.tsx" ] && picked["first"] == [ "function MyComponent(props: { name: string }) {" ] &&
      picked["select"] == "tsx"
  end
end
note("after picking tsx", picked)
expect("the root's value is tsx and the change event carried { value: \"tsx\" }") do
  attr(block, value_attribute) == "tsx" && js("window.kiboUiCodeBlockChanges") == [ "tsx" ]
end

tsx_code = js(%(document.querySelector('#{block} [data-slot="kibo-ui-code-block-item"][data-value="tsx"] [data-slot="code-block-code"]').textContent))
expect("Copy reads Copy and shows the copy icon at rest") { attr(copy, "aria-label") == "Copy" && state.call(block)["icons"] == [ true, false ] }
click copy
expect("Copy writes the shown file's code, eight lines of tsx") do
  soon.call { js("window.kiboUiCodeBlockCopied") == [ tsx_code ] } && tsx_code.lines.size == 8 && tsx_code.start_with?("function MyComponent(props: {")
end
expect("and the copy event names tsx") { js("window.kiboUiCodeBlockCopies") == [ "tsx" ] }
copied_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
expect("Copy shows the check") { soon.call(1) { state.call(block)["icons"] == [ false, true ] && attr(block, "data-copied") == "" } }
sleep [ 1.6 - (Process.clock_gettime(Process::CLOCK_MONOTONIC) - copied_at), 0 ].max
expect("still the check past a second and a half") { state.call(block)["icons"] == [ false, true ] }
expect("and the copy icon again after two seconds") do
  soon.call(1.5) { state.call(block)["icons"] == [ true, false ] && attr(block, "data-copied").nil? }
end

js(%(void document.querySelector(#{trigger.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
focus trigger
press "Enter"
expect("Enter on the focused Select opens the list on tsx") do
  soon.call { count("#{open_list} [data-slot=\"select-item\"]") == 2 && active.include?("tsx") }
end
press "ArrowUp"
press "Enter"
expect("ArrowUp and Enter pick jsx back: its file shows and the event carries jsx") do
  soon.call { state.call(block)["names"] == [ "MyComponent.jsx" ] && js("window.kiboUiCodeBlockChanges") == %w[tsx jsx] }
end
focus trigger
press "Enter"
soon.call { count("#{open_list} [data-slot=\"select-item\"]") == 2 }
press "Escape"
expect("Escape closes the list and returns focus to the Select") do
  soon.call { count(open_list).zero? && active.include?("select-trigger") }
end

js(%(document.querySelector(#{block.to_json}).setAttribute(#{value_attribute.to_json}, "tsx")))
expect("a write to the value from outside shows tsx and moves the Select, with no change event") do
  soon.call do
    now = state.call(block)
    now["names"] == [ "MyComponent.tsx" ] && now["select"] == "tsx"
  end && js("window.kiboUiCodeBlockChanges") == %w[tsx jsx]
end

headless = '#kibo-ui-code-block-headless [data-slot="kibo-ui-code-block"]'
expect("the block with no header has no header, no Select and no Copy, and shows the first file") do
  count("#{headless} [data-slot=\"kibo-ui-code-block-header\"]").zero? && count("#{headless} [data-slot=\"select-trigger\"]").zero? &&
    state.call(headless)["first"] == [ "function MyComponent(props) {" ]
end

highlight = '#kibo-ui-code-block-highlight [data-slot="kibo-ui-code-block"]'
lit = js(%(Array.from(document.querySelectorAll('#{highlight} [data-slot="kibo-ui-code-block-item"]:not([hidden]) [data-slot="code-block-line"]')).flatMap((line, index) => line.dataset.variant === "highlighted" ? [index + 1] : [])))
expect("the highlighted lines are the marked 1 and 4") { lit == [ 1, 4 ] }
expect("and their code reads without the notation") do
  !js(%(document.querySelector('#{highlight} [data-slot="code-block-code"]').textContent)).include?("[!code")
end

diff = '#kibo-ui-code-block-diff [data-slot="kibo-ui-code-block"]'
variants = js(%(Array.from(document.querySelectorAll('#{diff} [data-slot="kibo-ui-code-block-item"]:not([hidden]) [data-slot="code-block-line"]')).map((line) => line.dataset.variant)))
expect("the diff marks line 4 removed and lines 5 and 6 added") do
  variants.each_index.select { variants[_1] == "removed" } == [ 3 ] && variants.each_index.select { variants[_1] == "added" } == [ 4, 5 ]
end
bar = js(%(getComputedStyle(document.querySelector('#{diff} [data-variant="added"]'), "::after").width))
expect("an added line draws a 2px bar at its left") { bar == "2px" }
click "#{diff} [data-slot=\"kibo-ui-code-block-copy\"]"
expect("the diff's Copy writes its code with no notation and no marks") do
  soon.call do
    last = js("window.kiboUiCodeBlockCopied.at(-1)")
    last.start_with?("function calculateTotal(items) {") && !last.include?("[!code") && last.include?("    total += itemTotal;\n")
  end
end
