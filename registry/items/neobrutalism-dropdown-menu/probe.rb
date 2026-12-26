# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. The docs page's menu opens from its flat blue
# trigger onto a panel of the page tint with a 2px ink frame, 5px corners
# and no shadow; its rows are 36px inside a transparent 2px border, its
# label bold, its separators 2px of ink, its icons and shortcuts in the
# text colour. A row under the pointer takes the main fill with black words
# and an ink border, ArrowDown moves that light, and the disabled row is at
# half. The submenu's panel wears the same look and its row stays lit while
# it is open; Escape closes the submenu, then the menu, and focus goes back
# to each trigger in turn. A checkbox row toggles its check at the left and
# keeps the menu open, the radio menu marks Bottom, and the button group's
# menu opens from its trigger onto the same panel. In dark the ink is the
# page's text, the tint turns navy, and the fill keeps its black words.
# Every state that follows an event is polled to a deadline.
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
        tracking: style.letterSpacing, transform: style.textTransform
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
      document.querySelector(".neobrutalism-dropdown-menu").append(probe);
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

# A menu's trigger, its panel (found through aria-controls, wherever Poetry
# has moved it) and a row of the panel by the words it starts with.
trigger = ->(menu) { %(#neobrutalism-dropdown-menu-#{menu} [data-slot="dropdown-menu-trigger"]) }
panel_of = ->(opener) { %(document.getElementById(document.querySelector(#{opener.to_json}).getAttribute("aria-controls"))) }
panel = ->(menu) { panel_of.call(trigger.call(menu)) }
row_in = lambda do |within, words|
  %(Array.from(#{within}.querySelectorAll('[role^="menuitem"]')).find((row) => row.textContent.replace(/\\s+/g, " ").trim().startsWith(#{words.to_json})))
end
row = ->(menu, words) { row_in.call(panel.call(menu), words) }
part = ->(within, slot, nth = 0) { %(#{within}.querySelectorAll('[data-slot="#{slot}"]')[#{nth}]) }
shown = ->(expression) { js(%((() => { const element = #{expression}; return !!element && !element.hidden && element.getBoundingClientRect().height > 0; })())) }
open = ->(menu) { attr(trigger.call(menu), "aria-expanded") == "true" && shown.call(panel.call(menu)) }
closed = ->(menu) { attr(trigger.call(menu), "aria-expanded") == "false" && js(%(#{panel.call(menu)}.hidden)) }
focused = ->(expression) { js("document.activeElement === (#{expression})") }
scroll_to = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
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

# The docs page's menu.
expect("every menu starts closed") { %w[default checkboxes radio more].all? { closed.call(_1) } }
scroll_to.call(trigger.call("default"))
click trigger.call("default")
expect("a click on Open opens its menu, the panel moved out of the demo to the end of the page") do
  poll.call do
    open.call("default") &&
      js(%(!document.getElementById("neobrutalism-dropdown-menu-default").contains(#{panel.call("default")})))
  end
end
expect("the panel is the page tint in the page's text, a 2px ink frame, 5px corners, 4px of padding, no shadow, 224px wide") do
  now = look.call(panel.call("default"))
  frame.call(now) && now["width"] == 224
end
expect("the theme's frosted layer under the panel is gone") do
  js(%(getComputedStyle(#{panel.call("default")}, "::before").display)) == "none"
end
expect("a row at rest is 36px high, 14px on 20px at weight 500, 6px by 8px inside a transparent 2px border with 5px corners") do
  now = look.call(row.call("default", "Billing"))
  at_rest.call(now) && now["height"] == 36 && now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "6px 8px" &&
    now["tracking"] == "normal" && now["transform"] == "none"
end
expect("its icon is 16px in the page's text, not muted, and its shortcut 12px with wide tracking in the same colour") do
  icon = look.call(%(#{row.call("default", "Billing")}.querySelector("svg")))
  hint = look.call(part.call(row.call("default", "Billing"), "dropdown-menu-shortcut"))
  icon["width"] == 16 && icon["color"] == ink && hint["color"] == ink && hint["font"] == [ "12px", "16px", "500" ] &&
    hint["tracking"] == "1.2px"
end
expect("the label is bold 14px on 20px, 6px by 8px, in the page's text") do
  now = look.call(part.call(panel.call("default"), "dropdown-menu-label"))
  now["font"] == [ "14px", "20px", "700" ] && now["padding"] == "6px 8px" && now["color"] == ink && now["transform"] == "none"
end
expect("a separator is a 2px rule of ink running to the frame") do
  now = look.call(part.call(panel.call("default"), "dropdown-menu-separator"))
  now["height"] == 2 && now["background"] == ink && now["width"] == 220
end
expect("the disabled API row is at half") { look.call(row.call("default", "API"))["opacity"] == "0.5" }

hover text: "Profile"
expect("the row under the pointer takes the main fill with black words and an ink border, its icon and shortcut in black") do
  poll.call do
    now = look.call(row.call("default", "Profile"))
    icon = look.call(%(#{row.call("default", "Profile")}.querySelector("svg")))
    hint = look.call(part.call(row.call("default", "Profile"), "dropdown-menu-shortcut"))
    lit.call(now) && icon["color"] == black && hint["color"] == black
  end
end
expect("the rows around it stay at rest, so nothing moves") do
  at_rest.call(look.call(row.call("default", "Billing"))) && look.call(row.call("default", "Profile"))["height"] == 36
end
press "ArrowDown"
expect("ArrowDown moves the light to Billing and Profile goes back to rest") do
  poll.call do
    focused.call(row.call("default", "Billing")) && lit.call(look.call(row.call("default", "Billing"))) &&
      at_rest.call(look.call(row.call("default", "Profile")))
  end
end

# The submenu.
invite = row.call("default", "Invite users")
hover text: "Invite users"
expect("hovering Invite users opens its submenu") do
  poll.call { attr('[data-slot="dropdown-menu-sub-trigger"]', "aria-expanded") == "true" && shown.call(panel_of.call('[data-slot="dropdown-menu-sub-trigger"]')) }
end
sub_panel = panel_of.call('[data-slot="dropdown-menu-sub-trigger"]')
expect("the submenu's panel wears the same look and settles at least 128px wide, beside its row") do
  poll.call do
    now = look.call(sub_panel)
    row_box = look.call(invite)
    frame.call(now) && now["width"] >= 128 && (now["x"] - (row_box["x"] + row_box["width"])).abs < 1 && (now["y"] - row_box["y"]).abs < 1
  end
end
press "ArrowRight"
expect("ArrowRight moves into the submenu: Email lights up and Invite users stays lit while its submenu is open") do
  poll.call do
    focused.call(row_in.call(sub_panel, "Email")) && lit.call(look.call(row_in.call(sub_panel, "Email"))) &&
      lit.call(look.call(invite))
  end
end
expect("the submenu's separator is a 2px rule of ink too") do
  now = look.call(part.call(sub_panel, "dropdown-menu-separator"))
  now["height"] == 2 && now["background"] == ink
end
press "Escape"
expect("Escape closes the submenu and gives focus back to its row") do
  poll.call { attr('[data-slot="dropdown-menu-sub-trigger"]', "aria-expanded") == "false" && focused.call(invite) }
end
press "Escape"
expect("Escape again closes the menu and gives focus back to Open") do
  poll.call { closed.call("default") && focused.call(%(document.querySelector(#{trigger.call("default").to_json}))) }
end

# Checkboxes: the check at the left, a toggle that keeps the menu open.
js(%((document.activeElement.blur(), true)))
scroll_to.call(trigger.call("checkboxes"))
click trigger.call("checkboxes")
expect("Checkboxes opens its menu") { poll.call { open.call("checkboxes") } }
expect("a checkbox row keeps 32px on the left, its check 14px in a box 10px in from the row's edge") do
  status = look.call(row.call("checkboxes", "Status Bar"))
  mark = look.call(part.call(row.call("checkboxes", "Status Bar"), "dropdown-menu-checkbox-item-indicator"))
  status["padding"] == "6px 8px 6px 32px" && status["height"] == 36 && mark["width"] == 14 && (mark["x"] - status["x"]).abs.between?(9.5, 10.5)
end
expect("the disabled Activity Bar row is at half") { look.call(row.call("checkboxes", "Activity Bar"))["opacity"] == "0.5" }
click text: "Panel"
expect("a click on Panel checks it and the menu stays open") do
  poll.call { js(%(#{row.call("checkboxes", "Panel")}.getAttribute("aria-checked"))) == "true" && open.call("checkboxes") }
end
expect("its check shows at the left in the lit row's black") do
  poll.call do
    mark = part.call(row.call("checkboxes", "Panel"), "dropdown-menu-checkbox-item-indicator")
    shown.call(mark) && look.call(%(#{mark}.querySelector("svg")))["color"] == black
  end
end
press "Escape"
expect("Escape closes it and gives focus back to its trigger") do
  poll.call { closed.call("checkboxes") && focused.call(%(document.querySelector(#{trigger.call("checkboxes").to_json}))) }
end

# Radio: the inset label and the dot.
js(%((document.activeElement.blur(), true)))
scroll_to.call(trigger.call("radio"))
click trigger.call("radio")
expect("Radio Group opens its menu, the inset label 32px in, Bottom marked with its dot") do
  poll.call do
    open.call("radio") && look.call(part.call(panel.call("radio"), "dropdown-menu-label"))["padding"] == "6px 8px 6px 32px" &&
      shown.call(part.call(row.call("radio", "Bottom"), "dropdown-menu-radio-item-indicator")) &&
      !shown.call(part.call(row.call("radio", "Top"), "dropdown-menu-radio-item-indicator"))
  end
end
press "Escape"
expect("Escape closes it") { poll.call { closed.call("radio") } }

# The button group's menu.
js(%((document.activeElement.blur(), true)))
scroll_to.call(trigger.call("more"))
click trigger.call("more")
expect("the group's chevron opens its menu onto the same panel") do
  poll.call { open.call("more") && frame.call(look.call(panel.call("more"))) }
end
hover text: "Uninstall"
expect("its rows light up the same way") { poll.call { lit.call(look.call(row.call("more", "Uninstall"))) } }
press "Escape"
expect("Escape closes it and gives focus back to the chevron") do
  poll.call { closed.call("more") && focused.call(%(document.querySelector(#{trigger.call("more").to_json}))) }
end

# Dark: the ink follows the page's text, the tint turns navy, the fill and its black words stay.
js(%((document.activeElement.blur(), true)))
js(%((document.documentElement.classList.add("dark"), true)))
scroll_to.call(trigger.call("default"))
click trigger.call("default")
expect("in dark the panel is the navy tint in the light text with a light frame") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    navy = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(panel.call("default"))
    open.call("default") && dark_ink != ink && navy != tint && now["background"] == navy && now["color"] == dark_ink &&
      now["colors"].uniq == [ dark_ink ]
  end
end
hover text: "Settings"
expect("and a lit row keeps the main fill and black words inside a light border") do
  poll.call do
    now = look.call(row.call("default", "Settings"))
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ token.call("color", "var(--foreground)") ]
  end
end
press "Escape"
expect("Escape closes it in dark too") { poll.call { closed.call("default") } }
js(%((document.documentElement.classList.remove("dark"), true)))
