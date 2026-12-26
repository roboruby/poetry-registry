# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the pointer
# and the keyboard: a pressed toggle is the main blue with black text, a 2px
# ink border, 5px corners, no shadow and 40px high; a click unpresses it and a
# second presses it again; Space presses the focused one and its focus outline
# is 2px solid ink, 2px off; a hover changes no fill; the sizes are 36, 40 and
# 44px with 12px across; a disabled toggle takes no press and is at half
# strength; in dark the unpressed fill is the dark card and the border the
# light ink while the pressed fill stays blue with black text.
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
        padding: [style.paddingLeft, style.paddingRight], font: [style.fontSize, style.fontWeight],
        opacity: style.opacity, pressed: element.getAttribute("aria-pressed"),
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-toggle").append(probe);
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
scroll = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end

main = "#neobrutalism-toggle-default"
text = "#neobrutalism-toggle-text"
ink = token.call("color", "var(--foreground)")
card = token.call("color", "var(--card)")
blue = "rgb(82, 148, 255)"
black = token.call("color", "oklch(0% 0 0)")

scroll.call(main)
pressed = look.call(main)
expect("the pressed default toggle is the main blue with black text") do
  pressed["background"] == blue && pressed["color"] == black && pressed["pressed"] == "true"
end
expect("it has a 2px ink border, 5px corners, no shadow, 40px high, bold 14px type") do
  pressed["widths"] == [ "2px" ] * 4 && pressed["colors"] == [ ink ] * 4 && pressed["corners"] == [ "5px" ] * 4 &&
    pressed["shadow"] == "none" && pressed["height"] == 40 && pressed["font"] == [ "14px", "700" ]
end

click main
expect("a click unpresses it to the card fill") do
  poll.call { (now = look.call(main)) && now["pressed"] == "false" && now["background"] == card && now["color"] == ink }
end
click main
expect("a second click presses it again") do
  poll.call { (now = look.call(main)) && now["pressed"] == "true" && now["background"] == blue }
end

# Keyboard on the With Text toggle.
scroll.call(text)
focus text
press "Space"
expect("Space presses the focused With Text toggle") do
  poll.call { (now = look.call(text)) && now["pressed"] == "true" && now["background"] == blue }
end
press "Space"
expect("and Space releases it") { poll.call { look.call(text)["pressed"] == "false" } }
expect("its focus outline is 2px solid ink, 2px off") do
  poll.call do
    now = look.call(text)
    js("document.activeElement === document.querySelector(#{text.to_json})") && now["outline"] == [ "solid", "2px", "2px", ink ] && now["shadow"] == "none"
  end
end
js(%((document.activeElement.blur(), true)))

# Hover changes nothing.
hover text
wait 0.3
expect("hovering an unpressed toggle leaves its fill the card's") do
  poll.call { (now = look.call(text)) && now["background"] == card && now["color"] == ink }
end
expect("and a hovered pressed toggle stays blue") do
  hover main
  poll.call { look.call(main)["background"] == blue }
end

# Sizes.
small = look.call("#neobrutalism-toggle-sm")
medium = look.call("#neobrutalism-toggle-md")
large = look.call("#neobrutalism-toggle-lg")
expect("the sizes are 36, 40 and 44px high") do
  [ small["height"], medium["height"], large["height"] ] == [ 36, 40, 44 ]
end
expect("the default size is 12px across and bold, the small 10px and the large 16px") do
  medium["padding"] == [ "12px", "12px" ] && small["padding"] == [ "10px", "10px" ] && large["padding"] == [ "16px", "16px" ] &&
    small["font"][0] == "12.8px" && medium["widths"] == [ "2px" ] * 4
end
icon = look.call("#neobrutalism-toggle-bold")
expect("an icon first leaves the padding at 12px") { icon["padding"] == [ "12px", "12px" ] }

# Disabled.
disabled = look.call("#neobrutalism-toggle-disabled")
expect("a disabled toggle is at half strength") { disabled["opacity"] == "0.5" && disabled["pressed"] == "false" }
click "#neobrutalism-toggle-disabled"
wait 0.3
expect("a click leaves it unpressed") { look.call("#neobrutalism-toggle-disabled")["pressed"] == "false" }

# Dark.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the unpressed fill is the dark card and the border the light ink") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("color", "var(--card)")
    now = look.call(text)
    dark_ink != ink && now["background"] == dark_card && now["colors"] == [ dark_ink ] * 4
  end
end
expect("and the pressed fill is still the main blue with black text") do
  now = look.call(main)
  now["background"] == blue && now["color"] == black
end
js(%((document.documentElement.classList.remove("dark"), true)))
