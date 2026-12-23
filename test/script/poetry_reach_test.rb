# frozen_string_literal: true

# script/poetry_reach.rb: what a change in Poetry's checkout reaches, read
# file by file: which files no host has, which lists are read entry by
# entry, and what still stands under every page. Plain Ruby, with no host
# to start; the checkouts it reads are made here, with git:
#
#   ruby test/script/poetry_reach_test.rb
require "minitest/autorun"
require "tmpdir"
require_relative "../../script/poetry_reach"

class PoetryReachTest < Minitest::Test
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
  # is gone) in a checkout of Poetry made for the test, +fresh+ being the
  # files not committed yet, and yields what the reader makes of it.
  def change(was, is, fresh: {})
    Dir.mktmpdir do |dir|
      write = proc { |path, text| FileUtils.mkdir_p(File.dirname(File.join(dir, path))) && File.write(File.join(dir, path), text) }
      git = ->(*command) { system("git", "-C", dir, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command, out: File::NULL, exception: true) }
      was.each(&write)
      git.("init", "--quiet")
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "As it was")
      base = Open3.capture2("git", "-C", dir, "rev-parse", "HEAD").first.strip
      is.merge(fresh).each { |path, text| text ? write.(path, text) : File.delete(File.join(dir, path)) }
      at(dir) { yield PoetryReach.classify(is.keys + fresh.keys, base, new: fresh.keys) }
    end
  end

  # Runs the block with +dir+ as Poetry's checkout, and nothing kept of another.
  def at(dir)
    kept = Catalog::POETRY_ROOT
    stand = lambda do |root|
      Catalog.send(:remove_const, :POETRY_ROOT)
      Catalog.const_set(:POETRY_ROOT, root)
      PoetryReach.instance_variables.each { PoetryReach.remove_instance_variable(_1) }
    end
    stand.(dir)
    # The helpers and classes of the host's components are the host's to say: none here.
    PoetryReach.instance_variable_set(:@calls, Hash.new { |hash, key| hash[key] = [] })
    yield
  ensure
    stand.(kept)
  end

  # Whether an item whose files hold +text+ is reached for what it names itself.
  def reaches?(change, text) = change[:direct].any? { text.match?(_1) }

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

  def test_a_gems_rake_task_owes_the_check_and_reaches_no_page
    was = { "#{UI}/lib/tasks/poetry/design.rake" => "task(:design) { puts 1 }\n" }
    change(was, { "#{UI}/lib/tasks/poetry/design.rake" => "task(:design) { puts 2 }\n" }) do |change|
      assert_equal [ "#{UI}/lib/tasks/poetry/design.rake" ], change[:checked]
      assert_empty change[:shared]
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
    assert_equal %w[poetry--core--reorderable-list], PoetryReach.registered(index.("dialog", "toast"), index.("dialog", "reorderable_list", "toast")).uniq
    assert_equal %w[poetry--core--toast], PoetryReach.registered(index.("dialog", "toast"), index.("dialog"))
    assert_equal [], PoetryReach.registered(index.("dialog"), "\n#{index.("dialog")}\n")
    motion = %(import DockController from "@poetry/motion/dock_controller"\n)
    assert_equal %w[poetry--motion--dock], PoetryReach.registered("", motion)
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

  def test_a_helper_called_from_what_is_neither_component_nor_library_still_reaches_every_item
    builder = "#{UI}/app/helpers/poetry/ui/form_builder.rb"
    was = { HELPERS => HELPERS_WERE, builder => "class FormBuilder\n  def label(name) = @template.poetry_label(name)\nend\n" }
    change(was, { HELPERS => HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)") }) do |change|
      assert_equal [ "#{builder} (calls a helper that changed)" ], change[:shared]
    end
  end

  def test_a_helper_called_by_a_method_that_is_none_or_by_a_made_name_still_reaches_every_item
    caller = HELPERS_WERE.sub("def label_for(name) = name.to_s.humanize", "def label_for(name) = poetry_label(name.to_s.humanize)")
    change({ HELPERS => caller }, { HELPERS => caller.sub("tag.label(text)", "tag.label(text.to_s)") }) do |change|
      assert_equal [ "label_for (calls a helper that changed, and is none itself)" ], change[:shared]
    end
    sender = "#{UI}/app/views/poetry/ui/_any.html.erb"
    was = { HELPERS => HELPERS_WERE, sender => %(<%= public_send("poetry_\#{kind}") %>\n) }
    change(was, { HELPERS => HELPERS_WERE.sub("tag.label(text)", "tag.label(text.to_s)") }) do |change|
      assert_equal [ "#{sender} (calls a helper that changed)" ], change[:shared]
    end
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

  def test_a_controller_is_named_by_its_scripts_path
    root = "/poetry/gems"
    assert_equal "poetry--motion--tilt-card", PoetryReach.identifier("#{root}/poetry-motion/app/javascript/poetry/motion/tilt_card_controller.js")
    assert_equal "poetry--core--dialog", PoetryReach.identifier("#{root}/poetry-core/app/javascript/poetry/core/dialog_controller.js")
    assert_nil PoetryReach.identifier("#{root}/poetry-motion/app/javascript/poetry/motion/spring.js")
    assert_nil PoetryReach.identifier("#{root}/poetry-motion/app/javascript/poetry/motion/index.js")
  end

  def test_a_file_names_a_controller_by_the_name_it_attaches_it_by_or_by_its_identifier
    by_name, by_identifier = PoetryReach.attaching(%w[poetry--core--toast-trigger poetry--motion--dock])
    [ "controller :dock, if: :animate do", "controller(:dock)", %(controller :"toast-trigger"), "controller(:toast_trigger)" ].each { assert_match by_name, _1 }
    [ "controller :docker", "controller :dock_item", "controllers :dock", %(controller :"toast-trigger-item") ].each { refute_match by_name, _1 }
    [ %(data-controller="poetry--motion--dock"), "data-poetry--core--toast-trigger-target", "poetry--motion--dock#open",
      "data-poetry--motion--dock-gap-value" ].each { assert_match by_identifier, _1 }
    [ %(data-controller="poetry--motion--docks"), "repoetry--motion--dock", "poetry--motion--dock2" ].each { refute_match by_identifier, _1 }
    assert_empty PoetryReach.attaching([])
  end
end
