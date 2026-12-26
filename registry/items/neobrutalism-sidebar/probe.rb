# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. At rest the column is the card surface with a
# 2px ink rule on its inner edge, the header and the first group take a 2px
# ink rule below and the footer one above, Playground's open row is lit in
# the main fill inside an ink outline and a resting row keeps its outline
# transparent; the composed rows stay flat under neobrutalism-button. A
# hovered row and a hovered corner action light up. The trigger folds the
# column to its 48px icon rail and back, and so does Ctrl+B; in the rail a
# hovered row shows its name in a framed tooltip to its right, which never
# shows while the column is open. The team switcher opens its menu on the
# neobrutalism menu panel, and Escape gives focus back to it. A row reached
# with Tab shows the keyboard light. The skeleton's bars and the input take
# the framed card surface. In dark the ink and text follow the page's text
# and the fill keeps its black words. At a phone's width the trigger opens
# the column as a framed sheet over black at 80%, and Escape closes it.
# Every state that follows an event is polled to a deadline.
look = lambda do |expression|
  js(<<~JS)
    (() => {
      const element = #{expression};
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height, right: box.right, bottom: box.bottom,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        display: style.display, opacity: style.opacity,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, gap: style.gap, font: [style.fontSize, style.lineHeight, style.fontWeight],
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
      document.querySelector(".neobrutalism-sidebar").append(probe);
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
scroll_to = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end
focused = ->(expression) { js("document.activeElement === (#{expression})") }

# The parts, by their slots and the Platform rows by the label each names.
inner = %(document.querySelector('[data-slot="sidebar-inner"]'))
container = %(document.querySelector('[data-slot="sidebar-container"]'))
peer = %([data-slot="sidebar"])
part = ->(slot, nth = 0) { %(document.querySelectorAll('[data-slot="#{slot}"]')[#{nth}]) }
row = ->(title) { %(document.getElementById("neobrutalism-sidebar-#{title}-label").closest("[data-size]")) }
row_css = ->(title) { %([data-size]:has(> #neobrutalism-sidebar-#{title}-label)) }
tip = ->(title) { %(document.getElementById(#{row.call(title)}.id.replace(/-trigger$/, "-content"))) }
switcher = %(#neobrutalism-sidebar-teams [data-slot="dropdown-menu-trigger"])
switcher_js = %(document.querySelector(#{switcher.to_json}))
teams_panel = %(document.getElementById(#{switcher_js}.getAttribute("aria-controls")))
trigger = %([data-slot="sidebar-trigger"])
project = %(Array.from(document.querySelectorAll('[data-slot="sidebar-menu-button"]')).find((element) => element.textContent.includes("Design Engineering")))
action = %(#{project}.closest('[data-slot="sidebar-menu-item"]').querySelector('[data-sidebar="menu-action"]'))

ink = token.call("color", "var(--foreground)")
surface = token.call("background-color", "var(--card)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
clear = "rgba(0, 0, 0, 0)"
lit = ->(now) { now["background"] == main && now["color"] == black && now["outline"].first(3) == [ "solid", "2px", ink ] }
resting = ->(now) { now["background"] == clear && now["color"] == ink && now["outline"] == [ "solid", "2px", clear, "0px" ] }

if js("innerWidth") >= 768
  # At rest.
  expect("the column is the card surface in the page's text, square and flat") do
    now = look.call(inner)
    now["background"] == surface && now["color"] == ink && now["corners"].uniq == [ "0px" ] && now["shadow"] == "none"
  end
  expect("its inner edge is a 2px rule of ink, its other edges bare, 256px wide in all") do
    now = look.call(container)
    now["widths"] == %w[0px 2px 0px 0px] && now["colors"][1] == ink && now["width"] == 256
  end
  expect("the header has 8px of padding and a 2px ink rule below; the footer one above") do
    header = look.call(part.call("sidebar-header"))
    footer = look.call(part.call("sidebar-footer"))
    header["padding"] == "8px" && header["widths"] == %w[0px 0px 2px 0px] && header["colors"][2] == ink &&
      footer["padding"] == "8px" && footer["widths"] == %w[2px 0px 0px 0px] && footer["colors"][0] == ink
  end
  expect("Platform takes a 2px ink rule below and Projects, the last group, none") do
    look.call(part.call("sidebar-group", 0))["widths"][2] == "2px" && look.call(part.call("sidebar-group", 1))["widths"][2] == "0px"
  end
  expect("a group label is 32px high, 8px in, bold 14px on 20px in the page's text") do
    now = look.call(part.call("sidebar-group-label"))
    now["height"] == 32 && now["padding"] == "0px 8px" && now["font"] == [ "14px", "20px", "700" ] && now["color"] == ink
  end
  expect("Playground, open, is lit: the main fill, black words, a 2px ink outline, 32px, 8px in, 5px corners") do
    now = look.call(row.call("playground"))
    lit.call(now) && now["height"] == 32 && now["padding"] == "8px" && now["corners"].uniq == [ "5px" ] &&
      now["font"] == [ "14px", "20px", "500" ]
  end
  expect("Models, closed, rests: no fill, the page's text, a transparent 2px outline on its edge") do
    resting.call(look.call(row.call("models")))
  end
  expect("the team switcher is a 48px row, flat and unframed though it is a composed button under neobrutalism-button") do
    now = look.call(switcher_js)
    resting.call(now) && now["height"] == 48 && now["widths"].uniq == [ "0px" ] && now["shadow"] == "none"
  end
  expect("Playground's links hang from a 2px rule in the page's text at half; each is 28px, 8px across") do
    sub = look.call(part.call("sidebar-menu-sub"))
    link = look.call(part.call("sidebar-menu-sub-button"))
    sub["widths"][3] == "2px" && sub["colors"][3] != ink && sub["colors"][3] != clear && sub["padding"] == "2px 10px" &&
      resting.call(link) && link["height"] == 28 && link["padding"] == "0px 8px"
  end
  expect("a project row keeps 32px clear on the right for its action, a 20px square 6px down and 4px in") do
    button = look.call(project)
    corner = look.call(action)
    button["padding"] == "8px 32px 8px 8px" && corner["width"] == 20 && corner["height"] == 20 &&
      (corner["y"] - button["y"] - 6).abs < 0.5 && (button["right"] - corner["right"] - 4).abs < 0.5 && resting.call(corner)
  end
  expect("the trigger is a 28px square of the main fill with a black icon, a 2px ink frame, 5px corners, no shadow") do
    now = look.call(%(document.querySelector(#{trigger.to_json})))
    now["width"] == 28 && now["height"] == 28 && now["background"] == main && now["color"] == black &&
      now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none"
  end
  expect("the inset is the card surface") { look.call(part.call("sidebar-inset"))["background"] == surface }

  # Hover.
  hover row_css.call("models")
  expect("hovering Models lights it: the main fill, black words, an ink outline") { poll.call { lit.call(look.call(row.call("models"))) } }
  expect("while the column is open its tooltip does not show") do
    poll.call { js(%(!!#{tip.call("models")})) && look.call(tip.call("models"))["display"] == "none" }
  end
  hover switcher
  expect("hovering the team switcher lights it where it stands, never sliding onto a shadow") do
    poll.call { now = look.call(switcher_js); lit.call(now) && [ "none", "0px", "0px 0px" ].include?(now["translate"]) }
  end
  hover %([data-slot="sidebar-menu-item"]:has(> a[href]) [data-sidebar="menu-action"])
  expect("hovering a project's action lights the 20px square, its icon black") do
    poll.call { now = look.call(action); lit.call(now) && look.call(%(#{action}.querySelector("svg")))["color"] == black }
  end
  js(%((document.activeElement.blur(), true)))
  hover %([data-slot="sidebar-inset"])

  # The icon rail.
  scroll_to.call(trigger)
  click trigger
  expect("the trigger folds the column to its 48px icon rail") do
    poll.call { attr(peer, "data-state") == "collapsed" && attr(peer, "data-collapsible") == "icon" && look.call(container)["width"] == 48 }
  end
  expect("in the rail Playground is a 32px lit square and the Projects group has gone") do
    poll.call do
      now = look.call(row.call("playground"))
      lit.call(now) && now["width"] == 32 && now["height"] == 32 && look.call(part.call("sidebar-group", 1))["display"] == "none"
    end
  end
  hover row_css.call("models")
  expect("hovering Models in the rail shows its name to its right: the card surface in a 2px ink frame, 5px corners, no shadow") do
    poll.call do
      panel = tip.call("models")
      js(%(!!#{panel} && !#{panel}.hidden)) && begin
        now = look.call(panel)
        button = look.call(row.call("models"))
        now["display"] != "none" && now["background"] == surface && now["color"] == ink && now["widths"].uniq == [ "2px" ] &&
          now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none" &&
          now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "6px 12px" && (now["x"] - button["right"] - 4).abs < 1 &&
          js(%(#{panel}.textContent.trim())) == "Models"
      end
    end
  end
  expect("the tooltip draws no arrow") do
    js(%((() => { const arrow = #{tip.call("models")}.querySelector('[data-slot="tooltip-arrow"]'); return !arrow || getComputedStyle(arrow).display === "none"; })()))
  end
  footer_row = %(#neobrutalism-sidebar-user [data-slot="dropdown-menu-trigger"])
  hover footer_row
  expect("the footer's avatar row is a 32px square in the rail that the example keeps unlit under the pointer, its chevron hidden") do
    poll.call do
      now = look.call(%(document.querySelector(#{footer_row.to_json})))
      now["width"] == 32 && now["background"] == clear && now["outline"][1] == "0px" &&
        look.call(%(document.querySelector(#{footer_row.to_json}).querySelector("svg:last-child")))["display"] == "none"
    end
  end
  hover %([data-slot="sidebar-inset"])
  scroll_to.call(trigger)
  click trigger
  expect("the trigger opens the column again") do
    poll.call { attr(peer, "data-state") == "expanded" && look.call(container)["width"] == 256 }
  end
  js(%((document.activeElement.blur(), true)))
  # Ctrl+B with Control held down for the key, as a person presses it.
  ctrl_b = -> { @page.keyboard.hold(:control) { @page.keyboard.type("b") } }
  ctrl_b.call
  expect("Ctrl+B folds it to the rail") { poll.call { attr(peer, "data-state") == "collapsed" && look.call(container)["width"] == 48 } }
  ctrl_b.call
  expect("and Ctrl+B opens it again") { poll.call { attr(peer, "data-state") == "expanded" && look.call(container)["width"] == 256 } }

  # The team switcher's menu.
  scroll_to.call(switcher)
  click switcher
  expect("the team switcher opens its menu, which stays lit while open") do
    poll.call { attr(switcher, "aria-expanded") == "true" && js(%(!#{teams_panel}.hidden)) && lit.call(look.call(switcher_js)) }
  end
  expect("the panel has the neobrutalism menu look: the page tint, a 2px ink frame, 5px corners, no shadow, at least 224px") do
    poll.call do
      now = look.call(teams_panel)
      now["background"] == tint && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] &&
        now["shadow"] == "none" && now["width"] >= 224
    end
  end
  expect("it opens to the switcher's right, its team rows 40px high") do
    now = look.call(teams_panel)
    team = look.call(%(Array.from(#{teams_panel}.querySelectorAll('[role="menuitem"]')).find((item) => item.textContent.includes("Acme Corp."))))
    now["x"] >= look.call(switcher_js)["right"] && team["height"] == 40
  end
  press "Escape"
  expect("Escape closes it and gives focus back to the switcher") do
    poll.call { attr(switcher, "aria-expanded") == "false" && js(%(#{teams_panel}.hidden)) && focused.call(switcher_js) }
  end

  # The keyboard light: Tab from the switcher reaches Playground, its three links, then Models.
  5.times { press "Tab" }
  expect("Tab reaches Models, which shows the keyboard light: the main fill, black words, an ink outline on its edge") do
    poll.call do
      now = look.call(row.call("models"))
      focused.call(row.call("models")) && js(%(#{row.call("models")}.matches(":focus-visible"))) && lit.call(now) && now["outline"][3] == "0px"
    end
  end
  js(%((document.activeElement.blur(), true)))

  # The skeleton's bars and the input, as poetry_sidebar_menu_skeleton and poetry_sidebar_input mark them.
  js(<<~JS)
    (() => {
      const menu = document.querySelector('[data-slot="sidebar-menu"]');
      menu.insertAdjacentHTML("beforeend", '<li data-probe-sample><div data-slot="sidebar-menu-skeleton" style="display:flex"><div data-slot="sidebar-menu-skeleton-icon"></div><div data-slot="sidebar-menu-skeleton-text" style="flex:1"></div></div><input data-slot="sidebar-input" aria-label="Search"></li>');
      return true;
    })()
  JS
  expect("a skeleton's bars are the card surface in a 2px ink frame with 5px corners, the icon 16px, in a 32px row") do
    bar = look.call(part.call("sidebar-menu-skeleton-icon"))
    text_bar = look.call(part.call("sidebar-menu-skeleton-text"))
    skeleton = look.call(part.call("sidebar-menu-skeleton"))
    bar["width"] == 16 && bar["background"] == surface && bar["widths"].uniq == [ "2px" ] && bar["colors"].uniq == [ ink ] &&
      bar["corners"].uniq == [ "5px" ] && text_bar["height"] == 16 && text_bar["widths"].uniq == [ "2px" ] && skeleton["height"] == 32
  end
  expect("the input is 32px, the card surface in a 2px ink frame with 5px corners, 14px at weight 500") do
    now = look.call(part.call("sidebar-input"))
    now["height"] == 32 && now["background"] == surface && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
      now["corners"].uniq == [ "5px" ] && now["font"] == [ "14px", "20px", "500" ]
  end
  js(%((document.querySelector("[data-probe-sample]").remove(), true)))

  # Dark.
  js(%((document.documentElement.classList.add("dark"), true)))
  expect("in dark the column is the dark card in the light text, its rules and Playground's outline light, the fill keeping its black words") do
    poll.call do
      dark_ink = token.call("color", "var(--foreground)")
      dark_surface = token.call("background-color", "var(--card)")
      column = look.call(inner)
      header = look.call(part.call("sidebar-header"))
      playground = look.call(row.call("playground"))
      dark_ink != ink && dark_surface != surface && column["background"] == dark_surface && column["color"] == dark_ink &&
        header["colors"][2] == dark_ink && look.call(container)["colors"][1] == dark_ink &&
        playground["background"] == main && playground["color"] == black && playground["outline"][2] == dark_ink
    end
  end
  js(%((document.documentElement.classList.remove("dark"), true)))
else
  # A phone: the trigger opens the column as a sheet.
  sheet = %(document.querySelector('[data-slot="sidebar-mobile"]'))
  scroll_to.call(trigger)
  click trigger
  expect("the trigger opens the sheet with the column's header, groups and footer inside") do
    poll.call { js(%(#{sheet}.open)) && js(%(!!#{sheet}.querySelector('[data-slot="sidebar-header"]'))) && look.call(sheet)["width"] == 288 }
  end
  expect("the sheet is the card surface in a 2px ink frame, 1px on its inner edge, square and flat") do
    poll.call do
      now = look.call(sheet)
      now["background"] == surface && now["widths"] == %w[2px 1px 2px 2px] && now["colors"].uniq == [ ink ] &&
        now["corners"].uniq == [ "0px" ] && now["shadow"] == "none" && now["x"].abs < 1
    end
  end
  expect("its backdrop is black at 80% with no blur") do
    js(%(getComputedStyle(#{sheet}, "::backdrop").backgroundColor)) == token.call("background-color", "oklch(0% 0 0 / 0.8)") &&
      js(%(getComputedStyle(#{sheet}, "::backdrop").backdropFilter)) == "none"
  end
  expect("inside it the header keeps its 2px ink rule and Playground its light") do
    look.call(%(#{sheet}.querySelector('[data-slot="sidebar-header"]')))["widths"][2] == "2px" && lit.call(look.call(row.call("playground")))
  end
  press "Escape"
  expect("Escape closes the sheet and the column goes home") do
    poll.call { !js(%(#{sheet}.open)) && js(%(!!#{inner}.querySelector('[data-slot="sidebar-header"]'))) }
  end
end
