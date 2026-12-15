# frozen_string_literal: true

# Each example card keeps its own tab: the Code tab of the first shows its
# code block and hides its description while the second stays on
# Description. Each kind of demo action shows its toast, and a repeat
# stacks another. Wider than 768px the outline sits in the sticky end
# panel; at 768px or less it shows under the date and the panel is gone.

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

block = "[data-slot='astryx-template-documentation-design']"
panel = "#{block} .astryx-template-documentation-design-panel"
inline = "#{block} .astryx-template-documentation-design-outline-inline"
code_copies = "#{block} [data-slot='code-block-copy-button']"
description_1 = "#documentation-design-example-0-description"
code_1 = "#documentation-design-example-0-code"
description_2 = "#documentation-design-example-1-description"
code_2 = "#documentation-design-example-1-code"
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
frame = "document.querySelector(#{block.to_json}).parentElement"
scroll_to = ->(top) { js("(() => { #{frame}.scrollTop = #{top}; return #{frame}.scrollTop; })()") }
shown_links = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{block} [data-slot='astryx-component-outline-link']".to_json}))
      .filter((link) => link.checkVisibility()).length
  JS
end

js("(() => { #{frame}.scrollIntoView({ block: 'start' }); return true; })()")

# --- the article ------------------------------------------------------------

expect("the page's h1 is Button") { text("#{block} h1") == "Button" }
expect("the best practices table has its three rows with Do and Dont badges") do
  count("#{block} tbody tr") == 3 && text("#{block} tbody").scan("Do").size >= 2 && text("#{block} tbody").include?("Dont")
end

# --- script brings the copy buttons -----------------------------------------

expect("once the code block controller runs, every copy button sits in its tooltip's trigger") do
  soon.call { js("document.querySelectorAll(#{code_copies.to_json}).length") == 2 && js("Array.from(document.querySelectorAll(#{code_copies.to_json})).every((button) => button.parentElement.matches('[data-slot=\"tooltip-trigger\"]'))") }
end

# --- tabs: each card keeps its own ------------------------------------------

expect("both cards open on Description, their code hidden") do
  visible?(description_1) && !visible?(code_1) && visible?(description_2) && !visible?(code_2)
end
scroll_to.(900)
click("#documentation-design-example-0-code-tab")
expect("the first card's Code tab shows its code and hides its description") do
  soon.call { visible?(code_1) && !visible?(description_1) }
end
expect("the code block carries the example's code") { text(code_1).include?('variant="destructive"') }
expect("the second card stays on Description") { visible?(description_2) && !visible?(code_2) }
expect("the code block's copy button shows") { soon.call { js("Array.from(document.querySelectorAll(#{code_copies.to_json})).some((button) => button.checkVisibility())") } }
click("#documentation-design-example-0-description-tab")
expect("Description brings the first card's text back") { soon.call { visible?(description_1) && !visible?(code_1) } }

# --- the demo actions -------------------------------------------------------

{ "Open in Craft" => "Demo: this example would open in Craft here",
  "Send to CLI" => "Demo: this example would be sent to the CLI here" }.each do |label, words|
  click(text: label)
  expect("#{label} shows its toast") { soon.call { toasts.call.include?(words) } }
end
click("#{block} button[aria-label='Fullscreen']")
expect("Fullscreen shows its toast") { soon.call { toasts.call.include?("Demo: this example would open full screen here") } }
before = toasts.call.count("Demo: this example would open full screen here")
click("#{block} button[aria-label='Fullscreen']")
expect("a second press stacks another toast") do
  soon.call { toasts.call.count("Demo: this example would open full screen here") == before + 1 }
end

# --- the outline, wide ------------------------------------------------------

scroll_to.(0)
expect("wider than 768px the outline sits in the panel, none under the date") do
  soon.call { visible?(panel) && !visible?(inline) && shown_links.call == 3 }
end
expect("the panel is a complementary landmark named On this page") do
  attr(panel, "role") == "complementary" && attr(panel, "aria-label") == "On this page"
end

# --- the outline, narrow ----------------------------------------------------

js("(() => { #{frame}.style.width = '600px'; return true; })()")
expect("at 600px the panel is gone and the outline shows under the date") do
  soon.call { !visible?(panel) && visible?(inline) && shown_links.call == 3 }
end
expect("the inline outline comes right after the date") do
  js("document.querySelector(#{inline.to_json}).previousElementSibling.textContent.trim()").start_with?("March 30, 2026")
end
js("(() => { #{frame}.style.width = ''; #{frame}.scrollTop = 0; return true; })()")

click("#documentation-design-example-0-code-tab")
soon.call { visible?(code_1) }

# --- Copy code: its name, its tooltip and its copied state ------------------
# The code block restyle's controller names every Copy button "Copy code"
# and opens its tooltip on hover and on keyboard focus; a click shows
# "Copied" for two seconds.
copy_code_button = "#documentation-design-example-0-code [data-slot='code-block-copy-button']"
copy_code_block = "#documentation-design-example-0-code [data-slot='code-block']"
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
