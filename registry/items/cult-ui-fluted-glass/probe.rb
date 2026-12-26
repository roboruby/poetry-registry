# frozen_string_literal: true

# The glass draws: the canvas holds the controller's WebGL2 context with its
# program in use, sized at twice its CSS box, and drawing that program once
# more (the controller's own uniforms and texture) paints the middle
# opaque, near the colour of the image it covers; the root wears
# data-drawn, which hides the plain image under it. Then the page's
# controls tune it: a slider's arrow key moves its readout and the shader's
# number, a select's option changes the ribs' course and the picture, a
# preset sets every readout, select and the scale, Reset defaults puts them
# back, a swatch and the address form load another image (the matching
# swatch pressed), a typed colour reaches the shader, and a morph's reset
# canvas is sized and drawn again, the same picture. Every check of a later state polls with
# a deadline.
reader = <<~JS
  (() => {
    const root = document.getElementById("fluted-glass");
    const canvas = root.querySelector("canvas");
    const gl = canvas.getContext("webgl2");
    const program = gl && gl.getParameter(gl.CURRENT_PROGRAM);
    if (!program) return { program: false };
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    const width = gl.drawingBufferWidth, height = gl.drawingBufferHeight;
    const pixels = new Uint8Array(width * height * 4);
    gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
    let opaque = 0, middle = 0, band = 0, hash = 2166136261;
    const mean = [0, 0, 0];
    const columns = new Array(24).fill(0);
    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        const i = (y * width + x) * 4;
        if (pixels[i + 3] === 255) opaque++;
        if (x >= width * 0.1 && x < width * 0.9) { band++; if (pixels[i + 3] === 255) middle++; }
        for (let c = 0; c < 4; c++) hash = Math.imul(hash ^ pixels[i + c], 16777619) >>> 0;
        for (let c = 0; c < 3; c++) mean[c] += pixels[i + c];
        columns[Math.floor(x * 24 / width)] += pixels[i] + pixels[i + 1] + pixels[i + 2];
      }
    }
    const count = width * height;
    const uniform = (name) => gl.getUniform(program, gl.getUniformLocation(program, name));
    return {
      program: true, width, height, box: canvas.clientWidth, opaque: opaque / count, middle: middle / band, hash,
      mean: mean.map((sum) => Math.round(sum / count)),
      columns: columns.map((sum) => Math.round(sum / (count / 24) / 3)),
      drawn: root.hasAttribute("data-drawn"),
      ratio: uniform("u_pixelRatio"), aspect: uniform("u_imageAspectRatio"),
      distortion: uniform("u_distortion"), shape: uniform("u_shape"), fit: uniform("u_fit"), scale: uniform("u_scale"),
      shadow: Array.from(uniform("u_colorShadow")),
      src: root.getAttribute("data-community--cult-ui-fluted-glass-src-value"),
      imageSrc: root.querySelector("img").getAttribute("src"),
      imageFit: root.querySelector("img").dataset.fit,
      imageOpacity: getComputedStyle(root.querySelector("img")).opacity
    };
  })()
JS
read = -> { js(reader) }
settle = lambda do |seconds = 8, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  loop do
    answer = check.call
    return answer if answer
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.1
  end
end
readouts = -> { js("Array.from(document.querySelectorAll('[data-cult-ui-fluted-glass-readout]'), (element) => element.textContent.trim())") }
selects = -> { %w[shape distortion_shape fit].map { |option| text("#fluted-glass-#{option}") } }
changed = ->(before, after) { before.zip(after).any? { |a, b| (a - b).abs > 2 } }
# The mean colour of the image's centre at 16:9, as cover fits it, read from
# a copy loaded with CORS.
image_mean = lambda do |src|
  js(<<~JS)
    (() => {
      window.flutedGlassMean = null;
      const image = new Image();
      image.crossOrigin = "anonymous";
      image.onload = () => {
        const canvas = document.createElement("canvas");
        canvas.width = 160;
        canvas.height = 90;
        const context = canvas.getContext("2d");
        const scale = Math.max(160 / image.naturalWidth, 90 / image.naturalHeight);
        const width = image.naturalWidth * scale, height = image.naturalHeight * scale;
        context.drawImage(image, (160 - width) / 2, (90 - height) / 2, width, height);
        const data = context.getImageData(0, 0, 160, 90).data;
        const mean = [0, 0, 0];
        for (let i = 0; i < data.length; i += 4) for (let c = 0; c < 3; c++) mean[c] += data[i + c];
        window.flutedGlassMean = mean.map((sum) => Math.round(sum / (160 * 90)));
      };
      image.src = #{src.to_json};
    })()
  JS
  settle.call { js("window.flutedGlassMean") }
end

flowers = "https://paper.design/flowers.webp"
mountains = "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1280&q=80&fm=webp"
ocean = "https://images.unsplash.com/photo-1505142468610-359e7d316be0?w=1280&q=80&fm=webp"

first = settle.call { read.call.then { _1["program"] && _1["drawn"] ? _1 : nil } }
note "the glass", first
expect("the canvas holds the shader's program and the root wears data-drawn") { first }
first ||= read.call
expect("the drawing buffer is twice the canvas's CSS box") { first["box"].positive? && (first["width"] - (first["box"] * 2)).abs <= 1 }
expect("the shader is told the pixel ratio, 2") { (first["ratio"].to_f - 2).abs < 0.02 }
expect("and the flowers' aspect ratio, 4:3") { (first["aspect"].to_f - (1600.0 / 1200)).abs < 1e-3 }
expect("every pixel of the middle 80% is painted opaque (the frame fades the sides, as in the original)") do
  first["middle"].to_f > 0.999 && first["opaque"].to_f > 0.8
end
mean = image_mean.call(flowers)
note "the image's mean colour", mean
expect("the glass's colour is near the image's (each channel within 30)") do
  mean && first["mean"].zip(mean).all? { |a, b| (a - b).abs <= 30 }
end
expect("the plain image under it is hidden once it draws") { first["imageOpacity"] == "0" }
expect("the defaults reach the shader: distortion 0.5, lines, cover, scale 1") do
  (first["distortion"] - 0.5).abs < 1e-6 && first["shape"] == 1 && first["fit"] == 2 && first["scale"] == 1
end
defaults = readouts.call
note "the readouts", defaults
expect("the readouts are the original's defaults") do
  defaults == %w[0.50 0.50 0.25 0.10 0° 0.25 0.00 0.00 0.00 0.00 0.00 0.00]
end

focus('[data-cult-ui-fluted-glass-option="distortion"] [role="slider"]')
press("ArrowRight")
moved = settle.call { read.call.then { (_1["distortion"].to_f - 0.51).abs < 1e-6 ? _1 : nil } }
expect("ArrowRight on Distortion sends 0.51 to the shader") { moved }
expect("and its readout says 0.51") { settle.call { readouts.call.first == "0.51" } }
expect("and the picture changes") { moved && moved["hash"] != first["hash"] }

before = read.call
click("#fluted-glass-shape")
click(text: "wave")
waved = settle.call { read.call.then { _1["shape"] == 3 ? _1 : nil } }
expect("Grid shape wave sends 3 to the shader") { waved }
expect("and the picture changes") { waved && changed.call(before["columns"], waved["columns"]) }

click('[commandfor="fluted-glass"][command="--set"]', nth: 1)
abstract = %w[1.00 0.70 0.00 0.00 30° 0.50 1.00 1.00 0.00 0.00 0.10 0.10]
expect("the Abstract preset sets every readout") { settle.call { readouts.call == abstract } }
note "the readouts", readouts.call
expect("and every select: linesIrregular, flat, cover") { settle.call { selects.call == %w[linesIrregular flat cover] } }
expect("and the scale, 4") { settle.call { read.call["scale"] == 4 } }

click('[commandfor="fluted-glass"][command="--reset"]')
expect("Reset defaults puts every readout back") { settle.call { readouts.call == defaults } }
expect("and every select: lines, prism, cover") { settle.call { selects.call == %w[lines prism cover] } }
expect("and the scale, 1") { settle.call { read.call["scale"] == 1 } }

click('[data-slot="toggle-group-item"]', nth: 1)
loaded = settle.call(12) do
  read.call.then { _1["src"] == mountains && _1["drawn"] && (_1["aspect"].to_f - (1280.0 / 853)).abs < 1e-3 ? _1 : nil }
end
note "after the Mountains swatch", loaded && loaded.slice("src", "aspect", "mean")
expect("the Mountains swatch loads its image into the shader") { loaded }
expect("and the plain image follows") { loaded && loaded["imageSrc"] == mountains }
expect("and the swatch is the pressed one") { attr('[data-slot="toggle-group-item"]', "aria-checked", nth: 1) == "true" }
expect("and the picture changes") { loaded && changed.call(first["columns"], loaded["columns"]) }

page = js("location.href")
focus("#fluted-glass-url")
type(ocean)
press("Enter")
expect("an address and Enter load it") { settle.call(12) { read.call.then { _1["src"] == ocean && _1["drawn"] && (_1["aspect"].to_f - (1280.0 / 2278)).abs < 1e-3 } } }
expect("and the form does not leave the page") { js("location.href") == page }
expect("and the Ocean swatch is pressed") { settle.call { attr('[data-slot="toggle-group-item"]', "aria-checked", nth: 4) == "true" } }

js("document.getElementById('fluted-glass-color_shadow').value = ''")
focus("#fluted-glass-color_shadow")
type("#ff0000")
expect("a typed shadow tint reaches the shader as red") { settle.call { read.call["shadow"] == [ 1, 0, 0, 1 ] } }

click("#fluted-glass-fit")
click(text: "contain")
expect("Fit contain reaches the shader and the plain image") do
  settle.call { read.call.then { _1["fit"] == 1 && _1["imageFit"] == "contain" } }
end

unmorphed = read.call
js(<<~JS)
  (() => {
    const root = document.getElementById("fluted-glass");
    const canvas = root.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    root.removeAttribute("data-drawn");
    root.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph's reset canvas is sized and drawn again, the same picture") do
  settle.call { read.call.then { _1["drawn"] && _1["width"] == unmorphed["width"] && _1["hash"] == unmorphed["hash"] } }
end
shot "configured"
