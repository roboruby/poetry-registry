# frozen_string_literal: true

# ANSI magenta (35, and bright 95) has no token of its own: the span mixes
# it from the theme's destructive and info tokens. On paper and on ink, in
# light and in dark, its colour is a hue between those two tokens' (so
# this fails when a token is renamed or the mix collapses to one of them),
# it is neither the blue nor the red nor the cyan of the same run, and it
# reads on its surface at 4.5:1 or better. Paper follows the scheme; ink
# is dark in both, so its magenta is the dark scheme's whatever the page
# wears. The colours are noted as the browser paints them.
runs = { "paper" => "terminal_5", "ink" => "terminal_4" }
codes = { "magenta" => 5, "bright magenta" => 13 }
cell = ->(surface, line) { "##{runs.fetch(surface)}_line_#{line} span" }

# What the browser makes of an element: its text colour and the two tokens
# as it sees them (on ink the span is a dark scope of its own), each as
# oklch numbers; then the text and the ground under it as painted (every
# background from the page down, laid over one another on a canvas), and
# the contrast between the two.
reader = <<~'JS'
  ((selector) => {
    const element = document.querySelector(selector);
    const style = getComputedStyle(element);
    const oklch = (colour) => {
      const swatch = document.createElement("span");
      swatch.style.color = `oklch(from ${colour} l c h)`;
      element.append(swatch);
      const parts = (getComputedStyle(swatch).color.match(/-?[\d.]+(?:e-?\d+)?|none/g) || []).map(Number);
      swatch.remove();
      return parts;
    };
    const canvas = Object.assign(document.createElement("canvas"), { width: 1, height: 1 });
    const context = canvas.getContext("2d", { willReadFrequently: true });
    const paint = (colour) => {
      context.fillStyle = "#010203";
      context.fillStyle = colour;
      if (context.fillStyle === "#010203") throw new Error(`the canvas cannot paint ${colour}`);
      context.fillRect(0, 0, 1, 1);
      return Array.from(context.getImageData(0, 0, 1, 1).data).slice(0, 3);
    };
    const hex = (rgb) => `#${rgb.map((value) => value.toString(16).padStart(2, "0")).join("")}`;
    const light = (rgb) => rgb.map((value) => value / 255)
      .map((value) => (value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4))
      .reduce((sum, value, index) => sum + value * [0.2126, 0.7152, 0.0722][index], 0);
    const layers = [];
    for (let node = element; node; node = node.parentElement) layers.unshift(getComputedStyle(node).backgroundColor);
    let ground = paint("#ffffff");
    layers.forEach((layer) => { ground = paint(layer); });
    const text = paint(style.color);
    const [upper, lower] = [light(text), light(ground)].sort((a, b) => b - a);
    return { colour: oklch(style.color), destructive: oklch("var(--destructive)"), info: oklch("var(--info)"),
             text: hex(text), ground: hex(ground), contrast: Math.floor(((upper + 0.05) / (lower + 0.05)) * 100) / 100 };
  })
JS
read = ->(selector) { js("(#{reader})(#{selector.to_json})") }
# Whether a hue lies on the short way round from one hue to another, clear of both ends.
between = lambda do |hue, from, to|
  next false unless [ hue, from, to ].all?(Numeric)

  span = ((to - from + 540) % 360) - 180
  step = ((hue - from + 540) % 360) - 180
  span.abs > 1 && step.fdiv(span).between?(0.05, 0.95)
end
dark = lambda do |on|
  js(%((() => { document.documentElement.classList.toggle("dark", #{on}); })()))
  wait 0.5
end

expect("both colour runs print magenta and bright magenta") do
  runs.keys.all? { |surface| codes.all? { |name, line| text(cell.call(surface, line)) == name } }
end

seen = {}
[ [ "light", false ], [ "dark", true ] ].each do |scheme, on|
  dark.call(on)
  runs.each_key do |surface|
    codes.each do |name, line|
      look = seen[[ surface, name, scheme ]] = read.call(cell.call(surface, line))
      note "#{name} on #{surface} in #{scheme}", "oklch(#{look["colour"].join(" ")}), painted #{look["text"]} on #{look["ground"]}, #{look["contrast"]}:1"
      expect("#{name} on #{surface} in #{scheme} is a colour, a hue between the destructive and info tokens'") do
        look["colour"][1].to_f > 0.1 && between.call(look["colour"][2], look["info"][2], look["destructive"][2])
      end
      expect("it reads on its surface at 4.5:1 or better") { look["contrast"] >= 4.5 }
    end
    expect("on #{surface} in #{scheme} magenta is not the run's red, blue or cyan") do
      magenta = seen[[ surface, "magenta", scheme ]]["text"]
      [ 1, 4, 6 ].none? { read.call(cell.call(surface, _1))["text"] == magenta }
    end
  end
end
dark.call(false)
expect("on paper magenta follows the scheme") { seen[[ "paper", "magenta", "light" ]]["text"] != seen[[ "paper", "magenta", "dark" ]]["text"] }
expect("on ink it is the dark scheme's magenta whatever the page wears") do
  [ seen[[ "ink", "magenta", "light" ]], seen[[ "ink", "magenta", "dark" ]] ].all? { _1["text"] == seen[[ "paper", "magenta", "dark" ]]["text"] }
end
