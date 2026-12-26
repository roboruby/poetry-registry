# frozen_string_literal: true

# A token is 24px of 12/20 medium text in its colour, 20px and 28px in the
# other sizes. Its X button is named from the label; Tab reaches it, and
# pressing it dispatches the cancelable remove event: the token leaves and
# focus moves to the next token's X, and a cancelled event keeps it. A
# disabled token is at half strength, and its X stays a tab stop that does
# nothing. A token that acts shows a hover a plain one lacks, and is a
# button inside the token whose command runs from a click anywhere on it;
# a link token is an <a> with an href, a removable one keeps its X beside
# the link, never inside it, and a disabled one passes no click on.
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
box = ->(target) { js(%((() => { const b = document.querySelector(#{target.to_json}).getBoundingClientRect(); return [Math.round(b.width), Math.round(b.height)] })())) }
remove_of = ->(label) { %(button[aria-label="Remove #{label}"]) }
token_of = ->(label) { %([data-slot="astryx-component-token"]:has(#{remove_of.(label)})) }

showcase = '#astryx-component-token-showcase [data-slot="astryx-component-token"]'
expect("a token is 24px tall, 12/20 medium, with 8px inline padding") do
  box.(showcase)[1] == 24 && %w[fontSize lineHeight fontWeight paddingLeft].map { style.(showcase, _1) } == %w[12px 20px 500 8px]
end
expect("the showcase's X is named from its label") { count(remove_of.("Removable")) == 1 }
expect("the X is a 16px circle around a 12px glyph") do
  box.(remove_of.("Removable")) == [ 16, 16 ] && box.("#{remove_of.("Removable")} svg") == [ 12, 12 ]
end
expect("an icon before the label is 16px at a 1.5 stroke") do
  icon = '#astryx-component-token-showcase [data-slot="astryx-component-token"]:last-child svg'
  box.(icon) == [ 16, 16 ] && style.(icon, "strokeWidth") == "1.5px"
end
expect("the sizes are 20, 24 and 28px tall") do
  %w[Small Medium Large].map { box.(token_of.(_1))[1] } == [ 20, 24, 28 ]
end
expect("the label cuts what does not fit with an ellipsis") do
  style.('#astryx-component-token-showcase [data-slot="astryx-component-token-label"]', "textOverflow") == "ellipsis"
end

js(%(void (() => { window.astryxTokenRemoved = [];
  document.addEventListener("community--astryx-component-token:remove", (event) => {
    window.astryxTokenRemoved.push(event.detail.label);
    if (event.detail.label === "Team: Design") event.preventDefault();
  }); })()))
removed = -> { js("window.astryxTokenRemoved") }

js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-token-probe-before"; before.textContent = "Before";
  const filters = document.getElementById("astryx-component-token-filters"); filters.parentElement.insertBefore(before, filters); before.focus(); })()))
press "Tab"
expect("Tab reaches the first filter's X") { js("document.activeElement.getAttribute('aria-label')") == "Remove Status: Open" }
expect("its ring is 2px, 3px out") do
  %w[outlineStyle outlineWidth outlineOffset].map { style.(remove_of.("Status: Open"), _1) } == %w[solid 2px 3px]
end
js(%(void document.getElementById("astryx-component-token-probe-before").remove()))
press "Enter"
expect("Enter on the X dispatches remove with the label") { removed.() == [ "Status: Open" ] }
expect("and the token leaves") { count(remove_of.("Status: Open")).zero? }
expect("focus moves to the next filter's X") { js("document.activeElement.getAttribute('aria-label')") == "Remove Priority: High" }

click remove_of.("Team: Design")
expect("a cancelled remove keeps the token") { removed.().last == "Team: Design" && count(remove_of.("Team: Design")) == 1 }

workspace = remove_of.("Workspace: Acme")
expect("a disabled token is at half strength") { style.(token_of.("Workspace: Acme"), "opacity") == "0.5" }
expect("its X is a tab stop marked disabled") do
  attr(workspace, "aria-disabled") == "true" && js("document.querySelector(#{workspace.to_json}).disabled") == false
end
expect("and it carries its description") { attr(token_of.("Workspace: Acme"), "aria-description") == "Set by your administrator" }
focus workspace
press "Enter"
press " "
js(%(void document.querySelector(#{workspace.to_json}).click()))
expect("a disabled token's X does nothing on Enter, Space or a click") do
  removed.().none?("Workspace: Acme") && count(workspace) == 1
end

click remove_of.("Jordan Lee")
expect("a click on a recipient's X takes it away") { removed.().last == "Jordan Lee" && count(remove_of.("Jordan Lee")).zero? }

bug = "#astryx-component-token-bug"
control = %(#{bug} [data-slot="astryx-component-token-control"])
expect("a token that acts holds a button around its label") do
  js("document.querySelector(#{control.to_json}).tagName") == "BUTTON" && attr(control, "type") == "button" &&
    attr(control, "commandfor") == "astryx-component-token-details-bug"
end
hover '#astryx-component-token-showcase [data-slot="astryx-component-token"]'
wait 0.3
expect("a token that only shows has no hover") do
  style.('#astryx-component-token-showcase [data-slot="astryx-component-token"]', "backgroundImage") == "none"
end
hover bug
wait 0.3
expect("one that acts lays the hover overlay over its fill") { style.(bug, "backgroundImage").start_with?("linear-gradient") }
click bug
expect("a click on the token runs its command") { js(%(document.getElementById("astryx-component-token-details-bug").matches(":popover-open"))) }
press "Escape"
focus control
expect("keyboard focus on its button rings the whole token") do
  %w[outlineStyle outlineWidth outlineOffset].map { style.(bug, _1) } == %w[solid 2px 3px]
end
press "Enter"
expect("Enter runs it too") { js(%(document.getElementById("astryx-component-token-details-bug").matches(":popover-open"))) }
press "Escape"

release = '#astryx-component-token-links a[href="#release-notes"]'
expect("a link token is an <a> with its href, the whole token") do
  count(release) == 1 && js("document.querySelector(#{release.to_json}).matches('[data-slot=\"astryx-component-token\"]')")
end
review = token_of.("Design review")
expect("a removable link keeps its X beside the link, not inside it") do
  js(%((() => { const token = document.querySelector(#{review.to_json}); const link = token.querySelector("a[href]");
    return link.getAttribute("href") === "#design-review" && !link.querySelector("button") && link.parentElement === token })()))
end
js(%(void (() => { const token = document.querySelector(#{review.to_json}); const b = token.getBoundingClientRect();
  window.astryxTokenProbePoint = [b.left + 4, b.top + b.height / 2]; })()))
expect("a press at the token's edge lands on its link") do
  js(%((() => { const [x, y] = window.astryxTokenProbePoint; return document.elementFromPoint(x, y)?.closest("a")?.getAttribute("href") })())) == "#design-review"
end
old = '#astryx-component-token-links [aria-disabled="true"]'
expect("a disabled link has no href, the link role and a tab stop") do
  attr(old, "href").nil? && attr(old, "role") == "link" && attr(old, "tabindex") == "0"
end
js(%(void (() => { window.astryxTokenLinkClicks = 0;
  document.querySelector(#{old.to_json}).addEventListener("click", () => { window.astryxTokenLinkClicks += 1 }); })()))
focus old
press "Enter"
js(%(void document.querySelector(#{old.to_json}).click()))
expect("and a click on it reaches none of the host's listeners") { js("window.astryxTokenLinkClicks").zero? }
