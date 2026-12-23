# frozen_string_literal: true

# script/ground_reach.rb: what a page names, which words of the files the
# stylesheet build reads are classes, and which pages a class those files
# gain or lose reaches. Plain Ruby, with no host to start:
#
#   ruby test/script/ground_reach_test.rb
require "minitest/autorun"
require_relative "made_host"
require_relative "../../script/ground_reach"

class GroundReachTest < Minitest::Test
  include MadeHost

  SAFELIST = GroundReach::SAFELIST
  THEME = "app/assets/tailwind/poetry/theme.css"

  # The host's own stylesheets make no variant here, whatever they make on this machine.
  def setup = GroundReach.instance_variable_set(:@host_variants, Set.new)

  def teardown = GroundReach.forget

  # What a script names on the page that runs it.
  def names(script)
    names = Set.new
    GroundReach.words(script, Set.new, names)
    names
  end

  # A page that names +classes+, whose own files hold +held+ as the build reads them.
  def page(classes, held = nil) = GroundReach::Index.new(classes.to_set, Set.new, held&.to_set)

  # What the change from +before+ to +after+ needs of a page, by reason, and what is told of each file.
  def needs(before, after)
    needs = []
    told = []
    GroundReach.source_needs((before.keys | after.keys).reject { before[_1] == after[_1] }.sort, before, after, needs, told)
    [ needs.to_h, told ]
  end

  def test_an_import_puts_no_word_of_its_specifier_on_the_page
    index = <<~JS
      import { Application } from "@hotwired/stimulus"
      import DockController from "@poetry/motion/dock_controller"
      import "@poetry/motion/layout"
      export { default as DockController } from "@poetry/motion/dock_controller"
      export * from '@poetry/motion/spring';
      const controllers = { "poetry--motion--dock": DockController }
    JS
    named = names(index)
    %w[dock motion layout spring controller hotwired stimulus].each { refute_includes named, _1 }
    assert_includes named, "DockController"
    assert_includes named, "poetry--motion--dock"
  end

  def test_two_imports_on_one_line_are_read_alike
    named = names(%(import a from "x/dock";import b from "x/tabs"\n))
    refute_includes named, "dock"
    refute_includes named, "tabs"
  end

  def test_a_script_still_names_what_its_other_strings_hold
    assert_includes names(%(this.element.querySelector('[data-slot="dock"]')\n)), "dock"
    assert_includes names(%(const from = "dock"\n)), "dock"
    assert_includes names(%(const module = await import("@poetry/motion/dock_controller")\n)), "dock"
    assert_includes names(%(element.dataset.slot = kind === "from" ? "dock" : "rail"\n)), "rail"
  end

  def test_a_word_wholly_in_brackets_is_a_class_only_as_a_property_and_its_value
    %w[[id] [alt] [8ms] [role]].each { refute GroundReach.class_word?(_1), _1 }
    %w[[mask-type:alpha] [--gap:1rem] [&>svg]:size-4 data-[state=open]:flex group-[.is-open]:block].each do |word|
      assert GroundReach.class_word?(word), word
    end
  end

  def test_a_word_under_poetry_is_an_events_name_until_a_stylesheet_makes_poetry_a_variant
    refute GroundReach.class_word?("poetry:state-change")
    refute GroundReach.class_word?("poetry:state-change", Set["dark"])
    assert GroundReach.class_word?("poetry:state-change", Set["poetry"])
    assert GroundReach.class_word?("hover:state-change")
  end

  def test_a_skill_file_that_gains_an_attribute_or_an_event_needs_nothing_of_a_page
    reasons, told = needs({ "AGENTS.md" => "Give it an id\n" }, { "AGENTS.md" => "Give it an id [id] poetry:state-change\n" })
    assert_empty reasons
    assert_equal [ "AGENTS.md: read by no page" ], told
  end

  def test_the_same_event_is_a_class_once_the_ground_makes_poetry_a_variant
    before = { "AGENTS.md" => "Give it an id\n", THEME => "@custom-variant poetry (&:where(.poetry *));\n" }
    reasons, = needs(before, before.merge("AGENTS.md" => "Give it an id [id] poetry:state-change\n"))
    assert_equal [ "AGENTS.md gains poetry:state-change" ], reasons.keys
  end

  def test_a_stylesheet_that_loads_a_plugin_may_make_any_variant
    assert_includes GroundReach.variants_of(%(@plugin "./variants.js";\n)), "poetry"
    assert_equal %w[dark data-open], GroundReach.variants_of("@custom-variant dark (&:where(.dark *));\n@custom-variant data-open (&[data-open]);\n")
  end

  def test_a_class_the_safelist_gains_reaches_the_pages_that_name_it_and_do_not_hold_it
    reasons, told = needs({ SAFELIST => "gap-2\n" }, { SAFELIST => "gap-2\ngap-12\n" })
    assert_equal [ "safelist.txt gains gap-12" ], reasons.keys
    assert_equal [ "safelist.txt: 1 class gained or lost" ], told
    reached = reasons.values.first
    assert reached.(page(%w[gap-12 flex])), "a page that names it, of whose files nothing is known"
    assert reached.(page(%w[gap-12 flex], %w[flex])), "a page that names it through a script, and holds it in no file of its own"
    assert reached.(page(%w[gap-12], %w[md:gap-12 gap-12,])), "a page whose files hold it under a variant, or beside a mark"
    refute reached.(page(%w[gap-12 flex], %w[gap-12 flex])), "a page whose own files hold it: the build made its rule from those"
    refute reached.(page(%w[gap-2 flex], %w[gap-2])), "a page that does not name it"
  end

  def test_a_class_every_page_names_through_the_scripts_all_run_still_reaches_every_page
    reasons, = needs({ SAFELIST => "" }, { SAFELIST => "data-autoscrolling:scrollbar-none\n" })
    pages = [ page(%w[data-autoscrolling:scrollbar-none], %w[flex]), page(%w[data-autoscrolling:scrollbar-none grid], []),
              page(%w[data-autoscrolling:scrollbar-none]) ]
    assert(pages.all? { reasons.values.first.(_1) })
  end

  def test_a_class_a_skill_file_loses_reaches_alike
    reasons, = needs({ "AGENTS.md" => "Use text-xs/5 for captions\n" }, { "AGENTS.md" => "Use small text for captions\n" })
    assert_equal [ "AGENTS.md loses text-xs/5" ], reasons.keys
    assert reasons.values.first.(page(%w[text-xs/5]))
    refute reasons.values.first.(page(%w[text-xs/5], %w[text-xs/5]))
  end

  def test_a_class_another_of_the_files_still_holds_is_neither_gained_nor_lost
    before = { "AGENTS.md" => "Use gap-12 here\n", SAFELIST => "gap-12\n" }
    reasons, told = needs(before, before.merge("AGENTS.md" => "Use a gap here\n"))
    assert_empty reasons
    assert_equal [ "AGENTS.md: read by no page" ], told
  end

  def test_many_files_are_told_as_one_line_past_the_safelist
    skills = (1..10).to_h { [ ".claude/skills/poetry/references/community_item_#{_1}.md", "An item\n" ] }
    after = skills.merge(skills.keys[0] => "An item with gap-12\n", skills.keys[1] => "An item with gap-14 and gap-16\n")
                  .merge(skills.keys[2..].to_h { [ _1, "An item, said again\n" ] })
    reasons, told = needs(skills.merge(SAFELIST => ""), after.merge(SAFELIST => "size-9\n"))
    assert_equal 4, reasons.size
    assert_equal [ "safelist.txt: 1 class gained or lost", "2 other files: 3 classes gained or lost", "8 files: read by no page" ], told
  end

  def test_a_class_the_ground_gains_reaches_the_pages_whose_files_do_not_hold_it_as_the_build_reads_them
    reasons, = needs({ SAFELIST => "" }, { SAFELIST => "gap-12\n" })
    items = {
      "in-a-template" => { "demo.html.erb" => "<p>Plain.</p>\n",
                           "files/app/components/community/spaced/component.html.erb" => %(<div class="flex gap-12"></div>\n) },
      "in-its-demo" => "<div class='gap-12'></div>\n",
      "above" => { "demo.html.erb" => "<p>Plain.</p>\n", "item.yml" => { "registryDependencies" => %w[in-a-template] } },
      "in-its-stylesheet" => { "demo.html.erb" => "<p>Plain.</p>\n",
                               "files/app/assets/tailwind/poetry/community/in-its-stylesheet.css" => ".in-its-stylesheet { @apply gap-12; }\n" },
      "under-a-variant" => %(<div class="md:gap-12 [&>*]:gap-12"></div>\n),
      "made-as-it-runs" => %(<div class="gap-<%= 12 %>"></div>\n),
      "in-a-ruby-comment" => { "demo.html.erb" => "<p>Plain.</p>\n",
                               "files/app/components/community/noted/component.rb" => "# Its rows stand gap-12 apart.\nclass Noted; end\n" }
    }
    Dir.mktmpdir do |dir|
      host(dir, items: items)
      standing(dir) do
        # Each page names the class, through a script it runs: whether it is reached is its files' to say.
        reached = items.keys.select { reasons.values.first.(GroundReach::Index.new(Set["gap-12"], Set.new, GroundReach.built_from(_1))) }
        assert_equal %w[in-its-stylesheet made-as-it-runs under-a-variant], reached.sort,
                     "a stylesheet is not read for words, and a word under a variant or made as the page is drawn is not the word. " \
                     "A word in a Ruby comment counts as held, though the build leaves the comment out: public/r holds it (built_from)"
      end
    end
  end

  def test_an_items_page_holds_the_words_of_its_own_files_and_of_the_items_it_builds_on
    own = ->(name) { Catalog.files(name).reject { _1.end_with?(".css") }.map { File.join(Catalog::ROOT, _1) }.find { File.file?(_1) } }
    name = Catalog.names.find { Catalog.needs(_1).any? { |below| own.(below) } && own.(_1) }
    skip "no item of the catalog builds on another" unless name

    word = ->(file) { File.read(file).split(GroundReach::WORD).reject(&:empty?).max_by(&:size) }
    held = GroundReach.built_from(name)
    assert held.include?(word.(own.(name)))
    assert held.include?(word.(own.(Catalog.needs(name).find { own.(_1) })))
    refute held.include?("a-word-no-file-of-#{name}-holds")
  end
end
