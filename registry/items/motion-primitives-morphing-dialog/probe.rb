# frozen_string_literal: true

# The card opens into the dialog, and the corner X over the photo is the
# light foreground in both schemes, as the original demo's text-zinc-50.
close = 'button[data-slot="motion-primitives-morphing-dialog-close"]'
# The X's colour as red, green and blue, whatever notation the page computes.
shade = lambda do
  js(%{(() => {
    const canvas = document.createElement("canvas");
    canvas.width = canvas.height = 1;
    const context = canvas.getContext("2d");
    context.fillStyle = getComputedStyle(document.querySelector('#{close}')).color;
    context.fillRect(0, 0, 1, 1);
    return Array.from(context.getImageData(0, 0, 1, 1).data).slice(0, 3);
  })()})
end

click 'button[data-slot="motion-primitives-morphing-dialog-trigger"]'
wait 0.5
expect("the card opens into the dialog") { visible?(close) }
expect("its X is light over the photo in the light scheme") { shade.call.all? { _1 >= 230 } }
shot "open-light"
js(%(document.documentElement.classList.add("dark")))
expect("and in the dark scheme") { shade.call.all? { _1 >= 230 } }
js(%(document.documentElement.classList.remove("dark")))
press "Escape"
wait 0.5
expect("Escape closes it") { !visible?(close) }

# With motion on, closing runs the morph back while the description leaves
# on the original demo's exit (down 100px, to 80%, out) and the backdrop
# fades out over the page; the dialog closes once the fade has run, and
# focus is back on the card.
trigger = 'button[data-slot="motion-primitives-morphing-dialog-trigger"]'
js(%(document.documentElement.dataset.motion = "full"))
click trigger
wait 0.8
expect("with motion on the card opens into the dialog again") { visible?(close) }
js(<<~JS)
  (() => {
    const dialog = document.querySelector('[data-slot="motion-primitives-morphing-dialog-content"]');
    window.closing = { backdrop: [], exits: [] };
    const watch = () => {
      if (dialog.open) window.closing.backdrop.push([Math.round(performance.now()), parseFloat(getComputedStyle(dialog, "::backdrop").opacity)]);
      for (const animation of document.getAnimations()) {
        const pseudo = animation.effect?.pseudoElement || "";
        const frames = JSON.stringify(animation.effect?.getKeyframes?.() || []);
        if (pseudo.startsWith("::view-transition-old") && frames.includes("translateY(100px) scale(0.8)") && !window.closing.exits.includes(pseudo)) {
          window.closing.exits.push(pseudo);
        }
      }
      if (performance.now() < window.closingUntil) requestAnimationFrame(watch);
    };
    window.closingUntil = performance.now() + 900;
    requestAnimationFrame(watch);
    return true;
  })()
JS
press "Escape"
wait 1
closing = js("window.closing")
fading = closing["backdrop"].map(&:last).select { _1 > 0.05 && _1 < 0.95 }
note("the backdrop's opacity by the millisecond while the dialog closes", closing["backdrop"].map { |at, opacity| [ at, opacity.round(2) ] })
expect("the backdrop fades out while the dialog closes") { fading.size >= 2 }
expect("the description leaves on its own exit") { closing["exits"].size == 1 }
expect("then the dialog is closed") { !js(%(document.querySelector('[data-slot="motion-primitives-morphing-dialog-content"]').open)) }
expect("its panel rests unhidden for the next open") { !js(%(document.querySelector('[data-slot="motion-primitives-morphing-dialog-panel"]').hidden)) }
expect("and focus is back on the card") { active.start_with?("button motion-primitives-morphing-dialog-trigger") }
js(%(delete document.documentElement.dataset.motion))

# The morph runs on the demo's spring (1140 and 64), which the browser is
# given as a linear() easing, not on a timed ease.
js(%(document.documentElement.dataset.motion = "full"))
js(<<~JS)
  (() => {
    window.morphs = {};
    const until = performance.now() + 700;
    const watch = () => {
      for (const animation of document.getAnimations()) {
        const pseudo = animation.effect?.pseudoElement || "";
        if (pseudo.startsWith("::view-transition-group")) {
          const { easing, duration } = animation.effect.getTiming();
          const frames = animation.effect.getKeyframes().map((frame) => frame.easing);
          window.morphs[pseudo] = [easing.slice(0, 12), Math.round(duration), frames[0]?.slice(0, 12)];
        }
      }
      if (performance.now() < until) requestAnimationFrame(watch);
    };
    requestAnimationFrame(watch);
    return true;
  })()
JS
click trigger
wait 0.8
morphs = js("window.morphs")
note("the morph's easing and length, piece by piece", morphs)
expect("the card's morph runs on a spring") { morphs.values.any? { |easing, _, frame| [ easing, frame ].any? { _1.to_s.start_with?("linear(") } } }
press "Escape"
wait 1
js(%(delete document.documentElement.dataset.motion))
