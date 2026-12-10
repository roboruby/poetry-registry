# frozen_string_literal: true

# A link row is an <a> named by its label and described by its
# description; Tab reaches it and rings the row, a click on its text follows
# it, and the button at its end stays its own. A button row's whole surface
# clicks its button, while the close button in a tab stays its own. A
# disabled row keeps its tab stop and does nothing. Selection is
# aria-current on the row's link or button, or on a plain row. Hover tints a
# row; first_line centres a mark on the label's first line.
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
action = ->(row) { "#{row} [data-slot='astryx-component-item-action']" }
clear_hash = -> { js(%(void history.replaceState(null, "", location.pathname + location.search))) }

link_row = "#astryx-component-item-release-notes"
link = action.(link_row)
expect("a link row's action is an <a> with the row's address") do
  js("document.querySelector(#{link.to_json}).tagName") == "A" && attr(link, "href") == "#astryx-component-item-links"
end
expect("named by its label, described by its description") do
  js(%((() => { const a = document.querySelector(#{link.to_json}); const d = document.getElementById(a.getAttribute("aria-describedby"));
    return [a.textContent.trim(), a.getAttribute("aria-label"), d && d.textContent.trim()].join("|") })())) ==
    "Release notes||What changed in the latest version"
end

js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-item-probe-before"; before.textContent = "Before";
  const row = document.querySelector(#{link_row.to_json}); row.parentElement.insertBefore(before, row); before.focus(); })()))
press "Tab"
expect("Tab reaches the link") { js("document.activeElement.matches(#{link.to_json})") }
expect("keyboard focus rings the row, 2px and 3px outside it") do
  %w[outlineStyle outlineWidth outlineOffset].map { style.(link_row, it) } == %w[solid 2px 3px]
end
expect("the link draws no ring of its own") { style.(link, "outlineStyle") == "none" }
press "Tab"
expect("the next Tab reaches the share button at the row's end") { js("document.activeElement.id") == "astryx-component-item-share" }
js(%(void document.getElementById("astryx-component-item-probe-before").remove()))

# Counted on the document, so a visit that redraws the page keeps counting.
js(%(void (() => { window.astryxItemClicks = { share: 0, tabs: {}, close: 0 };
  document.addEventListener("click", (event) => {
    const button = event.target.closest("button"); if (!button) return;
    if (button.id === "astryx-component-item-share") window.astryxItemClicks.share += 1;
    if (button.dataset.tab) window.astryxItemClicks.tabs[button.dataset.tab] = (window.astryxItemClicks.tabs[button.dataset.tab] || 0) + 1;
    if ((button.getAttribute("aria-label") || "").startsWith("Close ")) window.astryxItemClicks.close += 1;
  }); })()))
clicks = ->(path) { js("window.astryxItemClicks#{path}") }

clear_hash.()
click "#{link_row} [data-slot='astryx-component-item-description']"
wait 0.3
expect("a click on the row's description follows the link") { js("location.hash") == "#astryx-component-item-links" }
clear_hash.()
click "#astryx-component-item-share"
wait 0.3
expect("a click on the share button is the button's, and the row does not follow") do
  clicks.(".share") == 1 && js("location.hash") == ""
end

hover "#astryx-component-item-tab-1"
wait 0.3
expect("hovering a tab shows its close button") do
  style.("#astryx-component-item-tab-1 [aria-label='Close Research notes']", "opacity") == "1"
end
click "#astryx-component-item-tab-1 [data-slot='item-media'] svg"
expect("a click on a tab's icon clicks the tab's button") { clicks.(%(.tabs["Research notes"])) == 1 }
click "#astryx-component-item-tab-1 [aria-label='Close Research notes']"
expect("its close button is its own: the tab's button does not run") do
  clicks.(".close") == 1 && clicks.(%(.tabs["Research notes"])) == 1
end
expect("the open tab carries aria-current on its button, not on the row") do
  attr(action.("#astryx-component-item-tab-0"), "aria-current") == "true" && attr("#astryx-component-item-tab-0", "aria-current").nil?
end

selected = "#astryx-component-item-selected"
expect("a selected button row carries aria-current on its button") { attr(action.(selected), "aria-current") == "true" }
expect("a selected plain row carries it on the row") { attr("#astryx-component-item-sync", "aria-current") == "true" }
expect("a plain row renders no link or button") { count("#astryx-component-item-sync [data-slot='astryx-component-item-action']").zero? }

showcase = "#astryx-component-item-showcase > [data-slot='astryx-component-item']"
rest = style.(showcase, "backgroundColor")
hover showcase
wait 0.2
expect("hover tints a button row") { style.(showcase, "backgroundColor") != rest }
hover selected
wait 0.2
expect("hover over a selected row lays the tint over its fill") { style.(selected, "backgroundImage").start_with?("linear-gradient") }

external = action.("#astryx-component-item-external")
expect("a new-tab link adds noopener and noreferrer") do
  attr(external, "target") == "_blank" && attr(external, "rel").split.sort == %w[noopener noreferrer]
end

disabled = "#astryx-component-item-disabled"
disabled_link = action.(disabled)
expect("a disabled link row is a link with no address") do
  attr(disabled_link, "href").nil? && attr(disabled_link, "role") == "link" && attr(disabled_link, "aria-disabled") == "true"
end
expect("it keeps its tab stop, its text at half strength") do
  attr(disabled_link, "tabindex") == "0" && style.("#{disabled} [data-slot='item-content']", "opacity") == "0.5"
end
clear_hash.()
click disabled
expect("a click on it does nothing") { js("location.hash") == "" }
focus disabled_link
expect("the keyboard still reaches it") { js("document.activeElement.matches(#{disabled_link.to_json})") }
press "Enter"
js(%(void document.querySelector(#{disabled_link.to_json}).click()))
expect("nor does Enter, nor a screen reader's click") { js("location.hash") == "" }

first_line = "#astryx-component-item-first-line"
expect("first_line centres the mark on the label's first line") do
  js(%((() => { const dot = document.querySelector(#{"#{first_line} [data-slot='item-media'] span".to_json}).getBoundingClientRect();
    const label = document.querySelector(#{"#{first_line} [data-slot='astryx-component-item-label']".to_json}).getBoundingClientRect();
    return Math.abs((dot.top + dot.height / 2) - (label.top + 10)) <= 1 && label.height >= 39 })()))
end
expect("a numbered row is a list item with its marker") do
  js(%((() => { const row = document.querySelector("#astryx-component-item-steps li"); return row.dataset.slot + "|" +
    row.querySelector('[data-slot="astryx-component-item-marker"]').textContent.trim() })())) == "astryx-component-item|1."
end
