# frozen_string_literal: true

# The showcase at rest: the h1, the bar's links, three products, the
# checkout with Economy and Card chosen, the conversation, and six
# inventory rows with three boxes checked and the low-stock banner. Add to
# cart reads Added to cart until the quantity changes. A shipping choice
# and a payment card are one choice each, and Pay now shows its notice.
# Sign in opens its dialog with focus inside, Cancel closes it, and a
# reopened form is empty. A suggested question fills the composer and
# Enter sends it into the conversation. The search and a category filter
# the rows, "No data" shows when none match, and the clear button brings
# them back. A row's box toggles (the original has no select-all box). A
# row menu's Edit toasts, a second press replacing the first, and Delete
# asks first and toasts. Search's tooltip opens on focus.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-theme-showcase']"
data = "data-astryx-template-theme-showcase"
id = ->(name) { "#theme-showcase-#{name}" }
bar = "#{block} nav[aria-label='Theme preview navigation']"
reach = lambda do |selector|
  js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  wait 0.3
end
shown = ->(selector) { js("(() => { const node = document.querySelector(#{selector.to_json}); return !!node && node.getClientRects().length > 0; })()") }
toasts = -> { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).filter((t) => !t.hasAttribute('data-closed')).map((t) => t.innerText.trim())") }
toasts_saying = ->(words) { toasts.().count { _1.include?(words) } }
tip_shown = lambda do |words|
  js(<<~JS)
    Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => {
      const box = tip.getBoundingClientRect();
      return box.width > 0 && box.height > 0 && getComputedStyle(tip).visibility !== "hidden" && tip.textContent.trim() === #{words.to_json};
    })
  JS
end
rows_shown = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} tr[#{data}-row]".to_json})).filter((row) => !row.hidden).map((row) => row.querySelector('b, strong, [data-weight=\"bold\"]')?.textContent.trim())")
end
menu_open = -> { js("!!document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open]')") }
checked = ->(name) { attr("#{id.(name)}", "aria-checked") }
add_button = "#{block} [#{data}-product] button[data-action*='addToCart']"
sign_in = "#{bar} button[data-action*='openSignIn']"
sign_in_dialog = "#{block} [#{data}-sign-in] dialog"
delete_dialog = "#{block} [#{data}-dialog] dialog"
dialog_open = ->(selector) { js("!!document.querySelector(#{selector.to_json})?.open") }
conversation = "#{block} [#{data}-conversation]"
composer = id.("composer-input")
search = id.("search")
row_menu = ->(key) { "#{block} tr[data-key='#{key}'] button[aria-label='Row actions']" }
phone = js("window.innerWidth").to_i < 768

# --- at rest ------------------------------------------------------------------

expect("one h1, the hero's two lines in the display-2 size") do
  js("document.querySelectorAll(#{"#{block} h1".to_json}).length") == 1 &&
    text("#{block} h1").gsub(/\s+/, " ") == "Little joys, everywhere you go" && attr("#{block} h1", "data-type") == "display-2"
end
expect("the bar is named, with Shop the current page and Sign in at its end") do
  attr("#{bar} a[aria-current='page']", "href") == "#" && text("#{bar} a[aria-current='page']") == "Shop" && text(sign_in) == "Sign in"
end
expect("the bar's links show on a wide page and hide on a phone") do
  shown.("#{bar} [data-slot='astryx-component-top-nav-center']") == !phone
end
expect("three products, each reading Add to cart") do
  js("Array.from(document.querySelectorAll(#{add_button.to_json})).map((b) => b.innerText.trim())") == [ "Add to cart" ] * 3
end
expect("six inventory rows, the boxes of rows b, d and f checked") do
  rows_shown.().size == 6 && %w[a b c d e f].map { checked.("select-#{_1}") } == %w[false true false true false true]
end
expect("the selection column has no select-all box, as in the original") do
  js("document.querySelectorAll(#{"#{block} thead [role='checkbox'], #{block} thead input[type='checkbox']".to_json}).length").zero?
end
expect("the banner counts two items running low") { js("document.querySelector(#{block.to_json}).textContent.includes('2 items are running low')") }
expect("the payment notice waits for Pay now") { !shown.("#{block} [#{data}-payment-preview]") }
at_end = -> { js("(() => { const log = document.querySelector(#{conversation.to_json}); return log.scrollHeight - log.clientHeight - log.scrollTop < 2; })()") }
expect("the conversation opens at its end") { soon.call { at_end.() } }

# --- Add to cart ---------------------------------------------------------------

reach.(add_button)
click add_button
expect("Add to cart reads Added to cart at once") { soon.call { js("document.querySelector(#{add_button.to_json}).innerText.trim()") == "Added to cart" } }
focus id.("quantity-1")
press "ArrowUp"
press "Enter"
expect("a new quantity reads Add to cart again") do
  soon.call { js("document.querySelector(#{add_button.to_json}).innerText.trim()") == "Add to cart" && value(id.("quantity-1")) == "2" }
end

# --- checkout -------------------------------------------------------------------

reach.("#{block} input[type='radio'][value='express']")
click(text: "Express Shipping")
expect("Express Shipping is the one shipping choice") do
  soon.call do
    js("Array.from(document.querySelectorAll(#{"#{block} input[name='checkout[shipping]']".to_json})).filter((r) => r.checked).map((r) => r.value)") == [ "express" ]
  end
end
click("#{block} input[name='checkout[payment]'][value='apple']")
expect("Apple Pay is the one payment card chosen") do
  soon.call do
    js("Array.from(document.querySelectorAll(#{"#{block} input[name='checkout[payment]']".to_json})).filter((r) => r.checked).map((r) => r.value)") == [ "apple" ]
  end
end
click(text: "Pay now")
expect("Pay now shows that nothing is paid") do
  soon.call { shown.("#{block} [#{data}-payment-preview]") && text("#{block} [#{data}-payment-preview]").include?("Payment preview only") }
end

# --- sign in --------------------------------------------------------------------

reach.(sign_in)
click sign_in
expect("Sign in opens its dialog, named Sign in, with focus inside") do
  soon.call do
    dialog_open.(sign_in_dialog) && js("document.querySelector(#{sign_in_dialog.to_json}).contains(document.activeElement)") &&
      text("#{sign_in_dialog} [data-slot='dialog-title']") == "Sign in"
  end
end
focus id.("sign-in-email")
type "customer@example.com"
expect("the email takes what is typed") { value(id.("sign-in-email")) == "customer@example.com" }
click("#{sign_in_dialog} button[data-action*='poetry--core--dialog#close']")
expect("Cancel closes it") { soon.call { !dialog_open.(sign_in_dialog) } }
click sign_in
expect("a reopened form is empty") { soon.call { dialog_open.(sign_in_dialog) && value(id.("sign-in-email")) == "" } }
click("#{sign_in_dialog} button[type='submit']")
expect("its Sign in closes it, as the original's does") { soon.call { !dialog_open.(sign_in_dialog) } }

# --- the chat -------------------------------------------------------------------

reach.(conversation)
click(text: "Reschedule delivery")
expect("a suggested question fills the composer") { soon.call { value(composer) == "Reschedule delivery" } }
focus composer
press "Enter"
expect("Enter sends it into the conversation as the reader's bubble, and the field empties") do
  soon.call do
    js("Array.from(document.querySelectorAll(#{"#{conversation} [#{data}-message-text]".to_json})).map((s) => s.textContent)") == [ "Reschedule delivery" ] &&
      value(composer) == ""
  end
end
expect("the conversation shows its end") do
  soon.call { js("(() => { const log = document.querySelector(#{conversation.to_json}); return log.scrollHeight - log.clientHeight - log.scrollTop < 2; })()") }
end
click("#{block} button[#{data}-toast='export-chat']")
click("#{block} button[#{data}-toast='export-chat']")
expect("Export conversation toasts once, a second press replacing the first") do
  soon.call { toasts_saying.("Demo: the conversation would export here") == 1 }
end

# --- the inventory --------------------------------------------------------------

reach.(search)
focus search
type "Wireless"
expect("the search keeps only Wireless Headphones") { soon.call { rows_shown.() == [ "Wireless Headphones" ] } }
8.times { press "Backspace" }
type "zzz"
expect("a search that matches nothing shows No data") do
  soon.call { rows_shown.().empty? && shown.("#{block} tr[#{data}-empty]") && text("#{block} tr[#{data}-empty]").include?("No data") }
end
3.times { press "Backspace" }
expect("an empty search brings every row back") { soon.call { rows_shown.().size == 6 && !shown.("#{block} tr[#{data}-empty]") } }

reach.(id.("filter-category"))
click id.("filter-category")
soon.call { shown.("#{id.("filter-category")}-listbox [role='option'][data-value='Audio']") }
click "#{id.("filter-category")}-listbox [role='option'][data-value='Audio']"
expect("the Audio category keeps only Wireless Headphones") { soon.call { rows_shown.() == [ "Wireless Headphones" ] } }
click "#{block} button[aria-label='Clear Categories']"
expect("clearing the category brings every row back") { soon.call { rows_shown.().size == 6 } }

click("#{block} tr[data-key='a'] [role='checkbox']")
expect("a row's box checks") { soon.call { checked.("select-a") == "true" } }
click("#{block} tr[data-key='a'] [role='checkbox']")
expect("and clears") { soon.call { checked.("select-a") == "false" } }

reach.(row_menu.("a"))
click row_menu.("a")
expect("a row's menu offers Edit, Duplicate, Move to… and Delete") do
  soon.call do
    js("Array.from(document.querySelector('[data-slot=\"dropdown-menu-content\"][data-open]')?.querySelectorAll('[role=\"menuitem\"]') ?? []).map((i) => i.innerText.trim())") ==
      [ "Edit", "Duplicate", "Move to…", "Delete" ]
  end
end
click(text: "Edit")
expect("Edit toasts") { soon.call { toasts_saying.("Demo: edit would happen here") == 1 } }
soon.call { !menu_open.() }
click row_menu.("b")
soon.call { menu_open.() }
click(text: "Edit")
expect("a second Edit replaces the first toast") { soon.call { !menu_open.() && toasts_saying.("Demo: edit would happen here") == 1 } }
click row_menu.("c")
soon.call { menu_open.() }
click(text: "Delete")
expect("Delete asks first") do
  soon.call do
    dialog_open.(delete_dialog) && text("#{delete_dialog} [data-slot='alert-dialog-title']") == "Delete this item?" &&
      text("#{delete_dialog} [data-slot='alert-dialog-description']") == "This demo won't delete anything."
  end
end
click("#{delete_dialog} [data-slot='alert-dialog-action']")
expect("its Delete closes it and toasts") do
  soon.call { !dialog_open.(delete_dialog) && toasts_saying.("Demo: the item would be deleted here") == 1 }
end

# --- the bar --------------------------------------------------------------------

search_link = "#{bar} a[aria-label='Search']"
reach.(search_link)
focus search_link
expect("Search's tooltip opens on focus") { soon.call { tip_shown.("Search") } }
expect("the bar is one row, its end inside the frame") do
  js(<<~JS)
    (() => {
      const bar = document.querySelector(#{bar.to_json}).getBoundingClientRect();
      const end = document.querySelector(#{"#{bar} [data-slot='astryx-component-top-nav-end']".to_json}).getBoundingClientRect();
      const frame = document.querySelector(#{block.to_json}).getBoundingClientRect();
      return bar.height < 80 && end.right <= frame.right + 1;
    })()
  JS
end
expect("the order's details card stays inside the conversation") do
  js(<<~JS)
    (() => {
      const card = document.querySelector(#{"#{block} .astryx-template-theme-showcase-details".to_json}).getBoundingClientRect();
      const log = document.querySelector(#{conversation.to_json}).getBoundingClientRect();
      return card.left >= log.left - 1 && card.right <= log.right + 1;
    })()
  JS
end
expect("the table scrolls inside its own region, which stays inside the card#{phone ? " on a phone" : ""}") do
  js(<<~JS)
    (() => {
      let region = document.querySelector(#{"#{block} table".to_json}).parentElement;
      while (region && !["auto", "scroll"].includes(getComputedStyle(region).overflowX)) region = region.parentElement;
      if (!region) return false;
      const card = region.closest('[data-slot="card"]').getBoundingClientRect();
      const box = region.getBoundingClientRect();
      const scrolls = region.scrollWidth > region.clientWidth;
      return box.right <= card.right + 1 && (#{phone} ? scrolls : true);
    })()
  JS
end
