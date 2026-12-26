# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. Hovering the Default trigger opens a card of
# the page tint with a 2px ink border, 5px corners, no shadow, 16px of
# padding and 256px of width; moving the pointer away closes it. The Basic
# link opens its card on focus and Escape closes it, and hovering Left
# opens a card on the left. Every state that follows an event is polled to
# a deadline.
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
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-hover-card").append(probe);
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

# The panel a trigger controls: the slot carrying the class, open, in the page.
open_panels = %(Array.from(document.querySelectorAll('.neobrutalism-hover-card[data-slot="hover-card-content"]')).filter((card) => !card.hidden && card.hasAttribute("data-open")))
open_count = -> { js("#{open_panels}.length") }
only_open = -> { js(%(#{open_panels}.length === 1 ? #{open_panels}[0].textContent.replace(/\\s+/g, " ").trim() : null)) }
scroll_to = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")

expect("every card is closed at rest") { open_count.call.zero? }

# Default: hover, the card opens with the original's look, leaving closes it.
scroll_to.call('a[href="#neobrutalism-hover-card-default"]')
hover 'a[href="#neobrutalism-hover-card-default"]'
expect("hovering Default opens its card") { poll.call { only_open.call == "The React Framework – created and maintained by @vercel." } }
wait 0.4
card = look.call(open_panels + "[0]")
expect("the card is the page tint") { card["background"] == tint }
expect("its border is 2px ink on every side") { card["widths"] == [ "2px" ] * 4 && card["colors"].uniq == [ ink ] }
expect("its corners are 5px") { card["corners"] == [ "5px" ] * 4 }
expect("it has no shadow") { card["shadow"] == "none" }
expect("it pads 16px and is 256px wide") { card["padding"] == "16px" && card["width"] == 256 }
expect("its words are 16px on 24px at weight 500 in the page's text") { card["font"] == [ "16px", "24px", "500" ] && card["color"] == ink }
trigger_box = js(%(document.querySelector('a[href="#neobrutalism-hover-card-default"]').getBoundingClientRect().toJSON()))
expect("it opens below the trigger, 4px off") { (card["y"] - (trigger_box["y"] + trigger_box["height"]) - 4).abs < 1 }
@page.mouse.move(x: 2, y: 2)
expect("moving the pointer away closes it") { poll.call { open_count.call.zero? } }

# Basic: focus opens its card, Escape closes it.
scroll_to.call('a[href="#neobrutalism-hover-card-basic"]')
focus 'a[href="#neobrutalism-hover-card-basic"]'
expect("focusing Hover Here opens its card") { poll.call { only_open.call.to_s.start_with?("@nextjs") } }
wait 0.4
basic = look.call(open_panels + "[0]")
expect("the Basic card is the same panel") { basic["widths"] == [ "2px" ] * 4 && basic["width"] == 256 && basic["background"] == tint }
expect("its date line is 12px") { js(%(getComputedStyle(#{open_panels}[0].querySelector(".text-xs")).fontSize)) == "12px" }
press "Escape"
expect("Escape closes it") { poll.call { open_count.call.zero? } }
expect("focus stays on the trigger") { js(%(document.activeElement === document.querySelector('a[href="#neobrutalism-hover-card-basic"]'))) }

# Sides: Left opens a card on the left.
scroll_to.call('a[href="#neobrutalism-hover-card-left"]')
hover 'a[href="#neobrutalism-hover-card-left"]'
expect("hovering Left opens a card whose side is left") do
  poll.call { js(%(#{open_panels}.length === 1 && #{open_panels}[0].getAttribute("data-side") === "left")) }
end
wait 0.4
left = look.call(open_panels + "[0]")
expect("the Left card is left of its trigger") do
  left["x"] + left["width"] <= js(%(document.querySelector('a[href="#neobrutalism-hover-card-left"]').getBoundingClientRect().left))
end
expect("it reads its side") { only_open.call == "Hover Card This hover card appears on the left side of the trigger." }
