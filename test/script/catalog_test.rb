# frozen_string_literal: true

# script/catalog.rb: which items a change to the pilot host's files
# reaches, and what each item is proven against. Plain Ruby, with no
# host to start; the host a test reads is made here, with git:
#
#   ruby test/script/catalog_test.rb
require "minitest/autorun"
require_relative "made_host"

class CatalogTest < Minitest::Test
  include MadeHost

  # A host made for the test and committed, as git holds it once the block
  # that is given has changed it: what Catalog.changed lists since then.
  def changed(files: {}, items: {})
    Dir.mktmpdir do |dir|
      git = lambda do |*command|
        system("git", "-C", dir, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command,
               out: File::NULL, exception: true)
      end
      host(dir, files: files, items: items)
      git.("init", "--quiet")
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "As it was")
      yield dir, git
      standing(dir) { Catalog.changed }
    end
  end

  def test_a_file_that_moves_changed_at_the_path_it_left_and_at_the_one_it_took
    probe = "expect(page).to have_text(\"Plain.\")\nexpect(page).to have_no_text(\"Fancy.\")\n"
    items = { "left" => { "demo.html.erb" => "<p>Plain.</p>\n", "probe.rb" => probe }, "took" => "<p>Plain.</p>\n", "still" => "<p>Plain.</p>\n" }
    reached, shared, = changed(items: items) { |_, git| git.("mv", "registry/items/left/probe.rb", "registry/items/took/probe.rb") }
    assert_equal %w[left took], reached
    assert_empty shared
    reached, shared, = changed(files: { "app/views/pilot/_frame.html.erb" => "<main>\n  <%= yield %>\n</main>\n" }, items: items) do |_, git|
      git.("mv", "app/views/pilot/_frame.html.erb", "registry/items/took/together.html.erb")
    end
    assert_equal %w[took], reached
    assert_equal %w[app/views/pilot/_frame.html.erb], shared, "what every item stood on is gone from where it was"
  end

  def test_a_change_is_an_items_the_grounds_or_every_items
    items = { "one" => { "demo.html.erb" => "<p>One.</p>\n", "files/app/components/community/one/component.rb" => "One = 1\n" }, "two" => "<p>Two.</p>\n" }
    files = { "app/assets/tailwind/poetry/theme.css" => ":root {}\n", "config/routes.rb" => "Rails.application.routes.draw {}\n", "README.md" => "A host.\n" }
    reached, shared, ground = changed(files: files, items: items) do |dir, _|
      write(dir, "app/components/community/one/component.rb" => "One = 2\n", "app/assets/tailwind/poetry/theme.css" => ":root { color: red }\n",
                 "config/routes.rb" => "Rails.application.routes.draw { root \"pilot#index\" }\n", "README.md" => "A host, said again.\n",
                 "registry/items/two/probe.rb" => "expect(page).to have_text(\"Two.\")\n")
    end
    assert_equal %w[one two], reached
    assert_equal %w[config/routes.rb], shared
    assert_equal %w[app/assets/tailwind/poetry/theme.css], ground
  end

  MOTION = "gems/poetry-motion"

  # Poetry's checkout made for a test and committed, with a gem the host
  # loads, which ships what git holds of it (poetry-motion), and one the
  # host does not load (poetry-figma). Yields the checkout, a way to ask
  # git of it, and a folder beside it.
  def checkout
    Dir.mktmpdir do |dir|
      poetry = File.join(dir, "poetry")
      write(poetry, ".gitignore" => "dist/\nnode_modules/\ncoverage/\ntmp/\nlocal.*\n.DS_Store\n", "lib/poetry.rb" => "module Poetry; end\n",
                    "#{MOTION}/poetry-motion.gemspec" => gemspec("poetry-motion"), "#{MOTION}/lib/poetry/motion.rb" => "MOTION = 1\n",
                    "#{MOTION}/app/javascript/poetry/motion/index.js" => "export {}\n", "#{MOTION}/icons/star.svg" => "<svg/>\n",
                    "#{MOTION}/vendor/javascript/spring.js" => "export {}\n", "#{MOTION}/test/motion_test.rb" => "# a test\n",
                    "#{MOTION}/lib/generators/poetry/motion/install_generator.rb" => "# installs\n", "gems/poetry-figma/lib/poetry/figma.rb" => "FIGMA = 1\n")
      git = lambda do |*command|
        system("git", "-C", poetry, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command,
               out: File::NULL, exception: true)
      end
      git.("init", "--quiet")
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "As it is")
      host(File.join(dir, "host"))
      standing(File.join(dir, "host"), poetry: poetry) { yield poetry, git, File.join(dir, "outside") }
    end
  end

  def test_poetry_is_named_with_the_files_git_ignores_that_a_host_reads
    checkout do |poetry|
      clean = Catalog.poetry
      assert_match(/\A\h{12}\z/, clean, "a checkout with nothing but what is committed goes by its commit, as it always did")
      assert_empty Catalog.left

      # Where no host reads: a folder no host loads from, one the gem ships nothing of, a gem the host does not load, the checkout's own root.
      write(poetry, "#{MOTION}/node_modules/kept/index.js" => "kept\n", "#{MOTION}/tmp/cache.rb" => "CACHE = 1\n", "#{MOTION}/test/local.rb" => "LOCAL = 1\n",
                    "#{MOTION}/coverage/index.html" => "<p>All of it.</p>\n", "#{MOTION}/extras/local.rb" => "LOCAL = 2\n", "#{MOTION}/config/local.rb" => "LOCAL = 3\n",
                    "gems/poetry-figma/lib/local.rb" => "LOCAL = 4\n", "tmp/local.rb" => "LOCAL = 5\n", "local.rb" => "LOCAL = 6\n")
      assert_empty Catalog.left
      assert_equal clean, Catalog.poetry(fresh: true), "a file git ignores where no host reads leaves Poetry under its name"

      # What the Finder leaves in a folder a person opened, wherever that is.
      write(poetry, [ "", "lib/", "#{MOTION}/", "#{MOTION}/app/", "#{MOTION}/icons/", "#{MOTION}/lib/poetry/" ].to_h { [ "#{_1}.DS_Store", "\0\0\0\1Bud1" ] })
      assert_empty Catalog.left
      assert_equal clean, Catalog.poetry(fresh: true), "a .DS_Store is no work, in a folder a host reads too"
      assert_nil Catalog.unsettled

      built = "#{MOTION}/dist/javascript/poetry/motion/index.js"
      write(poetry, built => "export { built }\n", "#{MOTION}/dist/javascript/poetry/motion/.DS_Store" => "\0")
      assert_equal [ built ], Catalog.left
      left = Catalog.poetry(fresh: true)
      assert_match(/\A#{clean}\+\h{8}\z/, left, "what a build leaves where a host is served from is work of the checkout")
      assert_equal [ built ], Catalog.unsettled, "and is named, for a person to put right"
      write(poetry, built => "export { built, again }\n")
      refute_equal left, Catalog.poetry(fresh: true), "by what it holds"

      # Wherever the gem would ship a file in its place, which no list of folders says: beside its icons, under vendor, in its library,
      # at its root, in the family's library, and where a host loads from for the place alone though the gem ships nothing from there yet.
      read = %W[#{MOTION}/icons/local.svg #{MOTION}/vendor/javascript/local.js #{MOTION}/lib/poetry/motion/local.rb #{MOTION}/local.rb lib/local.rb
                #{MOTION}/config/initializers/local.rb]
      write(poetry, read.to_h { [ _1, "local\n" ] })
      assert_equal [ built, *read ].sort, Catalog.left, "a file git ignores where its gem ships from, or where a host loads from for the place alone"
      File.delete(*Catalog.left.map { File.join(poetry, _1) })
      refute_equal clean, Catalog.poetry(fresh: true), "the folders they stood in are left with nothing"
      %w[dist config lib/poetry/motion].each { FileUtils.rm_rf(File.join(poetry, MOTION, _1)) }
      assert_equal clean, Catalog.poetry(fresh: true)
    end
  end

  def test_the_folders_at_a_gems_root_that_hold_what_a_host_loads_for_its_place_are_the_ones_the_rule_names
    tops = Catalog::PLACED.source.scan(/\\A(?:\(\?:)?([a-z|]+)/).flat_map { _1.first.split("|") }
    assert_equal Catalog::PLACES, tops, "PLACES says where git is asked for ignored files: it follows PLACED"
  end

  def test_an_empty_folder_where_a_host_asks_for_one_is_work_by_its_name
    checkout do |poetry|
      clean = Catalog.poetry
      make = ->(*folders) { folders.each { FileUtils.mkdir_p(File.join(poetry, _1)) } }
      # Where no host asks: among the generators and the tests, where the gem ships nothing, beside its icons, in a gem the host does
      # not load, at the checkout's own root.
      make.("#{MOTION}/lib/generators/poetry/motion/templates/test/system", "#{MOTION}/test/dummy/public", "#{MOTION}/node_modules", "#{MOTION}/tmp",
            "#{MOTION}/icons/empty", "gems/poetry-figma/app/assets/empty", "gems/poetry-figma/dist/javascript", "empty")
      assert_empty Catalog.hollow
      assert_equal clean, Catalog.poetry(fresh: true), "an empty folder where no host asks for one"

      scripts = "#{MOTION}/dist/javascript"
      make.(scripts)
      assert_equal [ scripts ], Catalog.hollow, "a gem serves its built scripts once the folder stands, with nothing in it too"
      built = Catalog.poetry(fresh: true)
      assert_match(/\A#{clean}\+\h{8}\z/, built, "git knows nothing of the folder: it is work by its name")
      assert_equal [ "#{scripts}/" ], Catalog.unsettled
      write(poetry, "#{scripts}/.DS_Store" => "\0")
      assert_equal built, Catalog.poetry(fresh: true), "a folder that holds a .DS_Store alone holds nothing"
      FileUtils.rm_rf(File.join(poetry, scripts))
      assert_equal [ "#{MOTION}/dist" ], Catalog.hollow, "the folder it stood in is the empty one then"
      refute_equal built, Catalog.poetry(fresh: true)
      FileUtils.rm_rf(File.join(poetry, MOTION, "dist"))

      placed = %W[#{MOTION}/app/components/poetry/motion/dock #{MOTION}/config/locales #{MOTION}/lib/poetry/motion/extras lib/poetry/extras]
      make.(*placed)
      assert_equal placed.sort, Catalog.hollow, "and where a host loads from for the place alone"
      %W[#{MOTION}/app/components #{MOTION}/config #{MOTION}/lib/poetry/motion lib/poetry].each { FileUtils.rm_rf(File.join(poetry, _1)) }
      assert_equal clean, Catalog.poetry(fresh: true)
    end
  end

  def test_work_that_git_status_passes_over_moves_the_name
    checkout do |poetry, git, outside|
      clean = Catalog.poetry
      named = -> { Catalog.poetry(fresh: true) }
      status = -> { Open3.capture2("git", "-C", poetry, "status", "--porcelain").first }
      motion = "#{MOTION}/lib/poetry/motion.rb"
      { "--skip-worktree" => "--no-skip-worktree", "--assume-unchanged" => "--no-assume-unchanged" }.each do |pass_over, look_again|
        git.("update-index", pass_over, motion)
        assert_equal clean, named.call, "a file git is told to pass over (#{pass_over}), as git holds it"
        write(poetry, motion => "MOTION = 2\n")
        assert_empty status.call, "git's status says nothing of it"
        kept = named.call
        assert_match(/\A#{clean}\+\h{8}\z/, kept, "changed all the same (#{pass_over}): Poetry is another")
        assert_equal [ motion ], Catalog.unsettled
        write(poetry, motion => "MOTION = 3\n")
        refute_equal kept, named.call, "by what it holds"
        File.delete(File.join(poetry, motion))
        assert_match(/\A#{clean}\+\h{8}\z/, named.call, "and gone")
        write(poetry, motion => "MOTION = 1\n")
        git.("update-index", look_again, motion)
        assert_equal clean, named.call
      end

      # A new file by its content, and a new folder by every file in it.
      write(poetry, "#{MOTION}/lib/poetry/motion/new.rb" => "NEW = 1\n")
      new = named.call
      write(poetry, "#{MOTION}/lib/poetry/motion/new.rb" => "NEW = 2\n")
      changed = named.call
      refute_equal new, changed, "a new file that changes again: status names it and says no more"
      write(poetry, "#{MOTION}/lib/poetry/fresh/one.rb" => "ONE = 1\n")
      one = named.call
      refute_equal changed, one
      write(poetry, "#{MOTION}/lib/poetry/fresh/two.rb" => "TWO = 1\n")
      two = named.call
      refute_equal one, two, "a second file in a new folder: status names the folder and says no more"
      git.("config", "status.showUntrackedFiles", "no")
      assert_empty status.call, "git's status set to show no new file"
      assert_equal two, named.call, "the name is read the same"
      git.("config", "--unset", "status.showUntrackedFiles")
      [ "#{MOTION}/lib/poetry/motion", "#{MOTION}/lib/poetry/fresh" ].each { FileUtils.rm_rf(File.join(poetry, _1)) }
      assert_equal clean, named.call

      # A link by what stands behind it: git holds the path it names and nothing of what is there.
      write(outside, "linked.rb" => "LINKED = 1\n", "dist/javascript/poetry/motion/index.js" => "export { outside }\n")
      link = File.join(poetry, MOTION, "lib/poetry/linked.rb")
      File.symlink(File.join(outside, "linked.rb"), link)
      linked = named.call
      assert_match(/\A#{clean}\+\h{8}\z/, linked)
      write(outside, "linked.rb" => "LINKED = 2\n")
      refute_equal linked, named.call, "the file a link leads to, outside the checkout, changes"
      File.delete(File.join(outside, "linked.rb"))
      assert_match(/\A#{clean}\+\h{8}\z/, named.call, "a link that leads nowhere")
      File.delete(link)
      link = File.join(poetry, MOTION, "dist")
      File.symlink(File.join(outside, "dist"), link)
      served = named.call
      write(outside, "dist/javascript/poetry/motion/index.js" => "export { outside, again }\n")
      refute_equal served, named.call, "a file in the folder a link leads to changes"
      File.delete(link)
      assert_equal clean, named.call

      # A link git holds, to a file git holds: the commit says all of it. To one git ignores where no host reads: it does not.
      File.symlink("motion.rb", File.join(poetry, MOTION, "lib/poetry/alias.rb"))
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "A link")
      inside = named.call
      assert_match(/\A\h{12}\z/, inside, "a link to a file of the commit is the commit's")
      write(poetry, "#{MOTION}/tmp/cache.rb" => "CACHE = 1\n")
      File.symlink("../../tmp/cache.rb", File.join(poetry, MOTION, "lib/poetry/cache.rb"))
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "A link to what git ignores")
      cached = named.call
      assert_match(/\A\h{12}\+\h{8}\z/, cached, "a link the commit holds to a file it does not: the file is read through it")
      write(poetry, "#{MOTION}/tmp/cache.rb" => "CACHE = 2\n")
      refute_equal cached, named.call
    end
  end

  def test_a_repository_inside_the_checkout_is_read_for_what_stands_in_it
    checkout do |poetry, git|
      clean = Catalog.poetry
      named = -> { Catalog.poetry(fresh: true) }
      own = lambda do |folder, *command|
        system("git", "-C", File.join(poetry, folder), "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command,
               out: File::NULL, err: File::NULL, exception: true)
      end
      made = lambda do |folder, files|
        write(File.join(poetry, folder), files)
        [ %w[init --quiet], %w[add --all], %w[commit --quiet --message Made] ].each { own.(folder, *_1) }
      end

      # A new one where a host loads from: git lists its folder, and none of its files.
      extra = "#{MOTION}/app/components/poetry/motion/extra"
      made.(extra, "sized.rb" => "SIZE = :md\n", "deep/more.rb" => "MORE = 1\n")
      assert_equal "#{extra}/\0", Open3.capture2("git", "-C", poetry, "ls-files", "--others", "--exclude-standard", "-z").first
      nested = named.call
      assert_match(/\A#{clean}\+\h{8}\z/, nested)
      assert_includes Catalog.work.map { _1.first(2) }, [ "#{extra}/", "repository" ]
      assert_includes Catalog.unsettled, "#{extra}/"
      write(poetry, "#{extra}/sized.rb" => "SIZE = :xl\n")
      changed = named.call
      refute_equal nested, changed, "a file changed in a repository of its own, of which git says nothing"
      write(poetry, "#{extra}/deep/more.rb" => "MORE = 2\n")
      deeper = named.call
      refute_equal changed, deeper, "and one in a folder of it"
      File.rename(File.join(poetry, extra, "deep/more.rb"), File.join(poetry, extra, "deep/other.rb"))
      renamed = named.call
      refute_equal deeper, renamed, "and one under another name"
      own.(extra, "add", "--all")
      own.(extra, "commit", "--quiet", "--message", "Its own again")
      assert_equal renamed, named.call, "what git keeps of the repository is no file of it: a commit there changes none"
      FileUtils.rm_rf(File.join(poetry, MOTION, "app/components"))
      assert_equal clean, named.call

      # One git ignores, where a host reads: it is listed as the new one is, and read as it is.
      kit = "#{MOTION}/vendor/local.kit"
      made.(kit, "kit.js" => "export {}\n")
      assert_equal [ "#{kit}/" ], Catalog.left
      assert_empty Open3.capture2("git", "-C", poetry, "status", "--porcelain").first
      ignored = named.call
      assert_match(/\A#{clean}\+\h{8}\z/, ignored, "a repository git ignores, where a host reads")
      write(poetry, "#{kit}/kit.js" => "export { more }\n")
      refute_equal ignored, named.call
      FileUtils.rm_rf(File.join(poetry, kit))
      made.("#{MOTION}/node_modules/local.kit", "kit.js" => "export {}\n")
      assert_empty Catalog.left
      assert_equal clean, named.call, "and none where no host reads"

      # One git holds as a module: the commit names a commit of it, and nothing of the files that stand there.
      part = "#{MOTION}/vendor/part"
      made.(part, "part.js" => "export {}\n")
      git.("-c", "advice.addEmbeddedRepo=false", "add", part)
      git.("commit", "--quiet", "--message", "A module")
      assert_match(/^160000 /, Open3.capture2("git", "-C", poetry, "ls-files", "-s", part).first)
      held = named.call
      assert_match(/\A\h{12}\+\h{8}\z/, held, "a checkout that holds a repository of its own is not its commit alone")
      assert_equal [ [ "#{part}/", "repository" ] ], Catalog.work.map { _1.first(2) }
      write(poetry, "#{part}/part.js" => "export { more }\n")
      refute_equal held, named.call, "a file changed in a module"
      FileUtils.rm_rf(File.join(poetry, part))
      assert_equal "is not there", Catalog.work.find { _2 == "repository" }.last
      FileUtils.mkdir_p(File.join(poetry, part))
      assert_equal "holds nothing", Catalog.work.find { _2 == "repository" }.last
    end
  end

  def test_no_proof_is_made_on_a_poetry_that_is_more_than_its_commit
    checkout do |poetry|
      clean = Catalog.poetry
      assert_nil Catalog.unprovable, "a checkout that is its commit and nothing else"
      files = (1..14).map { format("notes/%02d.md", _1) }
      write(poetry, files.to_h { [ _1, "A note.\n" ] })
      Catalog.poetry(fresh: true)
      refused = Catalog.unprovable
      assert_match(/\APoetry is #{clean}\+\h{8} and not its commit alone, for its checkout holds work that no commit has \(notes\/01\.md, /, refused)
      assert_includes refused, "notes/12.md and 2 more). A proof made now is recorded on that work"
      assert_nil Catalog.unprovable(on_work: true), "asked to prove on the work"
      index = File.join(poetry, ".git/index")
      File.write(index, "no index\n")
      Catalog.poetry(fresh: true)
      assert_match(/\APoetry is #{clean}\+unlisted-\h{8} and not its commit alone, for git cannot list the work its checkout holds\. /, Catalog.unprovable)
    end
  end

  def test_a_listing_git_cannot_make_is_no_empty_listing
    checkout do |poetry|
      clean = Catalog.poetry
      index = File.join(poetry, ".git/index")
      held = File.binread(index)
      File.write(index, "no index\n")
      assert_nil Catalog.left, "git cannot list the files it ignores: that is not none"
      assert_nil Catalog.work
      first, second = Catalog.poetry(fresh: true), Catalog.poetry(fresh: true)
      assert_match(/\A#{clean}\+unlisted-\h{8}\z/, first, "a checkout git cannot list is not its commit alone")
      refute_equal first, second, "and no two readings of it agree: no proof is read as made on it"
      assert_equal "git cannot list the work its checkout holds", Catalog.unsettled
      File.binwrite(index, held)
      assert_equal clean, Catalog.poetry(fresh: true)
    end
  end

  # What each item of a built host builds on: "ring" and "round" build
  # on each other, and "round" on "leaf" besides; "above" builds on
  # "ring", "beside" on "leaf", and "own" names itself.
  BELOW = { "ring" => %w[round], "round" => %w[ring leaf], "above" => %w[ring], "beside" => %w[leaf], "leaf" => [], "own" => %w[own] }.freeze

  # A host made for the test and built: each item with a component of
  # its own and what a site shows of it. Yields what every item is
  # proven against when the items are asked in the +order+ given.
  def built
    Dir.mktmpdir do |dir|
      items = BELOW.keys.to_h { [ _1, { "demo.html.erb" => "<p>#{_1}</p>\n", "files/app/components/community/#{_1}/component.rb" => "#{_1.capitalize} = 1\n" } ] }
      shown = BELOW.to_h do |name, below|
        about = { "type" => "registry:ui", "meta" => { "version" => "1", "screenshot" => { "width" => 800, "height" => 600 } },
                  "files" => [ { "target" => "app/components/community/#{name}/component.rb" } ], "registryDependencies" => below }
        [ "public/r/about/#{name}.json", JSON.generate(about) ]
      end
      host(dir, files: shown, items: items)
      standing(dir) do
        yield(lambda do |order = BELOW.keys|
          Catalog.forget
          order.to_h { [ _1, Catalog.renders(_1) ] }
        end)
      end
    end
  end

  # What an item was proven against before rings were read: what it
  # carries, and the same of each item below it, by name.
  def formerly(name)
    item = JSON.parse(File.read(Catalog.about(name)))
    parts = [ item.dig("meta", "version"), item["type"], item.dig("meta", "screenshot", "width"), item.dig("meta", "screenshot", "height") ].map(&:to_s)
    files = [ File.join(Catalog::ITEMS, name, "demo.html.erb"), File.join(Catalog::ITEMS, name, "probe.rb"),
              File.join(Catalog::ROOT, "app/assets/tailwind/poetry/community/#{name}.css"),
             *item["files"].map { File.join(Catalog::ROOT, _1["target"]) } ]
    Catalog.digest((parts + files.map { Catalog.file_digest(_1) } + item["registryDependencies"].sort.map { formerly(_1) }).join(" "))[0, 16]
  end

  def test_what_an_item_is_proven_against_is_the_same_whichever_item_is_asked_first
    built do |asked|
      first = asked.call
      BELOW.keys.permutation(2).each do |one, other|
        order = [ one, other ] + (BELOW.keys - [ one, other ])
        assert_equal first, asked.(order).slice(*BELOW.keys), "asked #{one} first, then #{other}"
      end
      assert_equal BELOW.size, first.values.uniq.size, "each item's answer is its own, on a ring too"
      assert(first.values.all? { _1.match?(/\A\h{16}\z/) })
    end
  end

  def test_an_item_on_no_ring_is_proven_against_what_it_was_before_rings_were_read
    built do |asked|
      now = asked.call
      %w[leaf beside].each { |name| assert_equal formerly(name), now[name], name }
    end
  end

  def test_what_the_hosts_cache_holds_for_a_demo_is_what_its_item_is_proven_against
    built do |asked|
      was = asked.call
      keeps = lambda do |name, held|
        File.write(File.join(Catalog::ITEMS, name, "cache.json"), JSON.generate("a key" => held))
        now = asked.call
        BELOW.keys.reject { was[_1] == now[_1] }.sort.tap { was = now }
      end
      assert_equal %w[above beside leaf ring round], keeps.("leaf", { "an answer" => 1 }), "the item and all that build on it"
      assert_equal %w[above beside leaf ring round], keeps.("leaf", { "an answer" => 2 }), "another answer kept is a change"
      assert_equal [], keeps.("leaf", { "an answer" => 2 }), "the same answer is none"
      assert_equal %w[own], keeps.("own", {}), "and no other item's"
      refute_equal formerly("beside"), was["beside"], "what an item builds on keeps an answer now, so it is proven against another thing"
    end
  end

  def test_a_change_to_one_item_of_a_ring_is_a_change_to_all_of_them_and_to_what_builds_on_them
    built do |asked|
      was = asked.call
      changed = lambda do |name|
        File.write(File.join(Catalog::ROOT, "app/components/community/#{name}/component.rb"), "#{name.capitalize} = #{rand(2..1_000_000)}\n")
        now = asked.call
        BELOW.keys.reject { was[_1] == now[_1] }.sort.tap { was = now }
      end
      assert_equal %w[above ring round], changed.("ring")
      assert_equal %w[above ring round], changed.("round"), "the other one, which the first asked for is not built on by name order"
      assert_equal %w[above beside leaf ring round], changed.("leaf"), "what one item of the ring builds on outside it"
      assert_equal %w[above], changed.("above")
      assert_equal %w[own], changed.("own"), "an item that names itself"
    end
  end
end
