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
# it. Every delayed state is polled with a deadline.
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
hidden = ->(id) { js(%{#{content.call(id)}.hidden}) }
focused = -> { js(%{(document.activeElement?.innerText || "").trim()}) }
on_button = ->(id) { js(%{document.activeElement === #{host.call(id)}}) }

%w[menu-over menu-stretch].each do |id|
  expect("#{id}'s button is Poetry's dropdown trigger, marked as the popup's anchor and ready") do
    js(%{#{host.call(id)}.classList.contains("cn-button") && #{host.call(id)}.hasAttribute("data-liquid-glass-host")}) &&
      within.call(8) { js(%{#{host.call(id)}.hasAttribute("data-liquid-glass-anchor") && #{host.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
  end
  expect("#{id}'s canvas is the button's first child and holds the glass's pixels") do
    js(%{#{host.call(id)}.firstElementChild.tagName === "CANVAS"}) && within.call(3) { drawn.call(host.call(id)) > 1000 }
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
  js(%{document.activeElement === #{content.call("menu-stretch")}})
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
