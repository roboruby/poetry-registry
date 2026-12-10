# frozen_string_literal: true

# Hover underlines a link and moves its colour; Tab reaches it and draws the
# ring. An external link opens a new tab with the safe rel and a hidden
# note. A disabled link has no href, keeps its tab stop and does nothing on
# a click or Enter; a link with no destination is a button whose click
# runs, and a disabled one's never does. A tooltip opens on hover and on
# keyboard focus, and a clamped link shows its whole text when hovered.
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
showcase = "#astryx-component-link-showcase .astryx-component-link"

rest = style.(showcase, "color")
expect("at rest the link has no underline") { style.(showcase, "textDecorationLine") == "none" }
hover showcase
wait 0.3
expect("hover underlines it") { style.(showcase, "textDecorationLine") == "underline" }
expect("and moves its colour toward the foreground") { style.(showcase, "color") != rest }

js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-link-probe-before"; before.textContent = "Before";
  const link = document.querySelector(#{showcase.to_json}); link.parentElement.insertBefore(before, link); before.focus(); })()))
press "Tab"
expect("Tab reaches the link") { js("document.activeElement.matches(#{showcase.to_json})") }
expect("keyboard focus draws a 2px ring 3px out, with no shadow") do
  %w[outlineStyle outlineWidth outlineOffset boxShadow].map { style.(showcase, _1) } == %w[solid 2px 3px none]
end
js(%(void document.getElementById("astryx-component-link-probe-before").remove()))

terms = "#astryx-component-link-inline p:last-child .astryx-component-link"
expect("type: :inherit takes the large paragraph's size") { style.("#{terms} .astryx-component-text", "fontSize") == "17px" }

github = '#astryx-component-link-external a[href="https://github.com"]'
expect("an external link opens a new tab") { attr(github, "target") == "_blank" }
expect("with noopener and noreferrer") { attr(github, "rel").split.sort == %w[noopener noreferrer] }
expect("and tells a screen reader so, out of sight") do
  js(%((() => { const note = document.querySelector(#{github.to_json} + ' [data-slot="astryx-component-visually-hidden"]');
    return note.textContent === "(opens in new tab)" && note.getBoundingClientRect().width <= 1 })()))
end
expect("its icon is 12px at a 1.5 stroke") do
  js(%((() => { const icon = document.querySelector(#{github.to_json} + " svg"); const box = icon.getBoundingClientRect();
    return [box.width, box.height, getComputedStyle(icon).strokeWidth].join("|") })())) == "12|12|1.5px"
end

js(%(void (() => { window.astryxLinkClicks = {};
  for (const id of ["astryx-component-link-disabled", "astryx-component-link-action", "astryx-component-link-disabled-action"]) {
    window.astryxLinkClicks[id] = 0;
    document.getElementById(id).addEventListener("click", () => { window.astryxLinkClicks[id] += 1 });
  } })()))
clicks = ->(id) { js("window.astryxLinkClicks[#{"astryx-component-link-#{id}".to_json}]") }

disabled = "#astryx-component-link-disabled"
expect("a disabled link drops its href") { attr(disabled, "href").nil? }
expect("it is announced as a disabled link") { attr(disabled, "role") == "link" && attr(disabled, "aria-disabled") == "true" }
expect("it keeps its tab stop, at half strength") { attr(disabled, "tabindex") == "0" && style.(disabled, "opacity") == "0.5" }
hash = js("location.hash")
click disabled
expect("a pointer click on it does nothing") { clicks.("disabled").zero? && js("location.hash") == hash }
focus disabled
press "Enter"
js(%(void document.querySelector(#{disabled.to_json}).click()))
expect("nor does Enter, nor a screen reader's click") { clicks.("disabled").zero? && js("location.hash") == hash }

action = "#astryx-component-link-action"
expect("with no destination it is a button") { js("document.querySelector(#{action.to_json}).tagName") == "BUTTON" && attr(action, "type") == "button" }
expect("that looks like a link") { style.(action, "color") == rest && style.(action, "backgroundColor") == "rgba(0, 0, 0, 0)" }
click action
expect("its click runs") { clicks.("action") == 1 }
expect("here its command opens the shortcuts") { js(%(document.getElementById("astryx-component-link-shortcuts").matches(":popover-open"))) }
press "Escape"
focus action
press "Enter"
expect("Enter runs it too") { clicks.("action") == 2 }
press "Escape"

disabled_action = "#astryx-component-link-disabled-action"
expect("a disabled button stays a tab stop") { js("document.querySelector(#{disabled_action.to_json}).disabled") == false && attr(disabled_action, "aria-disabled") == "true" }
focus disabled_action
press "Enter"
press " "
js(%(void document.querySelector(#{disabled_action.to_json}).click()))
expect("and runs nothing on Enter, Space or a click") { clicks.("disabled-action").zero? }

tips = '#astryx-component-link-tooltips [data-slot="tooltip-trigger"]'
bubble = lambda do |nth|
  js(%((() => { const trigger = document.querySelectorAll(#{tips.to_json})[#{nth}];
    const bubble = document.getElementById(trigger.id.replace(/-trigger$/, "-content"));
    return bubble && bubble.hasAttribute("data-open") ? bubble.textContent.trim() : null })()))
end
expect("a link with a tooltip is still a link, inline in its row") { js("document.querySelector(#{tips.to_json}).tagName") == "A" }
hover tips
wait 0.6
expect("hovering it shows the tooltip") { bubble.(0) == "Configure your account settings" }
hover "#astryx-component-link-tooltips h3"
wait 0.6
expect("leaving it closes the tooltip") { bubble.(0).nil? }
focus tips, nth: 1
wait 0.3
expect("keyboard focus shows it at once") { bubble.(1) == "View and edit your profile" }
press "Escape"
wait 0.3
expect("Escape closes it") { bubble.(1).nil? }

clamped = "#astryx-component-link-clamped .astryx-component-link .astryx-component-text"
expect("a clamped link ends in an ellipsis inside its box") do
  style.(clamped, "textOverflow") == "ellipsis" &&
    js(%(document.querySelector("#astryx-component-link-clamped .astryx-component-link").getBoundingClientRect().width)) <= 224
end
hover clamped
wait 0.8
expect("hovering it shows the whole text") do
  js(%((() => { const text = document.querySelector(#{clamped.to_json}); const bubble = document.getElementById(text.id.replace(/-trigger$/, "-content"));
    return bubble && bubble.hasAttribute("data-open") ? bubble.textContent.trim() : null })())) == "Quarterly planning notes for the design systems team"
end
