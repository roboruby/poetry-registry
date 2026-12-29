# frozen_string_literal: true

# What a change in Poetry reaches in the catalog. The record says which
# Poetry each item was proven on; when Poetry has moved since, this reads
# what changed in its checkout and names the items it can reach:
#
# - a component's own files reach that component;
# - its entry in a gem's component registry, and its line in the gem's
#   descriptions, reach that component;
# - a file beside the components (app/components/poetry/ui/menus.rb), a
#   class beside the helpers (app/helpers/poetry/ui/form_builder.rb) or a
#   file in a gem's library (lib/poetry/charts/geometry/line.rb) reaches
#   what names it (Menus, FormBuilder, Geometry), by the name its path
#   gives it or, where it does not define that, by the constants it does
#   define (version.rb, VERSION); poetry-core's library, and the base its
#   components share, reach everything;
# - a script reaches the scripts that import it, by the specifiers the
#   gems' importmaps pin it under, and a controller among them reaches
#   what attaches it; a script no file is found to load reaches
#   everything;
# - a controller a tree's index gains or loses (the lines that import
#   it, pass it on and name it) and an entry of a controllers manifest,
#   its prose aside, reach what attaches that controller, as its script
#   does: the Ruby and the templates that name it by a Symbol or write
#   its identifier, and the scripts that write its identifier, which put
#   it on an element as they run, with what loads those scripts;
# - a component reaches what renders it, by helper or class;
# - a view helper of a gem's components (components_helper.rb, read
#   definition by definition) reaches what calls it;
# - a translation (config/locales, read key by key) reaches what names
#   its group (poetry.dialog);
# - a stylesheet a gem serves (app/assets) reaches the pages that load
#   it. Where every item has a saved page (tmp/demos) and none loads it,
#   and the pilot host's Tailwind entry builds its stylesheet without it
#   (built_with?), that is what names the file and no page besides: a
#   demo is drawn with the host's copies, which poetry:install writes
#   and which are read on their own (script/ground_reach.rb);
# - what a page stands on whole (the engine, the gem's entry file, the
#   rest of a helpers file or of a controllers' index, a file of a kind
#   not read here) reaches every item;
# - what only poetry:check reads (the check itself, poetry-ui's catalog
#   of it, the contracts poetry-ui's helpers declare and the registry's
#   helpers and helper_args sections made from them) reaches no page: the
#   items it would otherwise reach owe poetry:check again, and nothing
#   more; so does the registry's list of internals, which the check flags
#   a host for naming, and so does a gem's rake file (lib/tasks) that
#   only defines tasks under Poetry's names: rake loads every one of
#   them to run any task, which a proof does for poetry:check and, each
#   time the pilot host starts, to build the stylesheet under every page
#   (script/pilot.rb), and a server loads none. A rake file that does
#   more as rake loads it reaches every item;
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
#   fidelity ledger) reaches what names its folder and nothing besides,
#   when it stands in a folder the gem ships nothing of and a host loads
#   nothing from for its place alone: no host that installs the gem has
#   it;
# - tests, docs, the tasks a gem keeps for its own work (rakelib) and gems
#   the pilot host does not load reach none.
#
# Who uses what changed is looked for in every place a page can be drawn
# from, and each place answers for what it is. A component's files reach
# that component, a library file the name it is used by, a helper the
# helper, through any chain. A file that stands under every page (what
# poetry-core holds, an engine, a view, a helpers file outside its
# helpers) reaches every item, and so does a file of the pilot host's
# own (its layout, its views, its scripts, its config), which is around
# every demo. A gem's entry file is read short of what it hands the
# registries it makes, while nothing a page is drawn from makes one: it
# names there what a registry describes, and draws none of it. An item's
# own files (the host's copies, its demo, its probe, a page it shares)
# reach that item, and the items that build on it or show it come with
# it. A place that is not read is not a place where nothing is used: a
# rule that sets a change aside looks through all of them first, and
# where the scripts cannot tell who uses a thing, it reaches every item.
# A name is matched as a word, so the reading errs toward proving more.
#
# These are the file rules. They say who may use a file that changed,
# and for much of Poetry that is every item: the base every component
# shares, an engine, a helpers file. Which pages such a change really
# changes is read from the pages themselves (script/drawn_reach.rb):
# where the file rules hold an item, for a proof or for the check, the
# change holds a file a page is drawn with (anything but the files a
# browser is handed as files, the generators and the gems the host does
# not load), and the pages are kept as drawn on both Poetry commits, an
# item is reached when what a browser is handed for it differs, when one
# of the files handed as files reaches it by the rules above, or when
# the drawing does not answer for it and the rules above reach it. Every
# other item of the group owes poetry:check alone. With no drawing kept,
# or one that does not answer, the rules above stand alone.
require_relative "catalog"
require_relative "drawn_reach"

module PoetryReach
  module_function

  # The gems the pilot host loads (Gemfile), and the umbrella gem itself.
  def loaded = Catalog.loaded

  # A gem's files that no host loads.
  QUIET = Catalog::QUIET
  # A gem's library files that load with the gem whatever a host renders.
  BOOT = %r{\Alib/poetry(?:-[a-z_]+)?(?:/[a-z_]+)?\.rb\z|\Alib/.+/(engine|railtie)\.rb\z}
  # The generators: they write a host and draw no page.
  INSTALLING = Catalog::INSTALLING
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
  # catalog of it. No page loads them. The task that runs it is read as
  # any rake file is (TASKS).
  CHECKED = {
    "poetry-core" => %r{\Alib/poetry/core/check(?:/.+)?\.rb\z},
    "poetry-ui" => %r{\Alib/poetry/ui/check_catalog\.rb\z}
  }.freeze
  # A gem's rake files. Rake loads every one of them to run any task,
  # and a server loads none. A proof runs rake for poetry:check and, each
  # time the pilot host starts, to build the stylesheet under every page
  # (script/pilot.rb): a change to a rake file reaches no page while the
  # file, as it was and as it is, does nothing but define tasks under
  # Poetry's names (defining?) and nothing else is found to run one
  # (tasks_apart?). Otherwise it reaches every item.
  TASKS = %r{\Alib/tasks/.+\.rake\z}
  # What a task is defined with when nothing in its definition runs as
  # rake loads the file: names and lists of names, written out.
  WRITTEN_OUT = %i[arguments_node symbol_node string_node interpolated_string_node array_node hash_node keyword_hash_node assoc_node].freeze
  # A namespace of rake's that is Poetry's own: poetry, or one that
  # begins with it (poetry_docs).
  OWN = /\Apoetry(?:_\w+)?\z/
  # Where a host loads a gem's files from for their place alone: what is
  # under app and lib, and the config Rails reads from an engine.
  PLACED = Catalog::PLACED
  # A helper's name made as the code runs (poetry_#{name}), and a call of
  # a method by a name the code holds: a file with both may call any
  # helper.
  MADE = /\bpoetry_#\{/
  SENDS = /\b(?:public_send|send|__send__|method|try|instance_eval|class_eval|eval)\b/
  # A call on a view by a name the code holds and did not write there
  # (helpers.public_send(name)): it may be any helper's too.
  HANDED = /(?:\bhelpers|\bview_context|@template|\btemplate|@view|\bview)\.(?:public_send|__send__|send|method|try)\s*\(?\s*[^"':\s(]/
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
  # A file as script/export_demos saves it under tmp/demos: under the name
  # the host gives it, its digest in it.
  DIGESTED = /-[0-9a-f]{8}\.[a-z0-9]+\z/
  # The lines by which a tree's index loads a controller: the one that
  # imports it, the one that passes it on, and the one that names it, in a
  # list or as it is registered.
  REGISTERS = [
    %r{\Aimport\s+(?<word>\w+)\s+from\s*["']@poetry/(?<tree>[a-z_-]+)/(?<name>\w+)_controller["'];?\z},
    %r{\Aexport\s*\{\s*default\s+as\s+(?<word>\w+)\s*\}\s*from\s*["']@poetry/(?<tree>[a-z_-]+)/(?<name>\w+)_controller["'];?\z},
    /\A["'](?<id>poetry--[a-z0-9-]+)["']\s*:\s*(?<word>\w+),?\z/,
    /\A\w+\.register\(\s*["'](?<id>poetry--[a-z0-9-]+)["']\s*,\s*(?<word>\w+)\s*\);?\z/
  ].freeze
  # The kinds of file that run no Ruby and hold what they name as data:
  # scripts, styles, lists and pictures. A file of any other kind under a
  # gem's app, lib or config may call a helper or name a translation,
  # whatever it is, and is read.
  INERT = %r{\.(?:m?js|map|css|ya?ml|json|txt|md|svg|png|jpe?g|gif|webp|avif|ico|woff2?|ttf|otf)\z|/\.keep\z}
  # The kinds of file with no text to read, among the pilot host's own and
  # the items'.
  OPAQUE = %r{\.(?:map|svg|png|jpe?g|gif|webp|avif|ico|woff2?|ttf|otf|mp[34]|webm|wasm|glb|pdf|zip|gz|enc|key|sqlite3)\z|/\.keep\z}
  # A translation's key made as the page is drawn (poetry.#{name}.close,
  # "poetry." + name), a scope that begins at poetry, and the whole tree
  # asked for at once: each may name any group.
  KEYED = /\bpoetry\.(?:#\{|["'])|\bscope:\s*\[?\s*[:"']poetry(?![\w.])|\bt(?:ranslate)?\s*\(?\s*[:"']poetry["']?\s*[,)]/
  # A controller's identifier made where it is used, as the code runs
  # (poetry--#{name}, "poetry--core--" + name): it may be any controller's.
  # A prefix kept in a constant and joined elsewhere is not followed.
  COMPOSED = /poetry--[a-z0-9-]*(?:#\{|\$\{)|["'`]poetry--(?:[a-z0-9]+-{1,2})*["'`]\s*\+/
  # The one way of making them that is read: a list of plain words, each
  # put into an attribute of a controller's, whole from data- to the word
  # Stimulus ends it with
  # (["dialog", "sheet"].map((name) => `data-poetry--core--${name}-open-value`)).
  # It says what the attributes written out would say, so it is read as
  # them (written_out). Nothing less plain is: not a list with anything
  # but words in it, nor what may be an index into another (names["a"],
  # and a word before it, as return is, may be a name), nor one that
  # begins in a comment, nor a second thing put into the name, nor an
  # identifier by itself, which another place may add to, nor an outlet,
  # which names two controllers. What a script makes later of the
  # attributes it has is not followed, listed or written out.
  LISTED = /(?<before>\A|\.\.\.|=>|[=(,:;{\[])\s*
            \[\s*(?<words>["'][a-z0-9]+(?:-{1,2}[a-z0-9]+)*["'](?:\s*,\s*["'][a-z0-9]+(?:-{1,2}[a-z0-9]+)*["'])*)\s*,?\s*\]
            \s*\.map\(\s*\(?\s*(?<name>[A-Za-z_]\w*)\s*\)?\s*=>\s*
            `(?<made>data-poetry--(?:[a-z0-9-]|\$\{\k<name>\})+-(?:value|target|class|param))`\s*\)/x
  # A script's specifier made as the code runs (@poetry/motion/${name}):
  # it may be any script's.
  SPECIFIED = %r{@poetry/[\w/.-]*(?:\$\{|#\{)}
  # The methods of Poetry's that take a controller by a Symbol of its name
  # and resolve it against the manifests (controller :dock,
  # stimulus_action(:menu, :open), event(:calendar, :change)), as words:
  # a file that holds none of them hands no such name to Poetry itself.
  NAMING = /\b(?:controller|stimulus_attributes|stimulus_action|stimulus_event|event|event_name|resolve_stimulus_identifier)\b/
  # A gem's importmap: it pins scripts and loads none (pins reads it).
  PINS = "config/importmap.rb"
  # What asks a gem for the registry it makes (Poetry::Ui.registry,
  # registry_items, recipe_items, other_registries), the icons' registry
  # aside, which is another thing; and the one file of the gems that does
  # so where a server runs: the controller that serves llms.txt, on a
  # route of its own.
  REGISTRY = /(?<!Icons)\.registry\b|\b(?:registry_items|recipe_items|other_registries)\b/
  # What reads the registry a gem commits (config/component_registry.yml)
  # without naming a section of it: Registry.committed, by whatever the
  # class is called there, and what the entry files keep of it
  # (committed_charts_registry); the class's other methods and the path
  # it keeps (the icons' registry is another class); what holds a made
  # registry against it (verified?); what makes the check's catalog from
  # committed registries (Catalog.committed, from_registry,
  # from_registries, poetry-ui's CheckCatalog); and the file's own name.
  COMMITTED = /\.(?:committed\b|verified\?|from_registr(?:y|ies)\b)|\bcommitted_\w+_registry\b|(?<!Icons::)\bRegistry(?:\.|::)|\bCheckCatalog\b|
               \bcomponent_registry\b/x
  # The pilot host's Tailwind entry, and the rules by which a stylesheet
  # takes another file in: one it imports, one it reads for class names,
  # a plugin, a configuration. A rule that leaves files out (@source
  # not) takes none in.
  ENTRY = "app/assets/tailwind/application.css"
  TAKES = /@(?:import|source|reference|plugin|config)\s+(?:url\(\s*["']?|["'])([^"')\s]+)/
  SERVES_TEXT = %w[poetry-ui app/controllers/poetry/ui/llms_controller.rb].freeze

  # What is reached as a change is followed: the components, the names in
  # the gems' libraries ([gem, name]), the words a helpers file defines
  # (its helpers and constants), the groups of translations, the
  # controllers by identifier, the scripts that changed, those that name
  # a reached controller (each with why) and all that are reached with
  # what imports them, the controllers' classes an index gained or lost
  # ([index, words]), what else is looked for ([pattern, why]) and the
  # files that reach every item.
  Reach = Struct.new(:components, :names, :words, :groups, :controllers, :changed, :named, :scripts, :exports, :extra, :shared,
                     keyword_init: true) do
    def size = [ components, names, words, controllers, named, scripts, shared ].sum(&:size)
  end

  def git(*arguments) = Open3.capture2("git", "-C", Catalog::POETRY_ROOT, *arguments, err: File::NULL)

  # Forgets what was read, for a run that changes the checkouts as it goes.
  def forget
    instance_variables.each { remove_instance_variable(_1) }
    Catalog.forget_gems
  end

  # For each Poetry an item of the record was proven on that is not the
  # one the pilot host runs now: the items of +record+ it reaches, and
  # what was read. Where the file rules hold items for what a page is
  # drawn with, and the pages are kept as drawn on both
  # (script/drawn_reach.rb), the drawing says which of them the change
  # reaches, and the rest owe poetry:check alone. Returns [reached names,
  # lines saying why, the names that owe the check alone].
  def reached(record)
    names = []
    said = []
    checking = []
    older(record).each do |stamp, held|
      change = change_since(stamp)
      hit, owed = held_by_files(change, held)
      line = by_the_files(stamp, held, change, hit, owed)
      drawn, unanswered = drawing(stamp, held, hit, owed)
      if drawn
        names.concat(drawn[:reached])
        checking.concat(held - drawn[:reached])
        said << "#{line}#{drawn[:said]}"
      else
        names.concat(hit)
        checking.concat(owed)
        said << "#{line}#{unanswered}"
      end
    end
    [ names.uniq.sort, said, (checking - names).uniq.sort ]
  end

  # The items of +record+ proven on another Poetry than the one the pilot
  # host runs now, by the Poetry they were proven on.
  def older(record)
    now = Catalog.poetry
    record.select { |_, entry| entry["poetry"] != now }.group_by { |_, entry| entry["poetry"].to_s }.transform_values { _1.map(&:first) }
  end

  # What the file rules say of the items +held+ for a +change+: [the ones
  # it reaches, the ones that owe poetry:check alone].
  def held_by_files(change, held)
    return [ held, [] ] if change[:shared].any?

    hit = items_reached(change) & held
    [ hit, change[:checked].any? ? held - hit : [] ]
  end

  # The line that says what the file rules read in a +change+ for the
  # items +held+, of which they reach +hit+ and hold +owed+ to the check.
  def by_the_files(stamp, held, change, hit, owed)
    return "#{held.size} proven on #{stamp}: Poetry changed what every item stands on (#{short(change[:shared])})" if change[:shared].any?

    line = if change[:told].empty?
      "#{held.size} proven on #{stamp}: nothing a page draws with changed"
    else
      "#{held.size} proven on #{stamp}: Poetry changed #{change[:told].join(", ")}; " \
        "with what uses and renders them, #{change[:components].size} components; #{hit.size} of these items use them"
    end
    if change[:checked].any?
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
    line
  end

  # Whether the pages as drawn have something to say of the items proven
  # on the Poetry +stamp+ names, of which the file rules reach +hit+ and
  # hold +owed+ to the check: the file rules hold one of them, the
  # change holds a file a page is drawn with (one a browser is not handed
  # as a file), and the Poetry they were proven on is a commit, which
  # can be written out and drawn again.
  def drawn_with?(stamp, hit, owed)
    return false if (hit.empty? && owed.empty?) || stamp.include?("+")

    base, files = files_since(stamp)
    !base.nil? && files.any? { !DrawnReach.handed?(_1, loaded) }
  end

  # The items of +record+ whose pages the drawing is asked for, by the
  # Poetry they were proven on.
  def to_draw(record)
    older(record).select { |stamp, held| drawn_with?(stamp, *held_by_files(change_since(stamp), held)) }.transform_values(&:sort)
  end

  # What the files of the change a browser is handed as files reach of
  # the items +held+, read alone by the file rules: [the items, what was
  # read]. The rest of the change is what the pages as drawn answer for.
  def handed_reach(stamp, held)
    base, files, new = files_since(stamp)
    handed = files.select { DrawnReach.handed?(_1, loaded) }
    filed = classify(handed, base, new: new & handed)
    [ filed[:shared].any? ? held : items_reached(filed) & held, filed ]
  end

  # What the pages as drawn say of the items +held+, of which the file
  # rules reach +hit+ and hold +owed+ to the check: [the items reached
  # and what to add to the file rules' line], or [nil, what to add to it]
  # when the drawing does not answer, in which case the file rules'
  # answer stands as it is. An item is reached when its pages differ,
  # when a file a browser is handed as a file reaches it by the file
  # rules, or when the drawing does not answer for it and the file rules
  # reach it; every item is, when the script map differs in a way the
  # change does not name. The rest owe poetry:check alone, and the line
  # counts them in two: the ones whose pages a browser is handed the
  # same, and the ones the drawing does not answer for and the file
  # rules do not reach, of which no page says anything.
  def drawing(stamp, held, hit, owed)
    return unless drawn_with?(stamp, hit, owed)

    answer = DrawnReach.answer(stamp, held, files_since(stamp).last)
    return [ nil, "; their pages as drawn would say which of them it changes, but #{answer}: script/prove --draw draws them" ] if answer.is_a?(String)

    # The files handed as files are among those the file rules read whole: where those reach no item, these reach none.
    by_file, filed = hit.empty? ? [ [], nil ] : handed_reach(stamp, held)
    why = {}
    held.each { |name| why[name] = "the script map differs in a way Poetry's change does not name (#{answer.every})" } if answer.every
    answer.differs.each { |name, reason| why[name] ||= reason }
    answer.unknown.each { |name, reason| why[name] ||= reason if hit.include?(name) }
    by_file.each { |name| why[name] ||= "a file a browser is handed as a file reaches it (#{short(filed[:shared].empty? ? filed[:told] : filed[:shared])})" }
    reached = why.keys & held
    unanswered = (answer.unknown.keys & held) - reached
    rest = held.size - reached.size
    apart = ", #{unanswered.size} more the drawing does not answer for and the file rules do not reach, and all #{rest} owe" if unanswered.any?
    line = ". Their pages as drawn on both say which of them it changes: #{rest - unanswered.size} are handed to a browser the same" \
           "#{apart || " and owe"} poetry:check alone, #{reached.size} are held"
    reasons = reached.group_by { why[_1] }.sort_by { |reason, items| [ -items.size, reason ] }
    line += reasons.map { |reason, items| "\n    #{reason}: #{short(items.sort)}" }.join
    again = answer.unknown.values.any? { _1.match?(/is not drawn on|not every page/) }
    line += "\n    script/prove --draw draws the pages that are missing" if again
    [ { reached: reached, said: line } ]
  end

  def short(list) = list.size > 8 ? "#{list.first(8).join(", ")} and #{list.size - 8} more" : list.join(", ")

  # What changed in Poetry's checkout since the commit +stamp+ names,
  # work not committed included: the components reached, the scripts
  # reached, the names an item may use directly, the files that reach
  # every item, and the files only poetry:check reads. A file that moved
  # is read at both ends: the path it left changed as much as the one it
  # took, which may be one no host has.
  def change_since(stamp)
    (@changes ||= {})[stamp] ||= begin
      base, files, new, beyond = files_since(stamp)
      # Work that was never committed, and is not the work the checkout holds now, is a tree nobody can read again.
      lost = "#{stamp} names work in Poetry's checkout that was never committed and is not there now" if stamp.include?("+") && stamp != Catalog.poetry
      if base && !lost
        classify(files, base, new: new).then { |change| change.merge(shared: change[:shared] | beyond) }
      else
        { components: Set.new, scripts: Set.new, names: [], shared: [ lost || "#{stamp} is not a commit of the checkout" ], told: [], checked: [],
          quiet: [], installing: [], unshipped: [], unloaded: [], direct: [] }
      end
    end
  end

  # The files that changed in Poetry's checkout since the commit +stamp+
  # names, with the work the checkout holds that no commit has
  # (Catalog.work): [the commit, the files, those of them not committed
  # yet, what else reaches every item, how each file changed (A for one
  # that came, D for one that went, M for one that changed)]. Of the
  # work, a new file and one git ignores that a host reads all the same
  # are files that came; so is an empty folder where a host asks for
  # one, under its name with a slash after it, which is read by where
  # it stands; a file git was told to pass over is one that changed.
  # What else reaches every item is a link that leads out of what git
  # holds and a repository of its own inside the checkout, which no
  # rule here reads, and work git cannot list at all.
  # nil when the stamp names no commit of the checkout.
  def files_since(stamp)
    (@files_since ||= {}).fetch(stamp) do
      base = stamp.split("+").first
      @files_since[stamp] = if !stamp.start_with?("gems-") && git("cat-file", "-e", "#{base}^{commit}").last.success?
        held = Catalog.work
        work = held.to_a.group_by { _2 }.transform_values { |found| found.map(&:first) }
        new = work.fetch("new", []) | work.fetch("empty", [])
        how = git("diff", "--name-status", "--no-renames", base).first.lines.to_h do |line|
          kind, file = line.chomp.split("\t", 2)
          [ file, %w[A D].include?(kind) ? kind : "M" ]
        end
        new.each { how[_1] = "A" }
        work.fetch("kept", []).each { how[_1] ||= "M" }
        beyond = work.fetch("link", []).map { "#{_1} is a link that leads out of what git holds" }
        beyond.concat(work.fetch("repository", []).map { "#{_1} is a repository of its own, of which git lists no file" })
        beyond << "git cannot list the work Poetry's checkout holds" unless held
        [ base, how.keys, new, beyond, how ]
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
    exports = []
    helpers = []
    groups = []
    extra = []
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

      if !new.include?(file) && (folder = unshipped(gem, rest))
        unshipped << file
        extra << [ %r{["'/]#{Regexp.escape(File.basename(folder))}(?=["'/])}, "names #{folder}, which #{gem} does not ship" ]
        next
      end
      if TEXT[gem]&.match?(rest) || (rest.end_with?(".rb") && comments_only?(file, base)) ||
         (rest == MANIFEST && prose_only?(file, base)) || ([ gem, rest ] == FAMILIES && families_only?(file, base))
        quiet << file
        next
      end
      if rest.match?(TASKS) ? tasks_apart? && sides(file, base).compact.all? { defining?(_1) } : CHECKED[gem]&.match?(rest)
        checked << file
        next
      end
      if rest.match?(INSTALLING)
        installing << file
        next
      end
      case rest
      when HELPERS
        changed, contracts = helper_changes(file, base, [ gem, rest ] == CONTRACTS && contracts_apart? ? CONTRACT_CONSTANTS : [])
        if changed
          helpers.concat(changed)
          checked << file if contracts
        else
          shared << file
        end
      when "config/component_registry.yml"
        entries, checks = registry_changes(gem, base)
        if entries && (!checks || sections_apart?)
          components.merge(entries)
          checked << file if checks
        else
          shared << file
        end
      when DESCRIPTIONS
        entries = description_changes(file, base) if descriptions_apart?
        entries ? components.merge(entries) : shared << file
      when MANIFEST
        entries = manifest_changes(file, base)
        entries ? controllers.merge(entries) : shared << file
      when LOCALES
        changed = translation_changes(file, base)
        changed ? groups.concat(changed) : shared << file
      when ASSETS
        asset, name = $1, /(?<![\w.-])#{Regexp.escape(File.basename(rest))}(?![\w-])/
        if unloaded?(asset) && !built_with?(name)
          unloaded << file
          extra << [ name, "names #{File.basename(rest)}, which no saved page loads" ]
        else
          shared << file
        end
      when %r{\Aapp/javascript/.+\.js\z}
        gained, words = registrations(file, base) if File.basename(rest) == "index.js"
        if gained
          controllers.merge(gained)
          exports << [ File.join(Catalog::POETRY_ROOT, file), words ] if words.any?
        else
          scripts << File.join(Catalog::POETRY_ROOT, file)
        end
      else
        kind, what = place(gem, rest)
        case kind
        when :component then components << what
        when :name
          # As it was and as it is: a name it defined and no longer does is one its users still ask for.
          found = sides(file, base).compact.map { handles(gem, what.last, rest.end_with?(".rb") ? uncommented(_1) : _1) }
          found.include?(nil) ? shared << file : names.concat(found.flatten.uniq.map { [ gem, _1 ] })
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
    reach = Reach.new(components: components, names: names.uniq, words: helpers.to_set, groups: groups.uniq, controllers: controllers,
                      changed: scripts, named: {}, scripts: Set.new, exports: exports, extra: extra.uniq, shared: shared)
    spread(reach) if shared.empty?
    { components: reach.components, scripts: reach.scripts, names: reach.names, shared: reach.shared.uniq, told: told, checked: checked,
      quiet: quiet, installing: installing, unshipped: unshipped, unloaded: unloaded, direct: needles(reach).map(&:first) }
  end

  # Where a file of a gem stands when a page is drawn: in a component,
  # under a name the components use it by, or under every page.
  # poetry-core's are under every page: each component stands on its
  # library and on the base and the behaviors its components share. A
  # class kept beside the helpers (app/helpers/poetry/ui/form_builder.rb)
  # stands under its name, as a library file does: Rails puts into every
  # view the modules of the files named *_helper.rb and no other, so
  # nothing runs it but what names it.
  def place(gem, rest)
    return [ :shared ] if gem == "poetry-core"

    case rest
    when %r{\Aapp/components/poetry/[a-z_]+/([a-z0-9_]+)/} then [ :component, "#{gem}/#{$1.tr("_", "-")}" ]
    when %r{\Aapp/components/poetry/[a-z_]+/([a-z0-9_]+)\.rb\z} then [ :name, [ gem, camel($1) ] ]
    when %r{\Aapp/helpers/poetry/[a-z_]+/([a-z0-9_]+)(?:/.+)?\.rb\z} then $1.end_with?("_helper") ? [ :shared ] : [ :name, [ gem, camel($1) ] ]
    when %r{\Alib/.+\.rb\z}
      if rest.match?(BOOT) then [ :shared ]
      else [ :name, [ gem, camel(rest.sub(%r{\Alib/poetry/[a-z_]+/}, "").split("/").first.delete_suffix(".rb")) ] ]
      end
    else [ :shared ]
    end
  end

  # The names a file that stands under a name is used by. The name its
  # path gives it, where it defines that (attachment_lifecycle.rb,
  # AttachmentLifecycle); where it does not, every constant it does
  # define besides, its gem's own namespace aside (version.rb, VERSION;
  # cli.rb, CLI). nil when it defines none: nothing says what uses it.
  def handles(gem, name, text)
    return [ name ] if text.match?(/\b(?:module|class)\s+(?:[A-Z]\w*::)*#{name}\b|\b#{name}\s*=(?![=>~])/)

    found = text.scan(/^\s*(?:module|class)\s+(?:[A-Z]\w*::)*([A-Z]\w*)|^\s*([A-Z][A-Z0-9_]*)\s*=(?![=>~])/).flatten.compact.uniq
    found -= namespace(gem).split("::")
    [ name, *found ] if found.any?
  end

  # What a gem ships, as its gemspec lists it, and the folder a file
  # stands in that its gem ships nothing of, where no host can count on
  # the file (Catalog.unshipped, which says the same of a file git does
  # not hold).
  def shipped(gem) = Catalog.shipped(gem)

  def unshipped(gem, rest) = Catalog.unshipped(gem, rest)

  # Whether no page loads a file a gem serves as an asset, by the path a
  # page would ask for it by: every item (+names+) has a saved page
  # under +saved+, and nothing the saved pages load is that file, under
  # its own name or with its digest in it. Where a saved page is
  # missing, there is no telling.
  def unloaded?(asset, saved = File.join(Catalog::ROOT, "tmp/demos"), names = Catalog.names)
    return false unless names.all? { File.file?(File.join(saved, "items", _1, "index.html")) }

    kind = File.extname(asset)
    !File.file?(File.join(saved, "assets", asset)) &&
      Dir.glob("#{asset.delete_suffix(kind)}-*#{kind}", base: File.join(saved, "assets")).none? { _1.match?(DIGESTED) }
  end

  # Whether nothing a page can be drawn from names +pattern+: no file of
  # the gems, those +apart+ takes aside, none of the pilot host's own,
  # and no item's. What a rule that sets a change aside for having no
  # reader must hold first.
  def unnamed?(pattern, among = drawn, &apart)
    among.none? { |gem, rest, text, kind, what| text.match?(pattern) && !apart&.call(gem, rest, kind, what) } &&
      host.none? { |_, text| text.match?(pattern) } && items.none? { |_, text| text.match?(pattern) }
  end

  # Whether no page is drawn with the name a library file stands under:
  # followed as a change to the file is (spread), the name reaches no
  # file that stands under every page and nothing an item holds.
  def unused?(name)
    reach = Reach.new(components: Set.new, names: [ name ], words: Set.new, groups: [], controllers: Set.new, changed: [], named: {},
                      scripts: Set.new, exports: [], extra: [], shared: [])
    spread(reach)
    found = needles(reach)
    reach.shared.empty? && items.none? { |_, text| found.any? { |pattern, _| hit?(pattern, text, nil) } }
  end

  # Whether a gem's rake tasks are rake's alone. Nothing a page is drawn
  # from names Rake, which is how a task would be run from one, or adds
  # to rake's tasks itself (rake_tasks). And nothing rake loads runs one
  # as it builds the stylesheet: every rake file of Poetry's that the
  # host loads does nothing but define tasks under Poetry's names
  # (defining?), so none hooks a task of another's; and the pilot host's
  # own rake files, its Rakefile among them, name neither Poetry, whose
  # tasks they would have to ask for by name, nor Rake, which lists
  # every task. An item that ships a rake file is not read for it: with
  # one, the tasks are not apart.
  def tasks_apart?
    if @tasks_apart.nil?
      rakes = Dir.glob("{,gems/{#{loaded.join(",")}}/}lib/tasks/**/*.rake", base: Catalog::POETRY_ROOT)
      rakefile = File.join(Catalog::ROOT, "Rakefile")
      own = host.filter_map { |file, text| text if file.end_with?(".rake") }
      own << uncommented(File.read(rakefile).scrub) if File.file?(rakefile)
      @tasks_apart = unnamed?(/\bRake\b|\b(?:load|rake)_tasks\b/) && rakes.all? { defining?(File.read(File.join(Catalog::POETRY_ROOT, _1)).scrub) } &&
                     own.none? { _1.match?(/poetry|\bRake\b/i) } && Catalog.owners.keys.none? { _1.match?(%r{\.rake\z|(?:\A|/)Rakefile\z}) }
    end
    @tasks_apart
  end

  # Whether a rake file does nothing as rake loads it but define tasks
  # under Poetry's names: namespaces that begin at poetry's, in them
  # tasks, what describes them and more namespaces, each with its names
  # written out, and beside them methods whose names begin with poetry_.
  # Anything else is not read here: a task of another's defined again or
  # added to, a file's task, which no namespace holds, a line that runs
  # as the file loads.
  def defining?(source) = (tree = read(source)&.first) ? defines?(tree.statements.body, false) : false

  def defines?(nodes, inside)
    nodes.all? do |node|
      next node.receiver.nil? && node.name.start_with?("poetry_") if node.type == :def_node
      next false unless node.type == :call_node && node.receiver.nil? && (node.arguments.nil? || spans(node.arguments) { !WRITTEN_OUT.include?(_1.type) }.empty?)

      case node.name
      when :desc then inside && node.block.nil?
      when :task then inside && node.block&.type != :block_argument_node
      when :namespace
        name, block = node.arguments&.arguments&.first, node.block
        next false unless block&.type == :block_node && (inside || (name.respond_to?(:unescaped) && name.unescaped.match?(OWN)))

        block.body.nil? || (block.body.type == :statements_node && defines?(block.body.body, true))
      else false
      end
    end
  end

  # Whether a registry's helpers section, the arguments it lists for each
  # helper and its list of internals are the check's alone: nothing names
  # one, or reads the registry a gem commits some other way (COMMITTED),
  # but what makes a registry and reads one whole (poetry-core, a gem's
  # entry file), the check itself, and a library file no page is drawn
  # with (unused?).
  def sections_apart?
    if @sections_apart.nil?
      named = Regexp.union(/\bhelper_args\b|["'](?:helpers|helper_args|internals)["']/, COMMITTED)
      @sections_apart = unnamed?(named) { |gem, rest, kind, what| gem == "poetry-core" || rest.match?(BOOT) || (kind == :name && unused?(what)) }
    end
    @sections_apart
  end

  # Whether the pilot host's stylesheet may be built with a file a gem
  # serves, named by +name+: the host's Tailwind entry, or a file the
  # entry takes from the host's own tree (what it imports, and what
  # those take in turn), names the file, or takes what is not read here:
  # something outside the tree, or a path in it that is no file (one the
  # build makes, a pattern). A name that is no path and no file of the
  # tree is a package's.
  def built_with?(name)
    @built ||= begin
      texts, unread, queue = {}, false, [ [ File.join(Catalog::ROOT, ENTRY), false ] ]
      until queue.empty?
        file, path = queue.shift
        inside = file.start_with?("#{Catalog::ROOT}/")
        if inside && File.file?(file)
          next if texts.key?(file)

          texts[file] = File.read(file).scrub
          texts[file].scan(TAKES) { |target,| queue << [ File.expand_path(target, File.dirname(file)), target.start_with?(".", "/") ] }
        elsif !inside || (path && !File.directory?(file)) then unread = true
        end
      end
      [ texts.values, unread ]
    end
    @built.last || @built.first.any? { _1.match?(name) }
  end

  # Whether the contracts poetry-ui's helpers declare are read only as a
  # registry is made: nothing names the constants that hold them but the
  # gems' entry files, which make the registries, and no page makes one.
  # A helper that read its own contract as it drew would name them too.
  def contracts_apart?
    if @contracts_apart.nil?
      @contracts_apart = registries_apart? && unnamed?(/\b(?:#{CONTRACT_CONSTANTS.join("|")})\b/) { |_, rest| rest.match?(BOOT) }
    end
    @contracts_apart
  end

  # Whether a gem's registry is made only apart from the pages: by the
  # tasks, the check and the generators, which are read apart, and for
  # llms.txt. Nothing else a page can be drawn from asks a gem for one
  # (REGISTRY), the entry files that make them aside.
  def registries_apart?
    @registries_apart = unnamed?(REGISTRY, held) { |gem, rest| rest.match?(BOOT) || [ gem, rest ] == SERVES_TEXT } if @registries_apart.nil?
    @registries_apart
  end

  # Whether a gem's descriptions are read line by line, each into its
  # component's entry as a registry is made: nothing names the file but
  # the gems' entry files, which do that, and no page makes a registry.
  def descriptions_apart?
    if @descriptions_apart.nil?
      @descriptions_apart = registries_apart? && unnamed?(/\b(?:component|registry)_descriptions\b/) { |_, rest| rest.match?(BOOT) }
    end
    @descriptions_apart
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
  # the usage skill's files by, which nothing else a page can be drawn
  # from may name.
  def families_only?(file, base)
    only?(file, base, FAMILY_CONSTANTS) && unnamed?(/\b(?:#{FAMILY_CONSTANTS.join("|")})\b/) { |gem, rest| [ gem, rest ] == FAMILIES }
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
  # when a component that attaches its controller is built, and by what
  # resolves a controller's name against every entry, which a file that
  # names the controller by a Symbol asks for. nil when the file is not a
  # list of such entries, which is read as reaching everything.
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
  # lost, by identifier, and the names their classes go by in it, when
  # the lines that load a controller (REGISTERS) are all that changed. A
  # controller loaded by the index is one a page runs only where an
  # element names it, so one gained or lost reaches what attaches it, and
  # what takes its class from the index by name. nil when another line
  # changed, or the lines came in another order, which is read as
  # reaching everything.
  def registrations(file, base)
    old, now = both(file, base)
    old.nil? ? nil : registered(old, now)
  end

  def registered(old, now)
    before, after = [ old, now ].map { |text| text.lines.map(&:strip).reject(&:empty?) }
    changed = (before - after) + (after - before)
    return unless before - changed == after - changed

    found = changed.map do |line|
      match = REGISTERS.filter_map { line.match(_1) }.first or break
      id = match.names.include?("id") ? match[:id] : "poetry--#{match[:tree] == "controllers" ? "core" : match[:tree].tr("_", "-")}--#{match[:name].tr("_", "-")}"
      [ id, match[:word] ]
    end
    [ found.map(&:first).uniq, found.map(&:last).uniq ] if found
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

  # Every component of the loaded gems: its key, its gem and the text of
  # its files, a Ruby file's comments left out.
  def sources
    @sources ||= loaded.flat_map do |gem|
      Dir[File.join(Catalog::POETRY_ROOT, "gems", gem, "app/components/poetry/*/*/")].map do |dir|
        files = Dir[File.join(dir, "**/*")].select { File.file?(_1) && !_1.match?(OPAQUE) }.sort
        text = files.map { |file| file.end_with?(".rb") ? uncommented(File.read(file).scrub) : File.read(file).scrub }.join("\n")
        [ "#{gem}/#{File.basename(dir).tr("_", "-")}", gem, text ]
      end
    end
  end

  # What the loaded gems hold that a page can be drawn from, piece by
  # piece, each with its gem, its path, its text, where it stands (place)
  # and what it is there (held), a gem's entry file short of what it
  # hands the registries it makes, while no page makes one
  # (registries_apart?, unregistered).
  def drawn
    @drawn ||= begin
      apart = registries_apart?
      held.map { |gem, rest, text, *where| [ gem, rest, apart && rest.match?(BOOT) ? unregistered(text) : text, *where ] }
    end
  end

  # Every file under app, lib and config of the loaded gems of a kind
  # that may run Ruby (INERT says which may not), short of what no page
  # loads (the generators, the rake tasks, what only poetry:check reads,
  # the text written for agents) and of the importmap, which pins and
  # loads nothing. A Ruby file's comments are left out, a gem's helpers
  # file is read definition by definition (pieces), and a file that
  # stands under a name is there once for each name it is used by
  # (handles).
  def held
    @held ||= loaded.flat_map do |gem|
      root = File.join(Catalog::POETRY_ROOT, "gems", gem)
      Dir.glob("{app,lib,config}/**/*", base: root).sort.flat_map do |rest|
        next [] if rest.match?(INERT) || rest.match?(INSTALLING) || rest.match?(TASKS) || CHECKED[gem]&.match?(rest) || TEXT[gem]&.match?(rest) ||
                   rest == PINS || !File.file?(File.join(root, rest))

        text = File.read(File.join(root, rest)).scrub
        next pieces(gem, rest, text) if rest.match?(HELPERS)

        text = uncommented(text) if rest.end_with?(".rb")
        kind, what = place(gem, rest)
        next [ [ gem, rest, text, kind, what ].compact ] unless kind == :name

        names = handles(gem, what.last, text)
        names ? names.map { [ gem, rest, text, :name, [ gem, _1 ] ] } : [ [ gem, rest, text, :shared ] ]
      end
    end
  end

  # A helpers file as its definitions, each with its own text: a method,
  # a constant written outside the methods, a method given another name
  # (alias), the helpers a loop makes from a list written out (looped),
  # and what is left. A helper (poetry_*) and a constant are reached by
  # their names, which is all that runs or reads them (:word). A method
  # of another name stands under every page, since nothing says who runs
  # it, and so does what is left, and the whole file when it does not
  # parse. The constants that hold the declared contracts name helpers
  # and call none: they are left out.
  def pieces(gem, rest, source)
    tree, = read(source)
    return [ [ gem, rest, source, :shared ] ] if tree.nil?

    text = uncommented(source).b
    apart = [ gem, rest ] == CONTRACTS ? CONTRACT_CONSTANTS : []
    parts = spans(tree) { _1.is_a?(Prism::DefNode) || _1.is_a?(Prism::ConstantWriteNode) || _1.is_a?(Prism::AliasMethodNode) || looped(_1) }
    parts = parts.map { |node, _| [ node, extent(node) ] }
    found = parts.flat_map do |node, span|
      names = case node
      when Prism::DefNode then [ node.name.to_s ]
      when Prism::ConstantWriteNode then apart.include?(node.name) ? [] : [ node.name.to_s ]
      when Prism::AliasMethodNode then [ node.new_name.respond_to?(:unescaped) ? node.new_name.unescaped : "" ]
      else looped(node)
      end
      slice = text[span].force_encoding(source.encoding)
      names.map { [ gem, rest, slice, node.is_a?(Prism::ConstantWriteNode) || _1.match?(HELPER) ? :word : :shared, _1 ] }
    end
    parts.each { |_, span| text[span] = " " * span.size }
    found << [ gem, rest, text.force_encoding(source.encoding), :shared ]
  end

  # A gem's entry file with what it hands the registries it makes
  # blanked (Registry.new(helpers: { "poetry_chart" => ... }, form_builder:
  # Poetry::Ui::FormBuilder.registry_section), RecipeItems.new(recipes:
  # Recipes.definitions)): the contracts it declares for its helpers and
  # the sections it takes from its classes are read as a registry is
  # made, and name what they describe without drawing it.
  def unregistered(source)
    require "prism"
    result = Prism.parse(source)
    return source if result.failure?

    made = spans(result.value) do |node|
      node.is_a?(Prism::CallNode) && node.name == :new && node.receiver.respond_to?(:name) &&
        %i[Registry RegistryItems RecipeItems].include?(node.receiver.name)
    end
    bytes = source.b
    made.filter_map { |call, _| call.arguments&.location }.each { bytes[_1.start_offset, _1.length] = " " * _1.length }
    bytes.force_encoding(source.encoding)
  end

  # Where a node stands with all it holds: a text written below its line
  # (a heredoc) ends after the node itself does.
  def extent(node)
    last = node.location.end_offset
    queue = [ node ]
    while (inner = queue.shift)
      queue.concat(inner.compact_child_nodes)
      closing = inner.closing_loc if inner.respond_to?(:closing_loc)
      last = [ last, closing.end_offset ].max if closing
    end
    node.location.start_offset...last
  end

  # The helpers a loop makes, one for each name of a list written out
  # ({ table_row: [ :tr ] }.each do |name, (tag)| define_method("poetry_#{name}") ...):
  # their names. nil for any other node, and for a loop whose list or
  # whose names are not written so.
  def looped(node)
    return unless node.is_a?(Prism::CallNode) && %i[each each_key each_pair].include?(node.name) && node.block.is_a?(Prism::BlockNode)

    keys = case node.receiver
    when Prism::HashNode then node.receiver.elements.map { _1.key if _1.is_a?(Prism::AssocNode) }
    when Prism::ArrayNode then node.receiver.elements
    end
    first = node.block.parameters&.parameters&.requireds&.first
    return unless keys&.any? && keys.all? { _1.is_a?(Prism::SymbolNode) } && first.is_a?(Prism::RequiredParameterNode)

    made = spans(node.block) { _1.is_a?(Prism::CallNode) && _1.name == :define_method }.map { |call, _| call.arguments&.arguments&.first }
    named = made.all? do |name|
      head, tail = name.parts if name.is_a?(Prism::InterpolatedStringNode) && name.parts.size == 2
      read = tail.statements&.body if tail.is_a?(Prism::EmbeddedStatementsNode)
      head.is_a?(Prism::StringNode) && head.unescaped == "poetry_" && read&.size == 1 &&
        read.first.is_a?(Prism::LocalVariableReadNode) && read.first.name == first.name
    end
    keys.map { "poetry_#{_1.unescaped}" } if made.any? && named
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

  # The pilot host's own files a page is drawn from, each with its text:
  # what stands under app, config, lib and vendor, and its rackups, short
  # of the items' files, the ground (script/ground_reach.rb) and what is
  # made from the items. Its layout, its views, its scripts and its
  # config are around every demo, so what one of them uses reaches every
  # item. The scripts that prove (script, bin) and their tests are not
  # among them: what they run of Poetry is the check and the generators,
  # which are read apart above.
  def host
    @host ||= (Dir.glob("{app,config,lib,vendor}/**/*", base: Catalog::ROOT) + Dir.glob("*.ru", base: Catalog::ROOT)).sort.filter_map do |file|
      next if file.match?(OPAQUE) || Catalog.owners.key?(file) || [ Catalog::SHEET, Catalog::GROUND, Catalog::DERIVED ].any? { file.match?(_1) } ||
              !File.file?(File.join(Catalog::ROOT, file))

      text = File.read(File.join(Catalog::ROOT, file)).scrub
      [ file, file.end_with?(".rb") ? uncommented(text) : text ]
    end
  end

  # Every item's own text: the pilot host's copy of each of its files,
  # and what stands in its folder to be drawn or run (its demo, its
  # probe, a page it shares).
  def items
    @items ||= Catalog.names.to_h do |name|
      files = Catalog.files(name).map { File.join(Catalog::ROOT, _1) } + Dir[File.join(Catalog::ITEMS, name, "*.{erb,rb}")].sort
      [ name, files.reject { _1.match?(OPAQUE) }.select { File.file?(_1) }.map { File.read(_1).scrub }.join("\n") ]
    end
  end

  def namespace(gem) = "Poetry::#{camel(gem.delete_prefix("poetry-"))}"

  def alt(words) = words.map { Regexp.escape(_1) }.join("|")

  # Whether a text holds what +pattern+ looks for; +gem+ is the gem the
  # text stands in, nil for the pilot host's and an item's.
  def hit?(pattern, text, gem) = pattern.is_a?(Regexp) ? text.match?(pattern) : pattern.(text, gem)

  # The scripts of the loaded gems, each with its text.
  def script_texts
    @script_texts ||= loaded.flat_map { Dir[File.join(Catalog::POETRY_ROOT, "gems", _1, "app/javascript/**/*.js")] }.sort.to_h do |file|
      [ file, File.read(file).scrub ]
    end
  end

  # The gems' scripts as what puts a controller on a page as it runs:
  # each with its text, the identifiers written in it, those of a list
  # among them (LISTED), and whether it makes one past those (COMPOSED).
  # An outlet's attribute holds two (data-poetry--core--menu-poetry--core--tabs-outlet).
  # An index's lines that load a controller are left out: they name it to
  # register it, and attach nothing.
  def wired
    @wired ||= script_texts.to_h do |file, text|
      text = text.lines.reject { |line| REGISTERS.any? { line.strip.match?(_1) } }.join if File.basename(file) == "index.js"
      whole = written_out(text)
      tokens = whole.scan(/(?<!\w)poetry--[a-z0-9]+(?:-{1,2}[a-z0-9]+)*/).flat_map { _1.split(/-(?=poetry--)/) }
      [ file, [ text, tokens.uniq, whole.match?(COMPOSED) ] ]
    end
  end

  # A script's text with each attribute it makes from a list of plain
  # words (LISTED) written out in the list's place. A list with // before
  # it on its line may be a comment's, and the code around it takes the
  # attributes from another: it stays as it is.
  def written_out(text)
    text.gsub(LISTED) do
      list = Regexp.last_match
      next list[0] if list.pre_match.rpartition("\n").last.include?("//")

      attributes = list[:words].scan(/[a-z0-9-]+/).map { |word| %("#{list[:made].gsub("${#{list[:name]}}", word)}") }
      "#{list[:before]} [#{attributes.join(", ")}]"
    end
  end

  # A string as it is written: its text, and whether that is all of it.
  # For one made as the code runs, the text it begins with; nil for what
  # is no string.
  def written(node)
    case node
    when Prism::StringNode then [ node.unescaped, true ]
    when Prism::InterpolatedStringNode then [ node.parts.first.is_a?(Prism::StringNode) ? node.parts.first.unescaped : "", false ]
    end
  end

  # What the importmaps pin, the gems' and the pilot host's own
  # (config/importmap.rb), which may pin a script of Poetry's under a
  # specifier of its own, read as written: each specifier pinned to a
  # file by name (@poetry/motion/engine, to poetry/motion-kernel/engine.js),
  # each folder pinned under a specifier (pin_all_from, or a pin whose
  # two ends are made from one name as a loop runs), and the importmaps
  # that could not be read so: one that does not parse, or a pin whose
  # ends are no such strings.
  def pins
    @pins ||= begin
      require "prism"
      exact = Hash.new { |hash, key| hash[key] = [] }
      under = []
      maps = loaded.map { "gems/#{_1}/#{PINS}" }.to_h { [ _1, File.join(Catalog::POETRY_ROOT, _1) ] }
      maps["#{PINS} of the pilot host"] = File.join(Catalog::ROOT, PINS)
      unread = maps.select { |_, file| File.file?(file) }.filter_map do |name, file|
        result = Prism.parse_file(file)
        made = result.failure? ? nil : spans(result.value) { _1.is_a?(Prism::CallNode) && _1.receiver.nil? && %i[pin pin_all_from].include?(_1.name) }
        name unless made&.all? { |call, _| pinned(call, exact, under) }
      end
      [ exact, under, unread ]
    end
  end

  # Reads one pin into +exact+ or +under+; false when it cannot be read.
  def pinned(call, exact, under)
    first, *rest = call.arguments&.arguments
    options = rest.grep(Prism::KeywordHashNode).flat_map(&:elements).grep(Prism::AssocNode).to_h do |pair|
      [ pair.key.is_a?(Prism::SymbolNode) ? pair.key.unescaped : nil, written(pair.value) ]
    end
    if call.name == :pin_all_from
      head = options["under"]
      to = options.fetch("to", head)
      return false unless head&.last && to&.last

      under << [ head.first.chomp("/"), to.first.chomp("/") ]
    else
      name = written(first) or return false
      to = options.key?("to") ? options["to"] : [ "#{name.first}.js", name.last ]
      return false if to.nil? || name.last != to.last

      if name.last then exact[name.first] << to.first
      elsif name.first.end_with?("/") && to.first.end_with?("/") then under << [ name.first.chomp("/"), to.first.chomp("/") ]
      else return false
      end
    end
    true
  end

  # The specifiers a script of a gem can be imported by: what the
  # importmaps pin to it by name, what a folder's pin gives it, and the
  # one its path gives it where a tree's pins follow their folder
  # (@poetry/controllers is poetry-core's tree, @poetry/<name> the tree of
  # that name).
  def specifiers(file)
    stem = file[%r{/app/javascript/(.+)\.js\z}, 1] or return []
    exact, under, = pins
    found = exact.select { |_, targets| targets.include?("#{stem}.js") }.keys
    under.each do |head, to|
      next unless stem.start_with?("#{to}/")

      rest = stem.delete_prefix("#{to}/")
      found << "#{head}/#{rest}"
      found << head if rest == "index"
      found << "#{head}/#{rest.delete_suffix("/index")}" if rest.end_with?("/index")
    end
    if (match = stem.match(%r{\Apoetry/([a-z_-]+)/(.+)\z}))
      tree = match[1] == "core" ? "controllers" : match[1]
      found << "@poetry/#{tree}/#{match[2]}"
      found << "@poetry/#{tree}" if match[2] == "index"
    end
    found.uniq
  end

  # The gems' scripts by what each imports: a specifier as it is written,
  # a path where it is relative, and :any for a script that makes a
  # specifier as it runs.
  def importing
    @importing ||= begin
      by = Hash.new { |hash, key| hash[key] = [] }
      script_texts.each do |file, text|
        by[:any] << file if text.match?(SPECIFIED)
        text.scan(/(?:from\s*|import\s*\(?\s*)["'`]([^"'`]+)["'`]/).flatten.each do |specifier|
          if specifier.start_with?(".")
            found = File.expand_path(specifier, File.dirname(file))
            [ found, "#{found}.js", File.join(found, "index.js") ].each { by[_1] << file }
          else
            by[specifier] << file
          end
        end
      end
      by
    end
  end

  # The scripts of the gems that import a script.
  def importers(file) = (specifiers(file) + [ file, :any ]).flat_map { importing.fetch(_1, []) }.uniq - [ file ]

  # The scripts of the loaded gems and what each imports, by path.
  def imports
    @imports ||= script_texts.keys.each_with_object(script_texts.keys.to_h { [ _1, [] ] }) do |file, by|
      importers(file).each { by[_1] << file }
    end
  end

  # How a file attaches one of +controllers+ (identifiers). By a Symbol
  # of its name (:dock, :"toast-trigger", one of %i[menu popper]), which
  # Poetry resolves against the manifests where a String is a host's own
  # controller: anywhere in a file that calls one of the methods that
  # take such a name (NAMING), since the name may be held and handed on
  # (name = :dock, then controller name), or kept in a constant, which
  # another file may hand on. A method of another name that passes a name
  # on to one of those from another file is not followed. Or by the
  # identifier written out, as an attribute's value or in its name
  # (data-poetry--motion--dock-gap-value), or made where it is used
  # (COMPOSED). A dash may follow the identifier there, so a controller
  # whose name begins with another's (dock-item) is read as the other
  # too.
  def attaching(controllers)
    return [] if controllers.empty?

    short = alt(controllers.flat_map { |id| [ id.split("--").last, id.split("--").last.tr("-", "_") ] }.uniq)
    symbol = /(?<![\w:]):["']?(?:#{short})["']?(?![\w-])|%i\[[^\]]*?(?<![\w-])(?:#{short})(?![\w-])/
    [ /\A(?=[\s\S]*?#{NAMING.source})[\s\S]*?(?:#{symbol.source})|\b[A-Z][A-Z0-9_]*\s*=\s*(?:#{symbol.source})/,
      /(?<!\w)(?:#{alt(controllers)})(?![a-z0-9])|#{COMPOSED.source}/ ]
  end

  # What names one of +scripts+ by a specifier, wherever it is written.
  def loading(scripts)
    named = scripts.flat_map { specifiers(_1) }.uniq
    /["'`](?:#{alt(named)})["'`]|#{SPECIFIED.source}/ if named.any?
  end

  # The scripts a change reaches: each that changed (+changed+), each
  # that names a reached controller (+named+), and every script that
  # imports one, through any chain. A tree's index loads every controller
  # and installs its helpers on every page: a change to it past the
  # controllers it loads (registrations), a controller it names or a name
  # it makes past those lines, or a helper it imports, reaches everything.
  # For that helper it says which script brought it here, and why
  # (+named+), where that is not a change to the helper.
  def reach_scripts(changed, named)
    reached = Set.new
    shared = []
    from = {}
    queue = changed + named.keys
    until queue.empty?
      file = queue.shift
      next unless reached.add?(file)

      path = file.delete_prefix("#{Catalog::POETRY_ROOT}/")
      if File.basename(file) == "index.js"
        shared << path if changed.include?(file)
        shared << "#{path} (#{named[file]}, past the lines that load controllers)" if named.include?(file)
        next
      end
      importers(file).each do |importer|
        shared << "#{path} (loaded on every page#{brought(file, from, changed, named)})" if File.basename(importer) == "index.js" && !file.end_with?("_controller.js")
        from[importer] ||= from.fetch(file, file)
        queue << importer
      end
    end
    [ reached, shared.uniq ]
  end

  # Why a script that stands on every page is reached: the first script
  # it was reached from, and what that one holds of the change.
  def brought(file, from, changed, named)
    return if changed.include?(file)

    first = from.fetch(file, file)
    why = changed.include?(first) ? "changed" : named[first]
    first == file ? ", and #{why}" : ", and reached through #{File.basename(first)}, which #{why}"
  end

  # The helper and the class of each component of the host's Poetry, by
  # component.
  def calls
    @calls ||= begin
      facts = Catalog.host_facts
      by = Hash.new { |hash, key| hash[key] = [] }
      facts["helpers"].each { |helper, (gem, component)| by["#{gem}/#{component}"] << helper }
      facts["classes"].each { |klass, (gem, component)| by["#{gem}/#{component}"] << klass }
      by
    end
  end

  # What a file that uses something reached holds, each with what it
  # says of the file ([pattern, why]):
  #
  # - a helper or a constant of a helpers file, as a word; and where a
  #   helper is reached, a helper's name made as the code runs
  #   (poetry_#{name}), in a gem's file where the file also calls by a
  #   name it holds, in the pilot host's and an item's wherever it is
  #   made, and a call on a view by a name handed to it (HANDED);
  # - a group of translations by its key (poetry.dialog), or a key that
  #   may be any group's (KEYED);
  # - a controller by a Symbol of its name or by its identifier
  #   (attaching);
  # - a reached script by a specifier it is imported by, which a helper
  #   or a template may write into a page as well, and a controller's
  #   class taken by name from an index that gained or lost it;
  # - a name of a gem's library, as a word in its own gem and by its
  #   place (Ui::Menus) elsewhere;
  # - a component by its helper or its class, or in its own gem by its
  #   short class name;
  # - and what the change itself asks to look for (a folder a gem does
  #   not ship, a stylesheet no saved page loads).
  def needles(reach)
    found = reach.extra.dup
    if reach.words.any?
      found << [ /\b(?:#{alt(reach.words)})\b/, "calls a helper that changed" ]
      if reach.words.any? { _1.match?(HELPER) }
        found << [ ->(text, gem) { (text.match?(MADE) && (gem.nil? || text.match?(SENDS))) || text.match?(HANDED) },
                   "may call a helper that changed, by a name it makes" ]
      end
    end
    found << [ /\bpoetry\.(?:#{alt(reach.groups)})\b|#{KEYED.source}/, "names a translation that changed" ] if reach.groups.any?
    attaching(reach.controllers).each { found << [ _1, "attaches a controller that changed" ] }
    loads = loading(reach.scripts.reject { File.basename(_1) == "index.js" })
    found << [ loads, "loads a script that changed" ] if loads
    reach.exports.each do |index, words|
      from, word = loading([ index ]), /\b(?:#{alt(words)})\b/
      found << [ ->(text, _) { text.match?(from) && text.match?(word) }, "takes a controller that changed from an index" ] if from
    end
    if reach.names.any?
      own = reach.names.group_by(&:first).transform_values { |pairs| /\b(?:#{alt(pairs.map(&:last))})\b/ }
      full = /\b(?:#{alt(reach.names.map { |gem, name| "#{namespace(gem).delete_prefix("Poetry::")}::#{name}" })})\b/
      found << [ ->(text, gem) { text.match?(full) || (own.key?(gem) && text.match?(own[gem])) }, "uses a name that changed" ]
    end
    if reach.components.any?
      called = reach.components.flat_map { calls[_1] }
      call = /\b(?:#{alt(called)})\b/ if called.any?
      own = reach.components.group_by { _1.split("/").first }.transform_values do |keys|
        /\b(?:#{alt(keys.map { camel(_1.split("/", 2).last.tr("-", "_")) })})::Component\b/
      end
      found << [ ->(text, gem) { (!call.nil? && text.match?(call)) || (own.key?(gem) && text.match?(own[gem])) }, "renders a component that changed" ]
    end
    found
  end

  # Follows a change through every place a page can be drawn from, until
  # nothing more is reached. First the scripts: a reached controller
  # reaches the scripts that write its identifier, which attach it as
  # they run, and a reached script the scripts that import it, whose
  # controllers are reached in turn. Then the Ruby and the templates: a
  # component's files that use something reached (needles) reach that
  # component, a library file its name, a helper or a constant of a
  # helpers file its word, each of which is then looked for itself; a
  # file that stands under every page, and one of the pilot host's own,
  # reach every item. Last, a reached script that is no controller and
  # that nothing is found to load reaches every item too: there is no
  # telling what runs it.
  def spread(reach)
    unread = pins.last
    reach.shared.concat(unread.map { "#{_1} (its pins could not be read)" }) if reach.changed.any? || reach.controllers.any?
    loop do
      size = reach.size
      wire(reach)
      break if reach.shared.any? || reach.size == size
    end
    until reach.shared.any?
      size = reach.size
      found = needles(reach)
      why = ->(text, gem) { found.find { |pattern, _| hit?(pattern, text, gem) }&.last }
      sources.each { |key, gem, text| reach.components << key if !reach.components.include?(key) && why.(text, gem) }
      drawn.each do |gem, rest, text, kind, what|
        next if kind == :component || (kind == :name && reach.names.include?(what)) || (kind == :word && reach.words.include?(what))

        reason = why.(text, gem) or next
        case kind
        when :name then reach.names << what
        when :word then reach.words << what
        else reach.shared << "gems/#{gem}/#{rest}#{" in #{what}" if what} (#{reason})"
        end
      end
      host.each { |file, text| (reason = why.(text, nil)) && reach.shared << "#{file} of the pilot host (#{reason})" }
      break if reach.size == size
    end
    strand(reach) if reach.shared.empty?
  end

  # One step through the gems' scripts: those that name a reached
  # controller, other than the controller's own, or hold what else the
  # change looks for, or take from an index a controller's class it
  # gained or lost; then everything those and the changed scripts reach.
  def wire(reach)
    ids = reach.controllers.to_a
    wired.each do |file, (text, tokens, makes)|
      next if reach.named.include?(file)

      own = identifier(file)
      if tokens.any? { |token| ids.any? { _1 != own && (token == _1 || token.start_with?("#{_1}-")) } }
        reach.named[file] = "names a controller the change reaches"
      elsif ids.any? && makes
        reach.named[file] = "makes a controller's name as it runs, which may be any controller's"
      elsif reach.extra.any? { |pattern, _| text.match?(pattern) } ||
            reach.exports.any? { |index, words| importers(index).include?(file) && text.match?(/\b(?:#{alt(words)})\b/) }
        reach.named[file] = "names what changed"
      end
    end
    reach.scripts, shared = reach_scripts(reach.changed, reach.named)
    reach.shared.concat(shared)
    reach.controllers.merge(reach.scripts.filter_map { identifier(_1) })
  end

  # The reached scripts nothing is found to load: one that is still
  # there, is no controller (which runs where it is attached) and no
  # index, and that no script of the gems imports and no other file
  # names by a specifier.
  def strand(reach)
    reach.scripts.each do |file|
      next if File.basename(file) == "index.js" || identifier(file) || !File.file?(file) || importers(file).any?

      named = loading([ file ])
      next if named && (sources.any? { |_, _, text| text.match?(named) } || drawn.any? { |_, _, text| text.match?(named) } ||
                        host.any? { |_, text| text.match?(named) } || items.any? { |_, text| text.match?(named) })

      reach.shared << "#{file.delete_prefix("#{Catalog::POETRY_ROOT}/")} (no file was found to load it)"
    end
  end

  # The items a change reaches, and those that build on them or show
  # them: an item whose own files hold what a file that uses something
  # reached holds (:direct, from needles).
  def items_reached(change)
    Catalog.affected(items.select { |_, text| change[:direct].any? { hit?(_1, text, nil) } }.keys)
  end
end
