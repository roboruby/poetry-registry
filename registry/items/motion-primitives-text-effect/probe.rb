# frozen_string_literal: true

# The original's variants play as given. The custom delay line waits its
# 0.5 s, then each character tips up from 90 degrees and rises 10px, a
# character at a time; the exit demo's Toggle sends every character 30px
# up into a blur, last first, then hides the text, and brings it back
# clearing from the blur. The steps turn the reduced-motion preference off
# and put the line back on the page, so its controller connects again.
line = '[data-slot="motion-primitives-text-effect"][data-variants]:not(#text-effect-demo)'
exit_demo = "#text-effect-demo"
pieces = '[data-slot="motion-primitives-text-effect-segment"]'
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "no-preference" } ])
# Records, every frame for a while, the time and the first and last
# pieces' transforms (inline, where the engine writes them) and filters;
# with press:, it presses that button in the same task, as it starts.
watch = lambda do |root, seconds, press: nil|
  js(<<~JS)
    (() => {
      const all = [...document.querySelector('#{root}').querySelectorAll('#{pieces}')];
      const ends = [all[0], all[all.length - 1]];
      window.frames = [];
      const start = performance.now();
      const frame = () => {
        const now = performance.now() - start;
        window.frames.push([Math.round(now), ...ends.map((piece) => [piece.style.transform, getComputedStyle(piece).filter])]);
        if (now < #{seconds * 1000}) requestAnimationFrame(frame);
      };
      if (#{press.to_json}) document.querySelector(#{press.to_json}).click();
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
# The first frame's time at which a piece's look matches.
first_at = ->(frames, which, &test) { frames.find { test.(_1[which]) }&.first }

expect("the custom delay line takes the original's variants") { js(%{!!document.querySelector('#{line}')}) }
js(%{(() => { const line = document.querySelector('#{line}'); line.replaceWith(line.cloneNode(true)); return true; })()})
watch.(line, 1.6)
wait 1.8
frames = js("window.frames")
tipped = first_at.(frames, 1) { _1[0].to_s.include?("rotateX(90deg)") }
first_moves = first_at.(frames, 1) { (angle = _1[0].to_s[/rotateX\((\d+\.?\d*)deg\)/, 1]) && angle.to_f < 89 }
last_moves = first_at.(frames, 2) { (angle = _1[0].to_s[/rotateX\((\d+\.?\d*)deg\)/, 1]) && angle.to_f < 89 }
note("ms until the first character waits tipped back, moves, and the last moves", [ tipped, first_moves, last_moves ])
expect("the first character waits tipped back 90 degrees and 10px down") do
  frames.any? { _1[1][0].to_s.include?("translateY(10px)") && _1[1][0].to_s.include?("rotateX(90deg)") }
end
expect("it starts to tip up after the 0.5 s delay") { first_moves.to_i.between?(400, 800) }
expect("and the last character, 17 steps of 0.05 s later") { last_moves && (last_moves - first_moves).between?(650, 1100) }

toggle = "button[commandfor='text-effect-demo']"
watch.(exit_demo, 2, press: toggle)
wait 2.2
frames = js("window.frames")
first_leaves = first_at.(frames, 1) { _1[0].to_s.include?("translateY(-") }
last_leaves = first_at.(frames, 2) { _1[0].to_s.include?("translateY(-") }
note("ms until the first and the last character leave", [ first_leaves, last_leaves ])
expect("Toggle sends the characters 30px up, the last first") { last_leaves && first_leaves && last_leaves < first_leaves }
expect("into a dark blur") { frames.last[1][1].to_s.include?("blur(10px)") && frames.last[1][1].to_s.include?("brightness(0)") }
expect("and the text hides once they have gone") { js(%{document.querySelector('#{exit_demo}').hidden}) }

watch.(exit_demo, 1.6, press: toggle)
wait 1.8
frames = js("window.frames")
expect("Toggle again shows it, the characters clearing from the blur") do
  !js(%{document.querySelector('#{exit_demo}').hidden}) && frames.any? { _1[1][1].to_s.include?("blur(") && !_1[1][1].to_s.include?("blur(0px)") } &&
    frames.last[2][1].to_s.include?("blur(0px)")
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                      { name: "prefers-reduced-motion", value: "reduce" } ])
