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
    GroundReach.source_needs((before.keys | after.keys).reject { before[_1] == after[_1] }.sort, before, after, [], needs, told)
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
  def test_a_selector_is_read_with_what_a_backslash_escapes_or_a_quote_holds_as_characters_of_a_name
    needs_nothing = ->(choices) { choices.any? { |statics, attributes| statics.empty? && attributes.empty? } }
    assert needs_nothing.(GroundReach.choices("body:not(.a\\).gap-12:is(.b\\())")), "the whole of :not() needs nothing, its escaped parentheses in it"
    refute needs_nothing.(GroundReach.choices("body:not(.a\\)).gap-12")), "and what follows it is needed"
    assert_equal [ ".a\\,b", ".c\\(d" ], GroundReach.parts(".a\\,b, .c\\(d")
    assert_equal [ Set[], Set[[ :class, "rows" ]] ], GroundReach.choices(':is([data-open=")"], .rows)').map(&:first)
  end

  def test_a_nested_selectors_ampersand_stands_for_the_selectors_above_it
    statics = ->(levels) { GroundReach.nested(levels).map { |names, _| names.map(&:last).sort } }
    assert_equal [ [ "dark" ] ], statics.([ ".dark", "&:hover" ])
    assert_equal [ [ "dark" ] ], statics.([ ".dark", "p" ]), "one that holds none stands below them"
    assert_equal [ [ "a&b", "dark" ] ], statics.([ ".dark", ".a\\&b" ]), "an escaped one is a character of a name"
    assert_equal [ [ "dark" ], [ "dim" ], [ "dark", "rows" ], [ "dim", "rows" ] ], statics.([ ".dark, .dim", "& > p, .rows &" ])
    assert_equal [ [] ], statics.([ ".dark", "body:not(&)" ]), "inside :not() it needs nothing of the page"
    assert_equal [ [ "dark" ] ], statics.([ ".dark", "&:hover", "&::after" ])
  end

  # What a change to one stylesheet of the ground needs of a page, by reason, and why it reaches every item.
  def sheet(before, after)
    every = []
    needs = []
    path = "#{GroundReach::STYLES}loader.css"
    GroundReach.sheet_needs([ path ], { path => before }, { path => after }, every, needs, [])
    [ needs.to_h, every ]
  end

  def test_a_rule_nested_under_a_class_that_a_page_meets_without_the_class_reaches_every_item
    needs, every = sheet("", ".dark { body:not(&) { color: red } }")
    assert_empty needs
    assert_equal [ "loader.css body:not(&): a rule on what every page has" ], every
    needs, every = sheet("", ".dark { &:hover { color: red } }")
    assert_empty every
    assert needs.values.first.(GroundReach::Index.new(Set["dark"], Set[], nil))
  end

  def test_keyframes_reach_the_rule_that_names_them_by_an_escape
    loader = ".loader { animation-name: s\\70in }\n"
    needs, = sheet("@keyframes spin { to { rotate: 1turn } }\n#{loader}", "@keyframes spin { to { rotate: 2turn } }\n#{loader}")
    assert(needs.values.any? { _1.(GroundReach::Index.new(Set["loader"], Set[], nil)) }, "s\\70in spells spin")
    loader = ".loader { animation-name: \"sp\\\nin\" }\n"
    needs, = sheet("@keyframes spin { to { rotate: 1turn } }\n#{loader}", "@keyframes spin { to { rotate: 2turn } }\n#{loader}")
    assert(needs.values.any? { _1.(GroundReach::Index.new(Set["loader"], Set[], nil)) }, "a quoted name broken by a backslash and a line end is the name whole")
  end

  def test_a_comment_is_left_out_as_css_reads_one
    rules = ->(css) { GroundReach.entries(css).first.select { _1.kind == "rule" }.map { _1.selectors.join(" ") } }
    assert_equal %w[.a .b], rules.(".a { color: red } /* .loader { color: red } */ .b { color: blue }")
    assert_equal %w[.a .loader .b], rules.(%(.a { content: "/*" }\n.loader { animation-name: spin }\n.b { content: "*/" })),
                 "a /* in a quoted string opens no comment"
    assert_equal %w[.a .loader .b], rules.(".a { content: '/*' }\n.loader { animation-name: spin }\n.b { content: '*/' }")
    assert_equal %w[.a .loader .b], rules.(%(.a { content: "\\"/*" }\n.loader { color: red }\n.b { content: "*/" })), "an escaped quote does not end the string"
    assert_equal %w[.mark .swatch], rules.(".mark { --open: \\/*; }\n.swatch { color: red }"), "nor does a slash that a backslash escapes"
    assert_equal %w[.a .b], rules.(".a { color: red } /* \" ( */ .b { color: blue } /* ' */"), "a quote or a parenthesis in a comment opens nothing"
    assert_equal %w[.a .b], rules.(".a { width: calc(1px + 2px) } /* ) */ .b { color: blue }"), "a comment after parentheses that closed"
    { "in a url() with no quotes, where the build takes a comment out and a browser reads an address" =>
        ".card { background: url(/*) }\n.swatch { --y: url(*/x.png); color: red }",
      "in a url() spelled with an escape" => ".card { background: u\\72l(/*) }\n.swatch { --y: url(*/x.png); color: red }",
      "in any other parentheses" => ".a { width: calc(1px /* one */ + 2px) }",
      "with nothing to close it, where the build drops the slash and a browser reads a comment to the end" => ".mark { color: black }\n/*.swatch { color: red }",
      "after a quote that nothing closes on its line" => %(.a { content: "one\ntwo" } /* note */ .b { color: blue }),
      "with a backslash before its end, where the build reads on to the next" => ".card { color: black; /* a \\*/ }\n.swatch { /* b */ color: red }",
      "with a backslash anywhere in it" => ".card { color: black } /* md\\:gap-2 */ .swatch { color: red }" }.each do |where, css|
      assert_nil GroundReach.entries(css), "a /* #{where} is not read"
    end
    { "a form feed, which ends a quoted string for a browser and not for the build" => ".card { content: \"\f/*\"; }\n.swatch { --x: */; color: red }",
      "a carriage return with no line feed after it" => ".card { content: \"\r/*\"; }\n.swatch { --x: */; color: red }",
      "a character no stylesheet holds" => ".card { color: red }\u0000",
      "a brace inside parentheses, a block's to the build and the parentheses' to a browser" => ".card { background: f(} .swatch {); color: blue }",
      "a quote nothing closes inside parentheses" => ".card { background: url(x\"y) }\n.swatch { color: red }",
      "a quote in a url() with no quotes, where a browser reads an address up to the first parenthesis that closes" =>
        ".card { background: url(x\"y) } .swatch { color: red } .q { --k: \") }",
      "one in a url() spelled with an escape" => ".card { background: \\75 r\\l(x\"y) } .swatch { color: red } .q { --k: \") }",
      "one in a url() with a comment before its parenthesis, which the build takes out" =>
        ".card { background: url/* */(x\"y) } .swatch { color: red } .q { --k: \") }",
      "one in a url() with white space before its parenthesis" => ".card { background: url\n (x'y) } .swatch { color: red } .q { --k: ') }",
      "a parenthesis in a url() with no quotes" => ".card { background: url(a(b) ; color: red ) }",
      "a parenthesis in one with nothing after it to close" => ".card { background: url(a(b) }\n.swatch { color: red }",
      "a bracket in one" => ".card { background: url(a[b) }",
      "a brace in one" => ".card { background: url(a}b) }\n.swatch { color: red }",
      "a brace inside brackets" => ".card[x { ] .swatch { color: red }",
      "a parenthesis that closes what was not opened" => ".card { width: 1px) }",
      "a bracket that closes a parenthesis" => ".card { --x: (] ) }",
      "a custom property with a brace in its value, which a browser reads as the value up to the next semicolon, rules and all" =>
        ".card { --k: { color: red; }\n.swatch { color: red }\n}",
      "one under an at-rule" => "@media (width >= 40rem) { .card { color: red; --k: x { } .swatch { color: red } } }",
      "one with its name spelled in escapes" => ".card { \\-\\2d k: { color: red; }\n.swatch { color: red }\n}" }.each do |what, css|
      assert_nil GroundReach.entries(css), "a stylesheet with #{what} is not read"
    end
    { "a url() with no quotes that holds none of those" => ".a { background: url( data:image/png;base64,iVBOR/x+y= ) }\n.b { color: red }",
      "a url() in quotes with parentheses and braces in its string" => ".a { background: URL( \"a)b({\" ) }\n.b { color: red }",
      "a quote that is not the first thing in other parentheses" => ".a { --f: var(--x, \"a)\") }\n.b { color: red }",
      "a selector in brackets inside parentheses" => ".a:is([data-x=\"y)\"], [data-z]) { color: red }\n.b { color: red }",
      "brackets and parentheses a backslash escapes" => ".a\\[x\\)\\] { color: red }\n.b { color: red }" }.each do |what, css|
      assert_equal 2, GroundReach.entries(css)&.first&.size, "a stylesheet with #{what} is read"
    end
    assert_equal %w[.a .b], rules.(".a { color: red }\r\n/* note */\r\n.b { width: calc(1px + (2px * 2)) }\r\n"), "lines ended as another system ends them are read"
    assert_equal [ "@media (width >= 40rem) > .a" ], GroundReach.entries("@media (width >= 40rem) { .a { color: red } }").first.map { [ *_1.context, *_1.selectors ].join(" > ") }
    swatch = ->(colour) { %(.a { content: "/*" }\n.swatch { color: #{colour} }\n.b { content: "*/" }\n) }
    needs, = sheet(swatch.("red"), swatch.("blue"))
    assert(needs.values.any? { _1.(GroundReach::Index.new(Set["swatch"], Set[], nil)) }, "a rule between two such strings that changes reaches the pages that meet it")
    unclosed = ->(colour) { ".mark { color: black }\n/*.swatch { color: #{colour} }\n" }
    needs, every = sheet(unclosed.("red"), unclosed.("blue"))
    assert_empty needs
    assert_equal [ "loader.css: written so that the build and a browser may read its rules apart" ], every
    needs, every = sheet(".card { background: url(/*) }\n.swatch { --y: url(*/x.png); color: red }", ".swatch { color: red }")
    assert_empty needs
    assert_equal [ "loader.css: written so that the build and a browser may read its rules apart" ], every, "as it was is enough"
  end

  def test_a_utility_that_changes_reaches_what_applies_it
    path = "#{GroundReach::STYLES}loader.css"
    other = "#{GroundReach::STYLES}community/card.css"
    reached = lambda do |before, after, classes, beside = {}|
      every = []
      needs = []
      GroundReach.sheet_needs([ path ], beside.merge(path => before), beside.merge(path => after), every, needs, [])
      assert_empty every
      needs.any? { |_, test| test.(GroundReach::Index.new(classes.to_set, Set[], nil)) }
    end
    tint = ->(colour, rest = "") { "@utility tint { color: #{colour}; }\n#{rest}" }
    { ".m1 { @apply tint; }" => "a rule that applies it",
      ".m1 { @apply flex hover:tint; }" => "one that applies it under a variant",
      ".m1 { @apply !tint; }" => "one that applies it marked important",
      ".m1 { @apply tint/50; }" => "one that applies it with a modifier",
      ".m1 { @media (hover: hover) { @apply tint; } }" => "one that applies it under an at-rule",
      "@utility panel { @apply tint; }\n.m1 { @apply panel; }" => "a rule that applies a utility that applies it" }.each do |rest, what|
      assert reached.(tint.("red", rest), tint.("blue", rest), %w[m1]), "#{what} is reached"
      refute reached.(tint.("red", rest), tint.("red", rest), %w[m1]), "and not when nothing changes"
    end
    assert reached.(tint.("red", "@utility panel { @apply tint; }"), tint.("blue", "@utility panel { @apply tint; }"), %w[panel]),
           "a page that names a utility that applies it is reached"
    assert reached.(tint.("red"), tint.("blue"), %w[m1], other => ".m1 { @apply tint; }"), "a rule of another stylesheet that applies it is reached"
    wide = ->(colour) { "@utility tint-* { color: #{colour}; opacity: --value(integer); }\n.m1 { @apply hover:tint-5; }\n.m2 { @apply -tint-5; }" }
    assert reached.(wide.("red"), wide.("blue"), %w[m1]), "a utility that takes a value is followed by what stands before the value"
    assert reached.(wide.("red"), wide.("blue"), %w[m2]), "and under a minus"
    { ".m1 { color: tint; }" => "a rule that names it outside an @apply", ".m1 { @apply tinted; }" => "a rule that applies a longer word",
      ".m1 { @apply flex; }\n.m2 { @apply tint; }" => "a rule beside one that applies it" }.each do |rest, what|
      refute reached.(tint.("red", rest), tint.("blue", rest), %w[m1]), "#{what} is not reached"
    end
    both = ->(colour) { "#{tint.(colour)}@keyframes tint { to { color: #{colour}; } }\n.m1 { @apply tint; }\n.m2 { animation: tint 1s; }" }
    assert reached.(both.("red"), both.("blue"), %w[m1]), "keyframes of the same name do not hide what applies the utility"
    assert reached.(both.("red"), both.("blue"), %w[m2]), "nor the utility what uses the keyframes"
  end

  def test_an_escape_is_read_as_css_reads_one
    { "s\\70in" => "spin", "s\\70 in" => "spin", "s\\70\tin" => "spin", "s\\70\nin" => "spin", "s\\70\r\nin" => "spin", "s\\000070in" => "spin",
      "s\\70  in" => "sp in", "\"sp\\\nin\"" => "\"spin\"", "\"sp\\\r\nin\"" => "\"spin\"", "\"sp\\\fin\"" => "\"spin\"", "md\\:gap-2" => "md:gap-2",
      "a\\\\b" => "a\\b", "\\0 x" => "\uFFFDx", "\\110000 x" => "\uFFFDx", "\\d800 x" => "\uFFFDx", "caf\\e9" => "caf\u00e9", "plain" => "plain",
      "ends\\" => "ends\\" }.each do |written, read|
      assert_equal read, GroundReach.unescape(written), "#{written.inspect} as CSS reads it"
    end
  end

    LAYOUT = "app/views/layouts/application.html.erb"
    # A host with files of its own, a copy of Poetry's, and what no page is drawn or served with.
    OWN = { LAYOUT => "<html><%= yield %></html>\n", "app/models/note.rb" => "class Note; end\n", "config/routes.rb" => "# none\n" }.freeze
    BESIDE = { THEME => "[data-slot=\"card\"] { gap: 1rem }\n", "AGENTS.md" => "Read me.\n", "README.md" => "The host.\n", "LICENSE.txt" => "Free.\n",
               "script/prove" => "# proves\n", "test/a_test.rb" => "# tests\n", ".github/workflows/check.yml" => "on: push\n", "log/.keep" => "",
               "config/poetry_components.yml" => "--- {}\n", "public/r/plain.json" => "{}\n", ".gitignore" => "/tmp\n/log/*.log\n",
               "log/development.log" => "a line\n" }.freeze

    # A host of two items in a repository of its own, whose record is kept there: yields its folder.
    def hosted
      Dir.mktmpdir do |dir|
        host(dir, files: OWN.merge(BESIDE), items: { "plain" => "<p>Plain</p>\n", "tilted" => { "demo.html.erb" => "<p>Tilted</p>\n",
                                                                                         "files/app/components/community/tilted/component.rb" => "# tilted\n" } })
        system("git", "-C", dir, "init", "--quiet", exception: true)
        store = GroundReach::STORE
        standing(dir) do
          store_at(File.join(dir, "tmp/proof/ground"))
          yield dir
        ensure
          store_at(store)
        end
      end
    end

    def store_at(folder)
      GroundReach.send(:remove_const, :STORE)
      GroundReach.const_set(:STORE, folder)
    end

    # The items reached when both were proven on the ground +seal+ names, read afresh; what is said; and why.
    def held(seal)
      GroundReach.forget
      Catalog.forget
      GroundReach.reached(%w[plain tilted].to_h { [ _1, { "ground" => seal } ] })
    end

    def test_the_host_s_own_files_are_those_that_are_no_item_s_and_no_copy
      hosted { assert_equal [ ".gitignore", "Gemfile", *OWN.keys ].sort, Catalog.own }
    end

    def test_items_stand_while_the_host_s_own_files_are_as_they_were
      hosted do |dir|
        seal = GroundReach.keep
        write(dir, "script/prove" => "# proves more\n", "test/a_test.rb" => "# tests more\n", "README.md" => "The pilot host.\n",
                   "log/development.log" => "two lines\n", "registry/items/plain/demo.html.erb" => "<p>Plainer</p>\n")
        assert_equal [ [], [], {} ], held(seal)
      end
    end

    def test_a_change_to_one_of_the_host_s_own_files_reaches_every_item
      { "one that changed" => [ LAYOUT, ->(file) { File.write(file, "<html lang=\"en\"><%= yield %></html>\n") } ],
        "one that went" => [ "app/models/note.rb", ->(file) { File.delete(file) } ],
        "one that came, and is not committed" => [ "config/initializers/new.rb", ->(file) { FileUtils.mkdir_p(File.dirname(file)) && File.write(file, "# new\n") } ],
        "one of a kind the host did not have" => [ "engines/draws.rs", ->(file) { FileUtils.mkdir_p(File.dirname(file)) && File.write(file, "fn main() {}\n") } ]
      }.each do |what, (file, change)|
        hosted do |dir|
          seal = GroundReach.keep
          change.(File.join(dir, file))
          names, said, why = held(seal)
          assert_equal %w[plain tilted], names, what
          assert_equal "#{file}: the pilot host's own", why["plain"], what
          assert_includes said.join, "and #{file} changed; all of them are reached", what
        end
      end
    end

    def test_a_record_that_does_not_hold_the_host_s_own_files_says_so_until_they_are_adopted
      hosted do |dir|
        before = GroundReach.keep(GroundReach.now)
        names, said, why = held(before)
        assert_equal %w[plain tilted], names
        assert_equal "proven before the record kept the pilot host's own files", why["tilted"]
        assert_includes said.join, "script/prove --adopt-ground"

        seal = GroundReach.completed(before)
        refute_equal before, seal
        assert_equal [ [], [], {} ], held(seal)
        assert_equal seal, GroundReach.completed(seal), "one that holds them stays as it is"
        assert_equal "gone", GroundReach.completed("gone"), "one that is not kept is not made up"

        write(dir, LAYOUT => "<html lang=\"en\"><%= yield %></html>\n")
        assert_equal %w[plain tilted], held(seal).first
      end
    end

    def test_a_host_git_does_not_know_is_not_taken_to_have_no_files_of_its_own
      Dir.mktmpdir do |dir|
        host(dir, files: OWN)
        standing(dir) { assert_raises(RuntimeError) { Catalog.own } }
      end
    end
end
