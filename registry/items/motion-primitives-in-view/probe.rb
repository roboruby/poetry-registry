# frozen_string_literal: true

# The original's variants and transition play as given: off screen the
# block waits at its hidden variant (faded, 100px down, blurred); scrolled
# in, it runs to its visible one over the transition's 0.3 s, eased in and
# out; scrolled away, it runs back. The steps turn the reduced-motion
# preference off, push the block below the fold (with room under it to
# clear the bottom 200px) and put it back on the page, so its controller
# connects again.
block = '[data-slot="motion-primitives-in-view"][data-effect="variants"]'
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
look = -> { js(%{(() => { const s = document.querySelector('#{block}').style; return [s.opacity, s.transform, s.filter]; })()}) }
# Records the block's inline look and the time, every frame for a while.
watch = lambda do
  js(<<~JS)
    (() => {
      const block = document.querySelector('#{block}');
      window.frames = [];
      const start = performance.now();
      const frame = () => {
        const now = performance.now() - start;
        window.frames.push([Math.round(now), block.style.opacity, block.style.transform]);
        if (now < 700) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
# Frames whose vertical offset lies strictly between two values.
between = ->(frames, low, high) { frames.select { (low + 1..high - 1).cover?(_1[2].to_s[/translateY\((-?\d+\.?\d*)px\)/, 1].to_f) } }

expect("the demo has a block with variants") { js(%{!!document.querySelector('#{block}')}) }
js(<<~JS)
  (() => {
    const block = document.querySelector('#{block}');
    const spacer = document.createElement("div");
    spacer.id = "probe-spacer";
    spacer.style.height = "2000px";
    block.before(spacer);
    const below = spacer.cloneNode();
    below.id = "probe-below";
    block.after(below);
    block.replaceWith(block.cloneNode(true));
    window.scrollTo(0, 0);
    return true;
  })()
JS
wait 0.5
hidden = look.call
note("off screen, its opacity, transform and filter", hidden)
expect("off screen it waits at its hidden variant") { hidden[0] == "0" && hidden[1].include?("translateY(100px)") && hidden[2].include?("blur(4px)") }

watch.call
js(%{(() => { document.querySelector('#{block}').scrollIntoView({ block: "center" }); return true; })()})
wait 0.8
frames = js("window.frames")
moving = between.(frames, 0, 100)
note("frames on the way in: ms, opacity, transform", moving.first(4))
expect("scrolled in, it runs up from 100px through the values between") { moving.size >= 3 }
# The time it moves, frame by frame: a stalled page (other work on the
# machine) holds the engine's clock too, so a long gap counts as one frame.
span = moving.map(&:first).each_cons(2).sum { |a, b| [ b - a, 34 ].min }
note("ms of frames it spends between", span)
expect("over about the transition's 0.3 s") { span.between?(150, 380) }
offsets = frames.filter_map { _1[2].to_s[/translateY\((-?\d+\.?\d*)px\)/, 1]&.to_f }
expect("eased in and out, never past its rest (no spring's overshoot)") { offsets.min.to_f > -0.5 }
shown = look.call
expect("and rests at its visible variant") { shown[0] == "1" && !shown[1].to_s.include?("translateY(100px)") && shown[2].include?("blur(0px)") }

watch.call
js("void window.scrollTo(0, 0)")
wait 0.8
expect("scrolled away, it runs back to its hidden variant") do
  between.(js("window.frames"), 0, 100).size >= 2 && look.call[1].include?("translateY(100px)")
end
js(%{(() => { document.getElementById("probe-spacer").remove(); document.getElementById("probe-below").remove(); return true; })()})
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "reduce" } ])
