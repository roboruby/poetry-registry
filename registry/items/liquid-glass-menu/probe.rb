# frozen_string_literal: true

# Every menu's button is Poetry's dropdown trigger as the popup's anchor:
# marked ready, its canvas the button's first child and holding the glass's
# pixels. Each submenu's content wears the liquid-glass-card the template
# holds. With motion on, a click opens More: the button's glass grows into
# the menu below it, the pane's own CSS look gives way to the glass, whose
# canvas draws, and the button's label goes. The arrows move between the
# rows (the first ArrowDown from the menu itself to the first row);
# ArrowRight on Move to opens its submenu beside the menu, a card whose own
# glass draws, and ArrowLeft closes it with focus back on its row. Escape
# closes the menu and gives focus back to the button. A click on the button
# closes it by the glass's exit: the menu is held, its own 60 s wait
# running, until the glass is back in, then hidden. In the view menu, Enter
# on a checkbox item toggles it and a radio item takes the group's choice,
# both keeping the menu open. The menus that open above, to the left and to
# the right lie on that side of their buttons. A destructive row's red follows
# the tone of the glass it lies on, the menu's or its submenu's, in both
# schemes, and stays when focused. Every delayed state is polled with a
# deadline.
trigger = ->(id) { %{document.querySelector("##{id} [aria-haspopup]")} }
content = ->(id) { %{document.getElementById(#{trigger.call(id)}.getAttribute("aria-controls"))} }
sub_trigger = %{#{content.call("menu-more")}.querySelector('[data-slot="dropdown-menu-sub-trigger"]')}
sub = %{document.getElementById(#{sub_trigger}.getAttribute("aria-controls"))}
menus = %w[menu-view menu-more menu-top menu-left menu-right menu-bottom]

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# How many pixels of a canvas that is the element's own child are not transparent.
drawn = lambda do |element|
  js(<<~JS)
    (() => {
      const canvas = #{element}.querySelector(":scope > canvas");
      if (!canvas || !canvas.width || !canvas.height) return 0;
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end
open = ->(element) { js(%{(() => { const pane = #{element}; return pane.hasAttribute("data-open") && !pane.hidden })()}) }
hidden = ->(element) { js(%(#{element}.hidden)) }
focused = -> { js(%{(document.activeElement?.innerText || "").trim()}) }
on_button = ->(id) { js(%(document.activeElement === #{trigger.call(id)})) }
box = ->(element) { js(%{(({ left, top, right, bottom }) => ({ left, top, right, bottom }))(#{element}.getBoundingClientRect())}) }

menus.each do |id|
  expect("#{id}'s button is Poetry's dropdown trigger, marked as the popup's anchor and ready") do
    js(%{#{trigger.call(id)}.classList.contains("cn-button") && #{trigger.call(id)}.hasAttribute("data-liquid-glass-host")}) &&
      within.call(8) { js(%{#{trigger.call(id)}.hasAttribute("data-liquid-glass-anchor") && #{trigger.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
  end
  expect("#{id}'s canvas is the button's first child and holds the glass's pixels") do
    js(%(#{trigger.call(id)}.firstElementChild.tagName === "CANVAS")) && within.call(3) { drawn.call(trigger.call(id)) > 1000 }
  end
  expect("#{id}'s menu is hidden at rest and marked as the popup's surface") do
    hidden.call(content.call(id)) && js(%{#{content.call(id)}.hasAttribute("data-liquid-glass-popup")})
  end
end
expect("every button is a 48 px pill of 15 px medium text, round where it holds one icon") do
  js(%{[#{menus.map { trigger.call(_1) }.join(", ")}].every((el) => el.offsetHeight === 48 && getComputedStyle(el).fontSize === "15px" && getComputedStyle(el).fontWeight === "500")}) &&
    js(%{#{trigger.call("menu-more")}.offsetWidth === 48 && #{trigger.call("menu-more")}.getAttribute("aria-label") === "More"})
end
expect("More's submenu wears the card: the core's controller joined to its own, its canvas and shadow first") do
  js(%{(() => {
    const pane = #{sub};
    return pane.hasAttribute("data-liquid-glass-host") && pane.hasAttribute("data-liquid-glass-skip") &&
      pane.getAttribute("data-controller").split(" ").includes("community--liquid-glass-liquid-glass") &&
      pane.firstElementChild.matches('canvas[data-slot="liquid-glass-liquid-glass-canvas"]') &&
      pane.children[1].matches('[data-slot="liquid-glass-card-shadow"]') && pane.getAttribute("role") === "menu";
  })()})
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])

click "#menu-more [aria-haspopup]"
expect("a click opens More") { within.call(2) { open.call(content.call("menu-more")) } }
expect("the open menu's pane has given its CSS look to the glass: no fill, no border") do
  js(%{getComputedStyle(#{content.call("menu-more")}).backgroundColor}).match?(/rgba\(0, 0, 0, 0\)|transparent/) &&
    js(%{getComputedStyle(#{content.call("menu-more")}).borderTopWidth}) == "0px"
end
expect("the menu's surface canvas draws once it is open") { within.call(4) { drawn.call(content.call("menu-more")) > 2000 } }
expect("the button's glass has grown into the menu: its label goes") do
  within.call(3) { js(%{#{trigger.call("menu-more")}.hasAttribute("data-liquid-glass-morphing")}) }
end
expect("the menu lies below its button, 8 px clear, its rows 40 px tall") do
  within.call(2) do
    pane = box.call(content.call("menu-more"))
    button = box.call(trigger.call("menu-more"))
    (pane["top"] - button["bottom"] - 8).abs < 1
  end && js(%{[...#{content.call("menu-more")}.querySelectorAll('[role="menuitem"]')].filter((row) => !row.closest("[hidden]")).every((row) => row.offsetHeight === 40)})
end
expect("opened by a pointer, focus is on the menu itself") { js(%(document.activeElement === #{content.call("menu-more")})) }
press "ArrowDown"
expect("the first ArrowDown moves to the first row, Save to library") { within.call(1) { focused.call == "Save to library" } }
press "ArrowDown"
expect("ArrowDown again moves to Share") { within.call(1) { focused.call == "Share" } }
press "ArrowDown"
press "ArrowDown"
expect("two more reach Move to") { within.call(1) { focused.call == "Move to" } }
press "ArrowRight"
expect("ArrowRight on Move to opens its submenu, with focus on its first row") do
  within.call(2) { open.call(sub) } && within.call(1) { focused.call == "Favourites" }
end
expect("the submenu lies beside the menu, 8 px clear, its first row level with Move to") do
  pane = box.call(sub)
  menu = box.call(content.call("menu-more"))
  row = box.call(sub_trigger)
  (pane["left"] - menu["right"] - 8).abs < 1 && (pane["top"] - (row["top"] - 6)).abs < 1
end
expect("the submenu's card is drawn: marked ready, its canvas holding the glass's pixels") do
  within.call(4) { js(%{#{sub}.hasAttribute("data-liquid-glass-ready")}) } && within.call(3) { drawn.call(sub) > 2000 }
end
shot "sub-open"
press "ArrowLeft"
expect("ArrowLeft closes the submenu, with focus back on Move to") do
  within.call(2) { hidden.call(sub) } && within.call(1) { focused.call == "Move to" }
end
press "Escape"
expect("Escape closes the menu") { within.call(3) { hidden.call(content.call("menu-more")) } }
expect("and focus is back on the button") { within.call(2) { on_button.call("menu-more") } }

click "#menu-more [aria-haspopup]"
within.call(2) { open.call(content.call("menu-more")) }
within.call(4) { drawn.call(content.call("menu-more")) > 2000 }
sleep 1.2
# Records the close as it happens: what the closing menu holds on to, and when it is hidden.
js(<<~JS)
  (() => {
    const pane = #{content.call("menu-more")};
    window.glassExit = {};
    const watch = new MutationObserver(() => {
      if (pane.hasAttribute("data-ending-style") && !window.glassExit.at) {
        window.glassExit = { at: performance.now(), wait: getComputedStyle(pane).transitionDuration,
                             holds: pane.querySelector(":scope > [data-liquid-glass-hold]")?.getAnimations().length ?? 0 };
      }
      if (pane.hidden && window.glassExit.at && !window.glassExit.took) {
        window.glassExit.took = performance.now() - window.glassExit.at;
        watch.disconnect();
      }
    });
    watch.observe(pane, { attributes: true, attributeFilter: ["data-ending-style", "hidden"] });
    return true;
  })()
JS
click "#menu-more [aria-haspopup]"
expect("a click on the button closes it, and once the glass's exit has ended the menu is hidden") do
  within.call(4) { hidden.call(content.call("menu-more")) }
end
note("the close", js("window.glassExit"))
expect("the closing menu was held by the glass's exit (its own wait 60 s, the hold running), not by a timer") do
  exit = js("window.glassExit")
  exit["wait"] == "60s" && exit["holds"] == 1 && exit["took"].to_f.between?(50, 2000)
end

view = content.call("menu-view")
checked = ->(words) { js(%{[...#{view}.querySelectorAll('[role^="menuitem"]')].find((row) => row.textContent.trim() === #{words.to_json})?.getAttribute("aria-checked")}) }
click "#menu-view [aria-haspopup]"
expect("a click opens the view menu, below its button") do
  within.call(2) { open.call(view) } && box.call(view)["top"] > box.call(trigger.call("menu-view"))["bottom"]
end
expect("its surface canvas draws") { within.call(4) { drawn.call(view) > 2000 } }
expect("a checkbox's mark lies at its row's end, and only Sidebar's shows") do
  js(%{(() => {
    const row = [...#{view}.querySelectorAll('[role="menuitemcheckbox"]')][0];
    const mark = row.querySelector('[data-slot$="-item-indicator"]');
    return getComputedStyle(mark).position === "static" && mark.getBoundingClientRect().right > row.getBoundingClientRect().right - 20;
  })()}) && checked.call("Sidebar") == "true" && checked.call("Preview") == "false"
end
shot "view-open"
press "ArrowDown"
expect("the first ArrowDown moves to Sidebar") { within.call(1) { focused.call == "Sidebar" } }
press "Enter"
expect("Enter on Sidebar turns it off (aria-checked), and the menu stays open") do
  within.call(1) { checked.call("Sidebar") == "false" } && open.call(view)
end
press "ArrowDown"
press "ArrowDown"
press "ArrowDown"
expect("three ArrowDowns pass Preview and Name to Date modified") { within.call(1) { focused.call == "Date modified" } }
press "Enter"
expect("Enter on Date modified takes the choice from Name, and the menu stays open") do
  within.call(1) { checked.call("Date modified") == "true" } && checked.call("Name") == "false" &&
    js(%{#{view}.querySelector('[role="group"][data-value]').getAttribute("data-value")}) == "date" && open.call(view)
end
press "Escape"
expect("Escape closes the view menu, with focus back on its button") do
  within.call(3) { hidden.call(view) } && within.call(2) { on_button.call("menu-view") }
end

{ "top" => ->(pane, button) { pane["bottom"] <= button["top"] },
  "left" => ->(pane, button) { pane["right"] <= button["left"] },
  "right" => ->(pane, button) { pane["left"] >= button["right"] } }.each do |side, lies|
  id = "menu-#{side}"
  click "##{id} [aria-haspopup]"
  expect("the menu that opens #{side == "top" ? "above" : "to the #{side}"} lies on that side of its button") do
    within.call(2) { open.call(content.call(id)) } &&
      within.call(2) { js(%(#{content.call(id)}.dataset.side)) == side && lies.call(box.call(content.call(id)), box.call(trigger.call(id))) }
  end
  expect("its surface canvas draws") { within.call(4) { drawn.call(content.call(id)) > 1000 } }
  shot "#{side}-open" if side == "left"
  press "Escape"
  expect("Escape closes it, and once the glass is back in, it is hidden") do
    within.call(3) { hidden.call(content.call(id)) } && within.call(2) { on_button.call(id) }
  end
end

# A destructive row's red follows the tone of the glass it lies on, the nearest surface's. The
# glass writes each surface's tone once it draws; here the tones are also set on the open panes by
# hand, and the colours of the row's words and of its icon are resolved to sRGB through a 1x1
# canvas and held to the page's --destructive: the same on glass of the page's scheme or with no
# tone yet, darker on light glass on a dark page, and lighter on dark glass on a light page. The
# submenu's Archive row is marked destructive for the check, and follows the submenu's tone, not
# the menu's. A focused row keeps its red.
reds = lambda do |tones|
  js(<<~JS)
    (() => {
      const paint = (colour) => {
        const context = document.createElement("canvas").getContext("2d", { willReadFrequently: true });
        context.canvas.width = context.canvas.height = 1;
        context.fillStyle = colour;
        context.fillRect(0, 0, 1, 1);
        return Array.from(context.getImageData(0, 0, 1, 1).data.slice(0, 3));
      };
      const menu = #{content.call("menu-more")};
      const sub = #{sub};
      const rows = { delete: menu.querySelector('[data-variant="destructive"]'),
                     archive: [...sub.querySelectorAll('[role="menuitem"]')].find((row) => row.innerText.trim() === "Archive") };
      const held = [menu.getAttribute("data-liquid-glass-tone"), sub.getAttribute("data-liquid-glass-tone")];
      const tone = (element, value) => value ? element.setAttribute("data-liquid-glass-tone", value) : element.removeAttribute("data-liquid-glass-tone");
      rows.archive.setAttribute("data-variant", "destructive");
      const seen = {};
      for (const [name, [onMenu, onSub]] of Object.entries(#{tones.to_json})) {
        tone(menu, onMenu);
        tone(sub, onSub);
        seen[name] = { delete: paint(getComputedStyle(rows.delete).color), icon: paint(getComputedStyle(rows.delete.querySelector("svg")).color),
                       archive: paint(getComputedStyle(rows.archive).color) };
      }
      tone(menu, held[0]);
      tone(sub, held[1]);
      rows.archive.removeAttribute("data-variant");
      seen.page = paint(getComputedStyle(document.documentElement).getPropertyValue("--destructive"));
      return seen;
    })()
  JS
end
# Relative luminance of an sRGB triple, to tell a darker red from a lighter one.
luminance = lambda do |rgb|
  rgb.map { |c| c / 255.0 }.map { |c| c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4 }
     .zip([ 0.2126, 0.7152, 0.0722 ]).sum { |c, w| c * w }
end
near = ->(a, b) { a.zip(b).all? { |x, y| (x - y).abs <= 2 } }
cases = { "matching" => %w[dark dark], "none" => [ nil, nil ], "menu light, submenu dark" => %w[light dark],
          "menu dark, submenu light" => %w[dark light] }
js(%{void document.documentElement.classList.add("dark")})
js(%{void #{trigger.call("menu-more")}.scrollIntoView({ block: "center" })})
sleep 0.5
click "#menu-more [aria-haspopup]"
within.call(2) { open.call(content.call("menu-more")) }
press "ArrowDown"
3.times { press "ArrowDown" }
press "ArrowRight"
within.call(2) { open.call(sub) }
expect("in the dark scheme the glass writes a tone on the menu and on its submenu") do
  within.call(5) { js(%{#{content.call("menu-more")}.hasAttribute("data-liquid-glass-tone") && #{sub}.hasAttribute("data-liquid-glass-tone")}) }
end
dark = reds.call(cases)
note("dark scheme: page red, then Delete and Archive by tones", [ dark["page"], dark.except("page").transform_values(&:values) ])
expect("on a dark page, a destructive row on dark glass or with no tone is the page's red, its icon too") do
  %w[matching none].all? { |name| %w[delete icon archive].all? { |row| near.call(dark[name][row], dark["page"]) } }
end
expect("on a dark page, a destructive row on light glass is a darker red, its icon too, the nearest surface's") do
  darker = ->(rgb) { luminance.call(rgb) < luminance.call(dark["page"]) * 0.75 }
  darker.call(dark["menu light, submenu dark"]["delete"]) && darker.call(dark["menu light, submenu dark"]["icon"]) &&
    near.call(dark["menu light, submenu dark"]["archive"], dark["page"]) &&
    darker.call(dark["menu dark, submenu light"]["archive"]) && near.call(dark["menu dark, submenu light"]["delete"], dark["page"])
end
press "ArrowLeft"
within.call(2) { hidden.call(sub) }
press "ArrowDown"
expect("a focused destructive row keeps its red: the same as at rest on the same glass") do
  within.call(1) { focused.call == "Delete" } &&
    near.call(js(<<~JS), dark["menu light, submenu dark"]["delete"])
      (() => {
        const pane = #{content.call("menu-more")};
        const held = pane.getAttribute("data-liquid-glass-tone");
        pane.setAttribute("data-liquid-glass-tone", "light");
        const context = document.createElement("canvas").getContext("2d", { willReadFrequently: true });
        context.canvas.width = context.canvas.height = 1;
        context.fillStyle = getComputedStyle(document.activeElement).color;
        context.fillRect(0, 0, 1, 1);
        pane.setAttribute("data-liquid-glass-tone", held);
        return Array.from(context.getImageData(0, 0, 1, 1).data.slice(0, 3));
      })()
    JS
end
press "Escape"
within.call(3) { hidden.call(content.call("menu-more")) }
js(%{void document.documentElement.classList.remove("dark")})
sleep 0.5
click "#menu-more [aria-haspopup]"
within.call(2) { open.call(content.call("menu-more")) }
press "ArrowDown"
3.times { press "ArrowDown" }
press "ArrowRight"
within.call(2) { open.call(sub) }
within.call(5) { js(%{#{content.call("menu-more")}.hasAttribute("data-liquid-glass-tone") && #{sub}.hasAttribute("data-liquid-glass-tone")}) }
light = reds.call(cases.merge("matching" => %w[light light]))
note("light scheme: page red, then Delete and Archive by tones", [ light["page"], light.except("page").transform_values(&:values) ])
expect("on a light page, a destructive row on light glass or with no tone is the page's red") do
  %w[matching none].all? { |name| %w[delete icon archive].all? { |row| near.call(light[name][row], light["page"]) } }
end
expect("on a light page, a destructive row on dark glass is a lighter red, the nearest surface's") do
  lighter = ->(rgb) { luminance.call(rgb) > luminance.call(light["page"]) * 1.5 }
  lighter.call(light["menu dark, submenu light"]["delete"]) && lighter.call(light["menu dark, submenu light"]["icon"]) &&
    near.call(light["menu dark, submenu light"]["archive"], light["page"]) &&
    lighter.call(light["menu light, submenu dark"]["archive"]) && near.call(light["menu light, submenu dark"]["delete"], light["page"])
end
press "ArrowLeft"
press "Escape"
expect("Escape closes the menu") { within.call(3) { hidden.call(content.call("menu-more")) } }

# The look without the glass fades the list, before the glass is mounted and where it cannot draw (no WebGL2).
# Asked of the closed list, its marks changed for the moment.
fade = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      const pane = document.querySelector(".liquid-glass-menu-content[data-liquid-glass-popup]");
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const length = () => getComputedStyle(pane.querySelector('[data-liquid-glass-list]')).transitionDuration;
      const off = pane.hasAttribute("data-liquid-glass-off");
      pane.setAttribute("data-liquid-glass-off", "");
      const read = [length()];
      if (!off) pane.removeAttribute("data-liquid-glass-off");
      pane.removeAttribute("data-liquid-glass-popup");
      read.push(length());
      pane.setAttribute("data-liquid-glass-popup", "");
      delete root.dataset.motion;
      return read;
    })()
  JS
end
expect("without the glass the list fades over 160 ms, and with data-motion=\"reduce\" it is there at once") do
  fade.call(nil) == [ "0.16s" ] * 2 && fade.call("reduce") == [ "0s" ] * 2
end
# Where WebGL2 is there and refuses to draw, the popup marks the open list; closed, it still fades away.
js(<<~JS)
  (() => {
    const trigger = document.querySelector('[data-slot="dropdown-menu-trigger"]');
    const pane = document.getElementById(trigger.getAttribute("aria-controls"));
    document.documentElement.dataset.motion = "full";
    window.glassFade = { pane, seen: [] };
    const frame = () => {
      if (!window.glassFade) return;
      if (pane.hasAttribute("data-ending-style")) window.glassFade.seen.push(Number(getComputedStyle(pane.querySelector('[data-liquid-glass-list]')).opacity));
      requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
  })()
JS
click '[data-slot="dropdown-menu-trigger"]'
wait 1.5
js('window.glassFade.pane.setAttribute("data-liquid-glass-off", "")')
wait 0.3
press "Escape"
wait 1
expect("where the glass cannot draw the list fades out as it closes") do
  js("window.glassFade.pane.hidden") && js("window.glassFade.seen").count { |opacity| opacity.between?(0.02, 0.98) } >= 2
end
js("window.glassFade = null; delete document.documentElement.dataset.motion")
