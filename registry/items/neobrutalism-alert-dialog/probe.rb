# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the pointer
# and the keyboard: the open media dialog is the page tint with a 2px ink
# frame, 5px corners, the 4px hard shadow, a 40px main-blue media tile and a
# black 80% backdrop; Cancel closes it and gives focus back to its trigger.
# The destructive dialog is 384px wide with two equal footer buttons and the
# media in the page's text colour. Every state that follows an event is
# polled to a deadline.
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
      document.querySelector(".neobrutalism-alert-dialog").append(probe);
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

media_trigger = "#neobrutalism-alert-dialog-media-trigger"
media_panel = "#neobrutalism-alert-dialog-media-content"
destructive_trigger = "#neobrutalism-alert-dialog-destructive-trigger"
destructive_panel = "#neobrutalism-alert-dialog-destructive-content"
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
main = token.call("background-color", "var(--neobrutalism-main, hsl(217 100% 66%))")

# Media: the 512px panel and its 40px tile.
js(%((document.querySelector(#{media_trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
click media_trigger
expect("a click on Share Project opens its dialog") { poll.call { open_state.call(media_panel) } }
wait 0.4
panel = look.call(media_panel)
expect("the panel is on the page tint, 512px wide, in the page's text colour, 16px between its rows") do
  panel["background"] == tint && panel["width"] == 512 && panel["color"] == ink && panel["gap"] == "16px"
end
expect("the panel's frame is 2px of ink with 5px corners, a 4px hard shadow and 24px of padding") do
  panel["widths"] == %w[2px 2px 2px 2px] && panel["colors"].uniq == [ ink ] &&
    panel["corners"] == %w[5px 5px 5px 5px] && panel["padding"] == "24px" &&
    panel["shadow"].include?("4px 4px 0px 0px") && panel["shadow"].include?(ink)
end
expect("the backdrop is black at 80% with no blur") do
  now = backdrop.call(media_panel)
  now["background"].match?(/\A(oklch\(0 0 0 \/ 0\.8\)|rgba\(0, 0, 0, 0\.8\)|color\(srgb 0 0 0 \/ 0\.8\))\z/) && now["filter"] == "none"
end
media = look.call("#{media_panel} [data-slot=\"alert-dialog-media\"]")
expect("the media is a 40px square in the main fill with a 2px ink frame and 5px corners, at the start") do
  media["width"] == 40 && media["height"] == 40 && media["background"] == main &&
    media["widths"] == %w[2px 2px 2px 2px] && media["colors"].uniq == [ ink ] &&
    media["corners"] == %w[5px 5px 5px 5px] && (media["x"] - (panel["x"] + 2 + 24)).abs < 1
end
header = look.call("#{media_panel} [data-slot=\"alert-dialog-header\"]")
title = look.call("#{media_panel} [data-slot=\"alert-dialog-title\"]")
description = look.call("#{media_panel} [data-slot=\"alert-dialog-description\"]")
expect("the header keeps 8px between its rows, its text left from 640px up; the title is 18px at 700, the description 14px at 500 in the text colour") do
  header["gap"] == "8px" && %w[left start].include?(header["align"]) &&
    title["font"][0] == "18px" && title["font"][2] == "700" && title["color"] == ink &&
    description["font"] == %w[14px 20px 500] && description["color"] == ink
end
expect("the title sits 16px under the media") { (title["y"] - (media["y"] + 40) - 16).abs < 1 }
footer = look.call("#{media_panel} [data-slot=\"alert-dialog-footer\"]")
expect("the footer is a row at the end, 12px apart") do
  footer["gap"] == "12px" && %w[flex-end flow-end end].include?(footer["justify"])
end
cancel = look.call("#{media_panel} [data-slot=\"alert-dialog-cancel\"]")
action = look.call("#{media_panel} [data-slot=\"alert-dialog-action\"]")
expect("Cancel is the neutral and the action the main blue, both 40px high") do
  cancel["background"] != main && action["background"] == main && cancel["height"] == 40 && action["height"] == 40
end
click "#{media_panel} [data-slot=\"alert-dialog-cancel\"]"
expect("Cancel closes it and gives focus back to its trigger") do
  poll.call { !open_state.call(media_panel) && focused.call(media_trigger) }
end

# Opened again, Escape closes it too.
click media_trigger
expect("it opens again") { poll.call { open_state.call(media_panel) } }
press "Escape"
expect("Escape closes it and gives focus back to its trigger") do
  poll.call { !open_state.call(media_panel) && focused.call(media_trigger) }
end

# Destructive: the 384px panel, two equal buttons, the inverse media.
js(%((document.querySelector(#{destructive_trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
click destructive_trigger
expect("a click on Delete Chat opens its dialog") { poll.call { open_state.call(destructive_panel) } }
wait 0.4
panel = look.call(destructive_panel)
expect("the panel is 384px wide") { panel["width"] == 384 }
header = look.call("#{destructive_panel} [data-slot=\"alert-dialog-header\"]")
expect("the header's text is centred") { header["align"] == "center" }
media = look.call("#{destructive_panel} [data-slot=\"alert-dialog-media\"]")
expect("the media is centred, 40px, in the text colour with the page's background for the icon") do
  page = token.call("color", "var(--background)")
  media["background"] == ink && media["color"] == page && media["width"] == 40 &&
    (media["x"] + 20 - (panel["x"] + panel["width"] / 2)).abs < 1
end
cancel = look.call("#{destructive_panel} [data-slot=\"alert-dialog-cancel\"]")
action = look.call("#{destructive_panel} [data-slot=\"alert-dialog-action\"]")
expect("the footer buttons are two equal columns, 12px apart") do
  (cancel["width"] - action["width"]).abs < 1 && cancel["width"] > 100 &&
    (action["x"] - (cancel["x"] + cancel["width"]) - 12).abs < 1
end
press "Escape"
expect("Escape closes it") { poll.call { !open_state.call(destructive_panel) && focused.call(destructive_trigger) } }

# In dark the ink is the page's light text and the tint is the navy.
js(%((document.querySelector(#{media_trigger.to_json}).scrollIntoView({ block: "center" }), true)))
click media_trigger
expect("it opens in dark") do
  js(%((document.documentElement.classList.add("dark"), true)))
  poll.call { open_state.call(media_panel) }
end
expect("in dark the frame is the page's light text colour and the tint is the navy") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
    now = look.call(media_panel)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == dark_tint && dark_tint != tint
  end
end
press "Escape"
poll.call { !open_state.call(media_panel) }
js(%((document.documentElement.classList.remove("dark"), true)))
