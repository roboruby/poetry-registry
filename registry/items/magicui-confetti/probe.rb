# frozen_string_literal: true

# The original's two origins, with motion on: the box bursts from its
# middle, and the button bursts from its own middle wherever it is pressed.
# The first frame that paints is read off the canvas; the pieces fan out
# evenly to both sides, so its middle is where the burst began.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%(document.documentElement.dataset.motion = "full"))
effect = '[data-slot="confetti"]'
origins = js(%{[...document.querySelectorAll('#{effect}')].map((e) => [e.getAttribute("data-poetry--motion--confetti-trigger-value"), e.getAttribute("data-poetry--motion--confetti-origin-value")])})
note("each burst's trigger and origin", origins)
expect("the box bursts from its middle") { origins.to_h["load"] == "0.5 0.5" }

js(%{document.querySelector('#{effect}[data-poetry--motion--confetti-trigger-value="click"]').scrollIntoView({ block: "center" }) || true})
left, top, width, height = js(%{(() => { const r = [...document.querySelectorAll("#demo button")].at(-1).getBoundingClientRect(); return [r.left, r.top, r.width, r.height]; })()})
js(%{(() => {
  const canvas = document.querySelector('#{effect}[data-poetry--motion--confetti-trigger-value="click"] canvas');
  window.burst = null;
  const until = performance.now() + 3000;
  const read = () => {
    if (canvas.width && canvas.height) {
      const { data } = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height);
      let sum = 0, painted = 0;
      for (let i = 3; i < data.length; i += 4) if (data[i] > 100) { sum += ((i - 3) / 4) % canvas.width; painted++; }
      if (painted) { window.burst = canvas.getBoundingClientRect().left + (sum / painted) * (canvas.getBoundingClientRect().width / canvas.width); return; }
    }
    if (performance.now() < until) requestAnimationFrame(read);
  };
  requestAnimationFrame(read);
  return true;
})()})
@page.mouse.move(x: left + 5, y: top + (height / 2))
@page.mouse.click(x: left + 5, y: top + (height / 2))
wait 1.5
burst = js("window.burst")
note("pressed at, the button's middle, the burst's", [ left + 5, left + (width / 2), burst ].map { _1&.round(1) })
expect("a press near the button's left edge bursts from the button's middle") { burst && (burst - left - (width / 2)).abs < width / 6 }
js(%(delete document.documentElement.dataset.motion))
