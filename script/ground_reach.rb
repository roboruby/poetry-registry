# frozen_string_literal: true

# What a change to the pilot host's copies of Poetry's files reaches in
# the catalog. poetry:install writes them into the host (Catalog::GROUND):
# Poetry's styles, the lines of the stylesheet entry that import them, the
# agent skills and AGENTS.md. Every demo is drawn with them, so the record
# keeps them as they were when each item was proven, the item's ground,
# under tmp/proof/ground, and this reads what changed in them since and
# names the items it can reach:
#
# - a stylesheet is read rule by rule, in order, so a rule added, removed,
#   changed or moved is a change. It reaches the items whose page names
#   what its selector needs: every class, id and data-slot value of it, or
#   one of its attributes when it names none of those. What sits inside
#   :not() needs nothing, and each choice an :is() or :where() offers is
#   read as a selector of its own;
# - keyframes, a custom property or its @property reach the rules that
#   use them, and the items whose page names them;
# - an @utility reaches the items whose page uses it, under any variant;
# - a class the stylesheet build reads from these files reaches the items
#   whose page names it, when the files as a whole gain or lose it: a
#   safelist line, and a word of a skill file or of AGENTS.md, since the
#   build reads every file of the host for class names. For the same
#   reason it reaches no item whose own files hold the word: the build
#   made its rule from those when the item was proven, and makes it now;
# - what cannot be read so reaches every item: a rule on what every page
#   has (:root, html, body, *), the theme's tokens, a custom variant, an
#   @import, the order of the layers, the entry's own lines, a file of a
#   kind not known here;
# - a skill file or AGENTS.md that gains or loses no class reaches none;
# - an item with no saved page is reached, when anything reaches pages.
#
# An item's page is its demo as script/export_demos saved it
# (tmp/demos/items/<name>/index.html), with what can name a class or an
# attribute on it as it runs: the item's own files, the controllers the
# page attaches and what those import, and the scripts every page runs.
# A script names what its strings and its words hold, not the files it
# imports: an import's specifier puts no name on the page that runs it.
# The reading errs toward proving more.
require_relative "catalog"
require "cgi"
require "strscan"

module GroundReach
  # Where the grounds are kept: a list of each one's files by stamp, and
  # each file once, by its digest, whichever grounds hold it.
  STORE = File.join(Catalog::ROOT, "tmp/proof/ground")
  DEMOS = File.join(Catalog::ROOT, "tmp/demos")
  STYLES = "app/assets/tailwind/poetry/"
  ENTRY = "app/assets/tailwind/application.css"
  SAFELIST = "app/assets/tailwind/poetry/safelist.txt"
  # A line of the entry that imports an item's stylesheet: poetry:add
  # writes it, and the item's stylesheet is part of what the item is
  # proven against (Catalog.renders).
  OWN_LINE = %r{/poetry/community/}
  # At-rules that only hold rules: the rules inside keep their selectors.
  GROUPING = %w[media supports container layer scope starting-style document variant].freeze
  # How many choices a selector is read into before any one name of it is
  # taken as enough.
  CHOICES = 64
  # How large a stretch of two stylesheets is held against each other
  # rule by rule; past it, every rule of the stretch counts as changed.
  STRETCH = 4_000_000
  # The words of a file the stylesheet build reads for class names.
  WORD = /[\s"'`]+/
  # A name: of an attribute, a data-slot value, an id, a custom property
  # or keyframes.
  NAME = /(?:--)?[A-Za-z][A-Za-z0-9-]*/
  # An attribute of a page that can hold a class, and its quoted value: the
  # class attribute, and a data attribute, which a script can take a class
  # from, short of those that wire controllers or name a part (WIRING).
  ATTRIBUTE = /\s(class|data-[^\s=<>"'\/]*)\s*=\s*(?:"([^"]*)"|'([^']*)')/
  WIRING = /\Adata-(?:slot|controller|action)\z|-(?:target|outlet)\z/
  # A script's strings and comments: only the strings can name a class.
  LITERAL = %r{"((?:[^"\\\n]|\\.)*)"|'((?:[^'\\\n]|\\.)*)'|`((?:[^`\\]|\\.)*)`|//[^\n]*|/\*.*?\*/}m
  # A script's import of another, by specifier.
  IMPORT = /(?:\bfrom\s*|\bimport\s*\(?\s*)["']([^"']+)["']/
  # A statement of a script that imports another, or passes on what
  # another exports: what comes before its specifier, and the specifier.
  STATEMENT = /((?:^|(?<=;))[ \t]*(?:(?:import|export)\b(?:[\w$*,\s]|\{[^{}"'`]*\})*?\bfrom|import)\s*)(?:"[^"\n]*"|'[^'\n]*')/
  # How many of the files the build reads for class names are told one by
  # one when they change.
  FILES_TOLD = 8
  # How the entries of a stylesheet are counted when they change.
  KINDS = { "rule" => "rule", "keyframes" => "@keyframes", "property" => "@property", "utility" => "@utility",
            "other" => "other at-rule" }.freeze
  # A data attribute a script reads or sets through the element's dataset.
  DATASET = /\bdataset(?:\.([A-Za-z_]\w*)|\[\s*["']([A-Za-z_]\w*)["']\s*\])/

  # One entry of a stylesheet: a style rule (its selectors, from the
  # outermost, and its own declarations), keyframes, an @property, an
  # @utility, or any other at-rule, with the at-rules that hold it.
  Entry = Struct.new(:kind, :name, :context, :selectors, :text) do
    def key = [ kind, name.to_s, context.join("\u0001"), selectors.join("\u0001"), text ].join("\u0000")
  end

  # What can name a class or a name on a page: sets of words and names.
  # For an item's page, also the words its own files hold as the
  # stylesheet build reads them (built_from).
  Index = Struct.new(:classes, :names, :held) do
    def class?(word) = classes.include?(word)

    def name?(word) = names.include?(word)

    def held?(word) = !held.nil? && held.include?(word)
  end

  module_function

  # The ground as it is now: each file's path and text, the entry without
  # the lines that import items' stylesheets.
  def now
    @now ||= Dir.glob([ "#{STYLES}*", ENTRY, "AGENTS.md", "{.claude,.agents}/skills/*/**/*" ], File::FNM_DOTMATCH, base: Catalog::ROOT)
                .select { _1.match?(Catalog::GROUND) && File.file?(File.join(Catalog::ROOT, _1)) }
                .sort.to_h { [ _1, text(_1, File.read(File.join(Catalog::ROOT, _1))) ] }
  end

  # The ground as it was at +revision+ in this repository: the files of
  # +files+ as committed then, and gone when they were not there; the
  # others as they are now.
  def at(revision, files)
    files.each_with_object(now.dup) do |path, ground|
      content, found = Open3.capture2("git", "show", "#{revision}:#{path}", chdir: Catalog::ROOT, err: File::NULL)
      found.success? ? ground[path] = text(path, content) : ground.delete(path)
    end
  end

  # What the record keeps of a ground file.
  def text(path, content) = path == ENTRY ? content.lines.grep_v(OWN_LINE).join : content

  # Forgets what was read, for a script that changes the ground as it runs.
  def forget
    @now = @changes = @held = @host_variants = nil
  end

  # A ground's stamp: a digest of its files.
  def stamp(ground = now) = Catalog.digest(ground.sort.map { |path, text| "#{path} #{Catalog.digest(text)}" }.join("\n"))[0, 16]

  # Keeps a ground under its stamp, and answers the stamp.
  def keep(ground = now)
    seal = stamp(ground)
    list = File.join(STORE, "#{seal}.json")
    return seal if File.file?(list)

    FileUtils.mkdir_p(File.join(STORE, "files"))
    files = ground.sort.to_h do |path, text|
      digest = Catalog.digest(text)
      kept = File.join(STORE, "files", digest)
      File.write(kept, text) unless File.file?(kept)
      [ path, digest ]
    end
    File.write(list, "#{JSON.pretty_generate(files)}\n")
    seal
  end

  # A kept ground by its stamp; nil when it is not kept.
  def kept(seal)
    list = File.join(STORE, "#{seal}.json")
    return unless File.file?(list)

    JSON.parse(File.read(list)).to_h { |path, digest| [ path, File.read(File.join(STORE, "files", digest)) ] }
  rescue Errno::ENOENT
    nil
  end

  # Deletes the grounds that no stamp of +stamps+ names, and the files
  # that none of the rest holds.
  def prune(stamps)
    Dir[File.join(STORE, "*.json")].reject { stamps.include?(File.basename(_1, ".json")) }.each { File.delete(_1) }
    held = Dir[File.join(STORE, "*.json")].flat_map { JSON.parse(File.read(_1)).values }.to_set
    Dir[File.join(STORE, "files", "*")].reject { held.include?(File.basename(_1)) }.each { File.delete(_1) }
  end

  # For each ground an item of +record+ was proven on that is not the one
  # the pilot host has now: the items of +record+ its change reaches, and
  # what was read. Returns [reached names, lines saying why, why by name].
  def reached(record)
    current = stamp
    names = []
    said = []
    why = {}
    record.reject { |_, entry| entry["ground"] == current }.group_by { |_, entry| entry["ground"] }.each do |seal, entries|
      held = entries.map(&:first)
      before = seal && kept(seal)
      unless before
        names.concat(held)
        reason = seal ? "the ground they were proven on is not kept" : "proven before the record kept the ground"
        held.each { why[_1] ||= reason }
        said << if seal
          "#{held.size} proven on a ground that is not kept (tmp/proof/ground/#{seal}.json): all of them are reached"
        else
          "#{held.size} proven before the record kept the host's copies of Poetry's files: all of them are reached " \
            "(script/prove --adopt-ground takes the copies as they are as what they were proven on)"
        end
        next
      end
      change = (@changes ||= {})[seal] ||= reach(before, now)
      hit = held.select { change[:why].key?(_1) }
      hit.each { why[_1] ||= change[:why][_1] }
      names.concat(hit)
      said << "#{held.size} proven on ground #{seal[0, 8]}: the host's copies of Poetry's files changed " \
              "(#{change[:told].join("; ")}); #{hit.size} of these items #{hit.size == 1 ? "is" : "are"} reached"
    end
    [ names.uniq.sort, said, why ]
  end

  # What the change from +before+ to +after+ (each a ground, path to
  # text) reaches: the reason each item of the catalog is reached for,
  # by name, and a line for each file that changed.
  def reach(before, after)
    paths = (before.keys | after.keys).sort.reject { before[_1] == after[_1] }
    every = []
    needs = []
    told = []
    sources = []
    sheets = []
    paths.each do |path|
      base = File.basename(path)
      if path == ENTRY then every << "#{base}: its own lines"
      elsif path == SAFELIST || path.end_with?(".md") then sources << path
      elsif path.start_with?(STYLES) && path.end_with?(".css") then sheets << path
      else every << "#{path}: a file of a kind not read here"
      end
    end
    told << "#{File.basename(ENTRY)}: its own lines" if paths.include?(ENTRY)
    sheet_needs(sheets, before, after, every, needs, told) if sheets.any?
    source_needs(sources, before, after, needs, told) if sources.any?
    told.concat((paths - [ ENTRY ] - sheets - sources).map { "#{_1}: not read here" })

    why = {}
    if every.any?
      Catalog.names.each { why[_1] = every.first }
    elsif needs.any?
      Catalog.names.each do |name|
        page = page(name)
        reason = page ? needs.find { |reason, test| test.(page) }&.first : "no saved page"
        why[name] = reason if reason
      end
    end
    { why: why, told: told, every: every }
  end

  # The needs of what changed in Poetry's stylesheets, rule by rule.
  def sheet_needs(sheets, before, after, every, needs, told)
    css = ->(ground) { ground.select { |path, _| path.start_with?(STYLES) && path.end_with?(".css") } }
    read = ->(ground) { css.(ground).to_h { |path, text| [ path, entries(text) ] } }
    old = read.(before)
    new = read.(after)
    queue = []
    sheets.each do |path|
      base = File.basename(path)
      a = old.fetch(path, [ [], [] ])
      b = new.fetch(path, [ [], [] ])
      every << "#{base}: the order of its layers" if a.last != b.last
      changed = differ(a.first, b.first)
      changed.each { react(_1, base, every, needs, queue) }
      # A rule changed in place is counted once, not as the one removed and the one added.
      once = changed.uniq { [ _1.kind, _1.name, _1.context, _1.selectors ] }
      kinds = once.map(&:kind).tally.map { |kind, count| "#{count} #{KINDS.fetch(kind)}#{"s" if count > 1 && kind == "rule"}" }
      told << "#{base}: #{kinds.empty? ? "nothing a page reads" : kinds.join(", ")} changed"
    end
    # Keyframes, a custom property and its @property reach what uses them,
    # in any of the files, as they were and as they are.
    all = [ old, new ].flat_map { |read| read.flat_map { |path, (list, _)| list.map { [ File.basename(path), _1 ] } } }
    seen = Set.new
    until queue.empty?
      name, base = queue.shift
      next unless seen.add?(name)

      pattern = /(?<![\w-])#{Regexp.escape(name)}(?![\w-])/
      all.each do |where, entry|
        react(entry, where, every, needs, queue, via: name) if entry.name != name && entry.text.match?(pattern)
      end
      needs << [ "#{base} #{name}", ->(page) { page.name?(name) } ]
    end
  end

  # What a changed entry of a stylesheet reaches: +needs+ gains how a page
  # is reached, +every+ why every page is, and +names+ the keyframes and
  # custom properties whose users are reached in turn.
  def react(entry, base, every, needs, names, via: nil)
    using = via ? " (uses #{via})" : ""
    case entry.kind
    when "rule"
      choices = entry.selectors.map { choices(_1) }.reduce { |all, more| product(all, more) }
      selector = entry.selectors.last.gsub(/\s+/, " ")[0, 80]
      if choices.any? { |statics, attributes| statics.empty? && attributes.empty? }
        every << "#{base} #{selector}#{using}: a rule on what every page has"
      else
        needs << [ "#{base} #{selector}#{using}", ->(page) { matches?(page, choices) } ]
      end
    when "keyframes", "property" then names << [ entry.name, base ]
    when "utility"
      name = entry.name
      needs << [ "#{base} @utility #{name}#{using}", ->(page) { utility?(page, name) } ]
    else every << "#{base} #{entry.name}#{using}"
    end
  end

  # The classes the build reads from the safelist and the skill files
  # that these gain or lose as a whole. One reaches the pages that name
  # it and whose own files do not hold it: the build read those files
  # when the page was proven and reads them now, so the rule for a word
  # they hold was made then and is made now, whatever these files say.
  def source_needs(sources, before, after, needs, told)
    variants = host_variants | [ before, after ].flat_map { |ground| ground.select { |path, _| path.end_with?(".css") }.values }
                                                .flat_map { variants_of(_1) }
    read = lambda do |ground|
      ground.select { |path, _| path == SAFELIST || path.end_with?(".md") }.to_h { |path, text| [ path, candidates(path, text, variants) ] }
    end
    old = read.(before)
    new = read.(after)
    was = old.values.reduce(Set.new, :|)
    is = new.values.reduce(Set.new, :|)
    counts = Hash.new(0)
    (was ^ is).sort.each do |word|
      gained = is.include?(word)
      path = sources.find { (gained ? new : old).fetch(_1, Set.new).include?(word) } || sources.first
      counts[path] += 1
      needs << [ "#{File.basename(path)} #{gained ? "gains" : "loses"} #{word}", ->(page) { page.class?(word) && !page.held?(word) } ]
    end
    # Each file on a line of its own while they are few; past that, the
    # safelist and then the others as one.
    counted, silent = sources.partition { counts[_1].positive? }
    many = ->(count) { "#{count} class#{"es" unless count == 1} gained or lost" }
    if sources.size > FILES_TOLD
      alone, others = counted.partition { _1 == SAFELIST }
      alone.each { told << "#{File.basename(_1)}: #{many.(counts[_1])}" }
      told << "#{others.size} other files: #{many.(others.sum { counts[_1] })}" if others.any?
      told << "#{silent.size} files: read by no page" if silent.any?
    else
      sources.each { told << "#{File.basename(_1)}: #{counts[_1].positive? ? many.(counts[_1]) : "read by no page"}" }
    end
  end

  # The variants a stylesheet makes. One that loads a plugin or a config
  # may make any: it is read as making poetry one.
  def variants_of(css)
    css.scan(/@custom-variant\s+([\w-]+)/).flatten + (css.match?(/@(?:plugin|config)\b/) ? [ "poetry" ] : [])
  end

  # The variants the host's own stylesheets make as they are now: the
  # entry's, Poetry's and each item's, which no ground holds.
  def host_variants
    @host_variants ||= Dir[File.join(Catalog::ROOT, "app/assets/tailwind/**/*.css")].flat_map { variants_of(File.read(_1)) }.to_set
  end

  # The words of a file the build reads for class names: each line of the
  # safelist; each word of another file, as written and without the marks
  # around it, that could be a class (class_word?).
  def candidates(path, text, variants = [])
    return text.lines.map(&:strip).reject(&:empty?).to_set if path == SAFELIST

    text.split(WORD).flat_map { [ _1, _1.sub(/[.,;:!?)\]*]+\z/, "").sub(/\A[(\[*]+/, "") ] }.select { class_word?(_1, variants) }.to_set
  end

  # Whether a word of a skill file could be a class the build makes: it
  # begins with a lowercase letter or a mark a class may begin with, and
  # outside its brackets it holds no capital, quote, bracket or double
  # dash (a controller's name) and ends in no dash or mark of prose. A
  # variant alone (data-open, aria-busy, *) is none, and nor is an item's
  # own name, which its stylesheet styles (Catalog: an item's classes
  # carry its name). A word wholly in brackets is a class only as a
  # property and its value ([mask-type:alpha]): [id], an attribute in
  # prose, is none. A word under poetry: (poetry:state-change) is the
  # name of an event Poetry's scripts send, and no class unless a
  # stylesheet of the ground makes poetry a variant (+variants+). A bare
  # word, with no dash, colon, slash or bracket, is the prose these files
  # are made of: it counts only when a build at hand makes a rule for it.
  def class_word?(word, variants = [])
    return false unless word.match?(/\A[!-]?[a-z@\[*]/)
    return false if word.match?(/\A\[[^\[\]]*\]\z/) && !word.match?(/\A\[[^\[\]:]+:[^\[\]]+\]\z/)
    return false if word.start_with?("poetry:") && !variants.include?("poetry")

    bare = word.gsub(/\[[^\[\]]*\]|\([^()]*\)/, "")
    return false if bare.match?(/[A-Z"'\[\]()]|--|[-,;.:]\z/) || bare.match?(/\A[!-]?(?:data-|aria-|\*)[^:]*\z/)
    @items ||= Catalog.names.to_set
    parts = word.split("-")
    return false if parts.each_index.any? { @items.include?(parts[0.._1].join("-")) }

    word.match?(%r{[-:/\[]}) || built.include?(word)
  end

  # The classes the stylesheet builds at hand make a rule for: the pilot
  # host's, and those the saved pages name.
  def built
    @built ||= Dir[File.join(Catalog::ROOT, "app/assets/builds/*.css"), File.join(DEMOS, "assets/*.css")].each_with_object(Set.new) do |file, all|
      File.read(file).scan(/\.((?:\\.|[\w-])+)/) { |(name)| all << unescape(name) }
    end
  end

  # A stylesheet's entries in order, and the order its layers come in.
  def entries(css)
    out = []
    layers = []
    walk(css.gsub(%r{/\*.*?\*/}m, " "), [], [], out, layers)
    [ out, layers.uniq ]
  end

  def walk(text, context, selectors, out, layers)
    items = split(text)
    own = items.select { |prelude, body| body.nil? && (!prelude.start_with?("@") || prelude.start_with?("@apply")) }.map(&:first)
    if own.any?
      out << if selectors.any? then Entry.new("rule", nil, context, selectors, own.join("; "))
      else Entry.new("other", "declarations outside a rule", context, [], own.join("; "))
      end
    end
    items.each do |prelude, body|
      at = prelude[/\A@([\w-]+)/, 1]
      if body.nil?
        next unless at && at != "apply"

        layers.concat(prelude.delete_prefix("@layer").split(",").map(&:strip)) if at == "layer"
        out << Entry.new("other", prelude, context, [], "")
      elsif at.nil? then walk(body, context, selectors + [ prelude ], out, layers)
      elsif GROUPING.include?(at)
        layers << prelude.delete_prefix("@layer").strip if at == "layer"
        walk(body, context + [ prelude ], selectors, out, layers)
      elsif at.end_with?("keyframes") then out << Entry.new("keyframes", prelude.split(/\s+/, 2).last, context, [], squeeze(body))
      elsif at == "property" then out << Entry.new("property", prelude.split(/\s+/, 2).last, context, [], squeeze(body))
      elsif at == "utility" then out << Entry.new("utility", prelude.split(/\s+/, 2).last, context, [], squeeze(body))
      else out << Entry.new("other", prelude, context, [], squeeze(body))
      end
    end
  end

  def squeeze(text) = text.gsub(/\s+/, " ").strip

  # A block's contents as [prelude, body] pairs: a statement or a
  # declaration has no body.
  def split(text)
    items = []
    depth = 0
    parens = 0
    quote = nil
    start = 0
    opened = nil
    index = 0
    while index < text.size
      char = text[index]
      if quote
        if char == "\\" then index += 1
        elsif char == quote then quote = nil
        end
      elsif char == '"' || char == "'" then quote = char
      elsif char == "\\" then index += 1
      elsif char == "(" then parens += 1
      elsif char == ")" then parens -= 1 if parens.positive?
      elsif char == "{"
        opened = index if depth.zero?
        depth += 1
      elsif char == "}" && depth.positive?
        depth -= 1
        if depth.zero?
          items << [ squeeze(text[start...opened]), text[(opened + 1)...index] ]
          start = index + 1
        end
      elsif char == ";" && depth.zero? && parens.zero?
        items << [ squeeze(text[start...index]), nil ]
        start = index + 1
      end
      index += 1
    end
    items << [ squeeze(text[start..]), nil ]
    items.reject { |prelude, body| prelude.empty? && body.nil? }
  end

  # The entries of +before+ and +after+ that are not in both, in the same
  # order: the rules added, removed, changed or moved.
  def differ(before, after)
    a = before.map(&:key)
    b = after.map(&:key)
    head = 0
    head += 1 while head < a.size && head < b.size && a[head] == b[head]
    tail = 0
    tail += 1 while tail < a.size - head && tail < b.size - head && a[a.size - 1 - tail] == b[b.size - 1 - tail]
    from = (head...(a.size - tail)).to_a
    to = (head...(b.size - tail)).to_a
    return from.map { before[_1] } + to.map { after[_1] } if from.size * to.size > STRETCH

    # The longest run the two have in common, in order.
    table = Array.new(from.size + 1) { Array.new(to.size + 1, 0) }
    from.each_index.reverse_each do |i|
      to.each_index.reverse_each do |j|
        table[i][j] = a[from[i]] == b[to[j]] ? table[i + 1][j + 1] + 1 : [ table[i + 1][j], table[i][j + 1] ].max
      end
    end
    kept_a = Set.new
    kept_b = Set.new
    i = j = 0
    while i < from.size && j < to.size
      if a[from[i]] == b[to[j]]
        kept_a << from[i]
        kept_b << to[j]
        i += 1
        j += 1
      elsif table[i + 1][j] >= table[i][j + 1] then i += 1
      else j += 1
      end
    end
    from.reject { kept_a.include?(_1) }.map { before[_1] } + to.reject { kept_b.include?(_1) }.map { after[_1] }
  end

  # What a selector list needs of a page, as choices: each one the
  # classes, ids and data-slot values that must all be named, and the
  # attributes of which one must be when it names none of those. A choice
  # with neither is met by every page.
  def choices(list)
    parts(list).flat_map { read(_1) }
  end

  # A selector list's selectors.
  def parts(list)
    out = []
    depth = 0
    quote = nil
    start = 0
    list.each_char.with_index do |char, index|
      if quote then quote = nil if char == quote
      elsif char == '"' || char == "'" then quote = char
      elsif "([".include?(char) then depth += 1
      elsif ")]".include?(char) then depth -= 1
      elsif char == "," && depth.zero?
        out << list[start...index]
        start = index + 1
      end
    end
    out << list[start..]
    out.map(&:strip).reject(&:empty?)
  end

  # One selector's choices.
  def read(selector)
    scan = StringScanner.new(selector)
    found = [ [ Set.new, Set.new ] ]
    until scan.eos?
      if scan.skip(/\s+|[>+~|*&]/) then next
      elsif scan.scan(/\.((?:\\[0-9a-fA-F]{1,6}\s?|\\.|[\w-]|[^\x00-\x7f])+)/)
        found.each { _1.first << [ :class, unescape(scan[1]) ] }
      elsif scan.scan(/#((?:\\[0-9a-fA-F]{1,6}\s?|\\.|[\w-]|[^\x00-\x7f])+)/)
        found.each { _1.first << [ :name, unescape(scan[1]) ] }
      elsif scan.scan(/\[((?:"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|[^\]"'])*)\]/)
        token = attribute(scan[1]) or return [ [ Set.new, Set.new ] ]
        found.each { token.first == :attribute ? _1.last << token : _1.first << token }
      elsif scan.scan(/::?(-?[\w-]+)/)
        name = scan[1].downcase
        argument = scan.peek(1) == "(" ? balanced(scan) : nil
        next if argument.nil? || name == "not"
        return [ [ Set.new, Set.new ] ] if %w[host host-context slotted part].include?(name)
        next unless %w[is where matches any -webkit-any -moz-any has].include?(name)

        found = product(found, choices(argument))
      elsif scan.skip(/(?:\\.|[\w-])+/) then next
      else return [ [ Set.new, Set.new ] ]
      end
    end
    found.map { |statics, attributes| [ statics, statics.empty? ? attributes : Set.new ] }
  end

  # What an attribute selector names: a data-slot value or a class it is
  # held to word for word, or else the attribute.
  def attribute(inside)
    match = inside.match(/\A\s*(?:[\w-]*\|)?([\w-]+)\s*(?:([~|^$*]?=)\s*("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|[^\s]+)\s*[iIsS]?\s*)?\z/) or return
    name, operator, value = match.captures
    value = value && unescape(value.sub(/\A(["'])(.*)\1\z/m, '\2'))
    return [ :name, value ] if name == "data-slot" && %w[= ~=].include?(operator)
    return [ :class, value ] if name == "class" && operator == "~="

    [ :attribute, name.downcase ]
  end

  # The text of a pseudo-class's argument, its parentheses read.
  def balanced(scan)
    depth = 0
    start = scan.pos + 1
    until scan.eos?
      char = scan.getch
      depth += 1 if char == "("
      depth -= 1 if char == ")"
      return scan.string[start...(scan.pos - 1)] if depth.zero?
    end
    scan.string[start..]
  end

  def unescape(text)
    text.gsub(/\\([0-9a-fA-F]{1,6})\s?|\\(.)/m) { $1 ? [ $1.hex ].pack("U") : $2 }
  end

  # Every choice of +a+ with every choice of +b+; past CHOICES, one choice
  # for each name of either, which a page meets more often.
  def product(a, b)
    all = a.product(b).map { |(s1, a1), (s2, a2)| [ s1 | s2, a1 | a2 ] }
    return all if all.size <= CHOICES

    statics = all.flat_map { _1.first.to_a }.uniq
    attributes = all.flat_map { _1.last.to_a }.uniq
    return [ [ Set.new, Set.new ] ] if statics.empty? && attributes.empty?

    statics.map { [ Set[_1], Set.new ] } + attributes.map { [ Set.new, Set[_1] ] }
  end

  def matches?(page, choices)
    choices.any? do |statics, attributes|
      if statics.any? then statics.all? { |kind, word| kind == :class ? page.class?(word) : page.name?(word) }
      else attributes.all? { |_, word| page.name?(word) }
      end
    end
  end

  # Whether a page uses an @utility, under any variant: a class whose
  # last part, past its variants and its important mark, is the utility
  # or, for one that takes a value (name-*), begins with its name.
  def utility?(page, name)
    stem = name.delete_suffix("*")
    page.classes.any? do |word|
      base = word.delete_prefix("!").delete_suffix("!")
      base = base[(last_colon(base) + 1)..] if last_colon(base)
      base = base.delete_prefix("-")
      name.end_with?("*") ? base.start_with?(stem) : (base == name || base.start_with?("#{name}/"))
    end
  end

  # Where a class's variants end: its last colon outside brackets.
  def last_colon(word)
    depth = 0
    at = nil
    word.each_char.with_index do |char, index|
      depth += 1 if "[(".include?(char)
      depth -= 1 if "])".include?(char)
      at = index if char == ":" && depth.zero?
    end
    at
  end

  # An item's page and what can name a class or a name on it as it runs;
  # nil when it has no saved page.
  def page(name)
    file = File.join(DEMOS, "items", name, "index.html")
    return unless File.file?(file)

    html = File.read(file)
    map = importmap(html)
    html = html.sub(%r{<script type="importmap".*?</script>}m, "")
    classes = Set.new
    names = Set.new
    html.scan(ATTRIBUTE) { |attribute, double, single| classes.merge(CGI.unescapeHTML(double || single).split) unless attribute.match?(WIRING) }
    html.scan(%r{<script\b[^>]*>(.*?)</script>}m) { |(script)| words(script, classes, names) }
    names.merge(html.scan(NAME))
    own = Catalog.files(name).map { File.join(Catalog::ROOT, _1) } +
          [ File.join(Catalog::ROOT, "#{STYLES}community/#{name}.css"), File.join(Catalog::ITEMS, name, "demo.html.erb") ]
    own.select { File.file?(_1) }.each { words(File.read(_1), classes, names) }
    attached = html.scan(/data-controller="([^"]*)"/).flatten.flat_map(&:split).uniq.filter_map { map[specifier(_1)] }
    shared = [ global(map), *attached.map { script(_1, map) } ]
    Index.new(Joined.new([ classes, *shared.map(&:classes) ]), Joined.new([ names, *shared.map(&:names) ]), built_from(name))
  end

  # The words the stylesheet build reads from an item's own files, as it
  # reads every file of the host that is no stylesheet: the item's files
  # and its demo, and those of the items it builds on or shows. They are
  # part of what the item was proven against (Catalog.renders), so they
  # are as they were then. Only a word that stands between spaces or
  # quotes counts: one the build is sure to read as written. A word in a
  # Ruby file's comment counts too, though the build leaves a Ruby
  # comment out: the host's built copy of each item (public/r), which the
  # build reads as it reads any file, holds the item's files whole, their
  # comments with them, so the rule is made from there. That stands while
  # public/r is built and the build is not told to pass it by.
  def built_from(name)
    below = Set.new
    queue = [ name ]
    while (item = queue.shift)
      queue.concat(Catalog.needs(item)) if below.add?(item)
    end
    Joined.new(below.map do |item|
      (@held ||= {})[item] ||= begin
        files = Catalog.files(item).map { File.join(Catalog::ROOT, _1) } + [ File.join(Catalog::ITEMS, item, "demo.html.erb") ]
        files.select { File.file?(_1) && !_1.end_with?(".css") }.flat_map { File.read(_1).split(WORD) }.to_set
      end
    end)
  end

  # Several sets read as one.
  Joined = Struct.new(:sets) do
    def include?(word) = sets.any? { _1.include?(word) }

    def any?(&) = sets.any? { _1.any?(&) }
  end

  # The words of a script, or of another of an item's files: those of its
  # strings, and so of a template's quoted attributes, can be classes, and
  # every name in it, with the data attributes a dataset reaches, can be
  # a name. The specifier of an import statement is none: it names the
  # file the script loads (@poetry/motion/dock_controller), and puts no
  # name (dock) on the page that runs the statement. What the file itself
  # holds is read where it is loaded: a controller's with the pages that
  # attach it, the rest with the script that imports it.
  def words(script, classes, names)
    script.scan(LITERAL) do |double, single, template|
      text = double || single || template or next
      text.split.each { |word| classes << word << word.delete_prefix(".").delete_suffix(",") }
    end
    names.merge(script.gsub(STATEMENT) { $1 }.scan(NAME))
    script.scan(DATASET) { |dotted, quoted| names << "data-#{(dotted || quoted).gsub(/([A-Z])/) { "-#{$1.downcase}" }}" }
  end

  # The page's import map: specifier to the saved file.
  def importmap(html)
    json = html[%r{<script type="importmap"[^>]*>(.*?)</script>}m, 1] or return {}
    (@maps ||= {})[json] ||= JSON.parse(json).fetch("imports", {}).transform_values { File.join(DEMOS, _1) }
  rescue JSON::ParserError
    {}
  end

  # The specifier a controller's identifier is loaded by: poetry--core--x
  # from @poetry/controllers, poetry--<gem>--x from @poetry/<gem>, and the
  # host's own from controllers/.
  def specifier(identifier)
    parts = identifier.split("--").map { _1.tr("-", "_") }
    if parts.first == "poetry" && parts.size == 3
      "@poetry/#{parts[1] == "core" ? "controllers" : parts[1]}/#{parts[2]}_controller"
    else
      "controllers/#{parts.join("/")}_controller"
    end
  end

  # A saved script and what it imports, through any chain, read as one;
  # a controller another imports is left to the pages that attach it.
  def script(file, map)
    (@scripts ||= {})[file] ||= begin
      classes = Set.new
      names = Set.new
      queue = [ file ]
      seen = Set.new
      while (path = queue.shift)
        next unless seen.add?(path) && File.file?(path)

        text = File.read(path)
        words(text, classes, names)
        text.scan(IMPORT).flatten.each do |spec|
          next if spec.end_with?("_controller")

          target = spec.start_with?(".") ? File.expand_path(spec, File.dirname(path)) : map[spec]
          queue << target if target
        end
      end
      Index.new(classes, names)
    end
  end

  # The scripts every page runs: the application's, and what it imports
  # short of the controllers, which the pages that attach them answer for.
  def global(map)
    (@globals ||= {})[map.object_id] ||= map["application"] ? script(map["application"], map) : Index.new(Set.new, Set.new)
  end
end
