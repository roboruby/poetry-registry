# frozen_string_literal: true

# The block at rest: a 300px side navigation under "AI Assistant", the
# Menu rows, a rule, three open workspaces of four conversations each
# (StyleX migration notes the current page), the account rows and the
# collapse button; four message cards and the composer's card. A
# conversation's options button is out of sight at rest and shows on hover
# and on focus anywhere in its row (three rounds), and while its menu is
# open. Pin and Rename toast, a repeat replacing the first; Delete asks in
# the confirmation named for the conversation, Escape returns focus to the
# options button, and its Delete toasts. A workspace shuts and opens. The
# collapse button narrows the navigation to the 48px rail and back. The
# handle's keys size the navigation, and Enter on it makes the rail. Below
# 768px of the window (script/probe --width 390) the navigation's heading
# is the bar and its rows open in the shell's drawer.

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

data = "data-astryx-template-shell-side-nav"
block = "[data-slot='astryx-template-shell-side-nav']"
nav = "#shell-side-nav-nav"
handle = "#shell-side-nav-nav-handle"
content = "#{block} [data-slot='astryx-component-layout-content']"
collapse = "#{nav} [data-astryx-component-side-nav-collapse-button]"
dialog = "#{block} [#{data}-dialog] [data-slot='alert-dialog-content']"
# A conversation's row in its workspace (not the rail flyout's copy).
chat = ->(label) { "#{nav} [data-slot='astryx-component-side-nav-group'] .astryx-template-shell-side-nav-chat[#{data}-chat=#{label.to_json}]" }
options = ->(label) { "#{chat.(label)} button[aria-label='Conversation options']" }
link = ->(label) { "#{chat.(label)} a[href='#']" }
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
# Whether a conversation's options button shows: in the row's flow and opaque.
revealed = lambda do |label|
  js("(() => { const reveal = document.querySelector(#{"#{chat.(label)} .astryx-template-shell-side-nav-reveal".to_json}); const style = getComputedStyle(reveal); " \
     "return style.opacity === '1' && style.position === 'static'; })()")
end
concealed = lambda do |label|
  js("(() => { const reveal = document.querySelector(#{"#{chat.(label)} .astryx-template-shell-side-nav-reveal".to_json}); const style = getComputedStyle(reveal); " \
     "return style.opacity === '0' && style.position === 'absolute'; })()")
end
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# The open menu's rows, by their words.
open_rows = lambda do
  js(<<~JS)
    (() => {
      const panel = Array.from(document.querySelectorAll('[data-slot="dropdown-menu-content"]')).find((element) => element.hasAttribute("data-open"));
      return panel ? Array.from(panel.querySelectorAll('[data-slot="dropdown-menu-item"]')).map((item) => item.innerText.trim()) : null;
    })()
  JS
end
choose = lambda do |words|
  index = %w[Pin Rename Archive Delete].index(words)
  click "[data-slot='dropdown-menu-content'][data-open] [data-slot='dropdown-menu-item']", nth: index
end
dialog_open = -> { js("Boolean(document.querySelector(#{dialog.to_json})?.open)") }
dialog_words = lambda do
  js("(() => { const dialog = document.querySelector(#{dialog.to_json}); const title = document.getElementById(dialog.getAttribute('aria-labelledby')); " \
     "return [title && title.textContent.trim(), dialog.querySelector('[data-slot=\"alert-dialog-description\"]').textContent.trim()]; })()")
end
# Opens a conversation's options menu as a person does: the pointer rests
# on the row first, which shows the button, then presses it.
open_menu = lambda do |label|
  js("void document.querySelector(#{chat.(label).to_json}).scrollIntoView({ block: 'center' })")
  hover link.(label)
  click options.(label)
end
# A row link's href="#" would start a Turbo visit: the probe keeps the page.
js(%(document.addEventListener("click", (event) => { if (event.target.closest?.('a[href="#"]')) event.preventDefault() }, true)))

phone = js("window.innerWidth < 768")

unless phone
  # --- at rest --------------------------------------------------------------

  expect("the heading is AI Assistant, a link with its glyph in the primary circle") do
    text("#{nav} [data-slot='astryx-component-side-nav-sticky-top'] a") == "AI Assistant" &&
      count("#{nav} [data-slot='astryx-component-side-nav-nav-icon']") == 1
  end
  expect("the side navigation is 300px wide") { (width.(nav) - 300).abs < 1 }
  expect("Menu holds New chat, Search and Library, then a rule") do
    js("Array.from(document.querySelectorAll(#{"#{nav} [data-slot='astryx-component-side-nav-section'][aria-labelledby]".to_json})).map((section) => document.getElementById(section.getAttribute('aria-labelledby')).textContent)") ==
      %w[Menu Workspaces Account] &&
      text("#{nav} [data-slot='astryx-component-side-nav-content'] [data-slot='astryx-component-side-nav-section']") == "Menu New chat Search Library" &&
      count("#{nav} [data-slot='astryx-component-side-nav-content'] > [data-slot='separator']") == 1
  end
  expect("Personal, Acme Corp and Open Source are open, each on four conversations") do
    js("Array.from(document.querySelectorAll(#{"#{nav} [data-slot='astryx-component-side-nav-content'] button[data-slot='astryx-component-side-nav-row'][aria-expanded]".to_json})).map((row) => [row.innerText.trim(), row.getAttribute('aria-expanded')])") ==
      [ %w[Personal true], [ "Acme Corp", "true" ], [ "Open Source", "true" ] ] &&
      js("document.querySelectorAll(#{"#{nav} [data-slot='astryx-component-side-nav-group'] .astryx-template-shell-side-nav-chat".to_json}).length") == 12
  end
  expect("StyleX migration notes is the current page") do
    attr(link.("StyleX migration notes"), "aria-current") == "page" &&
      js("document.querySelectorAll(#{"#{nav} [data-slot='astryx-component-side-nav-group'] [aria-current='page']".to_json}).length") == 1
  end
  expect("each conversation's status dot is named by its status") do
    js("Array.from(document.querySelectorAll(#{"#{nav} [data-slot='astryx-component-side-nav-group'] [#{data}-chat] [data-slot='astryx-component-status-dot']".to_json})).map((dot) => dot.getAttribute('aria-label'))") ==
      [ "Active", "Idle", "Needs review", "Idle", "In progress", "Active", "Needs review", "Idle", "In progress", "Active", "Blocked", "Idle" ]
  end
  expect("the footer holds Settings and Sarah Chen, then Collapse sidebar") do
    text("#{nav} [data-slot='astryx-component-side-nav-sticky-bottom'] [data-slot='astryx-component-side-nav-section']") == "Account Settings Sarah Chen" &&
      attr(collapse, "aria-label") == "Collapse sidebar"
  end
  expect("the chat shows four message cards, the assistant's at the start and yours at the end, 20px apart") do
    js(<<~JS) == [ [ 78, "start" ], [ 48, "end" ], [ 64, "start" ], [ 38, "end" ] ]
      (() => {
        const column = document.querySelector(#{"#{content} [data-slot='astryx-component-stack'][data-direction='vertical']".to_json});
        const inner = column.getBoundingClientRect();
        const cards = Array.from(column.querySelectorAll("[data-slot='card']"));
        const gaps = cards.slice(1).map((card, i) => Math.round(card.getBoundingClientRect().top - cards[i].getBoundingClientRect().bottom));
        if (gaps.some((gap) => gap !== 20)) return gaps;
        return cards.map((card) => { const box = card.getBoundingClientRect();
          return [Math.round(box.width / inner.width * 100), Math.abs(box.left - inner.left) < 1 ? "start" : (Math.abs(box.right - inner.right) < 1 ? "end" : "middle")]; });
      })()
    JS
  end
  expect("the footer holds a full-width 56px card") do
    js("(() => { const card = document.querySelector(#{"#{block} [data-slot='astryx-component-layout-footer'] [data-slot='card']".to_json}); return Math.round(card.getBoundingClientRect().height); })()") == 56
  end

  # --- the options button, revealed --------------------------------------------

  hover content
  expect("at rest every options button is out of sight, still in the tab order") do
    soon.call { concealed.("Weekend trip planning") && concealed.("Standup summary") } &&
      attr(options.("Weekend trip planning"), "tabindex").nil? && !attr(options.("Weekend trip planning"), "aria-label").nil?
  end
  hover link.("Weekend trip planning")
  expect("hovering a row shows its options button, and only its") { soon.call { revealed.("Weekend trip planning") && concealed.("Recipe ideas for the week") } }
  hover content
  expect("and it goes when the pointer leaves") { soon.call { concealed.("Weekend trip planning") } }

  3.times do |round|
    js("void document.querySelector(#{chat.('Book recommendations').to_json}).scrollIntoView({ block: 'center' })")
    wait 0.3
    focus link.("Book recommendations")
    expect("focus on the row's link shows its options button (round #{round + 1})") { soon.call { revealed.("Book recommendations") } }
    press "Tab"
    expect("Tab moves on to that options button, still shown (round #{round + 1})") do
      soon.call { active.include?("Conversation options") && revealed.("Book recommendations") }
    end
    focus link.("Home workout plan")
    expect("focus leaving the row hides it again (round #{round + 1})") { soon.call { concealed.("Book recommendations") && revealed.("Home workout plan") } }
  end

  # --- the options menu and its toasts ----------------------------------------

  open_menu.("Weekend trip planning")
  expect("the options button opens Pin, Rename, Archive and Delete") { soon.call { open_rows.call == %w[Pin Rename Archive Delete] } }
  expect("its rows are 28px, a small button's menu, under the button at its start") do
    js(<<~JS) == [ 28, 28, 28, 28, 0, 4 ]
      (() => {
        const panel = document.querySelector('[data-slot="dropdown-menu-content"][data-open]');
        const button = document.querySelector(#{options.('Weekend trip planning').to_json}).getBoundingClientRect();
        const box = panel.getBoundingClientRect();
        return [...Array.from(panel.querySelectorAll('[data-slot="dropdown-menu-item"]')).map((item) => Math.round(item.getBoundingClientRect().height)),
          Math.round(box.left - button.left), Math.round(box.top - button.bottom)];
      })()
    JS
  end
  expect("the shown button sits at the row's end, the status dot before it, and the navigation never scrolls sideways") do
    js(<<~JS)
      (() => {
        const row = document.querySelector(#{"#{chat.('Weekend trip planning')} [data-slot='astryx-component-side-nav-row']".to_json}).getBoundingClientRect();
        const button = document.querySelector(#{options.('Weekend trip planning').to_json}).getBoundingClientRect();
        const dot = document.querySelector(#{"#{chat.('Weekend trip planning')} [data-slot='astryx-component-status-dot']".to_json}).getBoundingClientRect();
        const scroller = document.querySelector(#{"#{nav} [data-slot='astryx-component-side-nav-content']".to_json});
        return Math.round(row.right - button.right) === 8 && dot.right < button.left && scroller.scrollLeft === 0 && scroller.scrollWidth <= scroller.clientWidth;
      })()
    JS
  end
  hover content
  expect("the button stays shown while its menu is open") { stays.call { revealed.("Weekend trip planning") } }
  choose.("Pin")
  expect("Pin toasts its words") { soon.call { toasts.call.include?("Demo: Weekend trip planning would be pinned here") } }
  expect("the menu shuts and focus is back on the options button") do
    soon.call { open_rows.call.nil? && js("document.activeElement === document.querySelector(#{options.('Weekend trip planning').to_json})") }
  end
  open_menu.("Weekend trip planning")
  choose.("Pin")
  expect("a second Pin replaces the first toast") { soon.call { toasts.call.count("Demo: Weekend trip planning would be pinned here") == 1 } }
  open_menu.("Customer onboarding flow")
  choose.("Rename")
  expect("Rename on another conversation toasts its own words") { soon.call { toasts.call.include?("Demo: Customer onboarding flow would be renamed here") } }

  # --- Delete asks first --------------------------------------------------------

  open_menu.("Weekend trip planning")
  choose.("Delete")
  expect("Delete opens the confirmation named for the conversation") do
    soon.call { dialog_open.call && dialog_words.call == [ "Delete Weekend trip planning?", "This demo won't delete anything." ] }
  end
  expect("with focus on Cancel") { soon.call { active.include?("Cancel") } }
  press "Escape"
  expect("Escape shuts it, deleting nothing") do
    soon.call { !dialog_open.call } && stays.call { toasts.call.none? { _1.include?("would be deleted") } }
  end
  expect("and focus is back on the conversation's options button") do
    soon.call { js("document.activeElement === document.querySelector(#{options.('Weekend trip planning').to_json})") }
  end
  open_menu.("Accessibility audit")
  choose.("Delete")
  expect("another conversation's Delete names it") { soon.call { dialog_open.call && dialog_words.call.first == "Delete Accessibility audit?" } }
  click "#{dialog} [data-slot='alert-dialog-action']"
  expect("the confirmation's Delete shuts it") { soon.call { !dialog_open.call } }
  expect("and toasts its words") { soon.call { toasts.call.include?("Demo: Accessibility audit would be deleted here") } }
  expect("with focus back on the options button") do
    soon.call { js("document.activeElement === document.querySelector(#{options.('Accessibility audit').to_json})") }
  end

  # --- a workspace shuts and opens ----------------------------------------------

  personal = "#{nav} [data-slot='astryx-component-side-nav-content'] button[data-slot='astryx-component-side-nav-row'][aria-expanded]"
  # The nested rows Personal's disclosure controls: their state and height.
  group = -> { js("(() => { const group = document.getElementById(document.querySelector(#{personal.to_json}).getAttribute('aria-controls')); return [group.getAttribute('data-state'), Math.round(group.getBoundingClientRect().height), group.inert]; })()") }
  click personal
  expect("Personal shuts, its conversations gone and inert") do
    soon.call { attr(personal, "aria-expanded") == "false" && group.call == [ "closed", 0, true ] && visible?(link.("Q3 roadmap draft")) }
  end
  click personal
  expect("and opens again") { soon.call { attr(personal, "aria-expanded") == "true" && group.call == [ "open", 134, false ] && visible?(link.("Weekend trip planning")) } }

  # --- the rail -------------------------------------------------------------------

  click collapse
  expect("the collapse button narrows the navigation to the 48px rail") do
    soon.call { !attr(nav, "data-collapsed").nil? && (width.(nav) - 48).abs < 1 && attr(collapse, "aria-label") == "Expand sidebar" }
  end
  expect("the rail shows no resize handle") { soon.call { !visible?(handle) } }
  shot "w#{js('window.innerWidth')}-rail"
  click collapse
  expect("and widens it back to 300px, with its handle") do
    soon.call { attr(nav, "data-collapsed").nil? && (width.(nav) - 300).abs < 1 && attr(collapse, "aria-label") == "Collapse sidebar" }
  end

  # --- the side navigation's handle -----------------------------------------------

  focus handle
  press "ArrowRight"
  expect("ArrowRight on the handle widens the navigation by 10px") { soon.call { (width.(nav) - 310).abs < 1 } }
  press "End"
  expect("End takes it to its 420px maximum") { soon.call { (width.(nav) - 420).abs < 1 } }
  press "Home"
  expect("Home to its 220px minimum") { soon.call { (width.(nav) - 220).abs < 1 } }
  8.times { press "ArrowRight" }
  expect("and back to 300px") { soon.call { (width.(nav) - 300).abs < 1 && attr(handle, "aria-valuenow").to_f.round == 300 } }
  press "Enter"
  expect("Enter on the handle narrows the navigation to the rail, as the original's does") do
    soon.call { !attr(nav, "data-collapsed").nil? && (width.(nav) - 48).abs < 1 && attr(collapse, "aria-label") == "Expand sidebar" }
  end
  click collapse
  expect("and the collapse button brings back its 300px") { soon.call { attr(nav, "data-collapsed").nil? && (width.(nav) - 300).abs < 1 } }
end

if phone
  # --- the phone form ---------------------------------------------------------------

  toggle = "#{block} button[aria-label='Open navigation']"
  bar = "#{block} [data-slot='astryx-component-app-shell-side']"
  drawer = "#{block} [data-slot='astryx-component-app-shell-drawer']"
  expect("the bar shows the heading and the menu toggle, inside the frame") do
    js(<<~JS)
      (() => {
        const frame = document.querySelector(#{block.to_json}).getBoundingClientRect();
        const bar = document.querySelector(#{bar.to_json}).getBoundingClientRect();
        const heading = document.querySelector(#{"#{nav} [data-slot='astryx-component-side-nav-sticky-top'] a".to_json}).getBoundingClientRect();
        const toggle = document.querySelector(#{toggle.to_json}).getBoundingClientRect();
        return bar.left >= frame.left && bar.right <= frame.right + 0.5 && heading.left >= bar.left && toggle.right <= bar.right + 0.5 &&
          heading.right <= toggle.left && heading.width > 0 && toggle.width > 0;
      })()
    JS
  end
  expect("the bar hides the rows, the collapse button and the handle") do
    !visible?(link.("Weekend trip planning")) && !visible?(collapse) && !visible?(handle)
  end
  shot "w#{js('window.innerWidth')}-bar"
  click toggle
  expect("the toggle opens the drawer holding the navigation's rows") do
    soon.call { visible?(drawer) && js("Boolean(document.querySelector(#{drawer.to_json}).querySelector(#{"[#{data}-chat='Weekend trip planning']".to_json}))") }
  end
  expect("the drawer sits inside the window") do
    js("(() => { const box = document.querySelector(#{drawer.to_json}).getBoundingClientRect(); return box.left >= 0 && box.right <= window.innerWidth + 0.5 && box.width > 0; })()")
  end
  shot "w#{js('window.innerWidth')}-drawer"
  press "Escape"
  expect("Escape shuts the drawer and the rows go home") do
    soon.call { !visible?(drawer) && js("Boolean(document.querySelector(#{"#{nav} [#{data}-chat='Weekend trip planning']".to_json}))") }
  end
end
