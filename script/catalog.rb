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
require "securerandom"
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
  # What this repository holds that the pilot host neither draws nor
  # serves a page with: the scripts that prove, the tests, what GitHub
  # and the linter read, the license, a file that keeps a folder.
  OFFSTAGE = %r{\A(?:script|test|\.github)/|\A(?:LICENSE\.txt|\.rubocop\.yml|\.gitattributes)\z|(?:\A|/)\.keep\z}
  # The folders of a gem of Poetry's whose files a host is served as
  # files: its scripts and its assets, and what a build leaves of them.
  SERVED = %w[app/javascript app/assets lib/assets vendor/assets vendor/javascript dist].freeze
  # A gem's files that no host loads.
  QUIET = %r{\A(test|docs?|rakelib|bin|exe|spec|tmp)/|\A[^/]+\.(md|txt)\z|\A(Gemfile|Gemfile\.lock|Rakefile|\.[^/]+)\z|/\.keep\z}
  # The generators: they write a host and draw no page.
  INSTALLING = %r{\Alib/generators/}
  # Where a host loads a gem's files from for their place alone: what is
  # under app and lib, and the config Rails reads from an engine.
  PLACED = %r{\A(?:app|lib)/|\Aconfig/(?:locales|initializers|environments|routes)(?:/|\.rb\z)}
  # The folders of a gem those places stand in, and the one a build
  # leaves its files in, which every gemspec ships as it finds it.
  PLACES = %w[app lib config].freeze
  BUILT = "dist"
  # What the Finder writes into any folder a person opens. Git is told
  # to ignore it and nothing reads it, so it is never work of a
  # checkout, wherever it stands.
  FINDER = ".DS_Store"

  module_function

  # Every item, by name.
  def names
    @names ||= Dir[File.join(ITEMS, "*/item.yml")].map { File.basename(File.dirname(_1)) }.sort
  end

  # One of +parts+ equal parts of the catalog, the +part+th: every item
  # whose place in name order, counted in +parts+, is +part+. Each item is
  # in one part and no other, and the same one for as long as the catalog
  # holds the same names. A library's items sit together in name order, so
  # each part takes its share of every library and no part is the slow one.
  def slice(part, parts)
    names.each_slice(parts).filter_map { _1[part - 1] }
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

  # The pilot host's own files: its layout, controllers, models,
  # configuration, bundle and the rest that is no item's, no copy of
  # Poetry's and nothing poetry:add writes. Every page is drawn and
  # served by them, and no change to one is read for the items it
  # reaches: it reaches every item. They are told by what they are not
  # (OFFSTAGE names what is left out), so a file of a new kind counts.
  def own
    listed, status = Open3.capture2("git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", chdir: ROOT, err: File::NULL)
    raise "git does not say which files #{ROOT} holds, so what its pages are drawn by is not known" unless status.success?

    listed.split("\0").uniq.sort.select do |file|
      next if file.match?(OFFSTAGE) || file.match?(GROUND) || file.match?(DERIVED) || file.match?(SHEET) || owners.key?(file)
      next if (name = file[%r{\Aregistry/items/([^/]+)/}, 1]) && names.include?(name)

      File.file?(File.join(ROOT, file))
    end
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
  # renders, what the pilot host's cache holds for its demo where the
  # item keeps any (cache.json, which config/initializers/item_cache.rb
  # reads), and the same of every community item it builds on or its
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
      # An item that keeps nothing in the host's cache is proven against what it always was.
      kept = File.join(ITEMS, name, "cache.json")
      files << kept if File.file?(kept)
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
    return ->(*command, **given) { Open3.capture2("git", "-C", POETRY_ROOT, *command, err: File::NULL, **given) } unless tree

    held = Open3.capture2("git", "-C", POETRY_ROOT, "rev-parse", "--absolute-git-dir", err: File::NULL).first.strip
    apart = { "GIT_INDEX_FILE" => "#{tree}.index", "GIT_OPTIONAL_LOCKS" => "0" }
    lambda do |*command, **given|
      Open3.capture2(apart, "git", "--git-dir", held, "--work-tree", tree, "-c", "core.fsmonitor=false", *command, chdir: tree, err: File::NULL, **given)
    end
  end

  # The gems the pilot host loads (Gemfile), and the umbrella gem itself.
  def loaded
    @loaded ||= File.read(File.join(ROOT, "Gemfile")).scan(/\bpoetry-[a-z_]+\b/).uniq
  end

  # What a gem ships, as its gemspec lists it: the files a host that
  # installs the gem has. nil when the gemspec cannot be read.
  def shipped(gem)
    (@shipped ||= {}).fetch(gem) do
      spec = Gem::Specification.load(File.join(POETRY_ROOT, "gems", gem, "#{gem}.gemspec"))
      @shipped[gem] = spec&.files&.to_set
    end
  end

  # The folder a file stands in that its gem ships nothing of, where no
  # host can count on the file: the outermost such folder (eval, for
  # eval/arms/list/poetry.html.erb), from the nearest that is still there
  # for a file that is gone. nil when the gem ships from the folder, or
  # the folder is one a host loads from for its place alone (PLACED). The
  # pilot host reads Poetry from its checkout and has such a file, so one
  # in a folder the gem ships from, or one a host loads unasked, is read
  # as any other file is, and what names the folder (a path a file is
  # read by) is reached. A file at the gem's root is read as any other
  # too: the gemspec is one, and says what the gem loads and what it
  # needs.
  def unshipped(gem, rest)
    listed = shipped(gem)
    return if listed.nil? || listed.empty? || rest.match?(PLACED)

    root = File.join(POETRY_ROOT, "gems", gem)
    ships = ->(folder) { listed.any? { _1.start_with?("#{folder}/") } }
    folder = File.dirname(rest)
    folder = File.dirname(folder) until folder == "." || File.directory?(File.join(root, folder))
    return if folder == "." || ships.(folder)

    folder = File.dirname(folder) until File.dirname(folder) == "." || ships.(File.dirname(folder))
    folder
  end

  # Forgets what was read of Poetry's gems, for a run that changes the
  # checkouts as it goes.
  def forget_gems
    @loaded = @shipped = nil
  end

  # Whether a file git does not hold, at +path+ in Poetry's checkout,
  # is one a host reads all the same, so that the file rules would read
  # a change to it (script/poetry_reach.rb). No list of folders says
  # so, for a list goes stale: the answer is the rules' own. A file
  # under the family's lib is read, and one in a gem the host loads when
  # it stands under dist, where a build leaves what the gem then ships
  # as it finds it, or where the gem would ship a file in its place: it
  # is not one no host loads (QUIET), and its folder is one the gem
  # ships from or a host loads from for its place alone (unshipped). So
  # an icon beside the icons counts, and a file under vendor, and
  # nothing under node_modules or coverage. A .DS_Store never does.
  def read?(path)
    return false if File.basename(path) == FINDER
    return true if path.start_with?("lib/")

    gem, rest = path.match(%r{\Agems/([^/]+)/(.+)\z})&.captures
    return false unless gem && loaded.include?(gem)

    rest.start_with?("#{BUILT}/") || (!rest.match?(QUIET) && unshipped(gem, rest).nil?)
  end

  # Where git is asked for the files it ignores under +root+: the
  # family's lib, and of each gem the host loads the files at its root
  # and the folders a file could be read in (read?). A folder at a gem's
  # root that no host loads from, or that the gem ships nothing of and
  # no host loads from for its place, holds no such file however deep,
  # and is not walked: node_modules is one.
  def read_places(root)
    places = File.directory?(File.join(root, "lib")) ? [ "lib" ] : []
    loaded.each do |gem|
      home = File.join(root, "gems", gem)
      next unless File.directory?(home)

      listed = shipped(gem)
      places << ":(glob)gems/#{gem}/*"
      Dir.children(home).sort.each do |top|
        next unless File.directory?(File.join(home, top)) && !"#{top}/".match?(QUIET)

        ships = listed.nil? || listed.empty? || listed.any? { _1.start_with?("#{top}/") }
        places << "gems/#{gem}/#{top}" if top == BUILT || PLACES.include?(top) || ships
      end
    end
    places
  end

  # The files Poetry's checkout holds that git ignores and a host reads
  # all the same (read?), as a build that was stopped leaves its
  # scripts in dist/. They are work of the checkout as much as a file
  # that is not committed. +tree+ is a copy of the checkout to read
  # instead. nil when git cannot list them: a listing that failed is
  # not an empty one. A repository of its own that stands there is
  # listed as git lists it, by its folder with a slash after it, and
  # none of its files: what it holds is read with the work (work).
  def left(tree = nil)
    root = tree || POETRY_ROOT
    places = read_places(root)
    return [] if places.empty?

    out, status = poetry_git(tree).("ls-files", "--others", "--ignored", "--exclude-standard", "-z", "--", *places)
    return unless status.success?

    out.split("\0").select { read?(_1) && (_1.end_with?("/") || File.file?(File.join(root, _1)) || File.symlink?(File.join(root, _1))) }.sort
  end

  # The folders of Poetry's checkout that hold nothing, where a host
  # asks whether the folder is there: under dist, which a gem serves its
  # built scripts from once the folder stands, and where a host loads
  # from for the place alone (PLACED). Git knows nothing of an empty
  # folder, so it is work by its name. The generators aside: they copy
  # files into a host and draw no page, and whether an item still
  # installs is --install's question. A folder that holds a .DS_Store
  # alone holds nothing.
  def hollow(tree = nil)
    root = tree || POETRY_ROOT
    homes = [ [ "", %w[lib] ] ] + loaded.map { [ "gems/#{_1}/", PLACES + [ BUILT ] ] }
    folders = homes.flat_map { |home, tops| tops.flat_map { |top| Dir.glob("#{home}#{top}/**/", File::FNM_DOTMATCH, base: root) } }
    folders.map { _1.chomp("/") }.uniq.sort.select do |folder|
      inside = "#{folder.sub(%r{\Agems/[^/]+/}, "")}/"
      (inside.start_with?("#{BUILT}/") || inside.match?(PLACED)) && !inside.match?(INSTALLING) && (Dir.children(File.join(root, folder)) - [ FINDER ]).empty?
    end
  end

  # Every file under +folder+, through the links it holds, each by the
  # path it really stands at.
  def under(folder, seen = Set.new)
    real = File.realpath(folder)
    return [] unless seen.add?(real)

    Dir.children(real).sort.flat_map do |name|
      path = File.join(real, name)
      File.directory?(path) ? under(path, seen) : [ path ]
    end
  end

  # What stands behind the link at +link+ in the checkout under +root+
  # that git does not answer for: git holds a link as the path it names
  # and nothing of what is there. nil when it leads to files of the
  # checkout whose content is told already (+known+: the ones git
  # holds, the new ones, the ignored ones a host reads); else a word
  # for where it leads, with a digest of every file there that is not.
  def behind(root, link, known)
    home = "#{File.realpath(root)}/"
    target = File.realpath(File.join(root, link))
    files = File.directory?(target) ? under(target) : [ target ]
    return "leads to an empty folder" if files.empty?

    named = files.map { _1.start_with?(home) ? _1.delete_prefix(home) : _1 }
    loose = named.zip(files).reject { |name, file| file.start_with?(home) && known.include?(name) }
    "leads to #{digest(loose.sort.map { |name, file| "#{name} #{file_digest(file)}" }.join("\n"))[0, 16]}" if loose.any?
  rescue SystemCallError
    "leads nowhere"
  end

  # What stands in the repository at +folder+, one that is inside the
  # checkout and is not the checkout's: git lists it as one entry and
  # nothing of what it holds, as it holds a link by the path it names.
  # A word that is another when a file there is: a digest of every
  # file under it, through its links, each by its path and content.
  # What git keeps of the repository itself (.git) is no file a host
  # reads, and changes when git is only asked a question.
  def held_in(folder)
    real = File.realpath(folder)
    files = (Dir.children(real) - [ ".git" ]).sort.flat_map do |name|
      path = File.join(real, name)
      File.directory?(path) ? under(path) : [ path ]
    end
    return "holds nothing" if files.empty?

    "holds #{digest(files.sort.map { "#{_1.delete_prefix("#{real}/")} #{file_digest(_1)}" }.join("\n"))[0, 16]}"
  rescue SystemCallError
    "is not there"
  end

  # What Poetry's checkout holds that its commit does not, each thing
  # with what tells it from any other state of it: [the path, what it
  # is, a word for its state]. Read here, not from git's status, which
  # says less than a host reads:
  #
  # - "changed": a file git holds that changed, or one that came or
  #   went, and under no path the difference itself;
  # - "new": a new file git does not ignore, with its content: status
  #   names it and says nothing more, names only the folder when the
  #   folder is new, and names nothing when it is set to show no new
  #   files. And a file git ignores that a host reads (left);
  # - "empty": an empty folder where a host asks for one (hollow);
  # - "kept": a file git was told to skip or to assume unchanged, whose
  #   content is not what git holds: status and diff both pass over it;
  # - "link": a link, with what stands behind it where git does not
  #   answer for that (behind);
  # - "repository": a repository of its own inside the checkout, a
  #   new one or one git holds as a module, with what stands in it
  #   (held_in): git lists its folder and none of its files, so a
  #   file changed there changes nothing git says.
  #
  # +tree+ is a copy of the checkout's files to read instead, and
  # +since+ the commit to read it against. nil when git cannot list the
  # work: a listing that failed is not an empty one.
  def work(tree = nil, since: "HEAD")
    root = tree || POETRY_ROOT
    git = poetry_git(tree)
    asked = [ [ "diff", "--no-renames", "--name-status", since ], [ "diff", "--no-renames", since ],
              %w[ls-files --others --exclude-standard -z], %w[ls-files -s -v -z] ].map { git.(*_1) }
    ignored = left(tree)
    return unless ignored && asked.all? { _2.success? }

    changed, difference, new, index = asked.map(&:first)
    held = index.split("\0").filter_map { _1.match(/\A(\S) (\d+) (\h+) \d\t(.+)\z/m)&.captures }
    found = changed.lines.map { |line| line.chomp.split("\t", 2).then { |how, file| [ file, "changed", how ] } }
    found << [ "", "changed", digest(difference) ] unless difference.empty?
    # A repository of its own is listed by its folder, with a slash after it.
    nested, apart = (new.split("\0") | ignored).sort.partition { _1.end_with?("/") }
    found.concat(apart.map { [ _1, "new", file_digest(File.join(root, _1)) ] })
    found.concat(hollow(tree).map { [ "#{_1}/", "empty", "" ] })

    flagged = held.select { |tag, _, _, _| tag.match?(/[a-zS]/) }
    there = flagged.select { |_, _, _, file| File.file?(File.join(root, file)) }
    now, read = git.("hash-object", "--stdin-paths", stdin_data: there.map { "#{_1.last}\n" }.join)
    return unless read.success? && now.lines.size == there.size

    as_is = there.map(&:last).zip(now.lines.map(&:strip)).to_h
    flagged.each { |_, _, was, file| found << [ file, "kept", as_is[file] || "gone" ] unless as_is[file] == was }

    # A link git holds, a new one, and one that stands where git holds a file.
    known = held.map(&:last).to_set.merge(apart)
    links = held.select { _2 == "120000" }.map(&:last) | (apart + found.map(&:first)).select { File.symlink?(File.join(root, _1)) }
    links.sort.each { |link| (leads = behind(root, link, known)) && found << [ link, "link", leads ] }
    nested |= held.select { _2 == "160000" }.map { "#{_1.last}/" }
    nested.sort.each { found << [ _1, "repository", held_in(File.join(root, _1)) ] }
    found
  end

  # The Poetry the pilot host runs: its checkout's commit, marked when
  # the checkout holds work the commit does not (work); the lock file's
  # digest when the family is installed gems. Read once, and again when
  # +fresh+.
  def poetry(fresh: false)
    @poetry = nil if fresh
    @poetry ||= poetry_of || "gems-#{file_digest(File.join(ROOT, "Gemfile.lock"))[0, 12]}"
  end

  # The name of the Poetry in the checkout, or in +tree+, a copy of its
  # files: the same name wherever the same files stand, and the bare
  # commit where nothing but the commit does. nil where Poetry is no
  # checkout. Where git cannot list the work, a name no other reading
  # gives, this one's next included: no proof is read as made on a
  # checkout nobody could read.
  def poetry_of(tree = nil)
    head, status = poetry_git(tree).("rev-parse", "HEAD")
    return unless status.success?

    held = work(tree) or return "#{head[0, 12]}+unlisted-#{SecureRandom.hex(4)}"
    held.empty? ? head[0, 12] : "#{head[0, 12]}+#{digest(held.map { "#{_1.join(" ")}\n" }.join)[0, 8]}"
  end

  # What makes the Poetry the host runs more than its commit, for a
  # person to read: the paths of the work its checkout holds, or why
  # they cannot be said. nil when it is the commit and nothing else.
  def unsettled
    return unless poetry.include?("+")

    held = work or return "git cannot list the work its checkout holds"
    held.map(&:first).reject(&:empty?).uniq.sort
  end

  # Why no proof is made on the Poetry the host runs as it stands, as
  # a line for whoever asked for one: its name is more than its
  # commit, and a proof recorded under that name stands only as long
  # as the work that makes it. A file an editor leaves beside a test
  # is such work, and once it is gone every item proven while it
  # stood owes its proof again. nil when Poetry is its commit and
  # nothing else, and when +on_work+ says the work is what to prove
  # on.
  def unprovable(on_work: false)
    held = unsettled or return
    return if on_work

    if held.is_a?(Array)
      held = "its checkout holds work that no commit has (#{held.first(12).join(", ")}#{" and #{held.size - 12} more" if held.size > 12})"
    end
    "Poetry is #{poetry} and not its commit alone, for #{held}. A proof made now is recorded on that work, and is owed again " \
      "once the work changes or goes: commit the work or take it away, or give --on-work to prove on it as it stands."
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
