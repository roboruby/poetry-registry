# frozen_string_literal: true

# script/ground_reach.rb: what the skill files and the safelist gain or
# lose is the stylesheet build's to say, where it can be asked, and a word
# it makes no new rule for reaches no page. The build here is one made
# for the test, a script that writes a stylesheet from the words of the
# files it reads, so no host is started and nothing is installed; the
# tests at the end ask the build itself, where its program is installed.
#
#   ruby test/script/ground_words_test.rb
require "minitest/autorun"
require "json"
require "rbconfig"
require "timeout"
require_relative "made_host"
require_relative "../../script/ground_reach"

class GroundWordsTest < Minitest::Test
  include MadeHost

  ENTRY = GroundReach::ENTRY
  SAFELIST = GroundReach::SAFELIST
  SHEET = "app/assets/tailwind/poetry/theme.css"
  SKILL = ".claude/skills/poetry/references/rows.md"
  # A host whose entry reads the safelist, as the pilot host's does.
  HOST = { ENTRY => %(@import "./poetry/theme.css";\n@source "./poetry/safelist.txt";\n), SHEET => ".poetry { color: red }\n",
           SAFELIST => "gap-2\n", "AGENTS.md" => "Give it an id\n", SKILL => "Rows stand apart\n" }.freeze

  # A build made for a test. It reads the words of the files its settings
  # (build.json, beside it) name under "reads", by glob, where SHEETS is
  # the folder of the stylesheet it is given and the rest stand under the
  # folder it runs in; and the safelist beside that stylesheet, as the
  # entry's own line has the build read it. A markdown file it reads with
  # each brace and full stop as a space and without a word's last colon
  # or comma; any other, word by word. It writes the stylesheet it is
  # given and, after it, a rule for each word of "classes", a custom
  # property with no rule for each word of "kept", a rule for a
  # property in brackets, and for a word of "brings" what that names
  # (keyframes, an @property, a rule of the theme). It fails on a word of "fails", ends with
  # "status", ends what it wrote with bytes that are no text when
  # "garbled", fails when "picky" and given classes on lines of their
  # own (classes.txt, in the folder it runs in), waits "waits" seconds
  # once it has started, with a file of its own in the temporary folder
  # it is given, and leaves beside it a count of its runs and the
  # numbers of its processes. Like the build itself it takes in what a
  # stylesheet names from where the stylesheet stands: config/more.css,
  # three folders above the one it is given, which no copy of the
  # stylesheets holds. It fails where it is told of NODE_PATH.
  BUILD = <<~'RUBY'
    require "json"
    settings = JSON.parse(File.read(File.join(__dir__, "build.json")))
    input = ARGV[ARGV.index("-i") + 1]
    exit 1 if ENV.key?("NODE_PATH")
    File.write(File.join(__dir__, "pids"), "#{Process.pid}\n", mode: "a")
    File.write(File.join(__dir__, "runs"), ".", mode: "a")
    if settings["waits"]
      File.write(File.join(ENV.fetch("TMPDIR"), "kept-while-it-runs-#{Process.pid}"), "")
      sleep settings["waits"]
    end
    read = settings["reads"].flat_map { Dir.glob(_1.sub("SHEETS", File.dirname(input)), File::FNM_DOTMATCH) }
    read << File.join(File.dirname(input), "poetry/safelist.txt")
    words = read.select { File.file?(_1) }.flat_map do |file|
      text = File.read(file)
      file.end_with?(".md") ? text.gsub(/[{}.]/, " ").split(/[\s"'`]+/).map { _1.sub(/[:,]+\z/, "") } : text.split
    end.uniq.sort
    exit 1 if words.intersect?(settings["fails"]) || (settings["picky"] && File.size?("classes.txt"))
    escaped = ->(word) { word.gsub(/[^\w-]/) { "\\#{_1}" } }
    made = words.filter_map do |word|
      if (property = word.match(/\A\[(--[\w-]+):([\w-]+)\]\z/)) then ".#{escaped.(word)} { #{property[1]}: #{property[2]} }"
      elsif settings["classes"].include?(word) then ".#{escaped.(word)} { }"
      elsif settings["kept"].include?(word) then "--kept-#{word}: 1;"
      end
    end
    made.concat(words.filter_map { settings["brings"][_1] })
    more = File.join(File.dirname(input), "../../../config/more.css")
    made << File.read(more) if File.file?(more)
    File.write(ARGV[ARGV.index("-o") + 1], [ File.read(input), *made ].join("\n"))
    File.binwrite(ARGV[ARGV.index("-o") + 1], "\xFF\xFE".b, mode: "ab") if settings["garbled"]
    exit settings["status"]
  RUBY

  # Writes the build made for tests under +dir+ with its settings, and answers its path.
  def build(dir, classes: [], kept: [], fails: [], reads: [ "**/*" ], status: 0, garbled: false, picky: false, waits: nil, brings: {})
    FileUtils.mkdir_p(dir)
    program = File.join(dir, "build")
    File.write(program, "#!#{RbConfig.ruby}\n#{BUILD}")
    File.chmod(0o755, program)
    File.write(File.join(dir, "build.json"),
               JSON.generate("classes" => classes, "kept" => kept, "fails" => fails, "reads" => reads, "status" => status, "garbled" => garbled,
                             "picky" => picky, "waits" => waits, "brings" => brings))
    program
  end

  # How many times the build under +dir+ ran.
  def runs(dir) = File.file?(File.join(dir, "runs")) ? File.size(File.join(dir, "runs")) : 0

  # Runs the block with GroundReach's +name+ answered by +answer+.
  def with(name, answer)
    was = GroundReach.method(name)
    GroundReach.define_singleton_method(name) { |*given| answer.respond_to?(:call) ? answer.(*given) : answer }
    yield
  ensure
    GroundReach.define_singleton_method(name, was)
  end

  # Runs the block on a host made of HOST and +files+, with a build of
  # +settings+ as the program that builds its stylesheet, and with no
  # stylesheet built or saved at hand, so that a bare word of a sentence
  # is no class-shaped word whatever this checkout holds. The host is a
  # repository, as the pilot host is: git is asked what its ignore rules
  # hide. Yields the folder the build stands in and the host's.
  def asking(files = {}, repository: true, **settings)
    Dir.mktmpdir do |dir|
      root = File.join(dir, "host")
      host(root, files: HOST.merge(files))
      repository(root) if repository
      program = build(dir, **settings)
      standing(root) { with(:builder, program) { with(:built, Set.new) { yield dir, root } } }
    end
  end

  # Makes the folder a repository.
  def repository(root) = system("git", "init", "-q", root, out: File::NULL, err: File::NULL) || raise("git could not make a repository")

  # A page that names +names+ and no class.
  def naming(*names) = GroundReach::Index.new(Set.new, names.to_set, nil)

  # The files of a ground the build reads for words.
  def words(ground) = ground.select { |path, _| path == SAFELIST || path.end_with?(".md") }

  # What the host's files as they are and +was+, the same but for those
  # given, make the build gain and lose.
  def made(was) = GroundReach.made(words(GroundReach.now.merge(was)), words(GroundReach.now))

  # What the build's answers are kept as under +root+.
  def kept(root) = JSON.parse(File.read(File.join(root, GroundReach::MADE))).fetch("answers")

  # What the change from +before+ to +after+ needs of a page, by reason, what is told of it, and why it reaches every item.
  def needs(before, after)
    every = []
    needs = []
    told = []
    GroundReach.source_needs((before.keys | after.keys).reject { before[_1] == after[_1] }.sort, before, after, every, needs, told)
    [ needs.to_h, told, every ]
  end

  # A page that names +classes+, whose own files hold +held+ as the build reads them.
  def page(classes, held = nil) = GroundReach::Index.new(classes.to_set, Set.new, held&.to_set)

  def test_a_word_the_files_gain_that_the_build_makes_no_rule_for_reaches_no_page
    asking({ "AGENTS.md" => "Import canvas-confetti and space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir|
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_equal [ "AGENTS.md gains gap-12" ], reasons.keys, "the class reaches the pages that name it, as it did"
      assert reasons.values.first.(page(%w[gap-12 flex], %w[flex]))
      refute reasons.values.first.(page(%w[gap-12 flex], %w[gap-12 flex])), "a page whose own files hold it had its rule already"
      assert_equal [ "AGENTS.md: 1 class gained or lost", "1 word gained that holds no class the stylesheet build gained" ], told
      assert_equal 5, runs(dir), "the files as they were, as they are, as they are from the stylesheets where they stand, then each with what the other lacks"
    end
  end

  def test_a_change_the_build_makes_the_same_stylesheet_from_reaches_no_page
    asking({ "AGENTS.md" => "Import canvas-confetti on turbo:render\n" }) do |dir|
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_empty reasons
      assert_equal [ "AGENTS.md: read by no page", "2 words gained that hold no class the stylesheet build gained" ], told
      assert_equal 3, runs(dir)
    end
  end

  def test_a_class_is_read_where_it_stands_in_a_file_of_its_own_kind
    text = %(Its keys are `{start:, ordinal:}` and it is set by { "stylesheet": "scale-103.css" }\n)
    asking({ "AGENTS.md" => text }, classes: %w[ordinal scale-103]) do
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_equal [ "AGENTS.md gains ordinal", "AGENTS.md gains scale-103" ], reasons.keys,
                   "a markdown file is read as one: the words cut out of it here (ordinal:}, scale-103.css) are not what the build reads there"
      assert_equal [ "AGENTS.md: 2 classes gained or lost" ], told, "and the words the build read its classes out of are not told as holding none"
    end
  end

  def test_a_class_the_reading_here_does_not_see_is_seen_by_the_build
    asking({ SKILL => "Rows are w-[13px] wide\n" }, classes: %w[w-[13px] gap-12]) do
      now = GroundReach.now
      refute GroundReach.class_word?("w-[13px]"), "a class that ends in a value in brackets is not cut out of a skill file here"
      reasons, told = needs(now.merge(SKILL => "Rows stand gap-12 apart\n"), now)
      assert_equal [ "rows.md loses gap-12", "rows.md gains w-[13px]" ], reasons.keys
      assert_equal [ "rows.md: 2 classes gained or lost" ], told

      reasons, = needs(now.merge(SKILL => "Rows are w-[13px] wide and gap-12 apart\n"), now)
      assert_equal [ "rows.md loses gap-12" ], reasons.keys, "held before and now: no gain"
    end
    asking({ SKILL => "Rows stand apart\n" }, classes: %w[w-[13px]]) do
      now = GroundReach.now
      reasons, = needs(now.merge(SKILL => "Rows are w-[13px] wide\n"), now)
      assert_equal [ "rows.md loses w-[13px]" ], reasons.keys, "a class the build made a rule for and makes none for now is lost, seen here or not"
    end
  end

  def test_a_word_the_files_lose_reaches_as_it_did_whatever_the_build_makes_of_it
    asking do
      now = GroundReach.now
      reasons, = needs(now.merge("AGENTS.md" => "Import canvas-confetti\n"), now)
      assert_equal [ "AGENTS.md loses canvas-confetti" ], reasons.keys, "the build made nothing of it, and it is a class all the same"
      assert reasons.values.first.(page(%w[canvas-confetti]))
    end
  end

  def test_a_class_another_of_the_files_still_holds_is_neither_gained_nor_lost
    asking({ SAFELIST => "gap-2\ngap-12\n", "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-2 gap-12]) do
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_empty reasons
      assert_equal [ "AGENTS.md: read by no page" ], told
    end
  end

  def test_the_build_is_asked_only_of_the_ground_as_it_stands
    asking(classes: %w[gap-12]) do |dir|
      now = GroundReach.now
      reasons, = needs(now, now.merge("AGENTS.md" => "Import canvas-confetti\n"))
      assert_equal 0, runs(dir), "it is run with the host's stylesheets as they are, and those are another ground's"
      assert_equal [ "AGENTS.md gains canvas-confetti" ], reasons.keys
    end
  end

  def test_a_change_reaches_every_item_where_the_build_cannot_be_asked
    [ [ "Import canvas-confetti\n", "Give it an id\n" ], [ "Give it an id\n", "Import canvas-confetti\n" ],
      [ "Give it an id\n", "Give it an id, or {brand-red-500}\n" ], [ "Rows are w-[13px] wide\n", "Rows are wide\n" ],
      [ "Give it a name\n", "Give it an id\n" ] ].each do |is, was|
      asking({ "AGENTS.md" => is }) do |dir|
        now = GroundReach.now
        reasons, told, every = with(:builder, nil) { needs(now.merge("AGENTS.md" => was), now) }
        assert_empty reasons
        assert_equal [ "AGENTS.md: the stylesheet build could not be asked what the change makes" ], every,
                     "what the build makes of #{was.strip.inspect} and of #{is.strip.inspect} is not known: no reading of words here says"
        assert_equal [ "the stylesheet build could not be asked what the change to 1 file it reads for words makes: every item is reached" ], told
        assert_equal 0, runs(dir)
      end
    end
  end

  def test_what_the_build_cannot_be_asked_about_reaches_every_item_of_the_catalog
    Dir.mktmpdir do |dir|
      host(dir, files: HOST.merge(SKILL => "Rows stand in rows\n"), items: { "rows" => %(<div class="gap-12"></div>), "cells" => "<p></p>" })
      standing(dir) do
        with(:builder, nil) do
          now = GroundReach.now
          change = GroundReach.reach(now.merge("AGENTS.md" => "Give it a name\n", SKILL => "Rows stand apart\n"), now)
          assert_equal %w[cells rows], change[:why].keys.sort
          assert_equal [ "rows.md and 1 more: the stylesheet build could not be asked what the change makes" ], change[:why].values.uniq
          assert_equal [ "the stylesheet build could not be asked what the change to 2 files it reads for words makes: every item is reached" ], change[:told]
        end
      end
    end
  end

  def test_a_word_that_holds_a_gained_class_only_as_a_part_of_a_longer_name_is_told
    asking({ "AGENTS.md" => "Make it flex and search it with flexsearch-ui\n" }, classes: %w[flex]) do
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_equal [ "AGENTS.md gains flex" ], reasons.keys
      assert_equal [ "AGENTS.md: 1 class gained or lost", "1 word gained that holds no class the stylesheet build gained" ], told
    end
  end

  SPIN = "@keyframes spin { to { rotate: 360deg } }"

  def test_what_the_build_writes_beside_the_rule_of_a_class_reaches_the_pages_that_name_it
    brings = { "animate-spin" => %(#{SPIN}\n@property --tw-turn { syntax: "*"; inherits: false }\n:root, :host { --animate-spin: spin 1s linear infinite }) }
    asking({ "AGENTS.md" => "Turn it with animate-spin\n" }, classes: %w[animate-spin], brings: brings) do |dir|
      assert_equal({ "gained" => %w[animate-spin], "lost" => [], "names" => %w[--animate-spin --tw-turn spin] }, made("AGENTS.md" => "Give it an id\n"))
      assert_equal 5, runs(dir), "the class put back brings what it brought: no more is asked"
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      named = reasons.reject { |reason, _| reason == "AGENTS.md gains animate-spin" }
      assert_equal [ "--animate-spin: the build writes or drops it with what these files gain or lose",
                     "--tw-turn: the build writes or drops it with what these files gain or lose",
                     "spin: the build writes or drops it with what these files gain or lose" ], named.keys
      assert named.values.last.(naming("spin")), "a page that turns by the keyframes in a style of its own names no class"
      refute named.values.any? { _1.(naming("loader", "animation")) }
      refute reasons["AGENTS.md gains animate-spin"].(naming("spin"))
      assert_equal "3 names the build writes or drops with them (--animate-spin, --tw-turn, spin)", told.last
    end
    asking({ "AGENTS.md" => "Give it an id\n" }, classes: %w[animate-spin], brings: brings) do
      assert_equal({ "gained" => [], "lost" => %w[animate-spin], "names" => %w[--animate-spin --tw-turn spin] }, made("AGENTS.md" => "Turn it with animate-spin\n"),
                   "and so with what the build writes no more")
    end
  end

  def test_a_custom_property_the_build_writes_for_a_word_that_is_no_class_is_put_back_to_it_by_name
    asking({ "AGENTS.md" => "Paint it with --color-brand\n" }, brings: { "--color-brand" => ":root, :host { --color-brand: red }" }) do |dir|
      assert_equal({ "gained" => [], "lost" => [], "names" => %w[--color-brand] }, made("AGENTS.md" => "Give it an id\n"))
      assert_equal 7, runs(dir), "no class brings it: the name goes back as a word, in one more pair of builds"
      now = GroundReach.now
      reasons, told = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_equal [ "--color-brand: the build writes or drops it with what these files gain or lose" ], reasons.keys
      assert reasons.values.first.(naming("--color-brand"))
      assert_equal [ "AGENTS.md: read by no page", "1 name the build writes or drops with them (--color-brand)" ], told
    end
  end

  def test_a_name_that_put_back_as_a_word_does_not_have_the_build_write_the_same_is_not_answered_about
    brings = { "brand-paint" => ":root, :host { --color-brand: red }", "old-paint" => ":root, :host { --color-old: red }" }
    asking({ "AGENTS.md" => "Give it the brand-paint\n" }, brings: brings) do |dir, root|
      assert_nil made("AGENTS.md" => "Give it an id\n"), "the build writes the property for another word than its name, and not for the name"
      assert_equal 7, runs(dir)
      refute File.exist?(File.join(root, GroundReach::MADE))
    end
    asking({ "AGENTS.md" => "Give it the brand-paint\n" }, brings: brings, fails: %w[--color-brand --color-old]) do |dir|
      assert_nil made("AGENTS.md" => "Give it the old-paint\n"), "two builds that both failed are not two that agree"
      assert_equal 7, runs(dir)
    end
  end

  def test_stylesheets_that_differ_by_what_no_class_and_no_name_tells_are_not_answered_about
    rows = { ENTRY => "#{HOST[ENTRY]}.rows { gap: 1px }\n" }
    { "a font" => "@font-face { font-family: Brand; src: url(brand.woff2) }",
      "a rule a page meets without naming the class" => ".rows:not(.gap-12) { margin: 0 }",
      "a rule on every page that sets more than custom properties" => ":root { --rows: 1; color: red }" }.each do |what, css|
      asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(rows), classes: %w[gap-12], brings: { "gap-12" => css }) do |dir, root|
        assert_nil made("AGENTS.md" => "Give it an id\n"), what
        assert_equal 3, runs(dir), "read out of the first two stylesheets: nothing more is asked"
        refute File.exist?(File.join(root, GroundReach::MADE))
      end
    end
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(rows), classes: %w[gap-12], brings: { "gap-12" => ".rows .gap-12 { margin: 0 }" }) do
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"], "a rule only a page that names the class meets is the class's own"
    end
  end

  def test_a_rule_that_differs_by_the_order_of_its_lines_alone_is_not_answered_about
    brings = { "first" => ":root { --rows: 1; --cells: 2 }", "second" => ":root { --cells: 2; --rows: 1 }" }
    asking({ "AGENTS.md" => "It comes second\n" }, brings: brings) do |dir|
      assert_nil made("AGENTS.md" => "It comes first\n"), "the two differ, and by no name"
      assert_equal 3, runs(dir)
    end
  end

  def test_a_name_written_anew_that_a_rule_both_stylesheets_hold_uses_is_not_answered_about
    files = { "AGENTS.md" => "Turn it with animate-spin\n", ENTRY => "#{HOST[ENTRY]}.loader { animation: spin 1s linear infinite }\n" }
    asking(files, classes: %w[animate-spin], brings: { "animate-spin" => SPIN }) do |dir|
      assert_nil made("AGENTS.md" => "Give it an id\n"), "the loader turns now and did not: no line of its rule changed, and its pages name neither the class nor the keyframes"
      assert_equal 3, runs(dir)
    end
    asking(files.merge(ENTRY => "#{HOST[ENTRY]}.loader { animation: respin 1s linear infinite }\n"), classes: %w[animate-spin], brings: { "animate-spin" => SPIN }) do
      assert_equal %w[spin], made("AGENTS.md" => "Give it an id\n")["names"], "a longer name that holds it is another name"
    end
  end

  def test_a_file_the_ignore_rules_of_the_host_may_hide_from_the_build_is_not_asked_about
    { "a .gitignore of the host" => { ".gitignore" => "/AGENTS.md\n" }, "one of a folder below" => { ".claude/skills/poetry/.gitignore" => "rows.md\n" },
      "a folder named" => { ".gitignore" => ".claude/\n" }, "an .ignore file, which git does not read" => { ".ignore" => "AGENTS.md\n" },
      "one beside a skill file, whatever it names" => { ".claude/skills/poetry/references/.ignore" => "notes.md\n" } }.each do |what, files|
      asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(files), classes: %w[gap-12]) do |dir|
        assert_nil made("AGENTS.md" => "Give it an id\n"), what
        assert_equal 0, runs(dir)
      end
    end
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir, root|
      File.write(File.join(dir, ".ignore"), "AGENTS.md\n")
      assert_nil made("AGENTS.md" => "Give it an id\n"), "an .ignore file above the host"
      File.delete(File.join(dir, ".ignore"))
      File.write(File.join(root, ".git/info/exclude"), "AGENTS.md\n")
      assert_nil made("AGENTS.md" => "Give it an id\n"), "the repository's own exclude file"
      assert_equal 0, runs(dir)
    end
    asking({ "AGENTS.md" => "Space the rows with gap-12\n", ".gitignore" => "/AGENTS.md\n" }, classes: %w[gap-12]) do |dir, root|
      system("git", "-C", root, "add", "--force", "AGENTS.md", out: File::NULL, err: File::NULL) or flunk "git could not take the file in"
      assert_nil made("AGENTS.md" => "Give it an id\n"), "a file git holds all the same: the build goes by the pattern"
      assert_equal 0, runs(dir)
    end
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, repository: false, classes: %w[gap-12]) do |dir|
      assert_nil made("AGENTS.md" => "Give it an id\n"), "a host that is no repository: git cannot say"
      assert_equal 0, runs(dir)
    end
  end

  def test_ignore_rules_that_hide_none_of_the_files_asked_about_stand_in_no_way
    lines = "# What the installer of a host writes.\n/.bundle\n/.env*\n/log/*\n/tmp/*\n!/tmp/.keep\n/public/assets\n/config/*.key\n/app/assets/builds/*\n.poetry/audit/\n"
    [ lines, lines.gsub("\n", "\r\n") ].each do |ignored|
      asking({ "AGENTS.md" => "Space the rows with gap-12\n", ".gitignore" => ignored }, classes: %w[gap-12]) do |_, root|
        File.write(File.join(root, ".git/info/exclude"), "# AGENTS.md\n*.orig\n")
        assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"]
      end
    end
    asking({ "AGENTS.md" => "Space the rows with gap-12\n", ".claude/skills/.gitignore" => "AGENTS.md\n.claude\nskills\n" }, classes: %w[gap-12]) do
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"], "an ignore file names what stands under its own folder, not beside or above it"
    end
  end

  def test_a_line_of_an_ignore_file_hides_a_file_when_each_name_in_it_stands_on_the_way_to_the_file
    paths = [ "AGENTS.md", SAFELIST, SKILL ]
    [ "AGENTS.md", "agents.MD", "AGENTS.*", "*.md", "/*", "**", "*/**/*", ".claude/skills", "skills/.claude/", "/poetry/*/rows.md", "references/",
      "AGENTS.md  ", "AGENTS.md\r" ].each do |line|
      assert GroundReach.hides?("/tmp/\n#{line}\n", paths), "#{line.inspect} may hide one of the files"
    end
    [ "/log/*", "*.key", "/app/assets/builds/*", "/public/assets", ".poetry/audit/", "/.env*", "!/AGENTS.md", "!*", "# AGENTS.md", "#*", "AGENTS.md.orig",
      "skills/tmp/", "" ].each do |line|
      refute GroundReach.hides?("/tmp/\n#{line}\n", paths), "#{line.inspect} hides none of the files"
    end
    refute GroundReach.hides?("/tmp/\r\n*.log\r\n", paths), "lines that end as another system ends them"
  end

  def test_a_line_of_an_ignore_file_that_git_and_the_build_may_read_apart_hides_any_file
    [ "{scratch,draft}.md", "\\AGENTS.md", "[A]GENTS.md", "AGENTS.m?", " tmp", "caf\u00e9", "tmp x", "\uFEFF# first", "a\rb", "tmp~" ].each do |line|
      assert GroundReach.hides?("#{line}\n", [ "rows.md" ]), "#{line.inspect} is no plain line: what the build makes of it is not read here"
    end
    scratch = ".claude/skills/poetry/references/scratch.md"
    asking({ "AGENTS.md" => "Space the rows with gap-12\n", scratch => "Rows are gap-12 apart\n",
             ".gitignore" => ".claude/skills/poetry/references/{scratch,draft}.md\n" }, classes: %w[gap-12]) do |dir|
      assert_nil made("AGENTS.md" => "Give it an id\n"), "braces are a choice to the build, which passes scratch.md by, and themselves to git"
      assert_equal 0, runs(dir)
    end
  end

  def test_a_folder_on_the_way_to_a_file_that_is_a_repository_of_its_own_is_not_asked_about
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir, root|
      FileUtils.mkdir_p(File.join(root, ".claude/skills/poetry/.git/info"))
      assert_nil made("AGENTS.md" => "Give it an id\n"), "it may hold an exclude file of its own, which the build honours"
      assert_equal 0, runs(dir)
    end
  end

  def test_a_host_that_is_a_worktree_is_read_by_the_exclude_files_of_both_repositories
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, repository: false, classes: %w[gap-12]) do |dir, root|
      own = File.join(dir, "elsewhere/.git/worktrees/host")
      write(dir, "elsewhere/.git/worktrees/host/commondir" => "../..\n", "elsewhere/.git/info/exclude" => "*.orig\n")
      File.write(File.join(root, ".git"), "gitdir: #{own}\n")
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"]
      ran = runs(dir)
      File.write(File.join(dir, "elsewhere/.git/info/exclude"), "AGENTS.md\n")
      assert_nil made("AGENTS.md" => "Give it a name\n"), "the exclude file of the repository the worktree is of"
      File.write(File.join(dir, "elsewhere/.git/info/exclude"), "*.orig\n")
      write(own, "info/exclude" => "AGENTS.md\n")
      assert_nil made("AGENTS.md" => "Give it a name\n"), "and the worktree's own"
      FileUtils.rm_rf(File.join(own, "info"))
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it a name\n")["gained"], "neither names the file now"
      ran = runs(dir)
      write(dir, "elsewhere/.git/worktrees/host /commondir" => "../..\n", "elsewhere/.git/worktrees/.. /info/exclude" => "*.orig\n")
      { "a .git file ended as another system ends a line" => "gitdir: #{own}\r\n", "one with no line end" => "gitdir: #{own}",
        "one with a space before the line end" => "gitdir: #{own} \n", "one of two lines" => "gitdir: #{own}\nmore\n",
        "one that names the folder from where the host stands" => "gitdir: ../elsewhere/.git/worktrees/host\n",
        "one that names no folder there" => "gitdir: #{own}-gone\n", "one that says nothing read here" => "somewhere else\n" }.each do |what, text|
        File.write(File.join(root, ".git"), text)
        assert_nil made("AGENTS.md" => "Give it a word\n"), "#{what}: git and the build may read it apart from this"
      end
      File.write(File.join(root, ".git"), "gitdir: #{own}\n")
      { "a commondir of two lines" => "../..\n../..\n", "one ended as another system ends a line" => "../..\r\n", "one with no line end" => "../..",
        "one with a space before the line end" => "../.. \n", "one that names no folder there" => "../../nowhere\n", "an empty one" => "\n",
        "one that starts at a person's own folder, which is no path from the worktree's" => "~\n",
        "one that begins with a name, which git takes from the worktree's folder and the build from the one it runs in" => "common\n" }.each do |what, text|
        File.symlink(File.join(dir, "elsewhere/.git"), File.join(own, "common")) unless File.symlink?(File.join(own, "common"))
        File.write(File.join(own, "commondir"), text)
        assert_nil made("AGENTS.md" => "Give it a word\n"), what
      end
      File.write(File.join(own, "commondir"), "../..\n")
      File.symlink(own, File.join(dir, "alias"))
      File.write(File.join(root, ".git"), "gitdir: #{File.join(dir, "alias")}\n")
      File.write(File.join(dir, "elsewhere/.git/info/exclude"), "AGENTS.md\n")
      assert_nil made("AGENTS.md" => "Give it a word\n"), "the worktree's folder named through a link: the repository is where the system finds it from there"
      File.write(File.join(dir, "elsewhere/.git/info/exclude"), "*.orig\n")
      File.write(File.join(root, ".git"), "gitdir: #{own}\n")
      File.delete(File.join(own, "commondir"))
      assert_nil made("AGENTS.md" => "Give it a word\n"), "a folder with no commondir is no worktree as git makes one"
      assert_equal ran, runs(dir), "none of these has the build run"
    end
  end

  def test_a_file_or_a_folder_on_the_way_to_it_that_is_a_link_is_not_asked_about
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir, root|
      skills = File.join(root, ".claude/skills/poetry")
      FileUtils.mv(skills, File.join(dir, "elsewhere"))
      File.symlink(File.join(dir, "elsewhere"), skills)
      assert_includes GroundReach.now.keys, SKILL, "the ground holds the file through the link"
      assert_nil made("AGENTS.md" => "Give it an id\n"), "a folder on the way to a skill file: the build follows it to where it stands"
      File.delete(skills)
      FileUtils.mv(File.join(dir, "elsewhere"), skills)
      FileUtils.mv(File.join(root, "AGENTS.md"), File.join(dir, "AGENTS.md"))
      File.symlink(File.join(dir, "AGENTS.md"), File.join(root, "AGENTS.md"))
      assert_nil made("AGENTS.md" => "Give it an id\n"), "a file asked about"
      assert_equal 0, runs(dir)
    end
  end

  def test_an_ignore_file_that_cannot_be_read_hides_any_file
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir, root|
      FileUtils.mkdir_p(File.join(root, ".gitignore"))
      assert_nil made("AGENTS.md" => "Give it an id\n"), "a folder where the file should be"
      FileUtils.rm_rf(File.join(root, ".gitignore"))
      File.binwrite(File.join(root, ".gitignore"), "/tmp/\n\xFF\xFE\n")
      assert_nil made("AGENTS.md" => "Give it an id\n"), "bytes that are no text"
      assert_equal 0, runs(dir)
    end
  end

  def test_a_folder_for_the_asking_that_stands_under_ignore_rules_is_not_asked_in
    %w[.gitignore .ignore .git].product([ false, true ]).each do |name, linked|
      asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir|
        inner = File.join(dir, "ruled/inner")
        FileUtils.mkdir_p(inner)
        name == ".git" ? FileUtils.mkdir_p(File.join(dir, "ruled", name)) : File.write(File.join(dir, "ruled", name), "AGENTS.md\n")
        FileUtils.mkdir_p(File.join(dir, "clean"))
        File.symlink(inner, File.join(dir, "clean/link"))
        told = ENV.fetch("TMPDIR", nil)
        ENV["TMPDIR"] = linked ? File.join(dir, "clean/link") : inner
        assert_nil made("AGENTS.md" => "Give it an id\n"),
                   "#{name} two folders above the one the build would run in#{", which is reached through a link" if linked}: it may hide a file there that the host shows"
        assert_equal 0, runs(dir)
        assert_empty Dir.children(inner), "and the folder made for the asking is gone"
      ensure
        ENV["TMPDIR"] = told
      end
    end
  end

  def test_the_ignore_files_are_read_with_no_git_at_hand
    asking({ "AGENTS.md" => "Space the rows with gap-12\n", ".gitignore" => "/AGENTS.md\n" }, classes: %w[gap-12]) do |dir, root|
      path = ENV.fetch("PATH")
      ENV["PATH"] = dir
      assert_nil made("AGENTS.md" => "Give it an id\n")
      File.write(File.join(root, ".gitignore"), "/tmp/\n")
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"], "what a line hides is read here, of git and of the build no more than both do"
    ensure
      ENV["PATH"] = path
    end
  end

  def test_what_two_stylesheets_differ_by_is_read_entry_by_entry
    spin = "@keyframes spin { to { rotate: 1turn } }"
    { [ ":root { color: red }", ":root { color: red; --rows: 1 }" ] => [ %w[--rows], [] ],
      [ ":root { --rows: 1; --cells: 2 }", ":root { --rows: 3 }" ] => [ %w[--rows], %w[--cells --rows] ],
      [ "", ".gap-12 { gap: 3rem }\n@media (width >= 40rem) { .rows .gap-12 { gap: 4rem } }" ] => [ [], [] ],
      [ spin, %(@property --tw-turn { syntax: "*"; inherits: false }) ] => [ %w[--tw-turn], %w[spin] ],
      [ ".loader { animation: respin 1s }", ".loader { animation: respin 1s }\n#{spin}" ] => [ %w[spin], [] ],
      [ ".loader { animation: spin 1s }", ".loader { animation: spin 1s }\n#{spin}" ] => nil,
      [ ":root { color: red; margin: 0 }", ":root { margin: 0; color: red }" ] => nil,
      [ ":root { --rows: 1 }", ":root { --rows: 1; color: red }" ] => nil,
      [ "", "@font-face { font-family: Brand }" ] => nil,
      [ "", ".rows, .gap-12 { margin: 0 }" ] => nil,
      [ "", "#gap-12 { margin: 0 }" ] => nil,
      [ ".rows { gap: 1px }", ".rows { gap: 1px }\n.rows:not(.gap-12) { margin: 0 }" ] => nil,
      [ "", ", { margin: 0 }" ] => nil,
      [ ":root { --rows: var(--cells) }", ":root { --rows: var(--cells); --cells: 2 }" ] => nil,
      [ "@container style(--rows: 1) { .card { margin: 0 } }", "@container style(--rows: 1) { .card { margin: 0 } }\n:root { --rows: 1 }" ] => nil,
      [ ".spin { margin: 0 }", ".spin { margin: 0 }\n#{spin}" ] => nil,
      [ "", "@keyframes fade_in { to { opacity: 1 } }" ] => nil,
      [ "", ":root { --_rows: 1 }" ] => nil,
      [ "", ".gap-12 { &:hover { margin: 0 } }" ] => [ [], [] ],
      [ "", ".gap-12 { body:not(&) { display: none } }" ] => nil,
      [ "", "body:not(.a\\).gap-12:is(.b\\()) { display: none }" ] => nil,
      [ ".loader { animation-name: s\\70in }", ".loader { animation-name: s\\70in }\n#{spin}" ] => nil,
      [ ".loader { animation-name: \"sp\\\nin\" }", ".loader { animation-name: \"sp\\\nin\" }\n#{spin}" ] => nil,
      [ ".loader { animation-name: s\\70\tin }", ".loader { animation-name: s\\70\tin }\n#{spin}" ] => nil,
      [ %(.a { content: "/*" }\n.loader { animation-name: spin }\n.b { content: "*/" }),
        %(.a { content: "/*" }\n.loader { animation-name: spin }\n.b { content: "*/" }\n#{spin}) ] => nil,
      [ %(.a { content: "/*" }\n.b { content: "*/" }), %(.a { content: "/*" }\nbody:not(.gap-12) { display: none }\n.b { content: "*/" }) ] => nil,
      [ ".mark { --open: \\/*; }", ".mark { --open: \\/*; }\nbody:not(.gap-12) { display: none }" ] => nil,
      [ ".mark { --open: \\/*; }", ".mark { --open: \\/*; }\n.gap-12 { gap: 3rem }" ] => [ [], [] ],
      [ ".card { background: url(/*) }", ".card { background: url(/*) }\n.gap-12 { gap: 3rem }" ] => nil,
      [ ".mark { color: black }\n/*.rows { margin: 0 }", ".mark { color: black }\n/*.rows { margin: 0 }\n.gap-12 { gap: 3rem }" ] => nil,
      [ ".rows { margin: 0 }\n.cells { margin: 0 }", ".cells { margin: 0 }\n.rows { margin: 0 }" ] => nil,
      [ ".rows { margin: 0 }\n.cells { margin: 0 }", ".rows { margin: 0 }\n.gap-12 { gap: 3rem }\n.cells { margin: 0 }" ] => [ [], [] ] }.each do |(before, after), names|
      read = GroundReach.brought(before, after, Set["gap-12"])&.map { _1.to_a.sort }
      if names then assert_equal names, read, "what only #{after.inspect} writes, then what only #{before.inspect} does"
      else assert_nil read, "#{before.inspect} and #{after.inspect} differ by what no class gained or lost and no name tells"
      end
    end
  end

  def test_a_change_and_its_reverse_are_two_askings
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12 gap-4]) do |_, root|
      assert_equal({ "gained" => %w[gap-12], "lost" => %w[gap-4], "names" => [] }, made("AGENTS.md" => "Space the rows with gap-4\n"))
      File.write(File.join(root, "AGENTS.md"), "Space the rows with gap-4\n")
      GroundReach.forget
      assert_equal({ "gained" => %w[gap-4], "lost" => %w[gap-12], "names" => [] }, made("AGENTS.md" => "Space the rows with gap-12\n"),
                   "the files as they were and as they are changed places, and so did what was gained and lost")
    end
  end

  def test_a_file_of_words_under_any_name_is_read_as_it_stands
    named = ".claude/skills/poetry/references/ground-read-2.md"
    asking({ named => "Rows stand gap-12 apart\n" }, classes: %w[gap-12]) do
      assert_equal({ "gained" => %w[gap-12], "lost" => [], "names" => [] }, made(named => "Rows stand apart\n"), "no mark is laid under a name a file of words bears")
    end
  end

  def test_the_build_says_what_the_files_gained_and_lost
    asking({ "AGENTS.md" => "Import canvas-confetti and use md:gap-12\n", SKILL => "Rows are w-[13px] wide\n" },
           classes: %w[gap-12 md:gap-12 w-[13px] gap-2 flex]) do |dir, root|
      assert_equal({ "gained" => %w[md:gap-12 w-[13px]], "lost" => %w[flex gap-12], "names" => [] },
                   made("AGENTS.md" => "Use flex and gap-12 on turbo:render\n", SKILL => "Rows stand gap-2 apart\n"))
      assert_equal 5, runs(dir)
      assert_equal 1, kept(root).size
      assert_equal({ "gained" => [], "lost" => [], "names" => [] }, made({}))
      assert_equal 5, runs(dir), "the same files: nothing to ask"
    end
  end

  def test_the_safelist_is_read_as_it_was_and_as_it_is
    asking({ SAFELIST => "gap-2\ngap-12\nw-0.5\n" }, classes: %w[gap-2 gap-12 gap-4 w-0.5]) do
      assert_equal({ "gained" => %w[gap-12 w-0.5], "lost" => %w[gap-4], "names" => [] }, made(SAFELIST => "gap-2\ngap-4\n"),
                   "the safelist the host has stands in neither folder's way: read with both, its class would be in both stylesheets")
    end
  end

  def test_the_classes_read_out_of_the_stylesheets_are_put_to_the_build_as_plain_lines
    asking({ SAFELIST => "gap-2\nw-0.5\n" }, classes: %w[gap-2 w-0.5 w-0 5]) do
      assert_equal({ "gained" => %w[w-0.5], "lost" => [], "names" => [] }, made(SAFELIST => "gap-2\n"),
                   "one to a line of a text file, as the safelist holds its own: a markdown file would have the build read w-0 and 5")
    end
  end

  def test_a_stylesheet_that_is_a_link_is_not_asked_about
    asking({ "AGENTS.md" => "Space the rows with gap-12\n", "config/rows.css" => ".rows { gap: 1px }\n" }, classes: %w[gap-12]) do |dir, root|
      File.symlink(File.join(root, "config/rows.css"), File.join(root, "app/assets/tailwind/poetry/rows.css"))
      assert_nil made("AGENTS.md" => "Give it an id\n"), "the build takes in what the file names from where it really stands"
      assert_equal 0, runs(dir)
      File.delete(File.join(root, "app/assets/tailwind/poetry/rows.css"))
      FileUtils.mkdir_p(File.join(root, "config/more"))
      File.symlink(File.join(root, "config/more"), File.join(root, "app/assets/tailwind/poetry/more"))
      assert_nil made("AGENTS.md" => "Give it an id\n"), "and so with a folder that is one"
      assert_equal 0, runs(dir)
    end
  end

  def test_a_copy_the_build_does_not_answer_from_as_from_the_stylesheets_where_they_stand_is_not_believed
    asking({ "AGENTS.md" => "Space the rows with gap-12\n", "config/more.css" => ".more { color: red }\n" }, classes: %w[gap-12]) do |dir, root|
      assert_nil made("AGENTS.md" => "Give it an id\n"), "the host's build takes in a stylesheet the copy does not hold"
      assert_equal 3, runs(dir), "the files as they were, as they are, and as they are from the stylesheets where they stand"
      refute File.exist?(File.join(root, GroundReach::MADE))
    end
  end

  def test_the_build_is_not_told_where_else_to_look_for_a_package
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do
      told = ENV.fetch("NODE_PATH", nil)
      ENV["NODE_PATH"] = "/usr/share/styles"
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"]
    ensure
      ENV["NODE_PATH"] = told
    end
  end

  def test_a_build_that_passes_a_folder_of_the_files_by_is_not_believed
    asking({ SKILL => "Rows stand gap-12 apart\n" }, classes: %w[gap-12], reads: [ "*", "app/**/*" ]) do |dir, root|
      assert_nil made(SKILL => "Rows stand apart\n"), "it read the folder it ran in and not the skill files' own: what they gain it cannot say"
      assert_equal 3, runs(dir)
      refute File.exist?(File.join(root, GroundReach::MADE))
    end
  end

  def test_a_line_outside_any_rule_that_only_one_stylesheet_holds_is_not_answered_about
    asking({ "AGENTS.md" => "Paint it with color-brand\n" }, kept: %w[color-brand]) do |dir, root|
      assert_nil made("AGENTS.md" => "Give it an id\n"), "the two stylesheets differ, and no class and no name says what by"
      assert_equal 3, runs(dir)
      refute File.exist?(File.join(root, GroundReach::MADE))
      now = GroundReach.now
      reasons, told, every = needs(now.merge("AGENTS.md" => "Give it an id\n"), now)
      assert_empty reasons
      assert_equal [ "AGENTS.md: the stylesheet build could not be asked what the change makes" ], every, "so the change reaches every item"
      assert_equal [ "the stylesheet build could not be asked what the change to 1 file it reads for words makes: every item is reached" ], told
    end
  end

  def test_a_build_that_does_not_read_its_folder_is_not_believed
    [ {}, { SHEET => ".poetry { --ground-read: 1 }\n" } ].each do |files|
      asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(files), classes: %w[gap-12], reads: []) do |_, root|
        assert_nil made("AGENTS.md" => "Give it an id\n"), "it would build one stylesheet whatever the files held"
        refute File.exist?(File.join(root, GroundReach::MADE))
      end
    end
  end

  def test_a_build_that_reads_beside_the_stylesheets_is_not_believed
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12], reads: [ "**/*", "SHEETS/**/*.txt" ]) do
      assert_nil made("AGENTS.md" => "Give it an id\n"), "a word a file there holds would be in both stylesheets, and look like no change"
    end
  end

  def test_a_build_that_fails_answers_nothing_and_is_asked_again
    asking({ "AGENTS.md" => "It goes boom\n" }, fails: %w[boom]) do |dir, root|
      assert_nil made("AGENTS.md" => "Give it an id\n")
      refute File.exist?(File.join(root, GroundReach::MADE))
      before = runs(dir)
      assert_nil made("AGENTS.md" => "Give it an id\n")
      assert_operator runs(dir), :>, before
    end
  end

  def test_a_build_that_writes_a_stylesheet_and_fails_is_not_believed
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12], status: 1) do
      assert_nil made("AGENTS.md" => "Give it an id\n")
    end
  end

  def test_a_build_that_passes_one_kind_of_file_by_is_not_believed
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12], reads: [ "**/*.txt" ]) do
      assert_nil made("AGENTS.md" => "Give it an id\n"), "it read the text files of every folder and no markdown: what AGENTS.md gains it cannot say"
    end
  end

  def test_a_folder_only_the_files_as_they_were_hold_is_shown_read_too
    gone = ".claude/skills/retired/rows.md"
    asking(classes: %w[gap-12], reads: [ "*", "app/**/*", ".claude/skills/poetry/**/*" ]) do
      assert_nil made(gone => "Rows stand gap-12 apart\n"), "the build passed by the folder of a file gone since: what was lost with it it cannot say"
    end
    asking(classes: %w[gap-12]) do
      assert_equal({ "gained" => [], "lost" => %w[gap-12], "names" => [] }, made(gone => "Rows stand gap-12 apart\n"))
    end
  end

  def test_what_ends_a_run_while_the_build_is_asked_ends_it
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12], waits: 30) do |dir|
      was = words(GroundReach.now.merge("AGENTS.md" => "Give it an id\n"))
      is = words(GroundReach.now)
      temporary = ENV.fetch("TMPDIR", nil)
      ENV["TMPDIR"] = FileUtils.mkdir_p(File.join(dir, "temporary")).first
      asked = Thread.new { GroundReach.made(was, is) }
      asked.report_on_exception = false
      Timeout.timeout(30) { sleep 0.05 until runs(dir) == 3 }
      began = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      asked.raise(Interrupt)
      assert_raises(Interrupt, "it is not taken for a build that failed, after which the run would go on") { asked.value }
      assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - began, :<, 20, "the builds are not waited out"
      assert_empty Dir[File.join(dir, "temporary/*")], "the folder made for the asking is gone, and with it what the builds kept while they ran"
      File.readlines(File.join(dir, "pids"), chomp: true).each { |pid| refute running?(pid), "no build is left running" }
    ensure
      ENV["TMPDIR"] = temporary
    end
  end

  def test_a_second_ending_while_the_builds_are_stopped_waits_until_both_are
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do
      was = words(GroundReach.now.merge("AGENTS.md" => "Give it an id\n"))
      is = words(GroundReach.now)
      told = Queue.new
      # A build that is not done for half a minute, and takes half a second to stop.
      build = lambda do |*|
        told << :started
        sleep 30
      ensure
        told << :stopping
        sleep 0.5
        told << :stopped
      end
      with(:run, build) do
        asked = Thread.new { GroundReach.made(was, is) }
        asked.report_on_exception = false
        Timeout.timeout(30) { 3.times { told.pop } }
        asked.raise(Interrupt)
        Timeout.timeout(30) { told.pop }
        asked.raise(Interrupt)
        assert_raises(Interrupt) { asked.value }
        assert_equal 3, Array.new(told.size) { told.pop }.count(:stopped), "every build is stopped before the asking is left"
      end
    end
  end

  def test_a_second_ending_while_the_folder_is_removed_waits_until_it_is_gone
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12], waits: 30) do |dir|
      was = words(GroundReach.now.merge("AGENTS.md" => "Give it an id\n"))
      is = words(GroundReach.now)
      temporary = ENV.fetch("TMPDIR", nil)
      ENV["TMPDIR"] = FileUtils.mkdir_p(File.join(dir, "temporary")).first
      removing = Queue.new
      remove = FileUtils.method(:rm_rf)
      # The removal takes half a second to start, and says when it is asked for.
      FileUtils.define_singleton_method(:rm_rf) do |*given, **options|
        removing << true
        sleep 0.5
        remove.(*given, **options)
      end
      asked = Thread.new { GroundReach.made(was, is) }
      asked.report_on_exception = false
      Timeout.timeout(30) { sleep 0.05 until runs(dir) == 3 }
      asked.raise(Interrupt)
      Timeout.timeout(30) { removing.pop }
      asked.raise(Interrupt)
      assert_raises(Interrupt) { asked.value }
      assert_empty Dir[File.join(dir, "temporary/*")], "the folder made for the asking is gone whole"
    ensure
      FileUtils.define_singleton_method(:rm_rf, remove) if remove
      ENV["TMPDIR"] = temporary
    end
  end

  def test_an_answer_the_build_does_not_bear_out_is_not_given
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12 gap-4], picky: true) do |dir, root|
      assert_nil made("AGENTS.md" => "Space the rows with gap-4\n"), "both builds that were to bear it out failed"
      assert_equal 5, runs(dir)
      refute File.exist?(File.join(root, GroundReach::MADE))
    end
  end

  def test_a_stylesheet_that_is_no_text_is_not_believed
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12], garbled: true) do
      assert_nil made("AGENTS.md" => "Give it an id\n")
    end
  end

  def test_what_the_build_answered_is_kept_with_all_it_stands_on
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12 gap-4]) do |dir, root|
      answer = { "gained" => %w[gap-12], "lost" => [], "names" => [] }
      assert_equal answer, made("AGENTS.md" => "Give it an id\n")
      first = runs(dir)
      assert_equal answer, made("AGENTS.md" => "Give it an id\n")
      assert_equal first, runs(dir), "asked once"
      assert File.file?(File.join(root, "tmp/registry/made.json")), "kept under tmp, which the build passes by"

      assert_equal({ "gained" => %w[gap-12], "lost" => %w[gap-4], "names" => [] }, made("AGENTS.md" => "Space the rows with gap-4\n"))
      assert_operator runs(dir), :>, first, "other files as they were: asked again"

      asked = runs(dir)
      File.write(File.join(root, SHEET), ".poetry { color: blue }\n")
      assert_equal answer, made("AGENTS.md" => "Give it an id\n")
      assert_operator runs(dir), :>, asked, "a stylesheet changed: asked again"

      other = build(File.join(dir, "other"), classes: %w[gap-12])
      with(:builder, other) { assert_equal answer, made("AGENTS.md" => "Give it an id\n") }
      assert_equal 5, runs(File.join(dir, "other")), "another program: asked again"

      asked = runs(dir)
      File.write(File.join(dir, "build"), "# A later version.\n", mode: "a")
      assert_equal answer, made("AGENTS.md" => "Give it an id\n")
      assert_operator runs(dir), :>, asked, "the program changed where it stands: asked again"

      asked = runs(dir)
      File.utime(Time.at(0), Time.at(86_400), File.join(dir, "build"))
      assert_equal answer, made("AGENTS.md" => "Give it an id\n")
      assert_operator runs(dir), :>, asked, "the program's time alone changed: asked again"

      asked = runs(dir)
      File.write(File.join(root, "AGENTS.md"), "Space the rows with gap-4\n")
      GroundReach.forget
      assert_equal({ "gained" => %w[gap-4], "lost" => [], "names" => [] }, made("AGENTS.md" => "Give it an id\n"))
      assert_operator runs(dir), :>, asked, "other files as they are: asked again"
      assert_equal 7, kept(root).size
    end
  end

  # Runs the block with no more than +count+ answers kept.
  def keeping(count)
    most = GroundReach::MADE_KEPT
    GroundReach.send(:remove_const, :MADE_KEPT)
    GroundReach.const_set(:MADE_KEPT, count)
    yield
  ensure
    GroundReach.send(:remove_const, :MADE_KEPT)
    GroundReach.const_set(:MADE_KEPT, most)
  end

  def test_the_last_answers_are_the_ones_kept
    asking(classes: %w[gap-12]) do |dir, root|
      keeping(3) do
        5.times { made("AGENTS.md" => "Step #{_1}\n") }
        assert_equal 3, kept(root).size
        asked = runs(dir)
        (2..4).each { made("AGENTS.md" => "Step #{_1}\n") }
        assert_equal asked, runs(dir), "the three asked last are kept, and reading them again asks nothing"
        made("AGENTS.md" => "Step 0\n")
        assert_operator runs(dir), :>, asked, "the first was let go"
      end
    end
  end

  def test_an_answer_is_moved_into_the_place_of_those_kept
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |_, root|
      made("AGENTS.md" => "Give it an id\n")
      File.chmod(0o444, File.join(root, GroundReach::MADE))
      made("AGENTS.md" => "Give it a name\n")
      assert_equal 2, kept(root).size, "written beside the file and moved into its place: a file that cannot be written to is replaced whole"
      assert_equal [ File.join(root, GroundReach::MADE) ], Dir[File.join(root, "tmp/registry/*")]
    end
  end

  def test_what_was_kept_in_a_form_that_cannot_be_read_is_asked_for_again
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir, root|
      answer = made("AGENTS.md" => "Give it an id\n")
      key = kept(root).keys.first
      [ "not json", "[]", JSON.generate("form" => "0", "answers" => { key => { "gained" => [], "lost" => [], "names" => [] } }),
        JSON.generate("form" => GroundReach::MADE_FORM, "answers" => { key => { "gained" => "none" } }),
        JSON.generate("form" => GroundReach::MADE_FORM, "answers" => [ key ]) ].each do |text|
        File.write(File.join(root, GroundReach::MADE), text)
        before = runs(dir)
        assert_equal answer, made("AGENTS.md" => "Give it an id\n")
        assert_operator runs(dir), :>, before, text
      end
    end
  end

  def test_an_answer_that_cannot_be_kept_is_given_all_the_same
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |_, root|
      FileUtils.mkdir_p(File.join(root, "tmp"))
      File.write(File.join(root, "tmp/registry"), "a file where the folder would be\n")
      assert_equal({ "gained" => %w[gap-12], "lost" => [], "names" => [] }, made("AGENTS.md" => "Give it an id\n"))
    end
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |_, root|
      FileUtils.mkdir_p(File.join(root, GroundReach::MADE))
      assert_equal({ "gained" => %w[gap-12], "lost" => [], "names" => [] }, made("AGENTS.md" => "Give it an id\n"))
      assert_equal [ File.join(root, GroundReach::MADE) ], Dir[File.join(root, "tmp/registry/*")], "and nothing is left beside what stands in its place"
    end
  end

  def test_a_stylesheet_that_may_have_the_build_read_another_file_is_not_asked
    [ { SHEET => %(@source "../../../../.claude";\n) }, { ENTRY => %(#{HOST[ENTRY]}@source "../../../AGENTS.md";\n) },
      { SHEET => %(@source inline("gap-12");\n) }, { SHEET => %(@plugin "./variants.js";\n) }, { SHEET => %(@config "./settings.js";\n) },
      { "app/assets/tailwind/items/rows.css" => %(@source "./poetry/safelist.txt";\n) },
      { ENTRY => %(@import "./poetry/reads.css";\n#{HOST[ENTRY]}), "app/assets/tailwind/poetry/Reads.CSS" => %(@source "../../../AGENTS.md";\n) },
      { ENTRY => %(@import "./poetry/loads.css";\n#{HOST[ENTRY]}), "app/assets/tailwind/poetry/Loads.CSS" => %(@plugin "./variants.js";\n) },
      { ENTRY => %(@import "./poetry/reads.tw";\n#{HOST[ENTRY]}), "app/assets/tailwind/poetry/reads.tw" => "" },
      { ENTRY => %(@import "./poetry/theme.css" source("../../..");\n#{HOST[ENTRY]}) }, { SHEET => %(@import "/usr/share/styles.css";\n) },
      { ENTRY => %(@import "./poetry/theme.css" source(none);\n#{HOST[ENTRY]}) }, { SHEET => %(@import "./tokens.css" source("./poetry");\n) },
      { SHEET => %(@reference '/usr/share/styles.css';\n) }, { SHEET => %(@import url("/styles.css");\n) }, { SHEET => %(@import "~/styles.css";\n) },
      { SHEET => %(@import "../../../../../../../../etc/styles.css";\n) }, { SHEET => %(@reference "./tokens/../../outside.css";\n) },
      { SHEET => %(@import url(../outside.css);\n) }, { SHEET => %(@import "./a b/../../../../../../etc/styles.css";\n) },
      { SHEET => %(@import "./it's/../../../../../etc/styles.css";\n) }, { SHEET => %(@IMPORT "/usr/share/styles.css";\n) },
      { SHEET => %(@Source "../../../AGENTS.md";\n) }, { SHEET => %(@PLUGIN "./variants.js";\n) },
      { SHEET => %(@import "./a;b/../../../../../etc/styles.css";\n) }, { SHEET => %(@import\n  "./tokens.css";\n) },
      { SHEET => %(@import files "./tokens.css";\n) }, { SHEET => %(@import url(./tokens.css);\n) },
      { SHEET => %(@\\69mport "./tokens.css";\n) }, { SHEET => %(@impor\\74  "./tokens.css";\n) },
      { SHEET => %(@sou/**/rce "../../../AGENTS.md";\n) }, { SHEET => %(@/* a word */plugin "./variants.js";\n) },
      { ENTRY => %(@import "./poetry/theme.css" sou/* cut */rce(none);\n#{HOST[ENTRY]}) },
      { "app/assets/tailwind/poetry/.hidden.css" => %(@plugin "./variants.js";\n) },
      { SHEET => %(@import "./pack";\n), "app/assets/tailwind/poetry/pack/index.css" => "" }, { SHEET => %(@import "./safelist.txt";\n) },
      { SHEET => %(@import "pack/reads.css";\n) }, { SHEET => %(@import "tailwindcss/theme.css";\n) },
      { SHEET => %(@import "./pack.css";\n), "app/assets/tailwind/poetry/pack.css/package.json" => %({ "style": "./own.css" }\n),
        "app/assets/tailwind/poetry/pack.css/own.css" => "" } ].each do |files|
      asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(files), classes: %w[gap-12]) do |dir, root|
        assert_nil made("AGENTS.md" => "Give it an id\n"), "that file may hold the word, for both stylesheets: #{files.values.first}"
        assert_equal 0, runs(dir)
        refute File.exist?(File.join(root, GroundReach::MADE))
      end
    end
    files = { SHEET => %(@import "./tokens.css";\n.poetry { background: url("/images/paper.png") }\n), "app/assets/tailwind/poetry/tokens.css" => "" }
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(files), classes: %w[gap-12]) do
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"], "a stylesheet beside it, and a picture, are taken in as ever"
    end
    files = { SHEET => %(/* One definition across @import files: this\n   file comes after the others. */\n@import "./tokens.css" layer(base);\n.poetry\\@wide { gap: 1px }\n),
              "app/assets/tailwind/poetry/tokens.css" => "", "app/assets/tailwind/poetry/paper.png" => "\x89PNG\r\n\x1A\n\xFF\xFE @ \x00".b }
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }.merge(files), classes: %w[gap-12]) do
      assert_equal %w[gap-12], made("AGENTS.md" => "Give it an id\n")["gained"], "a comment that names the word, a layer and a picture's bytes are no question"
    end
  end

  # What the rule takes for granted of the build, shown on the build itself: a path is taken in when it follows the
  # word in quotes, and not when a plain word stands between them.
  def test_the_build_takes_in_a_path_in_quotes_and_none_after_a_plain_word
    skip "the program that builds the stylesheet is not installed here" unless program
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "marked.css"), ".taken-in-mark { color: red }\n")
      built = lambda do |line|
        File.write(File.join(dir, "in.css"), %(@import "tailwindcss";\n#{line}\n))
        GroundReach.run(program, "-i", File.join(dir, "in.css"), "-o", File.join(dir, "out.css"), chdir: dir)
      end
      assert_includes built.(%(@import "./marked.css";)).to_s, "taken-in-mark", "a plain line takes the file in"
      refute_includes built.(%(@import files\n  "./marked.css";)).to_s, "taken-in-mark", "a plain word before the path, and nothing is taken in"
    end
  end

  def test_the_build_is_not_asked_where_its_program_is_not_known
    asking({ "AGENTS.md" => "Space the rows with gap-12\n" }, classes: %w[gap-12]) do |dir|
      with(:builder, nil) { assert_nil made("AGENTS.md" => "Give it an id\n") }
      with(:builder, File.join(dir, "no-such-program")) { assert_nil made("AGENTS.md" => "Give it an id\n") }
      assert_equal 0, runs(dir)
    end
  end

  def test_the_program_is_not_known_where_no_bundle_has_loaded_it
    skip "the bundle is set up here" if Gem.loaded_specs.key?("tailwindcss-ruby")
    assert_nil GroundReach.builder
  end

  # A program under +dir+ that starts another, writes the numbers of both processes beside it (child, then pid), and is
  # not done for half a minute.
  def slow(dir)
    program = File.join(dir, "build")
    File.write(program, %(#!/bin/sh\nsleep 30 &\necho $! > "#{dir}/child"\necho $$ > "#{dir}/pid"\nwait\n))
    File.chmod(0o755, program)
    program
  end

  # Whether the process of that number is there.
  def running?(pid)
    Process.kill(0, Integer(pid))
    true
  rescue Errno::ESRCH
    false
  end

  # Passes when the process whose number the file +name+ under +dir+ holds is gone within a few seconds: one whose parent
  # was stopped is gone when the system has taken it in, a moment later.
  def assert_gone(dir, name, message)
    pid = File.read(File.join(dir, name))
    waited = 0
    (waited += 1) && sleep(0.05) while running?(pid) && waited < 200
    refute running?(pid), message
  end

  def test_a_build_is_stopped_when_its_run_ends_under_it
    { "the thread is ended" => ->(run) { run.kill }, "an error reaches the thread" => ->(run) { run.raise(IOError, "the wait is over") } }.each do |how, ends|
      Dir.mktmpdir do |dir|
        program = slow(dir)
        run = Thread.new { GroundReach.run(program, "-i", File.join(dir, "in.css"), "-o", File.join(dir, "out.css"), chdir: dir, within: 60) }
        run.report_on_exception = false
        Timeout.timeout(20) { sleep 0.05 until File.size?(File.join(dir, "pid")) }
        ends.(run)
        begin
          run.join
        rescue IOError
          nil
        end
        assert_gone(dir, "pid", "#{how}: the build is not left running")
        assert_gone(dir, "child", "#{how}: nor is what it started")
      end
    end
  end

  def test_a_build_that_is_not_done_in_time_is_stopped_and_answers_nothing
    Dir.mktmpdir do |dir|
      program = slow(dir)
      began = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      assert_nil GroundReach.run(program, "-i", File.join(dir, "in.css"), "-o", File.join(dir, "out.css"), chdir: dir, within: 3)
      assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - began, :<, 20
      assert_gone(dir, "pid", "it is not left running")
      assert_gone(dir, "child", "nor is what it started")
    end
  end

  def test_a_program_that_is_not_there_is_the_systems_error_to_tell
    Dir.mktmpdir do |dir|
      assert_raises(Errno::ENOENT) { GroundReach.run(File.join(dir, "no-such-program"), "-i", "in.css", "-o", "out.css", chdir: dir) }
    end
  end

  def test_a_stylesheets_classes_are_read_with_their_marks
    css = <<~'CSS'
      .gap-12 { gap: 3rem } .w-0\.5 { width: 0.125rem; padding: .25rem }
      @media (width >= 96rem) { .\32 xl\:pl-0 { padding-left: 0px } }
      .md\:w-\[13px\], .\[\&\>\*\]\:p-2 > *, .-mt-2 { margin: 1.5px } .has-\[\+\[role\=row\]\]\:mb-3:has(+[role=row]) { }
      .größe-1 { width: 1px } .group-hover\:mt-1:is(:where(.group):hover *) { background: url("/paper.png") }
    CSS
    assert_equal Set["gap-12", "w-0.5", "2xl:pl-0", "md:w-[13px]", "[&>*]:p-2", "-mt-2", "has-[+[role=row]]:mb-3", "größe-1",
                     "group-hover:mt-1", "group", "png"], GroundReach.named(css),
                 "a number is no class, and a leading digit is written by its code; a class a rule only names, and the end of a file's name, are read too"
  end

  # The program of the version the host's bundle locks, where it is installed: no bundle is set up for it.
  def program
    locked = File.read(File.expand_path("../../Gemfile.lock", __dir__))[/^    tailwindcss-ruby \(([\d.]+)\)/, 1]
    Gem::Specification.find_all_by_name("tailwindcss-ruby", "= #{locked}").flat_map { Dir[File.join(_1.full_gem_path, "exe/*/tailwindcss")] }.first
  end

  # Runs the block with that program as the one that builds the host's stylesheet, and no stylesheet at hand.
  def real(&) = with(:builder, program) { with(:built, Set.new, &) }

  def test_the_build_itself_reads_a_skill_file_as_markdown_and_makes_nothing_of_the_name_of_a_package
    skip "the program that builds the stylesheet is not installed here" unless program
    text = <<~TEXT
      Import canvas-confetti on turbo:render, with @hotwired/stimulus and object-fit.
      Its keys are `{start:, ordinal:}` and it is set by { "stylesheet": "scale-103.css" }.
      Rows are w-[13px] wide, and 2xl:pl-0 on a wide screen. Space them with gap-2.
    TEXT
    Dir.mktmpdir do |dir|
      host(dir, files: HOST.merge(ENTRY => %(@import "tailwindcss";\n#{HOST[ENTRY]}), SAFELIST => "gap-2\nshadow-sm\ngap-12\nw-0.5\n", "AGENTS.md" => text,
                                  SKILL => "Rows are size-7 and stand apart\n"))
      repository(dir)
      standing(dir) do
        real do
          now = GroundReach.now
          was = { "AGENTS.md" => "Give it an id and make it flex\n", SAFELIST => "gap-2\nshadow-sm\n", SKILL => "Rows stand apart\n" }
          names = %w[--tw-numeric-figure --tw-numeric-fraction --tw-numeric-spacing --tw-ordinal --tw-scale-x --tw-scale-y --tw-scale-z --tw-slashed-zero]
          assert_equal({ "gained" => %w[2xl:pl-0 gap-12 ordinal scale-103 size-7 w-0.5 w-[13px]], "lost" => %w[flex], "names" => names }, made(was),
                       "a skill file is read where it stands, in a folder whose name begins with a full stop; " \
                       "and the properties the build keeps for ordinal and scale-103 are told by name")
          reasons, told = needs(now.merge(was), now)
          classes, named = reasons.keys.partition { _1.match?(/ (?:gains|loses) /) }
          assert_equal [ "AGENTS.md gains 2xl:pl-0", "AGENTS.md loses flex", "safelist.txt gains gap-12", "AGENTS.md gains ordinal",
                         "AGENTS.md gains scale-103", "rows.md gains size-7", "safelist.txt gains w-0.5", "AGENTS.md gains w-[13px]" ], classes
          assert_equal names, named.map { _1[/\A[\w-]+/] }
          assert reasons[named.first].(naming("--tw-numeric-figure")), "a page that sets the property in a style of its own"
          assert_equal [ "rows.md: 1 class gained or lost", "AGENTS.md: 5 classes gained or lost", "safelist.txt: 2 classes gained or lost",
                         "4 words gained that hold no class the stylesheet build gained",
                         "8 names the build writes or drops with them (--tw-numeric-figure, --tw-numeric-fraction, --tw-numeric-spacing)" ], told,
                       "the names of the package, the event, the import and the property; not the words the build read ordinal and scale-103 out of"
        end
      end
    end
  end

  def test_the_build_itself_writes_keyframes_and_a_property_of_the_theme_with_a_class_that_turns
    skip "the program that builds the stylesheet is not installed here" unless program
    Dir.mktmpdir do |dir|
      host(dir, files: HOST.merge(ENTRY => %(@import "tailwindcss";\n#{HOST[ENTRY]}), "AGENTS.md" => "Turn it with animate-spin\n"))
      repository(dir)
      standing(dir) do
        real do
          assert_equal({ "gained" => %w[animate-spin], "lost" => [], "names" => %w[--animate-spin spin] }, made("AGENTS.md" => "Give it an id\n"),
                       "a page that turns by these keyframes in a style of its own turns now and did not, and names no class")
        end
      end
    end
  end

  def test_the_build_itself_reads_no_ignore_file_above_a_repository_and_none_a_person_keeps_for_all_theirs
    skip "the program that builds the stylesheet is not installed here" unless program
    Dir.mktmpdir do |dir|
      write(dir, "sheet.css" => %(@import "tailwindcss";\n), ".gitignore" => "rows.md\n", "everywhere" => "cells.md\n",
                 "gitconfig" => "[core]\n\texcludesFile = #{File.join(dir, "everywhere")}\n", "host/rows.md" => "Rows stand gap-11 apart\n",
                 "host/cells.md" => "Cells stand gap-12 apart\n", "host/{rows,cells}.txt" => "", "host/.gitignore" => "{rows,cells}.txt\n",
                 "host/rows.txt" => "Rows stand gap-13 apart\n")
      FileUtils.mkdir_p(File.join(dir, "host/.git"))
      told = ENV.fetch("GIT_CONFIG_GLOBAL", nil)
      ENV["GIT_CONFIG_GLOBAL"] = File.join(dir, "gitconfig")
      css = GroundReach.run(program, "-i", File.join(dir, "sheet.css"), "-o", File.join(dir, "out.css"), chdir: File.join(dir, "host"))
      assert_includes css, ".gap-11", "a .gitignore above the top of a repository"
      assert_includes css, ".gap-12", "the rules a person keeps for every repository"
      refute_includes css, ".gap-13", "braces in a line are a choice to the build: it passes rows.txt by, which git would read"
    ensure
      ENV["GIT_CONFIG_GLOBAL"] = told
    end
  end

  def test_the_build_itself_passes_by_what_an_ignore_file_names_in_its_folder_or_above
    skip "the program that builds the stylesheet is not installed here" unless program
    [ %w[.gitignore run], %w[.ignore run], %w[.gitignore .], %w[.ignore .] ].each do |name, where|
      Dir.mktmpdir do |dir|
        write(dir, "sheet.css" => %(@import "tailwindcss";\n), "run/rows.md" => "Rows stand gap-11 apart\n", "run/cells.md" => "Cells stand gap-12 apart\n",
                   File.join(where, name) => "rows.md\n")
        css = GroundReach.run(program, "-i", File.join(dir, "sheet.css"), "-o", File.join(dir, "out.css"), chdir: File.join(dir, "run"))
        assert_includes css, ".gap-12", "#{name} in #{where}"
        refute_includes css, ".gap-11", "#{name} in #{where == "." ? "the folder above the one the build runs in" : "the folder it runs in"} hides the file it names"
      end
    end
  end

  def test_the_build_itself_keeps_a_custom_property_of_the_theme_for_a_word_with_no_rule
    skip "the program that builds the stylesheet is not installed here" unless program
    Dir.mktmpdir do |dir|
      host(dir, files: HOST.merge(ENTRY => %(@import "tailwindcss";\n#{HOST[ENTRY]}), "AGENTS.md" => "Paint it with --color-red-500\n"))
      repository(dir)
      standing(dir) do
        real do
          assert_equal({ "gained" => [], "lost" => [], "names" => %w[--color-red-500] }, made("AGENTS.md" => "Give it an id\n"),
                       "another stylesheet, with no class to say why: the name says it, and put back as a word it has the build write the same")
        end
      end
    end
  end
end
