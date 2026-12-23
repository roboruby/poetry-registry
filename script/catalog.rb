# frozen_string_literal: true

# What the scripts that work on part of the catalog share: which items
# there are and what each builds on, which items a change reaches, what an
# item is proven against, and what the pilot host knows, kept between runs.
#
# An item stands apart from the others by rule: its files, slots, classes
# and keyframes carry its name, and its stylesheet reaches only itself. So
# a change to one item can reach only that item and the ones that build on
# it or show it in a demo, and those are all a change has to prove again.
# What every item stands on is the exception. A change to Poetry, or to
# the pilot host's copies of Poetry's files (GROUND), is read for the
# items it can reach (script/poetry_reach.rb, script/ground_reach.rb); a
# change to the rest (the pilot host's own layout, the bundle, these
# scripts) proves every item again.
require "digest"
require "fileutils"
require "json"
require "open3"
require "set"
require "yaml"

module Catalog
  ROOT = File.expand_path("..", __dir__)
  ITEMS = File.join(ROOT, "registry/items")
  OUT = File.join(ROOT, "public/r")
  # The Poetry checkout the Gemfile reads the family from.
  POETRY_ROOT = ENV.fetch("POETRY_ROOT") { File.expand_path("../poetry", ROOT) }
  # Where the pilot host's facts are kept between runs, and which facts
  # they are: an answer kept in an earlier form is asked for again.
  FACTS = File.join(ROOT, "tmp/registry/host.json")
  FACTS_FORM = "2"
  # What poetry:add writes for whichever item is added, and what is made
  # from the items: a change there is no item's own and no shared ground.
  DERIVED = %r{\A(public/r/|config/poetry_components\.yml\z|config/controllers_manifest\.json\z|THIRD_PARTY_NOTICES\.md\z|
                  app/assets/tailwind/application\.css\z|app/assets/builds/|config/importmap\.rb\z|tmp/|log/|.*\.md\z)}x
  # The pilot host's copy of an item's stylesheet.
  SHEET = %r{\Aapp/assets/tailwind/poetry/community/([a-z0-9-]+)\.css\z}
  # The ground: what poetry:install writes into the pilot host from
  # Poetry, which every demo is drawn with. Its copies of Poetry's styles,
  # the stylesheet entry that imports them (whose lines importing an
  # item's stylesheet are the item's), the agent skills and AGENTS.md. The
  # record keeps it as each item was proven on it (script/ground_reach.rb).
  GROUND = %r{\A(app/assets/tailwind/poetry/[^/]+|app/assets/tailwind/application\.css|AGENTS\.md|
                 \.(claude|agents)/skills/poetry(-design|-component)?/.+)\z}x
  # The folders of a gem of Poetry's whose files a host is served as
  # files: its scripts and its assets, and what a build leaves of them.
  SERVED = %w[app/javascript app/assets lib/assets vendor/assets vendor/javascript dist].freeze
  # The folders of a gem of Poetry's, and of the gem that gathers them,
  # that a host reads files from: what it loads, and what it is served.
  READ = %w[app lib config vendor/assets vendor/javascript dist].freeze

  module_function

  # Every item, by name.
  def names
    @names ||= Dir[File.join(ITEMS, "*/item.yml")].map { File.basename(File.dirname(_1)) }.sort
  end

  # An item's item.yml.
  def declared(name)
    (@declared ||= {})[name] ||= YAML.safe_load_file(File.join(ITEMS, name, "item.yml"))
  end

  # The community items an item builds on or shows in its demo. The
  # Poetry components it builds on are the build's to work out, and are
  # not items of this catalog.
  def needs(name)
    (Array(declared(name)["registryDependencies"]) + Array(declared(name)["demoDependencies"])).uniq & names
  end

  # The items that build on any of +of+ or show one in a demo, directly
  # or through another item.
  def dependents(of)
    above = Hash.new { |hash, key| hash[key] = [] }
    names.each { |name| needs(name).each { above[_1] << name } }
    reached = Set.new
    queue = of.dup
    while (name = queue.shift)
      above[name].each { queue << _1 if reached.add?(_1) }
    end
    (reached - of).to_a.sort
  end

  # What a change to +of+ has to prove again: those items and their dependents.
  def affected(of)
    (of + dependents(of)).uniq.sort
  end

  # The item each of the pilot host's copies belongs to, by path.
  def owners
    @owners ||= Dir.glob("*/files/**/*", base: ITEMS).to_h do |file|
      name, _, target = file.split("/", 3)
      [ target, name ]
    end
  end

  # The items whose files changed since +since+ (a revision; the work not
  # committed counts too), the changed files that are no one item's and
  # that every item stands on, and the changed files of the ground, whose
  # change script/ground_reach.rb reads. A file that moved changed at the
  # path it left as much as at the one it took, so both are listed.
  def changed(since: "HEAD")
    tracked, status = Open3.capture2("git", "diff", "--name-only", "--no-renames", since, chdir: ROOT, err: File::NULL)
    abort "#{since} is no revision of this repository" unless status.success?
    new, = Open3.capture2("git", "ls-files", "--others", "--exclude-standard", chdir: ROOT)
    items = Set.new
    shared = []
    ground = []
    (tracked.lines + new.lines).map(&:chomp).uniq.each do |file|
      if (name = file[%r{\Aregistry/items/([^/]+)/}, 1]) then names.include?(name) ? items << name : shared << file
      elsif (name = file[SHEET, 1] || owners[file]) then items << name
      elsif file.match?(GROUND) then ground << file
      elsif !file.match?(DERIVED) then shared << file
      end
    end
    [ items.to_a.sort, shared.sort, ground.sort ]
  end

  # The files an item writes in a host, as the pilot host holds them.
  def files(name)
    @files ||= owners.group_by(&:last).transform_values { |pairs| pairs.map(&:first).sort }
    @files.fetch(name, [])
  end

  # Forgets what was read, for a script that changes items as it runs.
  def forget
    @names = @declared = @owners = @files = @renders = @carried = nil
  end

  def digest(text) = Digest::SHA256.hexdigest(text)

  def file_digest(file) = File.file?(file) ? Digest::SHA256.file(file).hexdigest : ""

  def about(name) = File.join(OUT, "about", "#{name}.json")

  # What an item's demo is proven against: what the item carries (its
  # version, which leaves out the pin of its origin), its type and its
  # screenshot's size, which a frame is cut to, its demo, the pilot
  # host's copy of each of its files and of its stylesheet, which is what
  # renders, and the same of every community item it builds on or its
  # demo uses besides. What only describes the item (the origin's pin, a
  # trait) is left out: nothing a demo draws follows it.
  #
  # Items that build on each other in a ring are proven against one
  # thing together: what each of them carries, and what any of them
  # builds on outside the ring. So a change to one of them is a change
  # to all, and the answer is the same whichever item is asked first.
  def renders(name)
    @renders ||= {}
    rings(name) { |ring| stamp(ring) } unless @renders.key?(name)
    @renders[name]
  end

  # What an item carries of what its demo is proven against, and the
  # built items it builds on or its demo uses, by name.
  def carried(name)
    (@carried ||= {})[name] ||= begin
      item = JSON.parse(File.read(about(name)))
      shot = item.dig("meta", "screenshot") || {}
      parts = [ item.dig("meta", "version"), item["type"], shot["width"], shot["height"] ].map(&:to_s)
      files = [ File.join(ITEMS, name, "demo.html.erb"), File.join(ITEMS, name, "probe.rb"),
                File.join(ROOT, "app/assets/tailwind/poetry/community/#{name}.css"),
               *item.fetch("files", []).map { File.join(ROOT, _1["target"]) } ]
      below = Array(item["registryDependencies"]) + Array(item.dig("meta", "demoDependencies"))
      [ parts + files.map { file_digest(_1) }, below.uniq.select { File.file?(about(_1)) }.sort ]
    end
  end

  # Keeps what the items of +ring+ are proven against. One item that
  # nothing below it leads back to: what it carries, and what each
  # item below it is proven against. Several that reach each other, or
  # one that names itself: what all of them carry, by name, and what is
  # below any of them outside the ring, with each item's own name, so
  # no two of them answer alike.
  def stamp(ring)
    alone = ring.first
    if ring.size == 1 && !carried(alone).last.include?(alone)
      parts, below = carried(alone)
      return @renders[alone] = digest((parts + below.map { @renders.fetch(_1) }).join(" "))[0, 16]
    end

    outside = ring.flat_map { carried(_1).last }.uniq.sort - ring
    together = digest((ring.sort.flat_map { [ _1, *carried(_1).first ] } + outside.map { @renders.fetch(_1) }).join(" "))
    ring.each { @renders[_1] = digest("#{together} #{_1}")[0, 16] }
  end

  # Yields the rings +name+ stands on that are not kept yet, each after
  # the ones below it: the items that reach each other through what
  # they build on, and every other item as a ring of one. An item whose
  # ring is found is kept at once, so one that is seen and not kept is
  # still open, and leads back to where it was first met.
  def rings(name, &found)
    seen = {}
    open = []
    walk = lambda do |item|
      low = seen[item] = seen.size
      open << item
      carried(item).last.each do |under|
        next if @renders.key?(under)

        low = [ low, seen.fetch(under) { walk.(under) } ].min
      end
      found.(open.slice!(open.index(item)..)) if low == seen[item]
      low
    end
    walk.(name)
  end

  # What the rules are held against: the item as built, what a site
  # shows of it, and its demo.
  def describes(name)
    files = [ File.join(OUT, "#{name}.json"), about(name), File.join(ITEMS, name, "demo.html.erb") ]
    digest(files.map { file_digest(_1) }.join(" "))[0, 16]
  end

  # Asks git about Poetry's checkout. Given a +tree+, a copy of the
  # checkout's files that stands elsewhere, git reads the copy as the
  # checkout's work, with what the checkout holds committed and through
  # an index of the copy's own (+tree+.index, taken from the checkout
  # with the files), so that nothing is written in the checkout.
  def poetry_git(tree = nil)
    return ->(*command) { Open3.capture2("git", "-C", POETRY_ROOT, *command, err: File::NULL) } unless tree

    held = Open3.capture2("git", "-C", POETRY_ROOT, "rev-parse", "--absolute-git-dir", err: File::NULL).first.strip
    apart = { "GIT_INDEX_FILE" => "#{tree}.index", "GIT_OPTIONAL_LOCKS" => "0" }
    lambda do |*command|
      Open3.capture2(apart, "git", "--git-dir", held, "--work-tree", tree, "-c", "core.fsmonitor=false", *command, chdir: tree, err: File::NULL)
    end
  end

  # The files Poetry's checkout holds that git ignores and a host reads
  # all the same: what stands in the folders a host loads a gem from or
  # is served (READ), as a build that was stopped leaves its scripts in
  # dist/. They are work of the checkout as much as a file that is not
  # committed. +tree+ is a copy of the checkout to read instead.
  def left(tree = nil)
    root = tree || POETRY_ROOT
    folders = Dir.glob("{gems/*/,}{#{READ.join(",")}}", base: root).select { File.directory?(File.join(root, _1)) }.sort
    return [] if folders.empty?

    out, status = poetry_git(tree).("ls-files", "--others", "--ignored", "--exclude-standard", "-z", "--", *folders)
    status.success? ? out.split("\0").select { File.file?(File.join(root, _1)) }.sort : []
  end

  # The Poetry the pilot host runs: its checkout's commit, marked when
  # the checkout holds work that is not committed, the files git ignores
  # that a host reads among it (left); the lock file's digest when the
  # family is installed gems. Read once, and again when +fresh+.
  def poetry(fresh: false)
    @poetry = nil if fresh
    @poetry ||= poetry_of || "gems-#{file_digest(File.join(ROOT, "Gemfile.lock"))[0, 12]}"
  end

  # The name of the Poetry in the checkout, or in +tree+, a copy of its
  # files: the same name wherever the same files stand. nil where
  # Poetry is no checkout.
  def poetry_of(tree = nil)
    git = poetry_git(tree)
    head, status = git.("rev-parse", "HEAD")
    return unless status.success?

    # Where no ignored file is read, nothing is added, and the checkout is named as it always was.
    work = git.("status", "--porcelain").first + git.("diff", "HEAD").first +
           left(tree).map { "#{_1} #{file_digest(File.join(tree || POETRY_ROOT, _1))}\n" }.join
    work.empty? ? head[0, 12] : "#{head[0, 12]}+#{digest(work)[0, 8]}"
  end

  # What the pilot host knows, read once through Rails. "components":
  # what Poetry's registry says of the host's own components, by path
  # (community/tool_ui_video), the facts a page shows before anyone
  # installs. "helpers" and "classes": every view helper and component
  # class the Poetry gems ship, each with its gem and its component.
  # "shipped": the names the gems ship, which a community item may never
  # take. "view_helpers": the view helpers a Rails app with the Poetry
  # family has before any community item (script/naming.rb): "all" is
  # every name a view answers to, "named" leaves out what every Ruby
  # object answers to.
  #
  # The answer is kept with what it was read from: the Poetry the host
  # runs, its lock file, every file of the host's community components
  # and of its own helpers. A run over part of the catalog reads the kept
  # answer while those stand, and so starts no Rails; a run over all of
  # it (+fresh+) always asks again.
  def host_facts(fresh: false)
    return @host_facts if @host_facts && !fresh

    read = Dir[File.join(ROOT, "app/{components/community,helpers}/**/*")].select { File.file?(_1) }.sort
    stands_on = digest([ FACTS_FORM, poetry, file_digest(File.join(ROOT, "Gemfile.lock")), *read.map { file_digest(_1) } ].join(" "))
    unless fresh
      kept = File.file?(FACTS) ? JSON.parse(File.read(FACTS)) : {}
      return @host_facts = kept["facts"] if kept["stands_on"] == stands_on
    end

    output, status = Open3.capture2("bin/rails", "runner", <<~RUBY, chdir: ROOT)
      gems = { "poetry-ui" => Poetry::Ui, "poetry-charts" => (Poetry::Charts if defined?(Poetry::Charts)),
               "poetry-motion" => (Poetry::Motion if defined?(Poetry::Motion)),
               "poetry-island" => (Poetry::Island if defined?(Poetry::Island)) }.compact
      helpers = {}
      classes = {}
      shipped = []
      gems.each do |gem, mod|
        registry = YAML.safe_load_file(mod.root.join(Poetry::Core::Registry::RELATIVE_PATH))
        (registry["components"] || {}).each do |path, entry|
          component = path.split("/")[2].tr("_", "-")
          helper = Poetry::Core::Registry.helper_for(path, entry || {})
          helpers[helper] = [gem, component] if helper
          classes[path.camelize] = [gem, component]
        end
        next if gem == "poetry-island"

        shipped.concat((registry["components"] || {}).keys.map { |path| path.split("/", 3).last.tr("/_", "--") })
        shipped.concat((registry["blocks"] || {}).keys)
      end
      entries = Poetry::Core::HostComponents.registry(root: Rails.root).entries
      components = entries.transform_values { |entry| entry.slice("helper", "options", "styles", "slots", "agent_rules") }
      view = ApplicationController.helpers
      items = Poetry::Core::HostHelpers.sync_now!
      all = (view.methods + view.private_methods).map(&:to_s).grep(/\\A[a-z_][a-z0-9_]*[?!]?\\z/).uniq - items
      every = (Object.instance_methods + Object.private_instance_methods).map(&:to_s)
      puts JSON.generate("components" => components, "helpers" => helpers, "classes" => classes, "shipped" => shipped.uniq,
                         "view_helpers" => { "all" => all.sort, "named" => (all - every).sort })
    RUBY
    abort "could not read the pilot host" unless status.success?
    facts = JSON.parse(output.lines.last)
    FileUtils.mkdir_p(File.dirname(FACTS))
    File.write(FACTS, JSON.generate("stands_on" => stands_on, "facts" => facts))
    @host_facts = facts
  end
end
