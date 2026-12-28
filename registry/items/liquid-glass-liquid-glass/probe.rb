# frozen_string_literal: true

# The clear pill draws its glass: the host is marked ready and light-toned,
# its canvas holds the glass's pixels, and the CSS look gives way (the
# host's background turns transparent). The disabled pill keeps its CSS
# look and a blank canvas. The dark scheme turns the glass dark-toned and
# draws it dark; the light scheme brings it back. A tint value of 1 covers
# the glass and 0 clears it; disabled takes the glass away and gives the
# CSS look back, and enabled draws it again, also on the pill rendered
# disabled (whose glass layer was never mounted); a morph that puts the
# server's attributes back has the glass mounted again. With motion on, a
# hover swells the glass (the host's scale rises), leaving lets it settle,
# and the pulse action swells it once. The controls' renderer loads too:
# glass_canvas.js draws a small checkbox-like cap into a canvas the probe
# adds, and its pixels are read. The counter is written on the server
# (52.1), its digits become drums, and a button's --set command rolls it
# (2,480), its read-out copy following.
clear = "#glass-clear"
css = "#glass-css"
host = ->(id) { %{document.querySelector("#{id}")} }
canvas = ->(id) { %{#{host.call(id)}.querySelector('[data-slot="liquid-glass-liquid-glass-canvas"]')} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# The canvas's size and how many of its pixels are not transparent.
pixels = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{canvas.call(id)};
      const { width, height } = canvas;
      const data = canvas.getContext("2d").getImageData(0, 0, width, height).data;
      let shown = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) shown++;
      return { width, height, shown };
    })()
  JS
end
ready = ->(id) { js(%{#{host.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
background = ->(id) { js(%{getComputedStyle(#{host.call(id)}).backgroundColor}) }
transparent = ->(colour) { colour.match?(/\Argba\(0, 0, 0, 0\)\z|\Atransparent\z/) }

expect("the clear pill's glass draws: the host is marked ready (data-liquid-glass-ready)") do
  within.call(8) { ready.call(clear) }
end
expect("its canvas is the host's first child, sized past the pill and holding the glass's pixels") do
  drawn = pixels.call(clear)
  note("clear canvas", drawn)
  js(%(#{host.call(clear)}.firstElementChild === #{canvas.call(clear)})) &&
    drawn["width"] > js(%(#{host.call(clear)}.offsetWidth)) && drawn["shown"] > 1000
end
expect("once ready, the host's CSS look gives way: its background is transparent") do
  note("clear background", background.call(clear))
  transparent.call(background.call(clear)) && js(%{getComputedStyle(#{host.call(clear)}).backdropFilter}) == "none"
end
expect("on the light stage the clear glass is light-toned, its text in the foreground colour") do
  attr(clear, "data-liquid-glass-tone") == "light" &&
    js(%{getComputedStyle(#{host.call(clear)}).color === getComputedStyle(document.body).color})
end
expect("the disabled pill keeps its CSS look: never ready, a fill and a backdrop blur") do
  sleep 0.3
  note("disabled background", background.call(css))
  !ready.call(css) && !transparent.call(background.call(css)) &&
    js(%{getComputedStyle(#{host.call(css)}).backdropFilter}) != "none"
end
expect("and its canvas stays blank") { pixels.call(css)["shown"].zero? }

# The glass's centre, as its canvas holds it: 0 (black) to 255 (white).
centre = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{canvas.call(id)};
      const [r, g, b] = canvas.getContext("2d").getImageData(Math.floor(canvas.width / 2), Math.floor(canvas.height / 2), 1, 1).data;
      return Math.round(0.2126 * r + 0.7152 * g + 0.0722 * b);
    })()
  JS
end
note("light centre", centre.call(clear))

js(%{void document.documentElement.classList.add("dark")})
expect("in the dark scheme the clear glass turns dark-toned and is drawn again, dark") do
  within.call(4) { attr(clear, "data-liquid-glass-tone") == "dark" } && within.call(4) { centre.call(clear) < 90 }
end
note("dark centre", centre.call(clear))
expect("its text is the dark scheme's foreground, light on the dark glass") do
  js(%{getComputedStyle(#{host.call(clear)}).color === getComputedStyle(document.body).color})
end
shot("dark-#{js("innerWidth")}")
js(%{void document.documentElement.classList.remove("dark")})
expect("back in the light scheme it is light-toned and drawn light again") do
  within.call(4) { attr(clear, "data-liquid-glass-tone") == "light" } && within.call(4) { centre.call(clear) > 180 }
end
shot("light-#{js("innerWidth")}")

value = ->(name) { "data-community--liquid-glass-liquid-glass-#{name}-value" }
set = ->(id, name, given) { js(%{void #{host.call(id)}.setAttribute("#{value.call(name)}", #{given.to_s.to_json})}) }
before = centre.call(clear)
set.call(clear, "tint", 1)
expect("a tint of 1 covers the glass in the page's colour: its centre turns brighter") do
  within.call(3) { centre.call(clear) > before + 8 }
end
set.call(clear, "tint", 0)
expect("and a tint of 0 clears it again") { within.call(3) { (centre.call(clear) - before).abs <= 3 } }

set.call(clear, "disabled", true)
expect("disabled: true takes the glass away: the CSS look comes back and the canvas is cleared") do
  within.call(3) { !ready.call(clear) && pixels.call(clear)["shown"].zero? } && !transparent.call(background.call(clear))
end
set.call(clear, "disabled", false)
expect("disabled: false draws it again") { within.call(4) { ready.call(clear) && pixels.call(clear)["shown"] > 1000 } }
set.call(css, "disabled", false)
expect("the pill rendered disabled draws its glass once enabled") do
  within.call(6) { ready.call(css) && pixels.call(css)["shown"] > 1000 && transparent.call(background.call(css)) }
end
set.call(css, "disabled", true)
expect("and disabled again it gives its CSS look back") { within.call(3) { !ready.call(css) && pixels.call(css)["shown"].zero? } }

# A morph puts the server's attributes back on the host and its canvas.
js(<<~JS)
  (() => {
    const host = #{host.call(clear)};
    const canvas = #{canvas.call(clear)};
    host.removeAttribute("data-liquid-glass-ready");
    host.removeAttribute("data-liquid-glass-tone");
    host.removeAttribute("style");
    for (const name of ["style", "width", "height"]) canvas.removeAttribute(name);
    host.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
    return true;
  })()
JS
expect("after a morph the glass is mounted again: ready, toned and drawn") do
  within.call(4) { ready.call(clear) && attr(clear, "data-liquid-glass-tone") == "light" && pixels.call(clear)["shown"] > 1000 }
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
scale = -> { js(%(#{host.call(clear)}.style.scale)).to_s }
swollen = -> { scale.call.split.first.to_f > 1.01 }
settled = -> { scale.call.empty? || scale.call.split.first.to_f < 1.005 }
hover clear
expect("with motion on, a hover swells the glass: the engine scales the host past 1") { within.call(3) { swollen.call } }
note("hovered scale", scale.call)
@page.mouse.move(x: 2, y: 2)
expect("leaving it lets the glass settle back") { within.call(4) { settled.call } }
# The pulse action, as a success would call it: a button inside the host that the probe adds.
js(<<~JS)
  (() => {
    const button = document.createElement("button");
    button.type = "button";
    button.hidden = true;
    button.id = "liquid-glass-probe-pulse";
    button.dataset.action = "community--liquid-glass-liquid-glass#pulse";
    #{host.call(clear)}.append(button);
    return true;
  })()
JS
sleep 0.1
js(%{void document.getElementById("liquid-glass-probe-pulse").click()})
expect("the pulse action makes the glass answer once: it swells, then lets go") do
  within.call(2) { swollen.call } && within.call(4) { settled.call }
end
js(%{void document.getElementById("liquid-glass-probe-pulse").remove()})
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

# The controls' renderer: a 40 px box under a glass cap, as the checkbox draws one.
js(<<~JS)
  (() => {
    window.liquidGlassProbe = { up: null, error: null };
    const base = "controllers/community/liquid_glass_liquid_glass";
    Promise.all([import(`${base}/glass_canvas`), import(`${base}/physics`), import(`${base}/draw`)]).then(([{ createGlassCanvas }, physics, draw]) => {
      const canvas = document.createElement("canvas");
      canvas.id = "liquid-glass-probe-canvas";
      canvas.setAttribute("aria-hidden", "true");
      canvas.style.cssText = "position:fixed;left:8px;top:8px;width:72px;height:104px;pointer-events:none;z-index:50";
      canvas.style.setProperty("--liquid-glass-surface", "var(--muted)");
      document.body.append(canvas);
      const unit = 0.4;
      const glass = createGlassCanvas(canvas, () => ({
        width: 180 * unit, height: 260 * unit, unit, cursorLight: false,
        draw(bg, _fg, tokens) {
          draw.roundRect(bg, 40 * unit, 40 * unit, 100 * unit, 100 * unit, 12);
          bg.fillStyle = tokens.accent;
          bg.fill();
          const lens = physics.pressedLens(0, { w: 120, h: 120 }, { w: 120, h: 120 }, 0, physics.sliderOptics);
          return { ...lens, x: 90, y: 90, stretchX: 1, stretchY: 1, shiftX: 0 };
        }
      }));
      window.liquidGlassProbe.glass = glass;
      glass.ready.then((up) => { window.liquidGlassProbe.up = up; });
    }).catch((error) => { window.liquidGlassProbe.error = String(error); });
    return true;
  })()
JS
expect("glass_canvas.js loads the controls' renderer and it comes up") do
  within.call(8) { !js("window.liquidGlassProbe.up").nil? || !js("window.liquidGlassProbe.error").nil? } &&
    js("window.liquidGlassProbe.up") == true
end
expect("and it draws the cap into the probe's canvas") do
  shown = -> { js(%{(() => { const c = document.getElementById("liquid-glass-probe-canvas"); const d = c.getContext("2d").getImageData(0, 0, c.width, c.height).data; let n = 0; for (let i = 3; i < d.length; i += 4) if (d[i] > 0) n++; return n; })()}) }
  drawn = within.call(5) { shown.call > 500 }
  note("probe canvas pixels", shown.call)
  note("renderer stats", js("window.liquidGlassProbe.glass.stats()"))
  drawn
end
js(%{(() => { window.liquidGlassProbe.glass.dispose(); document.getElementById("liquid-glass-probe-canvas").remove(); return true; })()})

# The popup's stylesheet, which its module puts on the page: a letter of the
# control's label comes back blurred and lit where motion is allowed and fades
# in where it is not. data-motion on <html> says so first, then the visitor's
# setting.
js(<<~JS)
  (() => {
    window.liquidGlassLetter = null;
    import("controllers/community/liquid_glass_liquid_glass/glass_popup").then(({ createGlassPopup, mountGlassPopupAnchor }) => {
      const control = document.createElement("button");
      control.type = "button";
      control.id = "liquid-glass-probe-control";
      control.setAttribute("aria-label", "Probe");
      document.body.append(control);
      mountGlassPopupAnchor(control, createGlassPopup());
      const label = document.createElement("span");
      label.id = "liquid-glass-probe-label";
      label.dataset.liquidGlassAnchor = "";
      label.dataset.liquidGlassLabel = "in";
      label.innerHTML = "<span data-liquid-glass-char>a</span>";
      document.body.append(label);
      window.liquidGlassLetter = "ready";
    }).catch((error) => { window.liquidGlassLetter = String(error); });
    return true;
  })()
JS
within.call(8) { js("window.liquidGlassLetter") }
note("the popup's module", js("window.liquidGlassLetter"))
letter = lambda do |visitor, page|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: visitor } ])
  js(%{(() => { const html = document.documentElement; html.removeAttribute("data-motion"); if (#{page.to_json}) html.dataset.motion = #{page.to_json};
    return getComputedStyle(document.querySelector("#liquid-glass-probe-label [data-liquid-glass-char]")).animationName.replace("community-liquid-glass-liquid-glass-", "") })()})
end
expect("a popup's letters come in lit where motion is allowed and fade where it is not") do
  [ letter.call("no-preference", nil), letter.call("reduce", nil) ] == %w[char char-fade]
end
expect("the page's data-motion decides before the visitor's setting") do
  [ letter.call("no-preference", "reduce"), letter.call("reduce", "full") ] == %w[char-fade char]
end
js(%{(() => { document.documentElement.removeAttribute("data-motion"); document.getElementById("liquid-glass-probe-label").remove(); document.getElementById("liquid-glass-probe-control").remove(); return true })()})

# The counter: its reel's columns and the digit each shows, and its read-out copy.
reel = lambda do
  js(<<~JS)
    (() => {
      const counter = document.getElementById("glass-counter");
      const columns = [...counter.querySelectorAll(".community-liquid-glass-liquid-glass-reel-col")];
      const showing = columns.map((column) => [...column.querySelectorAll(".community-liquid-glass-liquid-glass-reel-digit")].findIndex((cell) => cell.style.opacity === "1")).join("");
      return { columns: columns.length, showing, said: counter.querySelector(".sr-only").textContent };
    })()
  JS
end
expect("the counter is written on the server and its digits become drums: 52.1") do
  within.call(4) { reel.call["columns"] == 3 } && reel.call["showing"] == "521" && reel.call["said"] == "52.1"
end
js(%{void document.getElementById("glass-counter").scrollIntoView({ block: "center" })})
click text: "Year"
expect("a button's --set command rolls it to 2,480, and its copy says so") do
  within.call(4) { reel.call["columns"] == 4 && reel.call["showing"] == "2480" && reel.call["said"] == "2,480" }
end
