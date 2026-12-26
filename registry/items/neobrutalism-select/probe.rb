# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. The docs page's select rests as a trigger in
# the main fill with black words, a 2px ink border, 5px corners and no
# shadow, and opens 4px below onto a panel of the page tint with a 2px ink
# frame, 5px corners and no shadow, at the trigger's width. Its options are
# 36px inside a transparent 2px border and its group label is weight 500
# with no fill; an option under the pointer takes the main fill with black
# words and an ink border, ArrowDown moves that light, Enter chooses and
# closes, and the trigger shows the choice with focus back on it. Escape
# closes the panel and gives focus back. The large list stops at 24rem,
# the disabled select never opens, the chart options lead with 16px icons
# in their own colour, and the chosen option's check sits at the right. In
# dark the ink is the page's text, the tint turns navy, and the fill keeps
# its black words. Every state that follows an event is polled to a
# deadline.
look = lambda do |expression|
  js(<<~JS)
    (() => {
      const element = #{expression};
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, opacity: style.opacity,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        tracking: style.letterSpacing, transform: style.textTransform,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor, style.outlineOffset]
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
      document.querySelector(".neobrutalism-select").append(probe);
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

# A select's trigger, its panel (found through aria-controls, wherever
# Poetry has moved it) and an option of the panel by its words.
trigger = ->(name) { "#neobrutalism-select-#{name}" }
trigger_js = ->(name) { %(document.getElementById("neobrutalism-select-#{name}")) }
panel = ->(name) { %(document.getElementById(#{trigger_js.call(name)}.getAttribute("aria-controls"))) }
option = lambda do |name, words|
  %(Array.from(#{panel.call(name)}.querySelectorAll('[role="option"]')).find((row) => row.textContent.replace(/\\s+/g, " ").trim() === #{words.to_json}))
end
part = ->(within, slot, nth = 0) { %(#{within}.querySelectorAll('[data-slot="#{slot}"]')[#{nth}]) }
shown = ->(expression) { js(%((() => { const element = #{expression}; return !!element && !element.hidden && element.getBoundingClientRect().height > 0; })())) }
open = ->(name) { attr(trigger.call(name), "aria-expanded") == "true" && shown.call(panel.call(name)) }
closed = ->(name) { attr(trigger.call(name), "aria-expanded") == "false" && js(%(#{panel.call(name)}.hidden)) }
focused = ->(expression) { js("document.activeElement === (#{expression})") }
scroll_to = lambda do |name|
  js(%((#{trigger_js.call(name)}.scrollIntoView({ block: "center" }), true)))
  wait 0.2
end

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
clear = "rgba(0, 0, 0, 0)"
face = lambda do |now|
  now["background"] == main && now["color"] == black && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"] == "none"
end
frame = lambda do |now|
  now["background"] == tint && now["color"] == ink && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"] == "none"
end
lit = lambda do |now|
  now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ] && now["widths"].uniq == [ "2px" ]
end
at_rest = lambda do |now|
  now["background"] == clear && now["colors"].uniq == [ clear ] && now["widths"].uniq == [ "2px" ] && now["corners"].uniq == [ "5px" ]
end

# At rest.
expect("every select starts closed") { %w[default large-list disabled with-icon].all? { closed.call(_1) } }
expect("the trigger is the main fill with black words, a 2px ink border, 5px corners and no shadow, 180 by 40") do
  now = look.call(trigger_js.call("default"))
  face.call(now) && now["width"] == 180 && now["height"] == 40 && now["padding"] == "8px 12px" &&
    now["font"] == [ "14px", "20px", "500" ]
end
expect("its placeholder is in the same black, and its chevron 16px in black at full strength") do
  value = look.call(part.call(trigger_js.call("default"), "select-value"))
  chevron = look.call(%(#{trigger_js.call("default")}.querySelector("svg")))
  value["color"] == black && chevron["width"] == 16 && chevron["color"] == black && chevron["opacity"] == "1"
end
expect("the With Icon trigger leads with a 16px dashed circle in black before its placeholder") do
  icon = look.call(%(#{trigger_js.call("with-icon")}.querySelector("svg")))
  icon["width"] == 16 && icon["color"] == black
end
expect("the disabled trigger is at half") { look.call(trigger_js.call("disabled"))["opacity"] == "0.5" }

# The docs page's select: open, look, light, move, choose.
scroll_to.call("default")
click trigger.call("default")
expect("a click on the trigger opens its panel, moved out of the demo to the end of the page") do
  poll.call do
    open.call("default") && js(%(!document.querySelector(".neobrutalism-select").contains(#{panel.call("default")})))
  end
end
expect("the panel is the page tint in the page's text, a 2px ink frame, 5px corners, no shadow, 180px wide, 4px below the trigger") do
  poll.call do
    now = look.call(panel.call("default"))
    button = look.call(trigger_js.call("default"))
    frame.call(now) && now["width"] == 180 && (now["y"] - (button["y"] + button["height"])).round(1) == 4 &&
      (now["x"] - button["x"]).abs < 0.5
  end
end
expect("the theme's frosted layer under the panel is gone, and the list holds 4px of padding") do
  js(%(getComputedStyle(#{panel.call("default")}, "::before").display)) == "none" &&
    look.call(part.call(panel.call("default"), "select-viewport"))["padding"] == "4px"
end
expect("the label is 14px on 20px at weight 500 with no fill, 6px 32px 6px 8px inside a transparent 2px border") do
  now = look.call(part.call(panel.call("default"), "select-label"))
  now["font"] == [ "14px", "20px", "500" ] && now["background"] == clear && now["color"] == ink &&
    now["padding"] == "6px 32px 6px 8px" && now["colors"].uniq == [ clear ] && now["widths"].uniq == [ "2px" ] &&
    now["height"] == 36 && now["transform"] == "none"
end
expect("an option at rest is 36px high and 168px wide, 14px on 20px at weight 500, inside a transparent 2px border with 5px corners") do
  now = look.call(option.call("default", "Blueberry"))
  at_rest.call(now) && now["height"] == 36 && now["width"] == 168 && now["font"] == [ "14px", "20px", "500" ] &&
    now["padding"] == "6px 32px 6px 8px" && now["tracking"] == "normal" && now["transform"] == "none"
end
expect("opened by a click with nothing chosen, no option is lit, though Poetry's focus sits on Apple") do
  focused.call(option.call("default", "Apple")) &&
    %w[Apple Banana Blueberry Grapes Pineapple].all? { at_rest.call(look.call(option.call("default", _1))) }
end

hover text: "Banana"
expect("the option under the pointer takes the main fill with black words and an ink border") do
  poll.call { lit.call(look.call(option.call("default", "Banana"))) }
end
expect("the options around it stay at rest, so nothing moves") do
  at_rest.call(look.call(option.call("default", "Apple"))) && at_rest.call(look.call(option.call("default", "Blueberry"))) &&
    look.call(option.call("default", "Banana"))["height"] == 36
end
press "ArrowDown"
expect("ArrowDown moves the keyboard's light to Blueberry; Banana, under the resting pointer, stays lit as the original's hover keeps it") do
  poll.call do
    focused.call(option.call("default", "Blueberry")) && lit.call(look.call(option.call("default", "Blueberry"))) &&
      lit.call(look.call(option.call("default", "Banana"))) && at_rest.call(look.call(option.call("default", "Apple")))
  end
end
press "Enter"
expect("Enter chooses Blueberry: the panel closes, the trigger shows it in black, and focus is back on the trigger") do
  poll.call do
    closed.call("default") && text(%(#{trigger.call("default")} [data-slot="select-value"])) == "Blueberry" &&
      focused.call(trigger_js.call("default")) && look.call(part.call(trigger_js.call("default"), "select-value"))["color"] == black
  end
end
expect("keyboard focus on the trigger draws a 2px ink outline 2px off it, with no ring") do
  poll.call do
    now = look.call(trigger_js.call("default"))
    now["outline"] == [ "solid", "2px", ink, "2px" ] && now["shadow"] == "none" && now["colors"].uniq == [ ink ]
  end
end

# Open again: the chosen option carries its check at the right; Escape
# closes. The pointer moves off first, onto the caption above the trigger:
# left where Banana was, it would light the option that opens under it.
hover text: "Default"
press "Enter"
expect("Enter on the trigger opens it again, the light on the chosen Blueberry") do
  poll.call { open.call("default") && focused.call(option.call("default", "Blueberry")) }
end
expect("its check is 16px in a 14px box 8px in from the right, in the lit option's black") do
  poll.call do
    row = look.call(option.call("default", "Blueberry"))
    box = look.call(part.call(option.call("default", "Blueberry"), "select-item-indicator"))
    check = look.call(%(#{part.call(option.call("default", "Blueberry"), "select-item-indicator")}.querySelector("svg")))
    box["width"] == 14 && ((row["x"] + row["width"] - 2) - (box["x"] + box["width"])).round(1) == 8 &&
      check["width"] == 16 && check["color"] == black
  end
end
press "Escape"
expect("Escape closes it and gives focus back to the trigger") do
  poll.call { closed.call("default") && focused.call(trigger_js.call("default")) }
end

# The large list stops at 24rem.
js(%((document.activeElement.blur(), true)))
scroll_to.call("large-list")
click trigger.call("large-list")
expect("the large list opens onto the same panel, 384px tall at most, its first option at the top") do
  poll.call do
    now = look.call(panel.call("large-list"))
    open.call("large-list") && frame.call(now) && now["height"] <= 384 && now["height"] > 300
  end
end
press "Escape"
expect("Escape closes the large list") { poll.call { closed.call("large-list") } }

# The disabled select never opens.
js(%((document.activeElement.blur(), true)))
scroll_to.call("disabled")
click trigger.call("disabled")
wait 0.3
expect("a click on the disabled trigger leaves its panel closed") { closed.call("disabled") }

# With Icon: each option leads with its chart's icon in its own colour.
scroll_to.call("with-icon")
click trigger.call("with-icon")
expect("the chart select opens, each option leading with a 16px icon in the page's text") do
  poll.call do
    open.call("with-icon") && %w[Line Bar Pie].all? do |words|
      icon = look.call(%(#{option.call("with-icon", words)}.querySelector('[data-slot="select-item-text"] svg')))
      icon["width"] == 16 && icon["color"] == ink
    end
  end
end
hover text: "Bar"
expect("a lit chart option paints its icon black with its words") do
  poll.call do
    lit.call(look.call(option.call("with-icon", "Bar"))) &&
      look.call(%(#{option.call("with-icon", "Bar")}.querySelector('[data-slot="select-item-text"] svg')))["color"] == black
  end
end
click text: "Bar"
expect("a click on Bar chooses it: the panel closes, the trigger reads Bar, the dashed circle is gone, and focus is on the trigger") do
  poll.call do
    closed.call("with-icon") && text(%(#{trigger.call("with-icon")} [data-slot="select-value"])) == "Bar" &&
      !visible?(%(#{trigger.call("with-icon")} > svg:first-child)) && focused.call(trigger_js.call("with-icon"))
  end
end

# Dark: the ink follows the page's text, the tint turns navy, the fill and its black words stay.
js(%((document.activeElement.blur(), true)))
js(%((document.documentElement.classList.add("dark"), true)))
scroll_to.call("default")
click trigger.call("default")
expect("in dark the trigger keeps the main fill and black words inside a light border") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(trigger_js.call("default"))
    dark_ink != ink && now["background"] == main && now["color"] == black && now["colors"].uniq == [ dark_ink ]
  end
end
expect("and the panel is the navy tint in the light text with a light frame") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    navy = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(panel.call("default"))
    open.call("default") && navy != tint && now["background"] == navy && now["color"] == dark_ink &&
      now["colors"].uniq == [ dark_ink ]
  end
end
hover text: "Grapes"
expect("a lit option keeps the main fill and black words inside a light border") do
  poll.call do
    now = look.call(option.call("default", "Grapes"))
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ token.call("color", "var(--foreground)") ]
  end
end
press "Escape"
expect("Escape closes it in dark too") { poll.call { closed.call("default") } }
js(%((document.documentElement.classList.remove("dark"), true)))
