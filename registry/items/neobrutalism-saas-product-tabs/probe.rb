# frozen_string_literal: true

# The product tabs are held by what the browser computes as well as by the
# pointer and the keyboard. At rest the Roadmap tab is open in the main
# fill, the other two in the page tint, each an ink frame on a hard shadow;
# the window shows Usage billing selected. With motion on, the open tab's
# bar fills over six seconds and the next tab opens (the last wraps to the
# first); with motion reduced it never plays and no bar shows. A person's
# pick of a tab stops it for good. Hovering a week rewrites the live line,
# a switch turns its rule on and recounts the title, and focusing a roadmap
# bar rewrites the detail row. The tab layout is checked for the width the
# window has. Every state that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        styles: [style.borderTopStyle, style.borderRightStyle, style.borderBottomStyle, style.borderLeftStyle],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        display: style.display, animation: style.animationName
      };
    })()
  JS
end
# What a value resolves to in the block's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-saas-product-tabs").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or the deadline (three seconds unless given) passes.
poll = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

root = '[data-slot="neobrutalism-saas-product-tabs"]'
tabset = "#{root} [data-slot=\"tabs\"]"
trigger = ->(value) { "#{root} [data-slot=\"tabs-trigger\"][data-value=\"#{value}\"]" }
panel = ->(value) { "#{root} [data-slot=\"tabs-content\"][data-value=\"#{value}\"]" }
target = ->(name) { "#{root} [data-community--neobrutalism-saas-product-tabs-target=\"#{name}\"]" }
progress = "#{root} [data-slot=\"tabs-trigger\"][data-active] [data-slot=\"neobrutalism-saas-product-tabs-progress\"]"
active = -> { js("document.querySelector(#{"#{root} [data-slot=\"tabs-trigger\"][data-active]".to_json})?.dataset.value") }
shown = ->(value) { visible?(panel.(value)) && attr(trigger.(value), "aria-selected") == "true" }
# The autoplay bar's running animations, as [playState, currentTime, scaleX of the fill].
bar_runs = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(".neobrutalism-saas-product-tabs-progress-fill")).flatMap((fill) =>
      fill.getAnimations().map((animation) => [animation.playState, animation.currentTime,
        new DOMMatrix(getComputedStyle(fill).transform).a, fill.closest('[data-slot="tabs-trigger"]').dataset.value]))
  JS
end
# Takes the running bar to a moment before its end, so it finishes now.
fast_forward = lambda do
  js(<<~JS)
    (() => {
      const fill = document.querySelector(#{"#{root} [data-slot=\"tabs-trigger\"][data-active] .neobrutalism-saas-product-tabs-progress-fill".to_json});
      const animation = fill && fill.getAnimations()[0];
      if (!animation) return false;
      animation.currentTime = animation.effect.getTiming().duration - 100;
      return true;
    })()
  JS
end

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
chart = %w[#5294ff #ff4d50 #facc00 #05e17a #7a83ff].map { token.call("background-color", _1) }
width = js("innerWidth")
reduced = js("matchMedia('(prefers-reduced-motion: reduce)').matches")
note("window width", width)
note("motion reduced", reduced)

expect("the section is the card's surface under a 56px grid, with a 4px ink rule at its foot") do
  now = look.call(root)
  size, image = js("(() => { const style = getComputedStyle(document.querySelector(#{root.to_json})); " \
                   "return [style.backgroundSize, style.backgroundImage]; })()")
  note("the section's background size", size)
  now["background"] == card && now["widths"][2] == "4px" && now["colors"][2] == ink &&
    size.split(",").map(&:strip).uniq == [ "56px 56px" ] && image.scan("linear-gradient").size == 2
end
expect("at rest the Roadmap tab is open and the other two panels are hidden") do
  active.call == "roadmap" && shown.call("roadmap") && !visible?(panel.("analytics")) && !visible?(panel.("automations"))
end
expect("the open trigger is the main fill with black words, a 2px ink frame, a 5px corner and a hard 4px shadow") do
  now = look.call(trigger.("roadmap"))
  now["background"] == main && now["color"] == black && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"].include?("4px 4px 0px 0px")
end
expect("a closed trigger is the page tint with the page's words, in the same frame and shadow") do
  now = look.call(trigger.("analytics"))
  now["background"] == tint && now["color"] == ink && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["shadow"].include?("4px 4px 0px 0px")
end
expect("each trigger's icon sits in a well of its chart fill: chart-3, chart-4, chart-2") do
  wells = js("Array.from(document.querySelectorAll(#{"#{root} [data-slot=\"tabs-trigger\"] > span:first-child > span:first-child".to_json}))" \
             ".map((well) => getComputedStyle(well).backgroundColor)")
  wells == [ chart[2], chart[3], chart[1] ]
end
expect("the window is the card's surface in a 2px ink frame on a hard shadow, its title bar the page tint") do
  frame = look.call("#{panel.("roadmap")} > div")
  bar = look.call("#{panel.("roadmap")} > div > div:first-child")
  frame["background"] == card && frame["widths"].uniq == [ "2px" ] && frame["colors"].uniq == [ ink ] &&
    frame["shadow"].include?("4px 4px 0px 0px") && bar["background"] == tint && bar["widths"][2] == "2px" &&
    text("#{panel.("roadmap")} [data-slot=\"neobrutalism-saas-product-tabs-title\"]") == "Roadmap · H1 2026"
end

# The layout follows the window, as the original's breakpoints do.
boxes = js("Array.from(document.querySelectorAll(#{"#{root} [data-slot=\"tabs-trigger\"]".to_json}))" \
           ".map((element) => { const box = element.getBoundingClientRect(); return [box.left, box.top, box.width, box.height]; })")
window_box = look.call(panel.("roadmap"))
if width >= 1024
  expect("from lg the triggers are a 320px column, 20px apart, beside the window 32px off, as tall as it") do
    boxes.all? { (_1[2] - 320).abs < 0.5 } && boxes.map(&:first).uniq.size == 1 &&
      (boxes[1][1] - boxes[0][1] - boxes[0][3] - 20).abs < 0.5 &&
      (window_box["x"] - boxes[0][0] - 352).abs < 0.5 && (boxes[2][1] + boxes[2][3] - boxes[0][1] - window_box["height"]).abs < 0.5 &&
      window_box["height"] >= 479.5
  end
elsif width >= 640
  expect("from sm the triggers stand three across above the window") do
    boxes.map { _1[1] }.uniq.size == 1 && window_box["y"] > boxes[0][1] + boxes[0][3]
  end
else
  expect("below sm the triggers are stacked 12px apart, 32px above the window, with no blurb") do
    boxes.map(&:first).uniq.size == 1 && (boxes[1][1] - boxes[0][1] - boxes[0][3] - 12).abs < 0.5 &&
      (window_box["y"] - boxes[2][1] - boxes[2][3] - 32).abs < 0.5 &&
      !visible?("#{trigger.("roadmap")} > span:nth-child(2)")
  end
end

if reduced
  # Motion reduced: no autoplay, no bar, nothing running.
  expect("with motion reduced the tabs do not play: no autoplay mark, no bar, no running animation") do
    js("document.querySelector(#{root.to_json}).hasAttribute('data-autoplay')") == false && !visible?(progress) && bar_runs.call.empty?
  end
  expect("with motion reduced the panels open without the fade") { look.call(panel.("roadmap"))["animation"] == "none" }
else
  # Motion on: the bar fills, then the next tab opens.
  js(%(void document.querySelector(#{tabset.to_json}).scrollIntoView({block: "center"})))
  expect("the open tab shows the bar at its foot: 8px, a 2px ink rule over the card's surface") do
    poll.call do
      next false unless visible?(progress)

      now = look.call(progress)
      now["height"].round == 8 && now["widths"][0] == "2px" && now["colors"][0] == ink && now["background"] == card
    end
  end
  first = nil
  expect("the bar's fill runs, from the left, in the ink") do
    poll.call { (first = bar_runs.call).size == 1 && first[0][0] == "running" && first[0][3] == "roadmap" } &&
      look.call("#{progress} > span")["background"] == ink
  end
  wait(0.8)
  expect("the bar grows while the tabs are in view") do
    later = bar_runs.call
    later.size == 1 && later[0][1] > first[0][1] + 500 && later[0][2] > first[0][2]
  end
  expect("the panels fade up as they open") { look.call(panel.("roadmap"))["animation"] == "community-neobrutalism-saas-product-tabs-enter" }
  # Out of view the bar pauses where it is: the tab set is moved off the
  # window for a moment, then put back.
  js(%(void (document.querySelector(#{tabset.to_json}).style.translate = "0 -10000px")))
  held_at = nil
  expect("out of view the bar pauses where it is") do
    poll.call { (runs = bar_runs.call).size == 1 && runs[0][0] == "paused" && (held_at = runs[0][1]) } &&
      (wait(0.6) || true) && bar_runs.call[0][1] == held_at && active.call == "roadmap"
  end
  js(%(void document.querySelector(#{tabset.to_json}).style.removeProperty("translate")))
  expect("back in view it runs on from there") do
    poll.call { (runs = bar_runs.call).size == 1 && runs[0][0] == "running" && runs[0][1] >= held_at }
  end
  expect("when the bar is full, about six seconds in, the Analytics tab opens") { poll.call(8) { shown.call("analytics") } }
  expect("the bar starts again from empty on Analytics") do
    poll.call { (runs = bar_runs.call).size == 1 && runs[0][3] == "analytics" && runs[0][1] < 1500 } && visible?(progress)
  end
  fast_forward.call
  expect("then Automations opens") { poll.call { shown.call("automations") } }
  fast_forward.call
  expect("and after the last tab the first opens again") { poll.call { shown.call("roadmap") } }
end

click trigger.("analytics")
expect("a click on Analytics opens its panel") { poll.call { shown.call("analytics") && !visible?(panel.("roadmap")) } }
expect("a person's pick removes the autoplay bar and stops its animation") do
  poll.call { !visible?(progress) && bar_runs.call.empty? && !js("document.querySelector(#{root.to_json}).hasAttribute('data-autoplay')") }
end
wait(7)
expect("seven seconds later Analytics is still open: autoplay stays off") { shown.call("analytics") }

# Analytics.
line = "#{root} [data-slot=\"neobrutalism-saas-product-tabs-week-line\"]"
week = ->(number) { "#{target.("week")}[aria-label^=\"Week #{number}:\"]" }
expect("at rest week 8 is selected and the live line reads it") do
  text(line) == "Week 8 · 80 closed · 12 opened" && attr(week.(8), "aria-pressed") == "true" && attr(line, "aria-live") == "polite"
end
expect("the selected week is framed in dashed ink on the page tint; the others have a clear frame") do
  now = look.call(week.(8))
  other = look.call(week.(2))
  now["styles"].uniq == [ "dashed" ] && now["colors"].uniq == [ ink ] && now["background"] == tint &&
    other["colors"].uniq == [ "rgba(0, 0, 0, 0)" ] && other["background"] == "rgba(0, 0, 0, 0)"
end
expect("a week's bars: opened in chart-3 over closed in chart-1, sized by their share") do
  opened, closed = js("Array.from(document.querySelector(#{week.(3).to_json}).children).map((bar) => [getComputedStyle(bar).backgroundColor, " \
                      "bar.getBoundingClientRect().height])")
  inner = js("(() => { const button = document.querySelector(#{week.(3).to_json}); const style = getComputedStyle(button); " \
             "return button.clientHeight - parseFloat(style.paddingTop) - parseFloat(style.paddingBottom); })()")
  opened[0] == chart[2] && closed[0] == chart[0] && (opened[1] - inner * 0.30).abs < 1 && (closed[1] - inner * 0.46).abs < 1
end
hover week.(3)
expect("hovering week 3 rewrites the live line") { poll.call { text(line) == "Week 3 · 46 closed · 30 opened" } }
expect("and presses week 3, not week 8") { attr(week.(3), "aria-pressed") == "true" && attr(week.(8), "aria-pressed") == "false" }
focus week.(5)
expect("focusing week 5 selects it from the keyboard") do
  poll.call { text(line) == "Week 5 · 58 closed · 26 opened" && attr(week.(5), "aria-pressed") == "true" }
end

# Automations.
click trigger.("automations")
expect("a click on Automations opens its panel") { poll.call { shown.call("automations") } }
title = "#{panel.("automations")} [data-slot=\"neobrutalism-saas-product-tabs-title\"]"
rule = ->(number) { "#{target.("rule")}:nth-child(#{number})" }
toggle = ->(number) { "#{rule.(number)} [data-slot=\"switch\"]" }
expect("at rest two of three rules are on") { text(title) == "Automations · 2 of 3 active" }
expect("each switch is named for its rule") do
  [ 1, 2, 3 ].map { attr(toggle.(_1), "aria-label") } == [ "Toggle rule: Issue created", "Toggle rule: PR merged", "Toggle rule: Issue stale" ]
end
expect("a rule on is a solid ink frame on the page tint with a 2px shadow, its chips in chart-1, -3 and -4 with black words") do
  now = look.call(rule.(1))
  chips = js("Array.from(document.querySelectorAll(#{"#{rule.(1)} .neobrutalism-saas-product-tabs-chip".to_json}))" \
             ".map((chip) => [getComputedStyle(chip).backgroundColor, getComputedStyle(chip).color])")
  now["styles"].uniq == [ "solid" ] && now["background"] == tint && now["shadow"].include?("2px 2px 0px 0px") &&
    chips == [ [ chart[0], black ], [ chart[2], black ], [ chart[3], black ] ] && text("#{rule.(1)} [data-community--neobrutalism-saas-product-tabs-target=\"ruleWord\"]") == "On"
end
expect("the rule off is a dashed frame on the card's surface, its chips on the page tint, its word Off") do
  now = look.call(rule.(3))
  chips = js("Array.from(document.querySelectorAll(#{"#{rule.(3)} .neobrutalism-saas-product-tabs-chip".to_json}))" \
             ".map((chip) => getComputedStyle(chip).backgroundColor)")
  now["styles"].uniq == [ "dashed" ] && now["background"] == card && now["shadow"] == "none" && chips.uniq == [ tint ] &&
    text("#{rule.(3)} [data-community--neobrutalism-saas-product-tabs-target=\"ruleWord\"]") == "Off" &&
    attr(toggle.(3), "aria-checked") == "false"
end
click toggle.(3)
expect("a click on the third switch turns it on and counts three of three") do
  poll.call { attr(toggle.(3), "aria-checked") == "true" && text(title) == "Automations · 3 of 3 active" }
end
expect("the third rule's word reads On, and its frame turns solid on the page tint") do
  poll.call do
    now = look.call(rule.(3))
    text("#{rule.(3)} [data-community--neobrutalism-saas-product-tabs-target=\"ruleWord\"]") == "On" &&
      now["styles"].uniq == [ "solid" ] && now["background"] == tint
  end
end
js(%(void document.querySelector(#{toggle.(1).to_json}).scrollIntoView({block: "center"})))
wait(0.2)
focus toggle.(1)
press " "
expect("Space on the first switch turns it off: two of three, and its word Off") do
  poll.call do
    attr(toggle.(1), "aria-checked") == "false" && text(title) == "Automations · 2 of 3 active" &&
      text("#{rule.(1)} [data-community--neobrutalism-saas-product-tabs-target=\"ruleWord\"]") == "Off"
  end
end

# Roadmap.
click trigger.("roadmap")
expect("a click on Roadmap opens its panel") { poll.call { shown.call("roadmap") } }
detail = "#{root} [data-slot=\"neobrutalism-saas-product-tabs-detail\"]"
bar = ->(name) { "#{target.("bar")}[aria-label^=#{"#{name}:".to_json}]" }
meter = target.("detailMeter")
meter_share = -> { js("(() => { const fill = document.querySelector(#{meter.to_json}); return fill.getBoundingClientRect().width / fill.parentElement.clientWidth; })()") }
expect("at rest Usage billing is selected: lifted onto a 4px shadow, and the detail row reads it") do
  now = look.call(bar.("Usage billing"))
  attr(bar.("Usage billing"), "aria-pressed") == "true" && now["translate"] == "-2px -2px" && now["shadow"].include?("4px 4px 0px 0px") &&
    text(detail) == "Usage billing In progress Owner: Billing 64%" && (meter_share.call - 0.64).abs < 0.02
end
expect("the detail row is the page tint in an ink frame, its status chip the card's surface") do
  row = look.call(detail)
  row["background"] == tint && row["widths"].uniq == [ "2px" ] && look.call(target.("detailStatus"))["background"] == card &&
    attr(detail, "aria-live") == "polite"
end
expect("a bar at rest sits on a 2px shadow, hatched over its progress") do
  now = look.call(bar.("Mobile app"))
  hatch = js("getComputedStyle(document.querySelector(#{"#{bar.("Mobile app")} > span".to_json})).backgroundImage")
  now["translate"] == "none" && now["shadow"].include?("2px 2px 0px 0px") && now["background"] == chart[2] &&
    hatch.include?("repeating-linear-gradient") && hatch.include?("0.15")
end
js(%(void document.querySelector(#{bar.("Mobile app").to_json}).scrollIntoView({block: "center"})))
wait(0.2)
focus bar.("Mobile app")
expect("focusing the Mobile app bar rewrites the detail row: Mobile app, In progress, 38%") do
  poll.call { text(detail) == "Mobile app In progress Owner: Mobile 38%" }
end
expect("the Mobile app bar is pressed and lifted, Usage billing released") do
  poll.call do
    attr(bar.("Mobile app"), "aria-pressed") == "true" && attr(bar.("Usage billing"), "aria-pressed") == "false" &&
      look.call(bar.("Mobile app"))["translate"] == "-2px -2px" && look.call(bar.("Usage billing"))["translate"] == "none"
  end
end
expect("the detail square takes the bar's chart-3 and the meter fills to 38%") do
  poll.call { look.call(target.("detailSquare"))["background"] == chart[2] && (meter_share.call - 0.38).abs < 0.02 }
end
hover bar.("Public API v2")
expect("hovering Public API v2 reads it: Shipped, 100%, a full meter") do
  poll.call { text(detail) == "Public API v2 Shipped Owner: Platform 100%" && (meter_share.call - 1).abs < 0.02 }
end

# The keyboard on the tabs, and the pointer's lift on a closed trigger.
focus trigger.("roadmap")
press "ArrowRight"
expect("ArrowRight on the Roadmap tab opens Analytics and moves focus there") do
  poll.call { shown.call("analytics") && focused.call(trigger.("analytics")) }
end
expect("a focused trigger keeps its ink frame and draws a 2px ink ring 2px off") do
  now = look.call(trigger.("analytics"))
  now["colors"].uniq == [ ink ] && now["shadow"].include?("0px 0px 0px 4px")
end
if js("matchMedia('(hover: hover)').matches")
  hover trigger.("automations")
  expect("a closed trigger under the pointer lifts 2px onto a 6px shadow") do
    poll.call do
      now = look.call(trigger.("automations"))
      now["translate"] == "-2px -2px" && now["shadow"].include?("6px 6px 0px 0px")
    end
  end
  hover trigger.("analytics")
  expect("the open trigger does not lift") { look.call(trigger.("analytics"))["translate"] == "none" }
end
