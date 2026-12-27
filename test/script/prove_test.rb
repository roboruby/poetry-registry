# frozen_string_literal: true

# script/prove: which runs it refuses before it proves anything, and what
# a run records. The script is run whole, in a process of its own, in a
# host made here beside a Poetry made here, and every step it would
# start is faked: no build, no host and no browser is started, and each
# step answers that it passed. So a test says what a run would record,
# and proves nothing.
#
#   ruby test/script/prove_test.rb
require "minitest/autorun"
require "json"
require "open3"
require "rbconfig"
require_relative "made_host"

class ProveTest < Minitest::Test
  include MadeHost

  # What stands in for the steps: the host and the browser are never
  # loaded, and a step is written down in place of being run. The file
  # LEAVE names is written as the step LEAVE_AT names would start, as an
  # editor leaves one while a run goes on. The audit writes what the load
  # check found, as it does: LOADS when it is given, nothing at all when
  # LOADS is empty, and otherwise that every demo loaded clean.
  FAKED = <<~'RUBY'
    root = ARGV.shift
    $LOADED_FEATURES << File.join(root, "script/pilot.rb")
    require "etc"
    require "open3"
    module Pilot
      HANDS = { "axe" => 2, "probe" => 1.5, "saved" => 3 }.freeze
      def self.hands(step, processors) = (HANDS.fetch(step) * processors).ceil
      def self.boot(**) = "127.0.0.1:1"
    end
    module Bundler
      def self.unbundled_env = ENV.to_h
    end
    require File.join(root, "script/catalog")
    Catalog.instance_variable_set(:@host_facts, { "helpers" => {}, "classes" => {} })
    passed = Struct.new(:success?)
    Open3.define_singleton_method(:capture2e) do |*command, **|
      words = command.grep(String)
      step = words.first
      File.write(ENV.fetch("STEPS"), "#{words.join(" ")}\n", mode: "a")
      File.write(ENV.fetch("LEAVE"), "left") if ENV["LEAVE_AT"] == step
      if (at = words.index("--loads"))
        loads = ENV.fetch("LOADS", JSON.generate("passed" => true, "said" => "1 demo loads clean\n"))
        File.write(words[at + 1], loads) unless loads.empty?
      end
      [ "passed\n", passed.new(true) ]
    end
    load File.join(root, "script/prove")
  RUBY
  SWAP = "gems/poetry-ui/test/.badge_test.rb.swp"

  # A host with one item, built, in a repository of its own, beside a
  # checkout of Poetry with one commit. Yields the checkout, a way to run script/prove there, which
  # answers [what it printed, its exit status, the steps it would have
  # started, each with all it was given], and a way to read what the
  # record holds of the item.
  def proving
    Dir.mktmpdir do |dir|
      dir = File.realpath(dir)
      root, poetry = File.join(dir, "host"), File.join(dir, "poetry")
      about = { "type" => "registry:ui", "meta" => { "version" => "1", "screenshot" => { "width" => 800, "height" => 600 } }, "files" => [] }
      host(root, files: { "public/r/about/plain.json" => JSON.generate(about), "public/r/plain.json" => "{}\n" }, items: { "plain" => "<p>Plain.</p>\n" })
      FileUtils.cp_r(File.expand_path("../../script", __dir__), root)
      system("git", "-C", root, "init", "--quiet", exception: true)
      write(poetry, "gems/poetry-ui/app/components/poetry/ui/badge/component.rb" => "# A badge.\n", "gems/poetry-ui/test/badge_test.rb" => "# Its test.\n")
      [ %w[init --quiet], %w[add --all], %w[commit --quiet --message Made] ].each do |command|
        system("git", "-C", poetry, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command, out: File::NULL, exception: true)
      end
      steps = File.join(dir, "steps")
      run = lambda do |*flags, **given|
        FileUtils.rm_f(steps)
        given = { "POETRY_ROOT" => poetry, "PORTS_DRAWN_ROOT" => File.join(dir, "drawn"), "STEPS" => steps, "RUBYOPT" => nil, "BUNDLE_GEMFILE" => nil }.merge(given)
        said, status = Open3.capture2e(given, RbConfig.ruby, "-e", FAKED, root, *flags)
        given = File.file?(steps) ? File.read(steps).split("\n") : []
        [ said, status.exitstatus, given.map { _1.split.first }, given ]
      end
      record = File.join(root, "tmp/proof/items.json")
      yield poetry, run, -> { File.file?(record) ? JSON.parse(File.read(record)).dig("items", "plain", "poetry") : nil }
    end
  end

  def test_no_proof_is_made_on_work_no_commit_has_unless_it_is_asked_for
    proving do |poetry, run, recorded|
      commit = Open3.capture2("git", "-C", poetry, "rev-parse", "HEAD").first[0, 12]
      said, exit, steps = run.("--all")
      assert_equal [ 0, commit ], [ exit, recorded.call ], "a run on a Poetry that is its commit records the commit: #{said}"
      assert_includes steps, "script/build_registry"

      # What an editor leaves beside a test while the file is open: no host reads it, and git does not ignore it.
      write(poetry, SWAP => "b0VIM 9.1")
      [ %w[--all], %w[plain], %w[--stale], %w[--changed] ].each do |flags|
        said, exit, steps = run.(*flags)
        assert_equal [ 1, [] ], [ exit, steps ], "#{flags.join(" ")} is refused before a step starts"
        assert_match(/\APoetry is #{commit}\+\h{8} and not its commit alone, for its checkout holds work that no commit has \(#{Regexp.escape(SWAP)}\)\./, said)
        assert_includes said, "give --on-work to prove on it as it stands"
        assert_equal commit, recorded.call, "and the record stands as it was"
      end

      said, exit, steps = run.("--all", "--on-work")
      assert_equal 0, exit, "asked to prove on the work, the run proves: #{said}"
      assert_includes steps, "script/build_registry"
      assert_match(/\A#{commit}\+\h{8}\z/, recorded.call, "and records the name the work gives Poetry")

      # What reads the record and what draws for it record no proof, and are asked on any Poetry.
      said, = run.("--status")
      assert_includes said, "a proof is read as made on that work"
      refute_includes said, "--on-work"
      said, exit, = run.("--draw")
      assert_equal [ 0, "nothing to draw: the file rules hold no item for what a page is drawn with\n" ], [ exit, said ]
      %w[--status --draw --adopt-ground].each do |alone|
        said, exit, = run.(alone, "--on-work")
        assert_equal [ 1, "--on-work goes with a run that proves\n" ], [ exit, said ]
      end
    end
  end

  # The load check is made on the audit's visit, and its verdict is its own: an audit that passed says nothing for it.
  def test_a_demo_that_does_not_load_clean_fails_the_run_though_its_audit_passes
    proving do |_poetry, run, recorded|
      said, exit, steps, = run.("--all")
      assert_equal 0, exit, said
      assert_equal 1, steps.count("script/axe_registry")
      refute_includes steps, "script/screenshot_registry", "no visit is made for the load check alone"
      assert_match(/^pass  loads .* 1 demo loads clean$/, said)
      assert recorded.call

      wrong = JSON.generate("passed" => false, "said" => "  plain: console error: gone\n1 demo did not load clean\n")
      said, exit, = run.("--all", "LOADS" => wrong)
      assert_equal 1, exit
      assert_match(/^pass  axe /, said)
      assert_match(/^FAIL  loads .* 1 demo did not load clean$/, said)
      assert_includes said, "  plain: loads\n1 item of 1 did not pass"
      assert_nil recorded.call, "an item that did not load clean is not proven"
    end
  end

  def test_an_audit_that_stops_before_it_says_how_the_demos_loaded_proves_none_of_them
    proving do |_poetry, run, recorded|
      said, exit, = run.("--all", "LOADS" => "")
      assert_equal 1, exit
      assert_match(/^FAIL  loads .* the audit stopped before it said how the demos loaded$/, said)
      assert_includes said, "  plain: loads\n"
      assert_nil recorded.call
    end
  end

  def test_a_run_records_nothing_when_poetry_is_another_by_its_end
    proving do |poetry, run, recorded|
      commit = Open3.capture2("git", "-C", poetry, "rev-parse", "HEAD").first[0, 12]
      assert_equal 0, run.("--all")[1]
      was = recorded.call

      # The file comes while the run goes on: it began on the commit, and ends on more.
      said, exit, steps = run.("--all", "LEAVE" => File.join(poetry, SWAP), "LEAVE_AT" => "script/check_registry")
      assert_includes steps, "script/export_demos", "the run went through its steps"
      assert_equal 1, exit
      assert_match(/^Poetry was #{commit} when the run began and is #{commit}\+\h{8} now, so nothing is recorded as proven: the record stands as it was\.$/, said)
      assert_equal [ commit, commit ], [ was, recorded.call ]

      # The same of work a run was asked to prove on: what it began on is not what it ended on.
      File.delete(File.join(poetry, SWAP))
      write(poetry, "notes.md" => "A note.\n")
      said, exit, = run.("--all", "--on-work", "LEAVE" => File.join(poetry, SWAP), "LEAVE_AT" => "script/check_registry")
      assert_equal 1, exit
      assert_match(/^Poetry was #{commit}\+\h{8} when the run began and is #{commit}\+\h{8} now, so nothing is recorded/, said)
      assert_equal commit, recorded.call
    end
  end
end
