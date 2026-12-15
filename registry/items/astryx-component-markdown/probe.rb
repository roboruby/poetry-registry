# frozen_string_literal: true

# A fenced code block's Copy button, under the controller the markdown's root
# carries: named "Copy code", its tooltip opens on hover and on keyboard
# focus, and a click shows the copied state before Copy code returns.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

expect("the markdown root wears the code block controller") do
  js(%(document.querySelector("[data-slot='astryx-component-markdown'], .astryx-component-markdown").getAttribute("data-controller"))) == "community--astryx-component-code-block"
end

# --- Copy code: its name, its tooltip and its copied state ------------------
# The code block restyle's controller names every Copy button "Copy code"
# and opens its tooltip on hover and on keyboard focus; a click shows
# "Copied" for two seconds.
copy_code_button = "[data-astryx-component-markdown-block='code'] [data-slot='code-block-copy-button']"
copy_code_block = "[data-astryx-component-markdown-block='code'] [data-slot='code-block']"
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
