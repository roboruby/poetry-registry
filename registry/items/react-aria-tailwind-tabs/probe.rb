# frozen_string_literal: true

# The selected pill is the tab list's own ::after, anchored to the active
# trigger: it slides and resizes from tab to tab over 150 ms. The panels
# share one cell and cross-fade over the same 150 ms, and the restyle's
# controller eases the tabs from the old panel's height to the new one's.
# Under reduced motion all of it lands at once, as it does there for the
# original's pill and height. Motion is switched on for the first steps:
# the run reduces it otherwise.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "no-preference" } ])

list = '[aria-label="History of Ancient Rome"]'
tabs = %(document.querySelector('#{list}').closest('[data-slot="tabs"]'))
pill = ->(property, at = list) { js(%(getComputedStyle(document.querySelector('#{at}'), "::after").#{property})) }
place = ->(property, at = list) { pill.(property, at).to_f }
tab = ->(value, property, at = list) { js(%(document.querySelector('#{at} [data-value="#{value}"]').#{property})).to_f }
token = ->(name) { js(%((() => { const d = document.createElement("div"); d.style.color = "var(--#{name})"; document.body.append(d); const c = getComputedStyle(d).color; d.remove(); return c })())) }
on = lambda do |value, at = list|
  (place.("left", at) - tab.(value, "offsetLeft", at)).abs < 1 && (place.("top", at) - tab.(value, "offsetTop", at)).abs < 1 &&
    (place.("width", at) - tab.(value, "offsetWidth", at)).abs < 1 && (place.("height", at) - tab.(value, "offsetHeight", at)).abs < 1
end
# A press with no rest after it: the click step rests longer than a slide.
press_now = lambda do |value|
  x, y = js(%((() => { const b = document.querySelector('#{list} [data-value="#{value}"]').getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()))
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.click(x: x, y: y, wait: 0)
end
# Every frame the browser draws from here until they are read: the pill's
# place and whether an animation carries it, the tabs' height and lower
# edge, and each panel on the page with its opacity and its edges. A change
# is read from its frames, never from one moment picked off a clock, so a
# busy machine draws fewer of them and the answer stays the same.
record = lambda do
  js(%((() => {
    const list = document.querySelector('#{list}'); const tabs = #{tabs}; const frames = window.tabsFrames = [];
    const draw = () => {
      if (window.tabsFrames !== frames) return;
      const after = getComputedStyle(list, "::after"); const box = tabs.getBoundingClientRect();
      frames.push({
        left: parseFloat(after.left), width: parseFloat(after.width),
        sliding: list.getAnimations({ subtree: true }).filter((a) => a.effect && a.effect.pseudoElement === "::after").length,
        height: box.height, bottom: box.bottom,
        panels: Array.from(tabs.querySelectorAll('[data-slot="tabs-content"]')).filter((panel) => getComputedStyle(panel).display !== "none").map((panel) => {
          const edges = panel.getBoundingClientRect();
          return { value: panel.dataset.value, opacity: Number(getComputedStyle(panel).opacity), top: edges.top, bottom: edges.bottom };
        })
      });
      requestAnimationFrame(draw);
    };
    requestAnimationFrame(draw);
    return true;
  })()))
end
frames = -> { js(%((() => { const frames = window.tabsFrames; window.tabsFrames = null; return frames; })())) }
# Whether some frame caught a value strictly between where it began and ended.
between = ->(values) { values.any? { |value| value > values.minmax.first + 1 && value < values.minmax.last - 1 } }
# Whether one panel is on the page and it is the one the selected tab names.
named = lambda do
  js(%((() => {
    const selected = document.querySelector('#{list} [aria-selected="true"]');
    const shown = Array.from(#{tabs}.querySelectorAll('[role="tabpanel"]')).filter((panel) => getComputedStyle(panel).display !== "none");
    return shown.length === 1 && !shown[0].hidden && shown[0].id === selected.getAttribute("aria-controls") && shown[0].getAttribute("aria-labelledby") === selected.id;
  })()))
end

expect("no tab holds an indicator element") { count('[data-slot="tabs-trigger"] > span[aria-hidden="true"]').zero? }
expect("the pill sits on Founding of Rome, at its size") { on.("founding") }
expect("the pill is the foreground colour, the trigger itself stays clear") do
  pill.("backgroundColor") == token.("foreground") && js(%(getComputedStyle(document.querySelector('#{list} [data-value="founding"]')).backgroundColor)) == "rgba(0, 0, 0, 0)"
end
expect("the selected label is the background colour over it") { js(%(getComputedStyle(document.querySelector('#{list} [data-value="founding"]')).color)) == token.("background") }
expect("the tabs clip on the block axis and leave a focus ring its 4px over the tabs and under the panel") do
  js(%((() => {
    const tabs = #{tabs}; const box = tabs.getBoundingClientRect();
    const tab = tabs.querySelector('[data-slot="tabs-trigger"]').getBoundingClientRect();
    const panel = tabs.querySelector('[data-slot="tabs-content"]:not([data-hidden])').getBoundingClientRect();
    return getComputedStyle(tabs).overflowY === "clip" && getComputedStyle(tabs).overflowX === "visible" && tab.top - box.top > 3.5 && box.bottom - panel.bottom > 3.5;
  })()))
end

# The pill slides to Republic: both panels are one line, so nothing else moves.
record.()
press_now.("republic")
wait 0.5
seen = frames.()
note "the pill's left edge on each frame, from Founding of Rome's #{tab.("founding", "offsetLeft")} to Republic's #{tab.("republic", "offsetLeft")}", seen.map { _1["left"].round }.uniq
expect("the pill is caught on its way from Founding of Rome to Republic") { between.(seen.map { _1["left"] }) }
expect("and resizing between their widths") { between.(seen.map { _1["width"] }) }
expect("the browser's own transition carries it") { seen.any? { _1["sliding"].positive? } }
expect("the pill comes to rest on Republic, at its size") { on.("republic") }
expect("Republic's label is the background colour, Founding of Rome's the foreground") do
  js(%(getComputedStyle(document.querySelector('#{list} [data-value="republic"]')).color)) == token.("background") &&
    js(%(getComputedStyle(document.querySelector('#{list} [data-value="founding"]')).color)) == token.("foreground")
end
expect("only the Republic panel shows, and it is the one its tab names") { visible?(text: "Alea jacta est.") && !visible?(text: "Arma virumque cano, Troiae qui primus ab oris.") && named.() }

# The cross-fade, and the height: Monarchy's panel is a line taller.
record.()
press_now.("monarchy")
wait 0.5
seen = frames.()
heights = seen.map { _1["height"] }
note "the tabs' height on each frame from Republic to Monarchy", heights.map { _1.round(1) }.uniq
expect("the Republic panel fades out over the Monarchy panel while that one fades in") do
  seen.any? do |frame|
    old, new = %w[republic monarchy].map { |value| frame["panels"].find { _1["value"] == value } }
    frame["panels"].size == 2 && old && new && old["opacity"].between?(0.02, 0.98) && new["opacity"].between?(0.02, 0.98) && (old["top"] - new["top"]).abs < 1
  end
end
expect("the tabs grow to Monarchy's height over the fade, not at once") do
  heights.last > heights.first + 10 && between.(heights) && heights.each_cons(2).all? { |was, now| now >= was - 0.5 }
end
expect("only the Monarchy panel is left, at full strength, and its tab names it") do
  seen.last["panels"].map { [ _1["value"], _1["opacity"] ] } == [ [ "monarchy", 1 ] ] && named.()
end

# Keyboard: an arrow moves the selection, the pill follows it and the panel
# its tab names shows. Republic is a line shorter: the tabs ease back, and
# the taller panel left behind is cut at their edge while it fades.
focus "#{list} [aria-selected=\"true\"]"
record.()
press "ArrowRight"
wait 0.4
seen = frames.()
heights = seen.map { _1["height"] }
expect("ArrowRight selects Republic, the pill rests on it and its panel shows") do
  attr("#{list} [aria-selected=\"true\"]", "data-value") == "republic" && on.("republic") && visible?(text: "Alea jacta est.") && named.()
end
expect("the tabs ease back to Republic's height") { heights.last < heights.first - 10 && between.(heights) && heights.each_cons(2).all? { |was, now| now <= was + 0.5 } }
expect("the Monarchy panel hangs past the tabs' edge while it fades, held out of the flow") do
  seen.any? { |frame| frame["panels"].size == 2 && frame["panels"].find { _1["value"] == "monarchy" }.then { _1 && _1["bottom"] > frame["bottom"] + 1 } }
end
press "ArrowLeft"
wait 0.4
expect("ArrowLeft selects Monarchy, the pill rests on it and its panel shows") do
  attr("#{list} [aria-selected=\"true\"]", "data-value") == "monarchy" && on.("monarchy") && visible?(text: "Seven kings ruled the city before the republic.") && named.()
end

# A switch a script makes while the panel itself holds focus (Poetry's
# set_value tool, a host's own button): Poetry writes hidden before
# data-hidden and the browser resolves the focused panel's style in
# between, so the panel left is told by either mark and still fades.
focus '[data-slot="tabs-content"]:not([data-hidden])'
record.()
js(%(document.querySelector('#{list} [data-value="republic"]').click()))
wait 0.4
seen = frames.()
expect("a panel that holds focus when a script switches the tab still fades out over the new one") do
  seen.any? { |frame| frame["panels"].size == 2 && frame["panels"].find { _1["value"] == "monarchy" }.then { _1 && _1["opacity"].between?(0.02, 0.98) } } && named.()
end

# Where the browser does not transition an anchored pill, the controller
# animates it: with the pill's own transition taken away, it still slides.
js(%((() => { const style = document.createElement("style"); style.id = "no-pill-transition"; style.textContent = '.react-aria-tailwind-tabs [data-slot="tabs-list"]::after { transition: none !important }'; document.head.append(style); return true })()))
record.()
press_now.("founding")
wait 0.5
seen = frames.()
expect("the controller slides the pill when the browser does not") { seen.any? { _1["sliding"].positive? } && between.(seen.map { _1["left"] }) }
expect("and it rests on Founding of Rome") { on.("founding") }
js(%(document.getElementById("no-pill-transition").remove()))

# Under reduced motion everything lands at once: the pill, the panels and
# the height.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "reduce" } ])
record.()
press_now.("monarchy")
wait 0.3
seen = frames.()
expect("under reduced motion the pill is on Monarchy at once") { on.("monarchy") && seen.all? { _1["sliding"].zero? } && seen.map { _1["left"].round }.uniq.size == 2 }
expect("the panels swap at once: never two on the page, never one part faded") { seen.all? { |frame| frame["panels"].size == 1 && frame["panels"][0]["opacity"] == 1 } }
expect("and the tabs take Monarchy's height at once") { seen.map { _1["height"].round(1) }.uniq.size == 2 && named.() }

# The vertical tabs: the pill moves down the list and takes each tab's width.
vlist = '[aria-label="Contacts"]'
expect("the vertical pill starts on Jane") { on.("jane", vlist) }
expect("the vertical list holds its widest tab with the ring's room: nothing to scroll") { js(%((() => { const list = document.querySelector('#{vlist}'); return list.scrollWidth <= list.clientWidth; })())) }
vtabs = %(document.querySelector('#{vlist}').closest('[data-slot="tabs"]'))
beside_jane = js("#{vtabs}.getBoundingClientRect().height").to_f
click text: "Marcus"
wait 0.3
expect("Marcus's panel is taller than the list: the tabs grow to hold it whole") do
  js("#{vtabs}.getBoundingClientRect().height").to_f > beside_jane + 10 &&
    js(%((() => { const tabs = #{vtabs}; const panel = tabs.querySelector('[data-slot="tabs-content"]:not([data-hidden])'); return panel.dataset.value === "marcus" && tabs.getBoundingClientRect().bottom >= panel.getBoundingClientRect().bottom; })()))
end
click text: "Ines"
wait 0.3
expect("the vertical pill rests on Ines, at its size") { on.("ines", vlist) }

# A disabled selected tab: a light grey pill under a background-coloured label.
locked = '[aria-label="Plan (locked)"]'
expect("the locked plan's pill sits on Archived") { on.("archived", locked) }
expect("and is a pale grey, neither the foreground nor clear") do
  colour = pill.("backgroundColor", locked)
  note "the disabled selected pill", colour
  colour != token.("foreground") && colour != "rgba(0, 0, 0, 0)"
end
expect("Archived's label is the background colour") { js(%(getComputedStyle(document.querySelector('#{locked} [data-value="archived"]')).color)) == token.("background") }
