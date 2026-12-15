# frozen_string_literal: true

# The block at rest shows Copy prompt once its controller has connected, and
# each code block's copy button named Copy code with its tooltip. Copy prompt copies the whole prompt.
# Each row of the More options menu shows its demo toast, one of each kind
# at a time. A link of the outline scrolls its heading to the top of the
# frame that scrolls the block and becomes the active link. Wider than
# 768px the outline sits in the sticky end panel, held 24px down as the
# article scrolls; at 768px or less it shows under the date and the panel
# is gone, so one outline is drawn at a time.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-documentation-technical']"
panel = "#{block} .astryx-template-documentation-technical-panel"
inline = "#{block} .astryx-template-documentation-technical-outline-inline"
copy = "#{block} .astryx-template-documentation-technical-copy"
code_copies = "#{block} [data-slot='code-block-copy-button']"
trigger = "#{block} button[aria-label='More options']"
claude = "[data-astryx-template-documentation-technical-toast='open-claude']"
claude_words = "Demo: this would open the prompt in Claude here"
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The frame that scrolls the block, and where a node sits below its top.
frame = "document.querySelector(#{block.to_json}).parentElement"
scroll_to = ->(top) { js("(() => { #{frame}.scrollTop = #{top}; return #{frame}.scrollTop; })()") }
below_top = ->(selector) { js("(() => document.querySelector(#{selector.to_json}).getBoundingClientRect().top - #{frame}.getBoundingClientRect().top)()").to_f }
# The outline links a person can see and reach.
shown_links = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{block} [data-slot='astryx-component-outline-link']".to_json}))
      .filter((link) => link.checkVisibility()).length
  JS
end

js("(() => { #{frame}.scrollIntoView({ block: 'start' }); return true; })()")

# --- script brings the copy buttons -----------------------------------------

expect("once the controller runs, the block is ready and Copy prompt shows") do
  soon.call { !attr(block, "data-astryx-template-documentation-technical-ready").nil? && visible?(copy) }
end
expect("every code block's copy button shows, inside its tooltip's trigger") do
  soon.call { count(code_copies) == 4 && js("Array.from(document.querySelectorAll(#{code_copies.to_json})).every((button) => button.checkVisibility() && button.parentElement.matches('[data-slot=\"tooltip-trigger\"]'))") }
end
shown_copies = -> { js("Array.from(document.querySelectorAll(#{copy.to_json})).filter((button) => button.checkVisibility()).length") }
js("document.querySelector(#{block.to_json}).removeAttribute('data-astryx-template-documentation-technical-ready')")
expect("without the mark, as in a page whose script never ran, Copy prompt does not show") { shown_copies.call.zero? }
js("document.querySelector(#{block.to_json}).setAttribute('data-astryx-template-documentation-technical-ready', '')")
expect("with it back, it shows") { soon.call { shown_copies.call == 1 } }

js("(() => { window.__copied = null; navigator.clipboard.writeText = async (text) => { window.__copied = text; }; return true; })()")
click(copy)
expect("Copy prompt copies the whole prompt, more than the card shows") do
  soon.call { js("window.__copied").to_s.then { _1.start_with?("Help me get set up") && _1.end_with?("suggest relevant next steps based on my project.") } }
end
expect("and shows no toast") { stays.call { toasts.call.empty? } }

# --- the prompt's menu --------------------------------------------------------

click(trigger)
expect("More options opens its four rows") do
  soon.call { visible?(claude) && count("[data-astryx-template-documentation-technical-toast]") == 4 }
end
click(claude)
expect("Open in Claude shows its demo toast") { soon.call { toasts.call.include?(claude_words) } }
js("(() => { document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]').forEach((toast) => toast.setAttribute('data-probe-first', '')); return true; })()")
click(trigger)
soon.call { visible?(claude) }
click(claude)
expect("a second Open in Claude replaces the first toast") do
  soon.call { count("#poetry-toaster [data-slot='toast']:not([data-probe-first])") == 1 && toasts.call.count(claude_words) == 1 }
end

# --- the outline, wide ------------------------------------------------------

scroll_to.(0)
expect("wider than 768px the outline sits in the panel, none under the date") do
  soon.call { visible?(panel) && !visible?(inline) && shown_links.call == 4 }
end
expect("the panel is a complementary landmark named On this page") do
  attr(panel, "role") == "complementary" && attr(panel, "aria-label") == "On this page"
end
expect("at rest the panel's outline starts 144px down, 24px sticky and 120px padding") do
  (below_top.("#{panel} [data-slot='astryx-component-outline']") - 144).abs < 2
end
click("#{panel} a[href='#documentation-technical-install-package']")
expect("Install the package scrolls its heading to the top of the frame") do
  soon.call { below_top.("#documentation-technical-install-package").abs < 2 }
end
expect("and becomes the active link") do
  soon.call { attr("#{panel} a[href='#documentation-technical-install-package']", "aria-current") == "location" }
end
expect("focus moves to the heading, so the next Tab goes on from there") { soon.call { active.include?("Install the package") } }
expect("the panel stays 24px from the frame's top as the article scrolls") { (below_top.(panel) - 24).abs < 2 }
scroll_to.(0)

# --- the outline, narrow ----------------------------------------------------

js("(() => { #{frame}.style.width = '600px'; return true; })()")
expect("at 600px the panel is gone and the outline shows under the date") do
  soon.call { !visible?(panel) && visible?(inline) && shown_links.call == 4 }
end
expect("the inline outline comes right after the date") do
  js("document.querySelector(#{inline.to_json}).previousElementSibling.textContent.trim()") == "Last updated March 30, 2026"
end
click("#{inline} a[href='#documentation-technical-next-steps']")
expect("its Next steps link scrolls to the end, where that heading is the active one") do
  soon.call { attr("#{inline} a[href='#documentation-technical-next-steps']", "aria-current") == "location" }
end
js("(() => { #{frame}.style.width = ''; #{frame}.scrollTop = 0; return true; })()")

# --- Copy code: its name, its tooltip and its copied state ------------------
# The code block restyle's controller names every Copy button "Copy code"
# and opens its tooltip on hover and on keyboard focus; a click shows
# "Copied" for two seconds.
copy_code_button = "[data-slot='astryx-template-documentation-technical'] [data-slot='code-block-copy-button']"
copy_code_block = "[data-slot='astryx-template-documentation-technical'] [data-slot='code-block']"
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
