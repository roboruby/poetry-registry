# frozen_string_literal: true

# A tab list is a <nav> named "Tabs" (or its label) whose selected tab is
# marked aria-current="true", or with role: :tablist a tablist whose tabs
# carry aria-selected and aria-controls. A click on a button tab moves the
# selection at once and says so; a disabled tab does nothing. The strip is
# one Tab stop: the arrow keys move focus along it and wrap, passing a
# disabled tab over; in a tablist they move focus without selecting, and
# Enter selects and shows that tab's panel. A tab menu opens a menu of
# radio rows; a row selects its value, the trigger then showing its
# label. A controlled strip only says what a press or a row asked for,
# moving nothing, and the page's --value buttons and value attribute
# move it with no change event. A full-bleed strip reaches its card's edges. A strip too narrow
# for its tabs scrolls, starts with the selected tab in view, fades and
# offers an arrow at each edge that hides tabs.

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

tab = ->(list, value) { "#{list} [data-slot='astryx-component-tab-list-tab'][data-value='#{value}']" }
selected = lambda do |list|
  js(%((() => Array.from(document.querySelectorAll(#{"#{list} [data-slot='astryx-component-tab-list-tab'][data-selected]".to_json}))
    .map((element) => element.dataset.value).join(","))()))
end
focused = -> { js("document.activeElement && (document.activeElement.dataset.value || document.activeElement.id)") }
stops = lambda do |list|
  js(%(Array.from(document.querySelectorAll(#{"#{list} [data-slot='astryx-component-tab-list-tab'], #{list} [data-astryx-component-tab-list-menu]".to_json}))
    .map((element) => element.getAttribute("tabindex")).join(",")))
end

js(%(void (() => { window.astryxTabListChanges = [];
  document.addEventListener("community--astryx-component-tab-list:change", (event) => window.astryxTabListChanges.push(event.detail.value)); })()))
changes = -> { js("window.astryxTabListChanges.join(',')") }

views = "#astryx-component-tab-list-demo-default"
expect("the strip is a <nav> named Tabs, Home marked current") do
  js(%(document.querySelector(#{views.to_json}).tagName)) == "NAV" && attr(views, "aria-label") == "Tabs" &&
    attr(tab.(views, "home"), "aria-current") == "true" && attr(tab.(views, "projects"), "aria-current").nil?
end
expect("only the selected tab is a Tab stop") { stops.(views) == "0,-1,-1" }

click tab.(views, "projects")
expect("a click on Projects selects it at once and marks it current") do
  soon.call { selected.(views) == "projects" && attr(tab.(views, "projects"), "aria-current") == "true" && attr(tab.(views, "home"), "aria-current").nil? }
end
expect("the bar moves under Projects") do
  js(%((() => { const bar = (value) => getComputedStyle(document.querySelector(#{"#{views} [data-value='VALUE'] [data-slot='astryx-component-tab-list-tab-indicator']".to_json}.replace("VALUE", value))).opacity;
    return bar("projects") === "1" && bar("home") === "0"; })()))
end
expect("and the strip says so with the value") { soon.call { changes.() == "projects" } }
expect("the Tab stop followed the selection") { stops.(views) == "-1,0,-1" }

focus tab.(views, "projects")
press "ArrowRight"
expect("ArrowRight moves focus to Settings without selecting it") { soon.call { focused.() == "settings" && selected.(views) == "projects" } }
press "ArrowRight"
expect("past the end it wraps to Home") { soon.call { focused.() == "home" } }
press "ArrowUp"
expect("ArrowUp steps back in the landmark, wrapping to Settings") { soon.call { focused.() == "settings" } }
press "Home"
expect("Home goes to the first tab") { soon.call { focused.() == "home" } }
expect("the focused tab now holds the Tab stop") { stops.(views) == "0,-1,-1" }
press "Enter"
expect("Enter selects the focused tab") { soon.call { selected.(views) == "home" && changes.() == "projects,home" } }
value_of = ->(list) { attr(list, "data-community--astryx-component-tab-list-value-value") }
expect("the value attribute follows each selection") { soon.call { value_of.(views) == "home" } }

icons = "#astryx-component-tab-list-demo-icons"
click tab.(icons, "shared")
expect("a click on the disabled Shared tab does nothing") { stays.call { selected.(icons) == "favorites" && changes.() == "projects,home" } }
expect("the disabled tab says so") { attr(tab.(icons, "shared"), "aria-disabled") == "true" }
focus tab.(icons, "recent")
press "ArrowRight"
expect("the arrows pass the disabled tab over, wrapping to Favorites") { soon.call { focused.() == "favorites" } }
expect("the selected icon shows on Favorites, the rest icon on Recent") do
  js(%((() => { const shown = (value, state) => { const box = document.querySelector(#{"#{icons} [data-value='VALUE'] [data-icon-state='STATE']".to_json}.replace("VALUE", value).replace("STATE", state)); return box && getComputedStyle(box).display !== "none"; };
    return shown("favorites", "selected") && !shown("favorites", "rest"); })()))
end
click tab.(icons, "recent")
expect("selecting Recent swaps Favorites back to its rest icon") do
  soon.call do
    js(%((() => { const box = (state) => document.querySelector(#{"#{icons} [data-value='favorites'] [data-icon-state='STATE']".to_json}.replace("STATE", state));
      return getComputedStyle(box("rest")).display !== "none" && getComputedStyle(box("selected")).display === "none"; })()))
  end
end

panels = "#astryx-component-tab-list-demo-panels"
expect("role: :tablist is a tablist of tabs, each naming its panel") do
  js(%(document.querySelector(#{panels.to_json}).tagName)) == "DIV" && attr("#{panels} [data-slot='astryx-component-tab-list-strip']", "role") == "tablist" &&
    attr("#{panels} [data-slot='astryx-component-tab-list-strip']", "aria-label") == "Workspace settings" &&
    attr(tab.(panels, "general"), "role") == "tab" && attr(tab.(panels, "general"), "aria-selected") == "true" &&
    attr(tab.(panels, "members"), "aria-controls") == "astryx-component-tab-list-demo-members"
end
focus tab.(panels, "general")
press "ArrowRight"
expect("ArrowRight moves focus to Members, which stays unselected") do
  soon.call { focused.() == "members" && attr(tab.(panels, "members"), "aria-selected") == "false" }
end
press "ArrowDown"
expect("ArrowDown is the page's in a tablist") { stays.call { focused.() == "members" } }
press "Enter"
expect("Enter selects Members and shows its panel") do
  soon.call do
    attr(tab.(panels, "members"), "aria-selected") == "true" && attr(tab.(panels, "general"), "aria-selected") == "false" &&
      visible?("#astryx-component-tab-list-demo-members") && !visible?("#astryx-component-tab-list-demo-general")
  end
end

menu = "#astryx-component-tab-list-demo-menu"
more = "#{menu} [data-astryx-component-tab-list-menu]"
expect("the menu's trigger is a stop of the strip, its own label showing") do
  attr(more, "aria-haspopup") == "menu" && attr(more, "aria-expanded") == "false" && text("#{more} [data-slot='astryx-component-tab-list-tab-label-text']") == "More"
end
click more
expect("a click opens the menu under its heading") do
  soon.call { attr(more, "aria-expanded") == "true" && visible?("[role='menu'].astryx-component-tab-list-menu[data-open]") }
end
expect("its rows are radio rows, none checked") do
  js(%((() => { const rows = document.querySelectorAll("[role='menu'].astryx-component-tab-list-menu[data-open] [role='menuitemradio']");
    return rows.length === 3 && Array.from(rows).every((row) => row.getAttribute("aria-checked") === "false"); })()))
end
click "[role='menu'].astryx-component-tab-list-menu[data-open] [role='menuitemradio'][data-value='reports']"
expect("a row selects Reports: the menu closes and the trigger shows it, selected") do
  soon.call do
    attr(more, "aria-expanded") == "false" && attr(more, "data-selected") == "true" &&
      text("#{more} [data-slot='astryx-component-tab-list-tab-label-text']") == "Reports" && selected.(menu) == ""
  end
end
expect("the change carries the row's value") { soon.call { changes.().end_with?(",reports") } }
click tab.(menu, "projects")
expect("a tab takes the selection back, and the trigger its own label") do
  soon.call do
    selected.(menu) == "projects" && attr(more, "data-selected").nil? &&
      text("#{more} [data-slot='astryx-component-tab-list-tab-label-text']") == "More"
  end
end
focus tab.(menu, "projects")
press "ArrowRight"
expect("ArrowRight reaches the menu's trigger") { soon.call { js("document.activeElement.hasAttribute('data-astryx-component-tab-list-menu')") } }

# Controlled: a press, or a menu row, only says what was asked for; the
# page moves the selection with a --value command or the value attribute,
# which say nothing.
controlled = "#astryx-component-tab-list-demo-controlled"
asked = "#{controlled} [data-astryx-component-tab-list-menu]"
asked_label = "#{asked} [data-slot='astryx-component-tab-list-tab-label-text']"
checked_rows = lambda do
  js(%((() => { const trigger = document.querySelector(#{asked.to_json}); const panel = document.getElementById(trigger.getAttribute("aria-controls"));
    return Array.from(panel.querySelectorAll("[role='menuitemradio'][aria-checked='true']")).map((row) => row.dataset.value).join(","); })()))
end
expect("a controlled strip starts on Overview, its value attribute saying so") do
  selected.(controlled) == "overview" && value_of.(controlled) == "overview" && attr(controlled, "data-community--astryx-component-tab-list-controlled-value") == "true"
end
js(%(void (() => { window.astryxTabListMoves = 0;
  new MutationObserver((records) => { window.astryxTabListMoves += records.length; })
    .observe(document.querySelector(#{controlled.to_json}), { subtree: true, attributes: true, attributeFilter: ["data-selected", "aria-current"] }); })()))
click tab.(controlled, "activity")
expect("a press on Activity says so with its value") { soon.call { changes.().end_with?(",activity") } }
expect("and Overview stays selected, never moving for a moment") do
  stays.call { selected.(controlled) == "overview" && attr(tab.(controlled, "overview"), "aria-current") == "true" && value_of.(controlled) == "overview" } &&
    js("window.astryxTabListMoves") == 0
end
click asked
expect("its menu opens") { soon.call { attr(asked, "aria-expanded") == "true" && visible?("[role='menu'].astryx-component-tab-list-menu[data-open]") } }
click "[role='menu'].astryx-component-tab-list-menu[data-open] [role='menuitemradio'][data-value='files']"
expect("choosing Files says so and closes the menu") { soon.call { changes.().end_with?(",files") && attr(asked, "aria-expanded") == "false" } }
expect("the trigger keeps its own label, no row stays checked, and Overview stays selected") do
  stays.call { attr(asked, "data-selected").nil? && text(asked_label) == "More" && checked_rows.() == "" && selected.(controlled) == "overview" }
end
asked_so_far = changes.()
click text: "See all files"
expect("the page's See all files selects the menu's Files: the trigger shows it, its row is checked") do
  soon.call do
    attr(asked, "data-selected") == "true" && text(asked_label) == "Files" && checked_rows.() == "files" &&
      selected.(controlled) == "" && value_of.(controlled) == "files"
  end
end
expect("setting the value dispatches nothing") { stays.call { changes.() == asked_so_far } }
click asked
expect("the menu opens again") { soon.call { attr(asked, "aria-expanded") == "true" && visible?("[role='menu'].astryx-component-tab-list-menu[data-open]") } }
click "[role='menu'].astryx-component-tab-list-menu[data-open] [role='menuitemradio'][data-value='members']"
expect("choosing Members says so") { soon.call { changes.().end_with?(",members") && attr(asked, "aria-expanded") == "false" } }
expect("and Files stays chosen, its row checked again") do
  stays.call { text(asked_label) == "Files" && checked_rows.() == "files" && value_of.(controlled) == "files" }
end
asked_so_far = changes.()
click text: "Show activity"
expect("Show activity moves the selection to the Activity tab, which takes the Tab stop") do
  soon.call do
    selected.(controlled) == "activity" && attr(tab.(controlled, "activity"), "aria-current") == "true" &&
      attr(tab.(controlled, "activity"), "tabindex") == "0" && attr(asked, "data-selected").nil? && text(asked_label) == "More"
  end
end
js(%(void document.querySelector(#{controlled.to_json}).setAttribute("data-community--astryx-component-tab-list-value-value", "overview")))
expect("writing the value attribute moves it back to Overview") { soon.call { selected.(controlled) == "overview" && attr(tab.(controlled, "activity"), "aria-current").nil? } }
expect("neither the command nor the attribute dispatches a change") { stays.call { changes.() == asked_so_far } }

bleed = "#astryx-component-tab-list-demo-bleed"
expect("full bleed reaches the card's edges, its first label on the card's 16px content edge") do
  js(%((() => { const card = document.querySelector("#astryx-component-tab-list-demo-card").getBoundingClientRect();
    const nav = document.querySelector(#{bleed.to_json}).getBoundingClientRect();
    const label = document.querySelector(#{"#{bleed} [data-value='overview'] [data-slot='astryx-component-tab-list-tab-label-text']".to_json}).getBoundingClientRect();
    return Math.abs(nav.left - card.left) <= 1 && Math.abs(nav.right - card.right) <= 1 && Math.abs(label.left - card.left - 16) <= 1; })()))
end

scroll = "#astryx-component-tab-list-demo-scroll"
strip = "#{scroll} [data-slot='astryx-component-tab-list-strip']"
expect("the narrow strip scrolls inside its frame, never past it") do
  js(%((() => { const strip = document.querySelector(#{strip.to_json}); const nav = document.querySelector(#{scroll.to_json});
    return strip.scrollWidth > strip.clientWidth + 1 && nav.getBoundingClientRect().right <= nav.parentElement.getBoundingClientRect().right + 1; })()))
end
expect("it starts with the selected Insights tab in view, clear of the 32px fades") do
  soon.call do
    js(%((() => { const strip = document.querySelector(#{strip.to_json}).getBoundingClientRect();
      const box = document.querySelector(#{tab.(scroll, 'insights').to_json}).getBoundingClientRect();
      return box.left >= strip.left + 31 && box.right <= strip.right - 31; })()))
  end
end
expect("the edge that hides tabs fades, and its arrow shows") do
  soon.call do
    attr(strip, "data-overflow-start") == "" && js(%(!document.querySelector(#{"#{scroll} [data-slot='astryx-component-tab-list-scroll-start']".to_json}).hidden))
  end
end
expect("the arrows are out of the tab order and hidden from assistive technology") do
  attr("#{scroll} [data-slot='astryx-component-tab-list-scroll-start']", "tabindex") == "-1" &&
    attr("#{scroll} [data-slot='astryx-component-tab-list-scroll-start']", "aria-hidden") == "true"
end
js(%(void (window.astryxTabListStart = document.querySelector(#{strip.to_json}).scrollLeft)))
click "#{scroll} [data-slot='astryx-component-tab-list-scroll-start']"
expect("the start arrow scrolls back") do
  soon.call { js(%(document.querySelector(#{strip.to_json}).scrollLeft < window.astryxTabListStart - 20)) }
end
shot "scrolled"
