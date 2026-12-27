# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: the open bottom panel is the page tint with a
# 2px ink rule and 5px corners on its top edge only and no shadow, over a
# black 80% backdrop with no blur, with the 100 by 8px ink grab bar; the
# header is bold 18px over a 14px description in the page's text colour.
# Escape closes it and gives focus back to its trigger, and Cancel closes
# it. A panel from the right is 24rem wide with the rule on its left edge
# and its text scrolls; a panel from the left has the rule on its right
# edge. Poetry's own handle draws the same bar, a sheet with snap points
# rests its backdrop at half strength until it is raised (with motion on,
# from the first frame of its way in), nested drawers
# close one at a time, the non-modal drawer leaves the page live, and the
# profile form is a dialog from 768px up. Every state that follows an
# event is polled to a deadline.
look = lambda do |selector, pseudo = nil|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element, #{pseudo ? pseudo.to_json : "null"});
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        cssWidth: style.width, cssHeight: style.height, margin: style.marginTop,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, filter: style.backdropFilter,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight], gap: style.rowGap,
        align: style.textAlign, opacity: style.opacity, display: style.display, columns: style.gridTemplateColumns,
        letters: style.letterSpacing, transform: style.textTransform, wrap: style.textWrap,
        duration: style.transitionDuration, outline: [style.outlineStyle, style.outlineWidth]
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
      document.querySelector(".neobrutalism-drawer").append(probe);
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
open_state = lambda do |selector|
  js("document.querySelector(#{selector.to_json}).open === true")
end
bring = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end
black80 = /\A(oklch\(0 0 0 \/ 0\.8\)|rgba\(0, 0, 0, 0\.8\)|color\(srgb 0 0 0 \/ 0\.8\))\z/
panel_of = ->(name) { %(#neobrutalism-drawer-#{name} > [data-slot="drawer-content"]) }
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
wide = js("innerWidth") >= 640

# Default: the bottom sheet.
trigger = "#neobrutalism-drawer-default-trigger"
panel = panel_of.call("default")
bring.call(trigger)
click trigger
expect("a click on Open opens the bottom drawer") { poll.call { open_state.call(panel) } }
wait 0.3
sheet = look.call(panel)
expect("the panel is the page tint in the page's text colour, with no shadow, at 16px weight 500") do
  sheet["background"] == tint && sheet["color"] == ink && sheet["shadow"] == "none" && sheet["font"] == %w[16px 24px 500]
end
expect("a 2px ink rule on its top edge only, and 5px corners on its top two") do
  sheet["widths"] == %w[2px 0px 0px 0px] && sheet["colors"][0] == ink && sheet["corners"] == %w[5px 5px 0px 0px]
end
expect("it sits flush on the window's bottom edge, full width") do
  sheet["x"].abs < 0.5 && (sheet["y"] + sheet["height"] - js("innerHeight")).abs < 0.5 && (sheet["width"] - js("innerWidth")).abs < 0.5
end
expect("the panel shows no ring when it has focus") { sheet["outline"][0] == "none" || sheet["outline"][1] == "0px" }
note("what has focus on open", js("document.activeElement.id || document.activeElement.tagName"))
expect("with motion reduced the panel arrives at once") { !reduced || sheet["duration"].split(",").all? { _1.strip.to_f.zero? } }
backdrop = look.call(panel, "::backdrop")
expect("the backdrop is black at 80% with no blur") do
  backdrop["background"].match?(black80) && backdrop["filter"] == "none" && backdrop["opacity"].to_f == 1
end
bar = look.call(panel, "::before")
expect("the grab bar is a 100 by 8px fully rounded pill of ink, 8px under the rule") do
  bar["cssWidth"] == "100px" && bar["cssHeight"] == "8px" && bar["background"] == ink &&
    bar["corners"].uniq == [ "9999px" ] && bar["margin"] == "8px"
end
header = look.call("#{panel} [data-slot=\"drawer-header\"]")
expect("the header pads 16px, keeps 6px between its rows, and sits in the 300px column") do
  header["padding"] == "16px" && header["gap"] == "6px" && header["width"] == 300 &&
    (header["x"] - ((sheet["width"] - 300) / 2)).abs < 1 && header["align"] == (wide ? "left" : "center")
end
title = look.call("#{panel} [data-slot=\"drawer-title\"]")
expect("the title is 18px on 18px at weight 700, slightly tight, in the page's text colour") do
  title["font"] == %w[18px 18px 700] && title["color"] == ink && title["letters"] == "-0.45px" && title["transform"] == "none"
end
description = look.call("#{panel} [data-slot=\"drawer-description\"]")
expect("the description is 14px on 20px at weight 500 in the page's text colour, not muted") do
  description["font"] == %w[14px 20px 500] && description["color"] == ink && description["wrap"].start_with?("wrap")
end
footer = look.call("#{panel} [data-slot=\"drawer-footer\"]")
expect("the footer pads 16px and sets its two actions side by side, 12px apart") do
  footer["padding"] == "16px" && footer["gap"] == "12px" && footer["display"] == "grid" && footer["columns"].split.size == 2
end
submit = look.call("#neobrutalism-drawer-default-submit")
cancel = look.call("#neobrutalism-drawer-default-cancel")
expect("Submit is the main fill and Cancel the card's surface, both flat with a 2px ink border") do
  submit["background"] != cancel["background"] && cancel["background"] == token.call("background-color", "var(--card)") &&
    submit["shadow"] == "none" && cancel["shadow"] == "none" && submit["widths"].uniq == [ "2px" ] && cancel["colors"].uniq == [ ink ]
end
press "Escape"
expect("Escape closes it and gives focus back to the trigger") do
  poll.call { !open_state.call(panel) && focused.call(trigger) }
end
click trigger
expect("it opens again") { poll.call { open_state.call(panel) } }
click "#neobrutalism-drawer-default-cancel"
expect("Cancel closes it and gives focus back to the trigger") do
  poll.call { !open_state.call(panel) && focused.call(trigger) }
end

# With scrollable content: a panel from the right.
trigger = "#neobrutalism-drawer-scroll-trigger"
panel = panel_of.call("scroll")
bring.call(trigger)
click trigger
expect("a click on Scrollable Content opens the drawer from the right") { poll.call { open_state.call(panel) } }
wait 0.3
side = look.call(panel)
side_width = wide ? 384 : js("innerWidth") * 0.75
expect("the panel is 24rem wide from 640px up (75% below), the full height, on the window's right edge") do
  (side["width"] - side_width).abs < 0.5 && (side["height"] - js("innerHeight")).abs < 0.5 &&
    (side["x"] + side["width"] - js("innerWidth")).abs < 0.5
end
expect("a 2px ink rule on its left edge only, 5px corners on its left two, no shadow, the tint") do
  side["widths"] == %w[0px 0px 0px 2px] && side["colors"][3] == ink && side["corners"] == %w[5px 0px 0px 5px] &&
    side["shadow"] == "none" && side["background"] == tint
end
expect("the header is left-aligned from 640px up") do
  look.call("#{panel} [data-slot=\"drawer-header\"]")["align"] == (wide ? "left" : "center")
end
expect("the text scrolls inside its region") do
  js(<<~JS)
    (() => {
      const region = document.querySelector("#neobrutalism-drawer-scroll-region");
      region.scrollTop = 200;
      return region.scrollHeight > region.clientHeight && region.scrollTop > 0;
    })()
  JS
end
click "#{panel} [data-slot=\"drawer-footer\"] [data-variant=\"outline\"]"
expect("Cancel closes it and gives focus back to its trigger") do
  poll.call { !open_state.call(panel) && focused.call(trigger) }
end

# Position: a panel from the left.
trigger = "#neobrutalism-drawer-left-trigger"
panel = panel_of.call("left")
bring.call(trigger)
click trigger
expect("a click on Open Left Drawer opens the drawer from the left") { poll.call { open_state.call(panel) } }
wait 0.3
side = look.call(panel)
expect("it sits on the window's left edge with a 2px ink rule on its right edge only and 5px corners on its right two") do
  side["x"].abs < 0.5 && side["widths"] == %w[0px 2px 0px 0px] && side["colors"][1] == ink &&
    side["corners"] == %w[0px 5px 5px 0px]
end
press "Escape"
expect("Escape closes it and gives focus back to its trigger") do
  poll.call { !open_state.call(panel) && focused.call(trigger) }
end

# Swipe handle: Poetry's own handle wears the same bar.
trigger = "#neobrutalism-drawer-handle-trigger"
panel = panel_of.call("handle")
bring.call(trigger)
click trigger
expect("a click on Open Drawer opens the sheet with a handle") { poll.call { open_state.call(panel) } }
wait 0.3
strip = look.call("#{panel} [data-slot=\"drawer-swipe-handle\"]")
pill = look.call("#{panel} [data-slot=\"drawer-swipe-handle\"]", "::after")
expect("the handle is a 16px strip holding a 100 by 8px ink pill at its foot, and the panel draws no second bar") do
  strip["height"] == 16 && pill["cssWidth"] == "100px" && pill["cssHeight"] == "8px" && pill["background"] == ink &&
    pill["corners"].uniq == [ "9999px" ] && js(%(getComputedStyle(document.querySelector(#{panel.to_json}), "::before").content)) == "none"
end
press "Escape"
expect("Escape closes it") { poll.call { !open_state.call(panel) && focused.call(trigger) } }

# Snap points: the backdrop rests at half strength at the first point.
trigger = "#neobrutalism-drawer-snap-trigger"
panel = panel_of.call("snap")
bring.call(trigger)
click trigger
expect("a click on Open Snap Drawer opens the sheet at its first point") { poll.call { open_state.call(panel) } }
expect("it shows 31rem of itself, and its backdrop rests at half strength") do
  poll.call do
    sheet = look.call(panel)
    (js("innerHeight") - sheet["y"] - 496).abs < 1 && look.call(panel, "::backdrop")["opacity"].to_f == 0.5
  end
end
click "#{panel} [data-slot=\"drawer-swipe-handle\"]"
expect("a press on the handle raises the sheet, and the backdrop comes to full strength") do
  poll.call { look.call(panel)["y"].abs < 1 && look.call(panel, "::backdrop")["opacity"].to_f == 1 }
end
js(%((document.activeElement.blur(), document.querySelector(#{"#{panel} [data-slot=\"drawer-swipe-handle\"]".to_json}).focus({ focusVisible: true }), true)))
expect("keyboard focus on the handle rings its pill in ink, not the strip") do
  poll.call do
    strip = look.call("#{panel} [data-slot=\"drawer-swipe-handle\"]")
    ring = js(%((() => { const s = getComputedStyle(document.querySelector(#{"#{panel} [data-slot=\"drawer-swipe-handle\"]".to_json}), "::after"); return [s.outlineStyle, s.outlineWidth, s.outlineOffset, s.outlineColor] })()))
    strip["shadow"] == "none" && ring == [ "solid", "2px", "2px", ink ]
  end
end
press "Escape"
expect("Escape closes it") { poll.call { !open_state.call(panel) && focused.call(trigger) } }

# With motion on the sheet rises to its first point, and every frame that
# draws it is read from the click: where its top edge is and how strong
# its backdrop is. The backdrop comes up from clear to half
# strength with it, and is never stronger than that on the way.
motion = lambda do |value|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                        { name: "prefers-reduced-motion", value: value } ])
end
motion.call("no-preference")
js(<<~JS)
  (() => {
    const dialog = document.querySelector(#{panel.to_json});
    window.neobrutalismDrawerFrames = [];
    document.addEventListener("click", () => {
      const started = performance.now();
      const tick = () => {
        if (dialog.open) {
          window.neobrutalismDrawerFrames.push([dialog.getBoundingClientRect().top, Number(getComputedStyle(dialog, "::backdrop").opacity)]);
        }
        if (performance.now() - started < 700) requestAnimationFrame(tick);
      };
      requestAnimationFrame(tick);
    }, { capture: true, once: true });
    return true;
  })()
JS
click trigger
expect("with motion on it opens at its first point too") do
  poll.call { open_state.call(panel) && (js("innerHeight") - look.call(panel)["y"] - 496).abs < 1 }
end
wait 0.6
frames = js("window.neobrutalismDrawerFrames")
note("frames read as the snap sheet rose", frames.size)
expect("with motion on the sheet starts under the window and rises to its first point") do
  frames.size > 5 && frames.first[0] >= js("innerHeight") && (js("innerHeight") - frames.last[0] - 496).abs < 1
end
expect("its backdrop fades in from clear to half strength, and is never stronger on the way") do
  frames.size > 5 && frames.first[1] < 0.1 && (frames.last[1] - 0.5).abs < 0.001 && frames.all? { |_, strength| strength < 0.501 }
end
press "Escape"
expect("Escape closes it with motion on") { poll.call { !open_state.call(panel) && focused.call(trigger) } }
motion.call(reduced ? "reduce" : "no-preference")

# Nested: a drawer opened from another drawer's footer.
trigger = "#neobrutalism-drawer-nested-0-trigger"
outer = panel_of.call("nested-0")
inner = panel_of.call("nested-1")
bring.call(trigger)
click trigger
expect("a click on the nested example's Open Drawer opens the first drawer") { poll.call { open_state.call(outer) } }
click "#neobrutalism-drawer-nested-1-trigger"
expect("its footer's Open Nested Drawer opens a second drawer over it") do
  poll.call { open_state.call(inner) && open_state.call(outer) }
end
press "Escape"
expect("Escape closes the front drawer only, and focus returns to its trigger") do
  poll.call { !open_state.call(inner) && open_state.call(outer) && focused.call("#neobrutalism-drawer-nested-1-trigger") }
end
click "#neobrutalism-drawer-nested-0-close"
expect("the first drawer's Close closes it") { poll.call { !open_state.call(outer) && focused.call(trigger) } }

# Non modal: no backdrop, the page stays live.
trigger = "#neobrutalism-drawer-nonmodal-trigger"
panel = panel_of.call("nonmodal")
bring.call(trigger)
click trigger
expect("a click on Non Modal opens the drawer") { poll.call { open_state.call(panel) } }
expect("it is not modal: beside the panel the page itself takes the pointer, with no backdrop over it") do
  js(<<~JS)
    (() => {
      const dialog = document.querySelector(#{panel.to_json});
      const hit = document.elementFromPoint(4, innerHeight / 2);
      return !dialog.matches(":modal") && hit !== null && !dialog.contains(hit);
    })()
  JS
end
expect("it wears the same look: the tint and a 2px ink rule on its left edge") do
  side = look.call(panel)
  side["background"] == tint && side["widths"] == %w[0px 0px 0px 2px]
end
click "#{panel} [data-slot=\"drawer-footer\"] [data-slot=\"button\"]"
expect("its Close closes it") { poll.call { !open_state.call(panel) } }

# Responsive: a dialog from 768px up, a drawer below.
if js("innerWidth") >= 768
  trigger = "#neobrutalism-drawer-responsive-dialog-trigger"
  dialog = "#neobrutalism-drawer-responsive-dialog-content"
  expect("from 768px up the profile form opens in a dialog, and the drawer's trigger is hidden") do
    !js(%(document.querySelector("#neobrutalism-drawer-responsive-trigger").checkVisibility()))
  end
else
  trigger = "#neobrutalism-drawer-responsive-trigger"
  dialog = panel_of.call("responsive")
  expect("below 768px the profile form opens in a drawer, and the dialog's trigger is hidden") do
    !js(%(document.querySelector("#neobrutalism-drawer-responsive-dialog-trigger").checkVisibility()))
  end
end
bring.call(trigger)
click trigger
expect("a click on Edit Profile opens the form") { poll.call { open_state.call(dialog) } }
wait 0.3
label = look.call("#{dialog} label")
field = look.call("#{dialog} [data-slot=\"input\"]")
expect("its labels are 14px bold and its fields 40px high with a 2px ink border") do
  label["font"][0] == "14px" && label["font"][2] == "700" && field["height"] == 40 && field["widths"].uniq == [ "2px" ] &&
    field["colors"].uniq == [ ink ]
end
press "Escape"
expect("Escape closes it and gives focus back to Edit Profile") do
  poll.call { !open_state.call(dialog) && focused.call(trigger) }
end

# In dark the ink is the page's light text and the tint is the navy.
js(%((document.documentElement.classList.add("dark"), true)))
trigger = "#neobrutalism-drawer-default-trigger"
panel = panel_of.call("default")
bring.call(trigger)
click trigger
expect("it opens in dark") { poll.call { open_state.call(panel) } }
expect("in dark the rule and the bar are the page's light text colour and the tint is the navy") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
    now = look.call(panel)
    dark_ink != ink && dark_tint != tint && now["colors"][0] == dark_ink && now["background"] == dark_tint &&
      look.call(panel, "::before")["background"] == dark_ink && look.call(panel, "::backdrop")["background"].match?(black80)
  end
end
press "Escape"
poll.call { !open_state.call(panel) }
js(%((document.documentElement.classList.remove("dark"), true)))
