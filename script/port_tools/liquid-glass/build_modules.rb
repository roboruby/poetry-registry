# frozen_string_literal: true

# Builds the liquid-glass core's JavaScript modules (the core item's
# files/app/javascript/controllers/community/liquid_glass_liquid_glass/) from
# the original's TypeScript, so a carry runs it again on the new upstream and
# never hand-edits a module. Each module is the original's file with its
# types erased by Node's own stripper (strip_types.mjs, beside it: every
# other character kept, every line at its number), its imports made bare
# specifiers, its data-glass-* / --glass-* names put under the item's
# liquid-glass- prefix (RENAMES), trailing whitespace trimmed, and a credit
# on its first line, ahead of the original's own first line. runtime.js
# takes two edits more (RUNTIME_EDITS). glass_layer.js is assembled from
# glass_layer.template.ts: the original's lines where it says %%LINES a-b%%,
# commented out where it says %%COMMENT a-b%%. glass_popup.js is assembled
# the same way from glass_popup.template.ts, and glass_gather.js,
# glass_wave_model.js, glass_wave_renderer.js and glass_sweep.js are
# type-erased whole, with a few marked one-line edits (see SWEEP_RENAMES and
# the edits below). glass_counter.js is assembled from
# glass_counter.template.ts as glass_layer.js is (the slider's counter; see
# COUNTER_RENAMES). The upstream is the core's own pinned copy, never an
# item's fresher fetch: by default the JSON in tmp/upstream/liquid-glass-liquid-glass/
# named by the sha256 the core's item.yml pins (script/upstream_drift keeps
# it there), else that folder's source/. --upstream takes another item JSON
# or a folder holding src/components/liquid-glass/; a JSON is unpacked under
# tmp/port_tools/liquid-glass/. --out writes the modules elsewhere (a
# baseline to compare). It needs a Node with module.stripTypeScriptTypes
# (22.13 or later). Run from the repository root:
#
#   bundle exec ruby script/port_tools/liquid-glass/build_modules.rb [--upstream JSON|DIR] [--out DIR]
require "fileutils"
require "json"
require "open3"

ROOT = File.expand_path("../../..", __dir__)
CORE = "liquid-glass-liquid-glass"
WORK = File.join(ROOT, "tmp/port_tools/liquid-glass")
COMPONENTS = "src/components/liquid-glass"

def option(args, flag)
  at = args.index(flag) or return nil
  value = args[at + 1] or abort "#{flag} takes a path"
  args.slice!(at, 2)
  value
end

# The core's pinned upstream: the JSON its item.yml's sha256 names, else
# the source folder script/port_start wrote.
def pinned_upstream
  kept = File.join(ROOT, "tmp/upstream", CORE)
  sha = File.read(File.join(ROOT, "registry/items", CORE, "item.yml"))[/^  sha256: (\h{64})$/, 1]
  json = sha && File.join(kept, "#{sha}.json")
  json && File.file?(json) ? json : File.join(kept, "source")
end

# Writes a registry item JSON's files under a folder, each at its path.
def unpack(json_file)
  out = File.join(WORK, "upstream")
  FileUtils.rm_rf(out)
  JSON.parse(File.read(json_file)).fetch("files").each do |file|
    relative = file["path"] || file["target"]
    abort "unsafe path #{relative}" if relative.include?("..") || relative.start_with?("/")
    dest = File.join(out, relative)
    FileUtils.mkdir_p(File.dirname(dest))
    File.write(dest, file["content"].to_s)
  end
  out
end

arguments = ARGV.dup
given = option(arguments, "--upstream")
out_given = option(arguments, "--out")
abort "usage: build_modules.rb [--upstream JSON|DIR] [--out DIR]" unless arguments.empty?

source = given || pinned_upstream
abort "no upstream at #{source}" unless File.exist?(source)
source = unpack(source) if File.file?(source)
UPSTREAM = File.directory?(File.join(source, COMPONENTS)) ? File.join(source, COMPONENTS) : source
puts "upstream: #{UPSTREAM}"
STRIPPER = File.join(__dir__, "strip_types.mjs")
SCRATCH = __dir__
OUT = out_given || File.join(ROOT, "registry/items", CORE, "files/app/javascript/controllers/community/liquid_glass_liquid_glass")
SPEC = "controllers/community/liquid_glass_liquid_glass"
ORIGIN = "Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass"

# The original's names, under the item's prefix.
RENAMES = [
  [ /data-glass-/, "data-liquid-glass-" ],
  [ /data-\[glass-/, "data-[liquid-glass-" ],
  [ /--glass-/, "--liquid-glass-" ],
  [ /dataset\.glass([A-Z])/, 'dataset.liquidGlass\1' ],
  [ /'glass([A-Z]\w*)' in /, "'liquidGlass\\1' in " ],
  [ /(?<![\w-])glass-measure\b/, "liquid-glass-measure" ]
].freeze

IMPORTS = {
  "'../../engine'" => "'#{SPEC}/engine'",
  "'./tokens'" => "'#{SPEC}/tokens'",
  "'./physics'" => "'#{SPEC}/physics'",
  "'./draw'" => "'#{SPEC}/draw'",
  "'./dom-snapshot'" => "'#{SPEC}/dom_snapshot'",
  # The sweep's modules.
  "'./engine'" => "'#{SPEC}/engine'",
  "'./glass-gather'" => "'#{SPEC}/glass_gather'",
  "'./glass-wave-model'" => "'#{SPEC}/glass_wave_model'",
  "'./glass-wave-renderer'" => "'#{SPEC}/glass_wave_renderer'"
}.freeze

# runtime.js: Poetry's scheme is the dark class on any ancestor, and its
# colours are oklch tokens, which hexToRgb cannot read. Each edit keeps the
# line count; cssHex goes after the original's last line.
RUNTIME_EDITS = [
  [ <<~OLD, <<~NEW ],
    function themeOf(el             )                 {
      // The nearest data-theme wins; otherwise a Tailwind/shadcn-style class="dark" on <html>.
      const scoped = el.closest('[data-theme]')?.getAttribute('data-theme')
      if (scoped) return scoped === 'dark' ? 'dark' : 'light'
      return document.documentElement.classList.contains('dark') ? 'dark' : 'light'
    }
  OLD
    function themeOf(el             )                 {
      // Poetry's scheme: its dark class, on <html> or on a surface that stays dark. (data-theme is
      // not read: Poetry's themes never set it, and other items put words of their own in it.)
      // (Port edit, lines 369-372.)
      return el.closest('.dark') ? 'dark' : 'light'
    }
  NEW
  [ "  const [r, g, b] = hexToRgb(hex)\n",
    "  const [r, g, b] = hexToRgb(cssHex(hex)) // (Port edit: a token or any CSS colour, as hex.)\n" ],
  [ "if (refresh || !v.surface) v.surface = getComputedStyle(v.canvas).getPropertyValue('--liquid-glass-surface').trim() || tokens.surface\n",
    "if (refresh || !v.surface) v.surface = cssHex(getComputedStyle(v.canvas).getPropertyValue('--liquid-glass-surface').trim()) || tokens.surface // (Port edit: cssHex.)\n" ]
].freeze

RUNTIME_TAIL = <<~JS

  // Port edit: the colour a glass control is given (--liquid-glass-surface, a spec's frost) may be a
  // theme token (oklch) or any CSS colour, where the original reads hex alone. A colour that is not
  // hex is painted into a 1x1 canvas and read back as hex, as the engine's resolveColor does.
  let hexProbe = null
  function cssHex(css) {
    if (!css || css.startsWith('#')) return css
    hexProbe ??= document.createElement('canvas').getContext('2d', { willReadFrequently: true })
    if (!hexProbe) return ''
    hexProbe.clearRect(0, 0, 1, 1)
    hexProbe.fillStyle = '#000000'
    hexProbe.fillStyle = css
    hexProbe.fillRect(0, 0, 1, 1)
    const [r, g, b] = hexProbe.getImageData(0, 0, 1, 1).data
    return `#${[r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('')}`
  }
JS

# engine.js and runtime.js: reduced motion is Poetry's data-motion on <html>
# ("reduce" or "full") over the visitor's setting (a review fix). One line
# each; motionPolicy is exported after engine.js's last line.
MOTION_EDITS = {
  "engine" => [
    "  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)')\n",
    "  const reduced = motionPolicy() // (Port edit: Poetry's data-motion over the visitor's setting.)\n"
  ],
  "runtime" => [
    "  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)')\n",
    "  const reducedMotion = motionPolicy() // (Port edit: Poetry's data-motion over the visitor's setting.)\n"
  ]
}.freeze
MOTION_IMPORT = [ /^import \{ HANDED_ON, LIGHT, stepSpring,(\s*)\}/, 'import { HANDED_ON, LIGHT, stepSpring, motionPolicy\1}' ]
ENGINE_TAIL = <<~JS

  // Port edit: whether motion is reduced, where the original reads
  // matchMedia('(prefers-reduced-motion: reduce)').matches: Poetry's data-motion on <html>
  // ("reduce" or "full") decides, else the visitor's setting.
  export function motionPolicy() {
    const media = window.matchMedia('(prefers-reduced-motion: reduce)')
    return {
      get matches() {
        const setting = document.documentElement.dataset.motion
        return setting === 'reduce' || (setting !== 'full' && media.matches)
      },
    }
  }
JS

def strip(source_path, out_path)
  output, result = Open3.capture2e("node", STRIPPER, source_path, out_path)
  abort "strip failed for #{source_path}:\n#{output}" unless result.success?
end

def finish(text, credit)
  text = RENAMES.reduce(text) { |done, (from, to)| done.gsub(from, to) }
  text = IMPORTS.reduce(text) { |done, (from, to)| done.gsub("from #{from}", "from #{to}") }
  lines = text.lines.map(&:rstrip)
  lines.pop while lines.last == ""
  lines[0] = "/* #{credit} */ #{lines[0]}" if credit
  "#{lines.join("\n")}\n"
end

# A template's text from its HEADER marker on: the comment above the marker
# describes the template and is left out.
def template_text(name)
  File.read(File.join(SCRATCH, name)).sub(/\A.*?^(?=%%HEADER%%$)/m, "")
end

FileUtils.mkdir_p(OUT)
stripped = File.join(WORK, "stripped")
FileUtils.mkdir_p(stripped)

plain = {
  "engine" => "engine.ts",
  "dom_snapshot" => "dom-snapshot.ts",
  "runtime" => "controls/glass/runtime.ts",
  "physics" => "controls/glass/physics.ts",
  "draw" => "controls/glass/draw.ts",
  "tokens" => "controls/glass/tokens.ts"
}
plain.each do |name, file|
  strip(File.join(UPSTREAM, file), File.join(stripped, "#{name}.js"))
  text = File.read(File.join(stripped, "#{name}.js"))
  credit = "Ported from #{File.basename(file)} of #{ORIGIN}: its types erased, its imports bare specifiers, " \
           "its data-glass-* and --glass-* names under the liquid-glass- prefix; every line keeps the original's number."
  credit += " Port edits: the scheme is Poetry's dark class (lines 369-372), and a colour that is not hex is " \
            "read through cssHex (lines 376 and 783; cssHex follows the original's last line), and reduced motion " \
            "is Poetry's data-motion over the visitor's setting (lines 11 and 461)." if name == "runtime"
  credit += " Port edit: reduced motion is Poetry's data-motion over the visitor's setting (line 2101; " \
            "motionPolicy follows the original's last line)." if name == "engine"
  text = finish(text, credit)
  if name == "runtime"
    RUNTIME_EDITS.each do |from, to|
      abort "runtime edit not found:\n#{from}" unless text.include?(from)
      abort "runtime edit changes the line count" unless from.lines.size == to.lines.size

      text = text.sub(from) { to }
    end
    text += RUNTIME_TAIL
  end
  if (edit = MOTION_EDITS[name])
    abort "motion edit not found in #{name}" unless text.include?(edit.first)
    text = text.sub(edit.first) { edit.last }
  end
  if name == "runtime"
    abort "runtime engine import not found" unless text.match?(MOTION_IMPORT.first)
    text = text.sub(MOTION_IMPORT.first, MOTION_IMPORT.last)
  end
  text += ENGINE_TAIL if name == "engine"
  File.write(File.join(OUT, "#{name}.js"), text)
end

# glass_layer.js, from the template.
original = File.read(File.join(UPSTREAM, "glass-layer.tsx")).lines
template = template_text("glass_layer.template.ts")
header = <<~TS.chomp
  // Liquid glass layer: turns its canvas's parent (the host) into liquid glass.
  //
  // Ported from glass-layer.tsx of #{ORIGIN}, as plain functions: its types erased, its
  // imports bare specifiers.
TS
assembled = template.sub("%%HEADER%%") { header }.gsub("%%SPEC%%", SPEC)
assembled = assembled.gsub(/^%%LINES (\d+)-(\d+)%%\n/) { original[(Regexp.last_match(1).to_i - 1)..(Regexp.last_match(2).to_i - 1)].join }
assembled = assembled.gsub(/^%%COMMENT (\d+)-(\d+)%%\n/) do
  original[(Regexp.last_match(1).to_i - 1)..(Regexp.last_match(2).to_i - 1)].map { |line| line.strip.empty? ? "//\n" : "// #{line}" }.join
end
abort "a marker is left in the template" if assembled.include?("%%")
File.write(File.join(stripped, "glass_layer.ts"), assembled)
strip(File.join(stripped, "glass_layer.ts"), File.join(stripped, "glass_layer.js"))
File.write(File.join(OUT, "glass_layer.js"), finish(File.read(File.join(stripped, "glass_layer.js")), nil))

# glass_popup.js, from glass_popup.template.ts, as glass_layer.js is (for the
# items that open a surface: dropdown-menu, select, popover, menu,
# button-group). Its stylesheet is a string in the module: its
# keyframes glass-<name> take the core's prefix there too.
POPUP_KEYFRAMES = [ /(?<![\w-])glass-(char-fade|char|hold)\b/, 'community-liquid-glass-liquid-glass-\1' ].freeze
popup_original = File.read(File.join(UPSTREAM, "glass-popup.tsx")).lines
popup_template = template_text("glass_popup.template.ts")
popup_header = <<~TS.chomp
  // Liquid glass popup: a surface (a menu, a list, a popover) and the control that opens it are one
  // body of liquid glass.
  //
  // Ported from glass-popup.tsx of #{ORIGIN}, as plain functions: its types erased, its
  // imports bare specifiers.
TS
popup = popup_template.sub("%%HEADER%%") { popup_header }.gsub("%%SPEC%%", SPEC)
popup = popup.gsub(/^%%LINES (\d+)-(\d+)%%\n/) { popup_original[(Regexp.last_match(1).to_i - 1)..(Regexp.last_match(2).to_i - 1)].join }
abort "a marker is left in the popup template" if popup.include?("%%")
File.write(File.join(stripped, "glass_popup.ts"), popup)
strip(File.join(stripped, "glass_popup.ts"), File.join(stripped, "glass_popup.js"))
popup = finish(File.read(File.join(stripped, "glass_popup.js")), nil).gsub(POPUP_KEYFRAMES.first, POPUP_KEYFRAMES.last)
abort "a glass- name is left in the popup" if popup.match?(/data-glass-|--glass-|dataset\.glass[A-Z]|'glass[A-Z]\w*' in |@keyframes glass-/)
File.write(File.join(OUT, "glass_popup.js"), popup)

# The sweep's modules (for sweep, toast and
# action-button): glass-gather.ts (the page leans in towards a point), the
# wave's two files (glass-wave-model.ts, glass-wave-renderer.ts) and
# glass-sweep.ts, type-erased as the plain modules are, every line at its
# number. Their own names go under the core's prefix too: data-sweep* is
# data-liquid-glass-sweep*, and the keyframes sweep-hold in the sweep's
# stylesheet (a string in the module) take the core's keyframe prefix.
SWEEP_RENAMES = [
  [ /(?<![\w-])data-sweep\b/, "data-liquid-glass-sweep" ],
  [ /(?<![\w-])sweep-hold\b/, "community-liquid-glass-liquid-glass-sweep-hold" ]
].freeze
MOTION_LINE = "(Port edit: Poetry's data-motion over the visitor's setting.)"
# Edits made to the TypeScript before its types are erased, each keeping the
# line count. The wave's renderer takes its canvas as a parameter property,
# which the stripper refuses: the parameter is plain and the constructor
# keeps it.
SWEEP_TS_EDITS = {
  "glass_wave_renderer" => [
    [ "    private canvas: HTMLCanvasElement,\n",
      "    canvas: HTMLCanvasElement, // (Port edit: not a parameter property, which the stripper refuses; kept below.)\n" ],
    [ "  ) {\n    this.alpha = !!options.alpha\n",
      "  ) {\n    this.canvas = canvas; this.alpha = !!options.alpha // (Port edit: the canvas, kept.)\n" ]
  ]
}.freeze
# Edits made to the module once its types are erased, each one line.
SWEEP_JS_EDITS = {
  "glass_gather" => [
    [ "import { clamp, getGlassEngine, surfaceColorOf } from '#{SPEC}/engine'\n",
      "import { clamp, getGlassEngine, surfaceColorOf, motionPolicy } from '#{SPEC}/engine'\n" ],
    [ "  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return false\n",
      "  if (motionPolicy().matches) return false // #{MOTION_LINE}\n" ]
  ],
  "glass_sweep" => [
    [ "import { clamp, getGlassEngine, surfaceColorOf } from '#{SPEC}/engine'\n",
      "import { clamp, getGlassEngine, surfaceColorOf, motionPolicy } from '#{SPEC}/engine'\n" ],
    [ "!matchMedia('(prefers-reduced-motion: reduce)').matches\n",
      "!motionPolicy().matches // #{MOTION_LINE}\n" ]
  ]
}.freeze
SWEEP_CREDITS = {
  "glass_gather" => " Port edit: reduced motion is Poetry's data-motion over the visitor's setting (lines 42 and 520).",
  "glass_wave_renderer" => " Port edit: the canvas is a plain parameter the constructor keeps, not a parameter property " \
                           "(lines 555 and 558).",
  "glass_sweep" => " Port edit: reduced motion is Poetry's data-motion over the visitor's setting (lines 98 and 1069)."
}.freeze
{
  "glass_gather" => "glass-gather.ts",
  "glass_wave_model" => "glass-wave-model.ts",
  "glass_wave_renderer" => "glass-wave-renderer.ts",
  "glass_sweep" => "glass-sweep.ts"
}.each do |name, file|
  source = File.read(File.join(UPSTREAM, file))
  (SWEEP_TS_EDITS[name] || []).each do |from, to|
    abort "#{name}: edit not found:\n#{from}" unless source.include?(from)
    abort "#{name}: edit changes the line count" unless from.lines.size == to.lines.size

    source = source.sub(from) { to }
  end
  File.write(File.join(stripped, "#{name}.ts"), source)
  strip(File.join(stripped, "#{name}.ts"), File.join(stripped, "#{name}.js"))
  text = File.read(File.join(stripped, "#{name}.js"))
  text = SWEEP_RENAMES.reduce(text) { |done, (from, to)| done.gsub(from, to) }
  credit = "Ported from #{file} of #{ORIGIN}: its types erased, its imports bare specifiers"
  credit += ", its data-glass-* names under the liquid-glass- prefix" if %w[glass_gather glass_sweep].include?(name)
  credit += ", its data-sweep* names under data-liquid-glass-sweep and its keyframes under the core's prefix" if name == "glass_sweep"
  credit += "; every line keeps the original's number.#{SWEEP_CREDITS[name]}"
  text = finish(text, credit)
  (SWEEP_JS_EDITS[name] || []).each do |from, to|
    abort "#{name}: edit not found:\n#{from}" unless text.include?(from)

    text = text.sub(from) { to }
  end
  abort "#{name}: a relative import is left" if text.match?(/from '\.\.?\//)
  # (The credit on line 1 names the original's names: it is not read.)
  abort "#{name}: a glass- or sweep name is left" if text.sub(%r{\A/\* .*? \*/ }, "").match?(/data-glass-|--glass-|dataset\.glass[A-Z]|(?<![\w-])data-sweep|@keyframes sweep-/)
  abort "#{name}: the line count changed" unless text.lines.size == File.read(File.join(UPSTREAM, file)).lines.size

  File.write(File.join(OUT, "#{name}.js"), text)
end

# glass_counter.js, from glass_counter.template.ts (for the
# slider's showValue and the tabs' docs example), as glass_layer.js is:
# glass-counter.tsx's drums line for line (REEL, the column building, step, rest,
# look, place, the landing) and its effect's body inside mountGlassCounter. Its
# reel classes and custom property take the core's prefix; its stylesheet is the
# core item's css. One line more: reduced motion is motionPolicy, copied into the
# module (it never loads the engine).
COUNTER_RENAMES = [
  [ /(?<![\w-])t-reel\b/, "community-liquid-glass-liquid-glass-reel" ],
  [ /(?<![\w-])--reel-cell\b/, "--liquid-glass-reel-cell" ]
].freeze
COUNTER_JS_EDITS = [
  [ "    if (!before || matchMedia('(prefers-reduced-motion: reduce)').matches) {\n",
    "    if (!before || motionPolicy().matches) { // #{MOTION_LINE}\n" ]
].freeze
counter_original = File.read(File.join(UPSTREAM, "glass-counter.tsx")).lines
counter_header = <<~TS.chomp
  // Liquid glass counter: a number whose digits roll to their new value, each on a drum of 0-9.
  //
  // Ported from glass-counter.tsx of #{ORIGIN}, as plain functions: its types erased.
TS
counter = template_text("glass_counter.template.ts").sub("%%HEADER%%") { counter_header }
counter = counter.gsub(/^%%LINES (\d+)-(\d+)%%\n/) { counter_original[(Regexp.last_match(1).to_i - 1)..(Regexp.last_match(2).to_i - 1)].join }
counter = counter.gsub(/^%%COMMENT (\d+)-(\d+)%%\n/) do
  counter_original[(Regexp.last_match(1).to_i - 1)..(Regexp.last_match(2).to_i - 1)].map { |line| line.strip.empty? ? "//\n" : "// #{line}" }.join
end
abort "a marker is left in the counter template" if counter.include?("%%")
File.write(File.join(stripped, "glass_counter.ts"), counter)
strip(File.join(stripped, "glass_counter.ts"), File.join(stripped, "glass_counter.js"))
counter = finish(File.read(File.join(stripped, "glass_counter.js")), nil)
counter = COUNTER_RENAMES.reduce(counter) { |done, (from, to)| done.gsub(from, to) }
COUNTER_JS_EDITS.each do |from, to|
  abort "glass_counter: edit not found:\n#{from}" unless counter.include?(from)

  counter = counter.sub(from) { to }
end
abort "glass_counter: an import is left" if counter.match?(/^import /)
abort "glass_counter: an original name is left" if counter.match?(/(?<![\w-])t-reel|(?<![\w-])--reel-cell|matchMedia\('\(prefers-reduced-motion: reduce\)'\)\.matches\)/)
File.write(File.join(OUT, "glass_counter.js"), counter)

# Every line a credit cites holds its port edit: a carry that moves one aborts here,
# and its number is read again from the new module.
CREDIT_LINES = {
  "engine" => { 2101 => "const reduced = motionPolicy() // (Port edit" },
  "runtime" => { 11 => "stepSpring, motionPolicy", 369 => "Poetry's scheme: its dark class", 372 => "return el.closest('.dark')",
                 376 => "hexToRgb(cssHex(hex)) // (Port edit", 461 => "motionPolicy() // (Port edit",
                 783 => "cssHex(getComputedStyle(v.canvas)" },
  "glass_gather" => { 42 => "surfaceColorOf, motionPolicy }", 520 => "if (motionPolicy().matches) return false // (Port edit" },
  "glass_wave_renderer" => { 555 => "(Port edit: not a parameter property", 558 => "this.canvas = canvas; this.alpha" },
  "glass_sweep" => { 98 => "surfaceColorOf, motionPolicy }", 1069 => "!motionPolicy().matches // (Port edit" }
}.freeze
CREDIT_LINES.each do |name, cited|
  lines = File.read(File.join(OUT, "#{name}.js")).lines
  cited.each do |number, words|
    abort "#{name}.js line #{number} does not hold its port edit (#{words})" unless lines[number - 1].to_s.include?(words)
  end
end

Dir[File.join(OUT, "*.js")].sort.each do |file|
  puts format("%-16s %6d lines %8d bytes", File.basename(file), File.read(file).lines.size, File.size(file))
end
