# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. Hovering Default opens a panel of the card
# surface with a 2px ink border, 5px corners, no shadow, 6px by 12px of
# padding and no arrow, 4px above its trigger; moving away closes it. Left,
# Bottom and Right sit 4px from their trigger, focus opens Default and
# Escape closes it, the shortcut's key wears the main fill, hovering the
# span round the disabled button opens its panel, and the dark scheme turns
# the panel the dark card. Every state that follows an event is polled to a
# deadline, and each trigger is scrolled into view first, since a tooltip
# closes on any scroll.
look = lambda do |expression|
  js(<<~JS)
    (() => {
      const element = #{expression};
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        arrow: getComputedStyle(element.querySelector('[data-slot="tooltip-arrow"]')).display
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-tooltip").append(probe);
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

open_panels = %(Array.from(document.querySelectorAll('.neobrutalism-tooltip[data-slot="tooltip-content"]')).filter((panel) => !panel.hidden && panel.hasAttribute("data-open")))
open_count = -> { js("#{open_panels}.length") }
only_open = -> { js(%(#{open_panels}.length === 1 ? #{open_panels}[0].textContent.replace(/\\s+/g, " ").trim() : null)) }
trigger_of = ->(text) { %(Array.from(document.querySelectorAll('[data-slot="tooltip-trigger"]')).find((el) => el.textContent.trim().toLowerCase() === #{text.to_json}.toLowerCase())) }
scroll_to = lambda do |text|
  js(%((#{trigger_of.call(text)}.scrollIntoView({ block: "center" }), true)))
  wait 0.2
end
trigger_box = ->(text) { js(%(#{trigger_of.call(text)}.getBoundingClientRect().toJSON())) }
hover_over = lambda do |text|
  box = trigger_box.call(text)
  @page.mouse.move(x: box["x"] + box["width"] / 2, y: box["y"] + box["height"] / 2)
end
leave = -> { @page.mouse.move(x: 2, y: 2) }

card = token.call("background-color", "var(--card)")
ink = token.call("color", "var(--foreground)")

expect("every panel is closed at rest") { open_count.call.zero? }

# Default: the look, 4px above the trigger, closes when the pointer leaves.
scroll_to.call("Hover")
hover_over.call("Hover")
expect("hovering Default opens its panel") { poll.call { only_open.call == "Add to library" } }
wait 0.4
panel = look.call(open_panels + "[0]")
expect("the panel is the card surface") { panel["background"] == card }
expect("its border is 2px ink on every side") { panel["widths"] == [ "2px" ] * 4 && panel["colors"].uniq == [ ink ] }
expect("its corners are 5px") { panel["corners"] == [ "5px" ] * 4 }
expect("it has no shadow") { panel["shadow"] == "none" }
expect("it pads 6px by 12px") { panel["padding"] == "6px 12px" }
expect("its words are 14px on 20px at weight 500 in the page's text") { panel["font"] == [ "14px", "20px", "500" ] && panel["color"] == ink }
expect("it has no arrow") { panel["arrow"] == "none" }
box = trigger_box.call("Hover")
expect("it sits 4px above the trigger") { (box["y"] - (panel["y"] + panel["height"]) - 4).abs < 1 }
leave.call
expect("moving the pointer away closes it") { poll.call { open_count.call.zero? } }

# Keyboard: focus opens it, Escape closes it and focus stays.
scroll_to.call("Hover")
js(%(#{trigger_of.call("Hover")}.focus()))
expect("focusing Default opens its panel") { poll.call { only_open.call == "Add to library" } }
press "Escape"
expect("Escape closes it") { poll.call { open_count.call.zero? } }
expect("focus stays on the trigger") { js(%(document.activeElement === #{trigger_of.call("Hover")})) }
js(%(document.activeElement.blur()))
leave.call

# Sides: each panel sits 4px from its trigger on its own side.
%w[Left Bottom Right].each do |name|
  scroll_to.call(name)
  hover_over.call(name)
  expect("hovering #{name} opens a panel on the #{name.downcase} side") do
    poll.call { js(%(#{open_panels}.length === 1 && #{open_panels}[0].getAttribute("data-side") === #{name.downcase.to_json})) }
  end
  wait 0.4
  side = look.call(open_panels + "[0]")
  trigger = trigger_box.call(name)
  gap =
    case name
    when "Left" then trigger["x"] - (side["x"] + side["width"])
    when "Right" then side["x"] - (trigger["x"] + trigger["width"])
    else side["y"] - (trigger["y"] + trigger["height"])
    end
  expect("the #{name} panel is 4px from its trigger") { (gap - 4).abs < 1 }
  leave.call
  expect("leaving #{name} closes it") { poll.call { open_count.call.zero? } }
end

# With a keyboard shortcut: the key wears the main fill and black words.
js(%((document.querySelector('[data-slot="tooltip-trigger"][aria-label="Save"]').scrollIntoView({ block: "center" }), true)))
wait 0.2
js(%(document.querySelector('[data-slot="tooltip-trigger"][aria-label="Save"]').focus()))
expect("the Save button opens its panel with a key in it") { poll.call { only_open.call == "Save Changes S" } }
wait 0.4
key = js(%((() => { const s = getComputedStyle(#{open_panels}[0].querySelector('kbd[data-slot="kbd"]')); return { background: s.backgroundColor, color: s.color }; })()))
main = token.call("background-color", "hsl(217 100% 66%)")
expect("the key has the main fill and black words") { key["background"] == main && key["color"] == token.call("color", "oklch(0% 0 0)") }
press "Escape"
expect("Escape closes it") { poll.call { open_count.call.zero? } }
js(%(document.activeElement.blur()))
leave.call

# Disabled button: the span opens the panel on hover.
scroll_to.call("Disabled")
hover_over.call("Disabled")
expect("hovering the span opens the panel") { poll.call { only_open.call == "This feature is currently unavailable" } }
expect("the button inside is disabled") { js(%(#{trigger_of.call("Disabled")}.querySelector("button").disabled)) }
leave.call
expect("leaving closes it") { poll.call { open_count.call.zero? } }

# Dark: the panel turns the dark card with light ink.
js(%((document.documentElement.classList.add("dark"), true)))
wait 0.3
scroll_to.call("Hover")
hover_over.call("Hover")
expect("hovering Default opens its panel in the dark scheme") { poll.call { only_open.call == "Add to library" } }
wait 0.4
dark_card = token.call("background-color", "var(--card)")
dark_ink = token.call("color", "var(--foreground)")
dark = look.call(open_panels + "[0]")
expect("the dark panel is the dark card with light ink") do
  dark["background"] == dark_card && dark["colors"].uniq == [ dark_ink ] && dark_card != card && dark_ink != ink
end
js(%((document.documentElement.classList.remove("dark"), true)))
