# frozen_string_literal: true

# The catalog at rest is a grey banner (the h1 "Web overview") over four
# category sections, each an h2 over cards. A card is one button named
# "Open <name>": a click, or Enter on it after Tab, shows its demo toast, and
# a repeat on the same card replaces its toast. The banner's padding follows
# the block's own width: 40px wider than 640px, 24px at 640px or less.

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

block = "[data-slot='astryx-template-documentation']"
banner = "#{block} .astryx-template-documentation-banner"
card = ->(name) { "#{block} button[aria-label='Open #{name}']" }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
frame_width = ->(width) { js("void (document.querySelector(#{block.to_json}).parentElement.style.width = #{width.to_json})") }
padding = -> { js("getComputedStyle(document.querySelector(#{banner.to_json})).paddingLeft") }
spacer_shown = -> { js("getComputedStyle(document.querySelector('.astryx-template-documentation-spacer')).display !== 'none'") }

# The page's "Get started" is a link to "#": hold its navigation back.
js(%(document.addEventListener("click", (event) => { if (event.target.closest("a[href='#']")) event.preventDefault() }, true)))

# --- at rest ---------------------------------------------------------------

expect("the h1 is Web overview") { text("#{block} h1") == "Web overview" }
expect("Get started is a link to #") { attr("#{block} a[href='#']", "href") == "#" && text("#{block} a[href='#']") == "Get started" }
expect("the four categories are h2s in order") do
  js("Array.from(document.querySelectorAll(#{"#{block} h2".to_json})).map((h) => h.innerText.trim()).join(',')") == "Core,Layout,Navigation,Form"
end
expect("there is one card button for each of the 31 items") { js("document.querySelectorAll(#{"#{block} button[aria-label^='Open ']".to_json}).length") == 31 }
expect("each card holds an empty preview, the name and a description") do
  js(%((() => { const c = document.querySelector(#{card.("Avatar").to_json}).closest("[data-slot='astryx-component-clickable-card']") || document.querySelector(#{card.("Avatar").to_json}).parentElement;
    return c.innerText.includes("Avatar") && c.innerText.includes("Avatars represent a person") })()))
end
expect("a description is clamped to three lines") do
  js(%((() => { const t = Array.from(document.querySelectorAll(#{"#{block} [data-max-lines]".to_json})).find((e) => e.textContent.startsWith("AppShell provides"));
    return t.dataset.maxLines === "3" && getComputedStyle(t).overflow === "hidden" })()))
end
expect("the page's toaster shows nothing yet") { toasts.call.empty? }

# --- the banner follows the block's own width ----------------------------------

expect("in a wide block the banner's padding is 40px") { padding.call == "40px" }
expect("in a wide block the empty column shows") { spacer_shown.call }
frame_width.("600px")
expect("in a block of 600px the banner's padding is 24px") { soon.call { padding.call == "24px" } }
expect("in a block of 600px the empty column is dropped") { !spacer_shown.call }
frame_width.("")
expect("wide again the padding returns to 40px") { soon.call { padding.call == "40px" } }

# --- the toasts ------------------------------------------------------------

into_view.(card.("Avatar"))
click(card.("Avatar"))
expect("a card's click shows its toast") { soon.call { toasts.call.include?("Demo: the Avatar docs would open here") } }
into_view.(card.("Switch"))
click(card.("Switch"))
expect("another card shows its own toast") { soon.call { toasts.call.include?("Demo: the Switch docs would open here") } }
expect("the first toast is still there") { toasts.call.include?("Demo: the Avatar docs would open here") }
click(card.("Switch"))
expect("a second click on a card replaces its toast") do
  soon.call { toasts.call.count("Demo: the Switch docs would open here") == 1 } && stays.call { toasts.call.count("Demo: the Switch docs would open here") == 1 }
end

# --- the keyboard ----------------------------------------------------------

into_view.(card.("Badge"))
focus(card.("Badge"))
press("Tab")
expect("Tab reaches the next card") { active == card.("Banner") || js("document.activeElement.getAttribute('aria-label')") == "Open Banner" }
press("Enter")
expect("Enter on a card shows its toast") { soon.call { toasts.call.include?("Demo: the Banner docs would open here") } }
