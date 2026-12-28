# frozen_string_literal: true

# Remind me is Poetry's popover trigger as the popup's anchor: marked ready,
# its canvas the button's first child and holding the glass's pixels, its
# label spelled letter by letter behind one hidden copy. With motion on, a
# click opens it: the panel's own CSS look gives way to the glass, whose
# canvas draws, the panel settles centred over its button, the button's
# label gives way to it, and focus is on the first close. The panel is a
# dialog named by its title and described by its description. A press on
# Tonight at 8 says so (community--liquid-glass-popover:close, value
# tonight) and closes it by the glass's exit: the panel is held, its own
# 60 s wait running, until the glass is back in, then hidden, with focus
# back on the button. Enter on the focused button opens it again, and
# Escape closes it with focus back on the button. Focus leaving the open
# panel for another control closes it and stays there. Every delayed state
# is polled with a deadline.
trigger = %{document.querySelector("#remind-me [data-slot='popover-trigger']")}
panel = %{document.getElementById(#{trigger}.getAttribute("aria-controls"))}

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
open = -> { js(%{(() => { const pane = #{panel}; return pane.hasAttribute("data-open") && !pane.hidden })()}) }
hidden = -> { js(%(#{panel}.hidden)) }
focused = -> { js(%{(document.activeElement?.innerText || "").trim()}) }
on_button = -> { js(%(document.activeElement === #{trigger})) }
middle = ->(element) { %{((box) => box.top + box.height / 2)(#{element}.getBoundingClientRect())} }
came_in = -> { js(%{getComputedStyle(#{panel}.querySelector("[data-liquid-glass-list]")).opacity}) == "1" }

expect("the button is Poetry's popover trigger, marked as the popup's anchor and ready") do
  js(%{#{trigger}.classList.contains("cn-button") && #{trigger}.hasAttribute("data-liquid-glass-host")}) &&
    within.call(8) { js(%{#{trigger}.hasAttribute("data-liquid-glass-anchor") && #{trigger}.hasAttribute("data-liquid-glass-ready")}) }
end
expect("its canvas is the button's first child and holds the glass's pixels") do
  js(%(#{trigger}.firstElementChild.tagName === "CANVAS")) && within.call(3) { drawn.call(trigger) > 1000 }
end
expect("the panel is hidden at rest and marked as the popup's surface") do
  hidden.call && js(%{#{panel}.hasAttribute("data-liquid-glass-popup") && #{panel}.hasAttribute("data-liquid-glass-skip")})
end
note("the button's size", js(%{[#{trigger}.offsetHeight, getComputedStyle(#{trigger}).fontSize, getComputedStyle(#{trigger}).fontWeight]}))
expect("the button is a 48 px pill of 15 px medium text, as the original's") do
  js(%{#{trigger}.offsetHeight === 48 && getComputedStyle(#{trigger}).fontSize === "15px" && getComputedStyle(#{trigger}).fontWeight === "500"})
end
expect("its label is spelled letter by letter, read once from a hidden copy") do
  js(%{#{trigger}.querySelectorAll("[data-liquid-glass-char]").length}) == "Remind me".length &&
    js(%{#{trigger}.querySelector(".sr-only").textContent}) == "Remind me"
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])

click "#remind-me [data-slot='popover-trigger']"
expect("a click opens it") { within.call(2) { open.call } }
expect("the open panel has given its CSS look to the glass: no fill, no border") do
  js(%{getComputedStyle(#{panel}).backgroundColor}).match?(/rgba\(0, 0, 0, 0\)|transparent/) &&
    js(%{getComputedStyle(#{panel}).borderTopWidth}) == "0px"
end
expect("the panel's surface canvas draws once it is open") { within.call(4) { drawn.call(panel) > 2000 } }
expect("the panel settles centred over its button") do
  within.call(3) { js(%{Math.abs(#{middle.call(panel)} - #{middle.call(trigger)})}) < 2 }
end
expect("it is the original's 288 px wide") { js(%{Math.round(#{panel}.getBoundingClientRect().width)}) == 288 }
expect("the button's label has given way to the panel") do
  within.call(3) { js(%{#{trigger}.hasAttribute("data-liquid-glass-morphing")}) }
end
expect("the content has come in: the last close is fully shown") do
  within.call(3) { came_in.call }
end
expect("focus has moved to the first close, In an hour") { within.call(2) { focused.call == "In an hour" } }
expect("the panel is a dialog named by its title and described by its description") do
  js(%{#{panel}.getAttribute("role")}) == "dialog" && js(%{#{panel}.getAttribute("aria-label")}) == "Remind me" &&
    js(%{document.getElementById(#{panel}.getAttribute("aria-describedby"))?.textContent}) ==
      "We will send one notification, then leave you alone."
end
shot "open"

# Records the close as it happens: the event a close dispatches, what the closing panel holds on
# to, and when it is hidden.
js(<<~JS)
  (() => {
    const pane = #{panel};
    window.glassClose = {};
    document.addEventListener("community--liquid-glass-popover:close", (event) => {
      window.glassClose.value = event.detail.value;
      window.glassClose.from = event.target.id;
    }, { once: true });
    const watch = new MutationObserver(() => {
      if (pane.hasAttribute("data-ending-style") && !window.glassClose.at) {
        window.glassClose.at = performance.now();
        window.glassClose.wait = getComputedStyle(pane).transitionDuration;
        window.glassClose.holds = pane.querySelector(":scope > [data-liquid-glass-hold]")?.getAnimations().length ?? 0;
      }
      if (pane.hidden && window.glassClose.at && !window.glassClose.took) {
        window.glassClose.took = performance.now() - window.glassClose.at;
        watch.disconnect();
      }
    });
    watch.observe(pane, { attributes: true, attributeFilter: ["data-ending-style", "hidden"] });
    return true;
  })()
JS
click text: "Tonight at 8"
expect("a press on Tonight at 8 closes it, and once the glass's exit has ended the panel is hidden") do
  within.call(4) { hidden.call }
end
note("the close", js("window.glassClose"))
expect("the close said which: community--liquid-glass-popover:close from the root, value tonight") do
  js("window.glassClose.value") == "tonight" && js("window.glassClose.from") == "remind-me"
end
expect("the closing panel was held by the glass's exit (its own wait 60 s, the hold running), not by a timer") do
  close = js("window.glassClose")
  close["wait"] == "60s" && close["holds"] == 1 && close["took"].to_f.between?(50, 2500)
end
expect("and focus is back on the button") { within.call(2) { on_button.call } }
expect("the button's label is back, letter by letter") do
  within.call(3) { !js(%{#{trigger}.hasAttribute("data-liquid-glass-morphing")}) }
end

js(%{(() => { #{trigger}.blur(); #{trigger}.scrollIntoView({ block: "center" }); return true })()})
sleep 0.3
focus "#remind-me [data-slot='popover-trigger']"
press "Enter"
expect("Enter on the focused button opens it, with focus on the first close") do
  within.call(2) { open.call } && within.call(2) { focused.call == "In an hour" }
end
# As a person would, once the panel has come in.
within.call(4) { came_in.call }
press "Escape"
expect("Escape closes it again, with focus back on the button") do
  within.call(6) { hidden.call } && within.call(2) { on_button.call }
end

click "#remind-me [data-slot='popover-trigger']"
within.call(2) { open.call }
within.call(2) { focused.call == "In an hour" }
within.call(4) { came_in.call }
js(<<~JS)
  (() => {
    const outside = document.createElement("button");
    outside.id = "remind-me-outside";
    outside.textContent = "Elsewhere";
    #{trigger}.closest(".relative").append(outside);
    outside.focus();
    return true;
  })()
JS
expect("focus leaving the open panel for another control closes it, and stays where it went") do
  within.call(6) { hidden.call } && js(%(document.activeElement?.id)) == "remind-me-outside"
end
js(%{(() => { document.getElementById("remind-me-outside").remove(); return true })()})

# The look without the glass fades the list, before the glass is mounted and where it cannot draw (no WebGL2).
# Asked of the closed list, its marks changed for the moment.
fade = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      const pane = document.querySelector(".liquid-glass-popover-content[data-liquid-glass-popup]");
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
    const trigger = document.querySelector('[data-slot="popover-trigger"]');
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
click '[data-slot="popover-trigger"]'
wait 1.5
js('window.glassFade.pane.setAttribute("data-liquid-glass-off", "")')
wait 0.3
press "Escape"
wait 1
expect("where the glass cannot draw the list fades out as it closes") do
  js("window.glassFade.pane.hidden") && js("window.glassFade.seen").count { |opacity| opacity.between?(0.02, 0.98) } >= 2
end
js("window.glassFade = null; delete document.documentElement.dataset.motion")
