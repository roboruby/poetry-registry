# frozen_string_literal: true

# The pill's states as the server renders them: hidden it is transparent,
# inert and skipped by Tab; shown it is a 32px circle named Scroll to
# bottom with the chevron in its middle; with a label it widens and the
# words are its name.
id = ->(state) { "#astryx-component-chat-layout-scroll-button-#{state}" }
pill = ->(state) { %(#{id.call(state)} > [data-slot="astryx-component-chat-layout-scroll-button-pill"]) }
button = ->(state) { %(#{pill.call(state)} > [data-slot="button"]) }
box = ->(selector) { js(%((() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.top, r.width, r.height]; })())) }
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json}))[#{property.to_json}])) }
words = ->(selector) { js(%(document.querySelector(#{selector.to_json}).innerText.replace(/\\s+/g, " ").trim())) }

expect("hidden, the pill is transparent, inert and collapsed") do
  !attr(id.call("hidden"), "inert").nil? && style.call(pill.call("hidden"), "opacity") == "0" &&
    style.call(pill.call("hidden"), "visibility") == "hidden" && attr(id.call("hidden"), "data-active") == "false"
end
expect("shown, the pill is a 32px circle on the popover fill with a shadow") do
  _, _, width, height = box.call(pill.call("visible"))
  width.round == 32 && height.round == 32 && style.call(pill.call("visible"), "borderRadius") == "9999px" &&
    style.call(pill.call("visible"), "boxShadow") != "none"
end
expect("collapsed, the button is named Scroll to bottom") { words.call(button.call("visible")) == "Scroll to bottom" }
expect("the 20px chevron sits in the middle of the circle") do
  left, top, width, height = box.call(pill.call("visible"))
  icon_left, icon_top, icon_width, = box.call(%(#{button.call("visible")} svg))
  icon_width.round == 20 && (icon_left + 10 - (left + width / 2)).abs < 0.6 && (icon_top + 10 - (top + height / 2)).abs < 0.6
end
expect("with a label it widens and the words are its name") do
  _, _, width, = box.call(pill.call("expanded"))
  words.call(button.call("expanded")) == "New messages" && width.between?(120, 170)
end
expect("the words start 32px in, past the chevron's 16px box, and end 12px short of the edge") do
  left, _, width, = box.call(pill.call("expanded"))
  words_left, _, words_width, = box.call(%(#{button.call("expanded")} [data-slot="astryx-component-chat-layout-scroll-button-label"]))
  (words_left - left - 32).abs < 0.6 && (left + width - words_left - words_width - 12).abs < 0.6
end
expect("a longer label stays within 200px") { box.call(pill.call("replies"))[2] <= 200 }

js("document.activeElement?.blur()")
press "Tab"
expect("Tab skips the hidden pill and lands on the shown one") { active.include?("Scroll to bottom") }
expect("keyboard focus rings the pill, which would clip the button's own ring") do
  style.call(pill.call("visible"), "outlineStyle") == "solid" && style.call(pill.call("visible"), "outlineWidth") == "2px"
end
