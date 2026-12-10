# frozen_string_literal: true

# The groups the demo shows: the group is a named group; avatars overlap by
# a quarter of the size and the first stays inside the group; the +N names
# the hidden count and shows other text; the group's size beats an avatar's
# own; the interactive group is one Tab stop the arrow keys move along, and
# a static group is neither a stop nor described.
box = lambda do |selector, nth = 0|
  js(%((() => { const b = document.querySelectorAll(#{selector.to_json})[#{nth}].getBoundingClientRect();
    return [b.left, b.top, b.width, b.height].map((n) => Math.round(n * 100) / 100) })()))
end
focused_name = -> { js(%(document.activeElement.getAttribute("aria-label"))) }

expect("the group is a named group") do
  attr("#astryx-component-avatar-group-photos", "role") == "group" && attr("#astryx-component-avatar-group-photos", "aria-label") == "Team members"
end
expect("a group with no label is named Avatars") { attr("#astryx-component-avatar-group-initials", "aria-label") == "Avatars" }

faces = "#astryx-component-avatar-group-initials > .astryx-component-avatar"
first = box.(faces, 0)
second = box.(faces, 1)
group = box.("#astryx-component-avatar-group-initials")
# lg is 48px with a 2px ring each side, overlapped by 12px
expect("the avatar wears the group's size and ring") { first[2] == 52 }
expect("avatars overlap by a quarter of the size") { (second[0] - first[0] - (52 - 12)).abs < 0.6 }
expect("the first avatar stays inside the group") { first[0] >= group[0] - 0.01 }

big = box.("#astryx-component-avatar-group-rounded > .astryx-component-avatar", 0)
expect("a size given to one avatar is overridden by the group's") { big[2] == 36 + 4 }

overflow = "#astryx-component-avatar-group-initials-overflow .astryx-component-avatar-group-overflow"
expect("the +N names the hidden count") do
  attr(overflow, "aria-label") == "2 more" && attr(overflow, "role") == "img" && text(overflow) == "+2"
end
expect("a short count is a circle the avatar's size") { box.(overflow)[2, 2] == [ 52, 52 ] }
custom = "#astryx-component-avatar-group-custom .astryx-component-avatar-group-overflow"
expect("custom text shows while the name keeps the count") { text(custom) == "12+" && attr(custom, "aria-label") == "12 more" }
wide = js(%(Array.from(document.querySelectorAll(".astryx-component-avatar-group-overflow"), (e) => [e.textContent.trim(), e.getBoundingClientRect().width]).find((r) => r[0] === "+4912")[1]))
expect("a long count grows into a pill") { wide > 52 }
expect("a static group has no hint and no tab stop") do
  js(%(document.querySelector("#astryx-component-avatar-group-static").hasAttribute("aria-describedby"))) == false &&
    js(%(document.querySelectorAll("#astryx-component-avatar-group-static [tabindex]").length)) == 0
end

interactive = "#astryx-component-avatar-group-interactive"
items = "#{interactive} [data-astryx-component-avatar-item]"
stops = -> { js(%(Array.from(document.querySelectorAll(#{items.to_json}), (e) => e.getAttribute("tabindex")))) }
hint_id = attr(interactive, "aria-describedby")
expect("an interactive group is described by its keyboard hint") do
  js(%(document.getElementById(#{hint_id.to_s.to_json}).textContent.trim())) == "Use arrow keys to move between avatars"
end
expect("one stop, on the first item") { stops.call == %w[0 -1 -1 -1] }

js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-avatar-group-probe-before"; before.textContent = "Before";
  const after = document.createElement("button"); after.id = "astryx-component-avatar-group-probe-after"; after.textContent = "After";
  const group = document.querySelector(#{interactive.to_json}); group.before(before); group.after(after); before.focus(); })()))
press "Tab"
expect("Tab lands on the first link") { focused_name.call == "Alex Daniels" }
press "ArrowRight"
expect("ArrowRight moves focus and the stop") { focused_name.call == "Ann Smith" && stops.call == %w[-1 0 -1 -1] }
press "End"
expect("End goes to the overflow button") { focused_name.call == "15 more" }
press "ArrowRight"
expect("it wraps to the first") { focused_name.call == "Alex Daniels" }
press "ArrowLeft"
expect("and back to the last") { focused_name.call == "15 more" }
press "Tab"
expect("a second Tab leaves the group") { js(%(document.activeElement.id)) == "astryx-component-avatar-group-probe-after" }
expect("the stop stays on the item last reached") { stops.call == %w[-1 -1 -1 0] }
focus "#{interactive} button"
press "Enter"
wait 0.3
expect("the overflow button acts") { js(%(document.getElementById("astryx-component-avatar-group-members").matches(":popover-open"))) == true }
