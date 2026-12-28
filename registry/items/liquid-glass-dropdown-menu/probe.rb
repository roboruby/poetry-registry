# frozen_string_literal: true

# Both menus' buttons are Poetry's dropdown trigger as the popup's anchor:
# marked ready, their canvas the button's first child and holding the
# glass's pixels. Options (over: :center) spells its label letter by letter
# behind one hidden copy. With motion on, a click opens Actions: its list
# swells out under the button, the pane's own CSS look gives way to the
# glass, whose canvas draws, and the rows arrive. The arrows move between
# the rows (the first ArrowDown from the list itself to the first row), and
# Escape closes it and gives focus back to the button. A click on the button
# closes it by the glass's exit: the list is held, its own 60 s wait running,
# until the glass is back in, then hidden. Enter on the focused button opens
# it with focus on the first row. Options opens over its button, centred on
# it. Delete's red follows the tone of the glass in both schemes, and stays
# when focused. Every delayed state is polled with a deadline.
host = ->(id) { %{document.querySelector("##{id} [aria-haspopup]")} }
content = ->(id) { %{document.getElementById(#{host.call(id)}.getAttribute("aria-controls"))} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# How many pixels of a canvas inside the element are not transparent.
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
open = ->(id) { js(%{(() => { const pane = #{content.call(id)}; return pane.hasAttribute("data-open") && !pane.hidden })()}) }
hidden = ->(id) { js(%(#{content.call(id)}.hidden)) }
focused = -> { js(%{(document.activeElement?.innerText || "").trim()}) }
on_button = ->(id) { js(%(document.activeElement === #{host.call(id)})) }

%w[menu-over menu-stretch].each do |id|
  expect("#{id}'s button is Poetry's dropdown trigger, marked as the popup's anchor and ready") do
    js(%{#{host.call(id)}.classList.contains("cn-button") && #{host.call(id)}.hasAttribute("data-liquid-glass-host")}) &&
      within.call(8) { js(%{#{host.call(id)}.hasAttribute("data-liquid-glass-anchor") && #{host.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
  end
  expect("#{id}'s canvas is the button's first child and holds the glass's pixels") do
    js(%(#{host.call(id)}.firstElementChild.tagName === "CANVAS")) && within.call(3) { drawn.call(host.call(id)) > 1000 }
  end
  expect("#{id}'s list is hidden at rest and marked as the popup's surface") do
    hidden.call(id) && js(%{#{content.call(id)}.hasAttribute("data-liquid-glass-popup")})
  end
end
note("the buttons' sizes", js(%{[...document.querySelectorAll("[aria-haspopup]")].map((el) => [el.offsetHeight, getComputedStyle(el).fontSize, getComputedStyle(el).fontWeight])}))
expect("the buttons are 48 px pills of 15 px semibold text, as the demo sizes them") do
  js(%{[...document.querySelectorAll("[aria-haspopup]")].every((el) => el.offsetHeight === 48 && getComputedStyle(el).fontSize === "15px" && getComputedStyle(el).fontWeight === "600")})
end
expect("Options spells its label letter by letter, read once from a hidden copy") do
  js(%{#{host.call("menu-over")}.querySelectorAll("[data-liquid-glass-char]").length}) == 7 &&
    js(%{#{host.call("menu-over")}.querySelector(".sr-only").textContent}) == "Options" &&
    js(%{#{host.call("menu-stretch")}.querySelectorAll("[data-liquid-glass-char]").length}) == 0
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])

click "#menu-stretch [aria-haspopup]"
expect("a click opens Actions") { within.call(2) { open.call("menu-stretch") } }
expect("the open list's pane has given its CSS look to the glass: no fill, no border") do
  js(%{getComputedStyle(#{content.call("menu-stretch")}).backgroundColor}).match?(/rgba\(0, 0, 0, 0\)|transparent/) &&
    js(%{getComputedStyle(#{content.call("menu-stretch")}).borderTopWidth}) == "0px"
end
expect("the list's surface canvas draws once it is open") { within.call(4) { drawn.call(content.call("menu-stretch")) > 2000 } }
expect("the list lies below its button") do
  js(%{#{content.call("menu-stretch")}.getBoundingClientRect().top > #{host.call("menu-stretch")}.getBoundingClientRect().bottom})
end
expect("the rows arrive: the last one is fully shown") do
  within.call(3) { js(%{getComputedStyle([...#{content.call("menu-stretch")}.querySelectorAll('[role="menuitem"]')].at(-1)).opacity}) == "1" }
end
shot "stretch-open"
expect("opened by a pointer, focus is on the list itself") do
  js(%(document.activeElement === #{content.call("menu-stretch")}))
end
press "ArrowDown"
expect("the first ArrowDown moves to the first row, Rename") { within.call(1) { focused.call == "Rename" } }
press "ArrowDown"
expect("ArrowDown again moves to Duplicate") { within.call(1) { focused.call == "Duplicate" } }
press "ArrowUp"
expect("and ArrowUp back to Rename") { within.call(1) { focused.call == "Rename" } }
press "Escape"
expect("Escape closes the list") { within.call(3) { hidden.call("menu-stretch") } }
expect("and focus is back on the button") { within.call(2) { on_button.call("menu-stretch") } }

click "#menu-stretch [aria-haspopup]"
within.call(2) { open.call("menu-stretch") }
within.call(3) { drawn.call(content.call("menu-stretch")) > 2000 }
sleep 1.2
# Records the close as it happens: what the closing list holds on to, and when it is hidden.
js(<<~JS)
  (() => {
    const pane = #{content.call("menu-stretch")};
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
click "#menu-stretch [aria-haspopup]"
expect("a click on the button closes it, and once the glass's exit has ended the list is hidden") do
  within.call(4) { hidden.call("menu-stretch") }
end
note("the close", js("window.glassExit"))
expect("the closing list was held by the glass's exit (its own wait 60 s, the hold running), not by a timer") do
  exit = js("window.glassExit")
  exit["wait"] == "60s" && exit["holds"] == 1 && exit["took"].to_f.between?(50, 2000)
end

focus "#menu-stretch [aria-haspopup]"
press "Enter"
expect("Enter on the focused button opens it, with focus on the first row") do
  within.call(2) { open.call("menu-stretch") } && within.call(1) { focused.call == "Rename" }
end
press "Escape"
expect("Escape closes it again, with focus back on the button") do
  within.call(3) { hidden.call("menu-stretch") } && within.call(2) { on_button.call("menu-stretch") }
end

click "#menu-over [aria-haspopup]"
expect("a click opens Options") { within.call(2) { open.call("menu-over") } }
expect("its surface canvas draws") { within.call(4) { drawn.call(content.call("menu-over")) > 2000 } }
middle = ->(element) { %{((box) => box.top + box.height / 2)(#{element}.getBoundingClientRect())} }
expect("Options' menu settles centred over its button") do
  within.call(3) { js(%{Math.abs(#{middle.call(content.call("menu-over"))} - #{middle.call(host.call("menu-over"))})}) < 2 }
end
expect("the button's label has given way to the menu") do
  within.call(3) { js(%{#{host.call("menu-over")}.hasAttribute("data-liquid-glass-morphing")}) }
end
shot "over-open"
press "Escape"
expect("Escape closes Options, with focus back on its button") do
  within.call(3) { hidden.call("menu-over") } && within.call(2) { on_button.call("menu-over") }
end

# A destructive item's red follows the tone of the glass. The glass writes the list's tone once it
# draws; here the tone is also set on the open pane by hand, and the colours of Delete's words and
# of its icon are resolved to sRGB through a 1x1 canvas and held to the page's --destructive: the
# same on glass of the page's scheme or with no tone yet, darker on light glass on a dark page, and
# lighter on dark glass on a light page. A focused Delete keeps its red.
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
      const pane = #{content.call("menu-stretch")};
      const row = pane.querySelector('[data-variant="destructive"]');
      const held = pane.getAttribute("data-liquid-glass-tone");
      const seen = {};
      for (const value of #{tones.to_json}) {
        if (value) pane.setAttribute("data-liquid-glass-tone", value);
        else pane.removeAttribute("data-liquid-glass-tone");
        seen[value || "none"] = { delete: paint(getComputedStyle(row).color), icon: paint(getComputedStyle(row.querySelector("svg")).color) };
      }
      pane.setAttribute("data-liquid-glass-tone", held);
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
js(%{void document.documentElement.classList.add("dark")})
sleep 0.5
click "#menu-stretch [aria-haspopup]"
within.call(2) { open.call("menu-stretch") }
expect("in the dark scheme the glass writes a tone on the list") do
  within.call(5) { js(%{#{content.call("menu-stretch")}.hasAttribute("data-liquid-glass-tone")}) }
end
dark = reds.call([ "dark", nil, "light" ])
note("dark scheme: page red, then Delete and its icon by tone", dark)
expect("on a dark page, Delete on dark glass or with no tone is the page's red, its icon too") do
  %w[dark none].all? { |tone| near.call(dark[tone]["delete"], dark["page"]) && near.call(dark[tone]["icon"], dark["page"]) }
end
expect("on a dark page, Delete on light glass is a darker red, its icon too") do
  %w[delete icon].all? { |part| luminance.call(dark["light"][part]) < luminance.call(dark["page"]) * 0.75 }
end
press "ArrowUp"
expect("a focused Delete keeps its red: the same as at rest on the same glass") do
  within.call(1) { focused.call == "Delete" } &&
    near.call(js(<<~JS), dark["light"]["delete"])
      (() => {
        const pane = #{content.call("menu-stretch")};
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
within.call(3) { hidden.call("menu-stretch") }
js(%{void document.documentElement.classList.remove("dark")})
sleep 0.5
click "#menu-stretch [aria-haspopup]"
within.call(2) { open.call("menu-stretch") }
within.call(5) { js(%{#{content.call("menu-stretch")}.hasAttribute("data-liquid-glass-tone")}) }
light = reds.call([ "light", nil, "dark" ])
note("light scheme: page red, then Delete and its icon by tone", light)
expect("on a light page, Delete on light glass or with no tone is the page's red, its icon too") do
  %w[light none].all? { |tone| near.call(light[tone]["delete"], light["page"]) && near.call(light[tone]["icon"], light["page"]) }
end
expect("on a light page, Delete on dark glass is a lighter red, its icon too") do
  %w[delete icon].all? { |part| luminance.call(light["dark"][part]) > luminance.call(light["page"]) * 1.5 }
end
press "Escape"
expect("Escape closes the list") { within.call(3) { hidden.call("menu-stretch") } }

# The look without the glass fades the list, before the glass is mounted and where it cannot draw (no WebGL2).
# Asked of the closed list, its marks changed for the moment.
fade = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      const pane = document.querySelector(".liquid-glass-dropdown-menu-content[data-liquid-glass-popup]");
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
