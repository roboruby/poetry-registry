# frozen_string_literal: true

# The restyle is held by what the browser computes. Clicking Open popover
# opens a panel that Poetry has moved to body and that carries the class:
# the page tint, a 2px ink border, 5px corners, no shadow, 16px of padding,
# 320px wide, with its first input focused and wearing the input restyle.
# Escape closes it and focus returns to the trigger. In Align the End
# panel's right edge lines up with its trigger's. Every state that follows
# an event is polled to a deadline.
look = lambda do |expression|
  js(<<~JS)
    (() => {
      const element = #{expression};
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height, right: box.right,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, gap: style.rowGap, font: [style.fontSize, style.lineHeight, style.fontWeight],
        parent: element.parentElement && element.parentElement.tagName
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-popover").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

open_panels = %(Array.from(document.querySelectorAll('[data-slot="popover-content"]')).filter((panel) => !panel.hidden && panel.hasAttribute("data-open")))
open_count = -> { js("#{open_panels}.length") }
trigger_for = ->(text) { %(Array.from(document.querySelectorAll('[data-slot="popover-trigger"]')).find((button) => button.textContent.trim() === #{text.to_json})) }

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")

expect("every panel is closed at rest") { open_count.call.zero? }

# Default.
js(%(#{trigger_for.call("Open popover")}.scrollIntoView({ block: "center" })))
wait 0.2
js(%(#{trigger_for.call("Open popover")}.focus()))
js(%(#{trigger_for.call("Open popover")}.click()))
expect("clicking Open popover opens one panel") { poll.call { open_count.call == 1 } }
wait 0.4
panel = look.call("#{open_panels}[0]")
expect("the open panel sits on body and carries the class") do
  panel["parent"] == "BODY" && js(%(#{open_panels}[0].classList.contains("neobrutalism-popover")))
end
expect("the panel is the page tint") { panel["background"] == tint }
expect("its border is 2px ink on every side") { panel["widths"] == [ "2px" ] * 4 && panel["colors"].uniq == [ ink ] }
expect("its corners are 5px") { panel["corners"] == [ "5px" ] * 4 }
expect("it has no shadow") { panel["shadow"] == "none" }
expect("it pads 16px with a 16px gap") { panel["padding"] == "16px" && panel["gap"] == "16px" }
expect("it is 320px wide") { panel["width"] == 320 }
expect("its words are 16px on 24px at weight 500 in the page's text") { panel["font"] == [ "16px", "24px", "500" ] && panel["color"] == ink }
trigger_box = js(%(#{trigger_for.call("Open popover")}.getBoundingClientRect().toJSON()))
expect("it opens 4px below the trigger") { (panel["y"] - (trigger_box["y"] + trigger_box["height"]) - 4).abs < 1 }
expect("it is centred on the trigger") { ((panel["x"] + panel["width"] / 2) - (trigger_box["x"] + trigger_box["width"] / 2)).abs < 1 }
expect("focus moved to the first input") { poll.call { js(%(document.activeElement === #{open_panels}[0].querySelector("input"))) } }
input = look.call(%(#{open_panels}[0].querySelectorAll("input")[1]))
expect("an input in it wears the input restyle: 2px ink border, 5px corners, 32px high") do
  input["widths"] == [ "2px" ] * 4 && input["colors"].uniq == [ ink ] && input["corners"] == [ "5px" ] * 4 && input["height"] == 32
end
label = look.call(%(#{open_panels}[0].querySelector("label")))
expect("a label in it is 14px bold") { label["font"][0] == "14px" && label["font"][2] == "700" }
press "Escape"
expect("Escape closes it") { poll.call { open_count.call.zero? } }
expect("focus returns to the trigger") { poll.call { js(%(document.activeElement === #{trigger_for.call("Open popover")})) } }

# Basic: header parts.
js(%(#{trigger_for.call("Open Popover")}.scrollIntoView({ block: "center" })))
wait 0.2
js(%(#{trigger_for.call("Open Popover")}.click()))
expect("Basic opens") { poll.call { open_count.call == 1 } }
wait 0.4
basic = look.call("#{open_panels}[0]")
expect("the Basic panel is 288px wide, aligned to its trigger's start") do
  basic["width"] == 288 &&
    (basic["x"] - js(%(#{trigger_for.call("Open Popover")}.getBoundingClientRect().left))).abs < 1
end
title = look.call(%(#{open_panels}[0].querySelector('[data-slot="popover-title"]')))
description = look.call(%(#{open_panels}[0].querySelector('[data-slot="popover-description"]')))
header = look.call(%(#{open_panels}[0].querySelector('[data-slot="popover-header"]')))
expect("the title is 16px bold") { title["font"][0] == "16px" && title["font"][2] == "700" }
expect("the description is 14px at weight 500 in the ink") { description["font"][0] == "14px" && description["font"][2] == "500" && description["color"] == ink }
expect("the header gap is 4px") { header["gap"] == "4px" }
press "Escape"
expect("Basic closes") { poll.call { open_count.call.zero? } }

# Align: the End panel lines up with its trigger's right edge.
js(%(#{trigger_for.call("End")}.scrollIntoView({ block: "center" })))
wait 0.2
js(%(#{trigger_for.call("End")}.click()))
expect("End opens") { poll.call { open_count.call == 1 } }
wait 0.4
ending = look.call("#{open_panels}[0]")
end_box = js(%(#{trigger_for.call("End")}.getBoundingClientRect().toJSON()))
expect("the End panel is 160px wide with its right edge on the trigger's") do
  ending["width"] == 160 && (ending["right"] - (end_box["x"] + end_box["width"])).abs < 1
end
press "Escape"
expect("End closes") { poll.call { open_count.call.zero? } }
js(%(#{trigger_for.call("Start")}.scrollIntoView({ block: "center" })))
wait 0.2
js(%(#{trigger_for.call("Start")}.click()))
expect("Start opens") { poll.call { open_count.call == 1 } }
wait 0.4
starting = look.call("#{open_panels}[0]")
start_box = js(%(#{trigger_for.call("Start")}.getBoundingClientRect().toJSON()))
expect("the Start panel's left edge is on the trigger's") { (starting["x"] - start_box["x"]).abs < 1 }
press "Escape"
expect("Start closes") { poll.call { open_count.call.zero? } }

# With Form: fields in the panel.
js(%(#{trigger_for.call("Open Popover")}.scrollIntoView({ block: "center" })))
js(%(Array.from(document.querySelectorAll('[data-slot="popover-trigger"]')).filter((button) => button.textContent.trim() === "Open Popover")[1].click()))
expect("With Form opens") { poll.call { open_count.call == 1 } }
wait 0.4
form = look.call("#{open_panels}[0]")
expect("the form panel is 256px wide") { form["width"] == 256 }
field_label = look.call(%(#{open_panels}[0].querySelector("label")))
expect("a field's label is 14px bold") { field_label["font"][0] == "14px" && field_label["font"][2] == "700" }
press "Escape"
expect("With Form closes") { poll.call { open_count.call.zero? } }
