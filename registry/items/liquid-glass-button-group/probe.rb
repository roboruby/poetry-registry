# frozen_string_literal: true

# The message toolbar is one role=toolbar of nested groups: Back, Archive
# and Report, Snooze and the three dots each a body of glass of its own,
# the outer group drawing none. Every body draws its glass (marked ready,
# its canvas first and holding pixels); the dots' body is the menu's anchor,
# white and painted in its own colour. The sizes are 28, 32 and 40 px items
# in 32, 40 and 48 px bodies, and the stacked map control takes rounded
# corners. Tab lands on one item, Back, which shows its word under the
# keyboard's focus and its body grows; the arrows move between the items,
# Home and End reach the ends, and Tab leaves. Archive and Report show their
# words where the row has room. A hover shows Back's word too. With motion
# on, a hover on any item swells its whole body. The three dots open the
# menu out of their group: the menu's surface draws and the dots' glass
# grows into it, and Escape closes it with focus back on the dots. Zoom in
# is disabled: the arrows reach it, a click and Enter do nothing, while
# Zoom out still acts. Every delayed state is polled with a deadline.
host = ->(id) { %{document.getElementById("#{id}")} }
dots = %{document.querySelector('#message-more [aria-haspopup]')}
menu = %{document.getElementById(#{dots}.getAttribute("aria-controls"))}
bodies = %w[message-back message-file message-later follow branch edit-sm edit-md edit-lg map-zoom]

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# How many pixels of the canvas that is the element's first child are not transparent.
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
ready = ->(element) { js(%{#{element}.hasAttribute("data-liquid-glass-ready")}) }
width = ->(id) { js(%{#{host.call(id)}.offsetWidth}) }
on = ->(id) { js(%{document.activeElement === #{host.call(id)}}) }
revealed = ->(id) { js(%{#{host.call(id)}.hasAttribute("data-revealed")}) }
scale = ->(id) { js(%{#{host.call(id)}.style.scale}).to_s.split.first.to_f.then { _1.zero? ? 1.0 : _1 } }
away = -> { @page.mouse.move(x: 2, y: 2) }

expect("the message toolbar is one toolbar named Message, its groups groups of it, and it draws no glass itself") do
  js(%{(() => {
    const bar = #{host.call("message-actions")};
    const groups = [...bar.querySelectorAll('[data-slot="liquid-glass-button-group"]')];
    return bar.getAttribute("role") === "toolbar" && bar.getAttribute("aria-label") === "Message" &&
      !bar.hasAttribute("data-liquid-glass-host") && !bar.querySelector(":scope > canvas") &&
      groups.length === 4 && groups.every((group) => group.getAttribute("role") === "group");
  })()})
end
bodies.each do |id|
  expect("#{id} draws its glass: marked ready, its canvas first and holding pixels") do
    within.call(8) { ready.call(host.call(id)) } &&
      js(%{#{host.call(id)}.firstElementChild.tagName === "CANVAS"}) && within.call(3) { drawn.call(host.call(id)) > 500 }
  end
end
expect("the dots' body is the menu's anchor, painted in its own colour, and its glass draws") do
  js(%{#{host.call("message-more")}.hasAttribute("data-liquid-glass-fill")}) &&
    within.call(8) { js(%{#{host.call("message-more")}.hasAttribute("data-liquid-glass-anchor")}) && ready.call(host.call("message-more")) } &&
    within.call(3) { drawn.call(host.call("message-more")) > 500 }
end
expect("once ready, a body's own fill gives way to the glass") do
  js(%{getComputedStyle(#{host.call("message-file")}).backgroundColor}).match?(/rgba\(0, 0, 0, 0\)|transparent/)
end
expect("Snooze's clear glass on the light stage is light-toned") { attr("#message-later", "data-liquid-glass-tone") == "light" }

sizes = js(%{["edit-sm", "edit-md", "edit-lg"].map((id) => { const group = document.getElementById(id); const item = group.querySelector('[data-slot="liquid-glass-button-group-item"]'); return [group.offsetHeight, item.offsetHeight, getComputedStyle(item).fontSize, getComputedStyle(item).fontWeight]; })})
note("sizes", sizes)
expect("the three sizes are 28, 32 and 40 px items, semibold, in bodies of 32, 40 and 48 px") do
  sizes.map(&:first) == [ 32, 40, 48 ] && sizes.map { _1[1] } == [ 28, 32, 40 ] &&
    sizes.map { _1[2] } == %w[13px 14px 15px] && sizes.all? { _1[3] == "600" }
end
expect("the map control is stacked, with corners 24 px round, and its separator lies across it, 10 px in from each side") do
  js(%{(() => {
    const group = #{host.call("map-zoom")};
    const rule = group.querySelector('[data-slot="liquid-glass-button-group-separator"]');
    return group.getAttribute("aria-orientation") === "vertical" && getComputedStyle(group).borderTopLeftRadius === "24px" &&
      rule.getAttribute("role") === "separator" && rule.offsetHeight === 1 && rule.offsetWidth === group.clientWidth - 8 - 20;
  })()})
end
expect("a separator in a row stands half an item tall, and the text is quieter than the items") do
  js(%{(() => {
    const rule = document.querySelector('#follow [data-slot="liquid-glass-button-group-separator"]');
    const words = document.querySelector('#branch [data-slot="liquid-glass-button-group-text"]');
    return rule.getAttribute("aria-orientation") === "vertical" && rule.offsetHeight === 20 && rule.offsetWidth === 1 &&
      getComputedStyle(words).fontWeight === "500" && getComputedStyle(words).opacity === "0.7";
  })()})
end
expect("Archive and Report show their words where the row has room, and Back and Snooze are icons at rest") do
  within.call(2) { width.call("message-file") > 180 } && width.call("message-back") == 40 && width.call("message-later") == 42
end

# Tab in from just before the toolbar.
js(%{void #{host.call("message-actions")}.scrollIntoView({ block: "center" })})
sleep 0.2
js(%{(() => { const before = document.createElement("button"); before.id = "probe-before"; before.textContent = "Before"; #{host.call("message-actions")}.before(before); before.focus(); return true; })()})
press "Tab"
expect("Tab lands on one item of the toolbar, Back, its only tab stop") do
  within.call(1) { on.call("message-back-item") } &&
    js(%{#{host.call("message-actions")}.querySelectorAll('[tabindex="0"]').length === 1})
end
expect("under the keyboard's focus Back shows its word, and its body grows") do
  within.call(2) { revealed.call("message-back-item") && width.call("message-back") > 80 }
end
note("Back's body, open", width.call("message-back"))
press "ArrowRight"
expect("ArrowRight moves to Archive, and Back closes again") do
  within.call(1) { on.call("message-archive") } && within.call(2) { !revealed.call("message-back-item") && width.call("message-back") == 40 }
end
press "End"
expect("End reaches the last item, the three dots") { within.call(1) { js(%{document.activeElement === #{dots}}) } }
press "Home"
expect("Home reaches the first, Back") { within.call(1) { on.call("message-back-item") } }
press "ArrowLeft"
expect("the arrows wrap: ArrowLeft from Back reaches the dots") { within.call(1) { js(%{document.activeElement === #{dots}}) } }
press "ArrowLeft"
expect("ArrowLeft again reaches Snooze, which shows its word, its clear body growing") do
  within.call(1) { on.call("message-snooze") } && within.call(2) { revealed.call("message-snooze") && width.call("message-later") > 80 }
end
press "Tab"
expect("Tab leaves the toolbar") do
  within.call(1) { !js(%{#{host.call("message-actions")}.contains(document.activeElement)}) } && !revealed.call("message-snooze")
end
js(%{void document.getElementById("probe-before")?.remove()})

away.call
hover "#message-back-item"
expect("a hover shows Back's word too, beside its icon, and its body grows") do
  within.call(2) { revealed.call("message-back-item") && width.call("message-back") > 80 } &&
    js(%{document.querySelector('#message-back [data-slot="liquid-glass-button-group-word"]').hasAttribute("data-measured")})
end
away.call
expect("the pointer gone, Back is an icon again") { within.call(2) { width.call("message-back") == 40 } }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
away.call
hover "#message-report"
expect("with motion on, a hover on Report swells the whole body it shares with Archive") do
  within.call(3) { scale.call("message-file") > 1.03 }
end
note("the shared body's scale", scale.call("message-file"))
expect("and only that body: Back's keeps still") { scale.call("message-back") == 1.0 }
away.call
expect("the pointer gone, the body settles back") { within.call(4) { scale.call("message-file") == 1.0 } }

click "#message-more [aria-haspopup]"
expect("the three dots open the menu out of their group") do
  within.call(2) { js(%{(() => { const pane = #{menu}; return pane.hasAttribute("data-open") && !pane.hidden; })()}) }
end
expect("the menu's surface draws, and the dots' body is growing into it") do
  within.call(4) { drawn.call(menu) > 2000 } && within.call(3) { js(%{#{host.call("message-more")}.hasAttribute("data-liquid-glass-morphing")}) }
end
expect("the menu lies below the group, its end at the dots' end") do
  js(%{(() => { const pane = #{menu}.getBoundingClientRect(); const button = #{dots}.getBoundingClientRect();
        return pane.top >= button.bottom && Math.abs(pane.right - button.right) < 1; })()})
end
press "Escape"
expect("Escape closes the menu") { within.call(3) { js(%{#{menu}.hidden}) } }
expect("and gives focus back to the three dots") { within.call(1) { js(%{document.activeElement === #{dots}}) } }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

# Counts the clicks that reach the zoom buttons themselves.
js(<<~JS)
  (() => {
    window.zoomClicks = { in: 0, out: 0 };
    document.getElementById("map-zoom-in").addEventListener("click", () => window.zoomClicks.in++);
    document.getElementById("map-zoom-out").addEventListener("click", () => window.zoomClicks.out++);
    return true;
  })()
JS
js(%{void #{host.call("map-zoom")}.scrollIntoView({ block: "center" })})
sleep 0.2
expect("Zoom in is disabled: aria-disabled, not the native attribute, and faded") do
  attr("#map-zoom-in", "aria-disabled") == "true" && !js(%{#{host.call("map-zoom-in")}.disabled}) &&
    js(%{getComputedStyle(#{host.call("map-zoom-in")}).opacity}) == "0.4"
end
focus "#map-zoom-out"
press "ArrowUp"
expect("the arrows still reach the disabled Zoom in") { within.call(1) { on.call("map-zoom-in") } }
press "Enter"
press " "
js(%{void #{host.call("map-zoom-in")}.click()})
wait 0.2
expect("and Enter, Space or a click on it do nothing, and focus stays on it") do
  js("window.zoomClicks.in").zero? && on.call("map-zoom-in")
end
press "ArrowDown"
press "Enter"
expect("while Zoom out still acts") { within.call(1) { on.call("map-zoom-out") && js("window.zoomClicks.out") == 1 } }
