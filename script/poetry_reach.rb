# frozen_string_literal: true

# What a change in Poetry reaches in the catalog. The record says which
# Poetry each item was proven on; when Poetry has moved since, this reads
# what changed in its checkout and names the items it can reach:
#
# - a component's own files reach that component;
# - its entry in a gem's component registry, and its line in the gem's
#   descriptions, reach that component;
# - a file beside the components (app/components/poetry/ui/menus.rb) or
#   in a gem's library (lib/poetry/charts/geometry/line.rb) reaches the
#   components that name it (Menus, Geometry), and what names those in
#   the same gem's library; poetry-core's library, and the base its
#   components share, reach everything;
# - a script reaches the controllers that import it, the components that
#   attach those controllers, and the items whose own scripts import it
#   or whose own files attach them;
# - a controller a tree's index gains or loses (the lines that import
#   it, pass it on and name it) and an entry of a controllers manifest,
#   its prose aside, reach what attaches that controller, as its script
#   does;
# - a component reaches the components that render it, by helper or class;
# - a view helper of a gem's components (components_helper.rb, read
#   method by method) reaches the helpers, the components, the library
#   files and the items that call it;
# - a translation (config/locales, read key by key) reaches the
#   components, the library files and the items that name its group
#   (poetry.dialog);
# - a stylesheet a gem serves (app/assets) reaches the pages that load
#   it. Where every item has a saved page (tmp/demos) and none loads it,
#   that is no page: a demo is drawn with the host's copies, which
#   poetry:install writes and which are read on their own
#   (script/ground_reach.rb);
# - what a page stands on whole (the engine, the gem's entry file, the
#   rest of a helpers file or of a controllers' index, a file of a kind
#   not read here) reaches every item;
# - what only poetry:check reads (the check itself, poetry-ui's catalog
#   of it, the contracts poetry-ui's helpers declare and the registry's
#   helpers and helper_args sections made from them) reaches no page: the
#   items it would otherwise reach owe poetry:check again, and nothing
#   more; so does the registry's list of internals, which the check flags
#   a host for naming, and so does a gem's rake task (lib/tasks): rake
#   loads every one of them to run any, a server loads none, and the one
#   a proof runs is poetry:check;
# - a change to a Ruby file's comments alone, or to a controllers
#   manifest's prose alone (its doc and method_docs), reaches none;
# - the text poetry-core writes (llms.txt, the agent skills) and the
#   families poetry-ui cuts the usage skill's files by reach no page: a
#   skill file reaches one only once poetry:install writes it into the
#   host, and the host's copies are read on their own
#   (script/ground_reach.rb);
# - the generators reach no page either: what they write into the pilot
#   host is read on its own as well, and whether an item still installs
#   is --install's question, which installing answers the same way for
#   every item, so a few installed from nothing answer it for all;
# - a file its gem does not ship (its gemspec leaves it out: an eval, a
#   fidelity ledger) reaches none, when it stands in a folder the gem
#   ships nothing of and a host loads nothing from for its place alone:
#   no host that installs the gem has it, and nothing a host has can
#   count on it;
# - tests, docs, the tasks a gem keeps for its own work (rakelib) and gems
#   the pilot host does not load reach none.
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
  # A controllers manifest, the prose in each of its entries, and the
  # identifier each entry stands under.
  MANIFEST = "config/controllers_manifest.json"
  PROSE = %w[doc method_docs].freeze
  IDENTIFIER = /\Apoetry--[a-z0-9]+(?:-{1,2}[a-z0-9]+)*\z/
  # A comment Ruby reads: the magic comments, which change what a file does.
  MAGIC = /\A#.*\b(frozen_string_literal|encoding|coding|shareable_constant_value|warn_indent|warn_past_scope)\s*:/i
  # What only poetry:check reads, by gem: the check, and poetry-ui's
  # catalog of it and the task that runs it. No page loads them.
  CHECKED = {
    "poetry-core" => %r{\Alib/poetry/core/check(?:/.+)?\.rb\z},
    "poetry-ui" => %r{\Alib/poetry/ui/check_catalog\.rb\z|\Alib/tasks/poetry/check\.rake\z}
  }.freeze
  # A gem's rake tasks. Rake loads every one of them to run any, and a
  # server loads none: a change to one reaches the rake runs of a proof,
  # which are poetry:check's, and no page.
  TASKS = %r{\Alib/tasks/.+\.rake\z}
  # Where a host loads a gem's files from for their place alone: what is
  # under app and lib, and the config Rails reads from an engine.
  PLACED = %r{\A(?:app|lib)/|\Aconfig/(?:locales|initializers|environments|routes)(?:/|\.rb\z)}
  # A helper's name made as the code runs (poetry_#{name}), and a call of
  # a method by a name the code holds: a file with both may call any
  # helper.
  MADE = /\bpoetry_#\{/
  SENDS = /\b(?:public_send|send|__send__|method|try|instance_eval|class_eval|eval)\b/
  # The helpers whose declared contracts become the registry's helpers
  # section, and the constants that hold them: read when the registry is
  # made, never when a page is drawn.
  CONTRACTS = %w[poetry-ui app/helpers/poetry/ui/components_helper.rb].freeze
  CONTRACT_CONSTANTS = %i[HELPER_CONTRACTS IDENTITY_FREE_HELPERS].freeze
  # The families poetry-ui cuts the usage skill's files by, in its entry
  # file: text written for agents, read when the skill is made (skill_files,
  # agent_skills) and never when a page is drawn.
  FAMILIES = %w[poetry-ui lib/poetry/ui.rb].freeze
  FAMILY_CONSTANTS = %i[SKILL_FAMILIES].freeze
  # The helpers a gem's components are called by, and a helper's name:
  # Poetry's own, which nothing but a caller that names it runs.
  HELPERS = %r{\Aapp/helpers/poetry/[a-z_]+/components_helper\.rb\z}
  HELPER = /\Apoetry_[a-z0-9_]+\z/
  # A gem's line for each of its components, and its translations.
  DESCRIPTIONS = "config/component_descriptions.yml"
  LOCALES = %r{\Aconfig/locales/[^/]+\.ya?ml\z}
  # What a gem serves as an asset, by the path a page asks for it by.
  ASSETS = %r{\Aapp/assets/[^/]+/(.+)\z}
  # Where script/export_demos saves the demos' pages and what they load,
  # each file under the name the host gives it, its digest in it.
  SAVED = File.join(Catalog::ROOT, "tmp/demos")
  DIGESTED = /-[0-9a-f]{8}\.[a-z0-9]+\z/
  # The lines by which a tree's index loads a controller: the one that
  # imports it, the one that passes it on, and the one that names it.
  REGISTERS = [
    %r{\Aimport\s+\w+\s+from\s*["']@poetry/([a-z_-]+)/(\w+)_controller["'];?\z},
    %r{\Aexport\s*\{\s*default\s+as\s+\w+\s*\}\s*from\s*["']@poetry/([a-z_-]+)/(\w+)_controller["'];?\z},
    /\A["'](poetry--[a-z0-9-]+)["']\s*:\s*\w+,?\z/
  ].freeze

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
      if change[:unshipped].any?
        folders = change[:unshipped].map { _1.split("/")[1, 2].join("/") }.tally.map { |folder, count| "#{count} under #{folder}" }
        line += "; #{change[:unshipped].size} changed that their gems do not ship, which no host has (#{short(folders)})"
      end
      if change[:unloaded].any?
        line += "; no saved page loads #{short(change[:unloaded].map { File.basename(_1) })}: a page is drawn with the host's " \
                "copies, which are read on their own"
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
          quiet: [], installing: [], unshipped: [], unloaded: [], direct: [] }
      else
        new = git("ls-files", "--others", "--exclude-standard").first.lines.map(&:strip)
        classify((git("diff", "--name-only", base).first.lines.map(&:strip) + new).uniq, base, new: new)
      end
    end
  end

  # +files+ changed since +base+; those of +new+ are not committed yet,
  # so no gemspec's list of what its gem ships has them.
  def classify(files, base, new: [])
    components = Set.new
    names = []
    scripts = []
    controllers = Set.new
    helpers = []
    groups = []
    shared = []
    checked = []
    quiet = []
    installing = []
    unshipped = []
    unloaded = []
    files.each do |file|
      if file == "poetry.gemspec" || file.start_with?("lib/")
        shared << file
        next
      end
      match = file.match(%r{\Agems/([^/]+)/(.+)\z}) or next
      gem, rest = match.captures
      next unless loaded.include?(gem) && !rest.match?(QUIET)

      if !new.include?(file) && unshipped?(gem, rest)
        unshipped << file
        next
      end
      if TEXT[gem]&.match?(rest) || (rest.end_with?(".rb") && comments_only?(file, base)) ||
         (rest == MANIFEST && prose_only?(file, base)) || ([ gem, rest ] == FAMILIES && families_only?(file, base))
        quiet << file
        next
      end
      if CHECKED[gem]&.match?(rest) || rest.match?(TASKS)
        checked << file
        next
      end
      if rest.match?(INSTALLING)
        installing << file
        next
      end
      case rest
      when HELPERS
        changed, contracts = helper_changes(file, base, [ gem, rest ] == CONTRACTS ? CONTRACT_CONSTANTS : [])
        if changed
          helpers.concat(changed)
          checked << file if contracts
        else
          shared << file
        end
      when "config/component_registry.yml"
        entries, checks = registry_changes(gem, base)
        if entries
          components.merge(entries)
          checked << file if checks
        else
          shared << file
        end
      when DESCRIPTIONS
        entries = description_changes(file, base)
        entries ? components.merge(entries) : shared << file
      when MANIFEST
        entries = manifest_changes(file, base)
        entries ? controllers.merge(entries) : shared << file
      when LOCALES
        changed = translation_changes(file, base)
        changed ? groups.concat(changed) : shared << file
      when ASSETS then (unloaded?($1) ? unloaded : shared) << file
      when %r{\Aapp/javascript/.+\.js\z}
        gained = registrations(file, base) if File.basename(rest) == "index.js"
        gained ? controllers.merge(gained) : scripts << File.join(Catalog::POETRY_ROOT, file)
      else
        kind, what = place(gem, rest)
        case kind
        when :component then components << what
        when :name then names << what
        else shared << file
        end
      end
    end
    told = []
    told << "#{components.size} components (#{short(components.to_a.sort.map { _1.delete_prefix("poetry-") })})" if components.any?
    told << "#{names.uniq.size} names in its libraries (#{short(names.uniq.map(&:last))})" if names.any?
    told << "#{scripts.size} scripts (#{short(scripts.map { File.basename(_1) })})" if scripts.any?
    told << "#{controllers.size} controllers its indexes and manifests name (#{short(controllers.to_a.sort)})" if controllers.any?
    told << "#{helpers.uniq.size} helpers (#{short(helpers.uniq)})" if helpers.any?
    told << "the translations of #{short(groups.uniq.map { "poetry.#{_1}" })}" if groups.any?
    helpers = helper_callers(helpers, shared)
    called = helpers.map { /\b#{Regexp.escape(_1)}\b/ }
    # A name made as the code runs (poetry_#{name}) may be any helper's:
    # in Poetry's files where the file also calls by a name it holds, in
    # an item's wherever it is made.
    sent = called.any? ? [ ->(text) { text.match?(MADE) && text.match?(SENDS) } ] : []
    made = called.any? ? [ MADE ] : []
    users(called + sent, components, names, shared, "calls a helper that changed") { |_, rest| rest.match?(HELPERS) }
    keyed = groups.uniq.map { /\bpoetry\.#{Regexp.escape(_1)}\b/ }
    # A key made as the page is drawn (poetry.#{name}.close) names any group.
    keyed << /\bpoetry\.#\{/ if keyed.any?
    users(keyed, components, names, shared, "names a translation that changed")
    reached_scripts, script_shared = reach_scripts(scripts)
    shared.concat(script_shared)
    controllers.merge(reached_scripts.filter_map { identifier(_1) })
    attach = attaching(controllers)
    components.merge(attached(controllers))
    users(attach, components, names, shared, "attaches a controller that changed")
    reach_names(names, components)
    { components: compose(components), scripts: reached_scripts, names: names.uniq, shared: shared.uniq, told: told, checked: checked,
      quiet: quiet, installing: installing, unshipped: unshipped, unloaded: unloaded, direct: called + made + keyed + attach }
  end

  # Where a file of a gem stands when a page is drawn: in a component,
  # under a name the components use it by, or under every page.
  # poetry-core's are under every page: each component stands on its
  # library and on the base and the behaviors its components share.
  def place(gem, rest)
    return [ :shared ] if gem == "poetry-core"

    case rest
    when %r{\Aapp/components/poetry/[a-z_]+/([a-z0-9_]+)/} then [ :component, "#{gem}/#{$1.tr("_", "-")}" ]
    when %r{\Aapp/components/poetry/[a-z_]+/([a-z0-9_]+)\.rb\z} then [ :name, [ gem, camel($1) ] ]
    when %r{\Alib/.+\.rb\z}
      if rest.match?(BOOT) then [ :shared ]
      else [ :name, [ gem, camel(rest.sub(%r{\Alib/poetry/[a-z_]+/}, "").split("/").first.delete_suffix(".rb")) ] ]
      end
    else [ :shared ]
    end
  end

  # What a gem ships, as its gemspec lists it: the files a host that
  # installs the gem has. nil when the gemspec cannot be read.
  def shipped(gem)
    (@shipped ||= {}).fetch(gem) do
      spec = Gem::Specification.load(File.join(Catalog::POETRY_ROOT, "gems", gem, "#{gem}.gemspec"))
      @shipped[gem] = spec&.files&.to_set
    end
  end

  # Whether a gem leaves a file out of what it ships, where no host can
  # count on it: the gem ships nothing of the folder it stands in (the
  # nearest that is still there, for a file that is gone), and the folder
  # is none a host loads from for its place alone (PLACED). The pilot
  # host reads Poetry from its checkout and has such a file, so one in a
  # folder the gem ships from, or one a host loads unasked, is read as
  # any other file is. A file at the gem's root is too: the gemspec is
  # one, and says what the gem loads and what it needs.
  def unshipped?(gem, rest)
    listed = shipped(gem)
    return false if listed.nil? || listed.empty? || rest.match?(PLACED)

    root = File.join(Catalog::POETRY_ROOT, "gems", gem)
    folder = File.dirname(rest)
    folder = File.dirname(folder) until folder == "." || File.directory?(File.join(root, folder))
    folder != "." && listed.none? { _1.start_with?("#{folder}/") }
  end

  # Whether no page loads a file a gem serves as an asset, by the path a
  # page would ask for it by: every item (+names+) has a saved page
  # under +saved+, and nothing the saved pages load is that file, under
  # its own name or with its digest in it. Where a saved page is
  # missing, there is no telling.
  def unloaded?(asset, saved = SAVED, names = Catalog.names)
    return false unless names.all? { File.file?(File.join(saved, "items", _1, "index.html")) }

    kind = File.extname(asset)
    !File.file?(File.join(saved, "assets", asset)) &&
      Dir.glob("#{asset.delete_suffix(kind)}-*#{kind}", base: File.join(saved, "assets")).none? { _1.match?(DIGESTED) }
  end

  # A file as it was at +base+ and as it is, or nil when it is new or gone.
  def both(file, base)
    old, found = git("show", "#{base}:#{file}")
    now = File.join(Catalog::POETRY_ROOT, file)
    [ old, File.read(now) ] if found.success? && File.file?(now)
  end

  # A file as it was at +base+ and as it is, each nil where it is not
  # there: a list read entry by entry gains every entry of a new file,
  # and loses every one of a file that is gone.
  def sides(file, base)
    old, found = git("show", "#{base}:#{file}")
    now = File.join(Catalog::POETRY_ROOT, file)
    [ (old if found.success?), (File.read(now) if File.file?(now)) ]
  end

  # Whether a Ruby file changed in its comments alone since +base+; a
  # magic comment counts as code.
  def comments_only?(file, base) = only?(file, base, [])

  # Whether a Ruby file changed only in the constants +constants+ names
  # since +base+, its comments aside.
  def only?(file, base, constants)
    old, now = both(file, base)
    !old.nil? && code(old, constants) == code(now, constants)
  end

  # Whether poetry-ui's entry file changed only in the families it cuts
  # the usage skill's files by, which no other file a page is drawn with
  # may name.
  def families_only?(file, base)
    named = /\b(?:#{FAMILY_CONSTANTS.join("|")})\b/
    only?(file, base, FAMILY_CONSTANTS) && drawn.none? { |gem, rest, text| [ gem, rest ] != FAMILIES && text.match?(named) }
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

  # A controllers manifest as it was and as it is: the controllers whose
  # entries differ, their prose aside, by identifier. An entry is read
  # when a component that attaches its controller is built, and by no
  # other. nil when the file is not a list of such entries, which is
  # read as reaching everything.
  def manifest_changes(file, base)
    old, now = sides(file, base)
    entries_changed(old || "{}", now || "{}")
  end

  def entries_changed(old, now)
    before, after = [ old, now ].map { JSON.parse(_1) }
    listed = ->(read) { read.is_a?(Hash) && read.all? { |id, entry| id.match?(IDENTIFIER) && entry.is_a?(Hash) } }
    return unless listed.(before) && listed.(after)

    (before.keys | after.keys).reject { before[_1]&.except(*PROSE) == after[_1]&.except(*PROSE) }
  rescue JSON::ParserError
    nil
  end

  # A tree's index as it was and as it is: the controllers it gained or
  # lost, by identifier, when the lines that load a controller (REGISTERS)
  # are all that changed. A controller loaded by the index is one a page
  # runs only where an element names it, so one gained or lost reaches
  # what attaches it. nil when another line changed, or the lines came
  # in another order, which is read as reaching everything.
  def registrations(file, base)
    old, now = both(file, base)
    old.nil? ? nil : registered(old, now)
  end

  def registered(old, now)
    before, after = [ old, now ].map { |text| text.lines.map(&:strip).reject(&:empty?) }
    changed = (before - after) + (after - before)
    return unless before - changed == after - changed

    found = changed.map do |line|
      if (match = REGISTERS.first(2).filter_map { line.match(_1) }.first)
        "poetry--#{match[1] == "controllers" ? "core" : match[1].tr("_", "-")}--#{match[2].tr("_", "-")}"
      else
        line[REGISTERS.last, 1]
      end
    end
    found.uniq unless found.include?(nil)
  end

  # A controller's identifier from its script's path; nil for a script
  # that is no controller.
  def identifier(script)
    match = script.match(%r{/app/javascript/poetry/([a-z_]+)/(.+)_controller\.js\z}) or return
    "poetry--#{match[1].tr("_", "-")}--#{match[2].tr("_", "-").gsub("/", "--")}"
  end

  # A gem's line for each of its components as it was and as it is: the
  # components whose lines differ. nil when the file is not such a list.
  def description_changes(file, base)
    old, now = sides(file, base)
    described(old || "", now || "")
  end

  def described(old, now)
    before, after = [ old, now ].map { YAML.safe_load(_1) || {} }
    return unless before.is_a?(Hash) && after.is_a?(Hash)

    found = (before.keys | after.keys).reject { before[_1] == after[_1] }.map do |path|
      match = path.to_s.match(%r{\Apoetry/([a-z_]+)/([a-z0-9_]+)}) or next
      "poetry-#{match[1].tr("_", "-")}/#{match[2].tr("_", "-")}"
    end
    found.uniq unless found.include?(nil)
  rescue Psych::Exception
    nil
  end

  # A gem's translations as they were and as they are: the groups whose
  # keys differ (dialog, for en.poetry.dialog.close). Poetry's code names
  # a key in full ("poetry.dialog.close"), so a group reaches what names
  # it. nil when a key outside poetry.<group>. changed, which is read as
  # reaching everything.
  def translation_changes(file, base)
    old, now = sides(file, base)
    translated(old || "", now || "")
  end

  def translated(old, now)
    before, after = [ old, now ].map { leaves(YAML.safe_load(_1) || {}) }
    groups = (before.keys | after.keys).reject { before[_1] == after[_1] }.map { _1[/\A[^.]+\.poetry\.([a-z0-9_]+)\./, 1] }
    # A key under a gem's own name (poetry.ui.dialog.component.close) is
    # one a component can ask for by its place, naming no group.
    trees = loaded.map { _1.delete_prefix("poetry-").tr("-", "_") }
    groups.uniq unless groups.include?(nil) || groups.intersect?(trees)
  rescue Psych::Exception
    nil
  end

  # A tree of translations as its keys, each with its text.
  def leaves(tree, under = nil)
    return { under.to_s => tree } unless tree.is_a?(Hash)

    tree.reduce({}) { |all, (key, value)| all.merge(leaves(value, [ under, key ].compact.join("."))) }
  end

  # A helpers file as it was and as it is, method by method: the helpers
  # whose definitions differ, or that came, went or moved, and whether
  # the constants +constants+ names did. A helper is a method a page runs
  # only by calling it, which Poetry's own name (poetry_*) is what lets
  # one say: nothing else runs a method of that name. nil when a method
  # of another name changed, or anything outside the methods and those
  # constants, which is read as reaching everything.
  def helper_changes(file, base, constants = [])
    old, now = both(file, base)
    old.nil? ? nil : helpers_changed(old, now, constants)
  end

  def helpers_changed(old, now, constants = [])
    before, after = methods_of(old, constants), methods_of(now, constants)
    return if before.nil? || after.nil? || before[:rest] != after[:rest]

    changed = (before[:methods].keys | after[:methods].keys).reject { before[:methods][_1] == after[:methods][_1] }
    [ changed, before[:apart] != after[:apart] ] if changed.all? { _1.match?(HELPER) }
  end

  # The helpers +changed+ reaches among the helpers of the loaded gems:
  # those, and each helper that calls one, through any chain. A method of
  # another name that calls one, a call outside any method (the declared
  # contracts, which name helpers and call none, aside), and a helpers
  # file that does not parse are read as reaching everything (+shared+).
  def helper_callers(changed, shared)
    reached = changed.to_set
    return reached if reached.empty?

    calls = ->(tokens) { tokens.any? { |_, value| reached.include?(value) } }
    files = drawn.select { |_, rest, _| rest.match?(HELPERS) }.map do |gem, rest, text|
      [ "gems/#{gem}/#{rest}", text, methods_of(text, [ gem, rest ] == CONTRACTS ? CONTRACT_CONSTANTS : []) ]
    end
    loop do
      size = reached.size
      files.each { |_, _, read| read&.fetch(:methods)&.each { |name, tokens| reached << name if calls.(tokens) } }
      break if reached.size == size
    end
    files.each do |file, text, read|
      if read.nil? ? reached.any? { text.match?(/\b#{Regexp.escape(_1)}\b/) } : calls.(read[:rest])
        shared << "#{file} (calls a helper that changed outside any helper)"
      end
    end
    other = reached.reject { _1.match?(HELPER) }
    shared << "#{other.first} (calls a helper that changed, and is none itself)" if other.any?
    reached
  end

  # A Ruby source read: its tree, and its tokens with their comments,
  # the magic ones aside, left out. nil when it does not parse.
  def read(source)
    require "prism"
    result = Prism.parse(source)
    return if result.failure?

    tokens = Prism.lex(source).value.map(&:first).reject do |token|
      %i[EMBDOC_BEGIN EMBDOC_LINE EMBDOC_END IGNORED_NEWLINE].include?(token.type) || (token.type == :COMMENT && !token.value.match?(MAGIC))
    end
    [ result.value, tokens ]
  end

  # Where in a source each node of its tree that +pick+ takes stands,
  # the outermost of them: what is inside one is part of it.
  def spans(tree, &pick)
    found = []
    queue = [ tree ]
    while (node = queue.shift)
      pick.(node) ? found << [ node, (node.location.start_offset...node.location.end_offset) ] : queue.concat(node.compact_child_nodes)
    end
    found
  end

  # Tokens as what they are and say, a run of line ends read as one.
  def plain(tokens) = tokens.map { [ _1.type, _1.value ] }.chunk_while { |a, b| a.first == :NEWLINE && b.first == :NEWLINE }.map(&:first)

  # A Ruby source's tokens with its comments, the magic ones aside, and
  # the constants +constants+ names left out; the source itself when it
  # does not parse.
  def code(source, constants = [])
    tree, tokens = read(source)
    return [ :unparsed, source ] if tree.nil?

    cut = spans(tree) { _1.is_a?(Prism::ConstantWriteNode) && constants.include?(_1.name) }.map(&:last)
    plain(tokens.reject { |token| cut.any? { _1.cover?(token.location.start_offset) } })
  end

  # A Ruby source's methods by name, each as its tokens and its place
  # among what is no method (:methods), the tokens of what is no method
  # (:rest), and those of the constants +constants+ names, which are left
  # out of both (:apart). nil when it does not parse, or defines a method
  # of one name twice.
  def methods_of(source, constants = [])
    tree, tokens = read(source)
    return if tree.nil?

    methods = spans(tree) { _1.is_a?(Prism::DefNode) }
    return if methods.map { _1.first.name }.uniq.size != methods.size

    cut = spans(tree) { _1.is_a?(Prism::ConstantWriteNode) && constants.include?(_1.name) }.map(&:last)
    inside = methods.map(&:last)
    within = ->(token, places) { places.any? { _1.cover?(token.location.start_offset) } }
    apart, kept = tokens.partition { within.(_1, cut) }
    rest = kept.reject { within.(_1, inside) }
    by_name = methods.to_h do |node, span|
      place = rest.count { _1.type != :NEWLINE && _1.location.start_offset < span.begin }
      [ node.name.to_s, plain(kept.select { span.cover?(_1.location.start_offset) }) << [ :PLACE, place ] ]
    end
    { methods: by_name, rest: plain(rest), apart: plain(apart) }
  end

  def camel(word) = word.split("_").map(&:capitalize).join

  # A gem's component registry as it was and as it is: the components
  # whose entries differ, and whether its helpers section, the arguments
  # it lists for each helper or its list of internals did (which only
  # poetry:check reads). nil when more than those changed, which is read
  # as reaching everything.
  def registry_changes(gem, base)
    file = "gems/#{gem}/config/component_registry.yml"
    old = YAML.safe_load(git("show", "#{base}:#{file}").first.to_s) || {}
    new = YAML.safe_load_file(File.join(Catalog::POETRY_ROOT, file)) || {}
    checks = %w[helpers helper_args internals]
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

  # The Ruby and the templates of the loaded gems a page can be drawn
  # with, each by its gem and its path in it, with its text, a Ruby
  # file's comments left out: what is in app and lib, short of what no
  # page loads (the generators, what only poetry:check reads, the text
  # written for agents).
  def drawn
    @drawn ||= loaded.flat_map do |gem|
      root = File.join(Catalog::POETRY_ROOT, "gems", gem)
      Dir.glob("{app,lib}/**/*.{rb,erb}", base: root).sort.filter_map do |rest|
        next if rest.match?(INSTALLING) || CHECKED[gem]&.match?(rest) || TEXT[gem]&.match?(rest)

        text = File.read(File.join(root, rest))
        [ gem, rest, rest.end_with?(".rb") ? uncommented(text) : text ]
      end
    end
  end

  # A Ruby source with its comments blanked; the source itself when it
  # does not parse.
  def uncommented(source)
    require "prism"
    result = Prism.parse(source)
    return source if result.failure?

    bytes = source.b
    result.comments.each { bytes[_1.location.start_offset, _1.location.length] = " " * _1.location.length }
    bytes.force_encoding(source.encoding)
  end

  # What uses one of +patterns+ among the files a page can be drawn with,
  # those +skip+ takes aside: a component's file reaches that component,
  # a library file the name it is used by, and any other (a helper, a
  # view, what poetry-core holds) every item, for the reason +why+.
  def users(patterns, components, names, shared, why, &skip)
    return if patterns.empty?

    drawn.each do |gem, rest, text|
      next if skip&.call(gem, rest) || patterns.none? { _1 === text }

      kind, what = place(gem, rest)
      case kind
      when :component then components << what
      when :name then names << what
      else shared << "gems/#{gem}/#{rest} (#{why})"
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
  # controller and installs its helpers on every page: a change to it
  # past the controllers it loads (registrations), or to a helper it
  # imports, reaches everything.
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

  # How a file attaches one of +controllers+ (identifiers): by the name
  # use_stimulus takes (controller :dock, controller(:"toast-trigger")),
  # or by the identifier written out, as an attribute's value or in its
  # name (data-poetry--motion--dock-gap-value). A dash may follow the
  # identifier there, so a controller whose name begins with another's
  # (dock-item) is read as the other too.
  def attaching(controllers)
    return [] if controllers.empty?

    short = controllers.flat_map { |id| [ id.split("--").last, id.split("--").last.tr("-", "_") ] }.uniq
    [ /\bcontroller[\s(]*:["']?(?:#{short.map { Regexp.escape(_1) }.join("|")})(?![\w-])/,
      /(?<!\w)(?:#{controllers.map { Regexp.escape(_1) }.join("|")})(?![a-z0-9])/ ]
  end

  # The components that attach a reached controller.
  def attached(controllers)
    patterns = attaching(controllers)
    sources.filter_map { |key, _, text| key if patterns.any? { text.match?(_1) } }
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

  # The items a change reaches, and those that build on them or show
  # them: an item whose files use a reached component or name, call a
  # helper, name a translation or attach a controller that changed
  # (:direct), or import a reached script.
  def items_reached(change)
    patterns = change[:components].flat_map { calls[_1] } + change[:direct]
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
