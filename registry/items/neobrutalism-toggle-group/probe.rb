# frozen_string_literal: true

# The group restyle is held by what the browser computes as well as by the
# pointer and the keyboard: items sit 8px apart by default, a multiple group
# presses and unpresses items independently, a single group moves its press
# and its arrow keys move focus, spacing 0 joins the items into one run with
# a single 2px line at each join and 5px corners only at the ends, a
# vertical group stacks stretched items, a disabled group takes no press,
# and in dark the ink follows the page's text while a pressed item stays
# blue with black text. Every state that follows an event is polled to a
# deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: [style.paddingLeft, style.paddingRight], opacity: style.opacity,
        gap: style.columnGap, rowGap: style.rowGap, z: style.zIndex, position: style.position,
        pressed: element.getAttribute("aria-pressed"), checked: element.getAttribute("aria-checked")
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-toggle-group").append(probe);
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
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

bold = "#neobrutalism-toggle-group-bold"
italic = "#neobrutalism-toggle-group-italic"
underline = "#neobrutalism-toggle-group-underline"
all = "#neobrutalism-toggle-group-all"
missed = "#neobrutalism-toggle-group-missed"
archived = "#neobrutalism-toggle-group-archived"
left = "#neobrutalism-toggle-group-align-left"
center = "#neobrutalism-toggle-group-align-center"
right = "#neobrutalism-toggle-group-align-right"
v_bold = "#neobrutalism-toggle-group-vertical-bold"
v_italic = "#neobrutalism-toggle-group-vertical-italic"
v_underline = "#neobrutalism-toggle-group-vertical-underline"
disabled_bold = "#neobrutalism-toggle-group-disabled-bold"

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
blue = "rgb(82, 148, 255)"
black = token.call("color", "oklch(0% 0 0)")

# The default group: Bold pressed, 8px apart.
scroll.call(bold)
expect("Bold starts pressed with the main blue and black text") do
  now = look.call(bold)
  now["pressed"] == "true" && now["background"] == blue && now["color"] == black
end
expect("an unpressed item is the card's surface with a 2px ink border and 5px corners") do
  now = look.call(italic)
  now["pressed"] == "false" && now["background"] == card && now["color"] == ink &&
    now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"] == %w[5px 5px 5px 5px] &&
    now["shadow"] == "none"
end
expect("the items sit 8px apart and the group's gap is 8px") do
  first = look.call(bold)
  second = look.call(italic)
  third = look.call(underline)
  group = look.call("#neobrutalism-toggle-group-default")
  (second["x"] - (first["x"] + first["width"]) - 8).abs < 0.01 &&
    (third["x"] - (second["x"] + second["width"]) - 8).abs < 0.01 && group["gap"] == "8px" &&
    group["shadow"] == "none" && group["corners"].uniq == %w[5px]
end
click italic
expect("a click on Italic presses it and leaves Bold pressed") do
  poll.call { look.call(italic)["pressed"] == "true" && look.call(italic)["background"] == blue && look.call(bold)["pressed"] == "true" }
end
click italic
expect("a second click unpresses Italic") do
  poll.call { look.call(italic)["pressed"] == "false" && look.call(italic)["background"] == card }
end

# The single group.
scroll.call(missed)
click missed
expect("a click on Missed presses it and unpresses All") do
  poll.call { look.call(missed)["checked"] == "true" && look.call(all)["checked"] == "false" }
end
expect("the pressed single item is blue and the released one the card's surface") do
  poll.call { look.call(missed)["background"] == blue && look.call(all)["background"] == card }
end
press "ArrowRight"
expect("ArrowRight moves focus to Archived without pressing it") do
  poll.call { focused.call(archived) && look.call(archived)["checked"] == "false" }
end
press "ArrowLeft"
expect("ArrowLeft moves focus back to Missed") do
  poll.call { focused.call(missed) }
end
expect("the focused item draws a 2px ink outline and rises over its neighbours") do
  poll.call do
    now = js(<<~JS)
      (() => {
        const style = getComputedStyle(document.querySelector(#{missed.to_json}));
        return { outline: [style.outlineStyle, style.outlineWidth, style.outlineColor], z: style.zIndex };
      })()
    JS
    now["outline"] == [ "solid", "2px", ink ] && now["z"] == "10"
  end
end
js(%((document.activeElement.blur(), true)))

# spacing: 0, the joined run.
scroll.call(center)
first = look.call(left)
middle = look.call(center)
last = look.call(right)
expect("the first item keeps its left corners and all four borders, 40 by 40 with 8px across") do
  first["corners"] == %w[5px 0px 0px 5px] && first["widths"] == %w[2px 2px 2px 2px] &&
    first["width"] == 40 && first["height"] == 40 && first["padding"] == %w[8px 8px]
end
expect("the middle item is square with no left border") do
  middle["corners"] == %w[0px 0px 0px 0px] && middle["widths"] == %w[2px 2px 2px 0px] && middle["width"] == 40
end
expect("the last item keeps its right corners and has no left border") do
  last["corners"] == %w[0px 5px 5px 0px] && last["widths"] == %w[2px 2px 2px 0px] && last["width"] == 40
end
expect("the items butt edge to edge and the group's gap is 0") do
  (middle["x"] - (first["x"] + first["width"])).abs < 0.01 && (last["x"] - (middle["x"] + middle["width"])).abs < 0.01 &&
    look.call("#neobrutalism-toggle-group-spacing")["gap"] == "0px"
end
expect("the pressed first item is blue with black text and the others the card's surface") do
  first["background"] == blue && first["color"] == black && middle["background"] == card && last["background"] == card
end

# Vertical.
scroll.call(v_italic)
top = look.call(v_bold)
second = look.call(v_italic)
bottom = look.call(v_underline)
expect("the vertical items are stacked, stretched to one width, 8px apart") do
  top["width"] == second["width"] && second["width"] == bottom["width"] && top["x"] == bottom["x"] &&
    (second["y"] - (top["y"] + top["height"]) - 8).abs < 0.01 && (bottom["y"] - (second["y"] + second["height"]) - 8).abs < 0.01
end
expect("Italic is pressed in the vertical group and a click on Bold presses it too") do
  look.call(v_italic)["pressed"] == "true"
  click v_bold
  poll.call { look.call(v_bold)["pressed"] == "true" && look.call(v_italic)["pressed"] == "true" }
end
expect("ArrowDown moves focus down the column") do
  focus v_bold
  press "ArrowDown"
  poll.call { focused.call(v_italic) }
end
js(%((document.activeElement.blur(), true)))

# Disabled.
scroll.call(disabled_bold)
click disabled_bold
wait 0.2
expect("a disabled group takes no press and its items are at half strength") do
  now = look.call(disabled_bold)
  now["pressed"] == "false" && now["opacity"] == "0.5" && now["background"] == card
end

# Custom: tall items measure 64 by 64.
scroll.call("#neobrutalism-toggle-group-weight")
expect("the custom items are 64 by 64 with the second pressed") do
  item = look.call('#neobrutalism-toggle-group-weight [data-value="light"]')
  pressed = look.call('#neobrutalism-toggle-group-weight [data-value="normal"]')
  item["width"] == 64 && item["height"] == 64 && pressed["background"] == blue
end

# Dark: the ink follows the page's text; the pressed item stays blue.
js(%((document.documentElement.classList.add("dark"), true)))
scroll.call(bold)
expect("in dark an unpressed item is the dark card with a light border and a pressed one stays blue with black text") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    plain = look.call(italic)
    on = look.call(bold)
    dark_ink != ink && plain["background"] == dark_card && plain["colors"].uniq == [ dark_ink ] && plain["color"] == dark_ink &&
      on["background"] == blue && on["color"] == black
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
