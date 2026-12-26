# frozen_string_literal: true

# The restyle is held by what the browser computes: the open right panel is
# the page tint with a 2px ink rule on every side, square corners and no
# shadow, 24rem wide on the window's right edge (75% of a phone's), over a
# black 80% backdrop with no blur; the close button is a bare 16px X with no
# fill or border. Escape closes it and gives focus back to the trigger, the
# footer's Close closes it, and the left panel sits on the window's left
# edge. With motion reduced the panel is in its place at once, with no
# slide running; with motion on it keeps Poetry's slide. Every state that
# follows an event is polled to a deadline.
look = lambda do |selector, pseudo = nil|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element, #{pseudo ? pseudo.to_json : "null"});
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, filter: style.backdropFilter,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight], gap: style.rowGap,
        opacity: style.opacity, display: style.display, align: style.textAlign
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-sheet").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
focused = ->(selector) { js("document.activeElement === document.querySelector(#{selector.to_json})") }
open_state = ->(selector) { js("document.querySelector(#{selector.to_json}).open === true") }
bring = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end
black80 = /\A(oklch\(0 0 0 \/ 0\.8\)|rgba\(0, 0, 0, 0\.8\)|color\(srgb 0 0 0 \/ 0\.8\))\z/
panel_of = ->(name) { %(#neobrutalism-sheet-#{name} > [data-slot="sheet-content"]) }
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
wide = js("innerWidth") >= 640
reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
motion = lambda do |value|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                        { name: "prefers-reduced-motion", value: value } ])
end

# Index: the profile sheet from the right.
trigger = "#neobrutalism-sheet-index-trigger"
panel = panel_of.call("index")
bring.call(trigger)
click trigger
expect("a click on Open opens the sheet") { poll.call { open_state.call(panel) } }
# Read at once, before any slide could have ended: with motion reduced the
# panel runs no animation and is already on the window's right edge.
arrival = js(<<~JS)
  (() => {
    const dialog = document.querySelector(#{panel.to_json});
    return { animation: getComputedStyle(dialog).animationName, running: dialog.getAnimations().length,
             right: dialog.getBoundingClientRect().right, window: innerWidth };
  })()
JS
expect("with motion reduced the panel is in its place at once, with no slide running") do
  !reduced || (arrival["animation"] == "none" && arrival["running"].zero? && (arrival["right"] - arrival["window"]).abs < 0.5)
end
wait 0.6
sheet = look.call(panel)
expect("the panel is the page tint in the page's text colour, with no shadow, at 16px weight 500, 16px between its parts") do
  sheet["background"] == tint && sheet["color"] == ink && sheet["shadow"] == "none" && sheet["font"] == %w[16px 24px 500] && sheet["gap"] == "16px"
end
expect("a 2px ink rule on every side and square corners") do
  sheet["widths"].uniq == [ "2px" ] && sheet["colors"].uniq == [ ink ] && sheet["corners"].uniq == [ "0px" ]
end
expected = wide ? 384 : js("innerWidth") * 0.75
expect("it is #{expected.round}px wide, the window's full height, on its right edge") do
  (sheet["width"] - expected).abs < 0.5 && (sheet["height"] - js("innerHeight")).abs < 0.5 &&
    (sheet["x"] + sheet["width"] - js("innerWidth")).abs < 0.5
end
backdrop = look.call(panel, "::backdrop")
expect("the backdrop is black at 80% with no blur") do
  backdrop["background"].match?(black80) && backdrop["filter"] == "none" && backdrop["opacity"].to_f == 1
end
header = look.call("#{panel} [data-slot=\"sheet-header\"]")
expect("the header pads 16px with 6px between its rows, left aligned") do
  header["padding"] == "16px" && header["gap"] == "6px" && header["align"] == "left"
end
title = look.call("#{panel} [data-slot=\"sheet-title\"]")
expect("the title is 16px weight 700 in the page's text colour") { title["font"] == %w[16px 24px 700] && title["color"] == ink }
description = look.call("#{panel} [data-slot=\"sheet-description\"]")
expect("the description is 14px on 20px at weight 500 in the page's text colour, not muted") do
  description["font"] == %w[14px 20px 500] && description["color"] == ink
end
footer = look.call("#{panel} [data-slot=\"sheet-footer\"]")
save = look.call("#{panel} [data-slot=\"sheet-footer\"] [type=\"submit\"]")
expect("the footer pads 16px, stacks its buttons 12px apart at the full width, at the panel's foot") do
  footer["padding"] == "16px" && footer["gap"] == "12px" && footer["display"] == "flex" &&
    (save["width"] - (sheet["width"] - 4 - 32)).abs < 1.5 && (sheet["y"] + sheet["height"] - 2 - (footer["y"] + footer["height"])).abs < 1
end
close = look.call("#{panel} [data-slot=\"sheet-close\"]")
expect("the close button is a bare 16px box with no fill or border, 16px from the top and right") do
  close["width"] == 16 && close["height"] == 16 && close["background"].match?(/rgba\(0, 0, 0, 0\)|transparent/) &&
    close["widths"].uniq == [ "0px" ] && (close["y"] - (sheet["y"] + 2 + 16)).abs < 1.5 &&
    (sheet["x"] + sheet["width"] - 2 - 16 - (close["x"] + close["width"])).abs < 1.5 && close["opacity"] == "1"
end
input = look.call("#neobrutalism-sheet-index-name")
expect("the labelled fields are the landed input look, 40px high with a 2px ink border") do
  input["height"] == 40 && input["widths"].uniq == [ "2px" ] && input["colors"].uniq == [ ink ] &&
    look.call("#{panel} label")["font"][2] == "700"
end
press "Escape"
expect("Escape closes it and gives focus back to the trigger") do
  poll.call { !open_state.call(panel) && focused.call(trigger) }
end
click trigger
expect("it opens again") { poll.call { open_state.call(panel) } }
click "#neobrutalism-sheet-index-close"
expect("the footer's Close closes it and gives focus back to the trigger") do
  poll.call { !open_state.call(panel) && focused.call(trigger) }
end

# With motion on the slide is Poetry's and still runs: only a person who
# asked for less motion gets the panel at once.
motion.call("no-preference")
click trigger
expect("with motion on the panel keeps Poetry's slide in") do
  poll.call { open_state.call(panel) } && js(%(getComputedStyle(document.querySelector(#{panel.to_json})).animationName)) != "none"
end
press "Escape"
expect("Escape closes it with motion on, after its slide out") { poll.call { !open_state.call(panel) && focused.call(trigger) } }
motion.call(reduced ? "reduce" : "no-preference")

# Side: the left panel, then the top panel.
trigger = "#neobrutalism-sheet-left-trigger"
panel = panel_of.call("left")
bring.call(trigger)
click trigger
expect("a click on Left opens the sheet from the left") { poll.call { open_state.call(panel) } }
wait 0.6
side = look.call(panel)
expect("it sits on the window's left edge, the full height, with a 2px rule on every side") do
  side["x"].abs < 0.5 && (side["height"] - js("innerHeight")).abs < 0.5 && side["widths"].uniq == [ "2px" ] && side["corners"].uniq == [ "0px" ]
end
expect("its lorem body is a keyboard reachable region that scrolls") do
  js(<<~JS)
    (() => {
      const region = document.querySelector(#{"#{panel} [role=\"region\"]".to_json});
      region.scrollTop = 200;
      return region.tabIndex === 0 && region.scrollHeight > region.clientHeight && region.scrollTop > 0;
    })()
  JS
end
click "#neobrutalism-sheet-left-close"
expect("Cancel closes it and gives focus back to Left") { poll.call { !open_state.call(panel) && focused.call(trigger) } }

trigger = "#neobrutalism-sheet-top-trigger"
panel = panel_of.call("top")
bring.call(trigger)
click trigger
expect("a click on Top opens the sheet from the top") { poll.call { open_state.call(panel) } }
wait 0.6
side = look.call(panel)
expect("it runs the window's full width from its top edge") do
  side["y"].abs < 0.5 && (side["width"] - js("innerWidth")).abs < 0.5 && side["widths"].uniq == [ "2px" ]
end
press "Escape"
expect("Escape closes it") { poll.call { !open_state.call(panel) && focused.call(trigger) } }

# No close button.
trigger = "#neobrutalism-sheet-bare-trigger"
panel = panel_of.call("bare")
bring.call(trigger)
click trigger
expect("a click on Open Sheet opens the sheet") { poll.call { open_state.call(panel) } }
expect("it draws no close button") { count("#{panel} [data-slot=\"sheet-close\"]").zero? }
press "Escape"
expect("Escape closes it") { poll.call { !open_state.call(panel) && focused.call(trigger) } }

# In dark the ink is the page's light text and the tint is the navy.
js(%((document.documentElement.classList.add("dark"), true)))
trigger = "#neobrutalism-sheet-index-trigger"
panel = panel_of.call("index")
bring.call(trigger)
click trigger
expect("it opens in dark") { poll.call { open_state.call(panel) } }
expect("in dark the rule is the page's light text colour, the tint is the navy and the backdrop stays black") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
    now = look.call(panel)
    dark_ink != ink && dark_tint != tint && now["colors"][0] == dark_ink && now["background"] == dark_tint &&
      look.call(panel, "::backdrop")["background"].match?(black80)
  end
end
press "Escape"
poll.call { !open_state.call(panel) }
js(%((document.documentElement.classList.remove("dark"), true)))
