# frozen_string_literal: true

# The keys are held by what the browser computes: 20px high, a 2px ink border,
# a 5px corner, bold 12px words on the card, and no shadow. Inside the open
# tooltip the key takes the main fill with black words. Every delayed state is
# polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.fontWeight], gap: style.columnGap,
        select: style.userSelect, events: style.pointerEvents
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-kbd").append(probe);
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

key = "kbd[data-slot='kbd']"
trigger = "#neobrutalism-kbd-save"
ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")

expect("a key is 20px high with a 2px ink border and a 5px corner on the card, bold 12px, no shadow") do
  now = look.call(key)
  now["height"] == 20 && now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["background"] == card && now["color"] == ink &&
    now["font"] == %w[12px 700] && now["shadow"] == "none" && now["padding"] == "0px 4px" && now["select"] == "none"
end
expect("an icon key is at least 20px wide and a group keeps its keys 4px apart") do
  icon = look.call("kbd[data-slot='kbd']:has(svg)")
  group = look.call("kbd[data-slot='kbd-group']")
  icon["width"] >= 20 && icon["height"] == 20 && group["gap"] == "4px" &&
    js("getComputedStyle(document.querySelector(\"kbd[data-slot='kbd'] svg\")).width") == "12px"
end

js(%((document.querySelector(#{trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
focus trigger
expect("keyboard focus opens the tooltip") do
  poll.call { js(%(!!document.querySelector('[data-slot="tooltip-content"]:not([data-closed])') && document.querySelector('[data-slot="tooltip-content"]').offsetParent !== null)) }
end
tip = '[data-slot="tooltip-content"] kbd[data-slot="kbd"]'
main = token.call("background-color", "var(--neobrutalism-main, hsl(217 100% 66%))")
expect("inside the tooltip the key is the main fill with black words and a 30% black border") do
  poll.call do
    now = look.call(tip)
    now["background"] == main && now["color"] == token.call("color", "oklch(0% 0 0)") &&
      now["height"] == 20 && now["widths"] == %w[2px 2px 2px 2px] && now["corners"].uniq == [ "5px" ] &&
      now["colors"].uniq.size == 1 && now["colors"][0] != ink
  end
end
press "Escape"
expect("Escape closes the tooltip and focus stays on the trigger") do
  poll.call { !visible?(text: "Save Changes") && js("document.activeElement === document.querySelector(#{trigger.to_json})") }
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the ink and the surface follow the theme, and the key keeps its look") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(key)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == token.call("background-color", "var(--card)")
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
