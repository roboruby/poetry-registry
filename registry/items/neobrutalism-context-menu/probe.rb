# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. A right click on the dashed surface opens the
# docs page's menu onto a panel of the page tint with a 2px ink frame, 5px
# corners and no shadow; its rows are 36px inside a transparent 2px border,
# its label at weight 500 inside the same border, its separators 2px of
# ink. A row under the pointer takes the main fill with black words and an
# ink border, the submenu's panel wears the same look and its row stays lit
# while it is open, a checkbox row keeps the menu open, and Escape closes
# the menu and gives focus back. The destructive menu's Delete is red at
# rest and lit a red fill with white words. In dark the ink is the page's
# text and the tint turns navy. Every state that follows an event is polled
# to a deadline.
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
      document.querySelector(".neobrutalism-context-menu").append(probe);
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

surface = ->(menu) { %(#neobrutalism-context-menu-#{menu} [data-slot="context-menu-trigger"]) }
panel_of = ->(opener) { %(document.getElementById(document.querySelector(#{opener.to_json}).getAttribute("aria-controls"))) }
panel = ->(menu) { panel_of.call(surface.call(menu)) }
row_in = lambda do |within, words|
  %(Array.from(#{within}.querySelectorAll('[role^="menuitem"]')).find((row) => row.textContent.replace(/\\s+/g, " ").trim().startsWith(#{words.to_json})))
end
row = ->(menu, words) { row_in.call(panel.call(menu), words) }
part = ->(within, slot, nth = 0) { %(#{within}.querySelectorAll('[data-slot="#{slot}"]')[#{nth}]) }
shown = ->(expression) { js(%((() => { const element = #{expression}; return !!element && !element.hidden && element.getBoundingClientRect().height > 0; })())) }
open = ->(menu) { js(%(document.querySelector(#{surface.call(menu).to_json}).hasAttribute("data-popup-open"))) && shown.call(panel.call(menu)) }
closed = ->(menu) { !js(%(document.querySelector(#{surface.call(menu).to_json}).hasAttribute("data-popup-open"))) && js(%(#{panel.call(menu)}.hidden)) }
focused = ->(expression) { js("document.activeElement === (#{expression})") }
# A right click at the surface's centre.
right_click = lambda do |menu|
  js(%(document.querySelector(#{surface.call(menu).to_json}).scrollIntoView({ block: "center" })))
  wait 0.2
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{surface.call(menu).to_json});
      const box = element.getBoundingClientRect();
      const x = box.left + box.width / 2, y = box.top + box.height / 2;
      element.dispatchEvent(new MouseEvent("contextmenu", { bubbles: true, cancelable: true, button: 2, clientX: x, clientY: y }));
      return true;
    })()
  JS
end

# Rests the pointer on a row whose words share its box with a shortcut.
hover_row = lambda do |menu, words|
  js(%(document.querySelectorAll("[data-probe-row]").forEach((marked) => marked.removeAttribute("data-probe-row"))))
  js(%((#{row.call(menu, words)}).setAttribute("data-probe-row", ""), true))
  hover '[data-probe-row]'
end
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")
white = token.call("color", "oklch(100% 0 0)")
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

expect("both menus start closed") { %w[default destructive].all? { closed.call(_1) } }
right_click.call("default")
expect("a right click on the surface opens its menu, the panel moved out of the demo to the end of the page") do
  poll.call do
    open.call("default") && js(%(!document.getElementById("neobrutalism-context-menu-default").contains(#{panel.call("default")})))
  end
end
expect("the panel is the page tint in the page's text, a 2px ink frame, 5px corners, 4px of padding, no shadow, 256px wide") do
  now = look.call(panel.call("default"))
  frame.call(now) && now["width"] == 256
end
expect("the theme's frosted layer under the panel is gone") do
  js(%(getComputedStyle(#{panel.call("default")}, "::before").display)) == "none"
end
expect("an inset row at rest is 36px high, 14px on 20px at weight 500, 6px 8px 6px 32px inside a transparent 2px border with 5px corners") do
  now = look.call(row.call("default", "Reload"))
  at_rest.call(now) && now["height"] == 36 && now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "6px 8px 6px 32px" &&
    now["tracking"] == "normal" && now["transform"] == "none"
end
expect("its shortcut is 12px with wide tracking in the text colour") do
  hint = look.call(part.call(row.call("default", "Reload"), "context-menu-shortcut"))
  hint["color"] == ink && hint["font"] == [ "12px", "16px", "500" ] && hint["tracking"] == "1.2px"
end
expect("the label is weight 500, 14px on 20px, in a transparent 2px border, 6px 8px 6px 32px when inset") do
  now = look.call(part.call(panel.call("default"), "context-menu-label"))
  now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "6px 8px 6px 32px" && now["color"] == ink &&
    now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ clear ] && now["height"] == 36
end
expect("a separator is a 2px rule of ink running to the frame") do
  now = look.call(part.call(panel.call("default"), "context-menu-separator", 2))
  now["height"] == 2 && now["background"] == ink && now["width"] == 252
end
expect("the disabled Forward row is at half") { look.call(row.call("default", "Forward"))["opacity"] == "0.5" }

hover_row.call("default", "Reload")
expect("the row under the pointer takes the main fill with black words and an ink border, its shortcut in black") do
  poll.call do
    now = look.call(row.call("default", "Reload"))
    hint = look.call(part.call(row.call("default", "Reload"), "context-menu-shortcut"))
    lit.call(now) && hint["color"] == black
  end
end
expect("the rows around it stay at rest, so nothing moves") do
  at_rest.call(look.call(row.call("default", "Back"))) && look.call(row.call("default", "Reload"))["height"] == 36
end

# The submenu.
invite = row.call("default", "More Tools")
hover text: "More Tools"
expect("hovering More Tools opens its submenu") do
  poll.call { attr('[data-slot="context-menu-sub-trigger"]', "aria-expanded") == "true" && shown.call(panel_of.call('[data-slot="context-menu-sub-trigger"]')) }
end
sub_panel = panel_of.call('[data-slot="context-menu-sub-trigger"]')
expect("the submenu's panel wears the same look, 192px wide, and its row stays lit while it is open") do
  poll.call do
    now = look.call(sub_panel)
    frame.call(now) && now["width"] == 192 && lit.call(look.call(invite))
  end
end
press "ArrowRight"
expect("ArrowRight moves into the submenu and the first row lights up") do
  poll.call { lit.call(look.call(row_in.call(sub_panel, "Save Page"))) && lit.call(look.call(invite)) }
end
press "Escape"
expect("Escape closes the submenu and gives focus back to its row") do
  poll.call { attr('[data-slot="context-menu-sub-trigger"]', "aria-expanded") == "false" && focused.call(invite) }
end

# A checkbox row keeps the menu open and shows its check at the left.
expect("a checked checkbox row keeps 32px on the left and its check 14px at the left") do
  status = look.call(row.call("default", "Show Bookmarks"))
  mark = look.call(part.call(row.call("default", "Show Bookmarks"), "context-menu-checkbox-item-indicator"))
  status["padding"] == "6px 8px 6px 32px" && mark["width"] == 14 && (mark["x"] - status["x"]).abs.between?(9.5, 10.5)
end
click text: "Show Full URLs"
expect("clicking Show Full URLs checks it") do
  poll.call { js(%(#{row.call("default", "Show Full URLs")}.getAttribute("aria-checked"))) == "true" }
end
right_click.call("default") if closed.call("default")
expect("the menu is open for the radio rows, Pedro Duarte marked with its dot, Colm Tuite not") do
  poll.call do
    open.call("default") && shown.call(part.call(row.call("default", "Pedro Duarte"), "context-menu-radio-item-indicator")) &&
      !shown.call(part.call(row.call("default", "Colm Tuite"), "context-menu-radio-item-indicator"))
  end
end
press "Escape"
expect("Escape closes the menu and gives focus back to the surface's menu") do
  poll.call { closed.call("default") }
end

# The destructive menu.
right_click.call("destructive")
expect("a right click on the second surface opens its menu") { poll.call { open.call("destructive") && frame.call(look.call(panel.call("destructive"))) } }
expect("Delete rests in red, its icon too, with no fill and a transparent border") do
  now = look.call(row.call("destructive", "Delete"))
  icon = look.call(%(#{row.call("destructive", "Delete")}.querySelector("svg")))
  at_rest.call(now) && now["color"] == red && icon["color"] == red
end
hover text: "Delete"
expect("lit, Delete is a red fill with white words and icon inside an ink border") do
  poll.call do
    now = look.call(row.call("destructive", "Delete"))
    icon = look.call(%(#{row.call("destructive", "Delete")}.querySelector("svg")))
    now["background"] == token.call("background-color", "oklch(63.7% 0.237 25.331)") && now["color"] == white &&
      icon["color"] == white && now["colors"].uniq == [ ink ] && now["widths"].uniq == [ "2px" ]
  end
end
hover text: "Edit"
expect("Edit lights up in the main fill and Delete goes back to rest") do
  poll.call { lit.call(look.call(row.call("destructive", "Edit"))) && look.call(row.call("destructive", "Delete"))["color"] == red }
end
press "Escape"
expect("Escape closes it") { poll.call { closed.call("destructive") } }

# Dark: the ink follows the page's text, the tint turns navy, the fill and red keep their words.
js(%((document.activeElement.blur(), true)))
js(%((document.documentElement.classList.add("dark"), true)))
right_click.call("default")
expect("in dark the panel is the navy tint in the light text with a light frame") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    navy = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(panel.call("default"))
    open.call("default") && dark_ink != ink && navy != tint && now["background"] == navy && now["color"] == dark_ink &&
      now["colors"].uniq == [ dark_ink ]
  end
end
hover_row.call("default", "Reload")
expect("and a lit row keeps the main fill and black words inside a light border") do
  poll.call do
    now = look.call(row.call("default", "Reload"))
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ token.call("color", "var(--foreground)") ]
  end
end
press "Escape"
expect("Escape closes it in dark too") { poll.call { closed.call("default") } }
js(%((document.documentElement.classList.remove("dark"), true)))
