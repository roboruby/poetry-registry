# frozen_string_literal: true

# A list is a <ul role=list> named by its header, an <ol> with start: for
# a counted style. Its rows are the item's <li> rows: Tab reaches a button
# row, Enter and a click on its text click its button, a disabled row does
# nothing, and a link row follows its address. A task's checkbox is read
# only. Each edge puts the row's first content and its fill where the
# original does against the card's padding.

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
box = ->(selector) { js(%((() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.right]; })())) }
action = ->(row) { "#{row} [data-slot='astryx-component-item-action']" }

settings = "#astryx-component-list-settings"
expect("a list with a header is a <ul role=list> named by it") do
  js(%((() => { const list = document.querySelector(#{settings.to_json}); const header = document.getElementById(list.getAttribute("aria-labelledby"));
    return [list.tagName, list.getAttribute("role"), header && header.textContent.trim()].join("|") })())) == "UL|list|Settings"
end
expect("its rows are the item's <li> rows, ruled apart") do
  js(%((() => { const rows = [...document.querySelectorAll(#{"#{settings} > li".to_json})];
    return rows.length === 4 && rows.every((row) => row.dataset.slot === "astryx-component-item") &&
      getComputedStyle(rows[0]).borderBottomWidth === "1px" && getComputedStyle(rows[3]).borderBottomWidth === "0px" })()))
end

# Counted on the document, so a visit that redraws the page keeps counting.
js(%(void (() => { window.astryxListClicks = {};
  document.addEventListener("click", (event) => { const button = event.target.closest("button[data-setting]"); if (!button) return;
    window.astryxListClicks[button.dataset.setting] = (window.astryxListClicks[button.dataset.setting] || 0) + 1; }); })()))
clicks = ->(name) { js("window.astryxListClicks[#{name.to_json}] || 0") }

row = "#astryx-component-list-notifications"
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-list-probe-before"; before.textContent = "Before";
  const list = document.querySelector(#{settings.to_json}); list.parentElement.insertBefore(before, list); before.focus(); })()))
press "Tab"
expect("Tab reaches the first row's button") { soon.call { js("document.activeElement.matches(#{action.(row).to_json})") } }
press "Enter"
expect("Enter clicks it") { soon.call { clicks.("notifications") == 1 } }
js(%(void document.getElementById("astryx-component-list-probe-before").remove()))

click "#{settings} > li:nth-child(2) [data-slot='astryx-component-item-description']"
expect("a click on a row's description clicks the row's button") { soon.call { clicks.("privacy") == 1 } }

disabled = "#astryx-component-list-disabled"
expect("a disabled row keeps its button, marked disabled") { attr(action.(disabled), "aria-disabled") == "true" }
click disabled
js(%(void document.querySelector(#{action.(disabled).to_json}).click()))
expect("and clicking it does nothing") { stays.call { clicks.("archived").zero? } }
expect("a selected row carries aria-current on its button") { attr(action.("#astryx-component-list-selected"), "aria-current") == "true" }

js(%(void history.replaceState(null, "", location.pathname + location.search)))
click "#astryx-component-list-outset-first [data-slot='astryx-component-item-description']"
expect("a link row follows its address") { soon.call { js("location.hash") == "#astryx-component-list-card-outset" } }

tasks = "#astryx-component-list-tasks"
expect("a rich heading names its list") do
  js(%((() => { const list = document.querySelector(#{tasks.to_json}); const header = document.getElementById(list.getAttribute("aria-labelledby"));
    return header && header.textContent.trim() })())) == "Release checklist"
end
checked = "#{tasks} > li:nth-child(1) [role='checkbox']"
open = "#{tasks} > li:nth-child(2) [role='checkbox']"
expect("a task row draws a read-only checkbox in its marker's place, named by its label") do
  js(%((() => { const box = document.querySelector(#{checked.to_json}); const label = document.querySelector(`label[for="${box.id}"]`);
    return [box.getAttribute("aria-checked"), box.getAttribute("aria-readonly"), label && label.textContent.trim(),
      box.closest('[data-slot="astryx-component-item-marker"]') !== null].join("|") })())) == "true|true|Write the release notes|true"
end
click checked
click open
expect("clicking the tasks changes neither") do
  stays.call { attr(checked, "aria-checked") == "true" && attr(open, "aria-checked") == "false" }
end
expect("a row without a task keeps the list's bullet") { count("#{tasks} > li:nth-child(3) [data-slot='astryx-component-list-marker'][data-marker='disc']") == 1 }

letters = "#astryx-component-list-letters"
expect("a letter count from 4 is an <ol start=4>") { js("document.querySelector(#{letters.to_json}).tagName") == "OL" && attr(letters, "start") == "4" }
expect("a bulleted list is a <ul>, its rows each with a disc") do
  js("document.querySelector('#astryx-component-list-disc').tagName") == "UL" &&
    count("#astryx-component-list-disc > li [data-marker='disc']") == 3
end

# Each edge against the card's 16px padding: where the header sits, where
# the row's first content sits, and how far its fill reaches.
edge = lambda do |name|
  header = box.("[data-slot='astryx-component-list-wrapper']:has(> #astryx-component-list-edge-#{name}) > [data-slot='astryx-component-list-header']")
  row = box.("#astryx-component-list-#{name}-first")
  media = box.("#astryx-component-list-#{name}-first > [data-slot='item-media']")
  card = box.("#astryx-component-list-card-#{name}")
  [ header[0], row[0], media[0], card[0] ]
end
near = ->(a, b) { (a - b).abs <= 1 }
padded = edge.(:padded)
expect("padded: the fill starts on the header's line, the content 8px in") { near.(padded[1], padded[0]) && near.(padded[2], padded[0] + 8) }
flush = edge.(:flush)
expect("flush: the fill and the content start on the header's line") { near.(flush[1], flush[0]) && near.(flush[2], flush[0]) }
outset = edge.(:outset)
expect("outset: the content on the header's line, the fill 8px past it") { near.(outset[2], outset[0]) && near.(outset[1], outset[0] - 8) }
bleed = edge.(:bleed)
expect("bleed: the content on the header's line, the fill at the card's edge") { near.(bleed[2], bleed[0]) && near.(bleed[1], bleed[3]) }
note("edges as header, row, first content and card left", { padded:, flush:, outset:, bleed: })
