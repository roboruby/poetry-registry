# frozen_string_literal: true

# The restyle is held by what the browser computes: a select is 40px high with
# a 2px ink border, a 5px corner, the card's surface and no native arrow; Tab
# draws the 2px ink ring 2px off it; choosing Banana changes its value; the
# disabled one is dimmed to half strength and cannot be changed. Every state
# that follows an event is polled to a deadline.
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
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        appearance: style.appearance, opacity: style.opacity, cursor: style.cursor,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor, style.outlineOffset]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-native-select").append(probe);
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

default = "#neobrutalism-native-select-default"
disabled = "#neobrutalism-native-select-disabled"
ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")

expect("the select is 40px high on the card's surface with a 2px ink border and a 5px corner, no native arrow") do
  now = look.call(default)
  now["height"] == 40 && now["background"] == card && now["color"] == ink && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["appearance"] == "none" && now["shadow"] == "none"
end
expect("its type is 14px on 20px at weight 500 with 8px 36px 8px 12px of padding") do
  now = look.call(default)
  now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "8px 36px 8px 12px"
end
expect("the chevron is 16px, 12px from the right edge and centred") do
  js(<<~JS)
    (() => {
      const box = document.querySelector(#{default.to_json}).getBoundingClientRect();
      const icon = document.querySelector(#{default.to_json}).parentElement.querySelector('[data-slot="native-select-icon"]').getBoundingClientRect();
      return icon.width === 16 && icon.height === 16 && Math.abs(box.right - icon.right - 12) < 0.5 &&
        Math.abs((box.top + box.height / 2) - (icon.top + icon.height / 2)) < 0.5;
    })()
  JS
end

js(%((document.querySelector(#{default.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.3
press "Tab"
expect("Tab focuses the first select and draws a 2px ink ring 2px off it") do
  poll.call do
    now = look.call(default)
    js("document.activeElement === document.querySelector(#{default.to_json})") &&
      now["outline"] == [ "solid", "2px", ink, "2px" ]
  end
end
js(%((document.activeElement.blur(), true)))

js(%((() => { const select = document.querySelector(#{default.to_json}); select.value = "banana"; select.dispatchEvent(new Event("change", { bubbles: true })); })(), true))
expect("choosing Banana by value changes the select's value") do
  poll.call { value(default) == "banana" }
end

expect("the disabled select's wrapper is at half strength and the select is disabled with a not-allowed cursor") do
  now = look.call(disabled)
  wrapper = js(%(getComputedStyle(document.querySelector(#{disabled.to_json}).parentElement).opacity))
  wrapper.to_f == 0.5 && js(%(document.querySelector(#{disabled.to_json}).disabled)) == true && now["cursor"] == "not-allowed"
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border and the chevron are the page's light text colour on the dark card") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    now = look.call(default)
    icon = js(%(getComputedStyle(document.querySelector(#{default.to_json}).parentElement.querySelector('[data-slot="native-select-icon"]')).color))
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == dark_card && icon == dark_ink
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
