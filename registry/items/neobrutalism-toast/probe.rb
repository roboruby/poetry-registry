# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. A stamped toast lands 16px from the bottom
# and the side: the page tint inside a 2px ink border with a 5px corner
# and no shadow, its parts centred, a flat 36px Undo on the card's surface
# and a bare 28px close. Undo and the close dismiss it; F8 reaches it and
# Escape dismisses it and hands focus back. Three toasts stack, each older
# one peeking 12px above the one in front and 10% smaller per step, and
# hovering the stack lays them out in a column 12px apart. The error
# toast's icon is black in light and the text colour in dark, never the
# toast's own fill. Every state that follows an event is polled to a
# deadline.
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
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        position: style.position, opacity: style.opacity,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor]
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
      document.querySelector(".neobrutalism-toast").append(probe);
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

toaster = '[data-slot="toaster"]'
stamped = "#{toaster} > [data-slot=\"toast\"]"
newest = "#{stamped}:last-child"
show = "#neobrutalism-toast-show"
# The open toasts in the region, oldest first: each one's box, its place in
# the stack, and how strongly its content shows.
stack = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{stamped.to_json})).filter((toast) => toast.hasAttribute("data-open") && !toast.hidden).map((toast) => {
      const box = toast.getBoundingClientRect();
      const body = toast.querySelector('[data-slot="toast-title"]').parentElement;
      return { top: box.top, bottom: box.bottom, left: box.left, right: box.right, width: box.width, height: box.height,
               index: toast.style.getPropertyValue("--poetry-toast-index"), content: getComputedStyle(body).opacity };
    })
  JS
end
near = ->(a, b, by = 1) { (a - b).abs <= by }
window_width = js("window.innerWidth")
window_height = js("window.innerHeight")
# 384px wide from 640px, the window less 32px below.
wide = window_width >= 640 ? 384 : window_width - 32
# 72px high on one line each for title and description; on a phone the
# description may wrap and the toast grows.
high = ->(height) { window_width >= 640 ? near.(height, 72) : height >= 71 }
# Empties the region between the checks.
clear = -> { js(%((document.querySelector(#{toaster.to_json}).replaceChildren(), true))) }
# Holds every open toast's timer, as a blurred window does.
hold = -> { js(%((window.dispatchEvent(new Event("blur")), true))) }
# Moves the pointer off the region.
away = lambda do
  @page.mouse.move(x: 4, y: 4)
  sleep 0.2
end

tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
black = token.call("color", "oklch(0% 0 0)")
main = token.call("background-color", "var(--neobrutalism-main, hsl(217 100% 66%))")

# The triggers are the original's buttons: Poetry gives them their own slot.
expect("Show Toast is the main blue with black words, 40px high, 16px across, a 2px ink border, a 5px corner and a hard 4px ink shadow") do
  now = look.call(show)
  now["background"] == main && now["color"] == black && now["height"] == 40 && now["padding"] == "8px 16px" &&
    now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] &&
    now["shadow"] == "#{ink} 4px 4px 0px 0px" && now["font"] == [ "14px", "20px", "500" ]
end
expect("the type and action triggers are the neutral on the card's surface in the text colour, with the same border and shadow") do
  %w[default success info warning error action].all? do |kind|
    now = look.call("#neobrutalism-toast-show-#{kind}")
    now["background"] == card && now["color"] == ink && now["height"] == 40 && now["colors"].uniq == [ ink ] &&
      now["shadow"] == "#{ink} 4px 4px 0px 0px"
  end
end
hover show
expect("hovering Show Toast slides it onto its shadow") do
  poll.call { (now = look.call(show)) && now["translate"] == "4px 4px" && now["shadow"] == "none" }
end
away.call

# One toast.
click show
expect("Show Toast stamps one toast into the region") { poll.call { stack.call.size == 1 } }
hold.call
expect("it sits 16px from the bottom and the side, #{wide}px wide and 72px high (taller where its description wraps)") do
  poll.call do
    toast = stack.call.first
    near.(toast["right"], window_width - 16) && near.(toast["bottom"], window_height - 16) &&
      near.(toast["width"], wide) && high.(toast["height"])
  end
end
expect("it is the page tint in the page's text, with a 2px ink border, a 5px corner and no shadow") do
  now = look.call(newest)
  now["background"] == tint && now["color"] == ink && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"] == "none" && now["padding"] == "12px 16px"
end
expect("its title is 14px bold and its description 14px at weight 500 in the text colour, not muted") do
  title = look.call("#{newest} [data-slot=\"toast-title\"]")
  description = look.call("#{newest} [data-slot=\"toast-description\"]")
  title["font"] == [ "14px", "20px", "700" ] && description["font"] == [ "14px", "20px", "500" ] && description["color"] == ink
end
action = "#{newest} [data-slot=\"toast-action\"]"
close = "#{newest} [data-slot=\"toast-close\"]"
expect("Undo is the flat button on the card's surface: 36px high, 12px across, a 2px ink border, a 5px corner, no shadow") do
  now = look.call(action)
  now["background"] == card && now["color"] == ink && now["height"] == 36 && now["padding"] == "0px 12px" &&
    now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none" &&
    now["font"] == [ "14px", "20px", "500" ]
end
expect("the close is a bare 28px square in the text colour with a 16px x") do
  now = look.call(close)
  svg = look.call("#{close} svg")
  now["width"] == 28 && now["height"] == 28 && now["widths"].uniq == [ "0px" ] && now["shadow"] == "none" &&
    now["background"] == "rgba(0, 0, 0, 0)" && now["color"] == ink && svg["width"] == 16 && svg["height"] == 16
end
expect("Undo and the close sit on the toast's middle line") do
  toast = look.call(newest)
  middle = toast["y"] + toast["height"] / 2
  [ action, close ].all? { (now = look.call(_1)) && near.(now["y"] + now["height"] / 2, middle) }
end
before = look.call(action)
hover action
expect("hovering Undo moves nothing and changes nothing") do
  poll.call do
    now = look.call(action)
    js(%(document.querySelector(#{action.to_json}).matches(":hover"))) && now["x"] == before["x"] && now["y"] == before["y"] &&
      now["background"] == card && now["shadow"] == "none"
  end
end
click action
expect("Undo dismisses the toast") { poll.call { count(stamped).zero? } }

click show
expect("a second press stamps another") { poll.call { stack.call.size == 1 } }
hold.call
js(%((document.querySelector(#{close.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
hover close
expect("hovering the close dims it to 70% and draws no fill") do
  poll.call { (now = look.call(close)) && now["opacity"] == "0.7" && now["background"] == "rgba(0, 0, 0, 0)" }
end
click close
expect("the close dismisses the toast") { poll.call { count(stamped).zero? } }

# Keyboard: F8 reaches the newest toast, its outline is drawn, Escape
# dismisses it and focus goes back where it was.
focus show
press "Enter"
expect("Enter on the trigger stamps a toast") { poll.call { stack.call.size == 1 } }
hold.call
press "F8"
expect("F8 moves focus to the toast, which draws a 2px ink outline 2px off it") do
  poll.call do
    now = look.call(newest)
    focused.call(newest) && now["outline"] == [ "solid", "2px", ink ] && js(%(getComputedStyle(document.querySelector(#{newest.to_json})).outlineOffset)) == "2px"
  end
end
press "Escape"
expect("Escape dismisses it and hands focus back to the trigger") do
  poll.call { count(stamped).zero? && focused.call(show) }
end
js(%((document.activeElement.blur(), true)))
away.call

# The stack: three toasts, the newest in front.
3.times do |done|
  click show
  poll.call { stack.call.size == done + 1 }
end
hold.call
away.call
expect("three toasts stack: the newest in front at the corner, each older one peeking 12px above and 10% smaller per step") do
  poll.call do
    toasts = stack.call
    front = toasts.last
    toasts.size == 3 && near.(front["bottom"], window_height - 16) && near.(front["width"], wide) &&
      toasts.reverse.each_with_index.all? do |toast, step|
        near.(toast["top"], front["top"] - (12 * step)) && near.(toast["width"], wide * (1 - (0.1 * step))) &&
          toast["index"] == step.to_s && toast["bottom"] <= front["bottom"] + 0.5
      end
  end
end
note "the stack (top, width, index, content opacity)", stack.call.map { [ _1["top"].round(1), _1["width"].round(1), _1["index"], _1["content"] ] }
expect("the toasts behind the front one hide their content; the front one shows it") do
  toasts = stack.call
  toasts.last["content"] == "1" && toasts[0..1].all? { _1["content"] == "0" }
end
expect("with motion reduced the stack and the buttons move at once") do
  [ "#{stamped}:first-child", "#{newest} [data-slot=\"toast-action\"]", "#{newest} [data-slot=\"toast-close\"]", show ].all? do
    js(%(getComputedStyle(document.querySelector(#{_1.to_json})).transitionDuration)) == "0s"
  end
end
hover newest
expect("hovering the stack lays the toasts out in a column 12px apart, full size, the newest at the corner") do
  poll.call do
    toasts = stack.call
    toasts.size == 3 && near.(toasts.last["bottom"], window_height - 16) &&
      toasts.all? { near.(_1["width"], wide) && high.(_1["height"]) && near.(_1["height"], toasts.last["height"]) && _1["content"] == "1" } &&
      toasts.each_cons(2).all? { |upper, lower| near.(lower["top"] - upper["bottom"], 12) }
  end
end
note "the column (top, bottom)", stack.call.map { [ _1["top"].round(1), _1["bottom"].round(1) ] }
away.call
expect("leaving it lets the toasts settle back into the stack") do
  poll.call do
    toasts = stack.call
    front = toasts.last
    toasts.size == 3 && near.(toasts.first["top"], front["top"] - 24) && near.(toasts.first["width"], wide * 0.8)
  end
end
column = lambda do
  toasts = stack.call
  toasts.size == 3 && toasts.each_cons(2).all? { |upper, lower| near.(lower["top"] - upper["bottom"], 12) }
end
press "F8"
expect("F8 moves focus into the stack, which lays it out as a column too") { poll.call { focused.call(newest) && column.call } }
js(%((document.activeElement.blur(), true)))
expect("and it stacks again when focus leaves") do
  poll.call { (toasts = stack.call) && near.(toasts.first["top"], toasts.last["top"] - 24) }
end

# The error toast: the same box, its icon black in light and the text
# colour in dark, never the toast's own fill.
clear.call
click "#neobrutalism-toast-show-error"
expect("Error stamps a destructive toast") { poll.call { count("#{stamped}[data-variant=\"destructive\"]") == 1 } }
hold.call
error = "#{stamped}[data-variant=\"destructive\"]"
icon = "#{error} [data-slot=\"toast-icon\"]"
expect("it is the same tinted box in the text colour, with a 16px icon, no red") do
  now = look.call(error)
  glyph = look.call("#{icon} svg")
  now["background"] == tint && now["color"] == ink && now["colors"].uniq == [ ink ] && glyph["width"] == 16 && glyph["height"] == 16
end
expect("its one line is the plain weight 500, as the original's description-only toast") do
  look.call("#{error} [data-slot=\"toast-title\"]")["font"] == [ "14px", "20px", "500" ]
end
expect("its icon is the original's black in light, not the toast's fill") do
  now = look.call(icon)
  now["color"] == black && now["color"] != look.call(error)["background"]
end
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the toast turns navy, its border and text light, and the icon takes the text colour, not the fill") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
    now = look.call(error)
    dark_ink != ink && dark_tint != tint && now["background"] == dark_tint && now["colors"].uniq == [ dark_ink ] &&
      look.call(icon)["color"] == dark_ink && look.call(icon)["color"] != now["background"]
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
clear.call
click "#neobrutalism-toast-show-success"
expect("the success toast's icon is the text colour, not a theme's tint") do
  poll.call { count(stamped) == 1 && look.call("#{stamped} [data-slot=\"toast-icon\"]")["color"] == ink }
end

# With motion on, a toast pushed back slides into the stack over the
# original's 500ms, and the buttons change over 150ms. The run reduces
# motion otherwise.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
clear.call
2.times do |done|
  click show
  poll.call { stack.call.size == done + 1 }
end
hold.call
away.call
expect("with motion on, a toast pushed back slides into the stack over 500ms on the original's curve") do
  poll.call do
    js(<<~JS)
      (() => {
        const style = getComputedStyle(document.querySelector(#{"#{stamped}:first-child".to_json}));
        return style.position === "absolute" && style.transitionProperty === "translate, scale" &&
          style.transitionDuration === "0.5s" && style.transitionTimingFunction === "cubic-bezier(0.22, 1, 0.36, 1)";
      })()
    JS
  end
end
expect("and Undo, the close and the triggers change over 150ms") do
  [ action, close, show ].all? { js(%(getComputedStyle(document.querySelector(#{_1.to_json})).transitionDuration)) == "0.15s" }
end
clear.call
