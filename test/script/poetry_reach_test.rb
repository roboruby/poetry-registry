# frozen_string_literal: true

# script/poetry_reach.rb: what a change in Poetry's checkout reaches, read
# file by file: which files no host has, which lists are read entry by
# entry, who uses what changed, in every place a page is drawn from, and
# what still stands under every page. Plain Ruby, with no host to start:
# the checkout of Poetry a test reads is made here, with git, and so is
# the pilot host with its items, and the change is read the way
# script/prove asks for it (PoetryReach.reached):
#
#   ruby test/script/poetry_reach_test.rb
require "minitest/autorun"
require_relative "made_host"
require_relative "../../script/poetry_reach"

class PoetryReachTest < Minitest::Test
  include MadeHost

  UI = "gems/poetry-ui"
  MOTION = "gems/poetry-motion"
  CORE = "gems/poetry-core"
  HELPERS = "#{UI}/app/helpers/poetry/ui/components_helper.rb".freeze
  # A gemspec that ships what git holds, short of what the gem keeps to itself.
  GEMSPEC = <<~RUBY
    Gem::Specification.new do |spec|
      spec.name = "poetry-ui"
      spec.version = "0"
      spec.summary = "A gem made for a test."
      spec.authors = [ "A test" ]
      kept = %w[eval/ config/dictionary_fidelity/ app/components/poetry/ui/draft/ themes/draft.css poetry-ui.gemspec]
      spec.files = Dir.chdir(__dir__) { `git ls-files`.split("\\n").reject { |file| kept.any? { file.start_with?(_1) } } }
    end
  RUBY
  HELPERS_WERE = <<~RUBY
    module Poetry
      module Ui
        module ComponentsHelper
          HELPER_CONTRACTS = { "poetry_field" => { label: :string } }.freeze

          def poetry_button(**, &) = render(Poetry::Ui::Button::Component.new(**), &)

          def poetry_field(label:, **, &)
            poetry_label(label) + capture(&)
          end

          def poetry_label(text) = tag.label(text)

          %i[stack row].each do |name|
            define_method("poetry_\#{name}") { |**attrs, &block| render(Poetry::Ui::Box::Component.new(**attrs), &block) }
          end

          private

          def label_for(name) = name.to_s.humanize
        end
      end
    end
  RUBY
  COMPONENT = "module Poetry\n  module Ui\n    module %s\n      class Component < Poetry::Core::Component\n%s\n      end\n    end\n  end\nend\n"

  def component(name, body) = format(COMPONENT, name, body.lines.map { "        #{_1}" }.join)

  # Reads the change from +was+ to +is+ (path to text; nil for a file that
  # is gone) in a checkout of Poetry made for the test: +fresh+ are files
  # not committed yet, +moved+ the files git moves (from one path to
  # another), and the change itself is committed when +committed+. The
  # pilot host is made for the test too: its own files (+host+), its
  # items (+items+, each a demo or its folder's files) and what it says
  # of Poetry's helpers and classes (+facts+). Yields what the reader
  # makes of the change, the items PoetryReach.reached names for a record
  # that proved every item before the change, and what it says of them.
  def change(was, is = {}, fresh: {}, moved: {}, committed: false, host: {}, items: {}, facts: {})
    Dir.mktmpdir do |dir|
      poetry, root = File.join(dir, "poetry"), File.join(dir, "host")
      git = lambda do |*command|
        system("git", "-C", poetry, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command,
               out: File::NULL, exception: true)
      end
      write(poetry, was)
      git.("init", "--quiet")
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "As it was")
      base = Open3.capture2("git", "-C", poetry, "rev-parse", "HEAD").first.strip[0, 12]
      moved.each do |from, to|
        FileUtils.mkdir_p(File.dirname(File.join(poetry, to)))
        git.("mv", from, to)
      end
      is.merge(fresh).each { |path, text| text ? write(poetry, path => text) : File.delete(File.join(poetry, path)) }
      if committed
        git.("add", "--all")
        git.("commit", "--quiet", "--message", "As it is")
      end
      host(root, files: host, items: items)
      standing(root, poetry: poetry) do
        Catalog.instance_variable_set(:@host_facts, { "helpers" => {}, "classes" => {} }.merge(facts))
        names, said, = PoetryReach.reached(Catalog.names.to_h { [ _1, { "poetry" => base } ] })
        yield PoetryReach.change_since(base), names, said.join("\n")
      end
    end
  end

  def test_a_proof_made_on_work_that_was_never_committed_and_is_gone_reaches_every_item
    button = "#{UI}/app/components/poetry/ui/button/component.rb"
    was = { button => component("Button", "def call = tag.button"), "#{UI}/README.md" => "Poetry's components.\n" }
    change(was, items: { "plain" => "<p>Plain.</p>\n", "pressed" => "<%= poetry_button %>\n" }) do |_, names, _|
      assert_empty names, "proven on the checkout as it is"
      base = Catalog.poetry
      proven_on = ->(stamp) { PoetryReach.reached(Catalog.names.to_h { [ _1, { "poetry" => stamp } ] }) }
      lost = "#{base}+0a1b2c3d"
      names, said, checking = proven_on.(lost)
      assert_equal %w[plain pressed], names, "the work was thrown away: the commit alone says nothing of what the proof was made on"
      assert_empty checking
      assert_includes said.join, "2 proven on #{lost}: Poetry changed what every item stands on (#{lost} names work in Poetry's checkout that was never " \
                                 "committed and is not there now)"

      write(Catalog::POETRY_ROOT, "#{UI}/README.md" => "The components of Poetry.\n")
      PoetryReach.forget
      now = Catalog.poetry(fresh: true)
      assert_match(/\A#{base}\+\h{8}\z/, now)
      assert_empty proven_on.(now).first, "work that is there now is the Poetry the host runs"
      assert_equal %w[plain pressed], proven_on.(lost).first, "other work on the same commit is as lost"
      assert_empty proven_on.(base).first, "and the commit itself is read as it always was: prose changed"
    end
  end

  def test_a_file_git_ignores_that_a_host_reads_is_read_as_work_of_the_checkout
    index = "#{MOTION}/app/javascript/poetry/motion/index.js"
    built = "#{MOTION}/dist/javascript/poetry/motion/index.js"
    was = { ".gitignore" => "dist/\nnode_modules/\n", index => "export {}\n", "#{MOTION}/config/importmap.rb" => %(pin "@poetry/motion", to: "poetry/motion/index.js"\n),
            "#{MOTION}/poetry-motion.gemspec" => gemspec("poetry-motion") }
    change(was, items: { "plain" => "<p>Plain.</p>\n", "moved" => %(<div data-controller="poetry--motion--dock"></div>\n) }) do |_, names, _|
      assert_empty names
      base = Catalog.poetry
      record = Catalog.names.to_h { [ _1, { "poetry" => base } ] }
      write(Catalog::POETRY_ROOT, "#{MOTION}/node_modules/kept/index.js" => "kept\n")
      PoetryReach.forget
      assert_equal base, Catalog.poetry(fresh: true)
      assert_empty PoetryReach.reached(record).first, "a file git ignores where no host reads"

      write(Catalog::POETRY_ROOT, built => "export { built }\n")
      PoetryReach.forget
      assert_match(/\A#{base}\+\h{8}\z/, Catalog.poetry(fresh: true))
      _, files, new, _, how = PoetryReach.files_since(base)
      assert_equal [ [ built ], [ built ], { built => "A" } ], [ files, new, how ], "what a build left is a file that came"
      names, said, = PoetryReach.reached(record)
      assert_equal %w[moved plain], names, "a host is served the built scripts in place of the ones git holds"
      assert_includes said.join, "Poetry changed what every item stands on (#{built})"
    end
  end

  def test_work_that_git_status_passes_over_is_read_where_it_stands
    button = "#{UI}/app/components/poetry/ui/button/component.rb"
    badge = "#{UI}/app/components/poetry/ui/badge/component.rb"
    was = { ".gitignore" => "dist/\n.DS_Store\n", button => component("Button", "def call = tag.button"), badge => component("Badge", "def call = tag.span"),
            "#{MOTION}/app/javascript/poetry/motion/index.js" => "export {}\n", "lib/poetry.rb" => "module Poetry; end\n" }
    facts = { "helpers" => { "poetry_button" => %w[poetry-ui button] } }
    change(was, items: { "plain" => "<p>Plain.</p>\n", "pressed" => "<%= poetry_button %>\n" }, facts: facts) do |_, names, _|
      assert_empty names
      poetry, base = Catalog::POETRY_ROOT, Catalog.poetry
      record = Catalog.names.to_h { [ _1, { "poetry" => base } ] }
      git = ->(*command) { system("git", "-C", poetry, *command, out: File::NULL, exception: true) }
      read = lambda do
        PoetryReach.forget
        Catalog.poetry(fresh: true)
        PoetryReach.reached(record).first(2).then { |reached, said| [ reached, said.join("\n") ] }
      end

      write(poetry, "#{UI}/app/components/poetry/ui/.DS_Store" => "\0", "lib/.DS_Store" => "\0", "#{UI}/.DS_Store" => "\0")
      assert_equal base, Catalog.poetry(fresh: true), "what the Finder leaves is no work"
      assert_empty read.call.first

      git.("update-index", "--skip-worktree", button)
      write(poetry, button => component("Button", "def call = tag.button(class: :pressed)"))
      names, said = read.call
      assert_equal %w[pressed], names, "a file git is told to pass over changed all the same: it is read as any file that changed"
      assert_includes said, "Poetry changed 1 components (ui/button)"
      write(poetry, button => was[button])
      git.("update-index", "--no-skip-worktree", button)
      assert_empty read.call.first

      FileUtils.mkdir_p(File.join(poetry, MOTION, "dist/javascript"))
      names, said = read.call
      assert_equal %w[plain pressed], names, "an empty folder where a gem serves its built scripts from: the host serves none of the gem's"
      assert_includes said, "Poetry changed what every item stands on (#{MOTION}/dist/javascript/)"
      FileUtils.rm_rf(File.join(poetry, MOTION, "dist"))
      FileUtils.mkdir_p(File.join(poetry, UI, "app/components/poetry/ui/button/previews"))
      assert_equal %w[pressed], read.call.first, "an empty folder is read by where it stands: in a component, it is the component's"
      FileUtils.rm_rf(File.join(poetry, UI, "app/components/poetry/ui/button/previews"))
      assert_empty read.call.first

      Dir.mktmpdir do |outside|
        write(outside, "component.rb" => component("Badge", "def call = tag.b"))
        File.delete(File.join(poetry, badge))
        File.symlink(File.join(outside, "component.rb"), File.join(poetry, badge))
        names, said = read.call
        assert_equal %w[plain pressed], names, "a link that leads out of the checkout is read by no rule"
        assert_includes said, "#{badge} is a link that leads out of what git holds"
        File.delete(File.join(poetry, badge))
        write(poetry, badge => was[badge])
      end
      assert_empty read.call.first

      # A repository of its own inside the checkout: git lists its folder and none of its files, and no rule reads them.
      extra = File.join(poetry, UI, "app/components/poetry/ui/extra")
      write(extra, "component.rb" => component("Extra", "def call = tag.i"))
      [ %w[init --quiet], %w[add --all], %w[-c user.name=A -c user.email=a@example.com -c commit.gpgsign=false commit --quiet --message Made] ].each do |command|
        system("git", "-C", extra, *command, out: File::NULL, exception: true)
      end
      names, said = read.call
      assert_equal %w[plain pressed], names, "a repository inside the checkout is read by no rule"
      assert_includes said, "#{UI}/app/components/poetry/ui/extra/ is a repository of its own, of which git lists no file"
      FileUtils.rm_rf(extra)
      assert_empty read.call.first

      index = File.join(poetry, ".git/index")
      held = File.binread(index)
      File.write(index, "no index\n")
      names, said = read.call
      assert_equal %w[plain pressed], names, "a checkout git cannot list is not a checkout with no work"
      assert_includes said, "git cannot list the work Poetry's checkout holds"
      File.binwrite(index, held)
      assert_empty read.call.first
    end
  end

  # Whether an item whose files hold +text+ is reached for what it names itself.
  def reaches?(change, text) = change[:direct].any? { PoetryReach.hit?(_1, text, nil) }

  def test_a_file_a_gem_does_not_ship_reaches_none_in_a_folder_it_ships_nothing_of
    was = { "#{UI}/poetry-ui.gemspec" => GEMSPEC, "#{UI}/lib/poetry/ui/version.rb" => "VERSION = 1\n",
            "#{UI}/eval/arms/list/poetry.html.erb" => "<ul></ul>\n", "#{UI}/eval/arms/old/arm.html.erb" => "<ol></ol>\n",
            "#{UI}/config/dictionary_fidelity/deviations.yml" => "list: none\n" }
    is = { "#{UI}/eval/arms/list/poetry.html.erb" => "<ul><li></li></ul>\n", "#{UI}/eval/arms/old/arm.html.erb" => nil,
           "#{UI}/config/dictionary_fidelity/deviations.yml" => "list: one\n" }
    change(was, is) do |change|
      assert_equal is.keys.sort, change[:unshipped].sort
      assert_empty change[:shared]
      assert_empty change[:components]
    end
  end

  def test_a_file_left_out_of_a_folder_the_gem_ships_from_still_reaches_every_item
    was = { "#{UI}/poetry-ui.gemspec" => GEMSPEC, "#{UI}/themes/default.css" => ":root {}\n", "#{UI}/themes/draft.css" => ":root {}\n",
            "#{UI}/package.json" => "{}\n", "#{UI}/drafts/only.css" => "a {}\n" }
    is = { "#{UI}/themes/draft.css" => ":root { color: red }\n", "#{UI}/package.json" => "{ \"type\": \"module\" }\n",
           "#{UI}/poetry-ui.gemspec" => "#{GEMSPEC}# and what it needs\n", "#{UI}/drafts/only.css" => nil }
    change(was, is) do |change|
      assert_empty change[:unshipped]
      assert_equal is.keys.sort, change[:shared].sort
    end
  end

  def test_a_file_a_host_loads_for_its_place_is_read_as_any_other_whatever_the_gemspec_ships
    was = { "#{UI}/poetry-ui.gemspec" => GEMSPEC, "#{UI}/app/components/poetry/ui/draft/component.rb" => component("Draft", "def call = tag.div"),
            "#{UI}/lib/poetry/ui/version.rb" => "VERSION = 1\n" }
    is = { "#{UI}/app/components/poetry/ui/draft/component.rb" => component("Draft", "def call = tag.span") }
    change(was, is) do |change|
      assert_empty change[:unshipped]
      assert_includes change[:components], "poetry-ui/draft"
    end
  end

  def test_a_file_not_committed_yet_is_in_no_gemspecs_list_and_is_not_set_aside_for_that
    was = { "#{UI}/poetry-ui.gemspec" => GEMSPEC, "#{UI}/lib/poetry/ui/version.rb" => "VERSION = 1\n", "#{UI}/eval/README.md" => "Evals.\n" }
    change(was, {}, fresh: { "#{UI}/boot/hooks.rb" => "Hooks = 1\n" }) do |change|
      assert_empty change[:unshipped]
      assert_equal [ "#{UI}/boot/hooks.rb" ], change[:shared]
    end
  end

  TASK = "#{UI}/lib/tasks/poetry/design.rake".freeze
  DEFINED = <<~RUBY
    namespace :poetry do
      namespace :design do
        desc "Export the design " \
             "to DESIGN.md"
        task(export: :environment) { poetry_design_export(1) }
      end
    end

    def poetry_design_export(pages) = puts(pages)
  RUBY
  ONE = { "one" => "<p>One.</p>\n" }.freeze

  def test_a_gems_rake_task_owes_the_check_and_reaches_no_page
    change({ TASK => DEFINED }, { TASK => DEFINED.gsub("(1)", "(2)") }, items: ONE, host: { "Rakefile" => "Rails.application.load_tasks\n" }) do |change, names|
      assert_equal [ TASK ], change[:checked]
      assert_empty change[:shared]
      assert_empty names
    end
  end

  def test_a_rake_file_that_does_more_than_define_poetrys_tasks_reaches_every_item
    more = {
      "a task of another's, which the host runs to build its stylesheet" => %(task("tailwindcss:build") { File.write("app/assets/builds/tailwind.css", "") }\n),
      "a namespace of another's" => "namespace(:tailwindcss) { task(:build) { poetry_design_export(0) } }\n",
      "a line that runs as rake loads the file" => %(Rake::Task["tailwindcss:build"].enhance { poetry_design_export(0) }\n),
      "a file's task, which no namespace holds" => %(namespace(:poetry) { file("app/assets/builds/tailwind.css" => "poetry:design:export") }\n),
      "a name made as the file loads" => %(namespace(:poetry) { task(ENV.fetch("POETRY_TASK", "export")) }\n),
      "a method under a name that is not Poetry's" => "def system(*) = true\n"
    }
    more.each do |what, line|
      change({ TASK => DEFINED }, { TASK => DEFINED + line }, items: ONE) do |change, names|
        assert_equal [ [ TASK ], %w[one] ], [ change[:shared], names ], "gains #{what}"
      end
    end
    change({ TASK => DEFINED + more.values.first }, { TASK => DEFINED }, items: ONE) do |change, names|
      assert_equal [ [ TASK ], %w[one] ], [ change[:shared], names ], "the task it no longer hooks was run until now"
    end
    hooked = { "#{UI}/lib/tasks/poetry/build.rake" => %(task "tailwindcss:build" => "poetry:design:export"\n) }
    change({ TASK => DEFINED }.merge(hooked), { TASK => DEFINED.gsub("(1)", "(2)") }, items: ONE) do |change, names|
      assert_equal [ [ TASK ], %w[one] ], [ change[:shared], names ], "another rake file of the gem's runs the task that changed"
    end
    engine = { "#{UI}/lib/poetry/ui/engine.rb" => "module Poetry\n  module Ui\n    class Engine < ::Rails::Engine\n      rake_tasks { task(\"tailwindcss:build\" => \"poetry:design:export\") }\n    end\n  end\nend\n" }
    change({ TASK => DEFINED }.merge(engine), { TASK => DEFINED.gsub("(1)", "(2)") }, items: ONE) do |change, names|
      assert_equal [ [ TASK ], %w[one] ], [ change[:shared], names ], "the gem's engine adds to rake's tasks itself"
    end
    rakefile = { "Rakefile" => %(Rails.application.load_tasks\ntask "tailwindcss:build" => "poetry:design:export"\n) }
    change({ TASK => DEFINED }, { TASK => DEFINED.gsub("(1)", "(2)") }, items: ONE, host: rakefile) do |change, names|
      assert_equal [ [ TASK ], %w[one] ], [ change[:shared], names ], "the pilot host's Rakefile runs the task that changed"
    end
    raked = { "raked" => { "demo.html.erb" => "<p>Raked.</p>\n", "files/lib/tasks/raked.rake" => %(task "tailwindcss:build" => "poetry:design:export"\n) } }
    change({ TASK => DEFINED }, { TASK => DEFINED.gsub("(1)", "(2)") }, items: ONE.merge(raked)) do |change, names|
      assert_equal [ [ TASK ], %w[one raked] ], [ change[:shared], names ], "an item ships a rake file, which is not read"
    end
  end

  def test_the_registrys_helper_arguments_are_the_checks_alone
    registry = ->(arguments, themes) { { "components" => {}, "helpers" => {}, "helper_args" => arguments, "themes" => themes }.to_yaml }
    file = "#{UI}/config/component_registry.yml"
    change({ file => registry.({ "poetry_button" => %w[label] }, %w[default]) }, { file => registry.({ "poetry_button" => %w[label href] }, %w[default]) }) do |change|
      assert_equal [ file ], change[:checked]
      assert_empty change[:shared]
    end
    change({ file => registry.({}, %w[default]) }, { file => registry.({}, %w[default glass]) }) do |change|
      assert_equal [ file ], change[:shared]
    end
  end

  def test_the_registrys_helper_arguments_reach_every_item_once_a_page_may_read_the_committed_registry
    file = "#{UI}/config/component_registry.yml"
    registry = ->(arguments) { { file => { "components" => {}, "helpers" => {}, "helper_args" => arguments }.to_yaml } }
    was, is = registry.({}), registry.({ "poetry_button" => 1 })
    doctor = { "#{UI}/lib/poetry/ui/doctor.rb" => "module Poetry\n  module Ui\n    class Doctor\n      def registry = Poetry::Core::Registry.committed(@root)\n    end\n  end\nend\n",
               "#{UI}/lib/poetry/ui/cli.rb" => "module Poetry\n  module Ui\n    class CLI\n      def doctor = Doctor.new.registry\n    end\n  end\nend\n" }
    change(was.merge(doctor), is, items: ONE) do |change, names|
      assert_equal [ [ file ], [] ], [ change[:checked], names ], "read by a library file no page is drawn with"
    end
    change(was.merge(doctor), is, items: ONE.merge("checked" => "<%= Poetry::Ui::Doctor.new.registry.inspect %>\n")) do |change, names|
      assert_equal [ [ file ], %w[checked one] ], [ change[:shared], names ], "an item draws with the library file that reads it"
    end
    badge = { "#{UI}/app/components/poetry/ui/badge/component.rb" => component("Badge", "READ = Poetry::Core::Registry.committed(Poetry::Ui.root)") }
    change(was.merge(badge), is, items: ONE) do |change, names|
      assert_equal [ [ file ], %w[one] ], [ change[:shared], names ], "a component reads the committed registry as it draws"
    end
    { "the check's catalog, as poetry-ui makes it from the committed registries" => "<%= Poetry::Ui::CheckCatalog.build(root: Rails.root).helpers.size %>\n",
      "the check's catalog, made from one committed registry" => "<%= Poetry::Core::Check::Catalog.from_registry(Poetry::Ui.root).inspect %>\n",
      "the check's catalog, made from every committed registry" => "<%= Poetry::Core::Check::Catalog.committed(app_root: Rails.root).inspect %>\n",
      "the committed registries, merged" => "<% roots = [ Poetry::Ui.root ] %>\n<%= Poetry::Core::Registry.merged(roots).inspect %>\n",
      "whether the made registry is the committed one" => "<%= Poetry::Ui.registry.verified? %>\n",
      "the file itself" => "<%= YAML.load_file(Poetry::Ui.root.join(\"config/component_registry.yml\")).size %>\n",
      "what an entry file keeps of it" => "<%= Poetry::Ui.committed_charts_registry.inspect %>\n" }.each do |what, view|
      change(was, is, items: ONE, host: { "app/views/pilot/registry.html.erb" => view }) do |change, names|
        assert_equal [ [ file ], %w[one] ], [ change[:shared], names ], "the pilot host reads #{what}"
      end
    end
  end

  def test_a_controllers_manifest_is_read_entry_by_entry
    entry = ->(targets, doc = "It docks.") { { "doc" => doc, "targets" => targets, "values" => {} } }
    was = JSON.generate("poetry--motion--dock" => entry.([]), "poetry--motion--tilt-card" => entry.([]), "poetry--motion--gone" => entry.([]))
    now = JSON.generate("poetry--motion--dock" => entry.(%w[item]), "poetry--motion--tilt-card" => entry.([], "It tilts, said again."),
                        "poetry--motion--new" => entry.([]))
    assert_equal %w[poetry--motion--dock poetry--motion--gone poetry--motion--new], PoetryReach.entries_changed(was, now).sort
    assert_equal %w[poetry--motion--dock], PoetryReach.entries_changed("{}", JSON.generate("poetry--motion--dock" => entry.([])))
  end

  def test_a_manifest_that_is_more_than_its_entries_still_reaches_every_item
    entry = { "targets" => [] }
    assert_nil PoetryReach.entries_changed(JSON.generate("poetry--motion--dock" => entry), JSON.generate("poetry--motion--dock" => entry, "version" => 2))
    assert_nil PoetryReach.entries_changed(JSON.generate("poetry--motion--dock" => entry), JSON.generate([ "poetry--motion--dock" ]))
    assert_nil PoetryReach.entries_changed(JSON.generate("poetry--motion--dock" => entry), "{ not json")
  end

  def test_a_changed_entry_reaches_what_attaches_its_controller
    manifest = ->(targets) { JSON.generate("poetry--motion--dock" => { "targets" => targets }, "poetry--motion--tilt-card" => { "targets" => [] }) }
    was = { "#{MOTION}/config/controllers_manifest.json" => manifest.([]),
            "#{MOTION}/app/components/poetry/motion/dock/component.rb" => component("Dock", "use_stimulus do\n  controller :dock, if: :animate do\n  end\nend"),
            "#{MOTION}/app/components/poetry/motion/tilt_card/component.rb" => component("TiltCard", "use_stimulus { controller(:tilt_card) }"),
            "#{MOTION}/app/components/poetry/motion/docker/component.rb" => component("Docker", "use_stimulus { controller :docker }") }
    change(was, { "#{MOTION}/config/controllers_manifest.json" => manifest.(%w[item]) }) do |change|
      assert_empty change[:shared]
      assert_equal %w[poetry-motion/dock], change[:components].to_a
      assert reaches?(change, %(<div data-controller="poetry--motion--dock">))
      assert reaches?(change, "use_stimulus { controller :dock }")
      refute reaches?(change, %(<div data-controller="poetry--motion--docking">))
      refute reaches?(change, "use_stimulus { controller :docker }")
    end
  end

  def test_a_controller_attached_by_what_poetry_core_holds_still_reaches_every_item
    manifest = ->(targets) { JSON.generate("poetry--core--dismiss" => { "targets" => targets }) }
    behavior = "module Poetry\n  module Core\n    module Behaviors\n      Dismissable = Behavior.new { controller :dismiss }\n    end\n  end\nend\n"
    was = { "#{CORE}/config/controllers_manifest.json" => manifest.([]), "#{CORE}/app/components/poetry/core/behaviors/dismissable.rb" => behavior }
    change(was, { "#{CORE}/config/controllers_manifest.json" => manifest.(%w[button]) }) do |change|
      assert_equal [ "#{CORE}/app/components/poetry/core/behaviors/dismissable.rb (attaches a controller that changed)" ], change[:shared]
    end
  end

  def test_an_index_that_gains_or_loses_a_controller_names_it
    index = lambda do |*names|
      names.flat_map do |name|
        klass = "#{name.split("_").map(&:capitalize).join}Controller"
        [ %(import #{klass} from "@poetry/controllers/#{name}_controller"), %(export { default as #{klass} } from "@poetry/controllers/#{name}_controller"),
          %(  "poetry--core--#{name.tr("_", "-")}": #{klass},) ]
      end.sort.join("\n")
    end
    gained = ->(old, now) { PoetryReach.registered(old, now) }
    assert_equal [ %w[poetry--core--reorderable-list], %w[ReorderableListController] ],
                 gained.(index.("dialog", "toast"), index.("dialog", "reorderable_list", "toast"))
    assert_equal [ %w[poetry--core--toast], %w[ToastController] ], gained.(index.("dialog", "toast"), index.("dialog"))
    assert_equal [ [], [] ], gained.(index.("dialog"), "\n#{index.("dialog")}\n")
    assert_equal [ %w[poetry--motion--dock], %w[DockController] ], gained.("", %(import DockController from "@poetry/motion/dock_controller"\n))
    assert_equal [ %w[poetry--island--island], %w[IslandController] ], gained.("", %(application.register("poetry--island--island", IslandController)\n))
  end

  def test_an_index_that_changes_past_the_controllers_it_loads_still_reaches_every_item
    was = %(import DialogController from "@poetry/controllers/dialog_controller"\ninstallHelpers()\n)
    assert_nil PoetryReach.registered(was, "#{was}installMore()\n")
    assert_nil PoetryReach.registered(was, was.sub("installHelpers()", "installHelpers({ eager: true })"))
    assert_nil PoetryReach.registered(was, was.lines.reverse.join)
    assert_nil PoetryReach.registered(was, %(#{was}import { install } from "@poetry/controllers/helpers"\n))
    assert_nil PoetryReach.registered(was, %(#{was}import ToastController from "./toast_controller"\n))
    file = "#{CORE}/app/javascript/poetry/core/index.js"
    change({ file => was }, { file => "#{was}installMore()\n" }) { |change| assert_equal [ file ], change[:shared] }
  end

  def test_a_controller_an_index_gains_reaches_what_attaches_it
    file = "#{CORE}/app/javascript/poetry/core/index.js"
    was = { file => %(import DialogController from "@poetry/controllers/dialog_controller"\n),
            "#{UI}/app/components/poetry/ui/list/component.rb" => component("List", "use_stimulus { controller(:reorderable_list) }"),
            "#{UI}/app/components/poetry/ui/card/component.rb" => component("Card", "def call = tag.div") }
    now = %(#{was[file]}import ReorderableListController from "@poetry/controllers/reorderable_list_controller"\n)
    change(was, { file => now }) do |change|
      assert_empty change[:shared]
      assert_equal %w[poetry-ui/list], change[:components].to_a
      assert reaches?(change, %(data: { controller: "poetry--core--reorderable-list" }))
    end
  end

  def test_a_helper_that_changed_reaches_what_calls_it
    was = { HELPERS => HELPERS_WERE,
            "#{UI}/app/components/poetry/ui/form/component.rb" => component("Form", "def call = helpers.poetry_field(label: name) { content }"),
            "#{UI}/app/components/poetry/ui/card/component.rb" => component("Card", "# poetry_label draws no card\ndef call = helpers.poetry_button { content }"),
            "#{UI}/lib/poetry/ui/forms/builder.rb" => "module Poetry\n  module Ui\n    module Forms\n      Builder = ->(view) { view.poetry_label(\"Name\") }\n    end\n  end\nend\n" }
    change(was, { HELPERS => HELPERS_WERE.sub("tag.label(text)", %(tag.label(text, class: "label"))) }) do |change|
      assert_empty change[:shared]
      assert_empty change[:checked]
      assert_includes change[:components], "poetry-ui/form"
      refute_includes change[:components], "poetry-ui/card"
      assert_includes change[:names], [ "poetry-ui", "Forms" ]
      assert reaches?(change, "<%= poetry_label(\"Name\") %>")
      assert reaches?(change, "<%= poetry_field(label: \"Name\") { } %>"), "a helper that calls the one that changed"
      refute reaches?(change, "<%= poetry_button { } %>")
      assert reaches?(change, %(helpers.public_send("poetry_\#{kind}"))), "an item that makes a helper's name as it runs"
      assert reaches?(change, "helpers.public_send(entry.fetch(:helper), **options)"), "a call on a view by a name handed to it"
      refute reaches?(change, "helpers.public_send(:poetry_button)")
    end
  end

  def test_a_helpers_declared_contracts_are_the_checks_alone
    change({ HELPERS => HELPERS_WERE }, { HELPERS => HELPERS_WERE.sub("label: :string", "label: :string, hint: :string") }) do |change|
      assert_equal [ HELPERS ], change[:checked]
      assert_empty change[:shared]
      assert_empty change[:direct]
    end
  end

  def test_a_helpers_file_is_read_method_by_method
    changed = ->(now, constants = []) { PoetryReach.helpers_changed(HELPERS_WERE, now, constants) }
    assert_equal [ %w[poetry_label], false ], changed.(HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)"))
    assert_equal [ %w[poetry_link], false ], changed.(HELPERS_WERE.sub("      private\n", "      def poetry_link(href) = tag.a(href: href)\n\n      private\n"))
    assert_equal [ %w[poetry_button], false ], changed.(HELPERS_WERE.sub(/^ +def poetry_button.*\n\n/, ""))
    assert_equal [ [], false ], changed.(HELPERS_WERE.sub("def poetry_label(text) = tag.label(text)", "# Draws a label.\n      def poetry_label(text) = tag.label(text)"))
    moved = HELPERS_WERE.sub("      def poetry_label(text) = tag.label(text)\n\n", "").sub("      private\n", "      private\n\n      def poetry_label(text) = tag.label(text)\n")
    assert_equal [ %w[poetry_label], false ], changed.(moved), "a helper moved under private is no longer one a page may call"
    assert_equal [ [], true ], changed.(HELPERS_WERE.sub("label: :string", "label: :symbol"), PoetryReach::CONTRACT_CONSTANTS)
  end

  def test_a_helpers_file_that_changes_past_its_helpers_still_reaches_every_item
    changed = ->(now, constants = []) { PoetryReach.helpers_changed(HELPERS_WERE, now, constants) }
    assert_nil changed.(HELPERS_WERE.sub("name.to_s.humanize", "name.to_s.titleize")), "a method that is no helper of Poetry's name"
    assert_nil changed.(HELPERS_WERE.sub("%i[stack row]", "%i[stack row grid]")), "helpers made in a loop, outside any method"
    assert_nil changed.(HELPERS_WERE.sub("label: :string", "label: :symbol")), "a constant the reader is not told of"
    assert_nil changed.(HELPERS_WERE.sub("module ComponentsHelper\n", "module ComponentsHelper\n      include Poetry::Ui::Tags\n"))
    assert_nil changed.("#{HELPERS_WERE}\ndef poetry_label(text) = text\n".sub("module Ui\n", "module Ui\n    def self.poetry_label(text) = text\n")), "a name defined twice"
    assert_nil changed.(HELPERS_WERE.sub("module Poetry", "module Poetry(")), "a file that does not parse"
    change({ HELPERS => HELPERS_WERE }, { HELPERS => HELPERS_WERE.sub("name.to_s.humanize", "name.to_s.titleize") }) do |change|
      assert_equal [ HELPERS ], change[:shared]
    end
  end

  def test_a_class_kept_beside_the_helpers_is_reached_by_its_name
    builder = "#{UI}/app/helpers/poetry/ui/form_builder.rb"
    form = "      def poetry_form_with(**, &) = form_with(builder: Poetry::Ui::FormBuilder, **, &)\n\n      private\n"
    was = { HELPERS => HELPERS_WERE.sub("      private\n", form),
            builder => "module Poetry\n  module Ui\n    class FormBuilder < ActionView::Helpers::FormBuilder\n      def label(name) = @template.poetry_label(name)\n    end\n  end\nend\n" }
    items = { "form" => "<%= poetry_form_with(model: record) { |form| form.label(:name) } %>\n",
              "builder" => "<%= form_with(model: record, builder: Poetry::Ui::FormBuilder) { } %>\n", "button" => "<%= poetry_button { } %>\n" }
    change(was, { HELPERS => was[HELPERS].sub("tag.label(text)", "tag.label(text.to_s)") }, items: items) do |change, names|
      assert_empty change[:shared]
      assert_includes change[:names], [ "poetry-ui", "FormBuilder" ]
      assert_equal %w[builder form], names
    end
  end

  def test_a_helper_called_from_a_view_of_the_gems_still_reaches_every_item
    view = "#{UI}/app/views/poetry/ui/_field.html.erb"
    was = { HELPERS => HELPERS_WERE, view => "<%= poetry_label(name) %>\n" }
    change(was, { HELPERS => HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)") }, items: { "plain" => "<p>Plain.</p>\n" }) do |change, names, said|
      assert_equal [ "#{view} (calls a helper that changed)" ], change[:shared]
      assert_equal %w[plain], names
      assert_includes said, "Poetry changed what every item stands on"
    end
  end

  def test_a_helper_called_by_a_method_that_is_none_or_by_a_made_name_still_reaches_every_item
    caller = HELPERS_WERE.sub("def label_for(name) = name.to_s.humanize", "def label_for(name) = poetry_label(name.to_s.humanize)")
    change({ HELPERS => caller }, { HELPERS => caller.sub("tag.label(text)", "tag.label(text.to_s)") }) do |change|
      assert_equal [ "#{HELPERS} in label_for (calls a helper that changed)" ], change[:shared]
    end
    sender = "#{UI}/app/views/poetry/ui/_any.html.erb"
    was = { HELPERS => HELPERS_WERE, sender => %(<%= public_send("poetry_\#{kind}") %>\n) }
    change(was, { HELPERS => HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)") }) do |change|
      assert_equal [ "#{sender} (may call a helper that changed, by a name it makes)" ], change[:shared]
    end
  end

  def test_a_helpers_file_is_read_definition_by_definition
    more = <<-RUBY
          SCRIPT = <<~JS
            try { document.documentElement.dataset.theme = "dark" } catch (error) {}
          JS

          def poetry_script = tag.script(SCRIPT.html_safe)
          alias poetry_theme_script poetry_script

          private
    RUBY
    pieces = PoetryReach.pieces("poetry-ui", "app/helpers/poetry/ui/components_helper.rb", HELPERS_WERE.sub("      private\n", more))
    by = pieces.group_by { _1[3] }.transform_values { |list| list.map { _1[4] } }
    assert_equal %w[SCRIPT poetry_button poetry_field poetry_label poetry_row poetry_script poetry_stack poetry_theme_script], by[:word].sort,
                 "a helper, one made by a loop over a list written out, one given another name, and a constant; the declared contracts aside"
    assert_equal [ "label_for", nil ], by[:shared], "a method of another name, and what is left"
    refute_match(/\btry\b|poetry_|label_for|HELPER_CONTRACTS/, pieces.last[2], "what is left holds no definition, nor a text written below one")
    assert_match(/\btry\b/, pieces.find { _1[4] == "SCRIPT" }[2])
    assert_equal [ [ "poetry-ui", "app/helpers/poetry/ui/components_helper.rb", "module Poetry(", :shared ] ],
                 PoetryReach.pieces("poetry-ui", "app/helpers/poetry/ui/components_helper.rb", "module Poetry(")
  end

  def test_what_the_pilot_host_draws_every_page_with_reaches_every_item
    layout = "app/views/layouts/application.html.erb"
    locale = ->(close) { { "en" => { "poetry" => { "dialog" => { "close" => close } } } }.to_yaml }
    manifest = ->(targets) { JSON.generate("poetry--core--theme" => { "targets" => targets }) }
    was = { HELPERS => HELPERS_WERE, "#{UI}/config/locales/en.yml" => locale.("Close"), "#{CORE}/config/controllers_manifest.json" => manifest.([]) }
    items = { "button" => "<%= poetry_button { } %>\n", "label" => "<%= poetry_label(\"Name\") %>\n", "plain" => "<p>Plain.</p>\n" }
    helper = { HELPERS => HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)") }
    change(was, helper, items: items) { |_, names| assert_equal %w[label], names }
    change(was, helper, items: items, host: { layout => "<head><%= poetry_label(\"Theme\") %></head>\n<%= yield %>\n" }) do |change, names, said|
      assert_equal [ "#{layout} of the pilot host (calls a helper that changed)" ], change[:shared]
      assert_equal %w[button label plain], names
      assert_includes said, "#{layout} of the pilot host"
    end
    helpers = { "app/helpers/pilot_helper.rb" => "module PilotHelper\n  def closing = t(\"poetry.dialog.close\")\nend\n" }
    change(was, { "#{UI}/config/locales/en.yml" => locale.("Close it") }, items: items, host: helpers) do |change, names|
      assert_equal [ "app/helpers/pilot_helper.rb of the pilot host (names a translation that changed)" ], change[:shared]
      assert_equal %w[button label plain], names
    end
    script = { "app/javascript/controllers/theme.js" => %(document.body.dataset.controller = "poetry--core--theme"\n) }
    change(was, { "#{CORE}/config/controllers_manifest.json" => manifest.(%w[toggle]) }, items: items, host: script) do |change, names|
      assert_equal [ "app/javascript/controllers/theme.js of the pilot host (attaches a controller that changed)" ], change[:shared]
      assert_equal %w[button label plain], names
    end
    apart = { "script/prove" => "# poetry_label is one of Poetry's helpers\n", "app/assets/images/label.svg" => "<svg><!-- poetry_label --></svg>\n" }
    change(was, helper, items: items, host: apart) do |_, names|
      assert_equal %w[label], names, "the scripts that prove, and a file with no text to read, draw no page"
    end
  end

  def test_an_items_own_files_reach_it_and_the_items_that_build_on_it_come_with_it
    items = {
      "by-demo" => "<%= poetry_label(\"Name\") %>\n",
      "by-copy" => { "demo.html.erb" => "<%= render Community::Named::Component.new %>\n",
                     "files/app/components/community/named/component.html.erb" => "<%= helpers.poetry_label(\"Name\") %>\n" },
      "by-probe" => { "demo.html.erb" => "<p>Plain.</p>\n", "probe.rb" => "page.poetry_label(\"Name\")\n" },
      "above" => { "demo.html.erb" => "<p>Plain.</p>\n", "item.yml" => { "registryDependencies" => %w[by-copy] } },
      "plain" => "<p>Plain.</p>\n"
    }
    change({ HELPERS => HELPERS_WERE }, { HELPERS => HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)") }, items: items) do |_, names|
      assert_equal %w[above by-copy by-demo by-probe], names
    end
  end

  def test_a_library_file_used_only_by_a_helper_reaches_what_calls_the_helper
    library = "#{UI}/lib/poetry/ui/attachment_lifecycle.rb"
    lifecycle = "module Poetry\n  module Ui\n    module AttachmentLifecycle\n      def self.for(record) = record.attached? ? :kept : :gone\n    end\n  end\nend\n"
    helper = "      def poetry_attachment_for(record) = tag.span(Poetry::Ui::AttachmentLifecycle.for(record))\n\n      private\n"
    was = { HELPERS => HELPERS_WERE.sub("      private\n", helper), library => lifecycle }
    items = { "attached" => "<%= poetry_attachment_for(file) %>\n", "button" => "<%= poetry_button { } %>\n" }
    change(was, { library => lifecycle.sub(":gone", ":lost") }, items: items) do |change, names|
      assert_empty change[:shared]
      assert_equal [ [ "poetry-ui", "AttachmentLifecycle" ] ], change[:names]
      assert_equal %w[attached], names
    end
  end

  def test_a_library_file_is_used_by_the_names_it_defines
    version = "#{UI}/lib/poetry/ui/version.rb"
    numbered = ->(number) { "module Poetry\n  module Ui\n    VERSION = \"#{number}\"\n  end\nend\n" }
    was = { version => numbered.("0.1.0"), "#{UI}/app/components/poetry/ui/badge/component.rb" => component("Badge", "def call = tag.span(VERSION)"),
            "#{UI}/app/components/poetry/ui/card/component.rb" => component("Card", "def call = tag.div") }
    items = { "badge" => "<%= poetry_badge %>\n", "stamped" => "<p><%= Poetry::Ui::VERSION %></p>\n", "card" => "<%= poetry_card %>\n" }
    facts = { "helpers" => { "poetry_badge" => %w[poetry-ui badge], "poetry_card" => %w[poetry-ui card] } }
    change(was, { version => numbered.("0.2.0") }, items: items, facts: facts) do |change, names|
      assert_empty change[:shared]
      assert_equal [ %w[poetry-ui Version], %w[poetry-ui VERSION] ], change[:names]
      assert_equal %w[badge stamped], names
    end
    assert_equal %w[Menus], PoetryReach.handles("poetry-ui", "Menus", "module Poetry\n  module Ui\n    module Menus\n      ROLES = %w[menu]\n    end\n  end\nend\n")
    assert_equal %w[Cli CLI], PoetryReach.handles("poetry-ui", "Cli", "module Poetry\n  module Ui\n    module CLI\n    end\n  end\nend\n")
    patch = "#{UI}/lib/poetry/ui/core_ext.rb"
    change({ patch => "String.include(Comparable)\n" }, { patch => "String.prepend(Comparable)\n" }, items: items) do |change, names|
      assert_equal [ patch ], change[:shared], "a file that defines no name: nothing says what uses it"
      assert_equal %w[badge card stamped], names
    end
  end

  # poetry-core's importmap, and a tree of its scripts where a controller
  # (dismissable) is put on the page by a script another controller
  # imports, and by no Ruby and no template.
  CORE_PINS = <<~RUBY
    pin "@poetry/controllers", to: "poetry/core/index.js"
    pin_all_from File.expand_path("../app/javascript/poetry/core", __dir__), under: "@poetry/controllers", to: "poetry/core"
  RUBY
  CORE_SCRIPTS = "#{CORE}/app/javascript/poetry/core".freeze
  LAYERED = {
    "#{CORE}/config/importmap.rb" => CORE_PINS,
    "#{CORE_SCRIPTS}/index.js" => <<~JS,
      import DismissableController from "@poetry/controllers/dismissable_controller"
      import MenuController from "@poetry/controllers/menu_controller"
      import TabsController from "@poetry/controllers/tabs_controller"
      export const controllers = {
        "poetry--core--dismissable": DismissableController,
        "poetry--core--menu": MenuController,
        "poetry--core--tabs": TabsController,
      }
    JS
    "#{CORE_SCRIPTS}/behaviors/layers.js" => %(export function useLayers(controller) { controller.element.dataset.controller += " poetry--core--dismissable" }\n),
    "#{CORE_SCRIPTS}/menu_controller.js" => %(import { useLayers } from "@poetry/controllers/behaviors/layers"\nexport default class extends Controller { connect() { useLayers(this) } }\n),
    "#{CORE_SCRIPTS}/dismissable_controller.js" => "export default class extends Controller { close() {} }\n",
    "#{CORE_SCRIPTS}/tabs_controller.js" => "export default class extends Controller { select() {} }\n",
    "#{UI}/app/components/poetry/ui/menu/component.rb" => format(COMPONENT, "Menu", "        use_stimulus { controller :menu }"),
    "#{UI}/app/components/poetry/ui/tabs/component.rb" => format(COMPONENT, "Tabs", "        use_stimulus { controller :tabs }")
  }.freeze
  LAYERED_ITEMS = { "menu-by-helper" => "<%= poetry_menu { } %>\n", "menu-by-identifier" => %(<div data-controller="poetry--core--menu"></div>\n),
                    "tabs" => "<%= poetry_tabs { } %>\n", "plain" => "<p>Plain.</p>\n" }.freeze
  LAYERED_FACTS = { "helpers" => { "poetry_menu" => %w[poetry-ui menu], "poetry_tabs" => %w[poetry-ui tabs] } }.freeze

  def test_a_controller_another_script_attaches_as_it_runs_reaches_what_loads_that_script
    script = "#{CORE_SCRIPTS}/dismissable_controller.js"
    change(LAYERED, { script => LAYERED[script].sub("close() {}", "close() { this.element.hidden = true }") }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[poetry-ui/menu], change[:components].to_a
      assert_equal %w[menu-by-helper menu-by-identifier], names
    end
  end

  def test_a_controller_an_index_loses_reaches_what_loads_the_script_that_attaches_it
    index = "#{CORE_SCRIPTS}/index.js"
    change(LAYERED, { index => LAYERED[index].sub(%(  "poetry--core--dismissable": DismissableController,\n), "") }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[menu-by-helper menu-by-identifier], names
    end
    manifest = ->(targets) { JSON.generate("poetry--core--dismissable" => { "targets" => targets }) }
    was = LAYERED.merge("#{CORE}/config/controllers_manifest.json" => manifest.([]))
    change(was, { "#{CORE}/config/controllers_manifest.json" => manifest.(%w[panel]) }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[menu-by-helper menu-by-identifier], names
    end
  end

  def test_a_controller_an_index_names_past_the_lines_that_load_it_still_reaches_every_item
    index = "#{CORE_SCRIPTS}/index.js"
    was = LAYERED.merge(index => %(#{LAYERED[index]}export const LAYER = "poetry--core--dismissable"\n))
    script = "#{CORE_SCRIPTS}/dismissable_controller.js"
    change(was, { script => "#{LAYERED[script]}// and more\n" }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names|
      assert_equal [ "#{index} (names a controller the change reaches, past the lines that load controllers)" ], change[:shared]
      assert_equal LAYERED_ITEMS.keys.sort, names
    end
  end

  # A guard the index installs on every page, which loads a script that
  # makes the attributes it looks for from a list of controllers.
  GUARDED = LAYERED.merge(
    "#{CORE_SCRIPTS}/index.js" => %(import { guard } from "@poetry/controllers/helpers/guard"\n#{LAYERED["#{CORE_SCRIPTS}/index.js"]}guard()\n),
    "#{CORE_SCRIPTS}/helpers/guard.js" => %(import { WORDS } from "@poetry/controllers/helpers/panels"\nexport const guard = () => document.querySelector(WORDS[0])\n)
  ).freeze
  PANELS = "#{CORE_SCRIPTS}/helpers/panels.js".freeze
  LISTS_MENU = <<~'JS'.freeze
    export const WORDS = Object.freeze([
      ...["menu", "hover-card"]
        .map((name) => `data-poetry--core--${name}-open-value`),
      "data-poetry--core--menubar-value-value"
    ])
  JS

  def test_a_script_on_every_page_that_lists_controllers_names_those_and_no_other
    listing = GUARDED.merge(PANELS => LISTS_MENU)
    changed = ->(name) { { "#{CORE_SCRIPTS}/#{name}_controller.js" => "#{LAYERED["#{CORE_SCRIPTS}/#{name}_controller.js"]}// and more\n" } }
    change(listing, changed.("tabs"), items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[tabs], names
    end
    change(listing, changed.("menu"), items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names|
      assert_equal [ "#{CORE_SCRIPTS}/helpers/guard.js (loaded on every page, and reached through panels.js, which names a controller the change reaches)" ], change[:shared]
      assert_equal LAYERED_ITEMS.keys.sort, names
    end
  end

  def test_a_script_on_every_page_that_makes_a_controllers_name_as_it_runs_reaches_every_item_and_is_named
    changed = { "#{CORE_SCRIPTS}/tabs_controller.js" => "#{LAYERED["#{CORE_SCRIPTS}/tabs_controller.js"]}// and more\n" }
    making = GUARDED.merge(PANELS => LISTS_MENU.sub('"hover-card"', "last"))
    change(making, changed, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, names, said|
      why = "#{CORE_SCRIPTS}/helpers/guard.js (loaded on every page, and reached through panels.js, which makes a controller's name as it runs, which may be any controller's)"
      assert_equal [ why ], change[:shared]
      assert_equal LAYERED_ITEMS.keys.sort, names
      assert_includes said, why
    end
    itself = GUARDED.merge("#{CORE_SCRIPTS}/helpers/guard.js" => "export const guard = (name) => document.querySelector(`[data-controller~=\"poetry--core--${name}\"]`)\n")
    change(itself, changed, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, _|
      assert_equal [ "#{CORE_SCRIPTS}/helpers/guard.js (loaded on every page, and makes a controller's name as it runs, which may be any controller's)" ], change[:shared]
    end
    change(GUARDED.merge(PANELS => LISTS_MENU), { PANELS => "#{LISTS_MENU}// and more\n" }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, _|
      assert_equal [ "#{CORE_SCRIPTS}/helpers/guard.js (loaded on every page, and reached through panels.js, which changed)" ], change[:shared]
    end
  end

  def test_a_script_on_every_page_that_makes_its_list_from_another_scripts_reaches_every_item
    commented = GUARDED.merge(PANELS => <<~'JS', "#{CORE_SCRIPTS}/helpers/kinds.js" => %(export const KINDS = ["menu", "tabs"]\n))
      import { KINDS } from "@poetry/controllers/helpers/kinds"
      export const WORDS = KINDS // today: ["menu"]
        .map((name) => `data-poetry--core--${name}-open-value`)
    JS
    change(commented, { "#{CORE_SCRIPTS}/tabs_controller.js" => "#{LAYERED["#{CORE_SCRIPTS}/tabs_controller.js"]}// and more\n" }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |_, names|
      assert_equal LAYERED_ITEMS.keys.sort, names
    end
  end

  # An outlet's attribute names the controller that has it and the one it
  # stands for.
  def test_a_script_on_every_page_that_names_an_outlet_names_both_its_controllers
    [ '["data-poetry--core--menu-poetry--core--tabs-outlet"]', '["tabs"].map((name) => `data-poetry--core--menu-poetry--core--${name}-outlet`)' ].each do |words|
      outlet = GUARDED.merge(PANELS => "export const WORDS = #{words}\n")
      %w[menu tabs].each do |name|
        changed = { "#{CORE_SCRIPTS}/#{name}_controller.js" => "#{LAYERED["#{CORE_SCRIPTS}/#{name}_controller.js"]}// and more\n" }
        change(outlet, changed, items: LAYERED_ITEMS, facts: LAYERED_FACTS) { |_, names| assert_equal LAYERED_ITEMS.keys.sort, names, "#{words}, #{name}" }
      end
    end
  end

  # What is said of a script on every page: the script it was first
  # reached from, however far, and what that one holds of the change.
  def test_a_script_on_every_page_says_through_which_script_the_change_reaches_it
    guard, middle, say, zones = %w[guard middle say zones].map { "#{CORE_SCRIPTS}/helpers/#{_1}.js" }
    menu, tabs, index = %w[menu_controller tabs_controller index].map { "#{CORE_SCRIPTS}/#{_1}.js" }
    listing = GUARDED.merge(PANELS => LISTS_MENU)
    said = lambda do |was, *files|
      found = nil
      change(was, files.to_h { [ _1, "#{was[_1]}// and more\n" ] }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) { |change, _| found = change[:shared] }
      found
    end
    named = [ "#{guard} (loaded on every page, and reached through panels.js, which names a controller the change reaches)" ]

    far = listing.merge(guard => %(import { X } from "@poetry/controllers/helpers/middle"\nexport const guard = () => X\n),
                        middle => %(import { WORDS } from "@poetry/controllers/helpers/panels"\nexport const X = WORDS\n))
    assert_equal named, said.(far, menu), "two scripts away"
    two = listing.merge(guard => %(import { Z } from "@poetry/controllers/helpers/zones"\n#{listing[guard]}), zones => %(export const Z = "poetry--core--menu"\n))
    assert_equal named, said.(two, menu), "through two scripts"
    helped = listing.merge(menu => %(import { say } from "@poetry/controllers/helpers/say"\n#{listing[menu]}), say => "export const say = 1\n")
    assert_equal named, said.(helped, say), "a helper of the controller's"
    also = listing.merge(PANELS => "#{LISTS_MENU}export const any = (name) => `poetry--core--${name}`\n")
    assert_equal named, said.(also, menu), "one that makes a name too"
    manifest = "#{CORE}/config/controllers_manifest.json"
    told = listing.merge(manifest => JSON.generate("poetry--core--menu" => { "targets" => [] }))
    change(told, { manifest => JSON.generate("poetry--core--menu" => { "targets" => %w[panel] }), PANELS => "#{LISTS_MENU}// and more\n" }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, _|
      assert_equal [ named.first.sub("names a controller the change reaches", "changed") ], change[:shared], "one that changed too"
    end

    makes = listing.merge(index => "#{listing[index]}export const own = (name) => `poetry--core--${name}`\n")
    assert_equal [ "#{index} (makes a controller's name as it runs, which may be any controller's, past the lines that load controllers)" ], said.(makes, tabs)
  end

  def test_a_script_on_every_page_that_takes_a_controller_from_an_index_that_lost_it_says_so
    index = "#{CORE_SCRIPTS}/index.js"
    takes = GUARDED.merge(PANELS => %(import { DismissableController } from "@poetry/controllers"\nexport const WORDS = [DismissableController]\n))
    change(takes, { index => takes[index].sub(%(  "poetry--core--dismissable": DismissableController,\n), "") }, items: LAYERED_ITEMS, facts: LAYERED_FACTS) do |change, _|
      assert_equal [ "#{CORE_SCRIPTS}/helpers/guard.js (loaded on every page, and reached through panels.js, which names what changed)" ], change[:shared]
    end
  end

  def test_a_list_of_plain_words_put_into_a_controllers_attribute_is_read_as_written_out
    { 'const A = ["menu", "hover-card"].map((name) => `data-poetry--core--${name}-open-value`)' =>
        %w[data-poetry--core--menu-open-value data-poetry--core--hover-card-open-value],
      "[...['menu',\n  'tabs',\n].map(id => `data-poetry--core--${id}-panel-target`)]" => %w[data-poetry--core--menu-panel-target data-poetry--core--tabs-panel-target],
      'const A = ["motion"].map((gem) => `data-poetry--${gem}--dock-${gem}-class`)' => %w[data-poetry--motion--dock-motion-class],
      '["a", "b-c"].map((name) => `data-poetry--core--menu-${name}-param`)' => %w[data-poetry--core--menu-a-param data-poetry--core--menu-b-c-param],
      'all(["dock"].map((name) => `data-poetry--motion--${name}-gap-value`))' => %w[data-poetry--motion--dock-gap-value],
      "// The docks.\nconst A = [\"dock\"].map((name) => `data-poetry--motion--${name}-gap-value`)" => %w[data-poetry--motion--dock-gap-value]
    }.each do |script, attributes|
      whole = PoetryReach.written_out(script)
      refute_match PoetryReach::COMPOSED, whole, script
      assert_equal attributes, whole.scan(/data-[a-z0-9-]+/), script
    end
  end

  def test_a_name_made_in_any_other_way_may_be_any_controllers
    [ "NAMES.map((name) => `data-poetry--core--${name}-open-value`)",
      '["menu", other].map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu", ...others].map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu", `${other}`].map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu " + other].map((name) => `data-poetry--core--${name}-open-value`)',
      'NAMES["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      "const a = NAMES\n[\"menu\"].map((name) => `data-poetry--core--${name}-open-value`)",
      "const a = NAMES // today: [\"menu\"]\n  .map((name) => `data-poetry--core--${name}-open-value`)",
      "const a = NAMES // = [\"menu\"]\n  .map((name) => `data-poetry--core--${name}-open-value`)",
      "const a = NAMES // by kind:\n  [\"menu\"].map((name) => `data-poetry--core--${name}-open-value`)",
      "first()\nconst a = NAMES // ...[\"menu\"]\n  .map((name) => `data-poetry--core--${name}-open-value`)",
      'NAMES /* by kind */ ["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      'NAMES.return["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      '"names"["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      "'names'[\"menu\"].map((name) => `data-poetry--core--${name}-open-value`)",
      '`names`["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      '({ menu })["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      'const a = { menu }["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      '["tag_group"].map((name) => `data-poetry--core--${name}-open-value`)',
      '["hoverCard"].map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu", ""].map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu"].map((name) => `data-poetry--core--${name}-open`)',
      '["menu"].map((name) => `poetry--core--${name}-open-value`)',
      '["tabs"].map((name) => `data-poetry--core--menu-poetry--core--${name}-outlet`)',
      'names()["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      'NAMES?.["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      'NAMES["all"]["menu"].map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu"].concat(others).map((name) => `data-poetry--core--${name}-open-value`)',
      '["menu"].map((name, at) => `data-poetry--core--${others[at]}-open-value`)',
      '["menu"].map((name) => `data-poetry--core--${other}-open-value`)',
      '["menu"].map((name) => `data-poetry--core--${name}-${other}-value`)',
      '["menu"].map((name) => `data-poetry--core--${name + other}-open-value`)',
      '["menu"].map((name) => { return `data-poetry--core--${name}-open-value` })',
      '["menu"].map((name) => `data-poetry--core--${name}-open-value` + other)',
      '["menu"].map((name) => `data-poetry--core--${name}`)',
      '["menu"].map((name) => `poetry--core--${name}`)',
      '["menu"].map((name) => `[data-poetry--core--${name}-open-value="${other}"]`)',
      '["menu"].flatMap((name) => `data-poetry--core--${name}-open-value`)',
      '["menu"].map((name) => `data-poetry--core--${name}-open-value`).concat(more.map((name) => `poetry--core--${name}`))',
      '["menu"].map((name) => "poetry--core--" + name)' ].each { assert_match PoetryReach::COMPOSED, PoetryReach.written_out(_1), _1 }
  end

  # poetry-motion's importmap: a controller's script is pinned by the name
  # of its file, and the engine under a specifier that is not its path.
  MOTION_PINS = <<~RUBY
    motion = File.expand_path("../app/javascript/poetry/motion", __dir__)
    pin "@poetry/motion", to: "poetry/motion/index.js"
    Dir.glob("*_controller.js", base: motion).each { |file| pin "@poetry/motion/\#{file.delete_suffix(".js")}", to: "poetry/motion/\#{file}" }
    pin "@poetry/motion/engine", to: "poetry/motion-kernel/engine.js", preload: false
  RUBY
  MOTION_SCRIPTS = "#{MOTION}/app/javascript/poetry".freeze
  MOVING = {
    "#{MOTION}/config/importmap.rb" => MOTION_PINS,
    "#{MOTION_SCRIPTS}/motion/index.js" => %(import DockController from "@poetry/motion/dock_controller"\nimport TiltController from "@poetry/motion/tilt_controller"\n),
    "#{MOTION_SCRIPTS}/motion-kernel/engine.js" => "export const animate = () => {}\n",
    "#{MOTION_SCRIPTS}/motion/dock_controller.js" => %(import { animate } from "@poetry/motion/engine"\nexport default class extends Controller { connect() { animate() } }\n),
    "#{MOTION_SCRIPTS}/motion/tilt_controller.js" => "export default class extends Controller {}\n",
    "#{MOTION_SCRIPTS}/motion/loose.js" => "export const loose = 1\n"
  }.freeze
  MOVING_ITEMS = { "docked" => %(<div data-controller="poetry--motion--dock"></div>\n), "tilted" => %(<div data-controller="poetry--motion--tilt"></div>\n) }.freeze

  def test_a_script_is_followed_by_the_specifier_an_importmap_pins_it_under
    engine = "#{MOTION_SCRIPTS}/motion-kernel/engine.js"
    change(MOVING, { engine => "export const animate = () => { requestAnimationFrame(animate) }\n" }, items: MOVING_ITEMS) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[docked], names
    end
    renamed = { "config/importmap.rb" => %(pin "application"\npin_all_from "app/javascript/controllers", under: "controllers"\npin "kernel", to: "poetry/motion-kernel/engine.js"\n) }
    importing = MOVING_ITEMS.merge("kernel" => %(<script type="module">import { animate } from "kernel"</script>\n))
    change(MOVING, { engine => "export const animate = () => { requestAnimationFrame(animate) }\n" }, items: importing, host: renamed) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[docked kernel], names, "a specifier the pilot host pins the script under"
    end
    root = "/checkout"
    PoetryReach.forget
    standing(Catalog::ROOT, poetry: root) do
      PoetryReach.instance_variable_set(:@pins, [ { "@poetry/motion/engine" => [ "poetry/motion-kernel/engine.js" ] }, [ [ "@poetry/motion/behaviors", "poetry/motion/behaviors" ] ], [] ])
      at = ->(path) { PoetryReach.specifiers("#{root}/gems/poetry-motion/app/javascript/#{path}") }
      assert_equal %w[@poetry/motion/engine @poetry/motion-kernel/engine], at.("poetry/motion-kernel/engine.js")
      assert_equal %w[@poetry/motion/behaviors/animate], at.("poetry/motion/behaviors/animate.js")
      assert_equal %w[@poetry/controllers/index @poetry/controllers], at.("poetry/core/index.js")
    end
  end

  def test_a_script_no_file_is_found_to_load_still_reaches_every_item
    loose = "#{MOTION_SCRIPTS}/motion/loose.js"
    change(MOVING, { loose => "export const loose = 2\n" }, items: MOVING_ITEMS) do |change, names, said|
      assert_equal [ "#{loose} (no file was found to load it)" ], change[:shared]
      assert_equal %w[docked tilted], names
      assert_includes said, "no file was found to load it"
    end
    loads = { "app/views/layouts/application.html.erb" => %(<script type="module">import "@poetry/motion/loose"</script>\n) }
    change(MOVING, { loose => "export const loose = 2\n" }, items: MOVING_ITEMS, host: loads) do |change, names|
      assert_equal [ "app/views/layouts/application.html.erb of the pilot host (loads a script that changed)" ], change[:shared]
      assert_equal %w[docked tilted], names
    end
    loading = MOVING_ITEMS.merge("loose" => %(<script type="module">import("@poetry/motion/loose")</script>\n))
    change(MOVING, { loose => "export const loose = 2\n" }, items: loading) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[loose], names
    end
  end

  def test_an_importmap_that_cannot_be_read_still_reaches_every_item
    pins = "#{MOTION}/config/importmap.rb"
    was = MOVING.merge(pins => "#{MOTION_PINS}PINNED.each { |name, target| pin name, to: target }\n")
    engine = "#{MOTION_SCRIPTS}/motion-kernel/engine.js"
    change(was, { engine => "export const animate = () => { requestAnimationFrame(animate) }\n" }, items: MOVING_ITEMS) do |change, names|
      assert_equal [ "#{pins} (its pins could not be read)" ], change[:shared]
      assert_equal %w[docked tilted], names
    end
  end

  def test_a_file_that_moves_is_read_at_the_path_it_left
    component = "#{UI}/app/components/poetry/ui/separator/component.rb"
    was = { "#{UI}/poetry-ui.gemspec" => GEMSPEC, "#{UI}/lib/poetry/ui/version.rb" => "VERSION = 1\n", "#{UI}/eval/README.md" => "Evals.\n",
            component => component("Separator", "def call = tag.hr") }
    items = { "divided" => "<%= poetry_separator %>\n", "plain" => "<p>Plain.</p>\n" }
    facts = { "helpers" => { "poetry_separator" => %w[poetry-ui separator] } }
    change(was, moved: { component => "#{UI}/eval/separator_component.rb" }, committed: true, items: items, facts: facts) do |change, names|
      assert_equal [ "#{UI}/eval/separator_component.rb" ], change[:unshipped]
      assert_empty change[:shared]
      assert_equal %w[poetry-ui/separator], change[:components].to_a
      assert_equal %w[divided], names
    end
    change(was, moved: { component => "#{UI}/eval/separator_component.rb" }, items: items, facts: facts) do |_, names|
      assert_equal %w[divided], names, "a move that is not committed yet"
    end
  end

  def test_what_an_entry_file_hands_its_registry_is_read_when_a_registry_is_made
    entry = "#{UI}/lib/poetry/ui.rb"
    builder = "#{UI}/app/helpers/poetry/ui/form_builder.rb"
    select = "#{UI}/app/components/poetry/ui/select/component.rb"
    form = "      def poetry_form_with(**, &) = form_with(builder: Poetry::Ui::FormBuilder, **, &)\n\n      private\n"
    was = { entry => <<~RUBY, builder => <<~BUILDER, select => component("Select", "def call = tag.select"), HELPERS => HELPERS_WERE.sub("      private\n", form) }
      module Poetry
        module Ui
          def self.registry
            Poetry::Core::Registry.new(source_root: root, helpers: { "poetry_select" => { "yields" => "its options" } },
                                       form_builder: Poetry::Ui::FormBuilder.registry_section)
          end
        end
      end
    RUBY
      module Poetry
        module Ui
          class FormBuilder < ActionView::Helpers::FormBuilder
            def self.registry_section = { "methods" => %w[select] }

            def select(name) = @template.render(Poetry::Ui::Select::Component.new(name: name))
          end
        end
      end
    BUILDER
    items = { "form" => "<%= poetry_form_with(model: record) { |form| form.select(:size) } %>\n", "plain" => "<p>Plain.</p>\n" }
    is = { select => component("Select", "def call = tag.select(class: \"select\")") }
    change(was, is, items: items) do |change, names|
      assert_empty change[:shared]
      assert_equal %w[form], names
    end
    asks = { "app/views/pilot/registry.html.erb" => "<%= Poetry::Ui.registry.components.size %> components\n" }
    change(was, is, items: items, host: asks) do |change, names|
      assert_equal [ "#{entry} (uses a name that changed)" ], change[:shared], "a page may make a registry: what the entry file hands it counts"
      assert_equal %w[form plain], names
    end
  end

  def test_a_rule_that_sets_a_change_aside_looks_through_the_pilot_host_and_the_items_first
    task = TASK
    was = { task => DEFINED }
    is = { task => DEFINED.gsub("(1)", "(2)") }
    change(was, is, host: { "config/initializers/tasks.rb" => "Rails.application.load_tasks\n" }) { |change| assert_equal [ task ], change[:shared] }
    change(was, is, items: { "raked" => "<%= Rake::Task[\"poetry:design\"].invoke %>\n" }) { |change| assert_equal [ task ], change[:shared] }
    change(was, is, host: { "bin/rake" => "require \"rake\"\nRake.application.run\n" }) { |change| assert_equal [ task ], change[:checked] }
    registry = ->(arguments) { { "components" => {}, "helpers" => {}, "helper_args" => arguments }.to_yaml }
    file = "#{UI}/config/component_registry.yml"
    reads = { "#{UI}/app/components/poetry/ui/hint/component.rb" => component("Hint", "def arity = Poetry::Ui.registry_helper_args.fetch(name)\n\ndef args = registry.helper_args") }
    change({ file => registry.({}) }.merge(reads), { file => registry.({ "poetry_button" => 1 }) }) { |change| assert_equal [ file ], change[:shared] }
    contracts = { HELPERS => HELPERS_WERE.sub("label: :string", "label: :string, hint: :string") }
    asks = { "app/views/pilot/registry.html.erb" => "<%= Poetry::Ui.registry.helpers.size %> helpers\n" }
    change({ HELPERS => HELPERS_WERE }, contracts, host: asks) { |change| assert_equal [ HELPERS ], change[:shared] }
    reading = HELPERS_WERE.sub("poetry_label(label) + capture(&)", "poetry_label(HELPER_CONTRACTS.dig(\"poetry_field\", :label)) + capture(&)")
    change({ HELPERS => reading }, { HELPERS => reading.sub("label: :string", "label: :symbol") }) { |change| assert_equal [ HELPERS ], change[:shared] }
    described = "#{UI}/config/component_descriptions.yml"
    lines = ->(text) { { "poetry/ui/button" => text }.to_yaml }
    change({ described => lines.("A button.") }, { described => lines.("A button to press.") }, host: asks) { |change| assert_equal [ described ], change[:shared] }
  end

  def test_a_gems_descriptions_are_read_line_by_line
    was = { "poetry/ui/button" => "A button.", "poetry/ui/card" => "A card." }.to_yaml
    now = { "poetry/ui/button" => "A button to press.", "poetry/ui/card" => "A card.", "poetry/ui/inbox_link" => "A link to an inbox." }.to_yaml
    assert_equal %w[poetry-ui/button poetry-ui/inbox-link], PoetryReach.described(was, now).sort
    assert_equal %w[poetry-ui/card], PoetryReach.described(was, { "poetry/ui/button" => "A button." }.to_yaml)
    assert_nil PoetryReach.described(was, { "poetry/ui/button" => "A button.", "poetry/ui/card" => "A card.", "defaults" => "None." }.to_yaml)
    assert_nil PoetryReach.described(was, %w[poetry/ui/button].to_yaml)
    file = "#{UI}/config/component_descriptions.yml"
    change({ file => was }, { file => now }) do |change|
      assert_empty change[:shared]
      assert_equal %w[poetry-ui/button poetry-ui/inbox-link], change[:components].to_a.sort
    end
  end

  def test_translations_are_read_key_by_key_and_reach_what_names_their_group
    locale = ->(groups) { { "en" => { "poetry" => groups } }.to_yaml }
    was = locale.("dialog" => { "close" => "Close" }, "button" => { "loading" => "Loading" })
    now = locale.("dialog" => { "close" => "Close dialog" }, "button" => { "loading" => "Loading" }, "inbox_link" => { "open" => "Open" })
    assert_equal %w[dialog inbox_link], PoetryReach.translated(was, now).sort
    file = "#{UI}/config/locales/en.yml"
    files = { file => was,
              "#{UI}/app/components/poetry/ui/dialog/component.rb" => component("Dialog", %(def close = t("poetry.dialog.close"))),
              "#{UI}/app/components/poetry/ui/button/component.rb" => component("Button", %(def loading = t("poetry.button.loading"))),
              "#{UI}/app/components/poetry/ui/any/component.rb" => component("Any", %(def close = t("poetry.\#{kind}.close"))) }
    change(files, { file => now }) do |change|
      assert_empty change[:shared]
      assert_equal %w[poetry-ui/any poetry-ui/dialog], change[:components].to_a.sort
      assert reaches?(change, %(<%= t("poetry.dialog.close") %>))
      refute reaches?(change, %(<%= t("poetry.button.loading") %>))
    end
    change({ "#{UI}/lib/poetry/ui/version.rb" => "VERSION = 1\n" }, {}, fresh: { "#{UI}/config/locales/fr.yml" => { "fr" => { "poetry" => { "dialog" => { "close" => "Fermer" } } } }.to_yaml }) do |change|
      assert_empty change[:shared]
      assert reaches?(change, %(t("poetry.dialog.close")))
    end
  end

  def test_a_translation_outside_a_group_of_poetrys_still_reaches_every_item
    locale = ->(tree) { { "en" => tree }.to_yaml }
    was = locale.("poetry" => { "dialog" => { "close" => "Close" } })
    assert_nil PoetryReach.translated(was, locale.("poetry" => { "dialog" => { "close" => "Close" } }, "date" => { "formats" => { "short" => "%b %d" } }))
    assert_nil PoetryReach.translated(was, locale.("poetry" => { "dialog" => { "close" => "Close" }, "loading" => "Loading" }))
    assert_nil PoetryReach.translated(was, locale.("poetry" => { "dialog" => { "close" => "Close" }, "ui" => { "dialog" => { "component" => { "close" => "Close" } } } })),
               "a key under a gem's own name, which a component may ask for by its place"
    assert_nil PoetryReach.translated(was, "en: [")
    file = "#{UI}/config/locales/en.yml"
    change({ file => was }, { file => locale.("poetry" => { "dialog" => { "close" => "Close" } }, "hello" => "Hello") }) do |change|
      assert_equal [ file ], change[:shared]
    end
  end

  def test_what_poetry_core_holds_stands_under_every_page
    assert_equal [ :shared ], PoetryReach.place("poetry-core", "app/components/poetry/core/concerns/behaviors.rb")
    assert_equal [ :shared ], PoetryReach.place("poetry-core", "app/components/poetry/core/box/component.rb")
    assert_equal [ :shared ], PoetryReach.place("poetry-core", "lib/poetry/core/troubleshooting.rb")
    assert_equal [ :shared ], PoetryReach.place("poetry-ui", "lib/poetry/ui.rb")
    assert_equal [ :shared ], PoetryReach.place("poetry-ui", "lib/poetry/ui/engine.rb")
    assert_equal [ :shared ], PoetryReach.place("poetry-ui", "app/views/poetry/ui/_toast.html.erb")
    assert_equal [ :component, "poetry-ui/inbox-link" ], PoetryReach.place("poetry-ui", "app/components/poetry/ui/inbox_link/component.rb")
    assert_equal [ :name, [ "poetry-ui", "ComposableTrigger" ] ], PoetryReach.place("poetry-ui", "app/components/poetry/ui/composable_trigger.rb")
    assert_equal [ :name, [ "poetry-charts", "Geometry" ] ], PoetryReach.place("poetry-charts", "lib/poetry/charts/geometry/line.rb")
    file = "#{CORE}/app/components/poetry/core/concerns/behaviors.rb"
    change({ file => "module Behaviors\n  def troubles = []\nend\n" }, { file => "module Behaviors\n  def troubles = [ 1 ]\nend\n" }) do |change|
      assert_equal [ file ], change[:shared]
      assert_empty change[:components]
    end
  end

  def test_the_families_the_usage_skill_is_cut_by_reach_no_page
    entry = "#{UI}/lib/poetry/ui.rb"
    was = "require_relative \"ui/version\"\n\nmodule Poetry\n  module Ui\n    SKILL_FAMILIES = { \"data\" => %w[table tree] }.freeze\n  end\nend\n"
    now = was.sub("%w[table tree]", "%w[reorderable_list table tree]")
    change({ entry => was }, { entry => now }) do |change|
      assert_equal [ entry ], change[:quiet]
      assert_empty change[:shared]
    end
  end

  def test_the_entry_file_still_reaches_every_item_when_more_than_the_families_changed_or_a_page_may_read_them
    entry = "#{UI}/lib/poetry/ui.rb"
    was = "require_relative \"ui/version\"\n\nmodule Poetry\n  module Ui\n    SKILL_FAMILIES = { \"data\" => %w[table tree] }.freeze\n  end\nend\n"
    now = was.sub("%w[table tree]", "%w[reorderable_list table tree]")
    change({ entry => was }, { entry => now.sub("\n\n", "\nrequire_relative \"ui/inboxes\"\n\n") }) do |change|
      assert_equal [ entry ], change[:shared]
    end
    menu = "#{UI}/app/components/poetry/ui/menu/component.rb"
    change({ entry => was, menu => component("Menu", "def families = Poetry::Ui::SKILL_FAMILIES.keys") }, { entry => now }) do |change|
      assert_equal [ entry ], change[:shared]
    end
  end

  def test_a_stylesheet_a_gem_serves_reaches_no_page_when_every_saved_page_is_there_and_none_loads_it
    Dir.mktmpdir do |saved|
      %w[one two].each { FileUtils.mkdir_p(File.join(saved, "items", _1)) && File.write(File.join(saved, "items", _1, "index.html"), "<html></html>") }
      FileUtils.mkdir_p(File.join(saved, "assets/poetry"))
      File.write(File.join(saved, "assets/tailwind-5039c421.css"), "")
      assert PoetryReach.unloaded?("poetry-motion.css", saved, %w[one two])
      assert PoetryReach.unloaded?("poetry/charts.css", saved, %w[one two])
      refute PoetryReach.unloaded?("poetry-motion.css", saved, %w[one two three]), "an item with no saved page: there is no telling"
      File.write(File.join(saved, "assets/poetry-motion-0a1b2c3d.css"), "")
      refute PoetryReach.unloaded?("poetry-motion.css", saved, %w[one two]), "a page loads it, under the name the host gives it"
      File.write(File.join(saved, "assets/poetry/charts.css"), "")
      refute PoetryReach.unloaded?("poetry/charts.css", saved, %w[one two]), "a page loads it, under its own name"
      assert PoetryReach.unloaded?("tailwind-extras.css", saved, %w[one two])
    end
  end

  def test_a_stylesheet_the_pilot_hosts_tailwind_entry_takes_in_reaches_every_item
    sheet = "#{MOTION}/app/assets/stylesheets/poetry-motion.css"
    was, is = { sheet => ".poetry-motion { opacity: 0 }\n" }, { sheet => ".poetry-motion { opacity: 1 }\n" }
    host = lambda do |line, copy = ":root { --poetry-motion-duration: 1s }\n"|
      { "tmp/demos/items/one/index.html" => "<html></html>\n", "app/assets/tailwind/poetry/motion.css" => copy, "app/assets/tailwind/poetry/safelist.txt" => "p-4\n",
        "app/assets/tailwind/application.css" => %(@import "tailwindcss";\n@import "./poetry/motion.css";\n@source "./poetry/safelist.txt";\n#{line}) }
    end
    change(was, is, items: ONE, host: host.("")) do |change, names|
      assert_equal [ [ sheet ], [] ], [ change[:unloaded], names ], "the entry takes the host's own copies, and no saved page loads the gem's"
    end
    gem = "../../../../poetry/gems/poetry-motion/app/assets"
    change(was, is, items: ONE, host: host.(%(@source "../../views";\n@source not "#{gem}";\n@plugin "@tailwindcss/typography";\n)).merge("app/views/.keep" => "")) do |change, names|
      assert_equal [ [ sheet ], [] ], [ change[:unloaded], names ], "a folder of the host's, a package and a rule that leaves files out take nothing of a gem's in"
    end
    { "imports the gem's stylesheet" => host.(%(@import "#{gem}/stylesheets/poetry-motion.css";\n)),
      "reads a folder outside the host's tree for class names" => host.(%(@source "#{gem}";\n)),
      "imports a file the build makes, which is not there to read" => host.(%(@import "../builds/tailwind/poetry_motion.css";\n)),
      "reads the files a pattern names" => host.(%(@source "../../../vendor/**/*.css";\n)),
      "imports a file of the host's that names the gem's stylesheet" =>
        host.("", %(@import url("../../../../vendor/poetry-motion.css");\n)).merge("vendor/poetry-motion.css" => ".poetry-motion { opacity: 0 }\n"),
      "imports what a url without quotes names outside the host's tree" => host.("@import url(#{gem}/stylesheets/motion.css);\n") }.each do |what, files|
      change(was, is, items: ONE, host: files) do |change, names|
        assert_equal [ [ sheet ], %w[one] ], [ change[:shared], names ], "the entry #{what}"
      end
    end
  end

  def test_a_controller_is_named_by_its_scripts_path
    root = "/poetry/gems"
    assert_equal "poetry--motion--tilt-card", PoetryReach.identifier("#{root}/poetry-motion/app/javascript/poetry/motion/tilt_card_controller.js")
    assert_equal "poetry--core--dialog", PoetryReach.identifier("#{root}/poetry-core/app/javascript/poetry/core/dialog_controller.js")
    assert_nil PoetryReach.identifier("#{root}/poetry-motion/app/javascript/poetry/motion/spring.js")
    assert_nil PoetryReach.identifier("#{root}/poetry-motion/app/javascript/poetry/motion/index.js")
  end

  def test_a_file_names_a_controller_by_the_name_it_attaches_it_by_or_by_its_identifier
    by_name, by_identifier = PoetryReach.attaching(%w[poetry--core--toast-trigger poetry--motion--dock])
    [ "controller :dock, if: :animate do", "controller(:dock)", %(controller :"toast-trigger"), "controller(:toast_trigger)",
      "stimulus_action(:dock, :open)", "event(\n  :dock,\n  :change\n)", "stimulus_attributes(*%i[menu dock])",
      "name = animate? ? :dock : :menu\n\nuse_stimulus { controller name }", "MOVING = :dock", "LAYERS = %i[menu dock].freeze" ].each { assert_match by_name, _1 }
    [ "controller :docker", "controller :dock_item", %(controller :"toast-trigger-item"), "controller :menu, as: \"dock\"",
      "controllers :dock", "behavior :dock", "tag.div(side: :dock)" ].each { refute_match by_name, _1 }
    [ %(data-controller="poetry--motion--dock"), "data-poetry--core--toast-trigger-target", "poetry--motion--dock#open",
      "data-poetry--motion--dock-gap-value" ].each { assert_match by_identifier, _1 }
    [ %(data-controller="poetry--motion--docks"), "repoetry--motion--dock", "poetry--motion--dock2" ].each { refute_match by_identifier, _1 }
    assert_empty PoetryReach.attaching([])
  end
end
