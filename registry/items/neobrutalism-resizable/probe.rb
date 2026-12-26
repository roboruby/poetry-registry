# The restyle is held by what the browser computes as well as by the keyboard:
# the first handle is a 2px ink line, Tab to it draws a 1px ink ring with a
# 1px gap, ArrowRight grows the first panel, and the stacked group's handle is
# a 2px horizontal line. In dark the ink follows the page's text.
# Every state that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        width: box.width, height: box.height, background: style.backgroundColor,
        shadow: style.boxShadow, border: [style.borderTopWidth, style.borderTopColor],
        radius: style.borderTopLeftRadius, padding: style.padding
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-resizable").append(probe);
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

group = "#neobrutalism-resizable-example"
handles = "#{group} [data-slot='resizable-handle']"
js(%(document.querySelectorAll(#{handles.to_json}).forEach((h, i) => h.dataset.probe = i === 0 ? "outer" : "inner"), true))
outer = "#{handles}[data-probe='outer']"
inner = "#{handles}[data-probe='inner']"
frame = group
panel_width = lambda { js("document.querySelector(#{group.to_json} + ' > [data-slot=resizable-panel]').getBoundingClientRect().width") }

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")

expect("the group is framed by a 2px ink border, a 5px corner and the 4px ink shadow") do
  now = look.call(frame)
  now["border"] == [ "2px", ink ] && now["radius"] == "5px" && now["shadow"].include?("4px 4px 0px 0px") &&
    now["shadow"].start_with?(ink)
end
expect("the outer handle is a 2px wide ink line") do
  now = look.call(outer)
  now["width"] == 2 && now["background"] == ink
end
expect("the stacked group's handle is a 2px high ink line") do
  now = look.call(inner)
  now["height"] == 2 && now["background"] == ink && now["width"] > 100
end
expect("the panels' content sits on the page tint with 24px of padding") do
  now = look.call("#{group} .neobrutalism-resizable-panel")
  now["padding"] == "24px" && now["background"] == tint
end

js(%(document.querySelector(#{outer.to_json}).scrollIntoView({ block: "center" }), true))
wait 0.2
js(%(document.activeElement.blur(), true))
press "Tab"
expect("Tab reaches the outer handle and draws a 1px ink ring with a 1px gap") do
  poll.call do
    js("document.activeElement === document.querySelector(#{outer.to_json})") &&
      look.call(outer)["shadow"].include?("0px 0px 0px 2px") && look.call(outer)["shadow"].include?(ink)
  end
end
before = panel_width.call
press "ArrowRight"
expect("ArrowRight grows the first panel") { poll.call { panel_width.call > before } }
grown = panel_width.call
press "ArrowLeft"
expect("ArrowLeft shrinks it back") { poll.call { panel_width.call < grown } }

js(%(document.activeElement.blur(), true))
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the ink is the light text colour and the panels turn navy") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call(outer)["background"] == dark_ink && look.call(frame)["border"][1] == dark_ink &&
      look.call("#{group} .neobrutalism-resizable-panel")["background"] != tint
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
