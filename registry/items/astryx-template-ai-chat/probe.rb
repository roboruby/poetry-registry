# frozen_string_literal: true

# The block at rest shows the transcript beside the artifact panel, at its
# newest message with the pill hidden once the layout has measured the
# composer's dock, its rows a balanced list in the spacious layout. The
# panel's close button hides the panel and its handle and moves focus to
# the card in the transcript, which shows them again. The handle's arrows
# size the panel. The Ask and Edit rows switch the composer's hint and the
# menu's word. Copy copies the document's markdown and toasts "Copied".
# When the block is 767px wide or less, the panel and its handle are gone
# and the card opens the document in a full-screen dialog, its title
# focused, whose close button returns focus to the card.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-ai-chat']"
panel = "#ai-chat-artifact-panel"
handle = "#ai-chat-artifact-handle"
card = "#{block} [data-community--astryx-template-ai-chat-target='card']"
field = "#ai-chat-composer-input"
dialog = "#ai-chat-artifact-dialog [data-slot='dialog-content']"
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
viewport = "#{block} [data-slot='message-scroller-viewport']"
to_end = -> { js("(() => { const view = document.querySelector(#{viewport.to_json}); return view.scrollHeight - view.scrollTop - view.clientHeight; })()").to_f }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
layout = "#{block} [data-slot='astryx-component-chat-layout']"
pill = "#{layout} [data-slot='astryx-component-chat-layout-scroll-button']"
# The dock's height as the layout wrote it, and as measured.
dock = lambda do
  js(<<~JS)
    (() => {
      const layout = document.querySelector(#{layout.to_json});
      const dock = layout.querySelector("[data-slot='astryx-component-chat-layout-dock']");
      return [layout.style.getPropertyValue("--astryx-component-chat-layout-dock"), `${Math.round(dock.getBoundingClientRect().height)}px`];
    })()
  JS
end
# The rows' gap, sides and top padding.
rows = lambda do
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{"#{layout} [data-slot='message-scroller-content']".to_json}));
      return [style.rowGap, style.paddingInlineStart, style.paddingTop];
    })()
  JS
end

# --- the panel -------------------------------------------------------------

expect("at rest the panel and its handle show beside the transcript") do
  soon.call { visible?(panel) && visible?(handle) && attr(block, "data-artifact") == "open" }
end
expect("the panel opens 640px wide") { (width.(panel) - 640).abs < 1 }
expect("the layout measures its dock, taller than the 144px it assumes before") do
  soon.call { dock.call.then { |written, measured| written == measured && measured.to_i > 144 } }
end
expect("the transcript opens at its end, within 2px, with the pill hidden") do
  soon.call { to_end.call <= 2 && attr(pill, "data-active") == "false" && !attr(pill, "inert").nil? }
end
expect("its rows are the original's balanced list in the spacious layout: 16px apart, 32px at the sides") do
  rows.call == %w[16px 32px 16px]
end

click("#{panel} button[aria-label='Close document']")
expect("Close document hides the panel and its handle") do
  soon.call { !visible?(panel) && !visible?(handle) && attr(block, "data-artifact") == "closed" }
end
expect("focus moves to the card that opens the document") { active.include?("Open JWT Token Refresh") }

click(card)
expect("the card shows the panel and its handle again") { soon.call { visible?(panel) && visible?(handle) } }
expect("the dialog stays shut on a wide block") { attr(dialog, "open").nil? }

# --- the handle ------------------------------------------------------------

before = width.(panel)
focus(handle)
press("ArrowLeft")
expect("ArrowLeft on the handle widens the panel by 10px") { soon.call { (width.(panel) - (before + 10)).abs < 1 } }
press("ArrowRight")
press("ArrowRight")
expect("ArrowRight narrows it by 10px a press") { soon.call { (width.(panel) - (before - 10)).abs < 1 } }
expect("the separator says its size") { attr(handle, "aria-valuenow").to_f.round == (before - 10).round }

# --- the composer's mode ---------------------------------------------------

expect("the composer asks at rest") { attr(field, "placeholder") == "Ask anything..." }
click(text: "Ask")
expect("the mode menu opens") { soon.call { visible?(text: "Edit") } }
click("[data-astryx-template-ai-chat-mode='edit']")
expect("Edit switches the hint to Describe your edit...") { soon.call { attr(field, "placeholder") == "Describe your edit..." } }
expect("and the menu's word to Edit") { text("#{block} [data-community--astryx-template-ai-chat-target='modeLabel']") == "Edit" }
click(text: "Edit")
soon.call { visible?("[data-astryx-template-ai-chat-mode='ask']") }
click("[data-astryx-template-ai-chat-mode='ask']")
expect("Ask switches them back") { soon.call { attr(field, "placeholder") == "Ask anything..." && attr(block, "data-mode") == "ask" } }

# --- copy and the demo toasts ----------------------------------------------

js("(() => { window.__copied = null; navigator.clipboard.writeText = async (text) => { window.__copied = text; }; return true; })()")
click("#{panel} button[aria-label='Copy']")
expect("Copy toasts Copied") { soon.call { toasts.call.include?("Copied") } }
expect("and copies the document's markdown") { js("window.__copied").to_s.start_with?("## Overview") }
click("#{panel} button[aria-label='Copy']")
expect("a second Copy replaces the first toast") { soon.call { toasts.call.count("Copied") == 1 } }

click("#{block} button[aria-label='Share']")
expect("Share shows its demo toast") { soon.call { toasts.call.include?("Demo: sharing would start here") } }

focus(field)
type("Ship it")
press("Enter")
expect("a send with no address shows the demo toast in place of posting") do
  soon.call { toasts.call.include?("Demo: your message would send here") }
end
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-ai-chat") }

# --- a narrow block --------------------------------------------------------

js("document.querySelector(#{block.to_json}).parentElement.style.width = '390px'")
expect("at 390px the panel and its handle are gone") { soon.call { !visible?(panel) && !visible?(handle) } }
click(card)
expect("the card opens the document full screen") { soon.call { !attr(dialog, "open").nil? && visible?(dialog) } }
expect("with its title focused") { soon.call { active.include?("dialog-title") } }
expect("the dialog's menu is named Document actions") { count("#{dialog} button[aria-label='Document actions']") == 1 }
click("#{dialog} button[aria-label='Document actions']")
expect("it opens on the version section, Copy and Share") do
  soon.call { visible?("[data-astryx-template-ai-chat-copy]") && visible?(text: "v2 (current)") }
end
expect("its panel opens inside the dialog, over it, where a pointer reaches it") do
  js(<<~JS)
    (() => {
      const row = document.querySelector("[data-astryx-template-ai-chat-copy]");
      const box = row.getBoundingClientRect();
      const hit = document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2);
      return Boolean(row.closest("dialog")) && Boolean(hit) && row.contains(hit);
    })()
  JS
end
js("window.__copied = null")
click("[data-astryx-template-ai-chat-copy]")
expect("its Copy copies the document too") { soon.call { js("window.__copied").to_s.start_with?("## Overview") } }
expect("and the dialog stays open") { !attr(dialog, "open").nil? }
click("#{dialog} [data-slot='dialog-close']")
expect("its close button shuts it") { soon.call { attr(dialog, "open").nil? } }
expect("and focus returns to the card") { soon.call { active.include?("Open JWT Token Refresh") } }
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")

# --- Copy code: its name, its tooltip and its copied state ------------------
# The code block restyle's controller names every Copy button "Copy code"
# and opens its tooltip on hover and on keyboard focus; a click shows
# "Copied" for two seconds.
copy_code_button = "[data-controller~='community--astryx-component-code-block'].contents [data-slot='code-block-copy-button']"
copy_code_block = "[data-controller~='community--astryx-component-code-block'].contents [data-slot='code-block']"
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
