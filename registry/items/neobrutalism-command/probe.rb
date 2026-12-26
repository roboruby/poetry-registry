# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. The inline palette is the page tint inside a
# square 2px ink frame, its input row 36px over a 2px ink rule, its
# headings bold 16px, its rows 36px inside a transparent 2px border and its
# separator a 2px ink rule; the highlighted row has the main fill with
# black words and an ink border. A query that matches nothing shows the
# empty message, ArrowDown moves the light and the pointer moves it too.
# The dialog opens from its trigger and from ⌘J onto a square panel with no
# border of its own and the 4px ink shadow, the palette inside drawing the
# frame with a 48px input row and 48px rows, over a black 80% backdrop, a
# bare X at the end of the input row; Escape closes it and gives focus back.
# The scrollable palette scrolls at 300px. In dark the ink follows the
# page's text, the tint turns navy, and the fill keeps its black words.
# Every state that follows an event is polled to a deadline.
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
        position: style.position, z: style.zIndex, opacity: style.opacity, tracking: style.letterSpacing,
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
      document.querySelector(".neobrutalism-command").append(probe);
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
scroll_to = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end
# Whether a palette's dialog is open.
open_state = lambda do |palette|
  js(%((() => { const dialog = document.querySelector(#{palette.to_json}).closest("dialog"); return !!dialog && dialog.open === true; })()))
end
backdrop = lambda do |palette|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{palette.to_json}).closest("dialog"), "::backdrop");
      return { background: style.backgroundColor, filter: style.backdropFilter };
    })()
  JS
end
# The row whose words are the text, inside a palette.
row = ->(palette, words) { %(#{palette} [data-slot="command-item"][data-value="#{words.downcase.tr(" ", "-")}"]) }

inline = "#neobrutalism-command-inline"
default_palette = "#neobrutalism-command-default"
scroll_palette = "#neobrutalism-command-scrollable"
default_trigger = "#neobrutalism-command-default-trigger"
scroll_trigger = "#neobrutalism-command-scrollable-trigger"
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
clear = "rgba(0, 0, 0, 0)"
lit = lambda do |now|
  now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ] && now["widths"].uniq == [ "2px" ]
end
at_rest = lambda do |now|
  now["background"] == clear && now["color"] == ink && now["colors"].uniq == [ clear ] && now["widths"].uniq == [ "2px" ] &&
    now["corners"].uniq == [ "5px" ]
end

# The inline palette at rest.
scroll_to.call(inline)
expect("the inline palette is the page tint in the page's text, a 2px ink frame with square corners") do
  now = look.call(inline)
  now["background"] == tint && now["color"] == ink && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "0px" ] && now["shadow"] == "none" && now["padding"] == "0px" && now["font"][2] == "500"
end
expect("its input row is 36px over a 2px ink rule, 12px in from the frame") do
  now = look.call(%(#{inline} [data-slot="command-input-wrapper"]))
  now["height"] == 36 && now["widths"] == %w[0px 0px 2px 0px] && now["colors"][2] == ink && now["padding"] == "0px 12px" &&
    now["background"] == clear
end
expect("the search icon is 16px in the text colour at full strength") do
  now = look.call(%(#{inline} [data-slot="command-search-icon"] svg))
  now["width"] == 16 && now["color"] == ink && now["opacity"] == "1"
end
expect("the input is 14px on 20px at weight 500, its placeholder the text colour at half") do
  now = look.call(%(#{inline} [data-slot="command-input"]))
  placeholder = js(%((() => { const style = getComputedStyle(document.querySelector(#{"#{inline} [data-slot=\"command-input\"]".to_json}), "::placeholder"); return [style.color, style.opacity]; })()))
  now["font"] == %w[14px 20px 500] && now["background"] == clear && placeholder == [ ink, "0.5" ]
end
expect("a heading is bold 16px on 24px, 6px by 8px, in the text colour") do
  now = look.call(%(#{inline} [data-slot="command-group-heading"]))
  now["font"] == %w[16px 24px 700] && now["padding"] == "6px 8px" && now["color"] == ink
end
expect("a group keeps 8px round its heading and rows") { look.call(%(#{inline} [data-slot="command-group"]))["padding"] == "8px" }
expect("a row at rest is 36px, 14px on 20px at weight 500, 6px by 8px inside a transparent 2px border with 5px corners") do
  now = look.call(row.call(inline, "Search Emoji"))
  at_rest.call(now) && now["height"] == 36 && now["font"] == %w[14px 20px 500] && now["padding"] == "6px 8px"
end
expect("its icon is 16px in the text colour, not muted") do
  now = look.call(%(#{row.call(inline, "Search Emoji")} svg))
  now["width"] == 16 && now["height"] == 16 && now["color"] == ink
end
expect("a shortcut is 12px on 16px with wide tracking in the text colour, at the row's end") do
  hint = look.call(%(#{row.call(inline, "Billing")} [data-slot="command-shortcut"]))
  box = look.call(row.call(inline, "Billing"))
  hint["font"] == %w[12px 16px 500] && hint["tracking"] == "1.2px" && hint["color"] == ink &&
    (hint["x"] + hint["width"] - (box["x"] + box["width"] - 2 - 8)).abs < 1
end
expect("the separator is a 2px ink rule running out to the frame") do
  now = look.call(%(#{inline} [data-slot="command-separator"]))
  frame = look.call(inline)
  now["height"] == 2 && now["background"] == ink && now["width"] == frame["width"] - 4 + 8
end
expect("the first row starts highlighted: the main fill, black words and an ink border") do
  lit.call(look.call(row.call(inline, "Calendar")))
end

# A query that matches nothing, before anything else.
input = %(#{inline} [data-slot="command-input"])
focus input
type "zzzz"
expect("a query that matches nothing shows the empty message, centred 14px with 24px above and below") do
  poll.call do
    now = look.call(%(#{inline} [data-slot="command-empty"]))
    now["height"].positive? && now["padding"] == "24px 0px" && now["font"][0..1] == %w[14px 20px] && now["color"] == ink
  end
end
4.times { press "Backspace" }
expect("clearing it brings the rows back, the separator with them") do
  poll.call { value(input) == "" && count(%(#{inline} [data-slot="command-item"])) == 6 && visible?(%(#{inline} [data-slot="command-separator"])) }
end

# The keyboard and the pointer move the light.
press "ArrowDown"
expect("ArrowDown moves the light to Search Emoji and Calendar goes back to rest") do
  poll.call { lit.call(look.call(row.call(inline, "Search Emoji"))) && at_rest.call(look.call(row.call(inline, "Calendar"))) }
end
expect("the lit row keeps its 36px, so nothing moves") { look.call(row.call(inline, "Search Emoji"))["height"] == 36 }
expect("its icon takes the black words' colour") { look.call(%(#{row.call(inline, "Search Emoji")} svg))["color"] == black }
hover row.call(inline, "Profile")
expect("the row under the pointer lights up, its shortcut in black too") do
  poll.call do
    lit.call(look.call(row.call(inline, "Profile"))) &&
      look.call(%(#{row.call(inline, "Profile")} [data-slot="command-shortcut"]))["color"] == black
  end
end
js(%((document.activeElement.blur(), true)))

# The dialog, from its trigger.
scroll_to.call(default_trigger)
click default_trigger
expect("a click on Open Menu opens the palette in its dialog") { poll.call { open_state.call(default_palette) } }
wait 0.4
panel = %(dialog:has(#{default_palette}))
expect("the panel is 512px wide, square, the page tint, with no border of its own and a 4px ink shadow") do
  now = look.call(panel)
  now["width"] == 512 && now["corners"].uniq == [ "0px" ] && now["widths"].uniq == [ "0px" ] && now["padding"] == "0px" &&
    now["background"] == tint && now["shadow"].include?("4px 4px 0px 0px") && now["shadow"].include?(ink)
end
expect("the palette inside it draws the 2px ink frame, square") do
  now = look.call(default_palette)
  now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "0px" ] && now["width"] == 512
end
expect("the input row is 48px over a 2px ink rule, and the input 48px") do
  now = look.call(%(#{default_palette} [data-slot="command-input-wrapper"]))
  now["height"] == 48 && now["widths"] == %w[0px 0px 2px 0px] && now["colors"][2] == ink &&
    look.call(%(#{default_palette} [data-slot="command-input"]))["height"] == 48
end
expect("focus is in the input") { poll.call { focused.call(%(#{default_palette} [data-slot="command-input"])) } }
expect("a row is 48px with 12px above and below, its icon 16px") do
  now = look.call(row.call(default_palette, "Search Emoji"))
  now["height"] == 48 && now["padding"] == "12px 8px" && at_rest.call(now) &&
    look.call(%(#{row.call(default_palette, "Search Emoji")} svg))["width"] == 16
end
expect("a heading keeps 4px below it") do
  heading = look.call(%(#{default_palette} [data-slot="command-group-heading"]))
  first = look.call(row.call(default_palette, "Calendar"))
  heading["height"] == 36 && (first["y"] - (heading["y"] + heading["height"]) - 4).abs < 0.5
end
expect("the first row is lit") { lit.call(look.call(row.call(default_palette, "Calendar"))) }
expect("the separator runs 516px, out to the frame") do
  look.call(%(#{default_palette} [data-slot="command-separator"]))["width"] == 516
end
expect("the backdrop is black at 80% with no blur") do
  now = backdrop.call(default_palette)
  now["background"].match?(/\A(oklch\(0 0 0 \/ 0\.8\)|rgba\(0, 0, 0, 0\.8\)|color\(srgb 0 0 0 \/ 0\.8\))\z/) && now["filter"] == "none"
end
x_button = %(#{default_palette} [data-slot="command-input-wrapper"] > [data-slot="button"])
expect("the close X is a bare 16px X at the end of the input row, no fill, no border, full opacity") do
  now = look.call(x_button)
  wrapper = look.call(%(#{default_palette} [data-slot="command-input-wrapper"]))
  now["width"] == 16 && now["height"] == 16 && now["background"] == clear && now["widths"].uniq == [ "0px" ] &&
    now["opacity"] == "1" && now["color"] == ink && (now["x"] + 16 - (wrapper["x"] + wrapper["width"] - 12)).abs < 1
end
hover x_button
expect("hovering the X draws no fill") { poll.call { look.call(x_button)["background"] == clear } }
press "Escape"
expect("Escape closes it and gives focus back to Open Menu") do
  poll.call { !open_state.call(default_palette) && focused.call(default_trigger) }
end

# The hotkey toggles it.
@page.keyboard.type([ :meta, "j" ])
expect("⌘J opens it") { poll.call { open_state.call(default_palette) } }
@page.keyboard.type([ :meta, "j" ])
expect("⌘J again closes it") { poll.call { !open_state.call(default_palette) } }

# The X closes it.
scroll_to.call(default_trigger)
click default_trigger
expect("it opens again from its trigger") { poll.call { open_state.call(default_palette) } }
wait 0.4
click x_button
expect("a click on the X closes it and gives focus back to Open Menu") do
  poll.call { !open_state.call(default_palette) && focused.call(default_trigger) }
end

# Scrollable: the list scrolls at 300px.
js(%((document.activeElement.blur(), true)))
scroll_to.call(scroll_trigger)
click scroll_trigger
expect("the scrollable palette opens") { poll.call { open_state.call(scroll_palette) } }
expect("its list stops at 300px and scrolls") do
  poll.call do
    list = %(#{scroll_palette} [data-slot="command-list"])
    look.call(list)["height"] == 300 && js(%(document.querySelector(#{list.to_json}).scrollHeight > 300))
  end
end
press "Escape"
expect("Escape closes it and gives focus back to its trigger") do
  poll.call { !open_state.call(scroll_palette) && focused.call(scroll_trigger) }
end

# Dark: the ink follows the page's text, the tint turns navy, the fill and its black words stay.
js(%((document.activeElement.blur(), true)))
js(%((document.documentElement.classList.add("dark"), true)))
scroll_to.call(default_trigger)
click default_trigger
expect("in dark the panel is the navy tint with a light frame and a light shadow") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    navy = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(default_palette)
    open_state.call(default_palette) && dark_ink != ink && navy != tint && now["background"] == navy &&
      now["color"] == dark_ink && now["colors"].uniq == [ dark_ink ] && look.call(panel)["shadow"].include?(dark_ink)
  end
end
expect("and the lit row keeps the main fill and black words inside a light border") do
  poll.call do
    now = look.call(row.call(default_palette, "Calendar"))
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ token.call("color", "var(--foreground)") ]
  end
end
press "Escape"
expect("Escape closes it in dark too") { poll.call { !open_state.call(default_palette) } }
js(%((document.documentElement.classList.remove("dark"), true)))
