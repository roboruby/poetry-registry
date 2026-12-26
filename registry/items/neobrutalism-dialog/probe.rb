# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: the open panel is the page tint with a 2px ink
# frame, 5px corners, the 4px hard shadow and 24px of padding, over a black
# 80% backdrop; the title is bold 18px, the description is in the page's
# text colour, and the corner button is a bare X. Escape closes it and gives
# focus back to its trigger; the sticky footer's Close closes it. Every
# state that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight], gap: style.rowGap,
        position: style.position, opacity: style.opacity, align: style.textAlign, justify: style.justifyContent,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor]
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
      document.querySelector(".neobrutalism-dialog").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or three seconds pass.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end
open_state = lambda do |selector|
  js("document.querySelector(#{selector.to_json}).open === true")
end
backdrop = lambda do |selector|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{selector.to_json}), "::backdrop");
      return { background: style.backgroundColor, filter: style.backdropFilter };
    })()
  JS
end

scroll_trigger = "#neobrutalism-dialog-scroll-trigger"
sticky_trigger = "#neobrutalism-dialog-sticky-trigger"
scroll_panel = "#neobrutalism-dialog-scroll-content"
sticky_panel = "#neobrutalism-dialog-sticky-content"
ink = token.call("color", "var(--foreground)")

# Scrollable content: the narrower panel.
js(%((document.querySelector(#{scroll_trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
click scroll_trigger
expect("a click on Scrollable Content opens its dialog") { poll.call { open_state.call(scroll_panel) } }
wait 0.4
panel = look.call(scroll_panel)
expect("the panel is 425px wide from 640px up") { panel["width"] == 425 }
expect("the panel's frame is 2px of ink with 5px corners, and 24px of padding") do
  panel["widths"] == %w[2px 2px 2px 2px] && panel["colors"].uniq == [ ink ] &&
    panel["corners"] == %w[5px 5px 5px 5px] && panel["padding"] == "24px"
end
expect("the panel's shadow is 4px 4px 0 0 of ink") do
  panel["shadow"].include?("4px 4px 0px 0px") && panel["shadow"].include?(ink)
end
press "Escape"
expect("Escape closes it and gives focus back to the trigger") do
  poll.call { !open_state.call(scroll_panel) && focused.call(scroll_trigger) }
end

# Sticky footer: the 512px panel, every slot.
js(%((document.querySelector(#{sticky_trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
click sticky_trigger
expect("a click on Sticky Footer opens its dialog") { poll.call { open_state.call(sticky_panel) } }
wait 0.4
tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
panel = look.call(sticky_panel)
expect("the panel is on the page tint, 512px wide, in the page's text colour, 16px between its rows") do
  panel["background"] == tint && panel["width"] == 512 && panel["color"] == ink && panel["gap"] == "16px" &&
    panel["font"][2] == "500"
end
expect("the panel's frame is 2px of ink with 5px corners, a 4px hard shadow and 24px of padding") do
  panel["widths"] == %w[2px 2px 2px 2px] && panel["colors"].uniq == [ ink ] &&
    panel["corners"] == %w[5px 5px 5px 5px] && panel["padding"] == "24px" &&
    panel["shadow"].include?("4px 4px 0px 0px") && panel["shadow"].include?(ink)
end
expect("the backdrop is black at 80% with no blur") do
  now = backdrop.call(sticky_panel)
  now["background"].match?(/\A(oklch\(0 0 0 \/ 0\.8\)|rgba\(0, 0, 0, 0\.8\)|color\(srgb 0 0 0 \/ 0\.8\))\z/) && now["filter"] == "none"
end
header = look.call("#neobrutalism-dialog-sticky-content [data-slot=\"dialog-header\"]")
expect("the header keeps 8px between its rows and its text left from 640px up") do
  header["gap"] == "8px" && header["align"] == "left"
end
title = look.call("#neobrutalism-dialog-sticky-content [data-slot=\"dialog-title\"]")
expect("the title is 18px on 18px at weight 700 in the page's text colour") do
  title["font"] == %w[18px 18px 700] && title["color"] == ink
end
description = look.call("#neobrutalism-dialog-sticky-content [data-slot=\"dialog-description\"]")
expect("the description is 14px on 20px at weight 500 in the page's text colour, not muted") do
  description["font"] == %w[14px 20px 500] && description["color"] == ink
end
footer = look.call("#neobrutalism-dialog-sticky-content [data-slot=\"dialog-footer\"]")
expect("the footer is a row at the end, 12px apart") do
  footer["gap"] == "12px" && %w[flex-end flow-end end].include?(footer["justify"])
end
close = look.call("#neobrutalism-dialog-sticky-content [data-slot=\"dialog-close\"]")
expect("the corner button is a bare 16px X, 16px from the top and right edges, with no fill and no border") do
  close["width"] == 16 && close["height"] == 16 && close["background"] == "rgba(0, 0, 0, 0)" &&
    close["widths"] == %w[0px 0px 0px 0px] && close["opacity"] == "1" && close["shadow"] == "none" &&
    close["corners"] == %w[5px 5px 5px 5px] &&
    (close["x"] + 16 - (panel["x"] + panel["width"] - 2 - 16)).abs < 1 && (close["y"] - (panel["y"] + 2 + 16)).abs < 1
end
region = look.call("#neobrutalism-dialog-sticky-content [role=\"region\"]")
expect("the body scrolls inside a 500px region") { region["height"] <= 500 }
close_button = "#neobrutalism-dialog-sticky-close"
expect("the footer's Close is the default button: the main blue with black words") do
  button = look.call(close_button)
  button["background"] != "rgba(0, 0, 0, 0)" && button["widths"] == %w[2px 2px 2px 2px] && button["height"] == 40
end

# Hovering the X changes nothing; keyboard focus draws a 2px ink ring 2px off.
x_button = "#neobrutalism-dialog-sticky-content [data-slot=\"dialog-close\"]"
hover x_button
wait 0.3
expect("hovering the X draws no fill") { look.call(x_button)["background"] == "rgba(0, 0, 0, 0)" }
js(%(document.querySelector(#{x_button.to_json}).focus({ focusVisible: true })))
expect("a focused X has a 2px ring of ink 2px off") do
  poll.call do
    ring = look.call(x_button)["outline"]
    ring[0] == "solid" && ring[1] == "2px" && ring[2] == "2px" && ring[3] == ink
  end
end

# The footer's Close closes it, and focus returns to the trigger.
click close_button
expect("the footer's Close closes the dialog and gives focus back to its trigger") do
  poll.call { !open_state.call(sticky_panel) && focused.call(sticky_trigger) }
end

# Opened again, Escape closes it too.
click sticky_trigger
expect("it opens again") { poll.call { open_state.call(sticky_panel) } }
press "Escape"
expect("Escape closes it again") { poll.call { !open_state.call(sticky_panel) && focused.call(sticky_trigger) } }

# In dark the ink is the page's light text and the tint is the navy.
click sticky_trigger
expect("it opens in dark") do
  js(%((document.documentElement.classList.add("dark"), true)))
  poll.call { open_state.call(sticky_panel) }
end
expect("in dark the frame is the page's light text colour and the tint is the navy") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
    now = look.call(sticky_panel)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == dark_tint && dark_tint != tint
  end
end
press "Escape"
poll.call { !open_state.call(sticky_panel) }
js(%((document.documentElement.classList.remove("dark"), true)))
