# frozen_string_literal: true

# What a change in Poetry reaches in the catalog. The record says which
# Poetry each item was proven on; when Poetry has moved since, this reads
# what changed in its checkout and names the items it can reach:
#
# - a component's own files reach that component;
# - its entry in a gem's component registry reaches that component;
# - a file beside the components (app/components/poetry/ui/menus.rb) or
#   in a gem's library (lib/poetry/charts/geometry/line.rb) reaches the
#   components that name it (Menus, Geometry), and what names those in
#   the same gem's library; poetry-core's library reaches everything;
# - a script reaches the controllers that import it, the components that
#   attach those controllers, and the items whose own scripts import it;
# - a component reaches the components that render it, by helper or class;
# - what a page stands on whole (styles, the engine, the gem's entry
#   file, a helper, the controllers' index) reaches every item;
# - what only poetry:check reads (the check itself, poetry-ui's catalog
#   of it and its task, the contracts poetry-ui's helpers declare and the
#   registry's helpers section made from them) reaches no page: the items
#   it would otherwise reach owe poetry:check again, and nothing more;
#   so does the registry's list of internals, which the check flags a
#   host for naming;
# - a change to a Ruby file's comments alone, or to a controllers
#   manifest's prose alone (its doc and method_docs), reaches none;
# - the text poetry-core writes (llms.txt, the agent skills) reaches no
#   page: a skill file reaches one only once poetry:install writes it
#   into the host, and the host's copies are read on their own
#   (script/ground_reach.rb);
# - the generators reach no page either: what they write into the pilot
#   host is read on its own as well, and whether an item still installs
#   is --install's question, which installing answers the same way for
#   every item, so a few installed from nothing answer it for all;
# - tests, docs, tasks and gems the pilot host does not load reach none.
#
# An item is reached when its files, its demo or its probe use a reached
# component, by helper or by class, or name what changed; the items that
# build on it or show it come with it. A name is matched as a word, so the
# reading errs toward proving more.
require_relative "catalog"

module PoetryReach
  module_function

  # The gems the pilot host loads (Gemfile), and the umbrella gem itself.
  def loaded
    @loaded ||= File.read(File.join(Catalog::ROOT, "Gemfile")).scan(/\bpoetry-[a-z_]+\b/).uniq
  end

  # A gem's files that no host loads.
  QUIET = %r{\A(test|docs?|rakelib|bin|exe|spec|tmp)/|\A[^/]+\.(md|txt)\z|\A(Gemfile|Gemfile\.lock|Rakefile|\.[^/]+)\z|/\.keep\z}
  # A gem's library files that load with the gem whatever a host renders.
  BOOT = %r{\Alib/poetry(?:-[a-z_]+)?(?:/[a-z_]+)?\.rb\z|\Alib/.+/(engine|railtie)\.rb\z}
  # The generators: they write a host and draw no page.
  INSTALLING = %r{\Alib/generators/}
  # The text poetry-core writes for agents and readers, by gem: no page
  # draws with it.
  TEXT = { "poetry-core" => %r{\Alib/poetry/core/(llms|skill)_text\.rb\z} }.freeze
  # A controllers manifest, and the prose in each of its entries.
  MANIFEST = "config/controllers_manifest.json"
  PROSE = %w[doc method_docs].freeze
  # A comment Ruby reads: the magic comments, which change what a file does.
  MAGIC = /\A#.*\b(frozen_string_literal|encoding|coding|shareable_constant_value|warn_indent|warn_past_scope)\s*:/i
  # What only poetry:check reads, by gem: the check, and poetry-ui's
  # catalog of it and the task that runs it. No page loads them.
  CHECKED = {
    "poetry-core" => %r{\Alib/poetry/core/check(?:/.+)?\.rb\z},
    "poetry-ui" => %r{\Alib/poetry/ui/check_catalog\.rb\z|\Alib/tasks/poetry/check\.rake\z}
  }.freeze
  # The helpers whose declared contracts become the registry's helpers
  # section, and the constants that hold them: read when the registry is
  # made, never when a page is drawn.
  CONTRACTS = %w[poetry-ui app/helpers/poetry/ui/components_helper.rb].freeze
  CONTRACT_CONSTANTS = %i[HELPER_CONTRACTS IDENTITY_FREE_HELPERS].freeze

  def git(*arguments) = Open3.capture2("git", "-C", Catalog::POETRY_ROOT, *arguments, err: File::NULL)

  # For each Poetry an item of the record was proven on that is not the
  # one the pilot host runs now: the items of +record+ it reaches, and
  # what was read. Returns [reached names, lines saying why].
  def reached(record)
    now = Catalog.poetry
    groups = record.select { |_, entry| entry["poetry"] != now }.group_by { |_, entry| entry["poetry"].to_s }
    names = []
    said = []
    checking = []
    groups.each do |stamp, entries|
      held = entries.map(&:first)
      change = change_since(stamp)
      if change[:shared].any?
        names.concat(held)
        said << "#{held.size} proven on #{stamp}: Poetry changed what every item stands on (#{short(change[:shared])})"
        next
      end
      hit = items_reached(change) & held
      names.concat(hit)
      line = if change[:told].empty?
        "#{held.size} proven on #{stamp}: nothing a page draws with changed"
      else
        "#{held.size} proven on #{stamp}: Poetry changed #{change[:told].join(", ")}; " \
          "with what uses and renders them, #{change[:components].size} components; #{hit.size} of these items use them"
      end
      if change[:checked].any?
        owed = held - hit
        checking.concat(owed)
        line += "; what else changed only poetry:check reads (#{short(change[:checked].map { File.basename(_1) })}), " \
                "so #{owed.size} owe a check"
      end
      if change[:quiet].any?
        line += "; #{change[:quiet].size} changed in comments, prose or the text written for agents alone, " \
                "which no page draws with (#{short(change[:quiet].map { File.basename(_1) })})"
      end
      if change[:installing].any?
        line += "; the generators changed (#{short(change[:installing].map { File.basename(_1) })}), " \
                "which draw no page: --install with a run installs its items from nothing"
      end
      said << line
    end
    [ names.uniq.sort, said, (checking - names).uniq.sort ]
  end

  def short(list) = list.size > 8 ? "#{list.first(8).join(", ")} and #{list.size - 8} more" : list.join(", ")

  # What changed in Poetry's checkout since the commit +stamp+ names,
  # work not committed included: the components reached, the scripts
  # reached, the names an item may use directly, the files that reach
  # every item, and the files only poetry:check reads.
  def change_since(stamp)
    (@changes ||= {})[stamp] ||= begin
      base = stamp.split("+").first
      if stamp.start_with?("gems-") || !git("cat-file", "-e", "#{base}^{commit}").last.success?
        { components: Set.new, scripts: Set.new, names: [], shared: [ "#{stamp} is not a commit of the checkout" ], told: [], checked: [],
          quiet: [], installing: [] }
      else
        files = git("diff", "--name-only", base).first.lines.map(&:strip) +
                git("ls-files", "--others", "--exclude-standard").first.lines.map(&:strip)
        classify(files.uniq, base)
      end
    end
  end

  def classify(files, base)
    components = Set.new
    names = []
    scripts = []
    shared = []
    checked = []
    quiet = []
    installing = []
    files.each do |file|
      if file == "poetry.gemspec" || file.start_with?("lib/")
        shared << file
        next
      end
      match = file.match(%r{\Agems/([^/]+)/(.+)\z}) or next
      gem, rest = match.captures
      next unless loaded.include?(gem) && !rest.match?(QUIET)

      if TEXT[gem]&.match?(rest) || (rest.end_with?(".rb") && comments_only?(file, base)) ||
         (rest == MANIFEST && prose_only?(file, base))
        quiet << file
        next
      end
      if rest.match?(INSTALLING)
        installing << file
        next
      end
      if CHECKED[gem]&.match?(rest) || ([ gem, rest ] == CONTRACTS && contracts_only?(file, base))
        checked << file
        next
      end
      case rest
      when %r{\Aapp/components/poetry/[a-z_]+/([a-z0-9_]+)/} then components << "#{gem}/#{$1.tr("_", "-")}"
      when %r{\Aapp/components/poetry/[a-z_]+/([a-z0-9_]+)\.rb\z} then names << [ gem, camel($1) ]
      when "config/component_registry.yml"
        entries, checks = registry_changes(gem, base)
        if entries
          components.merge(entries)
          checked << file if checks
        else
          shared << file
        end
      when %r{\Aapp/javascript/.+\.js\z} then scripts << File.join(Catalog::POETRY_ROOT, file)
      when %r{\Alib/.+\.rb\z}
        if rest.match?(BOOT) || gem == "poetry-core" then shared << file
        else names << [ gem, camel(rest.sub(%r{\Alib/poetry/[a-z_]+/}, "").split("/").first.delete_suffix(".rb")) ]
        end
      else shared << file
      end
    end
    told = []
    told << "#{components.size} components (#{short(components.to_a.sort.map { _1.delete_prefix("poetry-") })})" if components.any?
    told << "#{names.uniq.size} names in its libraries (#{short(names.uniq.map(&:last))})" if names.any?
    told << "#{scripts.size} scripts (#{short(scripts.map { File.basename(_1) })})" if scripts.any?
    reach_names(names, components)
    reached_scripts, script_shared = reach_scripts(scripts)
    components.merge(attached(reached_scripts))
    shared.concat(script_shared)
    { components: compose(components), scripts: reached_scripts, names: names.uniq, shared: shared, told: told, checked: checked,
      quiet: quiet, installing: installing }
  end

  # A file as it was at +base+ and as it is, or nil when it is new or gone.
  def both(file, base)
    old, found = git("show", "#{base}:#{file}")
    now = File.join(Catalog::POETRY_ROOT, file)
    [ old, File.read(now) ] if found.success? && File.file?(now)
  end

  # Whether a Ruby file changed in its comments alone since +base+; a
  # magic comment counts as code.
  def comments_only?(file, base)
    old, now = both(file, base)
    !old.nil? && code(old) == code(now) && code(old).first != :unparsed
  end

  # Whether a controllers manifest changed in its entries' prose alone
  # since +base+.
  def prose_only?(file, base)
    old, now = both(file, base)
    return false if old.nil?

    bare = ->(text) { JSON.parse(text).transform_values { _1.is_a?(Hash) ? _1.except(*PROSE) : _1 } }
    bare.(old) == bare.(now)
  rescue JSON::ParserError
    false
  end

  # Whether the helpers file changed only in its declared contracts since
  # +base+, its comments aside.
  def contracts_only?(file, base)
    old, now = both(file, base)
    !old.nil? && code(old, CONTRACT_CONSTANTS) == code(now, CONTRACT_CONSTANTS)
  end

  # A Ruby source's tokens with its comments, the magic ones aside, and
  # the constants +constants+ names left out; the source itself when it
  # does not parse.
  def code(source, constants = [])
    require "prism"
    result = Prism.parse(source)
    return [ :unparsed, source ] if result.failure?

    cut = []
    queue = [ result.value ]
    while (node = queue.shift)
      if node.is_a?(Prism::ConstantWriteNode) && constants.include?(node.name)
        cut << (node.location.start_offset...node.location.end_offset)
      else
        queue.concat(node.compact_child_nodes)
      end
    end
    tokens = Prism.lex(source).value.map(&:first).reject do |token|
      %i[EMBDOC_BEGIN EMBDOC_LINE EMBDOC_END IGNORED_NEWLINE].include?(token.type) ||
        (token.type == :COMMENT && !token.value.match?(MAGIC)) ||
        cut.any? { _1.cover?(token.location.start_offset) }
    end
    tokens.map { [ _1.type, _1.value ] }.chunk_while { |a, b| a.first == :NEWLINE && b.first == :NEWLINE }.map(&:first)
  end

  def camel(word) = word.split("_").map(&:capitalize).join

  # A gem's component registry as it was and as it is: the components
  # whose entries differ, and whether its helpers section or its list of
  # internals did (which only poetry:check reads). nil when more than
  # those changed, which is read as reaching everything.
  def registry_changes(gem, base)
    file = "gems/#{gem}/config/component_registry.yml"
    old = YAML.safe_load(git("show", "#{base}:#{file}").first.to_s) || {}
    new = YAML.safe_load_file(File.join(Catalog::POETRY_ROOT, file)) || {}
    checks = %w[helpers internals]
    read = %w[components blocks] + checks
    return nil if old.except(*read) != new.except(*read)

    before, after = old.fetch("components", {}) || {}, new.fetch("components", {}) || {}
    entries = (before.keys | after.keys).reject { before[_1] == after[_1] }.map { "#{gem}/#{_1.split("/")[2].to_s.tr("_", "-")}" }
    [ entries, checks.any? { old[_1] != new[_1] } ]
  end

  # Every component of the loaded gems: its key and the text of its files.
  def sources
    @sources ||= loaded.flat_map do |gem|
      Dir[File.join(Catalog::POETRY_ROOT, "gems", gem, "app/components/poetry/*/*/")].map do |dir|
        text = Dir[File.join(dir, "**/*")].select { File.file?(_1) }.sort.map { File.read(_1) }.join("\n")
        [ "#{gem}/#{File.basename(dir).tr("_", "-")}", gem, text ]
      end
    end
  end

  # The library files of the loaded gems, by the name they are reached by.
  def library
    @library ||= loaded.flat_map do |gem|
      root = File.join(Catalog::POETRY_ROOT, "gems", gem)
      Dir[File.join(root, "lib/poetry/*/**/*.rb")].map do |file|
        [ gem, camel(file.delete_prefix("#{root}/").sub(%r{\Alib/poetry/[a-z_]+/}, "").split("/").first.delete_suffix(".rb")), File.read(file) ]
      end
    end
  end

  def namespace(gem) = "Poetry::#{camel(gem.delete_prefix("poetry-"))}"

  # A name reaches the components that use it, in its own gem as a word
  # and in another gem by its full name, and the library files of its own
  # gem that use it, whose names are reached in turn. A library file of
  # another gem that uses it is not followed: what crosses gems is
  # tooling (a check reading an audit), and poetry-core, which every
  # component stands on, reaches everything when it changes.
  def reach_names(names, components)
    queue = names.uniq
    seen = Set.new
    until queue.empty?
      gem, name = queue.shift
      next unless seen.add?([ gem, name ])

      full = /\b#{Regexp.escape("#{namespace(gem)}::#{name}")}\b/
      word = /\b#{Regexp.escape(name)}\b/
      used = ->(owner, text) { owner == gem ? text.match?(word) : text.match?(full) }
      sources.each { |key, owner, text| components << key if used.(owner, text) }
      library.each { |owner, area, text| queue << [ owner, area ] if owner == gem && area != name && text.match?(word) }
      names << [ gem, name ]
    end
    names.uniq!
  end

  # The scripts of the loaded gems and what each imports, by path.
  def imports
    @imports ||= loaded.flat_map { Dir[File.join(Catalog::POETRY_ROOT, "gems", _1, "app/javascript/**/*.js")] }.to_h do |file|
      [ file, File.read(file).scan(/(?:from\s*|import\s*\(?\s*)["']([^"']+)["']/).flatten.filter_map { resolve(_1, file) } ]
    end
  end

  # Where a specifier lands: @poetry/controllers is poetry-core's tree,
  # @poetry/<name> the tree of that name in whichever gem holds it.
  def resolve(specifier, from)
    if specifier.start_with?(".")
      found = File.expand_path(specifier, File.dirname(from))
      return [ found, "#{found}.js", File.join(found, "index.js") ].find { File.file?(_1) }
    end
    match = specifier.match(%r{\A@poetry/([a-z_-]+)(?:/(.+))?\z}) or return
    tree = match[1] == "controllers" ? "core" : match[1]
    loaded.each do |gem|
      file = File.join(Catalog::POETRY_ROOT, "gems", gem, "app/javascript/poetry", tree, "#{match[2] || "index"}.js")
      return file if File.file?(file)
    end
    nil
  end

  # The scripts a change reaches: each changed script and every script
  # that imports one, through any chain. A tree's index loads every
  # controller and installs its helpers on every page: a change to it, or
  # to a helper it imports, reaches everything.
  def reach_scripts(changed)
    importers = Hash.new { |hash, key| hash[key] = [] }
    imports.each { |file, targets| targets.each { importers[_1] << file } }
    reached = Set.new
    shared = []
    queue = changed.dup
    until queue.empty?
      file = queue.shift
      next unless reached.add?(file)

      if File.basename(file) == "index.js"
        shared << file.delete_prefix("#{Catalog::POETRY_ROOT}/") if changed.include?(file)
        next
      end
      importers[file].each do |importer|
        if File.basename(importer) == "index.js" && !File.basename(file).end_with?("_controller.js")
          shared << "#{file.delete_prefix("#{Catalog::POETRY_ROOT}/")} (loaded on every page)"
        end
        queue << importer
      end
    end
    [ reached, shared.uniq ]
  end

  # The components that attach a reached controller.
  def attached(scripts)
    controllers = scripts.filter_map { File.basename(_1)[/\A(.+)_controller\.js\z/, 1] }
    return [] if controllers.empty?

    pattern = /\bcontroller[\s(]*:(#{controllers.map { Regexp.escape(_1) }.join("|")})\b/
    sources.filter_map { |key, _, text| key if text.match?(pattern) }
  end

  # Helpers and classes of the host's Poetry, by component.
  def calls
    @calls ||= begin
      facts = Catalog.host_facts
      by = Hash.new { |hash, key| hash[key] = [] }
      facts["helpers"].each { |helper, (gem, component)| by["#{gem}/#{component}"] << /\b#{Regexp.escape(helper)}\b/ }
      facts["classes"].each { |klass, (gem, component)| by["#{gem}/#{component}"] << /\b#{Regexp.escape(klass)}\b/ }
      by
    end
  end

  # The reached components and every component that renders one, by
  # helper, by class or, in its own gem, by its short class name.
  def compose(components)
    reached = Set.new(components)
    loop do
      grown = sources.filter_map do |key, gem, text|
        next if reached.include?(key)

        key if reached.any? do |target|
          tgem, tname = target.split("/", 2)
          calls[target].any? { text.match?(_1) } || (tgem == gem && text.match?(/\b#{camel(tname.tr("-", "_"))}::Component\b/))
        end
      end
      break if grown.empty?

      reached.merge(grown)
    end
    reached
  end

  # The items a change reaches, and those that build on them or show them.
  def items_reached(change)
    patterns = change[:components].flat_map { calls[_1] }
    patterns += change[:names].map { |gem, name| /\b#{Regexp.escape("#{namespace(gem)}::#{name}")}\b/ }
    direct = Catalog.names.select do |name|
      files = Catalog.files(name).map { File.join(Catalog::ROOT, _1) } +
              [ File.join(Catalog::ITEMS, name, "demo.html.erb"), File.join(Catalog::ITEMS, name, "probe.rb") ]
      texts = files.select { File.file?(_1) }.map { [ _1, File.read(_1) ] }
      texts.any? do |file, text|
        patterns.any? { text.match?(_1) } ||
          (file.end_with?(".js") && text.scan(/(?:from\s*|import\s*\(?\s*)["'](@poetry\/[^"']+)["']/).flatten.any? { change[:scripts].include?(resolve(_1, file)) })
      end
    end
    Catalog.affected(direct)
  end
end
