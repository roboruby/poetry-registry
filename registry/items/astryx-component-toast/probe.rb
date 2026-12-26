# frozen_string_literal: true

# A trigger stamps a toast into the toaster, where it wears the inverted
# card (the foreground as its fill), not Poetry's popover card. The close
# square and the end button each dismiss it, an error toast takes the red
# card, and a pointer resting on a toast holds its timer. Several toasts
# stack 8px apart against the corner, the newest at the bottom.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

stamped = '[data-slot="toaster"] [data-slot="toast"]'
newest = %(Array.from(document.querySelectorAll('#{stamped}')).at(-1))
# The colour a declaration paints, resolved the way the card's own is.
paint = lambda do |value|
  js(%((() => { const s = document.createElement("span"); s.style.backgroundColor = #{value.to_json};
    document.querySelector('[data-slot="toaster"]').append(s); const c = getComputedStyle(s).backgroundColor; s.remove(); return c; })()))
end
fill = -> { js(%((() => { const t = #{newest}; return t ? getComputedStyle(t).backgroundColor : null; })())) }
show = ->(words) { js(%(Array.from(document.querySelectorAll('[data-slot="toast-trigger"]')).find((b) => b.textContent.trim() === #{words.to_json}).click())) }

expect("the toaster is named and sits in the bottom right corner") do
  js(%((() => { const t = document.querySelector('[data-slot="toaster"]'); return t.getAttribute("role") === "region" && t.dataset.position === "bottom-right"; })()))
end

show.("Show toast")
expect("Show toast stamps a toast into the toaster") { soon.call { count(stamped) == 1 } }
expect("it wears the inverted card: the foreground as its fill, not Poetry's popover card") do
  soon.call { fill.call == paint.("var(--foreground)") } && fill.call != paint.("var(--popover)")
end
expect("its message is in the page's background colour, at the body's regular weight") do
  js(%((() => { const t = #{newest}.querySelector('[data-slot="toast-title"]'); const s = getComputedStyle(t); return [s.fontWeight, s.fontSize, s.lineHeight].join("|"); })())) == "400|14px|20px" &&
    js(%(getComputedStyle(#{newest}).color)) == js(%((() => { const s = document.createElement("span"); s.style.color = "var(--background)"; document.body.append(s); const c = getComputedStyle(s).color; s.remove(); return c; })()))
end
geometry = js(%((() => { const t = #{newest}; const b = t.getBoundingClientRect(); const close = t.querySelector('[data-slot="toast-close"]').getBoundingClientRect(); const s = getComputedStyle(t);
  return { width: b.width, height: b.height, right: innerWidth - b.right, bottom: innerHeight - b.bottom, radius: s.borderTopLeftRadius, close: [close.width, close.height, b.right - close.right, close.top - b.top] }; })()))
note "the card (width, height, gap to the window's right and bottom, corner, close square)", geometry
expect("the card is 400px wide (less at a phone's width), 52px tall, 16px from the corner") do
  geometry["width"].round == [ 400, js("innerWidth") - 32 ].min && geometry["height"].round == 52 &&
    geometry["right"].round == 16 && geometry["bottom"].round == 16
end
expect("the close square is 28px, centred on the first line, 12px from the card's end") { geometry["close"].map(&:round) == [ 28, 28, 12, 12 ] }

click %([data-slot="toaster"] [data-slot="toast"] [data-slot="toast-close"])
expect("the close square dismisses it") { soon.call { count(stamped).zero? } }

show.("Delete item")
expect("Delete item stamps a toast with its Undo button") { soon.call { count("#{stamped} [data-slot=\"toast-action\"]") == 1 } }
expect("the Undo button is the original's 28px secondary on the card") do
  js(%((() => { const b = #{newest}.querySelector('[data-slot="toast-action"]').getBoundingClientRect(); return b.height; })())).round == 28
end
click %([data-slot="toaster"] [data-slot="toast-action"])
expect("Undo dismisses it") { soon.call { count(stamped).zero? } }

show.("Show error")
expect("Show error stamps the red card: the destructive token, deepened in the light scheme") do
  soon.call { fill.call == paint.(js(%(document.documentElement.classList.contains("dark"))) ? "var(--destructive)" : "oklch(from var(--destructive) calc(l * 0.8) c h)") } &&
    fill.call != paint.("var(--foreground)")
end
expect("an error toast stays until it is dismissed") { stays.call { count(stamped) == 1 } }

show.("Show toast")
show.("Save settings")
expect("three toasts stack in the toaster") { soon.call { count(stamped) == 3 } }
boxes = js(%(Array.from(document.querySelectorAll('#{stamped}')).map((t) => { const b = t.getBoundingClientRect(); return [b.right, b.top, b.bottom, b.width]; })))
note "the stamped toasts (right, top, bottom, width)", boxes
expect("they share one right edge, 8px apart, the newest at the bottom") do
  boxes.map { _1[0].round }.uniq.size == 1 && boxes.each_cons(2).all? { |a, b| (b[1] - a[2] - 8).abs < 1 } &&
    js(%(#{newest}.querySelector('[data-slot="toast-title"]').textContent.trim())) == "Settings saved"
end
js(%(document.querySelectorAll('#{stamped} [data-slot="toast-close"]').forEach((b) => b.click())))
expect("each close dismisses its own toast") { soon.call { count(stamped).zero? } }

# A short timer, so a held one shows: the pointer rests on the toast from
# its arrival, and it outlasts its 1.2s while the pointer stays.
js(%(document.getElementById("astryx-component-toast-saved").content.querySelector('[data-slot="toast"]').setAttribute("data-poetry--core--toast-duration-value", "1200")))
show.("Show toast")
expect("the short toast arrives") { soon.call { count(stamped) == 1 } }
expect("its timer is the 1.2s the template now carries") { attr(stamped, "data-poetry--core--toast-duration-value") == "1200" }
hover %([data-slot="toaster"] [data-slot="toast"] [data-slot="toast-title"])
expect("a pointer resting on the toast holds its timer past its 1.2s") { stays.call { count(stamped) == 1 } && (sleep(0.6) || true) && count(stamped) == 1 }
hover %([data-slot="toast-trigger"])
expect("and it leaves once the pointer does") { soon.call { count(stamped).zero? } }

# With motion on, a dismissed toast fades, drifts toward the bottom edge and
# folds its row shut before Poetry removes it.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
show.("Show error")
expect("with motion on, the error toast comes to rest") { soon.call { js(%((() => { const t = #{newest}; return !!t && getComputedStyle(t).opacity === "1" && Math.round(t.getBoundingClientRect().height) === 52; })())) } }
js(<<~JS)
  void (() => {
    const t = #{newest}; const samples = window.astryxToastSamples = []; const t0 = performance.now();
    t.querySelector('[data-slot="toast-close"]').click();
    const tick = () => { const s = getComputedStyle(t); samples.push([t.isConnected, t.getBoundingClientRect().height, parseFloat(s.opacity), s.translate]);
      if (performance.now() - t0 < 400) requestAnimationFrame(tick); };
    requestAnimationFrame(tick);
  })()
JS
wait 0.6
samples = js("window.astryxToastSamples")
note "the exit (connected, height, opacity, translate), every third frame", samples.each_slice(3).map(&:first)
expect("it leaves mid-way faded, drifted down and folding") do
  samples.any? { |on, height, opacity, translate| on && height.between?(1, 51) && opacity.between?(0.01, 0.99) && translate.split.last.to_f.positive? }
end
expect("and is removed once the exit ends") { samples.last[0] == false && count(stamped).zero? }

# A trigger keeps the button look: the secondary fill, the 28px small height
# and 8px corners, which the button restyle gives it.
trigger_look = js(<<~JS)
  (() => {
    const button = Array.from(document.querySelectorAll('[data-slot="toast-trigger"]')).find((b) => b.textContent.trim() === "Show toast");
    const style = getComputedStyle(button);
    const probe = document.createElement("div");
    probe.style.backgroundColor = "var(--secondary)";
    document.body.append(probe);
    const secondary = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return { fill: style.backgroundColor, secondary, height: style.height, radius: style.borderTopLeftRadius };
  })()
JS
expect("a toast trigger keeps the button look: secondary fill, 28px tall, 8px corners") do
  trigger_look["fill"] == trigger_look["secondary"] && trigger_look["height"] == "28px" && trigger_look["radius"] == "8px"
end
