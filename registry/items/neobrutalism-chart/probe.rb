# frozen_string_literal: true

# The restyle is held by what the browser computes: every mark is solid in
# the original's palette (never Poetry's blues) and outlined 2px in the ink,
# a line is drawn in the ink, the grid is a half-transparent grey and the
# legend's swatches are framed in the ink. The tooltip opens on hover and on
# focus, takes the white surface with a 2px ink border, an 8px corner and
# 14px framed dots, walks the months by arrow key and closes on Escape with
# focus kept on the chart. In dark the ink follows the page's text while
# the fills stay as bright. Every state that follows an event is polled to
# a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight]
      };
    })()
  JS
end
# How an SVG part is painted.
paint = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      return {
        fill: style.fill, opacity: style.fillOpacity, stroke: style.stroke, width: style.strokeWidth,
        effect: style.vectorEffect, display: element.getAttribute("display")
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
      document.querySelector(".neobrutalism-chart").append(probe);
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
# Whether a chart's tooltip is drawn.
shown = lambda do |chart|
  js(<<~JS)
    (() => {
      const box = document.querySelector(#{"#{chart} [data-slot=\"chart-tooltip-content\"]".to_json});
      return !box.parentElement.hidden && box.getBoundingClientRect().width > 0;
    })()
  JS
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end
into_view = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end

area = '[data-chart="chart-neobrutalism-chart-area"]'
bar = '[data-chart="chart-neobrutalism-chart-bar"]'
line = '[data-chart="chart-neobrutalism-chart-line"]'
pie = '[data-chart="chart-neobrutalism-chart-pie"]'
area_svg = %(#{area} [data-slot="chart-svg"])
line_svg = %(#{line} [data-slot="chart-svg"])
tooltip = %(#{area} [data-slot="chart-tooltip-content"])
blue = "rgb(82, 148, 255)"
red = "rgb(255, 77, 80)"
palette = [ blue, red, "rgb(250, 204, 0)", "rgb(5, 225, 122)", "rgb(122, 131, 255)" ]
grey = "rgba(128, 128, 128, 0.5)"

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
outlined = lambda do |now, color = ink|
  now["stroke"] == color && now["width"] == "2px" && now["effect"] == "non-scaling-stroke"
end

# At rest.
expect("the stacked area's two fills are solid in the palette, each outlined 2px in the ink") do
  mobile = paint.call(%(#{area} [data-slot="chart-area"][data-key="mobile"]))
  desktop = paint.call(%(#{area} [data-slot="chart-area"][data-key="desktop"]))
  mobile["fill"] == red && desktop["fill"] == blue && [ mobile, desktop ].all? { _1["opacity"] == "1" && outlined.call(_1) }
end
expect("and their top curves are drawn in the ink too") do
  %w[mobile desktop].all? { outlined.call(paint.call(%(#{area} [data-slot="chart-area-stroke"][data-key="#{_1}"]))) }
end
expect("the bars are the original's blue and red, not Poetry's blues, each outlined 2px in the ink") do
  desktop = paint.call(%(#{bar} [data-slot="chart-bar"][data-key="desktop"]))
  mobile = paint.call(%(#{bar} [data-slot="chart-bar"][data-key="mobile"]))
  desktop["fill"] == blue && mobile["fill"] == red && [ desktop, mobile ].all? { _1["opacity"] == "1" && outlined.call(_1) }
end
expect("the line is drawn 2px in the ink and its dots keep the series blue") do
  outlined.call(paint.call(%(#{line} [data-slot="chart-line"]))) && paint.call(%(#{line} [data-slot="chart-dot"]))["fill"] == blue
end
expect("the five slices take the palette in order, each outlined 2px in the ink") do
  (0..4).all? do |index|
    slice = paint.call(%(#{pie} [data-slot="chart-pie-sector"][data-index="#{index}"]))
    slice["fill"] == palette[index] && outlined.call(slice)
  end
end
expect("grid lines are a half-transparent grey, 1px, and tick labels the muted text") do
  rule = paint.call(%(#{bar} [data-slot="chart-grid"] line))
  tick = paint.call(%(#{bar} [data-slot="chart-x-axis"] text))
  rule["stroke"] == grey && rule["width"] == "1px" && tick["fill"] == token.call("color", "var(--muted-foreground)")
end
expect("the legend's swatches are 12px in the palette with a 2px ink frame and a 2px corner") do
  swatches = js(%(document.querySelectorAll(#{"#{pie} [data-slot=\"chart-legend-swatch\"]".to_json}).length))
  swatches == 5 && (1..5).all? do |nth|
    now = look.call(%(#{pie} [data-slot="chart-legend-item"]:nth-child(#{nth}) [data-slot="chart-legend-swatch"]))
    now["width"] == 12 && now["height"] == 12 && now["background"] == palette[nth - 1] &&
      now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "2px" ]
  end
end
expect("no tooltip shows at rest") { !shown.call(area) && !shown.call(line) }

# Hover: the area chart's tooltip.
into_view.call(area_svg)
hover area_svg
expect("hovering the stacked area opens its tooltip") { poll.call { shown.call(area) } }
expect("the tooltip is the card's surface in the page's text, with a 2px ink border and an 8px corner") do
  now = look.call(tooltip)
  now["background"] == card && now["color"] == ink && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "8px" ] && now["padding"] == "6px 10px" && now["font"] == %w[12px 16px 500] &&
    now["shadow"].include?("0px 20px 25px -5px")
end
expect("its dots are 14px squares in the series colours, framed 1px in the ink with a 2px corner") do
  { "mobile" => red, "desktop" => blue }.all? do |key, color|
    now = look.call(%(#{tooltip} [data-slot="chart-tooltip-item"][data-key="#{key}"] [data-slot="chart-tooltip-indicator"]))
    now["width"] == 14 && now["height"] == 14 && now["background"] == color && now["widths"].uniq == [ "1px" ] &&
      now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "2px" ]
  end
end
expect("the series names are in the page's text, not muted") do
  look.call(%(#{tooltip} [data-slot="chart-tooltip-name"]))["color"] == ink
end
expect("the hovered month's dots on the areas are black") do
  poll.call do
    dots = js(%([...document.querySelectorAll(#{"#{area} [data-slot=\"chart-active-dot\"][data-active]".to_json})].map((dot) => getComputedStyle(dot).fill)))
    dots.size == 2 && dots.uniq == [ "rgb(0, 0, 0)" ]
  end
end
hover "#neobrutalism-chart-area-card [data-slot='card-title']"
expect("moving off the chart closes the tooltip") { poll.call { !shown.call(area) } }

# Keyboard: the chart is one stop; focus opens the first month, arrows walk.
focus area_svg
expect("focusing the area chart opens the tooltip on January") do
  poll.call { shown.call(area) && text(%(#{tooltip} [data-slot="chart-tooltip-label"])) == "January" }
end
press "ArrowRight"
expect("ArrowRight moves it to February") { poll.call { text(%(#{tooltip} [data-slot="chart-tooltip-label"])) == "February" } }
press "Escape"
expect("Escape closes it and focus stays on the chart") { poll.call { !shown.call(area) && focused.call(area_svg) } }
js(%((document.activeElement.blur(), true)))

# The line chart's tooltip has no label and one framed dot.
into_view.call(line_svg)
hover line_svg
expect("hovering the line chart opens a tooltip with no label and a 14px framed dot") do
  poll.call do
    shown.call(line) && js(%(document.querySelectorAll(#{"#{line} [data-slot=\"chart-tooltip-label\"]".to_json}).length)).zero? &&
      (dot = look.call(%(#{line} [data-slot="chart-tooltip-indicator"]))) && dot["width"] == 14 && dot["background"] == blue &&
      dot["colors"].uniq == [ ink ]
  end
end
hover "#neobrutalism-chart-line-card [data-slot='card-title']"
expect("and moving off closes it") { poll.call { !shown.call(line) } }

# In dark the ink follows the page's text; the fills stay as bright.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the outlines are the page's light text colour and the fills keep the palette") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    desktop = paint.call(%(#{bar} [data-slot="chart-bar"][data-key="desktop"]))
    dark_ink != ink && desktop["fill"] == blue && outlined.call(desktop, dark_ink) &&
      outlined.call(paint.call(%(#{area} [data-slot="chart-area"][data-key="mobile"])), dark_ink) &&
      outlined.call(paint.call(%(#{line} [data-slot="chart-line"])), dark_ink)
  end
end
focus area_svg
expect("and the tooltip's border is the light ink on the dark card, its hover dots white") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(tooltip)
    dots = js(%([...document.querySelectorAll(#{"#{area} [data-slot=\"chart-active-dot\"][data-active]".to_json})].map((dot) => getComputedStyle(dot).fill)))
    shown.call(area) && now["colors"].uniq == [ dark_ink ] && now["background"] == token.call("background-color", "var(--card)") &&
      now["color"] == dark_ink && dots.uniq == [ "rgb(255, 255, 255)" ]
  end
end
press "Escape"
js(%((document.activeElement.blur(), document.documentElement.classList.remove("dark"), true)))
