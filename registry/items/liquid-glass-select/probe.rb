# frozen_string_literal: true

# Delivery's button is Poetry's select trigger as the popup's anchor:
# marked ready, its canvas the button's first child and holding the glass's
# pixels; its list is hidden at rest and marked as the popup's surface. With
# motion on, a click opens it: the list lies 12 px under the button, as
# wide as it, the pane's own CSS look gives way to the glass, whose canvas
# draws, the options arrive, and focus is on the first one. ArrowDown and
# Enter choose Express: the list closes, focus is back on the button, and
# the button and the hidden native select show it. Reopened, Express is
# focused and semibold. A click on the disabled option changes nothing,
# typeahead moves to Same day, and Escape closes it with focus on the
# button and Express still chosen. A click on the button closes it by the
# glass's exit (the list held, its own 60 s wait running, until the glass
# is back in). Enter on the focused button opens it. The quick select
# carries its tempo; the disabled one does not open. Every delayed state is
# polled with a deadline.
trigger = ->(id) { %{document.getElementById("#{id}")} }
content = ->(id) { %{document.getElementById(#{trigger.call(id)}.getAttribute("aria-controls"))} }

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
on_button = ->(id) { js(%(document.activeElement === #{trigger.call(id)})) }
shown = ->(id) { js(%{#{trigger.call(id)}.querySelector('[data-slot="select-value"]').textContent.trim()}) }
native = ->(id) { js(%{#{trigger.call(id)}.closest('[data-slot="select"]').querySelector('[data-slot="select-native"]').value}) }
option = ->(id, words) { %{[...#{content.call(id)}.querySelectorAll('[role="option"]')].find((row) => row.innerText.trim() === "#{words}")} }

expect("Delivery's button is Poetry's select trigger, marked as the popup's anchor and ready") do
  js(%{#{trigger.call("delivery")}.getAttribute("role") === "combobox" && #{trigger.call("delivery")}.dataset.slot === "select-trigger"}) &&
    within.call(8) { js(%{#{trigger.call("delivery")}.hasAttribute("data-liquid-glass-anchor") && #{trigger.call("delivery")}.hasAttribute("data-liquid-glass-ready")}) }
end
expect("its canvas is the button's first child and holds the glass's pixels") do
  js(%(#{trigger.call("delivery")}.firstElementChild.tagName === "CANVAS")) && within.call(3) { drawn.call(trigger.call("delivery")) > 1000 }
end
expect("its list is hidden at rest and marked as the popup's surface") do
  hidden.call("delivery") && js(%{#{content.call("delivery")}.hasAttribute("data-liquid-glass-popup")})
end
expect("the label above names the button") do
  js(%{#{trigger.call("delivery")}.labels[0]?.textContent.trim()}) == "Delivery"
end
note("the button's size", js(%{((el) => [el.offsetWidth, el.offsetHeight, getComputedStyle(el).fontSize, getComputedStyle(el).fontWeight])(#{trigger.call("delivery")})}))
expect("the button is a 256 by 48 px pill of 15 px medium text showing the placeholder") do
  js(%{((el) => el.offsetWidth === 256 && el.offsetHeight === 48 && getComputedStyle(el).fontSize === "15px" && getComputedStyle(el).fontWeight === "500")(#{trigger.call("delivery")})}) &&
    shown.call("delivery") == "Choose a speed" && native.call("delivery") == ""
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])

click "#delivery"
expect("a click opens the list") { within.call(2) { open.call("delivery") } }
expect("the open list's pane has given its CSS look to the glass: no fill, no border") do
  js(%{getComputedStyle(#{content.call("delivery")}).backgroundColor}).match?(/rgba\(0, 0, 0, 0\)|transparent/) &&
    js(%{getComputedStyle(#{content.call("delivery")}).borderTopWidth}) == "0px"
end
expect("the list's surface canvas draws once it is open") { within.call(4) { drawn.call(content.call("delivery")) > 2000 } }
note("the list against its button", js(%{[#{trigger.call("delivery")}.getBoundingClientRect().toJSON(), #{content.call("delivery")}.getBoundingClientRect().toJSON()]}))
expect("the list lies 12 px under its button, as wide as it") do
  within.call(3) do
    js(%{((button, list) => Math.abs(list.top - button.bottom - 12) < 1.5 && Math.abs(list.width - button.width) < 1 && Math.abs(list.left - button.left) < 1)(#{trigger.call("delivery")}.getBoundingClientRect(), #{content.call("delivery")}.getBoundingClientRect())})
  end
end
expect("the options sit inside the pane's 6 px padding, 40 px tall") do
  within.call(3) do
    js(%{((pane, rows) => rows.every((row) => { const box = row.getBoundingClientRect(); return Math.abs(box.left - pane.left - 6) < 1 && Math.abs(pane.right - box.right - 6) < 1 && Math.round(box.height) === 40; }))(#{content.call("delivery")}.getBoundingClientRect(), [...#{content.call("delivery")}.querySelectorAll('[role="option"]')])})
  end
end
expect("the options arrive: Same day is fully shown, the disabled option at 40%") do
  within.call(3) do
    js(%{getComputedStyle(#{option.call("delivery", "Same day")}).opacity}) == "1" &&
      js(%{getComputedStyle(#{option.call("delivery", "Pickup (closed today)")}).opacity}) == "0.4"
  end
end
expect("opened by a pointer, focus is on the first option, Standard") { within.call(1) { focused.call == "Standard" } }
shot "open"
press "ArrowDown"
expect("ArrowDown moves to Express") { within.call(1) { focused.call == "Express" } }
press "Enter"
expect("Enter chooses Express and closes the list") { within.call(3) { hidden.call("delivery") } }
expect("focus is back on the button, which shows Express") do
  within.call(2) { on_button.call("delivery") } && shown.call("delivery") == "Express"
end
expect("the hidden native select carries express for the form, under its name") do
  native.call("delivery") == "express" &&
    js(%{#{trigger.call("delivery")}.closest('[data-slot="select"]').querySelector('[data-slot="select-native"]').name}) == "delivery"
end

click "#delivery"
expect("reopened, Express is focused, chosen and semibold") do
  within.call(2) { open.call("delivery") } && within.call(1) { focused.call == "Express" } &&
    js(%{#{option.call("delivery", "Express")}.getAttribute("aria-selected")}) == "true" &&
    js(%{getComputedStyle(#{option.call("delivery", "Express")}).fontWeight}) == "600"
end
within.call(3) { drawn.call(content.call("delivery")) > 2000 }
js(%{#{option.call("delivery", "Pickup (closed today)")}.click()})
expect("a click on the disabled option changes nothing: the list stays open on Express") do
  sleep 0.3
  open.call("delivery") && native.call("delivery") == "express" && shown.call("delivery") == "Express"
end
js(%{#{option.call("delivery", "Express")}.focus()})
press "s"
expect("typing s moves focus to Same day without choosing it") do
  within.call(1) { focused.call == "Same day" } && native.call("delivery") == "express"
end
press "Escape"
expect("Escape closes the list") { within.call(3) { hidden.call("delivery") } }
expect("focus is back on the button, Express still chosen") do
  within.call(2) { on_button.call("delivery") } && shown.call("delivery") == "Express"
end

click "#delivery"
within.call(2) { open.call("delivery") }
within.call(3) { drawn.call(content.call("delivery")) > 2000 }
sleep 1.2
# Records the close as it happens: what the closing list holds on to, and when it is hidden.
js(<<~JS)
  (() => {
    const pane = #{content.call("delivery")};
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
click "#delivery"
expect("a click on the button closes it, and once the glass's exit has ended the list is hidden") do
  within.call(4) { hidden.call("delivery") }
end
note("the close", js("window.glassExit"))
expect("the closing list was held by the glass's exit (its own wait 60 s, the hold running), not by a timer") do
  exit = js("window.glassExit")
  exit["wait"] == "60s" && exit["holds"] == 1 && exit["took"].to_f.between?(50, 2000)
end

js(%{void #{trigger.call("delivery")}.scrollIntoView({ block: "center" })})
sleep 0.2
focus "#delivery"
press "Enter"
expect("Enter on the focused button opens it, with focus on Express") do
  within.call(2) { open.call("delivery") } && within.call(1) { focused.call == "Express" }
end
press "Escape"
expect("Escape closes it again, with focus back on the button") do
  within.call(3) { hidden.call("delivery") } && within.call(2) { on_button.call("delivery") }
end

expect("the quick select carries its tempo on its anchor and shows 30 days") do
  within.call(8) { js(%(#{trigger.call("return-window")}.dataset.liquidGlassTempo === "quick")) } && shown.call("return-window") == "30 days"
end
expect("the disabled select's button is disabled at 40%") do
  js(%{#{trigger.call("courier")}.disabled && getComputedStyle(#{trigger.call("courier")}).opacity === "0.4"})
end
js(%{#{trigger.call("courier")}.click()})
expect("and a click does not open it") do
  sleep 0.3
  hidden.call("courier")
end

# The look without the glass fades the list, before the glass is mounted and where it cannot draw (no WebGL2).
# Asked of the closed list, its marks changed for the moment.
fade = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      const pane = document.querySelector(".liquid-glass-select-content[data-liquid-glass-popup]");
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const length = () => getComputedStyle(pane.querySelector('[data-slot="select-viewport"]')).transitionDuration;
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
    const trigger = document.querySelector('[data-slot="select-trigger"]');
    const pane = document.getElementById(trigger.getAttribute("aria-controls"));
    document.documentElement.dataset.motion = "full";
    window.glassFade = { pane, seen: [] };
    const frame = () => {
      if (!window.glassFade) return;
      if (pane.hasAttribute("data-ending-style")) window.glassFade.seen.push(Number(getComputedStyle(pane.querySelector('[data-slot="select-viewport"]')).opacity));
      requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
  })()
JS
click '[data-slot="select-trigger"]'
wait 1.5
js('window.glassFade.pane.setAttribute("data-liquid-glass-off", "")')
wait 0.3
press "Escape"
wait 1
expect("where the glass cannot draw the list fades out as it closes") do
  js("window.glassFade.pane.hidden") && js("window.glassFade.seen").count { |opacity| opacity.between?(0.02, 0.98) } >= 2
end
js("window.glassFade = null; delete document.documentElement.dataset.motion")
