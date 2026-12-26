# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by clicks:
# each item is a card of ink (2px on three sides, 1px below, 5px corners,
# the shadow 4px down and right), its trigger the main fill with black
# words in bold, 56px closed and 58px open under a 2px rule of ink, its
# chevron 20px and turned when open. Single mode opens one item and closes
# it again, multiple keeps several open, a disabled trigger opens nothing
# and fades while its frame keeps full ink, and the keyboard reaches and
# toggles every trigger. In dark the ink is the page's foreground and the
# fill and its words stay.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
item = ->(accordion, value) { %(#neobrutalism-accordion-#{accordion} [data-value="#{value}"]) }
trigger = ->(accordion, value) { %(#{item.call(accordion, value)} [data-slot="accordion-trigger"]) }
open = lambda do |accordion, value|
  js(<<~JS)
    (() => {
      const item = document.querySelector(#{item.call(accordion, value).to_json});
      const panel = item.querySelector('[data-slot="accordion-content"]');
      return item.hasAttribute("data-open") && !panel.hidden &&
        item.querySelector('[data-slot="accordion-trigger"]').getAttribute("aria-expanded") === "true";
    })()
  JS
end
closed = lambda do |accordion, value|
  js(<<~JS)
    (() => {
      const item = document.querySelector(#{item.call(accordion, value).to_json});
      return item.hasAttribute("data-closed") && item.querySelector('[data-slot="accordion-content"]').hidden;
    })()
  JS
end
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const icon = element.querySelector(':scope > [data-slot="accordion-trigger-icon"]');
      return {
        height: element.getBoundingClientRect().height, background: style.backgroundColor, color: style.color,
        size: style.fontSize, line: style.lineHeight, weight: style.fontWeight, padding: style.padding,
        radius: style.borderTopLeftRadius, top: style.borderTopWidth, bottom: style.borderBottomWidth,
        bottomColor: style.borderBottomColor, borderColor: style.borderTopColor, shadow: style.boxShadow,
        opacity: style.opacity, decoration: style.textDecorationLine,
        icon: icon && { width: icon.getBoundingClientRect().width, rotate: getComputedStyle(icon).rotate, translate: getComputedStyle(icon).translate, color: getComputedStyle(icon).color }
      };
    })()
  JS
end
# What a value resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-accordion").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")

# At rest: the first basic item open, the second closed.
expect("the basic accordion opens its first item on load") { open.call("basic", "item-1") && closed.call("basic", "item-2") }
opened = look.call(trigger.call("basic", "item-1"))
shut = look.call(trigger.call("basic", "item-2"))
expect("a trigger is the main fill with black words") { opened["background"] == main && opened["color"] == black }
expect("its words are 16px on a 24px line in bold, padded 16px all round") do
  opened.values_at("size", "line", "weight", "padding") == [ "16px", "24px", "700", "16px" ]
end
expect("a closed trigger is 56px tall with no border, square, not underlined") do
  shut["height"] == 56 && shut["top"] == "0px" && shut["bottom"] == "0px" && shut["radius"] == "0px" && shut["decoration"] == "none"
end
frame = look.call(item.call("basic", "item-1"))
expect("an open trigger is 58px tall over a 2px rule of the item's ink") do
  opened["height"] == 58 && opened["bottom"] == "2px" && opened["bottomColor"] == frame["borderColor"]
end
expect("the open chevron is 20px, black, level and turned half round; a closed one is not turned") do
  opened["icon"]["width"] == 20 && opened["icon"]["color"] == black && opened["icon"]["translate"] == "none" &&
    opened["icon"]["rotate"] == "180deg" && shut["icon"]["rotate"] != "180deg"
end
expect("an item is framed 2px on top and 1px below, with 5px corners and the 4px shadow in the same ink") do
  frame["top"] == "2px" && frame["bottom"] == "1px" && frame["radius"] == "5px" &&
    frame["shadow"] == "#{frame["borderColor"]} 4px 4px 0px 0px"
end
expect("the last item keeps its 1px foot") { look.call(item.call("basic", "item-3"))["bottom"] == "1px" }
panel = look.call(%(#{item.call("basic", "item-1")} [data-slot="accordion-content"]))
expect("the panel is the card surface with the foreground's words, 14px at weight 500, 5px corners below") do
  panel["background"] == token.call("background-color", "var(--card)") && panel["color"] == token.call("color", "var(--foreground)") &&
    panel["size"] == "14px" && panel["weight"] == "500" &&
    js(%(getComputedStyle(document.querySelector(#{%(#{item.call("basic", "item-1")} [data-slot="accordion-content"]).to_json})).borderBottomRightRadius)) == "5px"
end
expect("its words sit 16px inside") do
  js(%(getComputedStyle(document.querySelector(#{%(#{item.call("basic", "item-1")} [data-slot="accordion-content"] > div).to_json})).padding)) == "16px"
end

# Single mode: one item at a time, and the open one closes again.
click trigger.call("basic", "item-2")
expect("clicking a closed trigger opens its item and closes the other") do
  soon.call { open.call("basic", "item-2") && closed.call("basic", "item-1") }
end
click trigger.call("basic", "item-2")
expect("clicking the open trigger closes it") { soon.call { closed.call("basic", "item-2") } }
expect("a click draws no focus ring") { look.call(trigger.call("basic", "item-2"))["shadow"] == "none" }

# Multiple: a second item opens beside the first.
click trigger.call("multiple", "privacy")
expect("the multiple accordion keeps its first item open beside the one clicked") do
  soon.call { open.call("multiple", "privacy") && open.call("multiple", "notifications") }
end
click trigger.call("multiple", "notifications")
expect("and closes either alone") { soon.call { closed.call("multiple", "notifications") && open.call("multiple", "privacy") } }

# Disabled: the trigger fades and takes no click; the frame does not fade.
click trigger.call("disabled", "item-2")
wait 0.3
expect("clicking the disabled trigger opens nothing") { closed.call("disabled", "item-2") }
faded = look.call(trigger.call("disabled", "item-2"))
expect("the disabled trigger sits at half opacity") { faded["opacity"] == "0.5" }
expect("its item keeps the full ink frame and shadow") do
  disabled_frame = look.call(item.call("disabled", "item-2"))
  disabled_frame["opacity"] == "1" && disabled_frame["borderColor"] == frame["borderColor"] && disabled_frame["shadow"] == frame["shadow"]
end

# Keyboard: arrows move between triggers, Enter and Space toggle.
js(%(document.querySelector(#{trigger.call("disabled", "item-1").to_json}).scrollIntoView({ block: "center" }), true))
wait 0.1
focus trigger.call("disabled", "item-1")
press "ArrowDown"
expect("ArrowDown passes over the disabled trigger to the next") do
  soon.call { attr(":focus", "id")&.end_with?("disabled-item-3-trigger") }
end
expect("keyboard focus draws a 3px ring of ink inside the trigger") do
  soon.call { look.call(trigger.call("disabled", "item-3"))["shadow"] == "#{frame["borderColor"]} 0px 0px 0px 3px inset" }
end
press "Enter"
expect("Enter opens the focused item") { soon.call { open.call("disabled", "item-3") } }
press " "
expect("Space closes it again") { soon.call { closed.call("disabled", "item-3") } }
press "ArrowUp"
expect("ArrowUp moves back over the disabled trigger") do
  soon.call { attr(":focus", "id")&.end_with?("disabled-item-1-trigger") }
end
press " "
expect("Space opens the first") { soon.call { open.call("disabled", "item-1") } }
press "Enter"
expect("and Enter closes it") { soon.call { closed.call("disabled", "item-1") } }

# Dark: the ink turns to the page's foreground; the fill and its words stay.
js(%(document.documentElement.classList.add("dark"), true))
expect("in dark the item's frame is the page's foreground") do
  soon.call { look.call(item.call("basic", "item-1"))["borderColor"] == token.call("color", "var(--foreground)") }
end
expect("and the trigger stays the main fill with black words") do
  soon.call do
    dark = look.call(trigger.call("basic", "item-1"))
    dark["background"] == main && dark["color"] == black
  end
end
js(%(document.documentElement.classList.remove("dark"), true))
