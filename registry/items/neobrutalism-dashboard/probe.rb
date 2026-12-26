# frozen_string_literal: true

# The block is held by what the browser computes as well as by the pointer
# and the keyboard. At rest the column is 256px wide with Overview lit, the
# header is a 64px white bar over a 2px ink rule, the stat cards are white
# in a 2px ink frame with a hard 4px shadow, their change badges green with
# black words and their sparklines filled areas outlined in the ink; the
# trend shows the period before as a dashed line through 28 dots; the donut
# is 208px square; the order rows are white. The sidebar's trigger folds the
# column to its 64px rail, with each row a 32px square 15px in, and opens it
# again. The range select opens its framed panel with its three ranges and
# the chosen one lit, and Escape gives focus back. The user row opens its
# menu upward (My account, Profile, Billing, Log out) on the framed panel,
# ArrowDown lights a row, and Escape gives focus back to the row. In dark
# the ink and the surfaces follow the theme while the fills keep their
# black words. At a phone's width the trigger opens the column as a sheet,
# and Escape closes it, and the orders table scrolls sideways in a region
# the keyboard reaches. Every state that follows an event is polled to a
# deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height, right: box.right, bottom: box.bottom,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        display: style.display, fill: style.fill, stroke: style.stroke, dash: style.strokeDasharray,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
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
      document.querySelector(".neobrutalism-dashboard").append(probe);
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
focused = ->(selector) { js("document.activeElement === document.querySelector(#{selector.to_json})") }

trigger = '[data-slot="sidebar-trigger"]'
peer = '[data-slot="sidebar"]'
container = '[data-slot="sidebar-container"]'
overview = 'a[href="#overview"][data-size]'
range = "#neobrutalism-dashboard-range"
range_panel = '[data-slot="select-content"].neobrutalism-select'
account = '#neobrutalism-dashboard-account [data-slot="dropdown-menu-trigger"]'
account_panel = %(document.getElementById(document.querySelector(#{account.to_json}).getAttribute("aria-controls")))
panel_look = lambda do |expression|
  js(<<~JS)
    (() => {
      const element = #{expression};
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        open: element.hasAttribute("data-open") && !element.hidden, y: box.top, bottom: box.bottom, width: box.width,
        background: style.backgroundColor, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius]
      };
    })()
  JS
end

ink = token.call("color", "var(--foreground)")
surface = token.call("background-color", "var(--card)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
green = token.call("background-color", "#05e17a")
blue = token.call("background-color", "#5294ff")
yellow = token.call("background-color", "#facc00")
framed = ->(now) { now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] }

if js("innerWidth") >= 768
  # At rest.
  expect("the column is 256px wide and open, Overview lit in the main fill with black words") do
    now = look.call(overview)
    attr(peer, "data-state") == "expanded" && look.call(container)["width"] == 256 &&
      now["background"] == main && now["color"] == black
  end
  expect("the header is a 64px white bar over a 2px ink rule, the trigger a 36px main square") do
    bar = look.call(".neobrutalism-dashboard-rule")
    button = look.call(trigger)
    bar["height"] == 64 && bar["background"] == surface && bar["widths"][2] == "2px" && bar["colors"][2] == ink &&
      button["width"] == 36 && button["height"] == 36 && button["background"] == main
  end
  expect("the range select is 148 by 36 on the white surface in the page's text, showing Last 4 weeks") do
    now = look.call("#{range}")
    now["width"] == 148 && now["height"] == 36 && now["background"] == surface && now["color"] == ink &&
      text("#{range} [data-slot=\"select-value\"]").strip == "Last 4 weeks"
  end
  expect("Export is a flat 36px main button with black words") do
    now = look.call('a[href="#export"]')
    now["height"] == 36 && now["background"] == main && now["color"] == black && now["shadow"] == "none"
  end
  expect("a stat card is white in a 2px ink frame with 5px corners and a hard 4px ink shadow") do
    now = look.call('[data-slot="card"].neobrutalism-card-sm')
    now["background"] == surface && framed.call(now) && now["shadow"].include?("#{ink} 4px 4px 0px 0px")
  end
  expect("its change badge is green with black words, 24px high in a 2px ink frame") do
    now = look.call('[data-slot="card"].neobrutalism-card-sm [data-slot="badge"]')
    now["background"] == green && now["color"] == black && now["height"] == 24 && framed.call(now) &&
      text('[data-slot="card"].neobrutalism-card-sm [data-slot="badge"]').strip == "+6.9%"
  end
  expect("its sparkline is an 80 by 40 area in blue, outlined in the ink") do
    spark = look.call(".neobrutalism-dashboard-spark")
    area = look.call('.neobrutalism-dashboard-spark [data-slot="sparkline-area"]')
    spark["width"] == 80 && spark["height"] == 40 && area["fill"] == blue && area["stroke"] == ink
  end
  expect("the trend draws the period before as a dashed line through 28 shown dots") do
    js(<<~JS) && look.call('.neobrutalism-dashboard-trend [data-slot="chart-area-stroke"][data-key="previous"]')["dash"] == "6px, 4px"
      Array.from(document.querySelectorAll('.neobrutalism-dashboard-trend [data-slot="chart-active-dot"][data-key="previous"]'))
        .filter((dot) => getComputedStyle(dot).display !== "none" && dot.getBoundingClientRect().width > 0).length === 28
    JS
  end
  expect("the trend labels some of its days, the last day among them") do
    shown = js(<<~JS)
      Array.from(document.querySelectorAll('.neobrutalism-dashboard-trend [data-slot="chart-x-axis"] text'))
        .filter((label) => getComputedStyle(label).display !== "none").map((label) => label.textContent.trim())
    JS
    note("day labels", shown.join(", "))
    shown.size.between?(4, 10) && shown.last == "Nov 22"
  end
  expect("the donut is 208px square") do
    now = look.call('.neobrutalism-dashboard-donut [data-slot="chart"]')
    now["width"] == 208 && now["height"] == 208
  end
  expect("the order rows are white, the header row the page tint") do
    look.call('[data-slot="table-body"] [data-slot="table-row"]')["background"] == surface &&
      look.call('[data-slot="table-header"] [data-slot="table-row"]')["background"] == tint
  end
  expect("a status badge is yellow with black words") do
    now = look.call('[data-slot="table-body"] [data-slot="badge"]')
    now["background"] == yellow && now["color"] == black
  end

  # The icon rail.
  scroll_to.call(trigger)
  click trigger
  expect("the trigger folds the column to its 64px rail") do
    poll.call { attr(peer, "data-state") == "collapsed" && look.call(container)["width"] == 64 }
  end
  expect("in the rail Overview is a lit 32px square 15px in, and the badges have gone") do
    poll.call do
      now = look.call(overview)
      now["width"] == 32 && now["height"] == 32 && (now["x"] - look.call(container)["x"] - 15).abs < 0.5 &&
        now["background"] == main && look.call('[data-sidebar="menu-badge"]')["display"] == "none"
    end
  end
  hover 'a[href="#revenue"][data-size]'
  expect("hovering Revenue in the rail names it beside the row") do
    poll.call do
      js(<<~JS)
        Array.from(document.querySelectorAll('[data-slot="tooltip-content"].neobrutalism-sidebar-tooltip'))
          .some((tip) => !tip.hidden && getComputedStyle(tip).display !== "none" && tip.textContent.trim() === "Revenue")
      JS
    end
  end
  hover ".neobrutalism-dashboard-rule h1"
  scroll_to.call(trigger)
  click trigger
  expect("the trigger opens the column again") do
    poll.call { attr(peer, "data-state") == "expanded" && look.call(container)["width"] == 256 }
  end
  js(%((document.activeElement.blur(), true)))

  # The range select.
  scroll_to.call(range)
  click range
  expect("the range select opens its panel, carrying the restyle's class, with the three ranges") do
    poll.call do
      js(%(!!document.querySelector(#{range_panel.to_json}))) && panel_look.call(%(document.querySelector(#{range_panel.to_json})))["open"] &&
        js(%(Array.from(document.querySelectorAll('#{range_panel} [role="option"]')).map((option) => option.textContent.trim()).join("|"))) ==
          "Last 7 days|Last 4 weeks|Last 12 weeks"
    end
  end
  expect("the panel is the page tint in a 2px ink frame with 5px corners and no shadow") do
    poll.call do
      now = panel_look.call(%(document.querySelector(#{range_panel.to_json})))
      now["background"] == tint && framed.call(now) && now["shadow"] == "none"
    end
  end
  expect("the chosen range is lit in the main fill with black words") do
    poll.call do
      now = look.call(%(#{range_panel} [role="option"][data-selected]))
      now["background"] == main && now["color"] == black
    end
  end
  press "Escape"
  expect("Escape closes the panel and gives focus back to the select") do
    poll.call { !panel_look.call(%(document.querySelector(#{range_panel.to_json})))["open"] && focused.call(range) }
  end

  # The account menu.
  scroll_to.call(account)
  click account
  expect("the user row opens its menu above it") do
    poll.call do
      js(%(!!#{account_panel})) && (now = panel_look.call(account_panel))["open"] &&
        now["bottom"] <= look.call(account)["y"] + 0.5
    end
  end
  expect("the menu holds My account over Profile, Billing and Log out") do
    poll.call do
      js(%(#{account_panel}.querySelector('[data-slot="dropdown-menu-label"]').textContent.trim())) == "My account" &&
        js(%(Array.from(#{account_panel}.querySelectorAll('[role="menuitem"]')).map((item) => item.textContent.trim()).join("|"))) ==
          "Profile|Billing|Log out"
    end
  end
  expect("the panel is the page tint in a 2px ink frame with 5px corners, no shadow, 208px wide") do
    now = panel_look.call(account_panel)
    now["background"] == tint && framed.call(now) && now["shadow"] == "none" && now["width"] == 208
  end
  press "ArrowDown"
  expect("ArrowDown lights a row in the main fill with black words and an ink border") do
    poll.call do
      js(<<~JS)
        (() => {
          const row = document.activeElement;
          if (!row || row.getAttribute("role") !== "menuitem") return false;
          const style = getComputedStyle(row);
          return style.backgroundColor === #{main.to_json} && style.color === #{black.to_json} && style.borderTopColor === #{ink.to_json};
        })()
      JS
    end
  end
  press "Escape"
  expect("Escape closes the menu and gives focus back to the user row") do
    poll.call { !panel_look.call(account_panel)["open"] && focused.call(account) }
  end
  js(%((document.activeElement.blur(), true)))

  # Dark.
  js(%((document.documentElement.classList.add("dark"), true)))
  expect("in dark the cards and header turn the dark card with light ink, the badges keep green with black words") do
    poll.call do
      dark_ink = token.call("color", "var(--foreground)")
      dark_surface = token.call("background-color", "var(--card)")
      card = look.call('[data-slot="card"].neobrutalism-card-sm')
      badge = look.call('[data-slot="card"].neobrutalism-card-sm [data-slot="badge"]')
      dark_ink != ink && dark_surface != surface && card["background"] == dark_surface && card["colors"].uniq == [ dark_ink ] &&
        look.call(".neobrutalism-dashboard-rule")["background"] == dark_surface &&
        badge["background"] == green && badge["color"] == black
    end
  end
  js(%((document.documentElement.classList.remove("dark"), true)))
else
  # A phone: the stats stack, and the trigger opens the column as a sheet.
  expect("the stat cards stack in one column") do
    js(<<~JS)
      (() => {
        const cards = Array.from(document.querySelectorAll('[data-slot="card"].neobrutalism-card-sm')).map((card) => card.getBoundingClientRect().left);
        return cards.length === 4 && new Set(cards.map(Math.round)).size === 1;
      })()
    JS
  end
  expect("the header's select and the icon-only Export, 44 by 36, fit inside the bar") do
    header = look.call(".neobrutalism-dashboard-rule")
    export = look.call('a[href="#export"]')
    export["right"] <= header["right"] && export["width"] == 44 && export["height"] == 36 && look.call(range)["right"] < export["x"]
  end
  expect("the orders table scrolls sideways in a named region the keyboard can reach") do
    js(<<~JS)
      (() => {
        const region = document.querySelector('[role="region"][aria-label="Recent orders"]');
        return region.tabIndex === 0 && region.scrollWidth > region.clientWidth;
      })()
    JS
  end
  sheet = '[data-slot="sidebar-mobile"]'
  scroll_to.call(trigger)
  click trigger
  expect("the trigger opens the sheet with the store's mark, the groups and the user inside") do
    poll.call do
      js(%(document.querySelector('#{sheet}').open)) && js(%(!!document.querySelector('#{sheet} a[href="#overview"][data-size]'))) &&
        js(%(!!document.querySelector('#{sheet} #neobrutalism-dashboard-account'))) && look.call(sheet)["width"] == 288
    end
  end
  expect("the sheet is the white surface in a 2px ink frame") do
    poll.call do
      now = look.call(sheet)
      now["background"] == surface && now["widths"][0] == "2px" && now["colors"].uniq == [ ink ]
    end
  end
  press "Escape"
  expect("Escape closes the sheet") { poll.call { !js(%(document.querySelector('#{sheet}').open)) } }
end
