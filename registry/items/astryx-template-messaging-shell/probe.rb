# frozen_string_literal: true

# The block at rest shows design-systems chosen with thread m3 open in the
# panel beside the stream. Choosing releases shows its empty state, clears
# its unread badge, closes the thread and sets the composer's hint;
# choosing Devon Park shows Busy and no Members button. A message sent in
# design-systems is its last group, a reply sent in the thread is its
# last row and the count reads 3 replies. Jump to filters the rows by
# name. The demo buttons toast, one of each at a time. The handle's arrows
# size the side navigation. Close thread's tooltip opens on keyboard
# focus. At a block 1024px wide or less the replies button opens the
# thread in the drawer, and Close thread or Escape shuts it.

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

block = "[data-slot='astryx-template-messaging-shell']"
data = "data-astryx-template-messaging-shell"
nav = "#{block} [data-slot='astryx-component-app-shell-side'] > nav"
row = ->(key) { "#{nav} button[#{data}-open='#{key}']" }
header = ->(key) { "#{block} [#{data}-header='#{key}']" }
panel = "#messaging-shell-thread-panel"
replies = "#{block} button[#{data}-thread='m3']"
count_label = "#{block} [#{data}-count='m3']"
close_thread = "#{block} button[#{data}-close-thread='m3']"
stream_field = "#{block} [#{data}-composer='stream'] textarea"
thread_field = "#{block} [#{data}-composer='m3'] textarea"
empty = "#{block} [data-slot='astryx-template-messaging-shell-empty']"
drawer = "#messaging-shell-thread-drawer dialog"
handle = "#messaging-shell-nav-handle"
side_nav = "#messaging-shell-nav"
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The stream's groups that show, as [sender, text].
groups = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{block} [#{data}-in]".to_json}))
      .filter((item) => !item.hidden)
      .map((item) => { const message = item.querySelector("[data-sender]"); return [message && message.dataset.sender, item.innerText.replace(/\\s+/g, " ").trim()]; })
  JS
end
# The rows Jump to leaves, by name.
rows_shown = lambda do
  js("Array.from(document.querySelectorAll(#{"#{nav} [#{data}-name]".to_json})).filter((row) => row.getBoundingClientRect().height > 0).map((row) => row.getAttribute(#{"#{data}-name".to_json}))")
end
# The tooltip that shows, by its words.
tip_shown = lambda do |words|
  js(<<~JS)
    Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => {
      const box = tip.getBoundingClientRect();
      return box.width > 0 && box.height > 0 && getComputedStyle(tip).visibility !== "hidden" && tip.textContent.trim() === #{words.to_json};
    })
  JS
end
time_like = /\A\d{1,2}:\d{2}\s(AM|PM)\z/

# --- at rest --------------------------------------------------------------

expect("design-systems is chosen: its row is the current page") do
  attr(row.("design-systems"), "aria-current") == "page" && attr(row.("releases"), "aria-current").nil?
end
expect("its header shows the hash, name and topic with a Members button") do
  visible?(header.("design-systems")) && text(header.("design-systems")).start_with?("design-systems Component APIs, tokens, and release coordination") &&
    count("#{header.("design-systems")} button[aria-label='Members']") == 1 && !visible?(header.("releases"))
end
expect("the stream shows design-systems' five groups, its empty state hidden") { groups.call.size == 5 && !visible?(empty) }
expect("the composer's hint is Message #design-systems") { attr(stream_field, "placeholder") == "Message #design-systems" }
expect("thread m3 is open in the panel, 340px wide, beside the stream") do
  soon.call { visible?(panel) && (width.(panel) - 340).abs < 1 && text("#{panel} [#{data}-thread-view='m3']").include?("Thread #design-systems") }
end
expect("the unread badges read 4, 12 and 2") do
  [ "frontend-guild", "releases", "dm-devon" ].map { text("#{block} [#{data}-unread='#{_1}']") } == %w[4 12 2]
end
expect("the group's metadata reads 2 replies and 9:17 AM") do
  text("#{block} [#{data}-in='design-systems'][data-message-id='messaging-shell-m3'] [data-slot='astryx-component-chat-message-metadata']").then { _1.include?("2 replies") && _1.include?("9:17 AM") }
end

# --- the side navigation's handle -----------------------------------------

expect("the side navigation is 260px wide") { (width.(side_nav) - 260).abs < 1 }
focus handle
press "ArrowRight"
expect("ArrowRight on the handle widens it by 10px") { soon.call { (width.(side_nav) - 270).abs < 1 } }
press "End"
expect("End takes it to its 360px maximum") { soon.call { (width.(side_nav) - 360).abs < 1 } }
press "Home"
expect("Home to its 220px minimum") { soon.call { (width.(side_nav) - 220).abs < 1 } }
4.times { press "ArrowRight" }
expect("and back to 260px") { soon.call { (width.(side_nav) - 260).abs < 1 && attr(handle, "aria-valuenow").to_f.round == 260 } }

# --- the demo toasts ------------------------------------------------------

click("#{block} button[aria-label='New message']")
expect("New message toasts its demo words") { soon.call { toasts.call.include?("Demo: A new message would open here") } }
click("#{header.("design-systems")} button[aria-label='Members']")
expect("Members toasts the channel's member list") { soon.call { toasts.call.include?("Demo: The #design-systems member list would open here") } }
click("#{header.("design-systems")} button[aria-label='Members']")
expect("a second Members press replaces the first toast") do
  soon.call { toasts.call.count("Demo: The #design-systems member list would open here") == 1 }
end
click("#{nav} button[#{data}-toast='preferences']")
expect("Preferences toasts its demo words") { soon.call { toasts.call.include?("Demo: Preferences would open here") } }

# --- Close thread's tooltip on keyboard focus, three times ----------------

3.times do |round|
  js("document.querySelector(#{close_thread.to_json}).scrollIntoView({ block: 'center' })")
  wait 0.3
  focus stream_field
  8.times { break if active.include?("Close thread"); press "Tab" }
  expect("Tab reaches Close thread (round #{round + 1})") { active.include?("Close thread") }
  expect("its tooltip opens on that focus (round #{round + 1})") { soon.call { tip_shown.("Close thread") } }
  focus stream_field
  expect("and shuts when focus leaves (round #{round + 1})") { soon.call { !tip_shown.("Close thread") } }
end

# --- a reply and a message ------------------------------------------------

focus thread_field
type "Compact it is."
press "Enter"
expect("a reply sent in the thread is its last row, from Riley Quinn") do
  soon.call do
    rows = js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-replies='m3'] [#{data}-reply]".to_json})).map((row) => row.innerText.replace(/\\s+/g, ' ').trim())")
    rows.size == 3 && rows.last.start_with?("RQ Riley Quinn") && rows.last.end_with?("Compact it is.")
  end
end
expect("at the browser's time") do
  text("#{block} [#{data}-replies='m3'] [#{data}-reply]:last-child time").match?(time_like)
end
expect("the replies button reads 3 replies") { text(count_label) == "3 replies" }
expect("the thread's field is empty again") { value(thread_field) == "" }

before = groups.call.size
focus stream_field
type "Shipping the template after lunch."
press "Enter"
expect("a message sent in design-systems is its last group, yours") do
  soon.call { groups.call.then { |shown| shown.size == before + 1 && shown.last[0] == "user" && shown.last[1].start_with?("Shipping the template after lunch.") } }
end
expect("with the browser's time on it") do
  js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-in='design-systems']".to_json})).pop().querySelector('time').textContent").match?(time_like)
end
expect("the stream's field is empty again") { value(stream_field) == "" }
press "Enter"
expect("Enter on an empty field sends nothing") { stays.call { groups.call.size == before + 1 } }

# --- choosing a conversation ----------------------------------------------

click(row.("releases"))
expect("releases becomes the current row") { soon.call { attr(row.("releases"), "aria-current") == "page" && attr(row.("design-systems"), "aria-current").nil? } }
expect("its header shows its topic and a Members button") do
  visible?(header.("releases")) && text(header.("releases")).start_with?("releases Release announcements and rollbacks") &&
    count("#{header.("releases")} button[aria-label='Members']") == 1 && !visible?(header.("design-systems"))
end
expect("its stream is the empty state") do
  soon.call { groups.call.empty? && visible?(empty) && text(empty).start_with?("No messages yet Start the conversation.") }
end
expect("the composer's hint is Message #releases") { attr(stream_field, "placeholder") == "Message #releases" }
expect("its unread badge is gone") { count("#{block} [#{data}-unread='releases']").zero? }
expect("and the thread is closed") { soon.call { !visible?(panel) && attr(block, "data-thread") == "" } }

click(row.("dm-devon"))
expect("Devon Park's header shows the avatar, the name and Busy, with no Members button") do
  soon.call do
    visible?(header.("dm-devon")) && text(header.("dm-devon")) == "DP Devon Park Busy" &&
      count("#{header.("dm-devon")} button").zero? && count("#{block} [#{data}-header] button[aria-label='Members']").zero?
  end
end
expect("its stream is Devon's one group") { groups.call.then { |shown| shown.size == 1 && shown.first[1].include?("Want to pair on the review after lunch?") } }
expect("the composer's hint is Message Devon Park") { attr(stream_field, "placeholder") == "Message Devon Park" }
expect("Devon's unread badge is gone, the presence dot stays") do
  count("#{block} [#{data}-unread='dm-devon']").zero? && attr("#{row.("dm-devon")} [role='img']", "aria-label") == "Busy"
end

# --- Jump to --------------------------------------------------------------

focus "#messaging-shell-jump"
type "zzz"
expect("a query that matches nothing leaves no row") { soon.call { rows_shown.call.empty? } }
click("#{block} button[aria-label='Clear Jump to']")
expect("Clear brings every row back") { soon.call { rows_shown.call.size == 7 } }
focus "#messaging-shell-jump"
type "dev"
expect("dev leaves only Devon Park") { soon.call { rows_shown.call == [ "Devon Park" ] } }
press "Backspace"
press "Backspace"
press "Backspace"
expect("an empty query shows them all") { soon.call { rows_shown.call.size == 7 } }

# --- a narrow block: the thread in the drawer ------------------------------

click(row.("design-systems"))
expect("design-systems shows the message sent earlier") do
  soon.call { groups.call.last[1].start_with?("Shipping the template after lunch.") }
end
js("document.querySelector(#{block.to_json}).parentElement.style.width = '900px'")
expect("at 900px the panel stays shut") { soon.call { !visible?(panel) } }
click(replies)
expect("the replies button opens the thread in the drawer, named Thread") do
  soon.call do
    !attr(drawer, "open").nil? && visible?(drawer) &&
      js("(() => { const dialog = document.querySelector(#{drawer.to_json}); const title = document.getElementById(dialog.getAttribute('aria-labelledby')); return title && title.textContent.trim(); })()") == "Thread"
  end
end
expect("the thread is in the drawer, with its reply") do
  js("Boolean(document.querySelector(#{drawer.to_json}).querySelector(#{"[#{data}-thread-view='m3']".to_json}))") &&
    text("#{drawer} [#{data}-replies='m3']").include?("Compact it is.")
end
expect("the drawer is 360px wide") { soon.call { (width.(drawer) - 360).abs < 1 } }
click("#{drawer} button[#{data}-close-thread='m3']")
expect("Close thread shuts the drawer") { soon.call { attr(drawer, "open").nil? } }
expect("and the thread goes back to its panel, closed") do
  soon.call { js("Boolean(document.querySelector(#{"#{panel} [#{data}-thread-view='m3']".to_json}))") && attr(block, "data-thread") == "" }
end
click(replies)
expect("the replies button opens it again") { soon.call { !attr(drawer, "open").nil? } }
press "Escape"
expect("Escape shuts the drawer and keeps the thread open") { soon.call { attr(drawer, "open").nil? && attr(block, "data-thread") == "m3" } }
js("document.querySelector(#{block.to_json}).parentElement.style.width = ''")
expect("back at full width the thread shows in its panel") { soon.call { visible?(panel) && visible?("#{panel} [#{data}-thread-view='m3']") } }
