# frozen_string_literal: true

# The last step: writes cult-ui-border-beam-button's item.yml from the
# fields below, the stylesheet (the rules here around the colour section
# build_css3.rb writes) and the item's source: block kept as
# script/port_start wrote it, keeping the npm source's sha256. Run on the
# landed item with the 1.4.1 output, it writes the item byte for byte; a
# later hand edit to the item's css belongs in this file first.
#   ruby script/port_tools/cult-ui/border_beam/assemble.rb registry/items/cult-ui-border-beam-button/item.yml colours.css
require "yaml"

item_path = ARGV.fetch(0)
colours = File.read(ARGV.fetch(1)).strip
current = File.read(item_path)
source_block = current[/^source:\n(?:  .*\n)+/] or abort "no source: block in #{item_path}"
pin = YAML.safe_load(source_block)["source"]

R = '[data-slot="cult-ui-border-beam-button"]'
B = '[data-slot="cult-ui-border-beam-button-beam"]'
L = '[data-slot="cult-ui-border-beam-button-bloom"]'
K = "community-cult-ui-border-beam-button"
DARK = ':is([data-theme="dark"], [data-theme="auto"]:where(.dark, .dark *))'
RUNS = ':is([data-active="true"], [data-fading])'
STILL = %(:root:not([data-motion="full"]))

head = <<~CSS
  /* Adapted from cult-ui's border-beam-button (MIT, Copyright (c) 2023
     Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its beam is
     the border-beam package 1.4.1 (MIT, Copyright (c) 2026 Jakub
     Antalik), https://github.com/Jakubantalik/Libraries.dev, which writes
     a stylesheet for every beam it draws. These are the same rules written
     once and keyed on the wrapper's data attributes: data-beam-size (sm,
     md, line), data-color (colorful, mono, ocean, sunset), data-theme
     (auto follows the .dark class), data-static and data-active, with
     data-fading and data-paused set by the controller. The layers sit
     inside Poetry's button and take its corners in every theme: the inner
     glow (::before), the stroke (::after) and the bloom (a span). */
  @property --beam-btn-angle { syntax: "<angle>"; initial-value: 0deg; inherits: true; }
  @property --beam-btn-opacity { syntax: "<number>"; initial-value: 0; inherits: true; }
  @property --beam-btn-x { syntax: "<number>"; initial-value: 0.5; inherits: true; }
  @property --beam-btn-w { syntax: "<number>"; initial-value: 1.5; inherits: true; }
  @property --beam-btn-h { syntax: "<number>"; initial-value: 1; inherits: true; }
  @property --beam-btn-spike { syntax: "<number>"; initial-value: 1; inherits: true; }
  @property --beam-btn-spike2 { syntax: "<number>"; initial-value: 1; inherits: true; }
  @property --beam-btn-edge { syntax: "<number>"; initial-value: 1; inherits: true; }

  /* The wrapper: the public knobs, the fade (0.6 s in, 0.5 s out) and the
     motion. At rest a beam holds at its first angle; the line holds in
     the middle of its run. */
  #{R} {
    position: relative;
    --beam-btn-strength: clamp(0, var(--cult-ui-border-beam-button-strength, 1), 1);
    --beam-btn-brightness: var(--cult-ui-border-beam-button-brightness, 1.3);
    --beam-btn-saturation: var(--cult-ui-border-beam-button-saturation, var(--beam-btn-sat));
    --beam-btn-hue: var(--cult-ui-border-beam-button-hue-range, 30deg);
    transition: --beam-btn-opacity 0.5s ease;
  }
  #{R}[data-active="true"] {
    --beam-btn-opacity: 1;
    transition-duration: 0.6s;
  }
  @starting-style {
    #{R}[data-active="true"] {
      --beam-btn-opacity: 0;
    }
  }
  #{R}#{RUNS} {
    animation: #{K}-spin var(--cult-ui-border-beam-button-duration, 1.96s) linear infinite;
  }
  #{R}[data-beam-size="line"]#{RUNS} {
    animation:
      #{K}-travel var(--cult-ui-border-beam-button-duration, 3.1s) linear infinite,
      #{K}-edge var(--cult-ui-border-beam-button-duration, 3.1s) linear infinite,
      #{K}-breathe 4s ease-in-out infinite,
      #{K}-spike 4.1s ease-in-out infinite,
      #{K}-spike2 5.3s ease-in-out infinite;
  }

  /* Each size's strength per theme: stroke, inner glow, bloom, the inner
     shadow and the saturation. sm and md paint the inner glow with the
     stroke's colours, so its opacity carries their alpha (0.37 for sm,
     0.45 for md) and the shadow is raised to match. Mono halves sm and
     md, and halves their inner glow again. */
  #{R}[data-beam-size="sm"] {
    --beam-btn-stroke-o: 0.12; --beam-btn-inner-o: 0.111; --beam-btn-bloom-o: 0.16;
    --beam-btn-shadow: inset 0 0 5px 1px rgba(0, 0, 0, 0.38); --beam-btn-sat: 1.8;
  }
  #{R}[data-beam-size="sm"]#{DARK} {
    --beam-btn-stroke-o: 0.46; --beam-btn-inner-o: 0.089; --beam-btn-bloom-o: 0.38;
    --beam-btn-shadow: inset 0 0 5px 1px rgba(255, 255, 255, 0.81); --beam-btn-sat: 1.2;
  }
  #{R}[data-beam-size="md"] {
    --beam-btn-stroke-o: 0.12; --beam-btn-inner-o: 0.117; --beam-btn-bloom-o: 0.34;
    --beam-btn-shadow: inset 0 0 9px 1px rgba(0, 0, 0, 0.31); --beam-btn-sat: 1.5;
  }
  #{R}[data-beam-size="md"]#{DARK} {
    --beam-btn-stroke-o: 0.26; --beam-btn-inner-o: 0.189; --beam-btn-bloom-o: 0.24;
    --beam-btn-shadow: inset 0 0 9px 1px rgba(255, 255, 255, 0.6); --beam-btn-sat: 1.2;
  }
  #{R}[data-beam-size="line"] {
    --beam-btn-stroke-o: 0.16; --beam-btn-inner-o: 0.32; --beam-btn-bloom-o: 0.3;
    --beam-btn-shadow: inset 0 0 9px 1px rgba(0, 0, 0, 0.14); --beam-btn-sat: 1.95;
    --beam-btn-hue: min(var(--cult-ui-border-beam-button-hue-range, 30deg), 13deg);
  }
  #{R}[data-beam-size="line"]#{DARK} {
    --beam-btn-stroke-o: 1.14; --beam-btn-inner-o: 0.7; --beam-btn-bloom-o: 0.8;
    --beam-btn-shadow: inset 0 0 9px 1px rgba(255, 255, 255, 0.1); --beam-btn-sat: 1.2;
  }
  #{R}[data-color="mono"]:not([data-beam-size="line"]) {
    --beam-btn-dim: 0.5;
    --beam-btn-tint: 0.5;
  }

  /* The colours: the sheen and glint per theme, then each size's
     gradients with each palette's colours. */
CSS

layers = <<~CSS

  /* The frame sits inside Poetry's button, so it takes the button's
     corners, and is placed against the wrapper, so it covers the button's
     border box in every theme and the stroke rides on the edge. */
  #{R} [data-slot="button"] > [data-slot="label"] {
    border-radius: inherit;
  }
  #{B} {
    position: absolute;
    inset: 0;
    isolation: isolate;
    overflow: hidden;
    border-radius: inherit;
    pointer-events: none;
  }
  #{B}::before,
  #{B}::after {
    content: "";
  }
  #{B}::before,
  #{B}::after,
  #{L} {
    position: absolute;
    inset: 0;
    border-radius: inherit;
    pointer-events: none;
  }

  /* The inner glow. */
  #{B}::before {
    z-index: 1;
    background: var(--beam-btn-colors);
    box-shadow: var(--beam-btn-shadow);
    mask-image: conic-gradient(from var(--beam-btn-angle), transparent 0%, transparent 22%, rgba(255, 255, 255, 0.12) 28%, rgba(255, 255, 255, 0.4) 36%, white 46%, white 82%, rgba(255, 255, 255, 0.4) 88%, rgba(255, 255, 255, 0.12) 94%, transparent 97%, transparent 100%);
    opacity: calc(var(--beam-btn-opacity) * var(--beam-btn-edge) * var(--beam-btn-inner-o) * var(--beam-btn-dim, 1) * var(--beam-btn-tint, 1) * var(--beam-btn-strength));
  }
  #{R}[data-beam-size="md"] #{B}::before {
    mask-image:
      conic-gradient(from var(--beam-btn-angle), transparent 0%, transparent 30%, rgba(255, 255, 255, 0.1) 36%, rgba(255, 255, 255, 0.35) 44%, white 52%, white 80%, rgba(255, 255, 255, 0.35) 86%, rgba(255, 255, 255, 0.1) 92%, transparent 95%, transparent 100%),
      linear-gradient(white, transparent 28px, transparent calc(100% - 28px), white),
      linear-gradient(to right, white, transparent 28px, transparent calc(100% - 28px), white);
    mask-composite: intersect, add;
  }
  #{R}[data-beam-size="line"] #{B}::before {
    background: var(--beam-btn-inner);
    mask-image:
      radial-gradient(calc(78px * var(--beam-btn-w)) calc(60px * var(--beam-btn-h)) at calc(var(--beam-btn-x) * 100%) 100%, white 0%, rgba(255, 255, 255, 0.5) 45%, transparent 100%),
      linear-gradient(white, transparent 28px, transparent calc(100% - 28px), white),
      linear-gradient(to right, white, transparent 28px, transparent calc(100% - 28px), white);
    mask-composite: intersect, add;
  }

  /* The stroke: a 1px ring cut from the gradients. */
  #{B}::after {
    z-index: 2;
    padding: 1px;
    background: var(--beam-btn-sheen), var(--beam-btn-colors);
    mask:
      conic-gradient(from var(--beam-btn-angle), transparent 0%, transparent 30%, rgba(255, 255, 255, 0.1) 36%, rgba(255, 255, 255, 0.35) 44%, white 52%, white 80%, rgba(255, 255, 255, 0.35) 86%, rgba(255, 255, 255, 0.1) 92%, transparent 95%, transparent 100%),
      linear-gradient(#fff 0 0) content-box,
      linear-gradient(#fff 0 0);
    mask-composite: intersect, exclude;
    opacity: calc(var(--beam-btn-opacity) * var(--beam-btn-edge) * var(--beam-btn-stroke-o) * var(--beam-btn-dim, 1) * var(--beam-btn-strength));
  }
  #{R}[data-beam-size="line"] #{B}::after {
    background: var(--beam-btn-stroke);
    mask:
      radial-gradient(calc(78px * var(--beam-btn-w)) calc(60px * var(--beam-btn-h)) at calc(var(--beam-btn-x) * 100%) 100%, white 0%, rgba(255, 255, 255, 0.5) 45%, transparent 100%),
      linear-gradient(#fff 0 0) content-box,
      linear-gradient(#fff 0 0);
    mask-composite: intersect, exclude;
  }

  /* The bloom: a blurred glint on the ring (sm, md), or the line's
     spikes and its pool of light. */
  #{L} {
    z-index: 3;
    padding: 1px;
    background: var(--beam-btn-glint);
    mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
    mask-composite: exclude;
    filter: blur(8px) brightness(var(--beam-btn-brightness)) saturate(var(--beam-btn-saturation));
    opacity: calc(var(--beam-btn-opacity) * var(--beam-btn-edge) * var(--beam-btn-bloom-o) * var(--beam-btn-dim, 1) * var(--beam-btn-bloom-k, 1) * var(--beam-btn-strength));
  }
  #{R}[data-beam-size="line"] #{L} {
    padding: 0;
    background: var(--beam-btn-bloom);
    mask: radial-gradient(calc(84px * var(--beam-btn-w)) calc(110px * var(--beam-btn-h)) at calc(var(--beam-btn-x) * 100%) 100%, white 0%, rgba(255, 255, 255, 0.5) 35%, transparent 100%);
    mask-composite: add;
  }
  #{R}[data-beam-size="line"][data-static="true"] #{L} {
    filter: none;
  }
  #{R}[data-beam-size="line"][data-color="mono"] #{L} {
    filter: blur(6px);
  }

  /* The palette's hue sways unless the colours are static (mono always
     is); at rest it holds at the middle of its sway. */
  #{R}:not([data-static="true"]) #{B}::before,
  #{R}:not([data-static="true"]) #{B}::after {
    filter: brightness(var(--beam-btn-brightness)) saturate(var(--beam-btn-saturation));
  }
  #{R}#{RUNS}:not([data-static="true"]) #{B}::before,
  #{R}#{RUNS}:not([data-static="true"]) #{B}::after {
    animation: #{K}-hue 12s ease-in-out infinite;
  }
  #{R}[data-beam-size="line"]#{RUNS}:not([data-static="true"]) #{L} {
    animation: #{K}-bloom-hue 8s ease-in-out infinite;
  }

  /* Off screen the beam holds where it is. */
  #{R}[data-paused],
  #{R}[data-paused] #{B}::before,
  #{R}[data-paused] #{B}::after,
  #{R}[data-paused] #{L} {
    animation-play-state: paused !important;
  }

  @keyframes #{K}-spin {
    to { --beam-btn-angle: 360deg; }
  }
  @keyframes #{K}-hue {
    0%, 100% { filter: hue-rotate(calc(-1 * var(--beam-btn-hue))) brightness(var(--beam-btn-brightness)) saturate(var(--beam-btn-saturation)); }
    50% { filter: hue-rotate(var(--beam-btn-hue)) brightness(var(--beam-btn-brightness)) saturate(var(--beam-btn-saturation)); }
  }
  @keyframes #{K}-bloom-hue {
    0%, 100% { filter: blur(8px) hue-rotate(calc(-1 * (var(--beam-btn-hue) + 10deg))) brightness(var(--beam-btn-brightness)) saturate(var(--beam-btn-saturation)); }
    50% { filter: blur(8px) hue-rotate(calc(var(--beam-btn-hue) + 10deg)) brightness(var(--beam-btn-brightness)) saturate(var(--beam-btn-saturation)); }
  }
  @keyframes #{K}-travel {
    0% { --beam-btn-x: 0.06; --beam-btn-w: 0.5; }
    10% { --beam-btn-x: 0.15; --beam-btn-w: 0.8; }
    20% { --beam-btn-x: 0.25; --beam-btn-w: 1.1; }
    30% { --beam-btn-x: 0.35; --beam-btn-w: 1.3; }
    40% { --beam-btn-x: 0.44; --beam-btn-w: 1.45; }
    50% { --beam-btn-x: 0.5; --beam-btn-w: 1.5; }
    60% { --beam-btn-x: 0.56; --beam-btn-w: 1.45; }
    70% { --beam-btn-x: 0.65; --beam-btn-w: 1.3; }
    80% { --beam-btn-x: 0.75; --beam-btn-w: 1.1; }
    90% { --beam-btn-x: 0.85; --beam-btn-w: 0.8; }
    100% { --beam-btn-x: 0.94; --beam-btn-w: 0.5; }
  }
  @keyframes #{K}-edge {
    0%, 12.5% { --beam-btn-edge: 0; }
    32.5%, 67.5% { --beam-btn-edge: 1; }
    87.5%, 100% { --beam-btn-edge: 0; }
  }
  @keyframes #{K}-breathe {
    0%, 100% { --beam-btn-h: 0.8; }
    25% { --beam-btn-h: 1.25; }
    55% { --beam-btn-h: 0.85; }
    80% { --beam-btn-h: 1.3; }
  }
  @keyframes #{K}-spike {
    0%, 100% { --beam-btn-spike: 0.8; }
    25% { --beam-btn-spike: 1.3; }
    50% { --beam-btn-spike: 0.9; }
    75% { --beam-btn-spike: 1.4; }
  }
  @keyframes #{K}-spike2 {
    0%, 100% { --beam-btn-spike2: 1.2; }
    25% { --beam-btn-spike2: 0.7; }
    50% { --beam-btn-spike2: 1.4; }
    75% { --beam-btn-spike2: 0.8; }
  }

  /* Reduced motion: the beam holds still where it rests and fades at
     once, unless the page sets data-motion="full". */
  @media (prefers-reduced-motion: reduce) {
    #{STILL} #{R},
    #{STILL} #{R} #{B}::before,
    #{STILL} #{R} #{B}::after,
    #{STILL} #{R} #{L} {
      animation: none !important;
      transition: none !important;
    }
  }
  :root[data-motion="reduce"] #{R},
  :root[data-motion="reduce"] #{R} #{B}::before,
  :root[data-motion="reduce"] #{R} #{B}::after,
  :root[data-motion="reduce"] #{R} #{L} {
    animation: none !important;
    transition: none !important;
  }
CSS

css = "#{head}#{colours}\n#{layers}".gsub("--beam-btn-", "--bbtn-")

docs = <<~TEXT.gsub(/\s*\n\s*/, " ").strip
  Render cult_ui_border_beam_button(variant: :outline) { "Continue" }: Poetry's
  button with a beam of light travelling round its border. beam_size: is :sm
  (a tight glow, the default), :md (fuller) or :line (a glow that runs along
  the bottom edge); color_variant: is :colorful, :ocean, :sunset or :mono, in
  the original's fixed colours; static_colors: true stops the hue sway (mono
  never sways). theme: :auto follows the page's dark class, :dark and :light
  fix it. strength: (0 to 1), duration: (seconds per turn), brightness:,
  saturation: and hue_range: (degrees) tune it; the same knobs are custom
  properties a class can set, such as [--cult-ui-border-beam-button-strength:0.5].
  active: false renders it off. For an icon button pass size: :"icon-sm" and
  label:. variant:, size:, type:, href:, disabled:, label: and every other
  keyword (data:, aria:, command:) go to the button, button_class: adds
  classes to it; id: and class: go to the wrapper. A button with
  commandfor: the wrapper's id and command: "--toggle", "--play" or "--pause"
  starts and stops the beam with a fade, sets aria-pressed on every command
  button that carries it, and the wrapper dispatches
  community--cult-ui-border-beam-button:activate and :deactivate when the
  fade ends. Includes a Stimulus controller at
  app/javascript/controllers/community/cult_ui_border_beam_button_controller.js,
  which also holds the beam still while it is off screen. Reduced motion
  holds every beam still where it rests.
TEXT

item = {
  "name" => "cult-ui-border-beam-button",
  "type" => "registry:component",
  "title" => "Border beam button",
  "description" => "Poetry's button with a beam of coloured light travelling round its border, " \
                   "in three sizes and four palettes, that a command button starts and stops with a fade.",
  "traits" => %w[animated gradient own-colors],
  "docs" => docs
}

npm = {
  "registry" => "npm",
  "item" => "border-beam",
  "url" => "https://registry.npmjs.org/border-beam/1.4.1",
  "repository" => "Jakubantalik/Libraries.dev",
  "license" => "MIT",
  "copyright" => "Copyright (c) 2026 Jakub Antalik",
  "notice" => "LICENSE-border-beam"
}
existing = YAML.safe_load(current)
npm_sha = existing.fetch("sources", []).find { _1["registry"] == "npm" }&.dig("sha256")
npm = npm.merge("sha256" => npm_sha).compact if npm_sha

out = +""
out << item.except("docs").to_yaml.delete_prefix("---\n")
wrapped = docs.split(" ").each_with_object([ +"" ]) do |word, lines|
  lines << +"" if !lines.last.empty? && lines.last.size + word.size + 1 > 76
  lines.last << (lines.last.empty? ? word : " #{word}")
end
out << "docs: >-\n#{wrapped.map { "  #{_1}" }.join("\n")}\n"
out << "css: |\n#{css.lines.map { _1.strip.empty? ? "\n" : "  #{_1}" }.join}"
out << source_block
out << { "sources" => [ pin, npm ] }.to_yaml.delete_prefix("---\n")
File.write(item_path, out)
round = YAML.safe_load_file(item_path)
abort "docs changed in the round trip" unless round["docs"] == docs
abort "css changed in the round trip" unless round["css"] == css
puts "wrote #{item_path}: css #{css.bytesize} bytes"
