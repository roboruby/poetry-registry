# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. The bar is 44px of the page tint in a 2px ink
# frame with 5px corners; its triggers are bold 14px inside a transparent
# border. A click on File opens its panel at the end of the page, the
# panel wearing the same frame with no shadow and the trigger the main
# fill, and lights no row; a row under the pointer takes the main fill
# with black words and an ink border, ArrowRight moves to Edit's menu and
# Escape closes it and returns focus to the trigger. ArrowDown on a trigger
# opens its menu with the first row lit. A checkbox row flips its state, a
# submenu's panel wears the same look and the disabled row does nothing.
# In dark the ink is the page's text, the tint turns navy, and the fill
# keeps its black words. Every state that follows an event is polled to a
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
        tracking: style.letterSpacing, transform: style.textTransform, gap: style.columnGap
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
      document.querySelector(".neobrutalism-menubar").append(probe);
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

# A bar, a menu's trigger, its panel (found through aria-controls, wherever
# Poetry has moved it) and a row of the panel by the words it starts with.
bar_of = ->(bar) { %(#neobrutalism-menubar-#{bar}) }
trigger = ->(bar, menu) { %(#neobrutalism-menubar-#{bar} [data-slot="menubar-trigger"][data-value="#{menu}"]) }
panel_of = ->(opener) { %(document.getElementById(document.querySelector(#{opener.to_json}).getAttribute("aria-controls"))) }
panel = ->(bar, menu) { panel_of.call(trigger.call(bar, menu)) }
row_in = lambda do |within, words|
  %(Array.from(#{within}.querySelectorAll('[role^="menuitem"]')).find((row) => row.textContent.replace(/\\s+/g, " ").trim().startsWith(#{words.to_json})))
end
row = ->(bar, menu, words) { row_in.call(panel.call(bar, menu), words) }
part = ->(within, slot, nth = 0) { %(#{within}.querySelectorAll('[data-slot="#{slot}"]')[#{nth}]) }
shown = ->(expression) { js(%((() => { const element = #{expression}; return !!element && !element.hidden && element.getBoundingClientRect().height > 0; })())) }
open = ->(bar, menu) { attr(trigger.call(bar, menu), "aria-expanded") == "true" && shown.call(panel.call(bar, menu)) }
closed = ->(bar, menu) { attr(trigger.call(bar, menu), "aria-expanded") == "false" && js(%(#{panel.call(bar, menu)}.hidden)) }
focused = ->(expression) { js("document.activeElement === (#{expression})") }
trigger_node = ->(bar, menu) { %(document.querySelector(#{trigger.call(bar, menu).to_json})) }
scroll_to = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end

# Tags a row with an id so the pointer can find it by a selector.
tag = lambda do |expression, id|
  js(%((#{expression}.id = #{id.to_json}, true)))
  "##{id}"
end

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
clear = "rgba(0, 0, 0, 0)"
frame = lambda do |now|
  now["background"] == tint && now["color"] == ink && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"] == "none" && now["padding"] == "4px"
end
lit = lambda do |now|
  now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ] && now["widths"].uniq == [ "2px" ]
end
at_rest = lambda do |now|
  now["background"] == clear && now["colors"].uniq == [ clear ] && now["widths"].uniq == [ "2px" ] && now["corners"].uniq == [ "5px" ]
end

# The bar and its triggers at rest.
expect("every menu starts closed") do
  [ %w[default file], %w[default edit], %w[checkbox view], %w[submenu file] ].all? { |bar, menu| closed.call(bar, menu) }
end
expect("the bar is 44px high, the page tint in the page's text, a 2px ink frame, 5px corners, 4px of padding and of space, no shadow") do
  now = look.call(%(document.querySelector(#{bar_of.call("default").to_json})))
  now["height"] == 44 && now["background"] == tint && now["color"] == ink && now["widths"].uniq == [ "2px" ] &&
    now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none" && now["padding"] == "4px" &&
    now["gap"] == "4px"
end
expect("a trigger is 36px high, bold 14px on 20px, 6px by 12px inside a transparent 2px border with 5px corners") do
  now = look.call(trigger_node.call("default", "file"))
  at_rest.call(now) && now["height"] == 36 && now["font"] == [ "14px", "20px", "700" ] && now["padding"] == "6px 12px" &&
    now["color"] == ink
end

# File: a click opens it, with no row lit.
scroll_to.call(trigger.call("default", "file"))
click trigger.call("default", "file")
expect("a click on File opens its menu, the panel moved out of the bar to the end of the page and wearing the class") do
  poll.call do
    open.call("default", "file") &&
      js(%(#{panel.call("default", "file")}.parentElement === document.body && #{panel.call("default", "file")}.classList.contains("neobrutalism-menubar")))
  end
end
expect("File takes the main fill with black words and an ink border") do
  poll.call { lit.call(look.call(trigger_node.call("default", "file"))) }
end
expect("the panel is the page tint in the page's text, a 2px ink frame, 5px corners, 4px of padding, no shadow, 192px wide") do
  now = look.call(panel.call("default", "file"))
  frame.call(now) && now["width"] == 192
end
expect("the theme's frosted layer under the panel is gone") do
  js(%(getComputedStyle(#{panel.call("default", "file")}, "::before").display)) == "none"
end
expect("no row is lit after a click opens the menu") do
  %w[New\ Tab New\ Window Share Print...].all? { |words| at_rest.call(look.call(row.call("default", "file", words))) }
end
expect("a row at rest is 36px high, 14px on 20px at weight 500, 6px by 8px inside a transparent 2px border with 5px corners") do
  now = look.call(row.call("default", "file", "New Tab"))
  at_rest.call(now) && now["height"] == 36 && now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "6px 8px" &&
    now["tracking"] == "normal" && now["transform"] == "none"
end
expect("a shortcut is 12px with wide tracking in the row's colour") do
  hint = look.call(part.call(row.call("default", "file", "New Tab"), "menubar-shortcut"))
  hint["color"] == ink && hint["font"] == [ "12px", "16px", "500" ] && hint["tracking"] == "1.2px"
end
expect("a separator is a 2px rule of ink running to the frame") do
  now = look.call(part.call(panel.call("default", "file"), "menubar-separator"))
  now["height"] == 2 && now["background"] == ink && now["width"] == 188
end
expect("the disabled New Incognito Window row is at half") do
  look.call(row.call("default", "file", "New Incognito Window"))["opacity"] == "0.5"
end
expect("a submenu's row has 12px at its sides and a 16px chevron") do
  now = look.call(row.call("default", "file", "Share"))
  chevron = look.call(%(#{row.call("default", "file", "Share")}.querySelector("svg")))
  now["padding"] == "6px 12px" && now["height"] == 36 && chevron["width"] == 16
end

hover tag.call(row.call("default", "file", "New Tab"), "probe-row")
expect("the row under the pointer takes the main fill with black words, an ink border and its shortcut in black") do
  poll.call do
    now = look.call(row.call("default", "file", "New Tab"))
    hint = look.call(part.call(row.call("default", "file", "New Tab"), "menubar-shortcut"))
    lit.call(now) && hint["color"] == black
  end
end
expect("the rows around it stay at rest and the same height") do
  at_rest.call(look.call(row.call("default", "file", "New Window"))) && look.call(row.call("default", "file", "New Tab"))["height"] == 36
end

# The bar's own arrows: ArrowRight crosses to Edit.
press "ArrowRight"
expect("ArrowRight moves to Edit's menu, File's closing and Edit's opening") do
  poll.call { open.call("default", "edit") && closed.call("default", "file") }
end
expect("Edit's panel wears the same frame and the Edit trigger the main fill") do
  poll.call { frame.call(look.call(panel.call("default", "edit"))) && lit.call(look.call(trigger_node.call("default", "edit"))) }
end
press "Escape"
expect("Escape closes it and gives focus back to its trigger") do
  poll.call { closed.call("default", "edit") && focused.call(trigger_node.call("default", "edit")) }
end

# ArrowDown from a focused trigger opens with the first row lit.
js(%((document.activeElement.blur(), true)))
focus trigger.call("default", "file")
press "ArrowDown"
expect("ArrowDown on File opens it with New Tab lit") do
  poll.call do
    open.call("default", "file") && focused.call(row.call("default", "file", "New Tab")) &&
      lit.call(look.call(row.call("default", "file", "New Tab")))
  end
end
press "Escape"
expect("Escape closes it and gives focus back to File") do
  poll.call { closed.call("default", "file") && focused.call(trigger_node.call("default", "file")) }
end

# The first bar's submenu.
js(%((document.activeElement.blur(), true)))
click trigger.call("default", "file")
expect("File opens again") { poll.call { open.call("default", "file") } }
share = row.call("default", "file", "Share")
hover tag.call(share, "probe-share")
sub_opener = %(#neobrutalism-menubar-default [data-slot="menubar-trigger"][data-value="file"])
expect("hovering Share opens its submenu, a panel on body wearing the class and the same look") do
  poll.call do
    sub_panel = %(document.getElementById(#{share}.getAttribute("aria-controls")))
    attr_open = js(%(#{share}.getAttribute("aria-expanded"))) == "true"
    attr_open && shown.call(sub_panel) && js(%(#{sub_panel}.parentElement === document.body && #{sub_panel}.classList.contains("neobrutalism-menubar"))) &&
      frame.call(look.call(sub_panel))
  end
end
sub_panel = %(document.getElementById(#{share}.getAttribute("aria-controls")))
expect("the submenu's panel is at least 128px wide, beside its row, and Share stays lit") do
  poll.call do
    now = look.call(sub_panel)
    row_box = look.call(share)
    now["width"] >= 128 && now["x"] >= row_box["x"] + row_box["width"] - 1 && lit.call(row_box)
  end
end
press "ArrowRight"
expect("ArrowRight moves into the submenu: Email link is lit") do
  poll.call { focused.call(row_in.call(sub_panel, "Email link")) && lit.call(look.call(row_in.call(sub_panel, "Email link"))) }
end
press "Escape"
expect("Escape closes the submenu and gives focus back to Share") do
  poll.call { js(%(#{share}.getAttribute("aria-expanded"))) == "false" && focused.call(share) }
end
press "Escape"
expect("Escape again closes the menu") { poll.call { closed.call("default", "file") } }
note("sub opener", sub_opener)

# Disabled row: a click does nothing.
js(%((document.activeElement.blur(), true)))
click trigger.call("default", "file")
expect("File opens for the disabled row") { poll.call { open.call("default", "file") } }
js(%(window.__neobrutalismMenubarClicks = 0, #{row.call("default", "file", "New Incognito Window")}.addEventListener("click", () => window.__neobrutalismMenubarClicks += 1), true))
click tag.call(row.call("default", "file", "New Incognito Window"), "probe-disabled")
wait 0.3
expect("clicking the disabled row does nothing: the menu stays open and the row is not lit") do
  open.call("default", "file") && at_rest.call(look.call(row.call("default", "file", "New Incognito Window")))
end
press "Escape"
expect("Escape closes it") { poll.call { closed.call("default", "file") } }

# Checkbox: the check at the left, a toggle that keeps the menu open.
js(%((document.activeElement.blur(), true)))
scroll_to.call(trigger.call("checkbox", "view"))
click trigger.call("checkbox", "view")
expect("View opens, its panel 256px wide") do
  poll.call { open.call("checkbox", "view") && look.call(panel.call("checkbox", "view"))["width"] == 256 }
end
expect("a checkbox row keeps 32px on the left, its check box 14px and 8px in from the row's edge") do
  status = look.call(row.call("checkbox", "view", "Always Show Bookmarks"))
  mark = look.call(part.call(row.call("checkbox", "view", "Always Show Full"), "menubar-checkbox-item-indicator"))
  edge = look.call(row.call("checkbox", "view", "Always Show Full"))
  status["padding"] == "6px 8px 6px 32px" && status["height"] == 36 && mark["width"] == 14 && (mark["x"] - edge["x"]).abs.between?(9.5, 10.5)
end
expect("an inset row lines up at 32px and the disabled Force Reload is at half") do
  look.call(row.call("checkbox", "view", "Reload"))["padding"] == "6px 8px 6px 32px" &&
    look.call(row.call("checkbox", "view", "Force Reload"))["opacity"] == "0.5"
end
expect("Always Show Bookmarks Bar starts unchecked") do
  js(%(#{row.call("checkbox", "view", "Always Show Bookmarks")}.getAttribute("aria-checked"))) == "false"
end
click tag.call(row.call("checkbox", "view", "Always Show Bookmarks"), "probe-bookmarks")
expect("a click on a checkbox row checks it and the menu stays open") do
  poll.call { js(%(#{row.call("checkbox", "view", "Always Show Bookmarks")}.getAttribute("aria-checked"))) == "true" && open.call("checkbox", "view") }
end
expect("its check shows at the left in the lit row's black") do
  poll.call do
    mark = part.call(row.call("checkbox", "view", "Always Show Bookmarks"), "menubar-checkbox-item-indicator")
    shown.call(mark) && look.call(%(#{mark}.querySelector("svg")))["color"] == black
  end
end
click "#probe-bookmarks"
expect("a second click unchecks it") do
  poll.call { js(%(#{row.call("checkbox", "view", "Always Show Bookmarks")}.getAttribute("aria-checked"))) == "false" }
end
press "Escape"
expect("Escape closes it and gives focus back to View") do
  poll.call { closed.call("checkbox", "view") && focused.call(trigger_node.call("checkbox", "view")) }
end

# Radio: the dot at the left on the server's chosen value.
js(%((document.activeElement.blur(), true)))
scroll_to.call(trigger.call("radio", "profiles"))
click trigger.call("radio", "profiles")
expect("Profiles opens, Benoit marked with its dot and Andy not") do
  poll.call do
    open.call("radio", "profiles") &&
      shown.call(part.call(row.call("radio", "profiles", "Benoit"), "menubar-radio-item-indicator")) &&
      !shown.call(part.call(row.call("radio", "profiles", "Andy"), "menubar-radio-item-indicator"))
  end
end
expect("a radio row keeps 32px on the left and the dot is 8px wide") do
  dot = look.call(%(#{part.call(row.call("radio", "profiles", "Benoit"), "menubar-radio-item-indicator")}.querySelector("svg")))
  look.call(row.call("radio", "profiles", "Benoit"))["padding"] == "6px 8px 6px 32px" && dot["width"] == 8
end
click tag.call(row.call("radio", "profiles", "Luis"), "probe-luis")
expect("a click on Luis moves the mark") do
  poll.call do
    js(%(#{row.call("radio", "profiles", "Luis")}.getAttribute("aria-checked"))) == "true" &&
      js(%(#{row.call("radio", "profiles", "Benoit")}.getAttribute("aria-checked"))) == "false"
  end
end
press "Escape"
expect("Escape closes it") { poll.call { closed.call("radio", "profiles") } }

# Icons.
js(%((document.activeElement.blur(), true)))
scroll_to.call(trigger.call("icons", "file"))
click trigger.call("icons", "file")
expect("With Icons opens, each icon 16px in the row's colour") do
  poll.call do
    open.call("icons", "file") &&
      (icon = look.call(%(#{row.call("icons", "file", "New File")}.querySelector("svg")))) &&
      icon["width"] == 16 && icon["color"] == ink
  end
end
press "Escape"
expect("Escape closes it") { poll.call { closed.call("icons", "file") } }

# Dark: the ink follows the page's text, the tint turns navy, the fill and its black words stay.
js(%((document.activeElement.blur(), true)))
js(%((document.documentElement.classList.add("dark"), true)))
scroll_to.call(trigger.call("default", "file"))
click trigger.call("default", "file")
expect("in dark the bar and the panel are the navy tint in the light text with a light frame") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    navy = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(panel.call("default", "file"))
    bar = look.call(%(document.querySelector(#{bar_of.call("default").to_json})))
    open.call("default", "file") && dark_ink != ink && navy != tint && now["background"] == navy && now["color"] == dark_ink &&
      now["colors"].uniq == [ dark_ink ] && bar["background"] == navy && bar["colors"].uniq == [ dark_ink ]
  end
end
hover tag.call(row.call("default", "file", "New Window"), "probe-row-dark")
expect("and a lit row keeps the main fill and black words inside a light border") do
  poll.call do
    now = look.call(row.call("default", "file", "New Window"))
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ token.call("color", "var(--foreground)") ]
  end
end
press "Escape"
expect("Escape closes it in dark too") { poll.call { closed.call("default", "file") } }
js(%((document.documentElement.classList.remove("dark"), true)))
