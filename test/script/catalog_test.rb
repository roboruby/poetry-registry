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

  def test_poetry_is_named_with_the_files_git_ignores_that_a_host_reads
    Dir.mktmpdir do |dir|
      poetry = File.join(dir, "poetry")
      write(poetry, ".gitignore" => "dist/\nnode_modules/\ntmp/\nlocal.rb\n", "lib/poetry.rb" => "module Poetry; end\n",
                    "gems/poetry-motion/app/javascript/poetry/motion/index.js" => "export {}\n", "gems/poetry-motion/lib/poetry/motion.rb" => "MOTION = 1\n")
      git = ->(*command) { system("git", "-C", poetry, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command, out: File::NULL, exception: true) }
      git.("init", "--quiet")
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "As it is")
      host(File.join(dir, "host"))
      standing(File.join(dir, "host"), poetry: poetry) do
        clean = Catalog.poetry
        assert_match(/\A\h{12}\z/, clean, "a checkout with nothing but what is committed goes by its commit, as it always did")
        assert_empty Catalog.left

        write(poetry, "gems/poetry-motion/node_modules/kept/index.js" => "kept\n", "gems/poetry-motion/tmp/cache.rb" => "CACHE = 1\n", "tmp/local.rb" => "LOCAL = 1\n")
        assert_empty Catalog.left
        assert_equal clean, Catalog.poetry(fresh: true), "a file git ignores where no host reads leaves Poetry under its name"

        built = "gems/poetry-motion/dist/javascript/poetry/motion/index.js"
        write(poetry, built => "export { built }\n")
        assert_equal [ built ], Catalog.left
        left = Catalog.poetry(fresh: true)
        assert_match(/\A#{clean}\+\h{8}\z/, left, "what a build leaves where a host is served from is work of the checkout")
        write(poetry, built => "export { built, again }\n")
        refute_equal left, Catalog.poetry(fresh: true), "by what it holds"

        write(poetry, "gems/poetry-motion/lib/poetry/motion/local.rb" => "LOCAL = 1\n", "lib/local.rb" => "LOCAL = 2\n", "gems/poetry-motion/config/local.rb" => "LOCAL = 3\n")
        assert_equal [ built, "gems/poetry-motion/config/local.rb", "gems/poetry-motion/lib/poetry/motion/local.rb", "lib/local.rb" ].sort, Catalog.left,
                     "and so is a file it ignores where a host loads a gem from, or the gem that gathers them"
        File.delete(*Catalog.left.map { File.join(poetry, _1) })
        assert_equal clean, Catalog.poetry(fresh: true)
      end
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
